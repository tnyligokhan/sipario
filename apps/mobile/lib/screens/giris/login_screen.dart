// GİRİŞ — prototip `LoginScreen` (docs/tasarim/sipario-v2.html).
//
// Kâğıt zemin: marka işareti, "Sipario" başlığı ve slogan, ikonlu üç alan, TEK hata kutusu,
// "Beni hatırla" anahtarı ile "Parolamı unuttum" aynı satırda; altta sabit "Giriş yap" düğmesi.
// Giriş hatasında sallanma TAŞINMAZ (ENVANTER F.3). MAĞAZA KURALI (BRIEF — pazarlıksız): kayıt/üyelik/fiyat/satın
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
import 'giris_parcalari.dart';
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

  /// Ekrandaki TEK hata: önce ilk doğrulama hatası (alan sırasıyla), yoksa sunucunun metni.
  String? get _gosterilenHata {
    for (final k in const ['firma', 'kullanici', 'parola']) {
      final h = _hata[k];
      if (h != null) return h;
    }
    return _sunucuHata;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final alt = MediaQuery.paddingOf(context).bottom;
    final hata = _gosterilenHata;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SipTheme.sistemCubuklari(t),
      child: Scaffold(
        backgroundColor: t.bg,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(alignment: Alignment.centerLeft, child: SipMarka()),
                      const SizedBox(height: 20),
                      Text(
                        'Sipario',
                        style: SipText.metin(32, w: 800, h: 1.15)
                            .copyWith(color: t.ink, letterSpacing: -1.28),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Telefon çaldığında müşteriniz ekranda',
                        style: SipText.metin(15, w: 500).copyWith(color: t.muted),
                      ),
                      const SizedBox(height: 18),
                      GirisAlani(
                        etiket: 'Firma kodu',
                        ikon: 'Store',
                        controller: _firma,
                        ipucu: 'Örn. merkezbayi',
                        aktif: !_busy,
                        hata: _hata.containsKey('firma'),
                        onChanged: (_) => _temizle(),
                      ),
                      GirisAlani(
                        etiket: 'Kullanıcı adı',
                        ikon: 'UserRound',
                        controller: _kullanici,
                        ipucu: 'Örn. mehmet.usta',
                        aktif: !_busy,
                        hata: _hata.containsKey('kullanici'),
                        onChanged: (_) => _temizle(),
                      ),
                      GirisAlani(
                        etiket: 'Parola',
                        ikon: 'Lock',
                        controller: _password,
                        ipucu: 'En az 4 karakter',
                        gizli: !_parolaGorunur,
                        aktif: !_busy,
                        hata: _hata.containsKey('parola'),
                        onChanged: (_) => _temizle(),
                        onSubmitted: (_) => _gonder(),
                        sonEk: _ParolaGozu(
                          gorunur: _parolaGorunur,
                          onTap: () => setState(() => _parolaGorunur = !_parolaGorunur),
                        ),
                      ),
                      if (hata != null) ...[
                        const SizedBox(height: 14),
                        GirisHataKutusu(hata),
                      ],
                      const SizedBox(height: 12),
                      _HatirlaSatiri(
                        hatirla: _hatirla,
                        busy: _busy,
                        onHatirla: (v) => setState(() => _hatirla = v),
                        onParolaUnuttum: () => parolaKurtarmaAc(
                          context,
                          session: widget.session,
                          // Kullanıcının ZATEN YAZDIĞI kimlik taşınır: aynı iki alanı ikinci kez
                          // istemek kurtarma yolunu gereksiz yere zorlaştırırdı.
                          firmaKodu: _firma.text,
                          kullaniciAdi: _kullanici.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24, 8, 24, 20 + alt),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SipButon(
                      etiket: 'Giriş yap',
                      sondakiIkon: 'ArrowRight',
                      yukseklik: SipButonBoy.buyuk,
                      yukleniyor: _busy,
                      onTap: _gonder,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Firma kodunuzu ve hesabınızı işletme sahibi oluşturur',
                      textAlign: TextAlign.center,
                      style: SipText.metin(12.5, w: 500).copyWith(color: t.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Beni hatırla" anahtarı ile "Parolamı unuttum" bağlantısı aynı satırda.
///
/// Anahtarın dokunma hedefi TÜM etiketli bölgedir; "Parolamı unuttum" zeminsiz bir metin
/// bağlantısıdır ama hedefi 44 px yüksekliğindedir (araçta, ayaktayken kullanılıyor).
class _HatirlaSatiri extends StatelessWidget {
  const _HatirlaSatiri({
    required this.hatirla,
    required this.busy,
    required this.onHatirla,
    required this.onParolaUnuttum,
  });

  final bool hatirla;
  final bool busy;
  final ValueChanged<bool> onHatirla;
  final VoidCallback onParolaUnuttum;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            toggled: hatirla,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: busy ? null : () => onHatirla(!hatirla),
              child: Row(
                children: [
                  SipKnob(acik: hatirla),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      'Beni hatırla',
                      style: SipText.metin(14, w: 600).copyWith(color: t.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SipDokun(
          onTap: busy ? null : onParolaUnuttum,
          zemin: Colors.transparent,
          basiliZemin: t.surface2,
          radius: SipRadius.brHap,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Text(
            'Parolamı unuttum',
            style: SipText.metin(13.5, w: 700).copyWith(color: busy ? t.faint : t.muted),
          ),
        ),
      ],
    );
  }
}

/// Parola alanının içindeki göster/gizle düğmesi (prototipte de var).
///
/// İKON EYLEMİ RESMEDER: `goz` = "göstermek için dokun" (parola gizli), `gozKapali` =
/// "gizlemek için dokun". `semanticLabel` de aynı eylemi söyler.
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
        zemin: t.line,
        radius: SipRadius.brHap,
        padding: const EdgeInsets.all(11),
        child: SipIcon(
          gorunur ? SipIcons.gozKapali : SipIcons.goz,
          boyut: 18,
          kalinlik: 2,
          renk: t.ink,
        ),
      ),
    );
  }
}
