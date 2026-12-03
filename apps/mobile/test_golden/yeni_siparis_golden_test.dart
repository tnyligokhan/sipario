// Dilim 4 — Yeni sipariş adım 1 "Kime gidiyor?". Prototip karşılığı: `#composer=1`.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/screens/orders/order_form_screen.dart';

import 'support/golden_sahnesi.dart';

/// Prototip sahnesine yakın müşteri listesi.
class _Musteriler {
  _Musteriler(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;

  Future<void> tohumla() => tester.runAsync(() async {
        final m = CustomerRepository(db);
        final s = OrderRepository(db);
        for (final (ad, adres, tel, borc) in [
          ('Hüseyin Çelik', 'Karşıyaka Mah. 4 Sk. No 7', '+905321112233', 0),
          ('Elif Şahin', 'Güzeloba Mah. 2215 Sk. No 19 D 2', '+905553189044', 9000),
          ('Kuzey Kafe', 'Işıklar Cd. No 41', '+902423241800', 98000),
          ('Selin Aksoy', 'Sinan Mah. 1103 Sk. No 14', '+905078452139', 0),
          ('Mehmet Demir', 'Lara Cd. Gül Apt. No 88 D 9', '+905052216418', 0),
          ('Derya Öztürk', 'Yeşilbahçe Mah. Portakal Çiçeği Blv. No 60', '+905461125867', 24000),
        ]) {
          final id = await m.create(
            name: ad,
            phones: [PhoneInput(phoneE164: tel, isPrimary: true)],
            addresses: [AddressInput(addressText: adres, region: 'Muratpaşa', isPrimary: true)],
          );
          await s.create(customerId: id, lines: [
            LineInput(productName: 'Damacana', unitPriceKurus: 12000, qty: 1),
          ]);
          if (borc > 0) await LedgerRepository(db).borcEkle(id, borc);
          await Future<void>.delayed(const Duration(milliseconds: 3));
        }
      });

  Future<void> bekle() async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pump();
    }
  }
}

void main() {
  testWidgets('Yeni sipariş — Kime gidiyor?', (tester) async {
    final d = _Musteriler(tester);
    await d.tohumla();
    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(OrderFormScreen(db: d.db, writable: true)));
    await d.bekle();
    await s.karsilastir('d4_kime_gidiyor');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  /// Katalog sahnesi: beş ürün, Mehmet Demir'in iki eski siparişi (genelde + son sipariş).
  Future<(AppDatabase, String)> katalogKur(WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    late String mehmet;
    await tester.runAsync(() async {
      final u = ProductRepository(db);
      final ids = <String, String>{};
      for (final (ad, fiyat) in [
        ('Damacana 19 L', 12000),
        ('Pet Su 5 L', 4500),
        ('Maden Suyu 6’lı', 9000),
        ('Ekmek', 1500),
        ('Pompa', 15000),
      ]) {
        ids[ad] = await u.create(name: ad, unitPriceKurus: fiyat, unit: 'adet');
      }
      mehmet = await CustomerRepository(db).create(
        name: 'Mehmet Demir',
        addresses: [AddressInput(addressText: 'Lara Cd. Gül Apt. No 88 D 9', isPrimary: true)],
      );
      await CustomerRepository(db).favorileriKaydet(mehmet, [ids['Damacana 19 L']!, ids['Pompa']!]);
      await CustomerRepository(db).musteriFiyatiKaydet(mehmet, ids['Damacana 19 L']!, 11000);
      for (final adet in [2, 3]) {
        final o = await OrderRepository(db).create(customerId: mehmet, lines: [
          LineInput(
              productId: ids['Damacana 19 L'], productName: 'Damacana 19 L', unitPriceKurus: 11000, qty: adet),
        ]);
        await OrderRepository(db).deliver(o, paymentType: 'nakit');
      }
    });
    return (db, mehmet);
  }

  Future<void> bekle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> bitir(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('Yeni sipariş — katalog', (tester) async {
    final (db, mehmet) = await katalogKur(tester);
    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(OrderFormScreen(db: db, writable: true, initialCustomerId: mehmet)));
    await bekle(tester);
    await s.karsilastir('d4_katalog');
    await bitir(tester);
  });

  testWidgets('Yeni sipariş — kontrol penceresi', (tester) async {
    final (db, mehmet) = await katalogKur(tester);
    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(OrderFormScreen(db: db, writable: true, initialCustomerId: mehmet)));
    await bekle(tester);
    await tester.tap(find.bySemanticsLabel('Son siparişi ekle'));
    await bekle(tester);
    await tester.tap(find.bySemanticsLabel('Pompa ekle').last);
    await bekle(tester);
    await tester.tap(find.bySemanticsLabel('Sepete git'));
    await bekle(tester);
    await s.karsilastir('d4_kontrol');
    await bitir(tester);
  });

  testWidgets('Yeni sipariş — tuş takımı', (tester) async {
    final (db, mehmet) = await katalogKur(tester);
    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(OrderFormScreen(db: db, writable: true, initialCustomerId: mehmet)));
    await bekle(tester);
    await tester.tap(find.bySemanticsLabel('Damacana 19 L ekle').last);
    await bekle(tester);
    await tester.tap(find.bySemanticsLabel('Damacana 19 L adedini yaz').first);
    await bekle(tester);
    await tester.tap(find.bySemanticsLabel('2').last);
    await tester.tap(find.bySemanticsLabel('4').last);
    await bekle(tester);
    await s.karsilastir('d4_tus_takimi');
    await bitir(tester);
  });
}
