// AYNI GÜN MAHSUBU + TAHSİLAT DÜZELT/İPTAL (saha bulgusu 2026-12-23).
//
//   1. "Aynı gün tahsil edilen veresiye gün sonunda hâlâ veresiye görünüyor" — müşteri ekranından
//      alınan tahsilat siparişe bağlanmıyor, gün sonu ise veresiyeyi sipariş bazında hesaplıyordu.
//   2. "500 yerine 5.000 girilmiş tahsilat düzeltilemiyor" — tahsilatı iptal eden ya da tutarını
//      düzelten bir yol yoktu; serbest bakiye düzeltmesi kasayı düzeltmiyordu.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/day_end_repository.dart';
import 'package:sipario/screens/customers/customer_ledger.dart';
import 'package:sipario/screens/customers/tahsilat_duzelt_sheet.dart';

import '../support/tahsilat_ortami.dart';

void main() {
  late TahsilatOrtami o;
  setUp(() => o = TahsilatOrtami());
  tearDown(() => o.kapat());

  // Saha bulgusu 2026-12-31: nakit kapatılan sipariş "önce veresiye, sonra nakit" görünüyordu.
  group('Hesap hareketlerinde sipariş satırının adı', () {
    for (final tur in ['nakit', 'kart', 'havale']) {
      test('$tur ile kapatılan sipariş veresiye diye yazılmaz', () async {
        final m = await o.musteri('Ayşe');
        await o.odemeliTeslim(m, 20000, tur: tur);
        expect(await o.borcSatiriAdi(m), 'Sipariş');
        expect(await o.bakiye(m), 0);
      });
    }

    test('kısmi ödemede satır siparişin tutarıdır, kalan bakiyede durur', () async {
      final m = await o.musteri('Ayşe');
      await o.odemeliTeslim(m, 20000, alinan: 12000);
      expect(await o.borcSatiriAdi(m), 'Sipariş');
      expect(await o.bakiye(m), 8000);
    });

    test('veresiye teslim, sonradan tahsil edilse de veresiyedir', () async {
      final m = await o.musteri('Ayşe');
      await o.veresiyeTeslim(m, 20000);
      expect(await o.borcSatiriAdi(m), 'Veresiye');
      await o.tahsilat(m, 20000);
      expect(await o.borcSatiriAdi(m), 'Veresiye');
    });

    test('teslimdeki ödeme iptal edilince sipariş yeniden veresiyedir', () async {
      final m = await o.musteri('Ayşe');
      await o.odemeliTeslim(m, 20000);
      final odeme = (await watchLedger(o.db, m).first).singleWhere((e) => e.entryType == 'payment');
      await o.defter.tahsilatIptal(odeme.id);
      expect(await o.borcSatiriAdi(m), 'Veresiye');
      expect(await o.bakiye(m), 20000);
    });
  });

  group('Aynı gün mahsubu', () {
    test('veresiye teslim edilip aynı gün tahsil edilen sipariş veresiye görünmez', () async {
      final m = await o.musteri('Ayşe');
      await o.veresiyeTeslim(m, 50000);
      await o.bekle();
      await o.tahsilat(m, 50000);

      expect(await o.bakiye(m), 0);
      expect(await o.gununVeresiyesi(), 0);
      expect(await o.eskiBorcTahsilati(), 0, reason: 'bugünün satışı eski borç sayılmaz');
      final dokum = await o.tahsilatDokumu();
      expect(dokum.single.kaynak, TahsilatKaynagi.gununSiparisi);
      expect(dokum.single.kurus, 50000);
    });

    test('kısmi tahsilatta kalan kadar veresiye görünür', () async {
      final m = await o.musteri('Ayşe');
      await o.veresiyeTeslim(m, 50000);
      await o.bekle();
      await o.tahsilat(m, 20000);

      expect(await o.gununVeresiyesi(), 30000);
      expect(await o.eskiBorcTahsilati(), 0);
    });

    test('fazlası eski borç tahsilatıdır; döküm ikiye bölünür, toplam kasayı tutar', () async {
      final m = await o.musteri('Ayşe');
      await o.veresiyeTeslim(m, 50000);
      await o.bekle();
      await o.tahsilat(m, 70000);

      expect(await o.gununVeresiyesi(), 0);
      expect(await o.eskiBorcTahsilati(), 20000);
      final dokum = await o.tahsilatDokumu();
      expect(dokum.map((s) => (s.kaynak, s.kurus)), unorderedEquals([
        (TahsilatKaynagi.gununSiparisi, 50000),
        (TahsilatKaynagi.borcTahsilati, 20000),
      ]));
      expect(dokum.fold<int>(0, (a, s) => a + s.kurus), await o.kasaNakit());
    });

    test('veresiyeden ÖNCE alınan para sonraki veresiyeyi kapatmaz', () async {
      final m = await o.musteri('Ayşe');
      await o.tahsilat(m, 50000);
      await o.bekle();
      await o.veresiyeTeslim(m, 50000);

      expect(await o.gununVeresiyesi(), 50000);
      expect(await o.eskiBorcTahsilati(), 50000);
    });

    test('bir müşterinin ödemesi başka müşterinin veresiyesini gizlemez', () async {
      final ayse = await o.musteri('Ayşe');
      final mehmet = await o.musteri('Mehmet');
      await o.veresiyeTeslim(ayse, 50000);
      await o.bekle();
      await o.tahsilat(mehmet, 50000);

      expect(await o.gununVeresiyesi(), 50000);
    });
  });

  group('Tahsilat iptal ve düzeltme', () {
    test('iptal: bakiye ve kasa geri döner, ters kayıt veresiye sayılmaz', () async {
      final m = await o.musteri('Ayşe');
      await o.veresiyeTeslim(m, 50000);
      await o.bekle();
      final t = await o.tahsilat(m, 500000);

      await o.defter.tahsilatIptal(t);

      expect(await o.bakiye(m), 50000);
      expect(await o.kasaNakit(), 0);
      expect(await o.gununVeresiyesi(), 50000, reason: 'veresiye yeniden açılır, şişmez');
      expect(await o.defter.tahsilatIptalEdildi(t), isTrue);
    });

    test('düzelt: 5.000 yerine 500 — eski kayıt iptal, yenisi aynı tür ve atıfla', () async {
      final m = await o.musteri('Ayşe');
      await o.veresiyeTeslim(m, 50000);
      await o.bekle();
      final t = await o.tahsilat(m, 500000, tur: 'kart');

      final yeni = await o.defter.tahsilatDuzelt(t, 50000);

      expect(await o.bakiye(m), 0);
      expect(await o.gununVeresiyesi(), 0);
      expect(await o.kasaOzetiKart(), 50000);
      final eski = await o.kayit(t);
      final y = await o.kayit(yeni);
      expect(y.paymentType, eski.paymentType);
      expect(y.collectedByUserId, eski.collectedByUserId);
      expect(y.amountKurus, -50000);
    });

    test('bir tahsilat iki kez iptal edilemez; tahsilat olmayan kayıt iptal edilemez', () async {
      final m = await o.musteri('Ayşe');
      final t = await o.tahsilat(m, 10000);
      await o.defter.tahsilatIptal(t);

      await expectLater(o.defter.tahsilatIptal(t), throwsA(isA<StateError>()));
      await expectLater(o.defter.tahsilatDuzelt(t, 5000), throwsA(isA<StateError>()));
      final borc = await o.defter.borcEkle(m, 10000);
      await expectLater(o.defter.tahsilatIptal(borc), throwsA(isA<StateError>()));
      expect(await o.bakiye(m), 10000, reason: 'reddedilen işlem deftere yazılmaz');
    });
    test('pencere formu: aynı ya da sıfır tutarla düzeltmez, düzeltme ve iptal mesaj döner', () async {
      final m = await o.musteri('Ayşe');
      final t = await o.tahsilat(m, 500000);
      final form = TahsilatDuzeltFormu(db: o.db, tahsilat: await o.kayit(t));
      addTearDown(form.dispose);

      expect(form.duzeltilebilir, isFalse, reason: 'ön dolgu kayıttaki tutardır');
      form.tutar.text = '0';
      expect(form.duzeltilebilir, isFalse);
      form.tutar.text = '500';
      expect(form.duzeltilebilir, isTrue);
      expect(await form.duzelt(), 'Tahsilat düzeltildi');
      expect(await o.bakiye(m), -50000);

      final ikinci = TahsilatDuzeltFormu(db: o.db, tahsilat: await o.kayit(t));
      addTearDown(ikinci.dispose);
      expect(await ikinci.iptalEt(), 'Bu tahsilat zaten iptal edilmiş');
    });
  });

  group('Hesap hareketlerinde tahsilat satırı', () {
    Future<void> ciz(WidgetTester tester, String m, {void Function(LedgerEntry)? onTahsilat}) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CustomerLedgerSection(db: o.db, customerId: m, onTahsilat: onTahsilat),
          ),
        ),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();
    }

    Future<void> bitir(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    }

    testWidgets('yetki varsa tahsilata dokunmak pencereyi ister, iptal edilen dokunulmaz',
        (tester) async {
      late String m, iptalEdilen;
      await tester.runAsync(() async {
        m = await o.musteri('Ayşe');
        iptalEdilen = await o.tahsilat(m, 500000);
        await o.defter.tahsilatIptal(iptalEdilen);
        await o.bekle();
        await o.tahsilat(m, 50000);
      });
      final dokunulan = <String>[];
      await ciz(tester, m, onTahsilat: (e) => dokunulan.add(e.id));

      expect(find.textContaining('İptal edildi'), findsOneWidget);
      for (final el in find.text('Tahsilat').evaluate().toList()) {
        await tester.tap(find.byWidget(el.widget));
        await tester.pump();
      }
      expect(dokunulan, hasLength(1), reason: 'yalnız iptal edilmemiş tahsilat dokunulur');
      expect(dokunulan.single, isNot(iptalEdilen));
      await bitir(tester);
    });

    testWidgets('nakit kapatılan sipariş ekranda veresiye diye görünmez', (tester) async {
      late String m;
      await tester.runAsync(() async {
        m = await o.musteri('Ayşe');
        await o.odemeliTeslim(m, 20000);
      });
      await ciz(tester, m);

      expect(find.text('Sipariş'), findsOneWidget);
      expect(find.text('Tahsilat'), findsOneWidget);
      expect(find.text('Veresiye'), findsNothing);
      await bitir(tester);
    });

    testWidgets('yetki yoksa tahsilat satırı dokunulmaz', (tester) async {
      late String m;
      await tester.runAsync(() async {
        m = await o.musteri('Ayşe');
        await o.tahsilat(m, 50000);
      });
      await ciz(tester, m);

      await tester.tap(find.text('Tahsilat'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Tahsilatı düzelt'), findsNothing);
      await bitir(tester);
    });
  });
}
