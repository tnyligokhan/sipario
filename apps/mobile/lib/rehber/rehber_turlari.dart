// KATMAN B'NİN METNİ — ANA EKRAN VE KABUK turları.
//
// Diğer ekranların turları `rehber_turlari_ekranlar.dart`ta (500 satır kuralı).
//
// ⚠️ BU DOSYA SÖZLEŞMEDİR. Başlıklar ve cümleler testlerle kilitli; kopyayı "iyileştirmek"
// testi kırar. Yazım kuralı: tek cümle nokta almaz, süsleme işareti yok, İngilizce terim yok.
//
// ══ 2026-09-04'TE BAŞTAN YAZILDI ═══════════════════════════════════════════════════════════
// Kullanıcı: *"Turlar rezalet, çok yüzeysel kalmış, sayfalara girdiğimde bir şeyleri
// işaretleyerek gösteriyor olmalıydı, mala anlatır gibi anlatmamız lazım."* Eleştiri
// doğruydu ve sebebi ölçülebilir: on iki yüzeyin YALNIZ YEDİSİNDE gerçek bir kutu işaret
// ediliyordu, geri kalanı ekranın ortasında duran karttı. Yani tur değil, özet geçiyordu.
//
// ÜÇ ŞEY DEĞİŞTİ:
//  1. **Çapa sayısı 7 → 35.** Bento tek parça yerine kutu kutu, alt gezinme tek parça yerine
//     sekme sekme işaret ediliyor. Bir ekranda kaç ayrı SORU cevaplanıyorsa o kadar adım var.
//  2. **Adım sayısı ~40 → ~85.** "Şurada rakamlar var" değil, "bu rakam nereden geliyor,
//     dokununca ne olur, tutmadığında nereye bakılır".
//  3. **Adımlar ETKİLEŞİMLİ olabiliyor** (`RehberAdim.dene`): delik gerçekten dokunulabilir
//     kalıyor ve kullanıcı hedefe kendi eliyle bastığında tur ilerliyor.
//
// ══ TURLAR BİRBİRİNE BAĞLANIR ══════════════════════════════════════════════════════════════
// Ana turun SON adımı "Müşteri sekmesine bas"tır ve etkileşimlidir: kullanıcı bastığında ana
// turu biter (görüldü yazılır), sekme değişir ve müşteriler turu kendiliğinden başlar. Aynı
// zincir müşteriler → siparişler → gün sonu diye sürer. Böylece rehber ekran ekran kopuk
// parçalar değil, tek bir gezinti oluyor.
//
// ⚠️ ETKİLEŞİMLİ ADIM YALNIZ SON ADIMDA EKRAN DEĞİŞTİREBİLİR. Ortada bir yerde ekran
// değiştiren bir `dene` konursa tur, yeni ekranın üstünde eski ekranın adımlarını anlatmaya
// devam eder (tur katmanı rotaların ÜSTÜNDE yaşıyor). Ekran içinde kalan eylemler —
// süzgeç çevirmek, gün değiştirmek, arama kutusuna dokunmak — her yerde kullanılabilir.

import 'rehber_modeli.dart';
import 'rehber_turlari_ekranlar.dart';
import 'rehber_turlari_kartlar.dart';

/// Bir yüzeyin tur adımları; turu olmayan yüzey boş liste döner.
List<RehberAdim> rehberTuru(RehberYuzey y) => switch (y) {
      RehberYuzey.ana => _ana,
      RehberYuzey.musteriler => musterilerTuru,
      RehberYuzey.siparisler => siparislerTuru,
      RehberYuzey.gunSonu => gunSonuTuru,
      RehberYuzey.musteriDetay => musteriDetayTuru,
      RehberYuzey.siparisDetay => siparisDetayTuru,
      RehberYuzey.urunler => urunlerTuru,
      RehberYuzey.kuryeler => kuryelerTuru,
      RehberYuzey.borclular => borclularTuru,
      RehberYuzey.cagriGunlugu => cagriGunluguTuru,
      RehberYuzey.harita => haritaTuru,
      RehberYuzey.ayarlar => ayarlarTuru,
    };

