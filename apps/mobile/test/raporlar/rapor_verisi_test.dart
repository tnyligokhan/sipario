// RAPORLARIN VERİSİ (dilim 7, B.7) — rakamlar ekranlarla AYNI tanımlardan gelir: ciro D.10
// (Kasa'yla aynı), veresiye sipariş bazında net, tahsilat eski borç ödemesi, gider iptalsiz.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show TtfParser;
import 'package:sipario/screens/kasa/kasa_verisi.dart';
import 'package:sipario/screens/kasa/tarih_araligi.dart';
import 'package:sipario/screens/raporlar/rapor_parcalari.dart';
import 'package:sipario/screens/raporlar/rapor_pdf.dart';
import 'package:sipario/screens/raporlar/rapor_sayfasi.dart';
import 'package:sipario/screens/raporlar/rapor_verisi.dart';

import '../support/rapor_ortami.dart';

void main() {
  late RaporOrtami o;

  setUp(() => o = RaporOrtami());
  tearDown(() => o.kapat());

  group('Satış', () {
    test(
      'bugünün raporu Kasa ile aynı ciroyu söyler: iskonto düşer, iptal girmez',
      () async {
        await o.kasa.teslim(birimKurus: 4500);
        await o.kasa.teslim(birimKurus: 6000, odeme: 'veresiye');
        await o.kasa.teslim(birimKurus: 10000, iskonto: 1000);
        await o.kasa.iptal();
        await o.kasa.acik();

        final r = await o.oku(TarihAraligi(o.bugun, o.bugun));
        final kasa = await gunCirosu(o.db, kasaGunSiniri(o.bugun));
        expect(
          r.ciro,
          kasa.kurus,
          reason: 'iki ekran aynı günü farklı söylememeli',
        );
        expect(r.ciro, 4500 + 6000 + 10000 - 1000);
        expect(r.teslim, 3);
        expect(r.iptal, 1);
        expect(r.ortalama, ((4500 + 6000 + 9000) / 3).round());
      },
    );

    test(
      'kayıtlar kendi gününe düşer, günler eskiden yeniye dizilir',
      () async {
        await o.kasa.teslim(birimKurus: 3000);
        await o.geceyeTasi(await o.kasa.teslim(birimKurus: 7000), 2);
        await o.geceyeTasi(
          await o.kasa.teslim(birimKurus: 9900),
          9,
        ); // aralık dışı

        final r = await o.oku(o.sonGunler(7));
        expect(r.gunler, hasLength(7));
        expect(r.gunler.first.gun, o.gunOnce(6));
        expect(r.gunler.last.gun, o.bugun);
        expect(r.gunler.last.ciro, 3000);
        expect(r.gunler[4].ciro, 7000, reason: 'iki gün önce');
        expect(r.ciro, 10000, reason: 'dokuz gün önceki aralık dışında');
      },
    );

    test('ödeme türleri teslim edilenin ödeme türüne göre ayrılır', () async {
      await o.kasa.teslim(birimKurus: 4500);
      await o.kasa.teslim(birimKurus: 2500, odeme: 'kart');
      await o.kasa.teslim(birimKurus: 6000, odeme: 'veresiye');

      final r = await o.oku(o.sonGunler(1));
      expect(r.odeme, {
        'nakit': 4500,
        'kart': 2500,
        'havale': 0,
        'veresiye': 6000,
      });
    });

    test(
      'önceki dönem aynı uzunlukta ve hemen öncesidir; boşsa değişim yazılmaz',
      () async {
        final a = o.sonGunler(7);
        final p = oncekiDonem(a);
        expect(p.gunSayisi, 7);
        expect(p.son, o.gunOnce(7));
        expect(yuzdeDegisim(120, 100), 20);
        expect(yuzdeDegisim(80, 100), -20);
        expect(yuzdeDegisim(50, 0), isNull);

        await o.geceyeTasi(await o.kasa.teslim(birimKurus: 5000), 8);
        await o.kasa.teslim(birimKurus: 6000);
        final k = await RaporKiyasi.oku(o.db, a);
        expect(k.onceki.ciro, 5000);
        expect(yuzdeDegisim(k.simdi.ciro, k.onceki.ciro), 20);
      },
    );
  });

  group('Ürün, müşteri, kurye', () {
    test('ürünler adıyla birleşir, ciroya göre sıralanır', () async {
      await o.kasa.teslim(urun: 'Damacana', adet: 3, birimKurus: 4500);
      await o.kasa.teslim(urun: 'Bardak', adet: 10, birimKurus: 500);
      await o.kasa.teslim(
        urun: 'Damacana',
        adet: 1,
        birimKurus: 4500,
        odeme: 'kart',
      );
      await o.kasa.acik(urun: 'Pet şişe', birimKurus: 9000); // teslim edilmedi

      final r = await o.oku(o.sonGunler(1));
      expect(r.urunler.map((u) => (u.ad, u.adet, u.kurus)), [
        ('Damacana', 4, 18000),
        ('Bardak', 10, 5000),
      ]);
    });

    test(
      'müşteriler tutara göre sıralanır; tekrar alan ayrıca sayılır',
      () async {
        await o.kasa.teslim(birimKurus: 4500);
        await o.kasa.teslim(birimKurus: 9000);

        final r = await o.oku(o.sonGunler(1));
        expect(r.musteriler, hasLength(2));
        expect(r.musteriler.first.kurus, 9000);
        expect(r.musteriler.first.ad, startsWith('Müşteri'));
        expect(r.tekrarAlan, 0);
        expect(r.yeniMusteri, 2, reason: 'kaydı bugün açılan müşteriler');
        final dun = await o.oku(TarihAraligi(o.gunOnce(1), o.gunOnce(1)));
        expect(dun.yeniMusteri, 0);
      },
    );

    test(
      'kurye teslimi teslim edene yazılır; nakit yalnız nakit teslimdir',
      () async {
        await o.kasa.kurye('k1', 'Emre');
        await o.kasa.teslim(kuryeId: 'k1', birimKurus: 4500);
        await o.kasa.teslim(kuryeId: 'k1', birimKurus: 3000, odeme: 'kart');
        await o.geceyeTasi(
          await o.kasa.teslim(kuryeId: 'k1', birimKurus: 4500),
          1,
        );

        final r = await o.oku(o.sonGunler(7));
        final k = r.kuryeler.single;
        expect(k.ad, 'Emre');
        expect(k.teslim, 3);
        expect(k.nakit, 9000);
        expect(k.gunlukOrtalama, 2, reason: 'iki günde üç teslim');
      },
    );
  });

  group('Tahsilat, veresiye, gider', () {
    test('veresiye ve eski borç tahsilatı alacak değişimini verir', () async {
      await o.kasa.teslim(birimKurus: 6000, odeme: 'veresiye');
      await o.kasa.teslim(
        birimKurus: 4500,
      ); // aynı gün ödenen satış tahsilat değildir
      await o.eskiBorcTahsilati(2500);

      final r = await o.oku(o.sonGunler(1));
      expect(r.veresiye, 6000);
      expect(r.tahsilat, 2500);
      expect(r.alacakDegisimi, 3500);
    });

    test('iptal edilen gider toplama girmez', () async {
      await o.kasa.gider(2000);
      await o.kasa.giderIptal(await o.kasa.gider(900));

      final r = await o.oku(o.sonGunler(1));
      expect(r.gider, 2000);
    });

    test('toplam alacak yalnız borçlu müşterilerin bakiyesidir', () async {
      await o.kasa.teslim(birimKurus: 6000, odeme: 'veresiye');
      await o.eskiBorcTahsilati(
        1000,
      ); // eksi bakiye (fazla ödeme) alacak değildir
      expect(await toplamAlacak(o.db), 6000);
    });
  });

  group('Yazım', () {
    test('yüzde iyelik eki okunuşa uyar', () {
      const beklenen = {
        0: "'ı",
        1: "'i",
        2: "'si",
        3: "'ü",
        4: "'ü",
        5: "'i",
        6: "'sı",
        7: "'si",
        8: "'i",
        9: "'u",
        10: "'u",
        12: "'si",
        20: "'si",
        30: "'u",
        40: "'ı",
        50: "'si",
        60: "'ı",
        70: "'i",
        80: "'i",
        90: "'ı",
        100: "'ü",
      };
      for (final MapEntry(key: n, value: ek) in beklenen.entries) {
        expect(yuzdeIyelik(n), ek, reason: '%$n');
      }
    });
  });

  group('PDF', () {
    test('belge modeli ekrandaki rakamları taşır', () async {
      await o.kasa.teslim(birimKurus: 4500);
      await o.kasa.teslim(birimKurus: 2500, odeme: 'kart');
      final k = await RaporKiyasi.oku(o.db, o.sonGunler(7));
      final b = RaporBelgesi(
        tur: RaporTuru.satis,
        veri: RaporSayfaVerisi(kiyas: k),
        bugun: o.bugun,
      );
      final ozet = b.bolumler.first;
      expect(ozet.satirlar.first.$1, 'Ciro');
      expect(ozet.satirlar.first.$2, contains('70'));
      expect(b.bolumler.map((x) => x.baslik), [
        'Özet',
        'Ödeme türleri',
        'Günlük ciro',
      ]);
      expect(b.dosyaAdi, startsWith('sipario-satis-raporu-'));
      expect(b.dosyaAdi, endsWith('.pdf'));
    });

    test(
      'gömülü yazı tipi Türkçe harfleri ve lira işaretini taşır, PDF üretilir',
      () async {
        final dosya = File(
          'assets/fonts/PlusJakartaSans.ttf',
        ).readAsBytesSync();
        final font = TtfParser(dosya.buffer.asByteData());
        for (final harf in 'şŞğĞıİöÖüÜçÇ₺'.runes) {
          expect(
            font.charToGlyphIndexMap[harf],
            isNotNull,
            reason: String.fromCharCode(harf),
          );
        }
        await o.kasa.teslim(urun: 'Şişe su', birimKurus: 4500);
        final k = await RaporKiyasi.oku(o.db, o.sonGunler(7));
        for (final tur in RaporTuru.values) {
          final b = RaporBelgesi(
            tur: tur,
            veri: RaporSayfaVerisi(kiyas: k, toplamAlacak: 0),
            bugun: o.bugun,
          );
          final baytlar = await b.pdf(dosya.buffer.asByteData());
          expect(
            String.fromCharCodes(baytlar.take(4)),
            '%PDF',
            reason: tur.name,
          );
        }
      },
    );
  });
}
