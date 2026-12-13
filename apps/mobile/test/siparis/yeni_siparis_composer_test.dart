// YENİ SİPARİŞ (Composer) — dilim 4 davranışları (2026-12-03, prototip `Composer`).
//
// Kilitlenen: tuş takımıyla adet, "Son siparişi ekle", açık sipariş uyarısının KAYDEDERKEN
// sorulması, yeni müşterinin siparişle birlikte yazılması ve mükerrer numarada "Onu seç",
// tezgâh satışında kayıttan sonra teslim penceresi, "Aynısını tekrar aç".

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/screens/orders/order_detail_screen.dart';
import 'package:sipario/screens/orders/order_form_screen.dart';
import 'package:sipario/screens/orders/siparis_kapisi.dart';

import '../support/siparis_yardimci.dart';
import '../support/yeni_siparis_surucusu.dart';

/// Tek ürünlü, tek müşterili dükkân; form ve sürücüyü kurar.
class _Kompozer {
  _Kompozer(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;
  late String urunId;
  late String musteriId;
  late final YeniSiparisSurucusu surucu = YeniSiparisSurucusu(tester);

  Future<void> kur() => tester.runAsync(() async {
        urunId = await ProductRepository(db)
            .create(name: 'Damacana 19 L', unitPriceKurus: 4500, unit: 'adet');
        musteriId = await CustomerRepository(db).create(
          name: 'Ayşe Yılmaz',
          phones: [PhoneInput(phoneE164: '+905321112233', isPrimary: true)],
        );
      });

  Future<void> eskiSiparis({int adet = 3, bool teslim = true}) => tester.runAsync(() async {
        final id = await OrderRepository(db).create(customerId: musteriId, lines: [
          LineInput(
              productId: urunId, productName: 'Damacana 19 L', unitPriceKurus: 4500, qty: adet),
        ]);
        if (teslim) await OrderRepository(db).deliver(id, paymentType: 'nakit');
      });

  Future<void> ac(Widget ekran) async {
    genisYuzey(tester);
    await tester.pumpWidget(sipKabuk(ekran));
    await akisiBekle(tester);
    await akisiBekle(tester);
  }

  Future<List<Order>> siparisler() async =>
      (await tester.runAsync(() => db.select(db.orders).get()))!;
  Future<List<OrderLine>> satirlar() async =>
      (await tester.runAsync(() => db.select(db.orderLines).get()))!;
  Future<List<Customer>> musteriler() async =>
      (await tester.runAsync(() => db.select(db.customers).get()))!;
}

void main() {
  testWidgets('tuş takımıyla adet yazılır, sıfır "Sepetten çıkar"', (tester) async {
    final k = _Kompozer(tester);
    await k.kur();
    await k.ac(OrderFormScreen(db: k.db, writable: true, initialCustomerId: k.musteriId));
    await k.surucu.urunEkle('Damacana 19 L');

    await tester.tap(find.bySemanticsLabel('Damacana 19 L adedini yaz').first);
    await k.surucu.bekle();
    await tester.tap(find.bySemanticsLabel('Temizle'));
    await tester.tap(find.bySemanticsLabel('1').last);
    await tester.tap(find.bySemanticsLabel('2').last);
    await tester.pump();
    expect(find.text('12 adet · ₺540'), findsOneWidget);
    await tester.tap(find.text('12 adet · ₺540'));
    await k.surucu.bekle();
    expect(find.text('₺540'), findsWidgets, reason: 'sepet hapı 12 adedin tutarını yazar');

    await tester.tap(find.bySemanticsLabel('Damacana 19 L adedini yaz').first);
    await k.surucu.bekle();
    await tester.tap(find.bySemanticsLabel('Temizle'));
    await tester.pump();
    await tester.tap(find.text('Sepetten çıkar'));
    await k.surucu.bekle();
    expect(find.text('Ürüne dokunun, sepete eklenir'), findsOneWidget);
    await ekraniKapat(tester);
  });

  testWidgets('"Son siparişi ekle" son siparişin kalemlerini sepete koyar', (tester) async {
    final k = _Kompozer(tester);
    await k.kur();
    await k.eskiSiparis(adet: 3);
    await k.ac(OrderFormScreen(db: k.db, writable: true, initialCustomerId: k.musteriId));

    expect(find.text('Ayşe Yılmaz genelde bunları alıyor'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Son siparişi ekle'));
    await k.surucu.bekle();
    expect(find.text('₺135'), findsWidgets, reason: '3 × ₺45');
    await ekraniKapat(tester);
  });

  testWidgets('açık sipariş uyarısı KAYDEDERKEN sorulur; Vazgeç yazmaz, Yine de oluştur yazar',
      (tester) async {
    final k = _Kompozer(tester);
    await k.kur();
    await k.eskiSiparis(teslim: false);
    await k.ac(OrderFormScreen(db: k.db, writable: true));

    await k.surucu.musteriSec('Ayşe Yılmaz');
    expect(find.text(acikSiparisUyariBasligi), findsNothing, reason: 'seçimde sorulmaz');
    await k.surucu.urunEkle('Damacana 19 L');
    await k.surucu.sepeteGit();
    await k.surucu.siparisiAc();
    expect(find.text(acikSiparisUyariBasligi), findsOneWidget);
    await tester.tap(find.text(acikSiparisVazgecEtiketi));
    await k.surucu.bekle();
    expect(await k.siparisler(), hasLength(1));

    await k.surucu.sepeteGit();
    await k.surucu.siparisiAc();
    await tester.tap(find.text(acikSiparisOnayEtiketi));
    await k.surucu.bekle(ms: 300);
    expect(await k.siparisler(), hasLength(2));
    await ekraniKapat(tester);
  });

  testWidgets('yeni müşteri siparişle BİRLİKTE yazılır; kayıtlı numarada "Onu seç" çıkar',
      (tester) async {
    final k = _Kompozer(tester);
    await k.kur();
    await k.ac(OrderFormScreen(db: k.db, writable: true));

    await tester.tap(find.bySemanticsLabel('Yeni müşteri'));
    await k.surucu.bekle();
    expect(find.text('Ad ve telefon girin'), findsOneWidget);
    final alanlar = find.byType(TextField);
    await tester.enterText(alanlar.at(0), 'Gül Tekin');
    await tester.enterText(alanlar.at(1), '0532 111 22 33');
    await k.surucu.bekle();
    expect(find.text('Onu seç'), findsOneWidget, reason: 'numara Ayşe Yılmaz\'da kayıtlı');

    await tester.enterText(alanlar.at(1), '0533 444 55 66');
    await k.surucu.bekle();
    expect(find.text('Onu seç'), findsNothing);
    await tester.tap(find.text('Ürünlere geç'));
    await k.surucu.bekle();
    expect(await k.musteriler(), hasLength(1), reason: 'kayıt sipariş açılana dek yazılmaz');

    await k.surucu.urunEkle('Damacana 19 L');
    await k.surucu.sepeteGit();
    await k.surucu.siparisiAc();
    final musteriler = await k.musteriler();
    expect(musteriler.map((m) => m.name), contains('Gül Tekin'));
    final gul = musteriler.firstWhere((m) => m.name == 'Gül Tekin');
    expect((await k.siparisler()).single.customerId, gul.id);
    await ekraniKapat(tester);
  });

  testWidgets('Bugün aramasında bulunamayan numara yeni müşteri formunu DOLU açar',
      (tester) async {
    final k = _Kompozer(tester);
    await k.kur();
    await k.ac(OrderFormScreen(db: k.db, writable: true, yeniMusteriTelefonu: '05334445566'));

    expect(find.text('Ad ve telefon girin'), findsOneWidget, reason: 'adım 1 değil form açılır');
    final telefon = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(telefon.controller?.text, contains('533'));
    expect(await k.musteriler(), hasLength(1), reason: 'form açılınca kayıt yazılmaz');
    await ekraniKapat(tester);
  });

  testWidgets('tezgâh satışı kaydedilince teslim penceresi açılır', (tester) async {
    final k = _Kompozer(tester);
    await k.kur();
    await k.ac(OrderFormScreen(db: k.db, writable: true));

    await tester.tap(find.bySemanticsLabel('Tezgâh satışı'));
    await k.surucu.bekle();
    await k.surucu.urunEkle('Damacana 19 L');
    await k.surucu.sepeteGit();
    expect(find.text('Tezgâh satışı, dükkânda teslim'), findsOneWidget);
    await k.surucu.siparisiAc();
    await k.surucu.bekle();

    expect(find.text('Teslim et'), findsWidgets, reason: 'teslim penceresi');
    expect(find.text('Önce ödeme tipini seçin'), findsOneWidget);
    expect((await k.siparisler()).single.customerId, isNull);
    await ekraniKapat(tester);
  });

  testWidgets('"Aynısını tekrar aç" teslim edilmiş siparişin kalemleriyle formu doldurur',
      (tester) async {
    final k = _Kompozer(tester);
    await k.kur();
    await k.eskiSiparis(adet: 2);
    await tester.runAsync(() async {
      await (k.db.update(k.db.syncMeta)..where((t) => t.id.equals(1)))
          .write(const SyncMetaCompanion(userRole: Value('patron')));
    });
    final id = (await k.siparisler()).single.id;
    await k.ac(OrderDetailScreen(db: k.db, orderId: id, writable: true));

    await tester.tap(find.text('Aynısını tekrar aç'));
    await k.surucu.bekle(ms: 300);
    await k.surucu.bekle();
    expect(find.byType(OrderFormScreen), findsOneWidget);
    expect(find.text('₺90'), findsWidgets, reason: '2 × ₺45 sepette');
    await ekraniKapat(tester);
  });
}
