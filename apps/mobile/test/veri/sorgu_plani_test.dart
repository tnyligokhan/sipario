// HIZ DENETİMİ — her ekran sorgusu sahadaki büyük bayi hacminde planı ve süresiyle denetlenir
// (kural, 2026-12-10; CLAUDE.md "Hız ve veritabanı denetimi").
//
// Üç kapı:
//  1. KAPSAM: `lib/` altındaki her üst düzey `watch*` sorgusu aşağıdaki [_ekranSorgulari]
//     listesinde olmak ZORUNDADIR. Yeni sorgu yazan, onu buraya eklemeden yeşil alamaz —
//     denetimden kaçan sorgu yoktur.
//  2. PLAN: yakalanan her SELECT'in planında geçici dizin, korelasyonlu alt sorguda tarama ya da
//     birleştirmenin iç döngüsünde tarama olamaz ([SorguDenetcisi]).
//  3. SÜRE: ilk değer [_butceMs] içinde gelmeli. Telefon bu makineden ~4 kat yavaştır; bütçe
//     telefonda saniyenin altında kalacak biçimde seçildi.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/data/sorgu_dizinleri.dart';
import 'package:sipario/rehber/gorev_ilerlemesi.dart' show watchGorevDurumu;
import 'package:sipario/repo/customer_repository.dart' show watchFavoriUrunler;
import 'package:sipario/repo/gider_onayi.dart' show watchBekleyenGiderSayisi;
import 'package:sipario/repo/tenant_settings_repository.dart' show watchDukkanKonumu, watchHazirlananUrun, watchTekKisilik;
import 'package:sipario/screens/cagri/cagri_gunlugu.dart'
    show CagriSuzgeci, aramaKayitlariAkisi, watchAktifKullanicilar, watchCagriGunuOzeti;
import 'package:sipario/screens/customers/borclular_verisi.dart'
    show watchBorcluMusteriler, watchBorcluSiparisleri, watchBorcluDefteri, watchIsletmeProfili;
import 'package:sipario/screens/customers/customer_ledger.dart'
    show watchLedger, watchHesapHareketleri;
import 'package:sipario/screens/customers/customer_list_screen.dart'
    show
        MusteriSirasi,
        MusteriSuzgeci,
        watchCustomerRows,
        watchCustomers,
        watchDebtCount,
        watchMusteriListeSayisi,
        watchMusteriSayilari;
import 'package:sipario/screens/customers/musteri_ozel_fiyatlari.dart' show watchOzelFiyatlar;
import 'package:sipario/screens/orders/harita_sorgulari.dart' show watchHaritaDuraklari;
import 'package:sipario/screens/orders/katalog_sorgulari.dart' show watchCokSatanlar;
import 'package:sipario/screens/orders/order_list_parts.dart' show watchKuryeSuzgecAdaylari;
import 'package:sipario/screens/orders/order_musteri_sorgulari.dart'
    show
        watchAcikSiparisler,
        watchBirincilAdresler,
        watchBirincilTelefonlar,
        watchGecmisSiparisler,
        watchKatalogUrunleri,
        watchMusteri,
        watchMusteriSiparisGecmisi;
import 'package:sipario/screens/orders/order_queries.dart'
    show
        OrderFilter,
        watchAcikSiparisSayisi,
        watchIptalTalebi,
        watchOrderItemsSummary,
        watchOrderLines,
        watchOrderLinesByOrder,
        watchOrders,
        watchSiparisKoduTercihi,
        watchSiparisTahsilati,
        watchSiparisTahsilatlari;
import 'package:sipario/screens/orders/siparis_detay_kartlari.dart' show watchSiparisOlaylari;
import 'package:sipario/screens/orders/siparis_liste_sorgulari.dart'
    show
        watchAcikSiparisSayilari,
        watchGonderilmemisSiparisler,
        watchKapanisZamanlari,
        watchSekmeSayilari,
        watchSonGunler;
import 'package:sipario/screens/orders/siparis_tekrari.dart' show watchSonSiparis;
import 'package:sipario/screens/products/product_list_screen.dart' show watchProducts;
import 'package:sipario/screens/kasa/tarih_araligi.dart';
import 'package:sipario/data/tr_gun.dart' show trGunu;
import 'package:sipario/screens/products/urun_sayilari.dart';
import 'package:sipario/screens/isletme/ayarlar/ayar_ozeti.dart';
import 'package:sipario/screens/isletme/kurye_ozeti.dart' show watchKuryeDetayi, watchKuryeListesi;
import 'package:sipario/screens/kurye/kurye_verisi.dart' show watchKuryeGunu, watchKuryeKasasi;
import 'package:sipario/screens/raporlar/rapor_verisi.dart' show RaporKiyasi, toplamAlacak;
import 'package:sipario/screens/shell/ana_ozet.dart' show watchAnaOzet, watchSonHareketler;
import 'package:sipario/screens/shell/bugun_ozeti.dart' show watchBugunOzeti;
import 'package:sipario/screens/shell/cekmece_ozeti.dart' show watchCekmeceOzeti;
import 'package:sipario/repo/team.dart'
    show
        watchAktifKuryeler,
        watchAtamaHedefleri,
        watchKuryeEzmeleri,
        watchKuryeIzinleri,
        watchOturumKuryeIzinleri,
        watchTeam,
        watchYoneticiler;

