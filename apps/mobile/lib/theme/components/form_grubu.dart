// GRUPLU FORM ve SEÇİM ÇİPLERİ.
// Kaynak: docs/tasarim/sipario-v2.html → `FGroup`, `FRow`, `Picks`, `Chip`.
//
// Gruplu form: alanlar tek kartta, satır satır; etiket satırın İÇİNDE durur, hata olursa
// etiketin yerine geçer. Anahtarlı satır için [SipToggle] (`grupta: true`) kullanılır.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'dokunma.dart';
import 'overlays.dart' show SipToast;
import 'sesli_giris.dart';

/// Prototip `FGroup` — başlıklı, ayraçlı satırlar taşıyan kart.
///
/// [kart] false (varsayılan): kâğıt zemin + ince halka (alt pencere içindeki form).
/// [kart] true: beyaz kart + yumuşak gölge (sayfa içindeki form).
class SipFormGrubu extends StatelessWidget {
  const SipFormGrubu({
    super.key,
    required this.children,
    this.baslik,
    this.not,
    this.kart = false,
  });

  final List<Widget> children;
  final String? baslik;

  /// Kartın altındaki açıklama (12/500, sönük).
  final String? not;
  final bool kart;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final satirlar = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) satirlar.add(Divider(height: 1, thickness: 1, color: t.line));
      satirlar.add(children[i]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (baslik != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(baslik!, style: SipText.metin(12.5, w: 700).copyWith(color: t.muted)),
          ),
        // HALKA İÇERİĞİN ÜSTÜNDE ÇİZİLİR (saha hatası 2026-12-17: "inputa tıklayınca kenarlık
        // kayboluyor"). Odaklanan satır beyaza döner; halka arka plan süsü olarak çizildiğinde
        // satırın zemini yuvarlak köşelerde halkanın üstüne biniyordu. `foregroundDecoration`
        // halkayı her satırın üstüne koyar, odak ne olursa olsun kutunun sınırı görünür kalır.
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: kart ? t.surface : t.bg,
            borderRadius: SipRadius.br3,
            boxShadow: kart && !t.koyu ? SipGolge.soft : null,
          ),
          foregroundDecoration: kart
              ? null
              : BoxDecoration(borderRadius: SipRadius.br3, border: Border.all(color: t.line)),
          child: Column(mainAxisSize: MainAxisSize.min, children: satirlar),
        ),
        if (not != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(not!, style: SipText.metin(12, w: 500, h: 1.35).copyWith(color: t.muted)),
          ),
      ],
    );
  }
}

/// Prototip `FRow` — gruplu formun yazı satırı: solda ikon, satırın içinde etiket (hata varsa
/// etiketin yerine kırmızı hata), altında değer; sağda temizle, mikrofon ve [sondaki].
class SipFormSatiri extends StatefulWidget {
  const SipFormSatiri({
    super.key,
    required this.etiket,
    this.controller,
    this.ikon,
    this.ipucu,
    this.klavye,
    this.girdiFiltreleri,
    this.onChanged,
    this.onSubmitted,
    this.hata,
    this.onek,
    this.sondaki,
    this.sesli,
    this.otomatikOdak = false,
    this.buyukHarfKipi = TextCapitalization.sentences,
    this.aktif = true,
    this.klavyeOnerisi = true,
  });

  final String etiket;
  final TextEditingController? controller;
  final String? ikon;
  final String? ipucu;
  final TextInputType? klavye;
  final List<TextInputFormatter>? girdiFiltreleri;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Doluysa etiketin yerine kırmızı yazılır ve ikon kırmızıya döner.
  final String? hata;

  /// Değerin önündeki sabit metin (ör. "₺").
  final String? onek;

  /// Sağdaki ek düğme (ör. barkod okut).
  final Widget? sondaki;

  /// Mikrofon. Verilmezse telefon ve sayı klavyesinde KAPALI (yanlış numara riski), diğerlerinde açık.
  final bool? sesli;
  final bool otomatikOdak;
  final TextCapitalization buyukHarfKipi;
  final bool aktif;

  /// Kapalıyken klavye düzeltme ve öneri yapmaz. Parola ve kullanıcı adında kapatılır: düzeltme
  /// "emre123"ü "Emre123"e çevirip girişi bozuyordu (saha şikâyeti 2026-09-29).
  final bool klavyeOnerisi;

