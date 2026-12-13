// YENİ SİPARİŞ ADIM 1 — "Kime gidiyor?" (prototip `Composer`, dilim 4, 2026-12-03).
//
// Kilitlenen: arama boşken liste EN SON SİPARİŞ VERENİ üste alır; açık siparişi olan müşteride
// "N açık", borçluda borç tutarı yazar; tezgâh satışı müşterisiz kayıt açar.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/orders/order_form_screen.dart';

import '../support/siparis_yardimci.dart';

/// Üç müşterili dükkân: biri eski, biri yeni sipariş vermiş, biri hiç vermemiş.
class _Dukkan {
  _Dukkan() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;

  Future<void> kur() async {
    final musteri = CustomerRepository(db);
    final siparis = OrderRepository(db);
    final hic = await musteri.create(name: 'Hiç Vermeyen');
    final eski = await musteri.create(name: 'Eski Müşteri');
    final yeni = await musteri.create(name: 'Yeni Müşteri');
    await siparis.create(customerId: eski, lines: [
      LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 1),
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await siparis.create(customerId: yeni, lines: [
      LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 1),
    ]);
    await LedgerRepository(db).borcEkle(eski, 9800);
    expect(hic, isNotEmpty);
  }
}

void main() {
  testWidgets('son sipariş veren üstte, açık ve borç işaretleri satırda', (tester) async {
    genisYuzey(tester);
    final d = _Dukkan();
    await tester.runAsync(d.kur);
    await tester.pumpWidget(sipKabuk(OrderFormScreen(db: d.db, writable: true)));
    await akisiBekle(tester);
    await akisiBekle(tester);

    final yeniY = tester.getCenter(find.text('Yeni Müşteri')).dy;
    final eskiY = tester.getCenter(find.text('Eski Müşteri')).dy;
    final hicY = tester.getCenter(find.text('Hiç Vermeyen')).dy;
    expect(yeniY, lessThan(eskiY), reason: 'en son sipariş veren üstte');
    expect(eskiY, lessThan(hicY), reason: 'hiç sipariş vermeyen sonda');
    expect(find.text('1 açık'), findsNWidgets(2));
    expect(find.text('₺98'), findsOneWidget, reason: 'borçlu müşteride borç yazar');
    expect(find.text('3 müşteri'), findsOneWidget);

    await ekraniKapat(tester);
  });

  testWidgets('tezgâh satışı müşterisiz sipariş yolunu açar', (tester) async {
    genisYuzey(tester);
    final d = _Dukkan();
    await tester.runAsync(d.kur);
    await tester.pumpWidget(sipKabuk(OrderFormScreen(db: d.db, writable: true)));
    await akisiBekle(tester);

    await tester.tap(find.bySemanticsLabel('Tezgâh satışı'));
    await akisiBekle(tester);
    expect(find.text('Kime gidiyor?'), findsNothing, reason: 'kalemler adımına geçildi');
    expect(find.text('Tezgâh satışı'), findsWidgets);

    await ekraniKapat(tester);
  });
}
