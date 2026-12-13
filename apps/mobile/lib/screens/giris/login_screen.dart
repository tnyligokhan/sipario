// GİRİŞ — s-giris.jsx + Sipario.html `.giris*`.
//
// Üst yarı koyu mürekkep hero (logo + "Sipario" wordmark + slogan), alt yarı `--bg` zeminli,
// üst köşeleri r4 yuvarlak form. MAĞAZA KURALI (BRIEF — pazarlıksız): kayıt/üyelik/fiyat/satın
// alma bağlantısı YOK; ekranda yalnız giriş vardır.
//
// KİMLİK: **Firma Kodu + Kullanıcı Adı + Parola** (+ gelişmiş: sunucu adresi).
// E-posta ile giriş KALDIRILDI. Gerekçe tasarımın kendi metninde: İşletme Profili ekranı
// firma kodunu "Kullanıcılarınız bu kodla giriş yapar; değiştirilemez" diye yayınlıyor —
// hesapları patron açar, kuryenin e-postası olmayabilir.
//
// Doğrulama kuralları tasarımın `gonder()` işleviyle birebirdir; sunucu da aynılarını
// bağımsız uygular (LoginRequest), yani istemci doğrulaması atlanırsa açık oluşmaz.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth/auth_api.dart';
import '../../auth/session.dart';
import 'parola_kurtarma_sheet.dart';
import '../../theme/app_theme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.session,
    required this.onLoggedIn,
    this.onBayiDegisti,
    this.acilisMesaji,
  });

  final Session session;
  final VoidCallback onLoggedIn;

  /// GİRİŞ BAŞKA BİR BAYİYE YAPILDI (2026-12-01): bu telefondaki dosya önceki bayinin. Kök
  /// dosyayı kapatıp kenara alır ve yeni bayinin dosyasını açar; ekran BU DOSYAYA hiçbir şey
  /// yazmaz. null ise (yalnız testler) giriş reddedilir: yanlış bayiye yazmaktansa durmak doğru.
  final Future<void> Function(BayiDegisimi degisim)? onBayiDegisti;

  /// Ekran AÇILIR AÇILMAZ düğmenin üstünde yazacak açıklama — kullanıcı buraya kendi isteğiyle
  /// gelmediyse neden geldiğini bilmeli ("hesabınız başka bir cihazda açıldı", 2026-08-22).
  ///
  /// Sunucu hatalarıyla AYNI yuvayı kullanır: ikisi de "giriş denemesinden önce bilmen gereken
  /// şey"dir ve iki ayrı satır yan yana durursa ekran ikisini birden gösterip kullanıcıyı hangi
  /// cümlenin güncel olduğu konusunda ikilemde bırakırdı. Kullanıcı yazmaya başlayınca silinir.
  final String? acilisMesaji;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

/// Tasarımın (`s-giris.jsx`) alan doğrulamaları — ekrandan BAĞIMSIZ, saf testle sınanır.
/// Anahtar → hata metni; boş harita "geçerli" demektir.
Map<String, String> girisHatalari({
  required String firma,
  required String kullanici,
  required String parola,
  String sunucu = '',
  bool gelismis = false,
}) {
  final hatalar = <String, String>{};

  final f = firma.trim();
  if (f.isEmpty) {
    hatalar['firma'] = 'Firma kodu boş bırakılamaz';
  } else if (!RegExp(r'^[a-z0-9-]{3,}$', caseSensitive: false).hasMatch(f)) {
    hatalar['firma'] = 'Firma kodu en az 3 harf ya da rakam olmalı';
  }

  final k = kullanici.trim();
  if (k.isEmpty) {
    hatalar['kullanici'] = 'Kullanıcı adı boş bırakılamaz';
  } else if (!RegExp(r'^[a-z0-9._-]{3,}$', caseSensitive: false).hasMatch(k)) {
    hatalar['kullanici'] = 'Kullanıcı adı en az 3 harf ya da rakam olmalı';
  }

  if (parola.isEmpty) {
    hatalar['parola'] = 'Parola boş bırakılamaz';
  } else if (parola.length < 4) {
    hatalar['parola'] = 'Parola en az 4 karakter olmalı';
  }

  // Sunucu adresi yalnız "Gelişmiş" açıkken ve DOLUYKEN sınanır (boş = varsayılan adres).
  final s = sunucu.trim();
  if (gelismis && s.isNotEmpty && !RegExp(r'^[a-z0-9.:/-]+$', caseSensitive: false).hasMatch(s)) {
    hatalar['sunucu'] = 'Geçersiz sunucu adresi';
  }

  return hatalar;
}

