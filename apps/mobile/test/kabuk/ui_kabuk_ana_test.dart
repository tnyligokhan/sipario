// BUGÜN EKRANI testleri — prototip `HomeScreen` (docs/tasarim/sipario-v2.html).
//
// Dilim 2'de (2026-12-03) eski ana ekranın sözleşmeleri (dört bento, "Ekip Çağrıları" düğmesi,
// "Son aktivite", senkron çipi metinleri) prototip lehine kaldırıldı (ENVANTER D.9). Bu dosya
// yeni ekranın DAVRANIŞINI kilitler: rakamların gerçek veriden gelmesi, dokunuşların doğru
// yere gitmesi, aramanın ve kart şeridinin çalışması.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/auth/session.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/call_log_repository.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/ana_ekran/ana_ekran.dart';
import 'package:sipario/screens/shell/home_shell.dart';
import 'package:sipario/screens/shell/alt_nav.dart';
import 'package:sipario/screens/shell/bugun_ozeti.dart';
import 'package:sipario/sync/sync_service.dart';

import '../support/kabuk_yardimcilari.dart';

/// Bugün ekranını tek başına kuran ve geri çağrımları kaydeden fikstür.
class _BugunOrtami {
  _BugunOrtami(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;
  final List<SipSekme> sekmeler = [];
  final List<String> acilanSiparisler = [];
  final List<String> musteriyleSiparis = [];
  final List<BugunSiparis> teslimler = [];
  final List<String> yeniMusteriyle = [];

  /// true ise "yeni müşteriyle sipariş" ayrı geri çağrımı bağlanır (dilim 4: form dolu açılır).
  bool doluAcilis = false;
  int borclular = 0;
  int yeniSiparis = 0;
  int cagrilar = 0;
  int senkron = 0;

  Future<String> musteri(String ad, {String? telefon, int borcKurus = 0}) async {
    late String id;
    await tester.runAsync(() async {
      id = await CustomerRepository(db).create(
        name: ad,
        phones: telefon == null ? const [] : [PhoneInput(phoneE164: telefon, isPrimary: true)],
      );
      if (borcKurus > 0) await LedgerRepository(db).borcEkle(id, borcKurus);
    });
    return id;
  }

  Future<String> siparis(String musteriId, {int fiyatKurus = 4500}) async {
    late String id;
    await tester.runAsync(() async {
      id = await OrderRepository(db).create(
        customerId: musteriId,
        lines: [LineInput(productName: 'Damacana', unitPriceKurus: fiyatKurus, qty: 1)],
      );
    });
    return id;
  }

  Future<void> teslim(String siparisId) =>
      tester.runAsync(() => OrderRepository(db).deliver(siparisId, paymentType: 'nakit'));

  Future<void> kur() async {
    await ekranaKoy(
        tester,
        AnaEkran(
          db: db,
          sahipAdi: 'Mehmet Usta',
          onMenu: () {},
          onSekme: sekmeler.add,
          onCagrilar: () => cagrilar++,
          onArama: (_) {},
          onSiparisAc: acilanSiparisler.add,
          onBorclular: () => borclular++,
          onBildirimler: () {},
          onGorev: (_) {},
          onMusteriyleSiparis: musteriyleSiparis.add,
          onYeniSiparis: () => yeniSiparis++,
          onYeniMusteriyleSiparis: doluAcilis ? yeniMusteriyle.add : null,
          onTeslim: teslimler.add,
          onSenkron: () => senkron++,
        ),
      );
    await bekle();
  }

  /// Okuma modeli birkaç ardışık sorgudan oluşur; gerçek zamanı birkaç tur ilerletir.
  Future<void> bekle() async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pump();
    }
  }
}

