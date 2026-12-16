// UYGULAMA İÇİ GÜNCELLEME — sözleşme ve SAF kurallar.
//
// GEÇİCİ ÖZELLİK (kullanıcı kararı 2026-07-28): pilot bayilere sürekli APK yollamamak için.
// Mağaza sürümüne çıkıldığında güncellemeyi Play yapacak ve bu modül tamamen ölecek. O yüzden
// her şey `saha` kanalına kapalı: `magaza` derlemesinde tek satırı bile koşmaz.
//
// Bu dosya AĞA, DOSYAYA ve PLATFORMA DOKUNMAZ — yalnız veri ve karar. Böylece sürüm
// karşılaştırması ve JSON çözümlemesi düz `test()` ile sınanabiliyor.
//
// SUNUCU SÖZLEŞMESİ (lead'in CI işhattı üretir, GitHub Releases `saha` etiketinde durur):
// ```json
// {
//   "yapim": 128,
//   "surum": "0.9.0",
//   "apk_arm64": "https://.../Sipario-0.9.0-saha-arm64.apk",
//   "apk_evrensel": "https://.../Sipario-0.9.0-saha-evrensel.apk",
//   "boyut_arm64": 30204268,
//   "boyut_evrensel": 79600000
// }
// ```
//
// ⚠️ DOSYA ADI SÖZLEŞMENİN PARÇASI DEĞİLDİR — yalnız `surum.json`un ADI sabittir. İstemci
// indirme adresini bu alanlardan OKUR, kurmaz; CI adları 2026-09-12'de sürüm ve kanal taşıyacak
// biçimde değiştirildi ve istemci tarafında tek satır kod değişmedi. Adı burada okuyup
// kendisi kuran bir istemci yazılsaydı o değişiklik sahadaki her telefonu kırardı.

import 'dart:convert';

import '../bildirim/bildirim_sozlesmesi.dart';

/// Dağıtım kanalı — derleme sabiti (`--dart-define=SIPARIO_KANAL=saha|test`).
/// Tanımsızsa `magaza` sayılır: güncelleme yolu KAPALI varsayılan güvenlidir.
const String kKanal = String.fromEnvironment('SIPARIO_KANAL', defaultValue: 'magaza');

/// Güncelleme bilgisinin çekildiği adres — KANALA GÖRE değişir, yuvarlanan release etiketi.
///
/// ⚠️ BU SATIR 2026-08-09'DAN ÖNCE SABİT `saha` İDİ VE ARIZANIN KENDİSİYDİ. O tarihte ölçüldü:
/// `saha-apk` iş akışı `dev` dalına her push'ta tetikleniyor ve `saha` release'ini güncelliyordu;
/// uygulama da bu sabit adrese baktığı için **sahadaki bayilerin telefonları `dev`'e atılan her
/// commit'le kendi kendine güncelleniyordu.** Kimse "kur" demiyor, bant düşüyor ve iniyor.
/// Denenmemiş kod, gerçek bayinin defterini tutan cihaza bu yoldan gidiyordu.
///
/// Artık kanal etiketi belirliyor: `saha` → saha release'i (yalnız `main`'den beslenir),
/// `test` → deneme release'i (`dev`'den beslenir). İki kanal birbirinin sürümünü ASLA görmez.
/// `magaza` bu adresi hiç kullanmaz (güncelleme kontrolü o kanalda kapalıdır) ama yine de saha
/// etiketine düşürülür — tanımsız bir etikete istek atmaktansa hiç atmamak doğrudur.
const String kSurumJsonAdresi =
    'https://github.com/tnyligokhan/sipario/releases/download/'
    '${kKanal == 'test' ? 'test' : 'saha'}/surum.json';

/// Kanal → yuvarlanan release etiketi. KURALIN TEK TANIMI burasıdır.
///
/// NEDEN AYRI BİR FONKSİYON: [kSurumJsonAdresi] bir DERLEME SABİTİ, yani testte kanal
/// değiştirilemez — tek bir koşuda yalnız bir kanalın adresi görülebilir. Kural saf bir
/// fonksiyona çıkarılınca üç kanal da sınanabiliyor, ayrıca sabitin bu kurala uyduğu tek bir
/// iddiayla kilitleniyor (`kSurumJsonAdresi == surumJsonAdresi(kKanal)`).
///
/// Sınanan asıl güvence şu: saha ve test adresleri AYNI OLAMAZ. Aynı oldukları gün, geliştirme
/// derlemesi sahadaki bayiye iner — 2026-08-09'a kadar süren durum tam olarak buydu.
String surumJsonAdresi(String kanal) =>
    'https://github.com/tnyligokhan/sipario/releases/download/'
    '${kanal == 'test' ? 'test' : 'saha'}/surum.json';

