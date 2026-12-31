// GÜNCELLEMEDEN SONRA YENİLİKLER (kullanıcı isteği 2026-12-31): sürüm notları menünün dibinde
// bulunamıyordu. Yeni sürümle ilk açılışta pencere bir kez açılır, menünün başlığında sürüm
// satırı durur ve not okunana kadar "Yeni" yazar.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/main.dart';
import 'package:sipario/rehber/rehber_deposu.dart';
import 'package:sipario/screens/isletme/surum_notlari_ekrani.dart';
import 'package:sipario/screens/isletme/yenilik_kapisi.dart';
import 'package:sipario/screens/kurye/kurye_menusu.dart';
import 'package:sipario/screens/shell/cekmece.dart';
import 'package:sipario/screens/shell/home_shell.dart' show kurulumuDamgala;
import 'package:sipario/theme/icons.dart';
import 'package:sipario/theme/tema_deposu.dart';

import '../support/fake_sync_api.dart';
import '../support/kabuk_yardimcilari.dart';
import '../support/yenilik_ortami.dart';

void main() {
  late YenilikOrtami o;
  setUp(() => o = YenilikOrtami());
  tearDown(() => o.kapat());

  group('Depo', () {
    test('güncelleyen kullanıcıya gösterilir, yeni kurulumda gösterilmez', () async {
      await o.ac(oturumVardi: true);
      expect((o.depo.pencereGerekli, o.depo.yeniVar), (true, true));
      await o.ac(oturumVardi: false);
      expect((o.depo.pencereGerekli, o.depo.yeniVar), (false, false));
      // Yeni kurulan uygulama sonra giriş yapılmış hâlde açılır: yine gösterilmez.
      await o.ac(oturumVardi: true);
      expect((o.depo.pencereGerekli, o.depo.yeniVar), (false, false));
    });

    test('pencere bir kez, "Yeni" okunana kadar; sonraki sürümde ikisi de döner', () async {
      await o.ac(surum: '1.20.0');
      await o.depo.pencereGosterildi();
      await o.ac(surum: '1.20.0');
      expect((o.depo.pencereGerekli, o.depo.yeniVar), (false, true));
      await o.depo.okundu();
      await o.ac(surum: '1.20.0');
      expect((o.depo.pencereGerekli, o.depo.yeniVar), (false, false));
      await o.ac(surum: '1.21.0');
      expect((o.depo.pencereGerekli, o.depo.yeniVar), (true, true));
    });

    test('okunmadan önce hiçbir şey gösterilmez', () {
      expect((o.depo.pencereGerekli, o.depo.yeniVar), (false, false));
    });
  });

  group('Pencere', () {
    testWidgets('kendiliğinden açılır, "Tamam" okundu sayar, bir daha açılmaz', (tester) async {
      await tester.runAsync(o.ac);
      await o.kabuguCiz(tester);
      expect(find.text('Uygulama yenilendi'), findsOneWidget);
      expect(find.text(YenilikOrtami.ilkMadde), findsOneWidget);

      await o.dokun(tester, find.text('Tamam'));
      expect(find.text('Uygulama yenilendi'), findsNothing);
      expect(o.depo.yeniVar, isFalse);

      await kapat(tester);
      await tester.runAsync(o.ac);
      await o.kabuguCiz(tester);
      expect(find.text('Uygulama yenilendi'), findsNothing);
      await kapat(tester);
    });

    testWidgets('dışına dokunup kapatana menüde "Yeni" kalır', (tester) async {
      await tester.runAsync(o.ac);
      await o.kabuguCiz(tester);
      await tester.tapAt(const Offset(400, 20));
      await tester.pumpAndSettle();
      expect(find.text('Uygulama yenilendi'), findsNothing);
      expect((o.depo.pencereGerekli, o.depo.yeniVar), (false, true));
      await kapat(tester);
    });

    testWidgets('"Önceki sürümler" Yenilikler sayfasını açar', (tester) async {
      await tester.runAsync(o.ac);
      await o.kabuguCiz(tester);
      await o.dokun(tester, find.text('Önceki sürümler'));
      expect(find.byType(SurumNotlariEkrani), findsOneWidget);
      await kapat(tester);
    });

    testWidgets('üstte başka sayfa varken araya girmez, öne gelince yeniden dener', (tester) async {
      await tester.runAsync(o.ac);
      await tester.pumpWidget(const MaterialApp(home: YenilikKapisi(child: Text('kabuk'))));
      final gezgin = tester.state<NavigatorState>(find.byType(Navigator));
      gezgin.push(MaterialPageRoute<void>(builder: (_) => const Text('çağrı')));
      await tester.pump(kYenilikGecikmesi);
      await tester.pumpAndSettle();
      expect(find.text('Uygulama yenilendi'), findsNothing);
      expect(o.depo.pencereGerekli, isTrue);

      gezgin.pop();
      await tester.pumpAndSettle();
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pump(kYenilikGecikmesi);
      await tester.pumpAndSettle();
      expect(find.text('Uygulama yenilendi'), findsOneWidget);
      await kapat(tester);
    });

    testWidgets('uygulamanın köküne BAĞLI: oturumu açık telefonda güncelleme sonrası açılır',
        (tester) async {
      final mesajci = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      mesajci.setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity_status'), (_) async => null);
      mesajci.setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity'), (_) async => ['wifi']);
      final db = AppDatabase(NativeDatabase.memory());
      await (db.update(db.syncMeta)..where((t) => t.id.equals(1))).write(const SyncMetaCompanion(
        authToken: Value('token'),
        userRole: Value('patron'),
        snapshotDone: Value(true),
      ));
      await kurulumuDamgala(db);
      // Eski kullanıcı: ana ekranın turu geride kaldı (tur oynayacaksa pencere sırasını bekler).
      final eskiRehber = rehberDeposu;
      rehberDeposu = RehberDeposu.bellek();
      addTearDown(() => rehberDeposu = eskiRehber);
      await rehberDeposu.tumunuAtla();
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(SiparioApp(
          db: db, tema: TemaKontrol(depo: TemaDeposu.bellek()), syncApi: FakeSyncApi()));
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Uygulama yenilendi'), findsOneWidget);
      await kapat(tester);
    });
  });

  group('Menüdeki sürüm satırı', () {
    Finder satir(String surum) => find.text('Sürüm $surum · Yenilikler');

    testWidgets('çekmecenin başlığındadır, ikonsuzdur ve Yenilikler\'i açar', (tester) async {
      final girisler = <CekmeceGiris>[];
      Widget cekmece({required bool yeni}) => SipCekmece(
            acik: true,
            onKapat: () {},
            isletmeAdi: 'Öz Pınar Su',
            rol: 'patron',
            onGiris: girisler.add,
            surum: '1.20.0',
            yenilikVar: yeni,
          );
      await ekranaKoy(tester, cekmece(yeni: true));
      expect(tester.getTopLeft(satir('1.20.0')).dy,
          lessThan(tester.getTopLeft(find.text('GÜNLÜK')).dy));
      expect(find.byWidgetPredicate((w) => w is SipIcon && w.ad == 'Sparkles'), findsNothing);
      expect(find.text('Yeni'), findsOneWidget);
      await tester.tap(satir('1.20.0'));
      expect(girisler, [CekmeceGiris.yenilikler]);

      await ekranaKoy(tester, cekmece(yeni: false));
      expect(find.text('Yeni'), findsNothing);
      await kapat(tester);
    });

    testWidgets('kurye menüsünde de dokunulur', (tester) async {
      var acildi = 0;
      await ekranaKoy(
        tester,
        Builder(
          builder: (ctx) => TextButton(
            onPressed: () => kuryeMenusuAc(ctx,
                ad: 'Mert',
                isletme: 'Demir Su',
                surum: '1.20.0',
                yenilikVar: true,
                onYenilikler: () => acildi++,
                satirlar: const []),
            child: const Text('aç'),
          ),
        ),
      );
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
      expect(find.text('Yeni'), findsOneWidget);
      await tester.tap(satir('1.20.0'));
      await tester.pumpAndSettle();
      expect(acildi, 1);
      await kapat(tester);
    });
  });

  testWidgets('Yenilikler sayfasını açmak "Yeni"yi kaldırır', (tester) async {
    await tester.runAsync(o.ac);
    expect(o.depo.yeniVar, isTrue);
    await ekranaKoy(tester, SurumNotlariEkrani(surumOkuyucu: () async => null));
    expect(o.depo.yeniVar, isFalse);
    await kapat(tester);
  });
}
