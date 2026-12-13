// MÜŞTERİ DETAYI SORGULARI (dilim 5, 2026-12-10) — ekranın okuduğu dört yüzey ekrandan bağımsız
// sınanır: hesap hareketlerinin yürüyen bakiyesi, müşterinin sipariş süzgeci, "son siparişi
// tekrarla" taslağı ve WhatsApp penceresinin şablon listesi.

import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/customers/borc_hatirlatma.dart' show ibanEksikUyarisi;
import 'package:sipario/screens/customers/customer_ledger.dart';
import 'package:sipario/screens/customers/musteri_iletisim_sheetleri.dart';
import 'package:sipario/screens/orders/order_queries.dart';
import 'package:sipario/screens/orders/siparis_tekrari.dart';

import '../support/musteri_detay_ortami.dart';

void main() {
  late MusteriDetayOrtami o;

  setUp(() => o = MusteriDetayOrtami());
  tearDown(() => o.kapat());

  group('watchHesapHareketleri', () {
    test('en yeni önce gelir, her satır o hareketten SONRAKİ bakiyeyi taşır', () async {
      final m = await o.musteriEkle('Bakiyeli', borc: 10000);
      await o.tahsilat(m, 3000);
      await o.alacak(m, 1000);

      final satirlar = await watchHesapHareketleri(o.db, m).first;

      expect([for (final s in satirlar) s.e.entryType], ['credit', 'payment', 'debit']);
      expect([for (final s in satirlar) s.bakiye], [6000, 7000, 10000]);
      expect(satirlar.first.bakiye, (await o.musteri(m)).balanceKurus,
          reason: 'en üstteki satırın bakiyesi kartın bakiyesiyle aynı olmalı');
    });

    test('veresiye teslim kendi siparişine bağlanır', () async {
      final m = await o.musteriEkle('Siparişli');
      final s = await o.siparisAc(m, [(null, 'Damacana', 4500, 2)]);
      await o.veresiyeTeslim(s);

      final satirlar = await watchHesapHareketleri(o.db, m).first;
      final siparis = await (o.db.select(o.db.orders)..where((t) => t.id.equals(s))).getSingle();

      expect(satirlar.single.e.relatedOrderId, s);
      expect(satirlar.single.siparisNo, siparis.code);
      expect(satirlar.single.bakiye, 9000);
    });
  });

  test('watchOrders musteriId verilince YALNIZ o müşterinin siparişleri gelir', () async {
    final a = await o.musteriEkle('Ayşe');
    final b = await o.musteriEkle('Burak');
    await o.siparisAc(a, [(null, 'Damacana', 4500, 1)]);
    await o.siparisAc(b, [(null, 'Damacana', 4500, 1)]);
    await o.siparisAc(a, [(null, 'Bardak', 1500, 3)]);

    final hepsi = await watchOrders(o.db, OrderFilter.tumu).first;
    final ayse = await watchOrders(o.db, OrderFilter.tumu, musteriId: a).first;

    expect(hepsi, hasLength(3));
    expect(ayse, hasLength(2));
    expect(ayse.every((s) => s.order.customerId == a), isTrue);
  });

  group('son siparişi tekrarla', () {
    test('iptal edilen sipariş tekrarlanacak son sipariş SAYILMAZ', () async {
      final m = await o.musteriEkle('Tekrarcı');
      final eski = await o.siparisAc(m, [(null, 'Damacana', 4500, 1)]);
      final yeni = await o.siparisAc(m, [(null, 'Bardak', 1500, 1)]);
      await o.iptal(yeni);

      expect((await watchSonSiparis(o.db, m).first)?.id, eski);
    });

    test('siparişi olmayan müşteride son sipariş yoktur', () async {
      final m = await o.musteriEkle('Yeni');
      expect(await watchSonSiparis(o.db, m).first, isNull);
    });

    test('taslak GÜNCEL fiyatı alır, özel fiyatı uygular, satıştan kalkanı atlar', () async {
      final m = await o.musteriEkle('Fiyatlı');
      final su = await o.urunEkle('Damacana', 4500);
      final bardak = await o.urunEkle('Bardak', 1500);
      final s = await o.siparisAc(m, [
        (su, 'Damacana', 4000, 2),
        (bardak, 'Bardak', 1500, 1),
        (null, 'Montaj', 2500, 1),
      ]);
      await o.ozelFiyat(m, su, 4200);
      await o.urunuSatistanKaldir(bardak);

      final siparis = await (o.db.select(o.db.orders)..where((t) => t.id.equals(s))).getSingle();
      final taslak = await siparisTekrarTaslagi(o.db, siparis);

      expect([for (final l in taslak) l.name], ['Damacana', 'Montaj']);
      expect(taslak.first.unitPriceKurus, 4200, reason: 'eski 40 değil, müşteriye özel 42');
      expect(taslak.first.qty, 2);
      expect(taslak.last.unitPriceKurus, 2500, reason: 'katalog dışı kalem aynen kopyalanır');
    });
  });

  group('MusteriWaSablonlari', () {
    Future<List<String>> anahtarlar(MusteriWaSablonlari k) async =>
        [for (final s in (await k.kur()).$1) s.anahtar];

    test('borçlu müşteride IBAN yoksa borç şablonu SUNULMAZ, nedeni döner', () async {
      final m = await o.musteriEkle('Borçlu', borc: 5000);
      final (liste, not) = await MusteriWaSablonlari(
        db: o.db,
        musteri: await o.musteri(m),
        konumVar: true,
        borcHatirlatma: true,
      ).kur();

      expect([for (final s in liste) s.anahtar], [WaSablon.bos]);
      expect(not, ibanEksikUyarisi);
    });

    test('IBAN varsa borç şablonu EN ÜSTTE, tutarı yazar', () async {
      await o.ibanTanimla();
      final m = await o.musteriEkle('Borçlu', borc: 5000);
      final (liste, not) = await MusteriWaSablonlari(
        db: o.db,
        musteri: await o.musteri(m),
        konumVar: true,
        borcHatirlatma: true,
      ).kur();

      expect(liste.first.anahtar, WaSablon.borc);
      expect(liste.first.metin, contains('Borçlu'));
      expect(not, isNull);
    });

    test('borç hatırlatma yetkisi yoksa borç şablonu hiç sunulmaz', () async {
      await o.ibanTanimla();
      final m = await o.musteriEkle('Borçlu', borc: 5000);
      final k = MusteriWaSablonlari(
        db: o.db,
        musteri: await o.musteri(m),
        konumVar: true,
        borcHatirlatma: false,
      );
      expect(await anahtarlar(k), [WaSablon.bos]);
    });

    test('açık siparişte "Sipariş yolda", konumsuzda "Konum iste" sunulur', () async {
      final m = await o.musteriEkle('Konumsuz');
      await o.siparisAc(m, [(null, 'Damacana', 4500, 1)]);
      final (liste, _) = await MusteriWaSablonlari(
        db: o.db,
        musteri: await o.musteri(m),
        konumVar: false,
        borcHatirlatma: true,
      ).kur();

      expect([for (final s in liste) s.anahtar], [WaSablon.yolda, WaSablon.konum, WaSablon.bos]);
      expect(liste[1].metin, contains('Konumsuz'), reason: 'yer tutucu müşterinin adıyla dolar');
      expect(liste.last.metin, isEmpty);
    });
  });
}
