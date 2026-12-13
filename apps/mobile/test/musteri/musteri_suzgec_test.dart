// MÜŞTERİLER LİSTESİ — süzgeç çipleri, çip sayıları, Toplam alacak, adreste Türkçe arama ve son
// sipariş anı (prototip `CustomersScreen`, dilim 5, 2026-12-10). Saf async: sorgular ekrandan
// bağımsızdır.

import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/customers/customer_list_screen.dart';

import '../support/musteri_liste_ortami.dart';

void main() {
  late MusteriListeOrtami o;

  setUp(() => o = MusteriListeOrtami());
  tearDown(() => o.db.close());

  group('süzgeç ve sayılar', () {
    test('Borçlu yalnız bakiyesi sıfırdan büyükleri getirir; Toplam alacak alacaklıyı düşmez',
        () async {
      await o.ekle('Ayşe', borc: 48000);
      await o.ekle('Can', borc: 145000);
      await o.ekle('Deniz', borc: -2500);
      await o.ekle('Ece');

      expect(await o.adlar(suzgec: MusteriSuzgeci.borclu, sira: MusteriSirasi.bakiye),
          ['Can', 'Ayşe'],
          reason: 'borçluda en yüksek üstte');
      final s = await o.sayilar();
      expect(s.toplam, 4);
      expect(s.borclu, 2);
      expect(s.toplamAlacakKurus, 193000, reason: 'alacaklının eksi bakiyesi toplamı küçültmez');
    });

    test('Konumsuz: adresi olmayan ve koordinatsız adresli sayılır, konumlu sayılmaz', () async {
      await o.ekle('Adressiz');
      await o.ekle('Koordinatsız', adres: 'Fener Mah. 1964 Sk.');
      await o.ekle('Konumlu', adres: 'Işıklar Cd. No 41', konum: true);

      expect(await o.adlar(suzgec: MusteriSuzgeci.konumsuz), ['Adressiz', 'Koordinatsız']);
      expect((await o.sayilar()).konumsuz, 2);
    });

    test('Kara liste süzgeci ve sayısı', () async {
      await o.ekle('Temiz');
      await o.ekle('Engelli', karaListe: true);

      expect(await o.adlar(suzgec: MusteriSuzgeci.karaListe), ['Engelli']);
      expect((await o.sayilar()).karaListe, 1);
    });

    test('Bugün eklenen UUIDv7 kimlikten okunur; dünkü v7 ve başka sürüm kimlik sayılmaz',
        () async {
      await o.ekle('Bugünkü');
      // Dünün başlangıcından önceki bir v7 kimliği: zaman öneki eşiğin altında.
      final dun = DateTime.now().subtract(const Duration(days: 2)).millisecondsSinceEpoch;
      final h = dun.toRadixString(16).padLeft(12, '0');
      await o.kimlikliEkle('${h.substring(0, 8)}-${h.substring(8, 12)}-7000-8000-000000000001',
          'Eski v7');
      // Sürüm hanesi 4 olan kimlik, öneki büyük olsa bile "bugün" sayılmaz.
      await o.kimlikliEkle('ffffffff-ffff-4fff-bfff-ffffffffffff', 'Sürüm 4');

      expect(await o.adlar(suzgec: MusteriSuzgeci.bugunEklenen), ['Bugünkü']);
      expect((await o.sayilar()).bugunEklenen, 1);
    });

    test('bugunEklenenEsigi yerel günün başlangıcının 12 haneli önekidir', () {
      final esik = bugunEklenenEsigi(DateTime(2026, 12, 10, 15, 30));
      final ms = DateTime(2026, 12, 10).millisecondsSinceEpoch;
      final h = ms.toRadixString(16).padLeft(12, '0');
      expect(esik, '${h.substring(0, 8)}-${h.substring(8, 12)}');
    });

    test('kurye kapsamında sayılar da yalnız kendi siparişlerinin müşterilerini sayar', () async {
      final ali = await o.ekle('Ali', borc: 1000);
      await o.ekle('Veli', borc: 2000);
      await o.siparisAc(ali, kurye: 'kurye-1');

      final s = await o.sayilar(kullaniciId: 'kurye-1');
      expect(s.toplam, 1);
      expect(s.borclu, 1);
      expect(s.toplamAlacakKurus, 1000);
      expect(await o.adlar(kullaniciId: 'kurye-1'), ['Ali']);
    });
  });

  group('adreste arama', () {
    test('adres Türkçe katlanarak aranır (küçük, büyük, şapkasız)', () async {
      await o.ekle('Can Erdem', adres: 'Çağlayan Mah. 2052 Sk. No 8');
      await o.ekle('Derya Öztürk', adres: 'Yeşilbahçe Mah. Portakal Çiçeği Blv.');

      expect(await o.adlar(sorgu: 'caglayan'), ['Can Erdem']);
      expect(await o.adlar(sorgu: 'ÇAĞLAYAN'), ['Can Erdem']);
      expect(await o.adlar(sorgu: 'çiçeği'), ['Derya Öztürk']);
    });

    test('adres araması yalnız açıkça istenince çalışır (sipariş ve çağrı aramaları adla sınırlı)',
        () async {
      await o.ekle('Can Erdem', adres: 'Çağlayan Mah.');
      expect(await o.adlar(sorgu: 'caglayan', adresteAra: false), isEmpty);
    });
  });

  group('sayfalı liste (2026-12-10)', () {
    test('sınırlı liste ilk N müşteriyi verir; "N sonuç" sayımı sınırdan bağımsız tamamı sayar',
        () async {
      for (var i = 0; i < 12; i++) {
        await o.ekle('Müşteri ${i.toString().padLeft(2, '0')}', borc: i.isEven ? 100 : 0);
      }

      final ilkSayfa =
          await watchCustomerRows(o.db, '', sira: MusteriSirasi.ad, limit: 5).first;
      expect(ilkSayfa.map((r) => r.customer.name),
          ['Müşteri 00', 'Müşteri 01', 'Müşteri 02', 'Müşteri 03', 'Müşteri 04']);
      expect(await watchMusteriListeSayisi(o.db, '').first, 12);
      expect(await watchMusteriListeSayisi(o.db, '', suzgec: MusteriSuzgeci.borclu).first, 6,
          reason: 'sayım listeyle aynı süzgeci uygular');
      expect(await watchMusteriListeSayisi(o.db, 'müşteri 1').first, 2,
          reason: 'sayım listeyle aynı aramayı uygular');
    });
  });

  group('son sipariş', () {
    test('satır son siparişin anını taşır; siparişsiz müşteride boştur', () async {
      final ali = await o.ekle('Ali');
      await o.ekle('Veli');
      await o.siparisAc(ali);

      final satirlar = await o.satirlar();
      expect(satirlar.firstWhere((r) => r.customer.name == 'Ali').sonSiparis, isNotNull);
      expect(satirlar.firstWhere((r) => r.customer.name == 'Veli').sonSiparis, isNull);
    });

    test('Son sipariş sırası en son sipariş vereni üste alır', () async {
      final a = await o.ekle('Ahmet');
      final b = await o.ekle('Bora');
      await o.siparisAc(a);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await o.siparisAc(b);

      expect(await o.adlar(sira: MusteriSirasi.sonSiparis), ['Bora', 'Ahmet']);
    });

    test('canlı liste yeni siparişte tazelenir (alt sorgunun tablosu da izlenir)', () async {
      final ali = await o.ekle('Ali');
      final akis = watchCustomerRows(o.db, '', sira: MusteriSirasi.ad);
      final olaylar = <String?>[];
      final abone = akis.listen((r) => olaylar.add(r.single.sonSiparis));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await o.siparisAc(ali);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await abone.cancel();

      expect(olaylar.first, isNull);
      expect(olaylar.last, isNotNull, reason: 'sipariş sonrası liste yeniden okunmalı');
    });
  });
}
