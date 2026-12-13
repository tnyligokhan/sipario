// KURYEYE VER penceresi — prototip `AssignSheet` (dilim 3c, 2026-12-03).
//
// Kilitlenen davranış: kurye başına "aynı semtte" sayımı ve öneri, kuryesiz diğer siparişlerin
// toplu verilmesi ("Hepsini ver" önceden işaretler), "Kuryeden geri al".

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/orders/kuryeye_ver_sheet.dart';
import 'package:sipario/screens/orders/order_list_eylemler.dart';
import 'package:sipario/screens/orders/order_queries.dart';
import 'package:sipario/theme/app_theme.dart';

import '../support/ekran_yardimcilari.dart';

/// İki kurye, üç semtli müşteriler ve siparişler kuran fikstür.
class _AtamaTezgahi {
  _AtamaTezgahi() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;
  final Map<String, String> siparisler = {};

  Future<void> kurye(String id, String ad) => db.into(db.users).insert(
      UsersCompanion.insert(id: id, name: ad, role: 'kurye', status: 'active'));

  Future<String> siparis(String ad, String semt, {String? kurye}) async {
    final m = await CustomerRepository(db).create(
      name: ad,
      addresses: [AddressInput(addressText: '$semt Cd. No 1', region: semt, isPrimary: true)],
    );
    final id = await OrderRepository(db).create(customerId: m, lines: [
      LineInput(productName: 'Damacana', unitPriceKurus: 12000, qty: 1),
    ]);
    if (kurye != null) await OrderRepository(db).assign(id, kurye);
    siparisler[ad] = id;
    return id;
  }

  Future<OrderListItem> item(String ad) async =>
      (await watchOrders(db, OrderFilter.acik).first).firstWhere((o) => o.customerName == ad);

  Future<Order> oku(String ad) =>
      (db.select(db.orders)..where((t) => t.id.equals(siparisler[ad]!))).getSingle();
}

/// Atama akışını bir düğmeyle başlatan ekran.
class _Sahne extends StatelessWidget {
  const _Sahne({required this.t, required this.item, this.onceden = const {}});

  final _AtamaTezgahi t;
  final OrderListItem item;
  final Set<String> onceden;

  @override
  Widget build(BuildContext context) => MaterialApp(
        theme: SipTheme.acik(),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: TextButton(
                onPressed: () => siparisKuryesiniDegistir(ctx,
                    db: t.db, item: item, writable: true, onceden: onceden),
                child: const Text('aç'),
              ),
            ),
          ),
        ),
      );
}

Future<void> _ac(WidgetTester tester, Widget sahne) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(sahne);
  await tester.tap(find.text('aç'));
  await sheetAnimasyonu(tester);
  await sheetAnimasyonu(tester);
}

void main() {
  group('AtamaVerisi — semt ve öneri', () {
    test('aynı semtte işi olan kurye önerilir, diğerleri en eski önce sıralanır', () async {
      final t = _AtamaTezgahi();
      await t.kurye('k1', 'Mert Aydın');
      await t.kurye('k2', 'Emre Koç');
      await t.siparis('Yeni', 'Lara');
      await t.siparis('A', 'Lara', kurye: 'k1');
      await t.siparis('B', 'Lara', kurye: 'k1');
      await t.siparis('C', 'Kepez', kurye: 'k2');
      await t.siparis('Uzak', 'Kepez');
      await t.siparis('Yakın', 'Lara');

      final veri = await AtamaVerisi.oku(t.db, await t.item('Yeni'));
      expect(veri.siraliKisiler().first.id, 'k1');
      expect(veri.oneri(), 'k1', reason: 'iki işi aynı semtte');
      expect(veri.elindekiler('k1').where(veri.ayniSemt).length, 2);
      expect(veri.kuryesizDigerleri().map((o) => o.customerName), ['Yakın', 'Uzak'],
          reason: 'aynı semttekiler önce');
      await t.db.close();
    });
  });

  group('Kuryeye ver penceresi', () {
    testWidgets('"Hepsini ver" ile işaretli siparişler AYNI kişiye toplu yazılır',
        (tester) async {
      final t = _AtamaTezgahi();
      late OrderListItem ilk;
      await tester.runAsync(() async {
        await t.kurye('k1', 'Mert Aydın');
        await t.siparis('Ayşe', 'Lara');
        await t.siparis('Selin', 'Lara');
        ilk = await t.item('Ayşe');
      });
      await _ac(tester, _Sahne(t: t, item: ilk, onceden: {...t.siparisler.values}));

      expect(find.text('Kuryesi olmayan diğer siparişler'), findsOneWidget);
      expect(find.text('2 sipariş · ₺240'), findsOneWidget, reason: 'Selin önceden işaretli');
      await tester.tap(find.bySemanticsLabel("Mert'e ver"));
      await sheetAnimasyonu(tester);

      late Order a, s;
      await tester.runAsync(() async {
        a = await t.oku('Ayşe');
        s = await t.oku('Selin');
      });
      expect(a.assignedUserId, 'k1');
      expect(s.assignedUserId, 'k1');
      expect(find.text("2 sipariş Mert'e verildi"), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('kuryedeki siparişte "Kuryeden geri al" atamayı kaldırır', (tester) async {
      final t = _AtamaTezgahi();
      late OrderListItem item;
      await tester.runAsync(() async {
        await t.kurye('k1', 'Mert Aydın');
        await t.siparis('Ayşe', 'Lara', kurye: 'k1');
        item = await t.item('Ayşe');
      });
      await _ac(tester, _Sahne(t: t, item: item));

      expect(find.text('Kim götürecek'), findsWidgets);
      expect(find.text('Şu an onda'), findsOneWidget);
      expect(find.bySemanticsLabel('Zaten Mert götürüyor'), findsOneWidget,
          reason: 'değişiklik yokken düğme pasif ve bunu söyler');
      await tester.tap(find.text('Kuryeden geri al'));
      await sheetAnimasyonu(tester);

      late Order a;
      await tester.runAsync(() async => a = await t.oku('Ayşe'));
      expect(a.assignedUserId, isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
