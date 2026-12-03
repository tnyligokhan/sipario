// Dilim 4 — Yeni sipariş adım 1 "Kime gidiyor?". Prototip karşılığı: `#composer=1`.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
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
}