/// Bu derlemenin yapı numarası — `--dart-define=SIPARIO_YAPIM=<git commit sayısı>`.
///
/// NEDEN `PackageInfo.buildNumber` DEĞİL (2026-07-28, ölçüldü): `--split-per-abi` ile Flutter
/// versionCode'a ABI sapması ekliyor (v7a +1000, arm64 +2000, x86_64 +4000). Git sayacı 128
/// iken arm64 APK kendini 2128 bildiriyor. Karşılaştırma buna dayansaydı arm64 cihaz sunucuyu
/// (128) hep "eski" görüp BİR DAHA ASLA güncellenmezdi. Sapmayı gradle'dan geri alma denemesi
/// işe yaramadı (Flutter eklentisi `afterEvaluate`te eziyor), bu yüzden sayı derleme sabiti
/// olarak geçiliyor — sapmadan tamamen bağımsız.
///
/// 0 = tanımsız: yerel/geliştirme derlemesi. Güncelleme kontrolü HİÇ koşmaz, bayi dürtülmez.
const int kYapim = int.fromEnvironment('SIPARIO_YAPIM');

/// Güncelleme kontrolü bu derlemede çalışmalı mı?
///
/// İKİ KAPI birden: kanal KENDİ KENDİNİ GÜNCELLEYEN bir kanal OLACAK (`saha` ya da `test`) ve
/// yapı numarası bilinecek. Mağaza derlemesinde ağa hiç çıkılmaz (orada güncellemeyi Play yapar);
/// yapı numarası bilinmeyen bir derlemede (yerel/IDE) karşılaştırma anlamsızdır.
///
/// `test` kanalı 2026-08-09'da eklendi: geliştirme ekibinin cihazı da kendini güncellemeli, yoksa
/// her denemede elle APK kurmak gerekir — bu hattın var oluş sebebi tam olarak o zahmetti.
/// Kanalların BİRBİRİNİ görmemesi [kSurumJsonAdresi] ile sağlanır, burada değil.
bool get guncellemeKapaliMi =>
    (kKanal != 'saha' && kKanal != 'test') || kYapim <= 0;

/// Sunucudaki sürümün bilgisi.
class SurumBilgisi {
  const SurumBilgisi({
    required this.yapim,
    required this.surum,
    required this.apkArm64,
    required this.apkEvrensel,
    required this.boyutArm64,
    required this.boyutEvrensel,
  });

  /// Git commit sayısı — tek karşılaştırma ölçütü.
  final int yapim;

  /// Gösterim için sürüm adı ("0.9.0").
  final String surum;

  final String apkArm64;
  final String apkEvrensel;

  /// Beklenen dosya boyutları (bayt). İnen dosya bunu tutmuyorsa KURULMAZ.
  final int boyutArm64;
  final int boyutEvrensel;

  /// Cihazın ABI listesine göre indirilecek APK. arm64 varsa küçük olanı, yoksa evrensel.
  ///
  /// [abiler] native taraftan (`Build.SUPPORTED_ABIS`) gelir — Dart'ta güvenilir ABI bilgisi yok.
  /// Liste boşsa (köprü cevap vermedi) EVRENSEL seçilir: büyük ama her cihazda çalışır.
  ({String url, int boyut}) indirilecek(List<String> abiler) =>
      abiler.contains('arm64-v8a')
          ? (url: apkArm64, boyut: boyutArm64)
          : (url: apkEvrensel, boyut: boyutEvrensel);

  /// JSON'dan çözer. Eksik/bozuk alan varsa `null` — güncelleme SESSİZCE atlanır, çökmez.
  static SurumBilgisi? cozumle(String ham) {
    try {
      final j = jsonDecode(ham);
      if (j is! Map) return null;
      final yapim = _tamsayi(j['yapim']);
      final surum = j['surum'];
      final arm = j['apk_arm64'];
      final evrensel = j['apk_evrensel'];
      if (yapim == null || yapim <= 0) return null;
      if (surum is! String || arm is! String || evrensel is! String) return null;
      if (arm.isEmpty || evrensel.isEmpty) return null;
      return SurumBilgisi(
        yapim: yapim,
        surum: surum,
        apkArm64: arm,
        apkEvrensel: evrensel,
        // Boyut ZORUNLU DEĞİL: yoksa 0 kalır ve bütünlük kontrolü atlanır. Eski bir
        // `surum.json` yüzünden güncellemenin tamamen durması, kontrolsüz kurmaktan da
        // beklemekten de kötü olurdu.
        boyutArm64: _tamsayi(j['boyut_arm64']) ?? 0,
        boyutEvrensel: _tamsayi(j['boyut_evrensel']) ?? 0,
      );
    } on Object {
      return null;
    }
  }

  static int? _tamsayi(Object? v) => switch (v) {
        int i => i,
        String s => int.tryParse(s),
        _ => null,
      };
}

