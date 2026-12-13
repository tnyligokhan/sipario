// Sipariş ekranları (yeniden tasarım) — liste, yeni sipariş, teslim & ödeme, elle sıralama.
// Tasarım kaynağı: tasarım s-siparisler.jsx + Sipario.html `.srow*`/`.ys-*`/`.odeme-*`.
//
// DESEN: sorgu/hesap mantığı ekrandan bağımsız saf fonksiyonlarda sınanır (drift akışları
// widget-test sahte zamanında güvenilmez — Dilim 1 dersi); yalnız GÖRÜNÜM sözleşmesi ve
// dokunma akışları widget testine kalır. Widget testlerinde drift'in gerçek zamanı gerektiği
// için `tester.runAsync` kullanılır ve akışa abone DB `close()` EDİLMEZ (abone stream hata atar).

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/screens/orders/order_form_screen.dart';
import 'package:sipario/theme/components/atoms.dart';

import '../support/siparis_yardimci.dart';
import '../support/yeni_siparis_surucusu.dart';

/// SİPARİŞ — YENİ SİPARİŞ FORMU (müşteri seçimi · katalog · serbest satır · salt-okunur).
///
/// Bölme gerekçesi: `ui_siparis_test.dart` başlığı.
void main() {
  // ═════════════════════════════════════════════════════════════════════════════════════════
  // Yeni sipariş — sepet toplamı ve serbest satır
  // ═════════════════════════════════════════════════════════════════════════════════════════

  testWidgets('adım 1 "Kime gidiyor?": Yeni müşteri + Tezgâh satışı kartları; satırda telefon + adres',
      (tester) async {
    // Yeni arayüz (2026-12-03, prototip `Composer`, ENVANTER D.19): tezgâh satışı kartı GERİ
    // GELDİ (2026-07-26'daki kaldırma kararı değişti); veresiye müşterisiz yazılamaz kuralı
    // teslimde kalır.
    genisYuzey(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await CustomerRepository(db).create(
        name: 'Ayşe Yılmaz',
        phones: [PhoneInput(phoneE164: '+905321234567', isPrimary: true)],
        addresses: [
          AddressInput(
              addressText: 'Atatürk Cad. No:5', region: 'Merkez', isPrimary: true),
        ],
      );
    });

    await tester.pumpWidget(sipKabuk(OrderFormScreen(db: db, writable: true)));
    await akisiBekle(tester);

    expect(find.text('Kime gidiyor?'), findsOneWidget);
    expect(find.bySemanticsLabel('Yeni müşteri'), findsOneWidget);
    expect(find.bySemanticsLabel('Tezgâh satışı'), findsOneWidget);
    expect(find.text('Son sipariş verenler'), findsOneWidget);
    expect(find.text('Sipariş kaydedildikten sonra müşteri değiştirilemez.'), findsNothing,
        reason: 'tasarımda olmayan yardımcı metin kaldırıldı');

    // CSS `.mrow-tel` + `.mrow-adres` — ad tek başına yeterli değil (aynı adlı iki müşteri).
    expect(find.textContaining(sipTelefon('+905321234567')), findsOneWidget);
    expect(find.text('Atatürk Cad. No:5, Merkez'), findsOneWidget);

    // Tezgâh satışı kartı müşterisiz kalemler adımına geçer.
    await tester.tap(find.bySemanticsLabel('Tezgâh satışı'));
    await akisiBekle(tester);
    expect(find.text('Tezgâh satışı'), findsWidgets, reason: 'başlık altı tezgâh satışını yazar');
    expect(find.text('Kime gidiyor?'), findsNothing);

    await ekraniKapat(tester);
  });

  testWidgets('kontrol penceresi teslim ADRESİNİ ve satırın adet × fiyatını gösterir',
      (tester) async {
    // Yeni arayüz (2026-12-03, prototip `Composer`): eski 3. adımın yerinde "Siparişi kontrol
    // et" penceresi; başlık altı "Ad, adres" ("doğru kapı" sorusu). Para teslimde konuşulur.
    genisYuzey(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await ProductRepository(db)
          .create(name: 'Damacana 19 L', unitPriceKurus: 4500, unit: 'koli');
      await CustomerRepository(db).create(
        name: 'Ayşe Yılmaz',
        phones: [PhoneInput(phoneE164: '+905321234567', isPrimary: true)],
        addresses: [
          AddressInput(
              addressText: 'Atatürk Cad. No:5', region: 'Merkez', isPrimary: true),
        ],
      );
    });

    await tester.pumpWidget(sipKabuk(OrderFormScreen(db: db, writable: true)));
    await akisiBekle(tester);
    final s = YeniSiparisSurucusu(tester);
    await s.musteriSec('Ayşe Yılmaz');
    await s.urunEkle('Damacana 19 L');
    await s.sepeteGit();

    expect(s.kontrolPenceresiAcik, isTrue);
    expect(find.text('Ayşe Yılmaz, Atatürk Cad. No:5, Merkez'), findsOneWidget);
    expect(find.text('1 × ${sipPara(4500)} = ${sipPara(4500)}'), findsOneWidget);

    await ekraniKapat(tester);
  });


  testWidgets('katalogdan ürün eklenip adet artırılınca alt toplam doğru hesaplanır', (tester) async {
    genisYuzey(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await ProductRepository(db)
          .create(name: 'Damacana 19 L', unitPriceKurus: 4500, unit: 'adet');
      await CustomerRepository(db).create(name: 'Ayşe Yılmaz');
    });

    await tester.pumpWidget(sipKabuk(OrderFormScreen(db: db, writable: true)));
    await akisiBekle(tester);
    final s = YeniSiparisSurucusu(tester);
    await s.musteriSec('Ayşe Yılmaz');
    // Satıra dokunmak bir adet ekler; satır eksi / adet / artı düğmelerine döner.
    await s.urunEkle('Damacana 19 L');
    await s.urunEkle('Damacana 19 L');
    expect(find.bySemanticsLabel('Damacana 19 L adedini yaz'), findsWidgets);
    // Alttaki "Sepete git" hapı toplamı yazar.
    expect(find.text(sipPara(2 * 4500)), findsWidgets);

    // Kontrol penceresinde bir kez daha artır → 3 adet.
    await s.sepeteGit();
    await tester.tap(find.bySemanticsLabel('Damacana 19 L ekle').last);
    await s.bekle();
    expect(find.text(sipPara(3 * 4500)), findsWidgets);

    await ekraniKapat(tester);
  });


  testWidgets('serbest satır toplama girer ve OrderLines\'a isCustom=true yazılır', (tester) async {
    genisYuzey(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await ProductRepository(db)
          .create(name: 'Damacana 19 L', unitPriceKurus: 4500, unit: 'adet');
      await CustomerRepository(db).create(name: 'Ayşe Yılmaz');
    });

    await tester.pumpWidget(sipKabuk(OrderFormScreen(db: db, writable: true)));
    await akisiBekle(tester);
    await YeniSiparisSurucusu(tester).musteriSec('Ayşe Yılmaz');
    final surucu = YeniSiparisSurucusu(tester);
    await surucu.urunEkle('Damacana 19 L');

    // Serbest satır: 150 ₺ nakliye (katalogun altındaki "Katalogda olmayan iş ekle").
    await tester.tap(find.text('Katalogda olmayan iş ekle'));
    await akisiBekle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Ör. nakliye, montaj, ek iş'), 'Nakliye');
    await tester.enterText(find.widgetWithText(TextField, '0'), '150');
    await tester.pump();
    await tester.tap(find.text('Ekle'));
    await akisiBekle(tester);

    // Serbest satır toplama DAHİL (4500 + 15000 kuruş).
    expect(find.text(sipPara(4500 + 15000)), findsWidgets);
    await surucu.sepeteGit();
    expect(find.text('tek seferlik · ${sipPara(15000)}'), findsOneWidget);

    // Kaydet → DB'de satırın isCustom bayrağı açık olmalı.
    await surucu.siparisiAc();

    late List<OrderLine> satirlar;
    await tester.runAsync(() async {
      satirlar = await db.select(db.orderLines).get();
    });
    final serbest = satirlar.firstWhere((l) => l.productName == 'Nakliye');
    expect(serbest.isCustom, isTrue,
        reason: 'serbest satır AÇIK bayrakla yazılır — productId null olması yeterli ayırt edici değil');
    expect(serbest.productId, isNull);
    expect(serbest.lineTotalKurus, 15000);
    final katalog = satirlar.firstWhere((l) => l.productName == 'Damacana 19 L');
    expect(katalog.isCustom, isFalse, reason: 'katalog satırı serbest DEĞİL');

    await ekraniKapat(tester);
  });

  testWidgets('salt-okunur kipte sipariş kaydedilemez (mağaza/abonelik kuralı)', (tester) async {
    genisYuzey(tester);
    final db = AppDatabase(NativeDatabase.memory());
    late String musteriId;
    await tester.runAsync(() async {
      await ProductRepository(db)
          .create(name: 'Damacana 19 L', unitPriceKurus: 4500, unit: 'adet');
      musteriId = await CustomerRepository(db).create(name: 'Ayşe Yılmaz');
    });

    await tester.pumpWidget(
        sipKabuk(OrderFormScreen(db: db, initialCustomerId: musteriId, writable: false)));
    await akisiBekle(tester);
    await akisiBekle(tester);

    final s = YeniSiparisSurucusu(tester);
    expect(find.text('Aboneliğiniz sona erdiği için yeni kayıt eklenemiyor'), findsOneWidget);
    await s.urunEkle('Damacana 19 L');
    await s.sepeteGit();
    await s.siparisiAc();

    late int siparisSayisi;
    await tester.runAsync(() async {
      siparisSayisi = (await db.select(db.orders).get()).length;
    });
    expect(siparisSayisi, 0, reason: 'salt-okunur kipte hiçbir sipariş yazılmamalı');

    await ekraniKapat(tester);
  });


}
