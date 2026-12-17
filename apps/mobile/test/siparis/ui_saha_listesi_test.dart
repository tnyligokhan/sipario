// 2026-11-05 SAHA LİSTESİ — dokunuşla sınanan yüzeyler: kabuk (geri tuşu, + menüsü, Tanımlamalar),
// numara seçimi, sepet iskontosu, müşteriye özel fiyat.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/auth/session.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/data/tr_gun.dart' show trGunu;
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/gider_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/screens/customers/customer_detail_screen.dart';
import 'package:sipario/screens/shell/home_shell.dart';
import 'package:sipario/screens/orders/musteri_eylemleri.dart';
import 'package:sipario/screens/orders/musteri_numara_secici.dart';
import 'package:sipario/screens/orders/order_form_screen.dart';
import 'package:sipario/sync/sync_service.dart';
import 'package:sipario/screens/isletme/isletme_profili_ekrani.dart';
import 'package:sipario/theme/app_theme.dart';

import 'package:sipario/theme/components/bicim.dart' show sipPara;

import '../support/yetki_yardimcilari.dart';
import '../support/yeni_siparis_surucusu.dart';

/// Kabuğu gerçek veritabanıyla kurar ve sistem geri tuşunu yakalar.
class _KabukOrtami {
  _KabukOrtami(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;
  int cikisSayisi = 0;

  Future<void> kur({String rol = 'patron'}) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'SystemNavigator.pop') cikisSayisi++;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    await tester.runAsync(() async {
      await db.syncState();
      await (db.update(db.syncMeta)..where((t) => t.id.equals(1))).write(
        SyncMetaCompanion(userId: const Value('p'), userRole: Value(rol)),
      );
    });
    await tester.pumpWidget(MaterialApp(
      home: HomeShell(db: db, session: Session(db), sync: SyncService(db), onLoggedOut: () {}),
    ));
    await bekle();
  }

  Future<void> bekle() async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> geriBas() async {
    await tester.binding.handlePopRoute();
    await bekle();
  }

  Future<void> kapat() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await db.close();
    });
  }
}

/// URI açıcıyı sahteler; denenen adresleri tutar.
class _SahteAcici {
  final denenen = <Uri>[];

  Future<bool> ac(Uri uri) async {
    denenen.add(uri);
    return true;
  }
}

Widget _sar(Widget icerik) => MaterialApp(theme: SipTheme.acik(), home: Scaffold(body: icerik));