  @override
  State<SipFormSatiri> createState() => _SipFormSatiriState();
}

class _SipFormSatiriState extends State<SipFormSatiri> {
  /// O an dinleyen satır. Ses motoru tektir: ikinci bir satırın mikrofonu öncekini KAPATIR,
  /// yoksa önceki satır "dinliyor" görünür ama hiçbir şey yazmaz.
  static _SipFormSatiriState? _dinleyen;

  TextEditingController? _ic;
  TextEditingController get _d => widget.controller ?? (_ic ??= TextEditingController());
  final FocusNode _odak = FocusNode();
  SesliGiris? _ses;
  DikteSurucusu? _surucu;
  bool _dinliyor = false;

  @override
  void initState() {
    super.initState();
    _d.addListener(_yenile);
    _odak.addListener(_yenile);
  }

  @override
  void dispose() {
    if (_dinleyen == this) _dinleyen = null;
    _d.removeListener(_yenile);
    _odak.dispose();
    _surucu?.durdur();
    _ses?.birak();
    _ic?.dispose();
    super.dispose();
  }

  void _yenile() {
    if (mounted) setState(() {});
  }

  bool get _sesliAcik =>
      widget.sesli ??
      (widget.klavye?.index != TextInputType.phone.index &&
          widget.klavye?.index != TextInputType.number.index);

  Future<void> _durdur() async {
    if (_dinleyen == this) _dinleyen = null;
    if (mounted) setState(() => _dinliyor = false);
    await _surucu?.durdur();
  }

  Future<void> _mikrofon() async {
    if (_dinliyor) return _durdur();
    final onceki = _dinleyen;
    if (onceki != null && onceki != this) await onceki._durdur();
    if (!mounted) return;
    _dinleyen = this;
    _ses ??= sesliGirisUret();
    _surucu ??= DikteSurucusu(ses: _ses!, canli: () => mounted);
    setState(() => _dinliyor = true);
    await _surucu!.basla(
      taban: '',
      yaz: (m) {
        if (!mounted) return;
        _d.value = TextEditingValue(text: m, selection: TextSelection.collapsed(offset: m.length));
        widget.onChanged?.call(m);
      },
      bitti: (g) {
        if (_dinleyen == this) _dinleyen = null;
        if (!mounted) return;
        setState(() => _dinliyor = false);
        if (g != null) SipToast.goster(context, g, hata: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final hata = widget.hata;
    final degerStili = SipText.formDeger.copyWith(color: widget.aktif ? t.ink : t.muted);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.aktif ? _odak.requestFocus : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        color: _dinliyor
            ? t.danger.withValues(alpha: 0.06)
            : (_odak.hasFocus ? t.surface : Colors.transparent),
        padding: const EdgeInsets.only(left: 16, right: 8),
        child: Row(
          children: [
            if (widget.ikon != null) ...[
              SipIcon(widget.ikon!, boyut: 18, renk: hata != null ? t.danger : t.faint),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      hata ?? widget.etiket,
                      style: SipText.formEtiket.copyWith(
                        color: hata != null ? t.danger : t.muted,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        if (widget.onek != null) ...[
                          Text(widget.onek!,
                              style: degerStili.copyWith(color: t.faint, fontWeight: FontWeight.w700)),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: TextField(
                            controller: _d,
                            focusNode: _odak,
                            enabled: widget.aktif,
                            keyboardType: widget.klavye,
                            inputFormatters: widget.girdiFiltreleri,
                            onChanged: widget.onChanged,
                            onSubmitted: widget.onSubmitted,
                            autofocus: widget.otomatikOdak,
                            textCapitalization: widget.buyukHarfKipi,
                            autocorrect: widget.klavyeOnerisi,
                            enableSuggestions: widget.klavyeOnerisi,
                            cursorColor: t.ink,
                            style: degerStili,
                            decoration: InputDecoration(
                              isCollapsed: true,
                              // Temanın alan iç boşluğu (16/19) miras alınmasın: değer etiketin altına yapışık.
                              contentPadding: EdgeInsets.zero,
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              hintText: _dinliyor ? 'Dinliyorum, konuşun' : widget.ipucu,
                              hintStyle: degerStili.copyWith(color: t.faint),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_d.text.isNotEmpty && !_dinliyor && widget.aktif)
              Semantics(
                button: true,
                label: '${widget.etiket} alanını temizle',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    _d.clear();
                    widget.onChanged?.call('');
                  },
                  child: SizedBox.square(
                    dimension: 32,
                    child: Center(child: SipIcon(SipIcons.x, boyut: 15, kalinlik: 2.4, renk: t.faint)),
                  ),
                ),
              ),
            if (_sesliAcik && widget.aktif)
              Semantics(
                button: true,
                label: _dinliyor ? 'Dinlemeyi durdur' : '${widget.etiket}, sesle yaz',
                toggled: _dinliyor,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _mikrofon,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _dinliyor ? t.danger : t.surface2,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: SipIcon(_dinliyor ? 'Square' : 'Mic',
                        boyut: _dinliyor ? 13 : 16,
                        kalinlik: 2.2,
                        renk: _dinliyor ? t.durumInk : t.ink),
                  ),
                ),
              ),
            if (widget.sondaki != null) ...[const SizedBox(width: 4), widget.sondaki!],
          ],
        ),
      ),
    );
  }
}

/// Prototip `Picks` — önceki girişlerden küçük öneri çipleri (ör. kayıtlı ilçeler).
/// Liste boşsa hiçbir şey çizilmez.
class SipSecenekler extends StatelessWidget {
  const SipSecenekler({
    super.key,
    required this.secenekler,
    required this.onSec,
    this.secili,
    this.etiket,
  });

