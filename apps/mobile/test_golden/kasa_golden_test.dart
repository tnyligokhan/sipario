// Dilim 6 — Kasa. Prototip karşılıkları: `#tab=kasa` ve `#tab=kasa&scroll=850/1700/2600`.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/gider_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/day_end_screen.dart';
import 'package:sipario/screens/shell/alt_nav.dart';
import 'package:sipario/theme/components/atoms.dart';

import 'support/golden_sahnesi.dart';

/// Prototipteki güne benzeyen bir bayi: iki kurye, teslimler, açık siparişler, giderler.
class KasaDukkani {
  KasaDukkani(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;

  Future<void> tohumla() => tester.runAsync(() async {
        for (final (id, ad) in [('p1', 'Hasan Yıldız'), ('c1', 'Mert Aydın'), ('c2', 'Emre Koç')]) {
          await db.into(db.users).insert(UsersCompanion.insert(
              id: id, name: ad, role: id == 'p1' ? 'patron' : 'kurye', status: 'active'));
        }
        final musteri = CustomerRepository(db);
        final siparis = OrderRepository(db);
        var n = 0;
        Future<String> yeni(String urun, int fiyat, int adet) async => siparis.create(
              customerId: await musteri.create(name: 'Müşteri ${++n}'),
              lines: [LineInput(productName: urun, unitPriceKurus: fiyat, qty: adet)],
            );
        Future<void> teslim(String urun, int fiyat, int adet, String odeme, String? kurye) async {
          final oid = await yeni(urun, fiyat, adet);
          if (kurye != null) await siparis.assign(oid, kurye);
          await siparis.deliver(oid,
              paymentType: odeme,
              collectedByUserId: kurye,
              tahsilKurus: odeme == 'veresiye' ? 0 : fiyat * adet);
        }

        await teslim('Damacana 19 L', 9000, 2, 'nakit', 'c1');
        await teslim('Damacana 19 L', 9000, 1, 'nakit', 'c1');
        await teslim('Pet şişe 0,5 L', 1500, 6, 'kart', null);
        await teslim('Damacana 19 L', 9000, 5, 'nakit', null);
        await teslim('Tüp 12 kg', 18000, 1, 'havale', null);
        await teslim('Damacana 19 L', 9000, 1, 'veresiye', null);
        for (var i = 0; i < 4; i++) {
          await yeni('Damacana 19 L', 9000, 1 + i % 2);
        }
        await siparis.cancel(await yeni('Tüp 12 kg', 18000, 1));
        await GiderRepository(db).ekle(kurus: 45000, aciklama: 'Yakıt', harcayanId: 'p1');
        await GiderRepository(db).ekle(kurus: 13000, aciklama: 'Yemek', harcayanId: 'p1');
      });

  Widget kasa() => Scaffold(
        body: SipMeshZemin(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: DayEndScreen(
                    db: db,
                    rol: 'patron',
                    kullaniciId: 'p1',
                    onMenu: () {},
                    basHarf: 'HY',
                    onSiparisler: () {},
                  ),
                ),
                SipAltNav(aktif: SipSekme.gunSonu, onSec: (_) {}, onEkle: () {}, acikSiparis: 4),
              ],
            ),
          ),
        ),
      );

  Future<void> bekle({int tur = 8}) async {
    for (var i = 0; i < tur; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pump();
    }
  }
}

void main() {
  Future<void> cek(WidgetTester tester, String ad,
      {double kaydir = 0, Future<void> Function(KasaDukkani)? sonra}) async {
    final d = KasaDukkani(tester);
    await d.tohumla();
    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(d.kasa()));
    await d.bekle();
    if (kaydir > 0) {
      await tester.drag(find.byType(ListView).first, Offset(0, -kaydir));
      await d.bekle(tur: 3);
      await tester.pump(const Duration(seconds: 1));
    }
    if (sonra != null) {
      await sonra(d);
      await d.bekle();
      await tester.pump(const Duration(seconds: 1));
    }
    await s.karsilastir(ad);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('Kasa — üst', (tester) async => cek(tester, 'd6_kasa1'));
  testWidgets('Kasa — kapatmadan önce', (tester) async => cek(tester, 'd6_kasa2', kaydir: 700));
  testWidgets('Kasa — özet', (tester) async => cek(tester, 'd6_kasa3', kaydir: 1400));
  testWidgets('Kasa — giderler', (tester) async => cek(tester, 'd6_kasa4', kaydir: 2200));
  testWidgets('Kasa — gider ekle', (tester) async => cek(tester, 'd6_gider', kaydir: 2200,
      sonra: (d) => tester.tap(find.widgetWithText(SipButon, 'Gider ekle'))));
  testWidgets('Kasa — Giderler sayfası', (tester) async => cek(tester, 'd6_giderler', kaydir: 1900,
      sonra: (d) => tester.tap(find.text('Tümü'))));
  testWidgets('Kasa — gider ayrıntısı', (tester) async => cek(tester, 'd6_gider_detay', kaydir: 1900,
      sonra: (d) => tester.tap(find.text('Yakıt'))));
}
