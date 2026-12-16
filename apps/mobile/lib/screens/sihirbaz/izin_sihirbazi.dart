// KURULUM SİHİRBAZI — prototip `PermWizard` (docs/tasarim/sipario-v2.html).
//
// Akış: karşılama → her izin AYRI ADIM → (yalnız patron ve tezgâh) deneme çağrısı. Üstte
// parçalı ilerleme çubuğu.
//
// ROLE GÖRE ADIM (ENVANTER D.45): kurye arama kartı kullanmaz; ona Bildirim (zorunlu), Konum ve
// Pil adımları sorulur, deneme çağrısı adımı yoktur. Diğer roller sabit altı adımı görür.
//
// İZİNLER GERÇEKTEN İSTENİR: `sipario/phase0` MethodChannel'ı (`status`, `request*`,
// `openBatterySettings`, `simulateCall`); konum izni Dart'tan (`konum/cihaz_konumu.dart`).
// Prototipteki sahte sistem diyaloğu TAŞINMAZ: "İzin ver" gerçek sistem penceresini açar.
//
// ZORUNLU ADIM DA GEÇİLEBİLİR: "Bu adımı geç" önce adımın neden gerekli olduğunu söyler,
// ikinci dokunuş "Yine de devam et" olur. Kullanıcı sihirbazda kilitli kalmaz.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../konum/cihaz_konumu.dart';
import '../../theme/app_theme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/tokens.dart';
import 'izin_adimlari.dart';
import 'sihirbaz_parcalari.dart';

/// Faz 0'dan beri kullanılan platform kanalı (MainActivity.kt `channelName`).
const MethodChannel kPhase0Kanali = MethodChannel('sipario/phase0');

class IzinSihirbazi extends StatefulWidget {
  const IzinSihirbazi({
    super.key,
    this.channel = kPhase0Kanali,
    this.kurye = false,
    this.onBitti,
    this.onKapat,
    this.denemeNumarasi,
  });

  final MethodChannel channel;

  /// Kurye mi? Kurye üç adım görür ve deneme çağrısı yapmaz.
  final bool kurye;

  /// Sihirbaz tamamlandığında. Verilmezse rota kapatılır.
  final VoidCallback? onBitti;

  /// "Şimdilik atla". Verilmezse rota kapatılır.
  final VoidCallback? onKapat;

  /// "Kartı dene" adımının numarası (işletmenin son siparişindeki müşteri). Verilmezse ya da
  /// null dönerse deneme kayıtsız numarayla yapılır.
  final Future<String?> Function()? denemeNumarasi;

  @override
  State<IzinSihirbazi> createState() => _IzinSihirbaziState();
}

enum _Test { bekliyor, calisiyor, basari, hata }

const String _kAyarAcilamadi =
    "Ayar ekranı açılamadı. Telefonun Ayarlar bölümünden Sipario'yu bulup izni açın";

class _IzinSihirbaziState extends State<IzinSihirbazi> with WidgetsBindingObserver {
  /// -1 karşılama · 0..N-1 izinler · N deneme çağrısı (kuryede yok)
  int _adim = -1;
  Map<String, dynamic> _status = const {};

  /// Durumu koddan OKUNAMAYAN adımlar (pil): ayar ekranı açıldıktan sonra "verildi" sayılır.
  final Set<String> _elle = {};

  /// "Bu adımı geç"e bir kez basılmış adımlar: not gösterilir, düğme "Yine de devam et" olur.
  final Set<String> _reddedilen = {};

  /// Pil adımında açılan ayar kartları (`anahtar:birincil` / `anahtar:ikincil`).
  final Set<String> _acilanAyar = {};

  /// Cihaza özgü EKRAN VARLIĞI (ör. `hasAutostartSettings`): bu telefonda böyle bir ayar
  /// ekranı var mı? Bir kez sorulur; yoksa ikinci kart hiç çizilmez.
  final Map<String, bool> _ekranVar = {};

  _Test _test = _Test.bekliyor;

  List<IzinAdimi> get _izinler => widget.kurye ? kuryeIzinAdimlari : izinAdimlari;