void main() {
  group('Madde 9 — geri tuşu', () {
    testWidgets('ana sekmede geri, çıkış sorar; Vazgeç uygulamada kalır, Çık çıkar', (tester) async {
      final o = _KabukOrtami(tester);
      await o.kur();

      await o.geriBas();
      expect(find.text('Uygulamadan çıkılsın mı?'), findsOneWidget);
      expect(o.cikisSayisi, 0, reason: 'soru cevaplanmadan çıkılmaz');

      await tester.tap(find.text('Vazgeç'));
      await o.bekle();
      expect(find.text('Uygulamadan çıkılsın mı?'), findsNothing);
      expect(o.cikisSayisi, 0);

      await o.geriBas();
      await tester.tap(find.text('Çık'));
      await o.bekle();
      expect(o.cikisSayisi, 1);

      await o.kapat();
    });

    testWidgets('başka sekmede geri önce ana sekmeye döner, çekmece açıksa önce o kapanır',
        (tester) async {
      final o = _KabukOrtami(tester);
      await o.kur();

      await tester.tap(find.bySemanticsLabel('Müşteri'));
      await o.bekle();
      await o.geriBas();
      expect(find.text('Uygulamadan çıkılsın mı?'), findsNothing);
      expect(find.text('Bugün'), findsOneWidget, reason: 'seçili sekme etiketini yazar');

      await tester.tap(find.bySemanticsLabel('Menü').first);
      await o.bekle();
      expect(find.text('Tanımlamalar'), findsOneWidget);
      await o.geriBas();
      expect(find.text('Uygulamadan çıkılsın mı?'), findsNothing, reason: 'çekmece kapandı');

      await o.kapat();
    });
  });

  group('Madde 6 — + menüsü', () {
    testWidgets('Gider Ekle gider yazar', (tester) async {
      final o = _KabukOrtami(tester);
      await o.kur();

      await tester.tap(find.bySemanticsLabel('Yeni kayıt ekle'));
      await o.bekle();
      await tester.tap(find.text('Gider ekle'));
      await o.bekle();

      // Bugün ekranında artık arama alanı var: tutar, açılan pencerenin İLK alanıdır.
      await tester.enterText(
          find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)).first, '150');
      await tester.pump();
      await tester.tap(find.text('Yakıt'));
      await tester.pump();
      // Kategori çipi artık KAYIT ALANIDIR (dilim 6); düğme tutarı söyler ("₺150 kaydet").
      await tester.tap(find.textContaining(' kaydet'));
      await o.bekle();

      // Gün TR GÜNÜDÜR, makinenin yerel günü değil: CI UTC'de koşar ve 21:00–24:00 UTC arası
      // (TR'de gece yarısından sonra) `DateTime.now()` bir önceki günü verirdi, yeni yazılan gider
      // "bugün" bulunamazdı. 2026-12-01 23:00 UTC'de iki CI denemesi bu yüzden düştü.
      final giderler = await tester.runAsync(
          () => GiderRepository(o.db).gunGiderleri(trGunu(DateTime.now())));
      expect(giderler!.single.kurus, 15000);
      expect(giderler.single.kategori, 'Yakıt');

      await o.kapat();
    });

    testWidgets('gider yetkisi kapalı kuryede satır çizilmez', (tester) async {
      final o = _KabukOrtami(tester);
      await o.kur(rol: 'kurye');

      await tester.tap(find.bySemanticsLabel('Yeni kayıt ekle'));
      await o.bekle();
      expect(find.text('Gider ekle'), findsNothing);

      await o.kapat();
    });
  });

  group('Yönetim — İşletme ve Mesajlar (2026-11-06)', () {
    testWidgets('patron menüden İşletme ve Mesajlar sayfalarını açar', (tester) async {
      final o = _KabukOrtami(tester);
      await o.kur();

      await tester.tap(find.bySemanticsLabel('Menü').first);
      await o.bekle();
      // Mesaj şablonları Tanımlamalar'ın altında (2026-12-17).
      await tester.tap(find.text('Tanımlamalar'));
      await o.bekle();
      await tester.tap(find.text('Mesaj şablonları'));
      await o.bekle();
      expect(find.text('Yeni mesaj ekle'), findsOneWidget);
      await o.geriBas();
      await o.bekle();

      await tester.tap(find.bySemanticsLabel('Menü').first);
      await o.bekle();
      await tester.tap(find.text('İşletme kimliği'));
      await o.bekle();
      // Dilim 8: menüdeki İşletme kimliği doğrudan profil sayfasını açar; tahsilat, sipariş
      // kodu ve ürün içerikleri Ayarlar'ın İşletme grubundadır.
      expect(find.byType(IsletmeProfiliEkrani), findsOneWidget);

      await o.kapat();
    });

    testWidgets('operatör menüde ikisini de görmez', (tester) async {
      final o = _KabukOrtami(tester);
      await o.kur(rol: 'operator');

      await tester.tap(find.bySemanticsLabel('Menü').first);
      await o.bekle();
      expect(find.text('Tanımlamalar'), findsOneWidget, reason: 'Yönetim bölümü durur');
      expect(find.text('İşletme kimliği'), findsNothing);
      expect(find.text('Mesaj şablonları'), findsNothing);

      await o.kapat();
    });
  });

  group('Madde 7 — Tanımlamalar', () {
    testWidgets('kapalı başlar, dokununca iki satır açılır, tekrar dokununca kapanır',
        (tester) async {
      final o = _KabukOrtami(tester);
      await o.kur();
      await tester.tap(find.bySemanticsLabel('Menü').first);
      await o.bekle();

      // Prototip: Tanımlamalar yalnız gider kategorileri ve muaf numaraları taşır; Ürünler ve
      // Kuryeler Yönetim grubunda doğrudan durur.
      const satirlar = ['Gider kategorileri', 'Muaf numaralar'];
      for (final s in satirlar) {
        expect(find.text(s), findsNothing, reason: '$s kapalıyken görünmemeli');
      }

      await tester.tap(find.text('Tanımlamalar'));
      await o.bekle();
      for (final s in satirlar) {
        expect(find.text(s), findsOneWidget, reason: '$s açıkken görünmeli');
      }

      await tester.tap(find.text('Tanımlamalar'));
      await o.bekle();
      expect(find.text('Gider kategorileri'), findsNothing);

      await o.kapat();
    });

    testWidgets('Gider Kategorileri ekranından kategori eklenir', (tester) async {
      final o = _KabukOrtami(tester);
      await o.kur();
      await tester.tap(find.bySemanticsLabel('Menü').first);
      await o.bekle();
      await tester.tap(find.text('Tanımlamalar'));
      await o.bekle();
      await tester.tap(find.text('Gider kategorileri'));
      await o.bekle();

      // Dilim 8: ekleme penceresi yok, ad üstteki alana yazılıp artıyla eklenir.
      await tester.enterText(find.byType(TextField).last, 'Kömür');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Kategori ekle'));
      await o.bekle();

      expect(find.text('Kömür'), findsOneWidget);

      await o.kapat();
    });
  });

  group('Madde 2 — hangi numara', () {
    late AppDatabase db;
    late _SahteAcici acici;
    late String musteriId;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      acici = _SahteAcici();
      uriAcici = acici.ac;
      await db.syncState();
      await (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
          .write(const SyncMetaCompanion(userId: Value('p'), userRole: Value('patron')));
      musteriId = await CustomerRepository(db).create(name: 'Ayşe', phones: [
        PhoneInput(phoneE164: '+905321112233', isPrimary: true),
        PhoneInput(phoneE164: '+905339998877'),
      ]);
    });
    tearDown(() async {
      uriAcici = (_) async => false;
      await db.close();
    });

    Future<void> dugmeKur(WidgetTester tester, MusteriNumaraSecici secici) async {
      await tester.pumpWidget(_sar(Builder(
        builder: (c) => TextButton(onPressed: () => secici.whatsapp(c), child: const Text('yaz')),
      )));
      await tester.tap(find.text('yaz'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('çağrıdan açıldıysa soru sormadan arayan numaraya gider', (tester) async {
      await dugmeKur(
        tester,
        MusteriNumaraSecici(db: db, customerId: musteriId, arayanNumara: '05339998877'),
      );
      expect(acici.denenen.first.toString(), contains('905339998877'));
    });

    testWidgets('çağrı bağlamı yoksa numara sorulur, seçilene gider', (tester) async {
      await dugmeKur(tester, MusteriNumaraSecici(db: db, customerId: musteriId));
      expect(acici.denenen, isEmpty, reason: 'seçim yapılmadan WhatsApp açılmaz');

      await tester.tap(find.text('0533 999 88 77'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 400));
      expect(acici.denenen.first.toString(), contains('905339998877'));
    });

    testWidgets('çağrıdan açılan müşteri kartı başlıkta arayan numarayı yazar', (tester) async {
      Future<void> kartAc(String? arayan) async {
        await tester.pumpWidget(MaterialApp(
          theme: SipTheme.acik(),
          home: CustomerDetailScreen(
            db: db,
            customerId: musteriId,
            writable: true,
            yetki: tamYetki,
            arayanNumara: arayan,
          ),
        ));
        for (var i = 0; i < 4; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
          await tester.pump();
        }
        await tester.pump();
      }

      await kartAc('+905339998877');
      expect(find.text('0533 999 88 77'), findsWidgets);
      expect(find.text('0532 111 22 33'), findsNothing);

      await kartAc(null);
      expect(find.text('0532 111 22 33'), findsWidgets, reason: 'çağrı yoksa birincil numara');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('tek numaralı müşteride soru sorulmaz', (tester) async {
      final tek = await tester.runAsync(() => CustomerRepository(db).create(
            name: 'Ali',
            phones: [PhoneInput(phoneE164: '+905321110000', isPrimary: true)],
          ));
      await dugmeKur(tester, MusteriNumaraSecici(db: db, customerId: tek!));
      expect(acici.denenen.first.toString(), contains('905321110000'));
    });
  });

  group('Madde 3-4 — sepet', () {
    late AppDatabase db;
    late String musteriId;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await db.syncState();
      await (db.update(db.syncMeta)..where((t) => t.id.equals(1))).write(
        const SyncMetaCompanion(userId: Value('p'), userRole: Value('patron')),
      );
      final urun = await ProductRepository(db).create(name: 'Damacana', unitPriceKurus: 10000);
      musteriId = await CustomerRepository(db).create(name: 'Ayşe');
      await CustomerRepository(db).musteriFiyatiKaydet(musteriId, urun, 8500);
      await CustomerRepository(db).favorileriKaydet(musteriId, [urun]);
    });
    tearDown(() => db.close());

    Future<void> bekle(WidgetTester tester) async {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('özel fiyat sepete düşer, iskonto toplamdan iner ve kaydedilir', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(
        theme: SipTheme.acik(),
        home: OrderFormScreen(db: db, writable: true, initialCustomerId: musteriId),
      ));
      await bekle(tester);

      // Yeni sipariş (2026-12-03, prototip `Composer`): satıra dokunmak bir adet ekler; özel
      // fiyat satırda liste fiyatının yanında yazar, iskonto kontrol penceresindeki çiptir.
      final surucu = YeniSiparisSurucusu(tester);
      await surucu.urunEkle('Damacana');
      expect(find.text(sipPara(8500)), findsWidgets, reason: 'katalog değil özel fiyat');
      await surucu.sepeteGit();

      await tester.tap(find.text('İskonto'));
      await bekle(tester);
      await tester.enterText(find.byType(TextField).last, '10,00');
      await tester.pump();
      expect(find.text('Yeni satır tutarı 75,00 ₺'), findsOneWidget);
      await tester.tap(find.text('İskontoyu Uygula'));
      await bekle(tester);

      await surucu.siparisiAc();

      final satir = await tester.runAsync(() => db.select(db.orderLines).getSingle());
      expect(satir!.unitPriceKurus, 8500);
      expect(satir.discountKurus, 1000);
      expect(satir.lineTotalKurus, 7500);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('iskonto yetkisi olmayan kuryede dokunuş çizilmez', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
          .write(const SyncMetaCompanion(userRole: Value('kurye'))));

      await tester.pumpWidget(MaterialApp(
        theme: SipTheme.acik(),
        home: OrderFormScreen(db: db, writable: true, initialCustomerId: musteriId),
      ));
      await bekle(tester);
      final surucu = YeniSiparisSurucusu(tester);
      await surucu.urunEkle('Damacana');
      await surucu.sepeteGit();

      expect(surucu.kontrolPenceresiAcik, isTrue);
      expect(find.text('İskonto'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