class _LoginScreenState extends State<LoginScreen> {
  final _firma = TextEditingController();
  final _kullanici = TextEditingController();
  final _password = TextEditingController();

  bool _busy = false;
  Map<String, String> _hata = const {};

  /// Düğmenin üstündeki açıklama satırı. Başlangıçta düşürülen oturumun gerekçesi
  /// ([LoginScreen.acilisMesaji]), sonrasında sunucunun nötr giriş hatası olur.
  late String? _sunucuHata = widget.acilisMesaji;

  /// Parola AÇIK metin mi? Varsayılan KAPALI (omuz üstünden okunma).
  bool _parolaGorunur = false;

  /// "Beni hatırla" kutusu. Başlangıç değeri diskten gelir: kimlik hatırlanmışsa kutu
  /// İŞARETLİ açılmalı, yoksa bayi bir sonraki girişte tercihini farkında olmadan iptal eder.
  bool _hatirla = false;

  @override
  void initState() {
    super.initState();
    _hatirlananiYukle();
  }

  /// Hatırlanan kimliği alanlara doldurur. Sessizce başarısız olur: bu bir KOLAYLIKTIR,
  /// okunamaması giriş ekranını hata gösterecek kadar önemli bir olay değildir.
  Future<void> _hatirlananiYukle() async {
    try {
      final kimlik = await widget.session.hatirlananKimlik();
      if (!mounted || kimlik == null) return;
      // Kullanıcı bekleme sırasında yazmaya başlamış olabilir (ilk kare ile disk okuması
      // arasında geçen süre kısa ama sıfır değil) — yazdığının üzerine YAZILMAZ.
      if (_firma.text.isEmpty) _firma.text = kimlik.firma;
      if (_kullanici.text.isEmpty) _kullanici.text = kimlik.kullanici;
      setState(() => _hatirla = true);
    } on Object {
      // yut
    }
  }

