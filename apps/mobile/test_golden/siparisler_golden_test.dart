// Dilim 3 — Siparişler ekranı. Prototip karşılığı: `#tab=orders`.
//
// ⚠️ Bekleme süreleri gerçek saatten gelir; ayrı dakikada koşunca küçük piksel farkı normaldir.
// Karşılaştırma gözle yapılır, takım CI'a girmez.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/screens/orders/order_list_screen.dart';
import 'package:sipario/screens/shell/alt_nav.dart';
import 'package:sipario/theme/components/atoms.dart';

import 'support/golden_sahnesi.dart';

/// Örnek dükkân: iki kurye, biri kuryesiz dört açık sipariş.
class _SiparisDukkani {
  _SiparisDukkani(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;

  Future<void> tohumla() => tester.runAsync(() async {
        for (final (id, ad) in [('k1', 'Mert Aydın'), ('k2', 'Emre Koç')]) {
          await db.into(db.users).insert(
              UsersCompanion.insert(id: id, name: ad, role: 'kurye', status: 'active'));
        }
        final musteri = CustomerRepository(db);
        final siparis = OrderRepository(db);
        final urun = await ProductRepository(db).create(name: 'Damacana', unitPriceKurus: 12000);
        Future<String> ac(String ad, String adres, int adet, {String? kurye}) async {
          final m = await musteri.create(
            name: ad,
            addresses: [AddressInput(addressText: adres, region: 'Muratpaşa', isPrimary: true)],
          );
          final id = await siparis.create(customerId: m, lines: [
            LineInput(
                productId: urun, productName: 'Damacana', unitPriceKurus: 12000, qty: adet),
          ]);
          if (kurye != null) await siparis.assign(id, kurye);
          return id;
        }

        await ac('Mehmet Demir', 'Lara Cd. Gül Apt. No 8 D 9', 2);
        await ac('Kuzey Kafe', 'Işıklar Cd. No 41', 6, kurye: 'k1');
        await ac('Selin Aksoy', 'Sinan Mah. 1103 Sk. No 14', 3, kurye: 'k1');
        await ac('Hüseyin Çelik', 'Karşıyaka Mah. 4 Sk. No 7', 1, kurye: 'k2');
      });

  Widget ekran() => Scaffold(
        body: SipMeshZemin(
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Positioned.fill(
                  child: OrderListScreen(
                    db: db,
                    writable: true,
                    canAssign: true,
                    userId: 'p1',
                    onMenu: () {},
                    basHarf: 'HY',
                  ),
                ),
                Positioned(left: 0, right: 0, bottom: 0, child: SipAltNav(aktif: SipSekme.siparis, onSec: (_) {}, onEkle: () {}, acikSiparis: 4)),
              ],
            ),
          ),
        ),
      );

  Future<void> bekle() async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pump();
    }
  }
}

void main() {
  testWidgets('Siparişler — kuryeye göre gruplar', (tester) async {
    final d = _SiparisDukkani(tester);
    await d.tohumla();
    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(d.ekran()));
    await d.bekle();
    await s.karsilastir('d3_siparisler');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Sipariş detayı — kuryedeki sipariş', (tester) async {
    final d = _SiparisDukkani(tester);
    await d.tohumla();
    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(d.ekran()));
    await d.bekle();
    await tester.tap(find.text('Kuzey Kafe'));
    await d.bekle();
    await d.bekle();
    await tester.pump(const Duration(seconds: 1));
    await s.karsilastir('d3_siparis_detay');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  Future<void> pencere(WidgetTester tester, Finder dokun, String ad) async {
    final d = _SiparisDukkani(tester);
    await d.tohumla();
    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(d.ekran()));
    await d.bekle();
    await tester.tap(dokun);
    await d.bekle();
    await d.bekle();
    await tester.pump(const Duration(seconds: 1));
    await s.karsilastir(ad);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('Kuryeye ver penceresi', (tester) async {
    await pencere(tester, find.text('Kuryeye ver'), 'd3_kuryeye_ver');
  });

  testWidgets('Teslim et penceresi', (tester) async {
    await pencere(tester, find.bySemanticsLabel(RegExp('teslim et')).first, 'd3_teslim_et');
  });
}