import '../support/yuk_hacmi.dart';

/// Bir ekran sorgusunun ilk değeri için PC bütçesi.
const _butceMs = 400;

typedef _Akis = Stream<Object?> Function(AppDatabase db);

const _m = YukHacmi.ornekMusteri;
const _o = YukHacmi.ornekSiparis;
const _k = YukHacmi.kurye;

/// DENETLENEN SORGULAR. Anahtarın ilk sözcüğü fonksiyon adıdır (kapsam kapısı onu arar);
/// aynı fonksiyonun ekranda kullanılan farklı kipleri ayrı satırdır.
final Map<String, _Akis> _ekranSorgulari = {
  // Müşteriler sekmesi
  'watchMusteriSayilari': (db) => watchMusteriSayilari(db),
  'watchMusteriSayilari kurye': (db) => watchMusteriSayilari(db, kullaniciId: _k),
  'watchCustomerRows yeni': (db) =>
      watchCustomerRows(db, '', sira: MusteriSirasi.eklenme, limit: 100, adresteAra: true),
  'watchCustomerRows A–Z': (db) =>
      watchCustomerRows(db, '', sira: MusteriSirasi.ad, limit: 100, adresteAra: true),
  'watchCustomerRows son sipariş': (db) =>
      watchCustomerRows(db, '', sira: MusteriSirasi.sonSiparis, limit: 100, adresteAra: true),
  'watchCustomerRows borçlu': (db) => watchCustomerRows(db, '',
      sira: MusteriSirasi.bakiye, suzgec: MusteriSuzgeci.borclu, limit: 100, adresteAra: true),
  'watchCustomerRows konumsuz': (db) => watchCustomerRows(db, '',
      sira: MusteriSirasi.ad, suzgec: MusteriSuzgeci.konumsuz, limit: 100, adresteAra: true),
  'watchCustomerRows arama': (db) =>
      watchCustomerRows(db, 'fener 12', sira: MusteriSirasi.ad, limit: 100, adresteAra: true),
  'watchCustomerRows telefon': (db) => watchCustomerRows(db, '0555 000 12', limit: 30),
  'watchCustomerRows kurye': (db) =>
      watchCustomerRows(db, '', sira: MusteriSirasi.ad, limit: 100, kullaniciId: _k),
  'watchMusteriListeSayisi': (db) => watchMusteriListeSayisi(db, '', adresteAra: true),
  'watchMusteriListeSayisi arama': (db) =>
      watchMusteriListeSayisi(db, 'fener 12', adresteAra: true),
  'watchDebtCount': (db) => watchDebtCount(db),
  'watchCustomers': (db) => watchCustomers(db, 'müşteri 12'),
  // Bugün: onay bekleyen kurye giderleri (2026-12-17)
  'watchBekleyenGiderSayisi': (db) => watchBekleyenGiderSayisi(db),
  // Siparişler sekmesi
  'watchOrders açık': (db) => watchOrders(db, OrderFilter.acik),
  'watchOrders teslim': (db) => watchOrders(db, OrderFilter.teslim, gun: DateTime.now()),
  'watchOrders iptal': (db) => watchOrders(db, OrderFilter.iptal, gun: DateTime.now()),
  'watchOrders borçlu': (db) => watchOrders(db, OrderFilter.borclu),
  'watchOrders kurye': (db) => watchOrders(db, OrderFilter.acik, assignedTo: _k),
  'watchOrders müşteri': (db) => watchOrders(db, OrderFilter.tumu, musteriId: _m),
  'watchSekmeSayilari': (db) => watchSekmeSayilari(db, gun: DateTime.now()),
  'watchSonGunler': (db) => watchSonGunler(db, bugun: DateTime.now()),
  'watchAcikSiparisSayilari': watchAcikSiparisSayilari,
  'watchAcikSiparisSayisi': (db) => watchAcikSiparisSayisi(db),
  'watchKapanisZamanlari': watchKapanisZamanlari,
  'watchGonderilmemisSiparisler': watchGonderilmemisSiparisler,
  'watchOrderLinesByOrder': watchOrderLinesByOrder,
  'watchOrderItemsSummary': watchOrderItemsSummary,
  'watchBirincilAdresler': (db) => watchBirincilAdresler(db),
  'watchBirincilTelefonlar': (db) => watchBirincilTelefonlar(db),
  'watchSiparisTahsilatlari': watchSiparisTahsilatlari,
  'watchSiparisKoduTercihi': watchSiparisKoduTercihi,
  'watchKuryeSuzgecAdaylari': watchKuryeSuzgecAdaylari,
  'watchHaritaDuraklari': watchHaritaDuraklari,
  // Sipariş ve müşteri ayrıntısı
  'watchOrderLines': (db) => watchOrderLines(db, _o),
  'watchSiparisTahsilati': (db) => watchSiparisTahsilati(db, _o),
  'watchIptalTalebi': (db) => watchIptalTalebi(db, _o),
  'watchSiparisOlaylari': (db) => watchSiparisOlaylari(db, _o),
  'watchMusteri': (db) => watchMusteri(db, _m),
  'watchMusteriSiparisGecmisi': (db) => watchMusteriSiparisGecmisi(db, _m, limit: 20),
  'watchGecmisSiparisler': (db) => watchGecmisSiparisler(db, _m, _o),
  'watchAcikSiparisler': (db) => watchAcikSiparisler(db, _m),
  'watchSonSiparis': (db) => watchSonSiparis(db, _m),
  'watchLedger': (db) => watchLedger(db, _m),
  'watchHesapHareketleri': (db) => watchHesapHareketleri(db, _m),
  'watchOzelFiyatlar': (db) => watchOzelFiyatlar(db, _m),
  'watchFavoriUrunler': (db) => watchFavoriUrunler(db, _m),
  // Yeni sipariş
  'watchKatalogUrunleri': watchKatalogUrunleri,
  'watchCokSatanlar': (db) => watchCokSatanlar(db),
  'watchProducts': (db) => watchProducts(db),
  'watchHazirlananUrun': watchHazirlananUrun,
  // Borçlular
  'watchBorcluMusteriler': watchBorcluMusteriler,
  'watchBorcluSiparisleri': (db) => watchBorcluSiparisleri(db, _borcluIdler),
  'watchBorcluDefteri': (db) => watchBorcluDefteri(db, _borcluIdler),
  'watchIsletmeProfili': watchIsletmeProfili,
  // Bugün, çekmece, rehber
  'watchBugunOzeti': (db) => watchBugunOzeti(db),
  'watchBugunOzeti kurye': (db) => watchBugunOzeti(db, assignedTo: _k),
  'watchAnaOzet': (db) => watchAnaOzet(db),
  'watchSonHareketler': (db) => watchSonHareketler(db),
  'watchCekmeceOzeti': (db) => watchCekmeceOzeti(db),
  'watchGorevDurumu': (db) => watchGorevDurumu(db, kuryeMi: false),
  'watchGorevDurumu kurye': (db) => watchGorevDurumu(db, kuryeMi: true, kullaniciId: _k),
  // Ekip ve yetki (küçük tablolar)
  'watchTeam': watchTeam,
  'watchAktifKuryeler': watchAktifKuryeler,
  'watchAtamaHedefleri': watchAtamaHedefleri,
  'watchYoneticiler': watchYoneticiler,
  'watchAktifKullanicilar': watchAktifKullanicilar,
  'watchCagriGunuOzeti': watchCagriGunuOzeti,
  'aramaKayitlariAkisi tümü': (db) => aramaKayitlariAkisi(db),
  'aramaKayitlariAkisi cevapsız': (db) => aramaKayitlariAkisi(db, suzgec: CagriSuzgeci.cevapsiz),
  'aramaKayitlariAkisi kayıtsız': (db) => aramaKayitlariAkisi(db, suzgec: CagriSuzgeci.kayitsiz),
  'aramaKayitlariAkisi kişi': (db) => aramaKayitlariAkisi(db, kullaniciId: _k),
  'watchKuryeIzinleri': watchKuryeIzinleri,
  'watchKuryeEzmeleri': (db) => watchKuryeEzmeleri(db, _k),
  'watchOturumKuryeIzinleri': watchOturumKuryeIzinleri,
  // Raporlar (dilim 7) — tek seferlik okuma, akış değil; seçili dönem + önceki dönem birlikte
  'raporOku 7 gün': (db) => Stream.fromFuture(RaporKiyasi.oku(db, _rapor(7))),
  'raporOku 14 gün': (db) => Stream.fromFuture(RaporKiyasi.oku(db, _rapor(14))),
  'toplamAlacak': (db) => Stream.fromFuture(toplamAlacak(db)),
  // Ürünler (dilim 8) — kart rozeti ve pencere alt başlığı
  'watchBugunSatilanlar': (db) => watchBugunSatilanlar(db, trGunu(DateTime.now())),
  'watchAyarOzeti': watchAyarOzeti,
  'watchTekKisilik': watchTekKisilik,
  // Dükkân konumu (2026-12-16) — işletme bilgileri satırı ve sipariş haritası
  'watchDukkanKonumu': watchDukkanKonumu,
  // Kuryeler sayfası ve kurye sayfası (dilim 8)
  'watchKuryeListesi': watchKuryeListesi,
  'watchKuryeDetayi': (db) => watchKuryeDetayi(db, _k),
  // Kurye kabuğu (dilim 9) — Teslimatlar ve Kasam sekmeleri
  'watchKuryeGunu': (db) => watchKuryeGunu(db, _k),
  'watchKuryeKasasi': (db) => watchKuryeKasasi(db, _k),
  'urunKullanimi': (db) => Stream.fromFuture(urunKullanimi(db, 'p1', trGunu(DateTime.now()))),
};