  bool get _denemeVar => !widget.kurye;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tazele();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// İzin ekranından dönüldüğünde durumu tazele — verilen izin kendiliğinden "verildi" görünsün.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tazele();
  }

  Future<void> _tazele() async {
    try {
      final s = await widget.channel.invokeMapMethod<String, dynamic>('status') ?? {};
      if (!mounted) return;
      setState(() => _status = {..._status, ...s});
      await _ekranlariSorgula();
    } on PlatformException {
      // Kanal yoksa (masaüstü/test) sihirbaz yine gezilebilir; izinler "verilmemiş" görünür.
    } on MissingPluginException {
      // aynı gerekçe
    }
    if (_izinler.any((i) => i.eylem == kKonumEylemi)) {
      final konum = await konumIzni();
      if (mounted) setState(() => _status = {..._status, 'konumIzni': konum});
    }
  }

  Future<void> _ekranlariSorgula() async {
    for (final anahtar in {
      for (final iz in _izinler)
        if (iz.ikincilVarlikAnahtari != null) iz.ikincilVarlikAnahtari!,
    }) {
      try {
        final v = await widget.channel.invokeMethod<bool>(anahtar);
        if (!mounted) return;
        setState(() => _ekranVar[anahtar] = v ?? false);
      } on PlatformException {
        // Eski APK / bilinmeyen metot: kart çizilmez (var saymaktansa yok saymak güvenli).
      } on MissingPluginException {
        // Kanal yok (test/masaüstü) — aynı gerekçe.
      }
    }
  }

  bool _verildi(IzinAdimi iz) => iz.durumAnahtari != null
      ? _status[iz.durumAnahtari] == true
      : _elle.contains(iz.anahtar);

  IzinDurumu _durum(IzinAdimi iz) => _verildi(iz)
      ? IzinDurumu.verildi
      : (_reddedilen.contains(iz.anahtar) ? IzinDurumu.reddedildi : IzinDurumu.bekliyor);

  void _ilerle() {
    final n = _izinler.length;
    if (_adim + 1 < n) {
      setState(() => _adim++);
    } else if (_denemeVar && _adim < n) {
      setState(() => _adim = n);
    } else {
      _bitir();
    }
  }

  void _geri() {
    if (_adim >= 0) setState(() => _adim--);
  }

  Future<bool> _kanal(String eylem) async {
    try {
      await widget.channel.invokeMethod(eylem);
      return true;
    } on PlatformException {
      if (mounted) SipToast.goster(context, _kAyarAcilamadi, hata: true);
      return false;
    } on MissingPluginException {
      return true; // Kanal yok (test/masaüstü) — akış durmasın.
    }
  }

  Future<void> _izinIste(IzinAdimi iz) async {
    if (iz.eylem == kKonumEylemi) {
      final v = await konumIzni(iste: true);
      if (mounted) setState(() => _status = {..._status, 'konumIzni': v});
    } else if (!await _kanal(iz.eylem)) {
      return;
    } else {
      await _tazele();
    }
    if (!mounted) return;
    if (_verildi(iz)) {
      await Future<void>.delayed(const Duration(milliseconds: 260));
      if (mounted) _ilerle();
    }
  }

  /// Pil adımının ayar kartı. Birincil kart (pil kısıtlaması) adımı "verildi" sayar — durumu
  /// koddan okunamaz. İkincil kart (otomatik başlatma) yalnız ekranı açar: iki karttan birine
  /// dokunmayı "tamam" saymak, kullanıcının yalnız birini yaptığı durumu gizlerdi.
  Future<void> _ayarAc(IzinAdimi iz, {required bool ikincil}) async {
    final eylem = ikincil ? iz.ikincilEylem! : iz.eylem;
    if (!await _kanal(eylem) || !mounted) return;
    setState(() {
      _acilanAyar.add('${iz.anahtar}:${ikincil ? 'ikincil' : 'birincil'}');
      if (!ikincil && iz.durumAnahtari == null) _elle.add(iz.anahtar);
    });
  }

  bool _ikincilGorunur(IzinAdimi iz) =>
      iz.ikincilEylem != null &&
      (iz.ikincilVarlikAnahtari == null || _ekranVar[iz.ikincilVarlikAnahtari!] == true);

  void _gec(IzinAdimi iz) {
    if (_verildi(iz) || iz.ayarKartli || _reddedilen.contains(iz.anahtar)) {
      _ilerle();
    } else {
      setState(() => _reddedilen.add(iz.anahtar));
    }
  }

  void _bitir() => widget.onBitti != null
      ? widget.onBitti!()
      : Navigator.of(context).maybePop();

  void _kapat() => widget.onKapat != null
      ? widget.onKapat!()
      : Navigator.of(context).maybePop();

  Future<void> _denemeCagrisi() async {
    setState(() => _test = _Test.calisiyor);
    try {
      final numara = await _denemeNumarasi();
      await widget.channel.invokeMethod('simulateCall', {'phone': numara});
    } on PlatformException {
      // yut — sonuç zorunlu izinlerin durumundan belirlenir
    } on MissingPluginException {
      // aynı gerekçe
    }
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    final tamam = _izinler.where((i) => i.zorunlu).every(_verildi);
    setState(() => _test = tamam ? _Test.basari : _Test.hata);
  }

  /// Okuma patlarsa deneme yine yapılır, yalnız kayıtsız kartla.
  Future<String> _denemeNumarasi() async {
    try {
      return await widget.denemeNumarasi?.call() ?? '';
    } on Object {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final n = _izinler.length;
    final (govde, alt) = switch (_adim) {
      -1 => (_karsilama(), _karsilamaAlt()),
      _ when _adim >= n => (_deneme(), _denemeAlt()),
      _ => (_izinAdimi(_izinler[_adim]), _izinAlt(_izinler[_adim])),
    };
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SipTheme.sistemCubuklari(t),
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_adim >= 0)
                SihirbazIlerleme(
                  durumlar: [for (final iz in _izinler) _durum(iz)],
                  aktif: _adim,
                  onGeri: _geri,
                )
              else
                const SizedBox(height: 48),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                  child: Column(
                    key: ValueKey(_adim),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: govde,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                    24, 12, 24, 20 + MediaQuery.paddingOf(context).bottom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: alt,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Karşılama ──────────────────────────────────────────────────────────────────────────────
  List<Widget> _karsilama() => [
        SihirbazKarsilamaPanosu(kurye: widget.kurye),
        const SizedBox(height: 32),
        SihirbazBaslik(
          widget.kurye ? 'Teslimatların cebinde' : 'Telefon çaldığında müşteriniz ekranda',
          boyut: 28,
        ),
        const SizedBox(height: 12),
        SihirbazMetin(
          'Bunun için telefonunuzun ${_izinler.length} iznine ihtiyaç var. Her adımda hangi '
          'iznin neden gerektiğini göreceksiniz',
        ),
      ];

  List<Widget> _karsilamaAlt() => [
        SipButon(
          etiket: 'Kuruluma başla',
          yukseklik: SipButonBoy.buyuk,
          onTap: () => setState(() => _adim = 0),
        ),
        const SizedBox(height: 8),
        SihirbazAtlaButonu(etiket: 'Şimdilik atla', onTap: _kapat),
      ];

  // ── Tek izin adımı ─────────────────────────────────────────────────────────────────────────
  List<Widget> _izinAdimi(IzinAdimi iz) {
    final durum = _durum(iz);
    return [
      SihirbazIkonKutusu(ikon: iz.ikon, verildi: durum == IzinDurumu.verildi),
      const SizedBox(height: 24),
      SihirbazZorunluluk(zorunlu: iz.zorunlu),
      const SizedBox(height: 12),
      SihirbazBaslik(iz.ad),
      const SizedBox(height: 12),
      SihirbazMetin(iz.neden),
      if (iz.ayarKartli) ...[
        const SizedBox(height: 24),
        SihirbazAyarKarti(
          baslik: iz.birincilEtiket ?? 'Ayarı aç',
          aciklama: iz.birincilAciklama ?? '',
          acildi: _acilanAyar.contains('${iz.anahtar}:birincil'),
          onTap: () => _ayarAc(iz, ikincil: false),
        ),
        if (_ikincilGorunur(iz)) ...[
          const SizedBox(height: 10),
          SihirbazAyarKarti(
            baslik: iz.ikincilEtiket ?? 'Diğer ayar',
            aciklama: iz.ikincilAciklama ?? '',
            acildi: _acilanAyar.contains('${iz.anahtar}:ikincil'),
            onTap: () => _ayarAc(iz, ikincil: true),
          ),
        ],
      ],
      if (durum == IzinDurumu.verildi) ...[
        const SizedBox(height: 20),
        const SihirbazVerildi(),
      ],
      if (durum == IzinDurumu.reddedildi) ...[
        const SizedBox(height: 20),
        SihirbazReddedildi(zorunlu: iz.zorunlu),
      ],
    ];
  }

  List<Widget> _izinAlt(IzinAdimi iz) {
    final durum = _durum(iz);
    if (iz.ayarKartli) {
      return [
        SihirbazAtlaButonu(
          etiket: durum == IzinDurumu.verildi ? 'Devam et' : 'Bu adımı geç',
          onTap: _ilerle,
        ),
      ];
    }
    if (durum == IzinDurumu.verildi) {
      return [SipButon(etiket: 'Devam et', yukseklik: SipButonBoy.buyuk, onTap: _ilerle)];
    }
    return [
      SipButon(
        etiket: iz.birincilEtiket ?? 'İzin ver',
        yukseklik: SipButonBoy.buyuk,
        onTap: () => _izinIste(iz),
      ),
      const SizedBox(height: 8),
      SihirbazAtlaButonu(
        etiket: durum == IzinDurumu.reddedildi ? 'Yine de devam et' : 'Bu adımı geç',
        onTap: () => _gec(iz),
      ),
    ];
  }

  // ── Deneme çağrısı (patron ve tezgâh) ──────────────────────────────────────────────────────
  List<Widget> _deneme() {
    final t = context.sip;
    final (ikon, zemin, renk, baslik, metin) = switch (_test) {
      _Test.basari => (
          'Check',
          t.okSoft,
          t.ok,
          'Kart çıktı',
          'Arayan tanıma çalışıyor. Artık telefon çaldığında müşteriniz ekranda belirecek',
        ),
      _Test.hata => (
          'PhoneOff',
          t.dangerSoft,
          t.danger,
          'Kart çıkmadı',
          'Büyük ihtimalle "Diğer uygulamaların üzerinde göster" izni eksik. Adımlara dönüp '
              'kontrol edin',
        ),
      _ => (
          'PhoneCall',
          t.butter,
          t.butterInk,
          'Kendinizi test arayın',
          'Başka bir hattan kendi numaranızı arayın. Kart ekranda çıkarsa kurulum tamam',
        ),
    };
    return [
      SihirbazIkonKutusu(ikon: ikon, zemin: zemin, renk: renk),
      const SizedBox(height: 24),
      SihirbazBaslik(baslik),
      const SizedBox(height: 12),
      SihirbazMetin(metin),
      const SizedBox(height: 24),
      Container(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: SipRadius.br3,
          boxShadow: SipGolge.soft,
        ),
        child: Column(
          children: [
            for (final (k, iz) in _izinler.indexed) ...[
              if (k > 0) Divider(height: 1, thickness: 1, color: t.line),
              SihirbazOzetSatiri(
                ikon: iz.ikon,
                ad: iz.ad,
                verildi: _verildi(iz),
                zorunlu: iz.zorunlu,
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _denemeAlt() => switch (_test) {
        _Test.basari => [
            SipButon(etiket: 'Uygulamaya geç', yukseklik: SipButonBoy.buyuk, onTap: _bitir),
          ],
        _Test.hata => [
            SipButon(
              etiket: 'Adımlara dön',
              yukseklik: SipButonBoy.buyuk,
              onTap: () => setState(() {
                final eksik = _izinler.indexWhere((i) => i.zorunlu && !_verildi(i));
                _adim = eksik < 0 ? 0 : eksik;
                _test = _Test.bekliyor;
              }),
            ),
            const SizedBox(height: 8),
            SihirbazAtlaButonu(etiket: 'Şimdilik atla', onTap: _bitir),
          ],
        _ => [
            SipButon(
              etiket: _test == _Test.calisiyor ? 'Çalıyor' : 'Deneme çağrısı yap',
              ikon: 'PhoneCall',
              yukseklik: SipButonBoy.buyuk,
              onTap: _test == _Test.calisiyor ? null : _denemeCagrisi,
            ),
            const SizedBox(height: 8),
            SihirbazAtlaButonu(etiket: 'Şimdilik atla', onTap: _bitir),
          ],
      };
}