  @override
  void dispose() {
    _firma.dispose();
    _kullanici.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Tasarımdaki `gonder()` — TÜM alanları birlikte doğrular, hatalı olanların altına yazar.
  bool _dogrula() {
    final hatalar = girisHatalari(
      firma: _firma.text,
      kullanici: _kullanici.text,
      parola: _password.text,
    );
    setState(() {
      _hata = hatalar;
      _sunucuHata = null;
    });
    return hatalar.isEmpty;
  }

  /// Kullanıcı yazmaya başlayınca hata satırları kalkar (tasarımda her `onChange` hatayı siler).
  void _temizle() {
    if (_hata.isNotEmpty || _sunucuHata != null) {
      setState(() {
        _hata = const {};
        _sunucuHata = null;
      });
    }
  }

  Future<void> _gonder() async {
    if (_busy) return;
    if (!_dogrula()) return;
    setState(() => _busy = true);
    try {
      final sonuc = await widget.session.login(
        tenantCode: _firma.text,
        username: _kullanici.text,
        password: _password.text,
        beniHatirla: _hatirla,
      );
      switch (sonuc) {
        case GirisTamam():
          if (mounted) widget.onLoggedIn();
        case BayiDegisimi():
          final degistir = widget.onBayiDegisti;
          if (degistir != null) {
            await degistir(sonuc);
          } else if (mounted) {
            setState(() => _sunucuHata = 'Bu telefonda başka bir işletmenin kayıtları var');
          }
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _sunucuHata = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Üst yarı DAİMA koyu hero — durum çubuğu ikonları beyaz.
      value: SipTheme.sistemCubuklari(t).copyWith(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: t.hero,
        resizeToAvoidBottomInset: true,
        body: LayoutBuilder(
          // Ekran boyundan kısaysa içerik alta yaslanır (CSS `.giris-marka { margin-top: auto }`),
          // uzunsa kaydırılır (CSS `.giris { overflow-y: auto }`).
          //
          // `IntrinsicHeight` + `Spacer` KULLANILMAZ: intrinsic ölçüm metni sonsuz genişlikte
          // hesapladığından sarmalanan satırları (doğrulama hataları, uzun sunucu hatası) tek
          // satır sayıyor ve kısa ekranda gövde taşıyordu. `mainAxisSize.min` + `end` aynı
          // yerleşimi ölçüm yapmadan verir: yükseklik `minHeight`e uzar, artan boşluk üste gider.
          builder: (context, kutu) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: kutu.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _Marka(ustBosluk: MediaQuery.paddingOf(context).top),
                  _Form(
                    firma: _firma,
                    kullanici: _kullanici,
                    parola: _password,
                    busy: _busy,
                    hata: _hata,
                    sunucuHata: _sunucuHata,
                    parolaGorunur: _parolaGorunur,
                    onParolaGoruntule: () =>
                        setState(() => _parolaGorunur = !_parolaGorunur),
                    hatirla: _hatirla,
                    onHatirla: (v) => setState(() => _hatirla = v),
                    onDegis: _temizle,
                    onGonder: _gonder,
                    onParolaUnuttum: () => parolaKurtarmaAc(
                      context,
                      session: widget.session,
                      // Kullanıcının ZATEN YAZDIĞI kimlik taşınır: aynı iki alanı ikinci kez
                      // istemek, kurtarma yolunu gereksiz yere zorlaştırırdı.
                      firmaKodu: _firma.text,
                      kullaniciAdi: _kullanici.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// CSS `.giris-marka` — logo + wordmark + slogan.
class _Marka extends StatelessWidget {
  const _Marka({required this.ustBosluk});

  final double ustBosluk;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: EdgeInsets.fromLTRB(30, SipSpace.x6 + ustBosluk, 30, 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.accent,
              borderRadius: BorderRadius.circular(17),
            ),
            child: SipIcon(SipIcons.phoneCall, boyut: 26, kalinlik: 2.2, renk: t.accentInk),
          ),
          const SizedBox(height: SipSpace.x5),
          Text('Sipario', style: SipText.wordmark.copyWith(color: SipTokens.onHero)),
          const SizedBox(height: SipSpace.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              'Telefon çaldığında müşteriniz ekranda',
              style: SipText.slogan.copyWith(color: SipTokens.onHeroMid),
            ),
          ),
        ],
      ),
    );
  }
}

/// CSS `.giris-form` — üst köşeleri r4 yuvarlak, `--bg` zeminli form bloğu.
class _Form extends StatelessWidget {
  const _Form({
    required this.firma,
    required this.kullanici,
    required this.parola,
    required this.busy,
    required this.hata,
    required this.sunucuHata,
    required this.parolaGorunur,
    required this.onParolaGoruntule,
    required this.hatirla,
    required this.onHatirla,
    required this.onDegis,
    required this.onGonder,
    this.onParolaUnuttum,
  });

  final TextEditingController firma;
  final TextEditingController kullanici;
  final TextEditingController parola;
  final bool busy;

  /// Alan anahtarı → hata metni ('firma' | 'kullanici' | 'parola').
  final Map<String, String> hata;

  /// Sunucudan dönen nötr hata (401/403/429) — forma değil, düğmenin üstüne yazılır.
  final String? sunucuHata;

  final bool parolaGorunur;
  final VoidCallback onParolaGoruntule;

  final bool hatirla;
  final ValueChanged<bool> onHatirla;

  final VoidCallback onDegis;
  final VoidCallback onGonder;

  /// "Parolamı unuttum" akışı; null ise satır HİÇ çizilmez (önizleme/test yolu).
  final VoidCallback? onParolaUnuttum;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(SipRadius.r4),
          topRight: Radius.circular(SipRadius.r4),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        SipSpace.x6,
        32,
        SipSpace.x6,
        40 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SipFormEtiket('Firma Kodu', ustBosluk: 0),
          SipInput(
            controller: firma,
            ipucu: 'Örnek: merkezbayi',
            aktif: !busy,
            hata: hata.containsKey('firma'),
            buyukHarfKipi: TextCapitalization.none,
            // Kimlik alanı: öneri ve otomatik düzeltme KAPALI (gerekçe `SipInput.klavyeOnerisi`).
            // `visiblePassword` klavyesi Android'de öneri çubuğunu da kapatır; yalnız
            // `enableSuggestions: false` bazı Samsung klavyelerinde yetmiyor.
            klavye: TextInputType.visiblePassword,
            klavyeOnerisi: false,
            onChanged: (_) => onDegis(),
          ),
          if (hata['firma'] != null) _Hata(hata['firma']!),
          const SipFormEtiket('Kullanıcı Adı'),
          SipInput(
            controller: kullanici,
            ipucu: 'Örnek: mehmet.usta',
            aktif: !busy,
            hata: hata.containsKey('kullanici'),
            buyukHarfKipi: TextCapitalization.none,
            klavye: TextInputType.visiblePassword,
            klavyeOnerisi: false,
            onChanged: (_) => onDegis(),
          ),
          if (hata['kullanici'] != null) _Hata(hata['kullanici']!),
          const SipFormEtiket('Parola'),
          SipInput(
            controller: parola,
            ipucu: '••••••••',
            gizli: !parolaGorunur,
            aktif: !busy,
            hata: hata.containsKey('parola'),
            buyukHarfKipi: TextCapitalization.none,
            // Göz düğmesiyle AÇILAN parola düz metin alanına döner ve klavye onu düzeltmeye
            // başlardı; parola her iki hâlde de öneri almaz.
            klavye: TextInputType.visiblePassword,
            klavyeOnerisi: false,
            onChanged: (_) => onDegis(),
            onSubmitted: (_) => onGonder(),
            sonEk: _ParolaGozu(gorunur: parolaGorunur, onTap: onParolaGoruntule),
          ),
          if (hata['parola'] != null) _Hata(hata['parola']!),
          // "Beni hatırla" parolanın HEMEN ALTINDA: kimlik alanlarının kapanışıdır ve
          // tercihi, ilgili olduğu alanların yanında sunar. Hata satırlarından SONRA gelir
          // ki bir hata belirdiğinde kutu yer değiştirmesin.
          Align(
            alignment: Alignment.centerLeft,
            child: SipOnayKutusu(
              etiket: 'Beni hatırla',
              isaretli: hatirla,
              aktif: !busy,
              onDegis: onHatirla,
            ),
          ),
          if (sunucuHata != null) _Hata(sunucuHata!),
          const SizedBox(height: SipSpace.lg),
          SipButon(etiket: 'Giriş Yap', onTap: onGonder, yukleniyor: busy),
          // PAROLA KURTARMA (kullanıcı isteği 2026-08-13): uygulamada bu yol HİÇ YOKTU ve
          // parolasını unutan kullanıcının yapabildiği tek şey birini aramaktı.
          //
          // ⚠️ `SipMetinButon` KULLANILMAZ ve bu bir tasarım kararıdır. O atom bir ARAÇ ÇUBUĞU
          // ÇİPİDİR: her zaman zemin çizer (`t.surface`) ve `stretch` hizalı bu sütunda tam
          // genişliğe yayılıp KOCAMAN BEYAZ BİR KUTUYA dönüşüyordu — birincil "Giriş Yap"
          // düğmesinin hemen altında ikinci bir düğme gibi duruyor, onunla yarışıyor ve formun
          // ritmini bozuyordu (önizleme PNG'sinde görüldü, kullanıcı da bildirdi).
          //
          // DOĞRUSU SESSİZ BİR BAĞLANTI: zeminsiz, ORTALANMIŞ, accent renkli metin. Birincil
          // eylem giriştir; kurtarma yolu keşfedilebilir olmalı ama görsel ağırlık istememeli.
          // Dokunma hedefi yine de 44 punto yüksekliğinde — metnin kendisi küçük olsa da parmak
          // için küçük olamaz (araçta, ayaktayken kullanılıyor).
          if (onParolaUnuttum != null)
            Center(
              child: SipDokun(
                onTap: busy ? null : onParolaUnuttum,
                zemin: Colors.transparent,
                basiliZemin: t.surface2,
                radius: SipRadius.brHap,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Text(
                  'Parolamı unuttum',
                  style: SipText.metin(12.5, w: 700).copyWith(
                    color: busy ? t.muted : t.accent,
                  ),
                ),
              ),
            ),
          const SizedBox(height: SipSpace.xl),
          Text(
            'Firma kodunuzu ve hesabınızı işletme sahibi oluşturur',
            textAlign: TextAlign.center,
            style: SipText.girisAlt.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}

/// Parola alanının içindeki göster/gizle düğmesi.
///
/// NEDEN VAR (tasarımda yok): `s-giris.jsx` parolayı düz `type="password"` ile çiziyor çünkü
/// tarayıcı alanı KENDİ göz düğmesiyle donatır — Android'de öyle bir hediye yoktur. Bayinin
/// parolası yöneticisi tarafından verilmiş, çoğu zaman ezberlenmemiş bir metindir; noktalara
/// bakarak üçüncü kez yanlış yazmak, girişin en sık takıldığı yerdir.
///
/// İKON DEĞİŞİR AMA ANLAMI SABİT: `goz` = "göstermek için dokun" (parola gizli),
/// `gozKapali` = "gizlemek için dokun" (parola açık). Ters yazmak (durumu resmetmek) yaygın
/// bir karışıklık kaynağıdır; buradaki sözleşme EYLEMİ resmeder ve `semanticLabel` de aynı
/// eylemi söyler — ekran okuyucu kullanan bayi ikonu göremez.
class _ParolaGozu extends StatelessWidget {
  const _ParolaGozu({required this.gorunur, required this.onTap});

  final bool gorunur;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      button: true,
      label: gorunur ? 'Parolayı gizle' : 'Parolayı göster',
      child: SipDokun(
        onTap: onTap,
        radius: SipRadius.br2,
        // Yatay dolgu dokunma hedefini alanın sağ kenarına kadar genişletir; dikeyde
        // kutunun 46 px sözleşmesi `suffixIconConstraints` ile zaten korunuyor.
        padding: const EdgeInsets.symmetric(horizontal: SipSpace.md, vertical: SipSpace.md),
        child: SipIcon(
          gorunur ? SipIcons.gozKapali : SipIcons.goz,
          boyut: 19,
          kalinlik: 2,
          renk: t.muted,
        ),
      ),
    );
  }
}

/// CSS `.ym-err` — alan altındaki kırmızı hata satırı.
class _Hata extends StatelessWidget {
  const _Hata(this.metin);

  final String metin;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.only(top: SipSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: SipIcon(SipIcons.alert, boyut: 13, kalinlik: 2.2, renk: t.danger),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              metin,
              style: SipText.metin(12, w: 700).copyWith(color: t.danger),
            ),
          ),
        ],
      ),
    );
  }
}
