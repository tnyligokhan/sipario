// Sipario paylaşılan atomlar — YAZI ALANLARI.
// Kaynak: docs/tasarim/sipario-v2.html → `Input`, `Search`, `Field`.
//
// TEK TİP YAZI ALANI: her yerde aynı kutu (56 px, 20 köşe, beyaz, ince halka; odakta mürekkep
// halka), aynı temizle düğmesi ve aynı mikrofon. Mikrofon dikte motorunu ([SesliGiris]) yalnız
// DOKUNULDUĞUNDA kurar; alanı çizmek eklentiye dokunmaz.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'overlays.dart' show SipToast;
import 'sesli_giris.dart';
export 'form_kontroller.dart';

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Girdi ölçüleri — TEK KAYNAK
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Yazı alanı ölçüleri. Hem [SipInput] hem `SipTheme.inputDecorationTheme` buradan okur.
///
/// NEDEN BURADA: Flutter'da girdinin BOYANAN yüksekliği `InputDecoration.constraints` ile
/// verilemez; boyanan kutu `contentPadding.vertical + satırYüksekliği` ile hesaplanır. Bu yüzden
/// yükseklik DAİMA dolgudan türetilir: `dolgu + satır + dolgu = hedef`.
abstract final class SipInputOlcu {
  /// Prototip `h-14` (56 px).
  static const double yukseklik = 56;

  /// Prototip `pl-4` (16 px).
  static const double yatayDolgu = SipSpace.x3;

  /// Çok satırlı alanın dikey iç boşluğu (prototip `py-2.5` + kutu `py-1.5`).
  static const double cokSatirDikeyDolgu = 14;

  /// Normal halka (`ring-1`).
  static const double kenarKalinlik = 1;

  /// Odak ve dinleme halkası (`ring-2`).
  static const double odakKalinlik = 2;

  /// Tek satırlı girdide satır yüksekliği çarpanı (dolguyu Dart'ta türetebilmek için sabit).
  static const double satirCarpani = 1.2;

  static OutlineInputBorder kenar(Color c, {double genislik = kenarKalinlik}) =>
      OutlineInputBorder(
        borderRadius: SipRadius.br20,
        borderSide: BorderSide(color: c, width: genislik),
      );

  /// [stil] ile yazılan tek satırın kaplayacağı yükseklik.
  static double satirYuksekligi(TextStyle stil) =>
      (stil.fontSize ?? SipText.input.fontSize!) * (stil.height ?? satirCarpani);

  /// [hedef] yüksekliği tutturmak için gereken dikey iç boşluk.
  static double dikeyDolgu(TextStyle stil, double hedef) =>
      math.max(0, (hedef - satirYuksekligi(stil)) / 2);
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Form öğeleri
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Alanın üstündeki etiket (prototip `Input` etiketi: 12.5/600, sönük, normal harf).
class SipFormEtiket extends StatelessWidget {
  const SipFormEtiket(this.metin, {super.key, this.ustBosluk = 14});

  final String metin;
  final double ustBosluk;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: ustBosluk, bottom: 8, left: 4),
      child: Text(
        metin,
        style: SipText.metin(12.5, w: 600).copyWith(color: context.sip.muted),
      ),
    );
  }
}

/// Prototip `Input` — 56 yüksek, 20 köşe, beyaz zemin, ince halka; odakta mürekkep halka.
/// Solda isteğe bağlı ikon ya da önek ("₺"), sağda temizle, mikrofon ve [sonEk].
class SipInput extends StatefulWidget {
  const SipInput({
    super.key,
    this.controller,
    this.ipucu,
    this.klavye,
    this.girdiFiltreleri,
    this.onChanged,
    this.onSubmitted,
    this.hata = false,
    this.aktif = true,
    this.gizli = false,
    this.satirlar = 1,
    this.odakDugumu,
    this.stil,
    this.yukseklik,
    this.hizalama = TextAlign.start,
    this.buyukHarfKipi = TextCapitalization.sentences,
    this.otomatikOdak = false,
    this.sonEk,
    this.klavyeOnerisi = true,
    this.ikon,
    this.onek,
    this.temizle = true,
    this.sesli,
    this.onTemizle,
    this.klavyeEylemi,
  });

  final TextEditingController? controller;
  final String? ipucu;
  final TextInputType? klavye;
  final List<TextInputFormatter>? girdiFiltreleri;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Hata hâli: kırmızı halka.
  final bool hata;

  final bool aktif;
  final bool gizli;

  /// >1 ise çok satırlı alan.
  final int satirlar;

  final FocusNode? odakDugumu;
  final TextStyle? stil;
  final double? yukseklik;
  final TextAlign hizalama;
  final TextCapitalization buyukHarfKipi;
  final bool otomatikOdak;

  /// Alanın SAĞ İÇİNE, mikrofondan sonra yerleşen eylem (parolayı göster/gizle gibi).
  final Widget? sonEk;