void main() {
  group('Bugün — bento', () {
    testWidgets('selam, dört kutu ve rakamlar gerçek veriden', (tester) async {
      final o = _BugunOrtami(tester);
      final ayse = await o.musteri('Ayşe Yılmaz', borcKurus: 5000);
      final ilk = await o.siparis(ayse);
      await o.siparis(ayse);
      await o.siparis(ayse);
      await o.teslim(ilk);
      await o.kur();

      expect(find.text('Merhaba, Mehmet'), findsOneWidget);
      for (final etiket in ['Açık sipariş', 'Kasadaki nakit', 'Bugünkü ciro', 'Alacak']) {
        expect(find.text(etiket), findsOneWidget, reason: '$etiket kutusu yok');
      }
      // 3 sipariş − 1 teslim = 2 açık, tutarları ₺90.
      expect(find.text('2'), findsWidgets);
      expect(find.text('₺90'), findsOneWidget);
      // Ciro = teslim edilen sipariş (₺45), kasadaki nakit de ₺45 (nakit teslim).
      // İki açık sipariş kartı (₺45 × 2) + ciro + kasadaki nakit.
      expect(find.text('₺45'), findsNWidgets(4));
      expect(find.text('1 teslim'), findsOneWidget);
      expect(find.text('₺50'), findsOneWidget, reason: 'alacak elle yazılan borçtur');
      expect(find.text('1 müşteride'), findsOneWidget);
      await kapat(tester);
    });

    testWidgets('kutular doğru yere gider', (tester) async {
      final o = _BugunOrtami(tester);
      await o.kur();
      await tester.tap(find.text('Açık sipariş'));
      await tester.tap(find.text('Kasadaki nakit'));
      await tester.tap(find.text('Alacak'));
      await tester.pump();
      expect(o.sekmeler, [SipSekme.siparis, SipSekme.gunSonu]);
      expect(o.borclular, 1);
      await kapat(tester);
    });

    testWidgets('açık sipariş yokken "Bekleyen yok" ve boş şerit', (tester) async {
      final o = _BugunOrtami(tester);
      await o.kur();
      expect(find.text('Bekleyen yok'), findsOneWidget);
      expect(find.text('Açık sipariş yok'), findsOneWidget);
      await kapat(tester);
    });
  });

  group('Bugün — aktif sipariş şeridi', () {
    testWidgets('kart siparişi açar, onay düğmesi teslime gönderir', (tester) async {
      final o = _BugunOrtami(tester);
      final id = await o.siparis(await o.musteri('Kuzey Kafe'));
      await o.kur();

      expect(find.text('Kuzey Kafe'), findsWidgets);
      await tester.tap(find.text('1 × Damacana'));
      await tester.pump();
      expect(o.acilanSiparisler, [id]);

      await tester.tap(find.bySemanticsLabel(RegExp('teslim et')));
      await tester.pump();
      expect(o.teslimler.single.id, id);
      await kapat(tester);
    });
  });

  group('Bugün — arama', () {
    testWidgets('kayıtlı müşteri "Sipariş" ile seçilir', (tester) async {
      final o = _BugunOrtami(tester);
      final ayse = await o.musteri('Ayşe Yılmaz', telefon: '+905321112233');
      await o.kur();
      await tester.enterText(find.byType(TextField).first, 'Ayşe');
      await o.bekle();
      await tester.tap(find.text('Sipariş'));
      await tester.pump();
      expect(o.musteriyleSiparis, [ayse]);
      await kapat(tester);
    });

    testWidgets('bulunamayan aramada yeni müşteriyle sipariş önerilir', (tester) async {
      final o = _BugunOrtami(tester);
      await o.kur();
      await tester.enterText(find.byType(TextField).first, 'Zeynep');
      await o.bekle();
      expect(find.textContaining('kayıtlı değil'), findsOneWidget);
      await tester.tap(find.textContaining('Yeni müşteriyle sipariş aç'));
      await tester.pump();
      expect(o.yeniSiparis, 1);
      await kapat(tester);
    });
  });

  group('Bugün — yeni müşteriyle sipariş (dilim 4)', () {
    testWidgets('bulunamayan arama metni yeni sipariş formuna TAŞINIR', (tester) async {
      final o = _BugunOrtami(tester)..doluAcilis = true;
      await o.kur();
      await tester.enterText(find.byType(TextField).first, 'Zeynep Kaya');
      await o.bekle();
      await tester.tap(find.textContaining('Yeni müşteriyle sipariş aç'));
      await tester.pump();
      expect(o.yeniMusteriyle, ['Zeynep Kaya']);
      expect(o.yeniSiparis, 0, reason: 'boş form değil, dolu form açılır');
      await kapat(tester);
    });
  });

  group('Bugün — son arama ve cevapsızlar', () {
    testWidgets('son arama kartı müşteriyle sipariş açar', (tester) async {
      final o = _BugunOrtami(tester);
      final ayse = await o.musteri('Ayşe Yılmaz', telefon: '+905321112233');
      await tester.runAsync(() => CallLogRepository(o.db)
          .log(phoneE164: '+905321112233', direction: CallDirection.incoming));
      await o.kur();
      expect(find.textContaining('Son arama ·'), findsOneWidget);
      await tester.tap(find.text('Sipariş aç'));
      await tester.pump();
      expect(o.musteriyleSiparis, [ayse]);
      await kapat(tester);
    });

    testWidgets('geri aranmamış cevapsız arama satırı çağrı geçmişine gider', (tester) async {
      final o = _BugunOrtami(tester);
      await tester.runAsync(() => CallLogRepository(o.db)
          .log(phoneE164: '+905559998877', direction: CallDirection.missed));
      await o.kur();
      await tester.tap(find.text('1 cevapsız arama geri aranmayı bekliyor'));
      await tester.pump();
      expect(o.cagrilar, 1);
      await kapat(tester);
    });

    testWidgets('bulut düğmesi bağlantı penceresini ister', (tester) async {
      final o = _BugunOrtami(tester);
      await o.kur();
      await tester.tap(find.bySemanticsLabel('Senkron durumu'));
      await tester.pump();
      expect(o.senkron, 1);
      await kapat(tester);
    });
  });

  group('Kabuk açılış sekmesi', () {
    testWidgets('uygulama BUGÜN ekranıyla açılır', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await ekranaKoy(
        tester,
        HomeShell(
          db: db,
          session: Session(db),
          sync: SyncService(db), // start() çağrılmaz: ağ/timer yok
          onLoggedOut: () {},
        ),
      );

      expect(find.byType(AnaEkran), findsOneWidget, reason: 'açılış sekmesi Bugün olmalı');
      expect(find.text('Bugün'), findsOneWidget, reason: 'seçili sekme etiketini yazar');
      expect(find.text('Sipariş'), findsNothing);

      await kapat(tester);
    });
  });
}
