// ÜRÜN KATALOĞU (dilim 8, 2026-12-15) — kategori, süzgeç, pencere durumu ve satış sayıları.
//
// Ekransız sınanır: ızgaranın bölümleri [UrunSuzgeci], pencerenin düğme metni ve kuralları
// [UrunTaslagi], kart rozeti ve pencere alt başlığı `urun_sayilari.dart` içindedir.

import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/data/tr_gun.dart';
import 'package:sipario/data/urun_kategorileri.dart';
import 'package:sipario/screens/products/urun_karti.dart';
import 'package:sipario/screens/products/urun_sayilari.dart';
import 'package:sipario/screens/products/urun_taslagi.dart';

import '../support/urun_ortami.dart';

void main() {
  late UrunOrtami o;
  setUp(() => o = UrunOrtami());
  tearDown(() => o.kapat());

  Future<List<Product>> hepsi() => o.db.select(o.db.products).get();

  group('UrunKategorisi', () {
    test('kimlikten çözülür; bilinmeyen ve boş kimlik kategorisizdir, uydurulmaz', () {
      expect(UrunKategorisi.coz('tup'), UrunKategorisi.tup);
      expect(UrunKategorisi.coz('icecek')?.etiket, 'İçecek');
      expect(UrunKategorisi.coz('mobilya'), isNull);
      expect(UrunKategorisi.coz(null), isNull);
    });
  });

  group('ProductRepository — kategori', () {
    test('kategori kayda ve giden kutusuna yazılır; düzenlemede değişir', () async {
      final id = await o.ekle('Tüp 12 kg', kurus: 90000, kategori: 'tup');
      expect((await o.oku(id)).category, 'tup');
      expect((await o.sonOlay(id)).yuk['category'], 'tup');

      await o.repo.update(id, name: 'Tüp 12 kg', unitPriceKurus: 95000, kategori: 'ekipman');
      expect((await o.oku(id)).category, 'ekipman');
      expect((await o.sonOlay(id)).yuk['category'], 'ekipman');
    });

    test('kategorisiz ürünün yükünde anahtar null olarak gider (sunucu "boş" diye yazar)', () async {
      final id = await o.ekle('Damacana');
      final yuk = (await o.sonOlay(id)).yuk;
      expect(yuk.containsKey('category'), isTrue);
      expect(yuk['category'], isNull);
    });

    test('pasifleştirme kategoriyi silmez', () async {
      final id = await o.ekle('Pet su 5 L', kategori: 'su');
      await o.repo.deactivate(id);
      expect((await o.oku(id)).category, 'su');
      expect((await o.sonOlay(id)).yuk['category'], 'su');
    });
  });

  group('UrunSuzgeci', () {
    test('Tümü: kategori sırasıyla bölümler, kategorisizler en sonda "Diğer"', () async {
      await o.ekle('Tüp 12 kg', kategori: 'tup');
      await o.ekle('Damacana 19 L', kategori: 'su');
      await o.ekle('Bardak');
      final b = UrunSuzgeci(await hepsi()).bolumler(const TumUrunler(), '');
      expect(b.map((x) => x.kategori), [UrunKategorisi.su, UrunKategorisi.tup, null]);
      expect(b.every((x) => x.baslikli), isTrue);
    });

    test('hiçbir ürünün kategorisi yoksa tek başlıksız bölüm (güncelleme sonrası)', () async {
      await o.ekle('Damacana');
      await o.ekle('Bardak');
      final b = UrunSuzgeci(await hepsi()).bolumler(const TumUrunler(), '');
      expect(b, hasLength(1));
      expect(b.single.baslikli, isFalse);
      expect(b.single.urunler, hasLength(2));
    });

    test('arama Türkçe duyarlıdır ve barkodu da bulur; bölümleme yapılmaz', () async {
      await o.ekle('İçme suyu', kategori: 'su');
      final tup = await o.ekle('Tüp 12 kg', kategori: 'tup');
      await o.repo.update(tup, name: 'Tüp 12 kg', unitPriceKurus: 90000, barcode: '8690001112223',
          kategori: 'tup');
      final s = UrunSuzgeci(await hepsi());

      expect(s.bolumler(const TumUrunler(), 'içme').single.urunler.single.name, 'İçme suyu');
      expect(s.bolumler(const TumUrunler(), 'İÇME').single.urunler.single.name, 'İçme suyu');
      final barkod = s.bolumler(const TumUrunler(), '86900011');
      expect(barkod.single.urunler.single.name, 'Tüp 12 kg');
      expect(barkod.single.baslikli, isFalse);
      expect(s.bolumler(const TumUrunler(), 'yok'), isEmpty);
    });

    test('kategori çipi ve "Satışta değil" çipi süzer; sayılar doğru', () async {
      await o.ekle('Damacana 19 L', kategori: 'su');
      final pet = await o.ekle('Pet su 5 L', kategori: 'su');
      await o.ekle('Bardak');
      await o.repo.deactivate(pet);
      final s = UrunSuzgeci(await hepsi());

      expect(s.kategoriSayilari, {UrunKategorisi.su: 2, null: 1});
      expect(s.satistaOlmayan, 1);
      expect(s.bolumler(const KategoriCipi(UrunKategorisi.su), '').single.urunler, hasLength(2));
      expect(s.bolumler(const KategoriCipi(null), '').single.urunler.single.name, 'Bardak');
      expect(s.bolumler(const SatistaOlmayanlar(), '').single.urunler.single.name, 'Pet su 5 L');
    });
  });

  group('UrunTaslagi — düğme metni ve kurallar', () {
    test('yeni ürün: ad, fiyat sırasıyla sorar; hazır olunca "Ürünü ekle"', () async {
      final t = UrunTaslagi(db: o.db, digerleri: const []);
      addTearDown(t.dispose);
      expect(t.dugmeEtiketi, 'Ürün adını girin');
      expect(t.kategori, UrunKategorisi.su, reason: 'yeni ürün prototipteki gibi Su ile açılır');
      t.ad.text = 'Damacana 19 L';
      expect(t.dugmeEtiketi, 'Fiyat girin');
      t.fiyat.text = '45,5';
      expect(t.kurus, 4550);
      expect(t.dugmeEtiketi, 'Ürünü ekle');
      expect(t.hazir, isTrue);
      expect(t.altBaslik, 'Sipariş ekranında hemen görünür');
    });

    test('aynı ad (Türkçe büyük/küçük) ve aynı barkod engellenir', () async {
      final id = await o.ekle('İçme suyu');
      await o.repo.update(id, name: 'İçme suyu', unitPriceKurus: 4500, barcode: '8690001112223');
      final t = UrunTaslagi(db: o.db, digerleri: await hepsi());
      addTearDown(t.dispose);
      t.ad.text = 'içme SUYU';
      t.fiyat.text = '40';
      expect(t.adHatasi, 'Bu adla ürün var');
      expect(t.dugmeEtiketi, 'Bu adla ürün var');
      t.ad.text = 'Maden suyu';
      t.barkod.text = '8690001112223';
      expect(t.barkodHatasi, 'Bu barkod İçme suyu ürününde');
      expect(t.dugmeEtiketi, 'Bu barkod başka üründe');
      expect(t.hazir, isFalse);
    });

    test('düzenleme: değişiklik yoksa kaydedilemez; fiyat değişince not çıkar', () async {
      final id = await o.ekle('Damacana 19 L', kurus: 4500, kategori: 'su');
      final t = UrunTaslagi(db: o.db, digerleri: const [], urun: await o.oku(id), satilan: 3);
      addTearDown(t.dispose);
      expect(t.fiyat.text, '45');
      expect(t.kategori, UrunKategorisi.su);
      expect(t.dugmeEtiketi, 'Değişiklik yok');
      expect(t.altBaslik, 'Bugün 3 adet satıldı');
      t.fiyat.text = '50';
      expect(t.fiyatDegisti, isTrue);
      expect(t.dugmeEtiketi, 'Kaydet');
      t.fiyat.text = '45';
      t.degistir(() => t.kategori = UrunKategorisi.tup);
      expect(t.dugmeEtiketi, 'Kaydet', reason: 'yalnız kategori değişmesi de kayda değer');
    });

    test('kategorisiz eski ürün açılıp kaydedilince kategorisiz kalır', () async {
      final id = await o.ekle('Bardak', kurus: 500);
      final t = UrunTaslagi(db: o.db, digerleri: const [], urun: await o.oku(id));
      addTearDown(t.dispose);
      expect(t.kategori, isNull, reason: 'eski ürüne kategori uydurulmaz');
      t.fiyat.text = '6';
      await t.kaydet();
      expect((await o.oku(id)).category, isNull);
      expect((await o.oku(id)).unitPriceKurus, 600);
    });

    test('yeni ürün seçilen kategori ve satışta durumuyla yazılır', () async {
      final t = UrunTaslagi(
        db: o.db,
        digerleri: const [],
        ad: 'Tüp 12 kg',
        kategori: UrunKategorisi.tup,
      );
      addTearDown(t.dispose);
      t.fiyat.text = '900';
      t.degistir(() => t.aktif = false);
      await t.kaydet();
      final kayit = (await hepsi()).single;
      expect(kayit.name, 'Tüp 12 kg');
      expect(kayit.category, 'tup');
      expect(kayit.isActive, isFalse);
      expect(kayit.unitPriceKurus, 90000);
    });

    test('alt başlık açık siparişi de söyler', () async {
      final id = await o.ekle('Damacana');
      final t = UrunTaslagi(
          db: o.db, digerleri: const [], urun: await o.oku(id), satilan: 0, acikSiparis: 2);
      addTearDown(t.dispose);
      expect(t.altBaslik, 'Bugün satış yok, 2 açık siparişte');
    });
  });

  group('urun_sayilari — bugünkü satış ve açık sipariş', () {
    test('yalnız teslim edilen bugünkü satırlar sayılır; açık sipariş ayrı sayılır', () async {
      final dam = await o.ekle('Damacana');
      final tup = await o.ekle('Tüp');
      await o.siparis(dam, 2, teslim: true);
      await o.siparis(dam, 3, teslim: true);
      await o.siparis(dam, 5); // açık — satış sayılmaz
      await o.siparis(tup, 1); // açık
      final gun = trGunu(DateTime.now());

      final satilan = await watchBugunSatilanlar(o.db, gun).first;
      expect(satilan, {dam: 5});

      final k = await urunKullanimi(o.db, dam, gun);
      expect(k.satilan, 5);
      expect(k.acikSiparis, 1);
      final kt = await urunKullanimi(o.db, tup, gun);
      expect(kt.satilan, 0);
      expect(kt.acikSiparis, 1);
    });

    test('dünün teslimi bugüne sayılmaz', () async {
      final dam = await o.ekle('Damacana');
      await o.siparis(dam, 4, teslim: true);
      final dun = trGunu(DateTime.now()).subtract(const Duration(days: 1));
      expect(await watchBugunSatilanlar(o.db, dun).first, isEmpty);
    });
  });
}