/// "Yeni sürüm hazır" bildirimi. Uygulama içi kontrol de sunucu dürtüsü de bunu çizer, kimlik
/// yapım numarasına bağlı olduğu için ikisi aynı satırın üzerine yazar.
///
/// SÜRÜM ADI GÖVDEDE, YAPIM NUMARASI HİÇBİR YERDE — banttaki kuralın aynısı (2026-08-11 kullanıcı
/// kararı: "sadece sürüm yazsın"). Dürtüde sürüm adı gelmezse gövde genel kalır.
///
/// YOL YOK ve bu bilinçli: bildirime dokunmak uygulamayı ANA EKRANDA açar, bandın tam da durduğu
/// yerde. Yalnız bu bildirim için bir "guncelleme" rotası eklemek, hedefi zaten açılışta görünen
/// bir şey için ikinci bir yol kurmak olurdu.
BildirimTaslagi yeniSurumTaslagi({required String? surum, required String yapim}) {
  final ad = (surum ?? '').trim();
  return BildirimTaslagi(
    kategori: BildirimKategori.guncellemeVar,
    baslik: 'Yeni sürüm hazır',
    govde: ad.isEmpty ? 'Yeni sürüm indirilebilir' : '$ad sürümü indirilebilir',
    // Dilim 10 sonrası üstte şerit değil "Yeni sürüm hazır" uyarısı durur (telefonda görüldü).
    detay: 'Uygulamayı açın, üstteki Yeni sürüm hazır uyarısından Güncelle ile kurabilirsiniz',
    kimlik: bildirimKimligi(BildirimKategori.guncellemeVar, yapim),
  );
}

/// Güncelleme var mı? SAF kural, tek karar noktası.
///
/// Katı büyüktür: eşitse güncelleme yoktur. Küçükse de yoktur — cihazda sunucudan YENİ bir
/// derleme olabilir (geliştirici telefonu, elle kurulmuş APK); onu "güncelle" diye geri
/// sürüme düşürmek veri kaybı riski taşır.
bool guncellemeVarMi({required int yerelYapim, required int uzakYapim}) =>
    yerelYapim > 0 && uzakYapim > yerelYapim;

/// İnen dosya sağlam mı? Beklenen boyut bilinmiyorsa (0) kontrol ATLANIR.
///
/// Yarım inen APK'yı kurmaya kalkmak, kurucunun anlamsız bir hata vermesi ve bayinin
/// "güncelleme bozuk" demesi demektir. Boyut karşılaştırması ucuz ve kesin.
bool indirmeSaglamMi({required int inenBayt, required int beklenenBayt}) =>
    beklenenBayt <= 0 ? inenBayt > 0 : inenBayt == beklenenBayt;

/// CDN ÖNBELLEĞİNİ ATLATAN adres — her isteğe benzersiz bir sorgu parametresi ekler.
///
/// SAHA HATASI (2026-07-29, ölçüldü): CI yeni sürümü yayınladıktan sonra `surum.json`u DÜZ
/// adresinden çeken üç ardışık istek de ESKİ içeriği (`yapim: 149`) döndürdü; aynı adres bir
/// sorgu parametresiyle istendiğinde yenisi (`yapim: 151`) geldi. Yanıt başlıkları sebebi
/// açıkça yazıyordu:
///     Cache-Control: no-cache · X-Cache: HIT, HIT · Age: 930
///     Last-Modified: `yayından 9 saat ÖNCESİ`
/// Yani kaynak "önbellekleme" dese bile araya giren CDN katmanı dosyayı tutuyor. Uygulama
/// tarafında bunun sonucu sinsidir: derleme yayınlanmıştır, bant HİÇ düşmez ve hiçbir hata
/// görünmez — bayi "güncelleme gelmiyor" der, günlükte tek satır yoktur.
///
/// NEDEN BAŞLIK YETMEZ: `Cache-Control: no-cache` isteğe konsa bile ara katmanın onu dinlediği
/// garanti değildir (kaynak zaten onu gönderiyordu ve işe yaramadı). Benzersiz bir sorgu
/// dizesi ise ÖNBELLEK ANAHTARINI değiştirir — ara katmanın seçimine bırakılmaz.
///
/// APK indirmesine de uygulanır: bayat bir APK'nın boyutu `surum.json`daki beklenen boyutla
/// tutmazsa indirme sonsuza dek "bozuk" sayılıp silinirdi; tutarsa daha kötüsü olur ve ESKİ
/// derleme "güncelleme" diye kurulurdu.
///
/// [damga] çağrının zamanıdır (saniye çözünürlüğü yeter — kontroller zaten 15 dakikada bir).
Uri onbelleksizAdres(String adres, DateTime damga) {
  final u = Uri.parse(adres);
  return u.replace(queryParameters: {
    ...u.queryParameters,
    't': '${damga.millisecondsSinceEpoch ~/ 1000}',
  });
}

/// Önbelleklemeyi ayrıca İSTEK BAŞLIĞIYLA da reddet. Tek başına yeterli değildir (bkz.
/// [onbelleksizAdres]) ama uyumlu ara katmanlarda bedava kazanç.
const Map<String, String> kOnbelleksizBasliklar = {
  'Cache-Control': 'no-cache, no-store',
  'Pragma': 'no-cache',
};
