// İzin adımlarının TANIMI — s-sihirbaz.jsx `IZINLER` dizisi (BİREBİR: 6 SABİT adım).
//
// `izin_sihirbazi.dart`'tan ayrıldı (500 satır sınırı). Burada yalnız VERİ var: hangi izin,
// hangi kanal metodu, hangi durum anahtarı, kullanıcıya ne denir. Ekranın davranışı orada kalır.
//
// ══ NEDEN CİHAZA GÖRE DEĞİŞMİYOR ═══════════════════════════════════════════════════════════
// Liste eskiden cihaza göre uzayıp kısalıyordu (MIUI'de fazladan bir adım, SDK≤33'te "kilit
// ekranı" adımı hiç yok). Sonuç: karşılamadaki "N izin isteyeceğiz" cümlesi cihaza göre 5/6/7
// oynuyor, "Adım 3/6" numaraları iki telefonda aynı izni göstermiyordu. Tasarımın dizisi SABİT
// altı adımdır; izin verilemeyen adım "Atla" ile geçilir.
//
// Xiaomi/MIUI'nin "Diğer izinler" adımı KALDIRILDI: tasarımda yok, CSS'te de karşılığı yok
// (`.xiaomi-toggle` tanımlıydı ama hiçbir ekran kullanmıyordu).

/// Tek bir izin adımı.
class IzinAdimi {
  const IzinAdimi({
    required this.anahtar,
    required this.ad,
    required this.neden,
    required this.ikon,
    required this.eylem,
    this.zorunlu = false,
    this.durumAnahtari,
    this.birincilEtiket,
    this.ikincilEylem,
    this.ikincilEtiket,
    this.ikincilVarlikAnahtari,
    this.birincilAciklama,
    this.ikincilAciklama,
  });

  final String anahtar;
  final String ad;
  final String neden;

  /// [SipIcons] anahtarı.
  final String ikon;

  /// Kanalda çağrılacak metot adı.
  final String eylem;

  /// Kart çalışmıyorsa suçlu bu izinlerden biridir — atlanamaz.
  final bool zorunlu;

  /// `status` haritasındaki anahtar; null ise durum okunamaz (pil) ve kullanıcı ayarlardan verir.
  final String? durumAnahtari;

  /// Birincil düğmenin metni; verilmezse "İzin Ver".
  final String? birincilEtiket;

  /// AYNI adımda açılacak İKİNCİ ayar ekranı (kanal metodu). Bir adımın iki ayarı olabilir:
  /// MIUI'de arayan tanımayı iki ayrı mekanizma öldürüyor (pil kısıtlaması VE otomatik
  /// başlatma) ve ikisi de bu adımın konusudur. Adım SAYISI değişmez — sabit altı adım kararı
  /// (bkz. dosya başlığı) adım listesiyle ilgilidir, adımın içindeki düğmelerle değil.
  final String? ikincilEylem;

  final String? ikincilEtiket;

  /// İkinci düğme YALNIZ bu kanal metodu `true` dönerse çizilir. Cihazda böyle bir ekran yoksa
  /// (Pixel'de otomatik başlatma kavramı yok) düğme hiç görünmez — hiçbir yere gitmeyen bir
  /// düğme, kullanıcıya "bir şeyi eksik yaptım" hissi bırakır.
  final String? ikincilVarlikAnahtari;

  /// Ayar kartlarının alt satırı (pil adımı iki kartla çizilir, prototip `battery`).
  final String? birincilAciklama;
  final String? ikincilAciklama;

  /// İki ayar kartıyla çizilen adım mı (pil)?
  bool get ayarKartli => ikincilEylem != null;
}

/// Konum adımının kanal yerine Dart'tan istendiğini belirten sahte eylem adı
/// (`konum/cihaz_konumu.dart` `konumIzni`).
const String kKonumEylemi = 'konum';

