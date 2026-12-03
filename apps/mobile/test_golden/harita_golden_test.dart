// Dilim 3d — Sipariş haritası. Prototip karşılığı: `#page=map`.
//
// Gerçek harita motoru (Yandex) testte çizilemez. Zemin düz kâğıt rengidir; pinler ÜRETİMDEKİ
// kapsül çizimiyle (`DurakKapsulu`) basit bir enlem/boylam izdüşümüne yerleştirilir. Golden'ın
// sınadığı şey haritanın ÜSTÜNDEKİ katmandır: başlık, düğmeler, lejant, kart rayı ve pin dili.

import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/screens/orders/harita_durak_kapsulu.dart';
import 'package:sipario/screens/orders/harita_icerigi.dart';
import 'package:sipario/screens/orders/harita_tuvali.dart';
import 'package:sipario/screens/orders/siparis_harita.dart';

import 'support/golden_sahnesi.dart';

/// Golden zemini: kâğıt rengi düz alan + durakların kapsülleri.
class _GoldenTuvali extends StatelessWidget {
  const _GoldenTuvali(this.ayar);

  final HaritaTuvaliAyari ayar;

  @override
  Widget build(BuildContext context) {
    final duraklar = ayar.icerik.duraklar;
    return LayoutBuilder(builder: (context, kisit) {
      final pay = ayar.kenarBoslugu;
      final enlemler = [for (final d in duraklar) d.nokta.lat];
      final boylamlar = [for (final d in duraklar) d.nokta.lng];
      double oran(double v, List<double> l) {
        final a = l.reduce((x, y) => x < y ? x : y), b = l.reduce((x, y) => x > y ? x : y);
        return b == a ? 0.5 : (v - a) / (b - a);
      }

      final w = kisit.maxWidth - pay.horizontal, h = kisit.maxHeight - pay.vertical;
      return Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: Color(0xFFE9E4D8))),
          for (final d in duraklar)
            _Kapsul(
              d: d,
              x: pay.left + oran(d.nokta.lng, boylamlar) * w,
              y: pay.top + (1 - oran(d.nokta.lat, enlemler)) * h,
            ),
        ],
      );
    });
  }
}

class _Kapsul extends StatelessWidget {
  const _Kapsul({required this.d, required this.x, required this.y});

  final DurakIsareti d;
  final double x, y;

  @override
  Widget build(BuildContext context) {
    final k = DurakKapsulu(
      dolgu: d.renk ?? Colors.black,
      dpr: 1,
      kod: d.kod,
      sira: d.siraGoster ? d.no : null,
      secili: d.secili,
    );
    return Positioned(
      left: x - k.capa.x * k.genislik,
      top: y - k.capa.y * k.yukseklik,
      child: FutureBuilder<ui.Image>(
        future: k.ciz(),
        builder: (context, snap) => SizedBox(
          width: k.genislik,
          height: k.yukseklik,
          child: snap.hasData ? RawImage(image: snap.data) : null,
        ),
      ),
    );
  }
}

void main() {
  testWidgets('Sipariş haritası — kuryesiz, kuryede ve kart rayı', (tester) async {
    final eski = haritaTuvaliUret;
    haritaTuvaliUret = _GoldenTuvali.new;
    addTearDown(() => haritaTuvaliUret = eski);

    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      for (final (id, ad) in [('k1', 'Mert Aydın'), ('k2', 'Emre Koç')]) {
        await db.into(db.users).insert(
            UsersCompanion.insert(id: id, name: ad, role: 'kurye', status: 'active'));
      }
      final urun = await ProductRepository(db).create(name: 'Damacana', unitPriceKurus: 12000);
      final siparis = OrderRepository(db);
      var kod = 1042;
      for (final (ad, adres, lat, lng, adet, kurye) in [
        ('Mehmet Demir', 'Lara Cd. Gül Apt. No 8 D 9', 36.858, 30.760, 2, null),
        ('Kuzey Kafe', 'Işıklar Cd. No 41', 36.884, 30.705, 6, 'k1'),
        ('Selin Aksoy', 'Sinan Mah. 1103 Sk. No 14', 36.892, 30.690, 3, 'k1'),
        ('Hüseyin Çelik', 'Karşıyaka Mah. 4 Sk. No 7', 36.900, 30.735, 1, 'k2'),
      ]) {
        final m = await CustomerRepository(db).create(
          name: ad,
          addresses: [
            AddressInput(
                addressText: adres, region: 'Muratpaşa', lat: lat, lng: lng, isPrimary: true),
          ],
        );
        final id = await siparis.create(customerId: m, lines: [
          LineInput(productId: urun, productName: 'Damacana', unitPriceKurus: 12000, qty: adet),
        ]);
        if (kurye != null) await siparis.assign(id, kurye);
        // Sunucunun verdiği sipariş numarası (prototipteki #1043 gibi).
        kod++;
        await (db.update(db.orders)..where((t) => t.id.equals(id)))
            .write(OrdersCompanion(code: Value(kod)));
      }
    });

    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(SiparisHaritaEkrani(db: db, writable: true, canAssign: true)));
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pump();
    }
    await s.karsilastir('d3_harita');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });
}