  /// Klavyenin öneri çubuğu ve otomatik düzeltmesi. KİMLİK ALANLARINDA KAPALI OLMAK ZORUNDA
  /// (saha şikâyeti 2026-09-29): klavye "merkezbayi"yi sözlük kelimesine düzeltebiliyordu.
  final bool klavyeOnerisi;

  /// Soldaki ikon ([SipIcons] ya da Lucide adı).
  final String? ikon;

  /// Soldaki sabit önek (ör. "₺").
  final String? onek;

  /// Dolu tek satırlı alanda temizle düğmesi gösterilsin mi.
  final bool temizle;

  /// Mikrofon. Verilmezse: gizli (parola), sayısal ve TELEFON klavyesinde, pasif alanda KAPALI,
  /// diğerlerinde açık. Telefon: sesle rakam dikte etmek yanlış numara üretir ve arayan tanımayı
  /// kör eder (kodun bilinçli kuralı, prototipte mikrofon olsa da korunur — ENVANTER D).
  final bool? sesli;

  /// Temizle düğmesine basıldıktan sonra çağrılır (alan zaten boşaltılmıştır).
  final VoidCallback? onTemizle;

  final TextInputAction? klavyeEylemi;

  @override
  State<SipInput> createState() => _SipInputState();
}

class _SipInputState extends State<SipInput> {
  TextEditingController? _icDenetci;
  TextEditingController get _denetci =>
      widget.controller ?? (_icDenetci ??= TextEditingController());

  SesliGiris? _ses;
  DikteSurucusu? _surucu;
  bool _dinliyor = false;

  bool get _sesliAcik =>
      widget.sesli ??
      (!widget.gizli &&
          widget.aktif &&
          widget.klavye?.index != TextInputType.number.index &&
          widget.klavye?.index != TextInputType.phone.index);

  @override
  void initState() {
    super.initState();
    _denetci.addListener(_degisti);
  }

  @override
  void didUpdateWidget(SipInput eski) {
    super.didUpdateWidget(eski);
    final onceki = eski.controller ?? _icDenetci;
    if (!identical(onceki, _denetci)) {
      onceki?.removeListener(_degisti);
      _denetci.addListener(_degisti);
    }
  }

  @override
  void dispose() {
    _denetci.removeListener(_degisti);
    _surucu?.durdur();
    _ses?.birak();
    _icDenetci?.dispose();
    super.dispose();
  }

  void _degisti() {
    if (mounted) setState(() {});
  }

  void _temizle() {
    _denetci.clear();
    widget.onChanged?.call('');
    widget.onTemizle?.call();
  }