TarihAraligi _rapor(int gun) {
  final b = DateTime.now();
  return TarihAraligi.son(DateTime(b.year, b.month, b.day), gun);
}

/// Borçlular ekranının gerçek çağrısı: bütün borçluların kimlikleri (hacimde 2 bin).
final _borcluIdler = [for (var i = 5; i <= YukHacmi.musteri; i += 5) 'c${'$i'.padLeft(5, '0')}'];

/// `lib/` altındaki üst düzey `watch*` sorgularının adları.
Set<String> _kaynaktakiSorgular() {
  final desen = RegExp(r'^Stream<.*> (watch\w+)\(', multiLine: true);
  return {
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('.dart'))
        for (final m in desen.allMatches(f.readAsStringSync())) m.group(1)!,
  };
}

void main() {
  late SorguDenetcisi denetci;
  late AppDatabase db;

  setUpAll(() async {
    denetci = SorguDenetcisi();
    db = denetci.veritabani();
    await YukHacmi.kur(db);
  });
  tearDownAll(() => db.close());

  test('KAPSAM: lib/ altındaki her watch* sorgusu bu denetimin listesinde', () {
    final denetlenen = {for (final k in _ekranSorgulari.keys) k.split(' ').first};
    final eksik = _kaynaktakiSorgular().difference(denetlenen);
    expect(eksik, isEmpty,
        reason: 'Denetimsiz ekran sorgusu: bu fonksiyonları test/veri/sorgu_plani_test.dart '
            '_ekranSorgulari listesine ekleyin (CLAUDE.md "Hız ve veritabanı denetimi")');
  });

  for (final MapEntry(key: ad, value: akis) in _ekranSorgulari.entries) {
    test('$ad: büyük bayi hacminde planı temiz ve $_butceMs ms içinde', () async {
      denetci.sifirla();
      final sure = Stopwatch()..start();
      await akis(db).first.timeout(const Duration(seconds: 20));
      sure.stop();

      expect(denetci.sorgular, isNotEmpty, reason: 'akış hiç sorgu koşmadı');
      final ihlaller = await denetci.ihlaller(db);
      expect(ihlaller, isEmpty, reason: ihlaller.join('\n'));
      expect(sure.elapsedMilliseconds, lessThan(_butceMs),
          reason: '$ad ilk değeri ${sure.elapsedMilliseconds} ms sürdü');
    });
  }

  // Denetçinin kendisi: 2026-12-10 öncesi şemayı (birleştirme dizinleri yok) geri kurunca
  // Müşteriler sekmesinin sorguları KIRMIZI vermeli. Vermezse yukarıdaki yeşiller bir şey
  // kanıtlamaz.
  test('DENETÇİ: dizinler silinince Müşteriler sekmesinin sorguları ihlal verir', () async {
    const dizinler = ['idx_addresses_customer', 'idx_orders_customer_occurred'];
    try {
      for (final d in dizinler) {
        await db.customStatement('DROP INDEX $d');
      }
      denetci.sifirla();
      await watchMusteriSayilari(db).first;
      await watchCustomerRows(db, '', sira: MusteriSirasi.sonSiparis, limit: 100).first;
      final ihlaller = await denetci.ihlaller(db);
      expect(ihlaller, isNotEmpty);
      expect(ihlaller.join('\n'), contains('customer_addresses'));
    } finally {
      await sorguDizinleriniKur(db);
    }
  });
}