/// Sihirbazın adımları — tasarım `s-sihirbaz.jsx:3-10` ile aynı sıra, aynı metin.
const List<IzinAdimi> izinAdimlari = [
  IzinAdimi(
    anahtar: 'tarama',
    ad: 'Arayan tanıma',
    neden: 'Telefon çaldığında arayan numarayı okuyup müşterinizle eşleştirmek için gereklidir',
    ikon: 'PhoneIncoming',
    eylem: 'requestScreeningRole',
    durumAnahtari: 'hasScreeningRole',
    zorunlu: true,
  ),
  IzinAdimi(
    anahtar: 'rehber',
    ad: 'Rehber erişimi',
    neden: 'Kayıtlı müşterilerinizi arayan numarayla eşleştirmek için rehbere erişilir',
    ikon: 'BookUser',
    eylem: 'requestContactsPermission',
    durumAnahtari: 'hasContactsPermission',
  ),
  IzinAdimi(
    anahtar: 'overlay',
    ad: 'Diğer uygulamaların üzerinde göster',
    neden: 'Çağrı kartını başka uygulamaların üzerinde, en üstte gösterebilmek için gereklidir',
    ikon: 'PictureInPicture2',
    eylem: 'requestOverlayPermission',
    durumAnahtari: 'canDrawOverlays',
    zorunlu: true,
  ),
  IzinAdimi(
    anahtar: 'bildirim',
    ad: 'Bildirimler',
    neden: 'Yeni sipariş ve borç hatırlatmalarını size iletebilmek için',
    ikon: 'Bell',
    eylem: 'requestNotificationPermission',
    durumAnahtari: 'hasNotificationPermission',
  ),
  IzinAdimi(
    anahtar: 'kilit',
    ad: 'Kilit ekranında göster',
    neden: 'Telefon kilitliyken bile çağrı kartının çıkması için',
    ikon: 'LockKeyhole',
    eylem: 'requestFullScreenIntent',
    durumAnahtari: 'canUseFullScreenIntent',
  ),
  // SAHA HATASI (2026-07-29): adım "Pil optimizasyonu muafiyeti" diyordu ama açtığı ekran
  // OEM'in OTOMATİK BAŞLATMA listesiydi (`openBestSettingsScreen` Xiaomi/Oppo/Vivo/Huawei'de
  // autostart bileşenini açıyordu). Kullanıcı adı verilen ayarı bulamıyor, pil kısıtlaması da
  // hiç kaldırılmıyordu. İkisi AYRI ayarlardır ve MIUI'de arayan tanımayı ikisi de öldürebilir:
  // otomatik başlatma kapalıysa servis hiç uyanmaz, pil kısıtlaması ise uyanmış süreci keser.
  // Adım artık ikisini de kapsıyor ve düğmeler ne açtıklarını YAZIYOR.
  IzinAdimi(
    anahtar: 'pil',
    ad: 'Arka planda çalışma',
    neden: 'Telefon uygulamayı arka planda kapatırsa çağrı kartı çıkmaz. Bu ekranda iki ayar var',
    ikon: 'BatteryCharging',
    eylem: 'openBatterySettings',
    birincilEtiket: 'Pil ayarını aç',
    birincilAciklama: 'Sipario için pil kısıtlamasını kaldırın',
    ikincilEylem: 'openAutostartSettings',
    ikincilEtiket: 'Otomatik başlatmayı aç',
    ikincilAciklama: 'Telefon yeniden başlayınca Sipario da açılsın',
    ikincilVarlikAnahtari: 'hasAutostartSettings',
  ),
];

/// KURYE ADIMLARI (ENVANTER D.45, prototip `PERMS.kurye`): kurye arama kartı kullanmaz, ona
/// gereken üç izin vardır. Bildirim zorunludur (atanan sipariş ondan gelir), konum yol tarifi ve
/// teslim noktası için, pil ise bildirimin gecikmemesi için. Kuryede deneme çağrısı adımı yoktur.
const List<IzinAdimi> kuryeIzinAdimlari = [
  IzinAdimi(
    anahtar: 'bildirim',
    ad: 'Bildirimler',
    neden: 'Sana sipariş verildiğinde haber verebilmek için',
    ikon: 'Bell',
    eylem: 'requestNotificationPermission',
    durumAnahtari: 'hasNotificationPermission',
    zorunlu: true,
  ),
  IzinAdimi(
    anahtar: 'konum',
    ad: 'Konum',
    neden: 'Teslim noktasını kaydetmek ve yol tarifi açabilmek için',
    ikon: 'MapPin',
    eylem: kKonumEylemi,
    durumAnahtari: 'konumIzni',
  ),
  IzinAdimi(
    anahtar: 'pil',
    ad: 'Arka planda çalışma',
    neden: 'Telefon uygulamayı arka planda kapatırsa yeni sipariş bildirimi gecikir. Bu ekranda iki '
        'ayar var',
    ikon: 'BatteryCharging',
    eylem: 'openBatterySettings',
    birincilEtiket: 'Pil ayarını aç',
    birincilAciklama: 'Sipario için pil kısıtlamasını kaldırın',
    ikincilEylem: 'openAutostartSettings',
    ikincilEtiket: 'Otomatik başlatmayı aç',
    ikincilAciklama: 'Telefon yeniden başlayınca Sipario da açılsın',
    ikincilVarlikAnahtari: 'hasAutostartSettings',
  ),
];