  Future<void> _mikrofon() async {
    if (_dinliyor) {
      setState(() => _dinliyor = false);
      await _surucu?.durdur();
      return;
    }
    _ses ??= sesliGirisUret();
    _surucu ??= DikteSurucusu(ses: _ses!, canli: () => mounted);
    setState(() => _dinliyor = true);
    // Kullanıcı kararı 2026-08-01: mikrofona basmak TEMİZ SAYFA açar, dikte alanın yerine geçer.
    await _surucu!.basla(
      taban: '',
      yaz: (metin) {
        if (!mounted) return;
        _denetci.value = TextEditingValue(
          text: metin,
          selection: TextSelection.collapsed(offset: metin.length),
        );
        widget.onChanged?.call(metin);
      },
      bitti: (gerekce) {
        if (!mounted) return;
        setState(() => _dinliyor = false);
        if (gerekce != null) SipToast.goster(context, gerekce, hata: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final cokSatir = widget.satirlar > 1;
    final temel = widget.stil ?? (cokSatir ? SipText.textarea : SipText.input);
    final hedef = widget.yukseklik ?? SipInputOlcu.yukseklik;

    final etkin = cokSatir
        ? temel
        : temel.copyWith(height: temel.height ?? SipInputOlcu.satirCarpani);
    final dikey = cokSatir
        ? SipInputOlcu.cokSatirDikeyDolgu
        : SipInputOlcu.dikeyDolgu(etkin, hedef);

    final temizleGoster = widget.temizle &&
        !cokSatir &&
        !_dinliyor &&
        widget.aktif &&
        _denetci.text.isNotEmpty;
    final sag = <Widget>[
      if (temizleGoster)
        _KucukDugme(
          etiket: 'Temizle',
          onTap: _temizle,
          child: SipIcon(SipIcons.x, boyut: 16, kalinlik: 2.4, renk: t.faint),
        ),
      if (_sesliAcik) _MikrofonDugmesi(dinliyor: _dinliyor, onTap: _mikrofon),
      if (widget.sonEk != null) widget.sonEk!,
    ];

    final sol = widget.ikon != null
        ? Padding(
            padding: const EdgeInsets.only(left: 16, right: 10),
            child: SipIcon(widget.ikon!, boyut: 19, renk: t.faint),
          )
        : (widget.onek != null
            ? Padding(
                padding: const EdgeInsets.only(left: 16, right: 6),
                child: Text(widget.onek!,
                    style: etkin.copyWith(color: t.faint, fontWeight: FontWeight.w700)),
              )
            : null);

    final halka = _dinliyor
        ? t.danger
        : (widget.hata ? t.danger : t.line);
    final odakHalka = _dinliyor || widget.hata ? t.danger : t.ink;

    return TextField(
      controller: _denetci,
      focusNode: widget.odakDugumu,
      enabled: widget.aktif,
      obscureText: widget.gizli,
      autocorrect: widget.klavyeOnerisi,
      enableSuggestions: widget.klavyeOnerisi,
      keyboardType: widget.klavye ?? (cokSatir ? TextInputType.multiline : null),
      textInputAction: widget.klavyeEylemi,
      inputFormatters: widget.girdiFiltreleri,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      minLines: widget.satirlar,
      maxLines: cokSatir ? widget.satirlar : 1,
      textAlign: widget.hizalama,
      textCapitalization: widget.buyukHarfKipi,
      autofocus: widget.otomatikOdak,
      cursorColor: t.ink,
      style: etkin.copyWith(color: widget.aktif ? t.ink : t.muted),
      decoration: InputDecoration(
        hintText: _dinliyor ? 'Dinliyorum, konuşun' : widget.ipucu,
        // İpucu ile metnin satır yüksekliği AYNI olmak ZORUNDA: yoksa kutu yazmaya başlayınca zıplar.
        hintStyle: etkin.copyWith(color: t.faint),
        prefixIcon: sol,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: sag.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: 6, left: 4),
                child: Row(mainAxisSize: MainAxisSize.min, children: sag),
              ),
        suffixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0, maxHeight: hedef),
        filled: true,
        fillColor: t.surface,
        isDense: true,
        visualDensity: VisualDensity.standard,
        contentPadding: EdgeInsets.fromLTRB(
          sol == null ? SipInputOlcu.yatayDolgu : 0,
          dikey,
          sag.isEmpty ? SipInputOlcu.yatayDolgu : 0,
          dikey,
        ),
        border: SipInputOlcu.kenar(halka),
        enabledBorder: SipInputOlcu.kenar(halka,
            genislik: _dinliyor ? SipInputOlcu.odakKalinlik : SipInputOlcu.kenarKalinlik),
        disabledBorder: SipInputOlcu.kenar(t.line),
        focusedBorder: SipInputOlcu.kenar(odakHalka, genislik: SipInputOlcu.odakKalinlik),
      ),
    );
  }
}

/// Alanın içindeki küçük yuvarlak düğme (temizle).
class _KucukDugme extends StatelessWidget {
  const _KucukDugme({required this.etiket, required this.onTap, required this.child});

  final String etiket;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: etiket,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox.square(dimension: 32, child: Center(child: child)),
        ),
      );
}

/// Prototip mikrofon düğmesi: 40 px, açık zemin; dinlerken kırmızı zemin + kare (durdur).
/// Nabız animasyonu YOK (kullanıcı kararı 2026-12-03: yalnız işlevsel hareket).
class _MikrofonDugmesi extends StatelessWidget {
  const _MikrofonDugmesi({required this.dinliyor, required this.onTap});

  final bool dinliyor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      button: true,
      label: dinliyor ? 'Dinlemeyi durdur' : 'Sesle yaz',
      toggled: dinliyor,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: SipHareket.sure(context, const Duration(milliseconds: 200)),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: dinliyor ? t.danger : t.surface2,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: SipIcon(
            dinliyor ? 'Square' : 'Mic',
            boyut: dinliyor ? 14 : 18,
            kalinlik: 2.2,
            renk: dinliyor ? t.durumInk : t.ink,
          ),
        ),
      ),
    );
  }
}

/// Prototip `Search` — büyüteçli [SipInput]. Temizle ve mikrofon dahil.
class SipArama extends StatelessWidget {
  const SipArama({
    super.key,
    required this.controller,
    this.ipucu = 'Ara',
    this.onChanged,
    this.onTemizle,
    this.otomatikOdak = false,
    this.sesli,
    this.sondaki,
  });

  final TextEditingController controller;
  final String ipucu;

  /// Mikrofondan sonra alanın sağ içindeki eylem (katalogda barkod yuvarlağı).
  final Widget? sondaki;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTemizle;

  /// Ekran açılır açılmaz klavyeyi getirir. VARSAYILAN KAPALI: yalnız aramanın ekranın TEK
  /// işi olduğu yerde açılır (yeni siparişin müşteri adımı gibi).
  final bool otomatikOdak;

  final bool? sesli;

  @override
  Widget build(BuildContext context) => SipInput(
        controller: controller,
        ipucu: ipucu,
        ikon: SipIcons.search,
        onChanged: onChanged,
        onTemizle: onTemizle,
        otomatikOdak: otomatikOdak,
        stil: SipText.aramaInput,
        klavyeEylemi: TextInputAction.search,
        sesli: sesli,
        sonEk: sondaki,
      );
}
