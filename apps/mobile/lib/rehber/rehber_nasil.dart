// KATMAN C'NİN METNİ — "nasıl yapılır" tarifleri.
//
// BU KATMAN, TURUN ATLANABİLİR OLMASININ BEDELİNİ ÖDER. Bir tur en iyi ihtimalle bir kez
// izlenir ve unutulur; kullanıcının aylar sonra "veresiyeyi nasıl tahsil ediyordum" diye
// soracağı yer burasıdır. Bu yüzden tarifler GÖREV bazlıdır, ekran bazlı değil: kullanıcı
// hangi ekranda olduğunu değil, ne yapmak istediğini bilir.
//
// ⚠️ METİN SÖZLEŞMEDİR (testler kilitler). Yazım kuralı: tek cümle nokta almaz, süsleme
// işareti yok, İngilizce terim yok.
//
// [NasilYapilir.etiketler] esnafın kullandığı EŞ ANLAMLILARDIR: "borç" araması "veresiye"
// maddesini bulmalı, "eleman" araması "kurye"yi. Arama aksana bakmaz (`rehber_modeli.dart`).

import 'rehber_modeli.dart';

/// Bütün tarifler, kartta çizilecek sırayla. Sıra keyfi değil KULLANIM SIKLIĞIDIR: günde
/// onlarca kez yapılan iş (sipariş girmek) en üstte, yılda bir yapılan (kurye eklemek) altta.
const List<NasilYapilir> kNasilYapilir = [
  // ── Günlük iş ──────────────────────────────────────────────────────────────────────────
  NasilYapilir(
    baslik: 'Yeni sipariş girmek',
    kategori: NasilKategori.siparis,
    hedef: NasilHedef.siparisler,
    etiketler: ['sipariş ekle', 'satış', 'kayıt'],
    adimlar: [
      'Alt menüdeki artı düğmesine bas',
      'Sipariş Ekle satırını seç',
      'Müşteriyi ara ve seç, kayıtlı değilse yeni müşteri aç',
      'Ürünleri ve adetlerini gir',
      'Kaydet düğmesine bas, sipariş açık listesine düşer',
    ],
  ),
  NasilYapilir(
    baslik: 'Telefonla gelen çağrıdan sipariş açmak',
    kategori: NasilKategori.siparis,
    hedef: NasilHedef.cagrilar,
    etiketler: ['arayan', 'telefon', 'çağrı'],
    adimlar: [
      'Telefon çaldığında ekranda müşteri kartı çıkar',
      'Kartın üzerindeki sipariş oluştur düğmesine bas',
      'Müşteri kendiliğinden seçili gelir, ürünleri girmen yeter',
      'Numara kayıtlı değilse aynı karttan yeni müşteri açabilirsin',
    ],
  ),
  NasilYapilir(
    baslik: 'Siparişi teslim etmek',
    kategori: NasilKategori.para,
    hedef: NasilHedef.siparisler,
    etiketler: ['teslimat', 'kapattım', 'bitir'],
    adimlar: [
      'Siparişler ekranından satıra dokun',
      'Teslim edildi düğmesine bas',
      'Parayı nasıl aldığını seç: nakit, kart, havale ya da veresiye',
      'İnternet yoksa da kaydedilir, bağlantı gelince kendiliğinden gönderilir',
    ],
  ),
  NasilYapilir(
    baslik: 'Veresiye yazmak',
    kategori: NasilKategori.para,
    hedef: NasilHedef.borclular,
    etiketler: ['borç', 'defter', 'sonra alırım'],
    adimlar: [
      'Siparişi teslim ederken ödeme tipinde veresiye seç',
      'Tutar müşterinin borcuna eklenir',
      'Borcu müşteri kartından ve Borçlular ekranından takip edersin',
    ],
  ),
  NasilYapilir(
    baslik: 'Veresiye tahsil etmek',
    kategori: NasilKategori.para,
    hedef: NasilHedef.borclular,
    etiketler: ['borç aldım', 'ödeme aldım', 'kapattı'],
    adimlar: [
      'Müşteri kartını aç',
      'Tahsilat düğmesine bas',
      'Aldığın tutarı ve nasıl aldığını gir',
      'Borç kendiliğinden düşer, kayıt deftere yazılır',
    ],
  ),
  NasilYapilir(
    baslik: 'Kapıda iskonto yapmak',
    kategori: NasilKategori.para,
    hedef: NasilHedef.siparisler,
    etiketler: ['indirim', 'fiyat kırma', 'yuvarlama'],
    adimlar: [
      'Sipariş kartını aç',
      'İskonto satırına dokun ve düşülecek tutarı gir',
      'İskonto kayıt olarak durur, sonradan kimin yaptığı görünür',
    ],
  ),

  // ── Müşteri ────────────────────────────────────────────────────────────────────────────
  NasilYapilir(
    baslik: 'Yeni müşteri kaydetmek',
    kategori: NasilKategori.musteri,
    hedef: NasilHedef.musteriler,
    etiketler: ['müşteri ekle', 'telefon defteri', 'kayıt aç'],
    adimlar: [
      'Alt menüdeki artı düğmesine bas ve Müşteri Ekle satırını seç',
      'Ad, telefon ve adres gir',
      'Yazmak istemiyorsan alanların yanındaki mikrofon işaretine basıp söyleyebilirsin',
      'Kaydettiğin an arayan tanıma bu numarayı bilir',
    ],
  ),
  NasilYapilir(
    baslik: 'Bir müşteriye ikinci telefon ya da adres eklemek',
    kategori: NasilKategori.musteri,
    hedef: NasilHedef.musteriler,
    etiketler: ['ev iş', 'ikinci numara', 'şube'],
    adimlar: [
      'Müşteri kartını aç',
      'Düzenle düğmesine bas',
      'Telefon ya da adres bölümündeki ekle satırını kullan',
      'Hangisinin birincil olduğunu işaretleyebilirsin',
    ],
  ),
  NasilYapilir(
    baslik: 'Müşterinin konumunu düzeltmek',
    kategori: NasilKategori.musteri,
    hedef: NasilHedef.musteriler,
    etiketler: ['harita', 'pin', 'adres yanlış'],
    adimlar: [
      'Müşterinin kapısındayken müşteri kartını aç',
      'Konumu güncelle düğmesine bas',
      'Bulunduğun nokta adrese kaydedilir, sonraki teslimatlar oraya gider',
      'Konum alınamazsa teslimat yine de engellenmez',
    ],
  ),
  NasilYapilir(
    baslik: 'Borç hatırlatma mesajı göndermek',
    kategori: NasilKategori.para,
    hedef: NasilHedef.borclular,
    etiketler: ['sms', 'yazışma', 'borcunu iste'],
    kitle: RehberKitle.yonetici,
    adimlar: [
      'Müşteri kartını aç',
      'Hatırlatma düğmesine bas',
      'Borcu yazan hazır mesaj açılır, göndermeden önce değiştirebilirsin',
    ],
  ),
  NasilYapilir(
    baslik: 'Müşteriye sipariş mesajı göndermek',
    kategori: NasilKategori.musteri,
    hedef: NasilHedef.siparisler,
    etiketler: ['bilgilendirme', 'whatsapp', 'yola çıktı', 'teslim edildi'],
    adimlar: [
      'Siparişe dokun',
      'Bilgilendirme Mesajı Gönder düğmesine dokunup mesajı seç',
      'Sipariş bilgileriyle dolu mesaj WhatsApp\'ta açılır, göndermeden önce değiştirebilirsin',
    ],
  ),
  NasilYapilir(
    baslik: 'Yeni mesaj eklemek',
    kategori: NasilKategori.musteri,
    hedef: NasilHedef.mesajlar,
    etiketler: ['mesaj şablonu', 'hazır mesaj', 'kampanya'],
    kitle: RehberKitle.yonetici,
    adimlar: [
      'Menüden Mesajlar\'ı aç',
      'Yeni Mesaj Ekle düğmesine bas',
      'Mesajın adını ve metnini yaz, kaydet',
      'Mesaj bundan sonra her siparişin ayrıntısında görünür',
    ],
  ),
  NasilYapilir(
    baslik: 'Müşteriyi kara listeye almak',
    kategori: NasilKategori.musteri,
    hedef: NasilHedef.musteriler,
    etiketler: ['engelle', 'sipariş almak istemiyorum'],
    kitle: RehberKitle.yonetici,
    adimlar: [
      'Müşteri kartını aç',
      'Düzenle düğmesine bas ve kara liste anahtarını çevir',
      'Numara aradığında ekranda uyarı çıkar, kayıtları silinmez',
    ],
  ),

  // ── Ürün ───────────────────────────────────────────────────────────────────────────────
  NasilYapilir(
    baslik: 'Ürün eklemek ya da fiyatını değiştirmek',
    kategori: NasilKategori.urun,
    hedef: NasilHedef.urunler,
    etiketler: ['zam', 'katalog', 'ürün listesi'],
    kitle: RehberKitle.yonetici,
    adimlar: [
      'Menüden Yönetim başlığındaki Ürünler sayfasını aç',
      'Yeni ürün için üstteki ekle düğmesine bas',
      'Var olan ürünün fiyatını değiştirmek için satıra dokun',
      'Değişiklik yalnız bundan sonraki siparişleri etkiler, eski siparişler olduğu gibi kalır',
    ],
  ),
  NasilYapilir(
    baslik: 'Biten ürünü listeden kaldırmak',
    kategori: NasilKategori.urun,
    hedef: NasilHedef.urunler,
    etiketler: ['stok', 'tükendi', 'yok'],
    adimlar: [
      'Ürünler sayfasını aç',
      'Ürünün stokta yok anahtarını çevir',
      'Sipariş ekranında görünmez olur, geçmiş siparişlerde adı kalır',
      'Hiç kullanmayacağın ürünü formun altındaki Ürünü sil düğmesiyle silebilirsin',
    ],
  ),

  // ── Ekip ve teslimat ───────────────────────────────────────────────────────────────────
  NasilYapilir(
    baslik: 'Siparişi kuryeye vermek',
    kategori: NasilKategori.siparis,
    hedef: NasilHedef.siparisler,
    etiketler: ['atama', 'dağıt', 'ver'],
    kitle: RehberKitle.yonetici,
    adimlar: [
      'Sipariş kartını aç',
      'Kurye satırına dokun ve kişiyi seç',
      'Kuryenin telefonuna bildirim gider ve sipariş onun listesine düşer',
    ],
  ),
  NasilYapilir(
    baslik: 'Teslim sırasını değiştirmek',
    kategori: NasilKategori.siparis,
    hedef: NasilHedef.siparisler,
    etiketler: ['rota', 'sıralama', 'yol'],
    kitle: RehberKitle.yonetici,
    adimlar: [
      'Siparişler ekranında satırdaki tutamacı basılı tut ve sürükle',
      'Oto sıralama düğmesi adreslere göre kendiliğinden bir sıra önerir',
      'Tutamacın sağda mı solda mı duracağını Ayarlar sayfasından seçersin',
    ],
  ),
  NasilYapilir(
    baslik: 'Kurye eklemek ve parola vermek',
    kategori: NasilKategori.kurye,
    hedef: NasilHedef.kuryeler,
    etiketler: ['eleman', 'personel', 'giriş bilgisi'],
    kitle: RehberKitle.yonetici,
    adimlar: [
      'Yeni kurye hesabı bilgisayardan web panelinde açılır',
      'Kullanıcı adını ve parolayı kuryeye ilet, girişte firma kodu da gerekir',
      'Firma kodu Kuryeler sayfasının altında yazar',
      'Parola bir daha okunamaz, unutulursa kurye sayfasındaki Düzenle ile yenisini yazarsın',
    ],
  ),
  NasilYapilir(
    baslik: 'Kuryenin yetkilerini değiştirmek',
    kategori: NasilKategori.kurye,
    hedef: NasilHedef.kuryeler,
    etiketler: ['izin', 'kısıt', 'görebilsin mi'],
    kitle: RehberKitle.yonetici,
    adimlar: [
      'Kuryeler sayfasının sağ üstündeki kalkan düğmesine bas',
      'Bütün kuryeler için anahtarları aç ya da kapat, hazır şablonlardan birini de seçebilirsin',
      'Tek bir kuryeye farklı yetki için kurye sayfasındaki Yetkiler düğmesine bas',
      'Kişiye özel yetki Özel rozetiyle görünür, varsayılana dön ile geri alınır',
    ],
  ),

  // ── Kasa ───────────────────────────────────────────────────────────────────────────────
  NasilYapilir(
    baslik: 'Kasayı devretmek',
    kategori: NasilKategori.kurye,
    hedef: NasilHedef.kasa,
    etiketler: ['gün sonu', 'para teslim', 'devir'],
    kitle: RehberKitle.kurye,
    adimlar: [
      'Gün Sonu ekranını aç',
      'Kasa devri bölümüne gir',
      'Elindeki parayı say ve sayılan tutarı yaz',
      'Beklenen tutarla farkı varsa kayıtta görünür, düzeltilmez',
    ],
  ),
  NasilYapilir(
    baslik: 'Günü kapatmak',
    kategori: NasilKategori.kurye,
    hedef: NasilHedef.kasa,
    etiketler: ['kapanış', 'akşam hesabı', 'gün sonu'],
    kitle: RehberKitle.yonetici,
    adimlar: [
      'Gün Sonu ekranını aç',
      'Rakamları kontrol et: ciro, tahsilat, veresiye, gider',
      'Günü kapat düğmesine bas',
      'Kapanan gün arşive geçer ve geçmiş hesaplarda durur',
    ],
  ),
  NasilYapilir(
    baslik: 'Yanlış kapanışı ya da devri geri almak',
    kategori: NasilKategori.kurye,
    hedef: NasilHedef.kasa,
    etiketler: ['hata', 'düzeltme', 'iptal'],
    adimlar: [
      'Gün Sonu ekranından ilgili kaydı aç',
      'Geri al düğmesine bas',
      'Kayıt silinmez, ters bir kayıtla dengelenir',
      'Böylece akşam gerçekte ne olduğu defterde görünür kalır',
    ],
  ),
  NasilYapilir(
    baslik: 'Saha gideri girmek',
    kategori: NasilKategori.kurye,
    hedef: NasilHedef.kasa,
    etiketler: ['benzin', 'masraf', 'harcama'],
    adimlar: [
      'Alt menüdeki artı düğmesine bas ve Gider Ekle satırını seç',
      'Gün Sonu ekranındaki Gider ekle satırını da kullanabilirsin',
      'Tutarı ve ne için harcandığını yaz',
      'Gider günün kasa hesabından düşülür',
    ],
  ),

  // ── Kurulum ve sorun ───────────────────────────────────────────────────────────────────
  NasilYapilir(
    baslik: 'Telefon çaldığında müşteri ekranda çıkmıyor',
    kategori: NasilKategori.sorun,
    hedef: NasilHedef.ayarlar,
    etiketler: ['arayan tanıma', 'çalışmıyor', 'izin', 'pil'],
    adimlar: [
      'Ayarlar sayfasını aç ve Uygulama bölümüne in',
      'Arayan tanıma anahtarının açık olduğundan emin ol',
      'Arayan tanıma kurulumu satırına basıp izinleri adım adım yeniden ver',
      'Pil ayarı adımını atlama, telefonun pil yönetimi uygulamayı arka planda kapatıyor olabilir',
    ],
  ),
  NasilYapilir(
    baslik: 'Bazı numaralar için ekran çıkmasın',
    kategori: NasilKategori.sorun,
    hedef: NasilHedef.muaf,
    etiketler: ['muaf', 'tedarikçi', 'kendi numaram'],
    kitle: RehberKitle.yonetici,
    adimlar: [
      'Menüden Tanımlamalar başlığını aç, Muaf numaralar sayfasına gir',
      'Numarayı ekle',
      'O numara aradığında çağrı ekranı gösterilmez',
    ],
  ),
  NasilYapilir(
    baslik: 'İnternet yokken çalışmak',
    kategori: NasilKategori.sorun,
    etiketler: ['bağlantı', 'çevrimdışı', 'sinyal yok'],
    adimlar: [
      'Hiçbir şey yapman gerekmez, uygulama internetsiz de tam çalışır',
      'Girdiğin kayıtlar telefonda bekler',
      'Bağlantı gelince kendiliğinden gönderilir, ekranın üstündeki şerit kaybolur',
      'Şerit uzun süre kalıyorsa ekranı aşağı çekip yenile',
    ],
  ),
  NasilYapilir(
    baslik: 'Koyu temayı açmak',
    kategori: NasilKategori.sorun,
    hedef: NasilHedef.ayarlar,
    etiketler: ['gece', 'karanlık', 'görünüm'],
    adimlar: [
      'Ayarlar sayfasını aç ve Uygulama bölümüne in',
      'Koyu tema anahtarını çevir',
    ],
  ),
  NasilYapilir(
    baslik: 'Rehberi baştan göstermek',
    kategori: NasilKategori.sorun,
    hedef: NasilHedef.ayarlar,
    etiketler: ['tur', 'yardım', 'sıfırla'],
    adimlar: [
      'Yardım sayfasının en altındaki Rehberi baştan göster düğmesine bas',
      'Aynı satır Ayarlar sayfasının Uygulama bölümünde de var',
      'Bütün ekran turları ve ilk adımlar listesi geri gelir',
    ],
  ),
];

/// Role göre süzülmüş ve aramaya uydurulmuş liste.
List<NasilYapilir> nasilYapilirListesi({required bool kuryeMi, String arama = ''}) => [
      for (final n in kNasilYapilir)
        if (n.kitle.kapsar(kuryeMi: kuryeMi) && n.eslesirMi(arama)) n,
    ];