  final List<String> secenekler;
  final ValueChanged<String> onSec;
  final String? secili;

  /// Erişilebilirlik için grup adı.
  final String? etiket;

  @override
  Widget build(BuildContext context) {
    if (secenekler.isEmpty) return const SizedBox.shrink();
    final t = context.sip;
    return Semantics(
      container: true,
      label: etiket,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in secenekler)
              SipDokun(
                onTap: () => onSec(s),
                zemin: secili == s ? t.ink : t.surface2,
                basiliZemin: secili == s ? t.hero2 : t.line,
                radius: SipRadius.brHap,
                olcekle: true,
                basiliOlcek: SipHareket.basmaOlcek,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Text(
                  s,
                  style: SipText.metin(12.5, w: 600)
                      .copyWith(color: secili == s ? t.accentInk : t.muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Prototip `Chip` — 40 px hap süzgeç. Seçili: mürekkep (ya da [ton]) zemin; değil: beyaz kart
/// + yumuşak gölge, sönük yazı. [sayi] verilirse sağda küçük sayaç.
class SipCip extends StatelessWidget {
  const SipCip({
    super.key,
    required this.etiket,
    required this.secili,
    this.onTap,
    this.sayi,
    this.ton,
    this.ikon,
  });

  final String etiket;
  final bool secili;
  final VoidCallback? onTap;
  final int? sayi;

  /// Seçiliyken mürekkep yerine bu ton (ör. tereyağı) kullanılır; yazı mürekkep kalır.
  final Color? ton;
  final String? ikon;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final zemin = secili ? (ton ?? t.ink) : t.surface;
    final yazi = secili ? (ton != null ? t.ink : t.accentInk) : t.muted;
    return Semantics(
      button: true,
      selected: secili,
      child: SipDokun(
        onTap: onTap,
        zemin: zemin,
        basiliZemin: zemin,
        radius: SipRadius.brHap,
        olcekle: true,
        basiliOlcek: SipHareket.basmaOlcek,
        golge: !secili && !t.koyu ? SipGolge.soft : null,
        child: SizedBox(
          height: 40,
          child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ikon != null) ...[
                SipIcon(ikon!, boyut: 15, renk: yazi),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  etiket,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.cip.copyWith(color: yazi),
                ),
              ),
              if (sayi != null) ...[
                const SizedBox(width: 6),
                Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  height: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: secili ? const Color(0x33FFFFFF) : t.surface2,
                    borderRadius: SipRadius.brHap,
                  ),
                  child: Text(
                    '$sayi',
                    style: SipText.tutar(11.5, w: 600).copyWith(color: secili ? yazi : t.muted),
                  ),
                ),
              ],
            ],
          ),
          ),
        ),
      ),
    );
  }
}
