// Sipariş ekranları (yeniden tasarım) — liste, yeni sipariş, teslim & ödeme, elle sıralama.
// Tasarım kaynağı: tasarım s-siparisler.jsx + Sipario.html `.srow*`/`.ys-*`/`.odeme-*`.
//
// DESEN: sorgu/hesap mantığı ekrandan bağımsız saf fonksiyonlarda sınanır (drift akışları
// widget-test sahte zamanında güvenilmez — Dilim 1 dersi); yalnız GÖRÜNÜM sözleşmesi ve
// dokunma akışları widget testine kalır. Widget testlerinde drift'in gerçek zamanı gerektiği
// için `tester.runAsync` kullanılır ve akışa abone DB `close()` EDİLMEZ (abone stream hata atar).

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/screens/orders/order_list_screen.dart';
import 'package:sipario/theme/components/atoms.dart';

import '../support/siparis_yardimci.dart';

/// SİPARİŞ — LİSTE ve DETAY.
///
/// DOSYA ÜÇE BÖLÜNDÜ (2026-08-17, 500 satır kuralı — 862 satırdı): yeni sipariş formu
/// `ui_siparis_form_test.dart`ta, teslim/ödeme ve elle sıralama `ui_siparis_teslim_test.dart`ta.
void main() {
  // ═════════════════════════════════════════════════════════════════════════════════════════
  // Liste satırı — CSS `.srow*` görünüm sözleşmesi
  // ═════════════════════════════════════════════════════════════════════════════════════════

  testWidgets('liste satırı: kod rozeti · müşteri · ürün dökümü · tutar · durum pili', (tester) async {
    genisYuzey(tester);
    final db = AppDatabase(NativeDatabase.memory());
    late String musteriId;
    await tester.runAsync(() async {
      musteriId = await CustomerRepository(db).create(name: 'Ayşe Yılmaz');
      final urunler = ProductRepository(db);
      // productId VERİLİR: katalog satırı serbest satırdan böyle ayrılır ve döküm "×adet" yazar.
      final damacana = await urunler.create(name: 'Damacana 19 L', unitPriceKurus: 4500);
      final bardak = await urunler.create(name: 'Bardak su', unitPriceKurus: 1250);
      await OrderRepository(db).create(customerId: musteriId, lines: [
        LineInput(
            productId: damacana,
            productName: 'Damacana 19 L',
            unitPriceKurus: 4500,
            qty: 2),
        LineInput(
            productId: bardak, productName: 'Bardak su', unitPriceKurus: 1250, qty: 1),
      ]);
    });

    await tester.pumpWidget(sipKabuk(OrderListScreen(db: db, writable: true)));
    await akisiBekle(tester);

    // Yeni arayüzde (2026-12-03, prototip `OrderCard`) kart: ad · tutar; kalemler · kod; adres;
    // alt satırda bekleme süresi. Kod yerel veritabanında YOKTUR → çizilmez (uydurma numara yok).
    expect(find.text('Ayşe Yılmaz'), findsOneWidget);
    expect(find.textContaining('#'), findsNothing);
    expect(find.text('2 × Damacana 19 L, 1 × Bardak su'), findsOneWidget);
    expect(find.text(sipPara(2 * 4500 + 1250)), findsWidgets);
    // AÇIK siparişte durum pili yok, bekleme süresi var ("Açık" zaten sekmenin adı).
    expect(find.text('yeni'), findsOneWidget, reason: 'yeni açılan sipariş 1 dk altındadır');
    expect(find.byType(SipDurumPili), findsNothing);
    // Sekme etiketi olarak "Açık" hâlâ vardır — satırda yoktur.
    expect(find.text('Açık'), findsOneWidget);

    await ekraniKapat(tester);
  });

  testWidgets('durum sekmeleri prototipin ÜÇÜDÜR — Açık, Teslim, İptal', (tester) async {
    // "Benim" 2026-07-26'da, Borçlu ve Tümü yeni arayüzle (2026-12-03, ENVANTER D.14) kalktı:
    // borçlu takibi Borçlular sayfasındadır.
    genisYuzey(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      final m = await CustomerRepository(db).create(name: 'Ayşe Yılmaz');
      await OrderRepository(db).create(customerId: m, lines: [
        LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 1),
      ]);
    });

    // Oturum sahibi verilse bile (eskiden "Benim" sekmesini açan tek kip kurye oturumuydu)
    // şerit rolden bağımsızdır — `userRole` alanı da bu temizlikle birlikte kalktı.
    await tester.pumpWidget(
        sipKabuk(OrderListScreen(db: db, writable: true, userId: 'k1')));
    await akisiBekle(tester);

    for (final yok in ['Benim', 'Borçlu', 'Tümü']) {
      expect(find.text(yok), findsNothing, reason: '$yok sekmesi kalktı');
    }
    for (final etiket in ['Açık', 'Teslim', 'İptal']) {
      expect(find.text(etiket), findsWidgets, reason: '$etiket sekmesi durmalı');
    }

    await ekraniKapat(tester);
  });

  testWidgets('KAPALI siparişin kartı teslim saatini ve ödemeyi yazar, düğme çizmez', (tester) async {
    // Prototip `OrderCard`: kapalı siparişte bekleme süresi yerine "Teslim 14:32", ödeme tipi;
    // onay ve "Kuryeye ver" yalnız açık siparişte. (Eski satırdaki dokunulabilir kurye çipi
    // kalktı: kurye değişikliği sipariş detayındadır.)
    genisYuzey(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      final m = await CustomerRepository(db).create(name: 'Ayşe Yılmaz');
      final id = await OrderRepository(db).create(customerId: m, lines: [
        LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 1),
      ]);
      await OrderRepository(db).deliver(id, paymentType: 'nakit');
    });

    await tester.pumpWidget(sipKabuk(
        OrderListScreen(db: db, writable: true, canAssign: true)));
    await akisiBekle(tester);
    await tester.tap(find.text('Teslim'));
    await akisiBekle(tester);

    expect(find.textContaining(RegExp(r'^Teslim \d\d:\d\d$')), findsOneWidget);
    expect(find.text('Nakit'), findsOneWidget);
    expect(find.text('Kuryeye ver'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('teslim et')), findsNothing);

    await ekraniKapat(tester);
  });

  testWidgets('segment filtresi listeyi süzer: Teslim sekmesi açık siparişi gizler', (tester) async {
    genisYuzey(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      final musteriId = await CustomerRepository(db).create(name: 'Ayşe Yılmaz');
      final teslimId = await OrderRepository(db).create(customerId: musteriId, lines: [
        LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 1),
      ]);
      await OrderRepository(db).deliver(teslimId, paymentType: 'nakit');
      await CustomerRepository(db).create(name: 'Mehmet Demir').then((id) =>
          OrderRepository(db).create(customerId: id, lines: [
            LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 3),
          ]));
    });

    await tester.pumpWidget(sipKabuk(OrderListScreen(db: db, writable: true)));
    await akisiBekle(tester);

    // Varsayılan sekme "Açık": yalnız Mehmet'in siparişi.
    expect(find.text('Mehmet Demir'), findsOneWidget);
    expect(find.text('Ayşe Yılmaz'), findsNothing);

    await tester.tap(find.text('Teslim'));
    await akisiBekle(tester);

    expect(find.text('Ayşe Yılmaz'), findsOneWidget);
    expect(find.text('Mehmet Demir'), findsNothing);

    await ekraniKapat(tester);
  });

  // ═════════════════════════════════════════════════════════════════════════════════════════
  // Sipariş detayı sheet'i — CSS `.sheet-tut` / `.sheet-title` / `.sheet-x`
  // ═════════════════════════════════════════════════════════════════════════════════════════

  testWidgets('detay penceresi "Sipariş" başlığıyla ve KAPAT düğmesiyle açılır', (tester) async {
    // Yeni arayüz (2026-12-03, prototip `OrderSheet`): başlık "Sipariş #kod"; kod sunucudan
    // gelir, yerel veritabanında yoktur → yalnız "Sipariş". Müşteri adı müşteri kartındadır.
    // Başlık geçmediği sürece `sipSheet` üst şeridi (ve X) hiç çizilmez.
    genisYuzey(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      final m = await CustomerRepository(db).create(name: 'Ayşe Yılmaz');
      await OrderRepository(db).create(customerId: m, lines: [
        LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 1),
      ]);
    });

    // Sheet, listeden açılır (tasarımdaki gerçek yol) — başlık liste satırından geçirilir.
    await tester.pumpWidget(sipKabuk(OrderListScreen(db: db, writable: true)));
    await akisiBekle(tester);
    await tester.tap(find.text('Ayşe Yılmaz'));
    await akisiBekle(tester);
    await akisiBekle(tester); // müşteri kartının akışları

    // Liste kartı + müşteri kartı = ad iki kez görünür.
    expect(find.text('Ayşe Yılmaz'), findsNWidgets(2));
    expect(find.text('Sipariş'), findsOneWidget);
    expect(find.text('Ürünler'), findsOneWidget, reason: 'pencere gerçekten açık');
    expect(find.bySemanticsLabel('Kapat'), findsOneWidget);

    // KAPAT düğmesi işini yapar.
    await tester.tap(find.bySemanticsLabel('Kapat'));
    await akisiBekle(tester);
    expect(find.text('Ürünler'), findsNothing);

    await ekraniKapat(tester);
  });

  // "geçmiş sipariş satırı" testi yeni arayüzle (2026-12-03) kalktı: müşterinin geçmiş
  // siparişleri detayda değil, müşteri kartına dokununca açılan müşteri sayfasındadır.


}