// ── ANA EKRAN ────────────────────────────────────────────────────────────────────────────
//
// İLK ADIM BAĞSIZDIR ve her turda öyledir: kullanıcı turun ne olduğunu ve nasıl kapatılacağını
// bir kutuya bakmadan önce öğrenmeli. Ayrıca bu, hedeflerin hiçbiri monte olmasa bile turun
// boş kalmamasını garanti eder (`?` düğmesi her koşulda bir şey göstermeli).
const List<RehberAdim> _ana = [
  RehberAdim(
    baslik: 'Sipario kullanmaya başlıyorsun',
    metin: 'Şimdi ekranı birlikte gezeceğiz ve her düğmenin ne işe yaradığını tek tek '
        'göstereceğim; işaretlenen yere bakman yeterli\n\n'
        'Canın istemezse Rehberi kapat düğmesine bas, hepsi kapanır ve '
        'Ayarlar sayfasından istediğin an geri açılır',
  ),

  // ── İlk adımlar kartı ──────────────────────────────────────────────────────────────────
  RehberAdim(
    hedef: 'ana.gorev',
    baslik: 'İlk adımlar listesi',
    metin: 'Uygulamayı kurar kurmaz yapman gereken işler burada sırayla yazıyor\n\n'
        'Bu maddeleri sen işaretlemezsin: ürünü eklediğin an ürün satırı, '
        'ilk müşteriyi kaydettiğin an müşteri satırı kendiliğinden çizilir '
        've hepsi bitince liste ekrandan tamamen kalkar',
  ),

  // ── Bento ızgarası — önce bütün, sonra kutu kutu ───────────────────────────────────────
  // 2026-12-03 (yeni arayüz, dilim 2): kutular prototipe göre yeniden adlandı — siyah
  // "Açık sipariş", "Kasadaki nakit", "Bugünkü ciro", "Alacak". "Ekip Çağrıları" düğmesi ve
  // "Son aktivite" listesi kalktı; "Dükkânı kim aradı" adımı artık arama kutusunu gösterir.
  RehberAdim(
    hedef: 'ana.bento',
    baslik: 'Günün dört rakamı',
    metin: 'Şu dört kutu dükkânın o anki hâlini gösterir\n\n'
        'Dördü de canlıdır: bir sipariş girdiğinde ya da para aldığında '
        'rakamlar kendiliğinden değişir, yenilemen gerekmez\n\n'
        'Şimdi dördünü tek tek anlatacağım',
  ),
  RehberAdim(
    hedef: 'ana.acikSiparis',
    baslik: 'Açık sipariş',
    metin: 'Henüz teslim edilmemiş sipariş sayısı ve tutarıdır\n\n'
        'Altında en uzun bekleyen siparişin ne kadar süredir beklediği yazar; '
        'kırk beş dakikayı geçen sipariş gecikmede sayılır\n\n'
        'Kutuya dokununca sipariş listesi açılır',
  ),
  RehberAdim(
    hedef: 'ana.kasa',
    baslik: 'Kasadaki nakit',
    metin: 'Şu an dükkânın kasasında olması gereken nakittir\n\n'
        'Kuryelerin elindeki para buraya girmez, altındaki küçük yazıda ayrıca görünür; '
        'kurye kasayı devredince oraya geçer',
  ),
  RehberAdim(
    hedef: 'ana.ciro',
    baslik: 'Bugünkü ciro',
    metin: 'Bugün teslim ettiğin siparişlerin toplamıdır\n\n'
        'Parası alınmış olsun ya da veresiyeye yazılmış olsun, teslim edilen her sipariş '
        'buraya girer; altında kaç teslim yaptığın ve dünkü ciro yazar',
  ),
  RehberAdim(
    hedef: 'ana.borclular',
    baslik: 'Alacak',
    metin: 'Müşterilerin sana olan toplam borcudur\n\n'
        'Altında bu borcun kaç müşteride olduğu ya da bugün ne kadar borç tahsil ettiğin yazar\n\n'
        'Dokununca yalnız borcu olan müşterileri gösteren liste açılır',
  ),

  // ── Arama ve son arama ─────────────────────────────────────────────────────────────────
  RehberAdim(
    hedef: 'ana.arama',
    baslik: 'Dükkânı kim aradı',
    metin: 'Telefon çaldığında arayanın adını ya da numarasını buraya yaz\n\n'
        'Kayıtlı müşteri çıkarsa yanındaki Sipariş düğmesiyle siparişini hemen açarsın; '
        'kimse çıkmazsa yeni müşteriyle sipariş açmayı önerir',
  ),
  RehberAdim(
    hedef: 'ana.sonArama',
    baslik: 'Son arama',
    metin: 'Dükkânı en son kim aradıysa burada yazar\n\n'
        'Sipariş aç düğmesine basınca o müşteriyle yeni sipariş açılır; '
        'numara kayıtlı değilse boş bir sipariş açılır ve müşteriyi orada seçersin',
  ),

  // ── Aktif siparişler ───────────────────────────────────────────────────────────────────
  RehberAdim(
    hedef: 'ana.aktivite',
    baslik: 'Aktif siparişler',
    metin: 'Teslim bekleyen siparişler burada kart kart yan yana durur, sağa kaydırarak gezersin\n\n'
        'Karta dokununca sipariş açılır, sağ alttaki onay düğmesi teslim adımını başlatır\n\n'
        'Kurye atanmamış siparişte Kuryeye ver yazar, oradan kuryeni seçersin',
  ),

  // ── Üst satır ──────────────────────────────────────────────────────────────────────────
  RehberAdim(
    hedef: 'ana.zil',
    baslik: 'Bildirimler',
    metin: 'Zilin üstündeki kırmızı rakam kaç okunmamış bildirimin olduğunu söyler\n\n'
        'Buraya kurye teslimatı, kasa devri ve borç uyarıları düşer; '
        'rakam yoksa okunmamış bildirim yok demektir',
  ),
  RehberAdim(
    hedef: 'ana.senkron',
    baslik: 'Bağlantı',
    metin: 'Bulut düğmesi kayıtlarının gönderilip gönderilmediğini söyler\n\n'
        'İnternet yokken uygulama TAM ÇALIŞIR, kayıtların telefonda birikir ve '
        'bağlantı gelince kendiliğinden gider; dokununca kaç kaydın beklediğini görürsün',
  ),
  RehberAdim(
    hedef: 'ana.menu',
    baslik: 'Menü',
    metin: 'Adının baş harflerinin yazdığı yuvarlak menüyü açar\n\n'
        'Ürünler, kuryeler, borçlular, sipariş haritası, çağrı geçmişi, '
        'ayarlar ve yardım bu menünün içinde',
  ),

  // ── Alt gezinme ────────────────────────────────────────────────────────────────────────
  RehberAdim(
    hedef: 'nav.fab',
    baslik: 'Artı düğmesi',
    metin: 'Yeni bir şey eklemenin ana yolu budur\n\n'
        'Basınca üç satır çıkar: Gider ekle, Müşteri ekle ve Sipariş oluştur\n\n'
        'Hangi ekranda olursan ol bu düğme hep aynı yerde durur',
  ),
  RehberAdim(
    hedef: 'nav.siparis',
    baslik: 'Sipariş sekmesi',
    metin: 'Bütün siparişler burada: teslim bekleyenler, yolda olanlar ve bitenler',
  ),
  RehberAdim(
    hedef: 'nav.gunSonu',
    baslik: 'Kasa sekmesi',
    metin: 'Akşam hesabını buradan yaparsın: günün cirosu, tahsilatı, veresiyesi ve gideri',
  ),
  // SON ADIM ETKİLEŞİMLİ VE ZİNCİRİN HALKASI: kullanıcı sekmeye bastığında bu tur biter,
  // ekran değişir ve müşteriler turu kendiliğinden başlar.
  RehberAdim(
    hedef: 'nav.musteri',
    baslik: 'Şimdi müşterilere bakalım',
    metin: 'Alt menüdeki dört sekme uygulamanın dört ana ekranıdır\n\n'
        'Müşteri sekmesine bas, gezmeye oradan devam edelim',
    dene: 'Müşteri sekmesine bas',
  ),
];
