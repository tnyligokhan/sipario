// KAYDIRARAK ONAY ve BÜYÜK TUTAR ALANI.
// Kaynak: docs/tasarim/sipario-v2.html → `SlideConfirm`, `Amount`.
//
// Kaydırarak onay, yanlışlıkla dokunmayla geri alınması zor bir kaydın (teslim, gün kapatma)
// yazılmasını önler. Hareket yalnız işlevseldir: düğüm parmağı izler, bırakınca yerine döner.
// Prototipteki boşta ipucu ve "dürtme" animasyonları kullanıcı kararıyla YOK (2026-12-03).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';

/// Kaydırma eşiği: düğüm yolun %80'ini geçerse onay.
const double kKaydirOnayEsigi = 0.8;

/// Prototip `SlideConfirm` — 64 px siyah hap, solda 56 px tereyağı düğüm.
///
/// [pasif] iken düğüm kımıldamaz ve [ipucu] neyin eksik olduğunu söyler ("Önce ödeme tipini
/// seçin"). Onay: kaydırma, klavyede Enter/Boşluk ya da erişilebilirlik "dokun" eylemi.
class SipKaydirOnay extends StatefulWidget {
  const SipKaydirOnay({
    super.key,
    required this.etiket,
    required this.onOnay,
    this.pasif = false,
    this.ipucu,
  });

  final String etiket;
  final VoidCallback onOnay;
  final bool pasif;
  final String? ipucu;

  /// Testlerin sürükleyeceği düğümün anahtarı.
  static const Key dugumAnahtari = ValueKey('sip-kaydir-onay-dugum');

  @override
  State<SipKaydirOnay> createState() => _SipKaydirOnayState();
}

class _SipKaydirOnayState extends State<SipKaydirOnay> {
  static const double _dugum = 56;
  double _x = 0;
  bool _surukleniyor = false;
  bool _bitti = false;
  double _enCok = 1;

  void _bitir() {
    if (_bitti || widget.pasif) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _bitti = true;
      _x = _enCok;
    });
    Future<void>.delayed(
      SipHareket.sure(context, const Duration(milliseconds: 260)),
      () {
        if (mounted) widget.onOnay();
      },
    );
  }

  void _guncelle(DragUpdateDetails d) {
    if (widget.pasif || _bitti) return;
    setState(() {
      _surukleniyor = true;
      _x = (_x + d.delta.dx).clamp(0, _enCok);
    });
  }

  void _birak(DragEndDetails _) {
    if (widget.pasif || _bitti) return;
    if (_x > _enCok * kKaydirOnayEsigi) {
      _bitir();
    } else {
      setState(() {
        _surukleniyor = false;
        _x = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final pasif = widget.pasif;
    final sure = _surukleniyor
        ? Duration.zero
        : SipHareket.sure(context, const Duration(milliseconds: 300));
    final yazi = pasif ? (widget.ipucu ?? widget.etiket) : widget.etiket;

    return LayoutBuilder(builder: (context, k) {
      _enCok = (k.maxWidth - 8 - _dugum).clamp(1, double.infinity);
      final oran = (_x / _enCok).clamp(0.0, 1.0);
      return Semantics(
        button: true,
        enabled: !pasif,
        label: pasif ? yazi : '$yazi, onaylamak için kaydırın',
        onTap: pasif ? null : _bitir,
        child: Focus(
          canRequestFocus: !pasif,
          onKeyEvent: (_, e) {
            if (e is KeyDownEvent &&
                (e.logicalKey == LogicalKeyboardKey.enter ||
                    e.logicalKey == LogicalKeyboardKey.space)) {
              _bitir();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          // Genişlik DAİMA verilen alanın tamamı: gevşek genişlikte (alt pencerenin alt bölümü)
          // Stack en geniş konumsuz çocuğu olan dolgu kadar (düğüm genişliği) daralıp ortaya
          // oturuyordu ve kaydırılamıyordu (saha hatası 2026-12-13).
          child: Container(
            width: double.infinity,
            height: 64,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: pasif ? t.surface2 : t.hero,
              borderRadius: SipRadius.brHap,
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                if (!pasif)
                  AnimatedContainer(
                    duration: sure,
                    curve: SipHareket.egri,
                    width: _x + _dugum,
                    height: _dugum,
                    decoration: BoxDecoration(
                      color: t.butter.withValues(alpha: 0.30),
                      borderRadius: SipRadius.brHap,
                    ),
                  ),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 48, right: 16),
                    child: Center(
                      child: Opacity(
                        opacity: pasif ? 1 : (1 - oran * 1.3).clamp(0.0, 1.0),
                        child: Text(
                          yazi,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SipText.metin(14.5, w: 600)
                              .copyWith(color: pasif ? t.muted : SipTokens.onHero),
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: sure,
                  curve: SipHareket.egri,
                  left: _x,
                  child: GestureDetector(
                    key: SipKaydirOnay.dugumAnahtari,
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragUpdate: _guncelle,
                    onHorizontalDragEnd: _birak,
                    child: Container(
                      width: _dugum,
                      height: _dugum,
                      decoration: BoxDecoration(
                        color: pasif ? t.surface : t.butter,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: SipIcon(
                        _bitti ? 'Check' : 'ChevronsRight',
                        boyut: 24,
                        kalinlik: 2.4,
                        renk: pasif ? t.faint : t.butterInk,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// Prototip `Amount` — büyük ₺ alanı: kâğıt zeminli kutu, ortada 48/800 rakam; odakta beyaz
/// zemin + mürekkep halka. Varsayılan giriş tam lira, en çok 7 hane (çağıran değiştirebilir).
class SipTutarAlani extends StatefulWidget {
  const SipTutarAlani({
    super.key,
    required this.controller,
    this.etiket,
    this.ipucu = '0',
    this.otomatikOdak = false,
    this.onChanged,
    this.girdiFiltreleri,
    this.klavye = TextInputType.number,
  });

  final TextEditingController controller;
  final String? etiket;
  final String ipucu;
  final bool otomatikOdak;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? girdiFiltreleri;
  final TextInputType klavye;

  @override
  State<SipTutarAlani> createState() => _SipTutarAlaniState();
}

class _SipTutarAlaniState extends State<SipTutarAlani> {
  final FocusNode _odak = FocusNode();

  @override
  void initState() {
    super.initState();
    _odak.addListener(_yenile);
    widget.controller.addListener(_yenile);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_yenile);
    _odak.dispose();
    super.dispose();
  }

  void _yenile() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final odakta = _odak.hasFocus;
    final metin = widget.controller.text.isEmpty ? widget.ipucu : widget.controller.text;
    // Prototip genişliği karakter sayısından türetir: (n × .62 + .15) em.
    final genislik = (metin.length * 0.62 + 0.15) * 48;
    final stil = SipText.tutarBuyuk.copyWith(color: t.ink);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _odak.requestFocus,
      child: AnimatedContainer(
        duration: SipHareket.sure(context, const Duration(milliseconds: 200)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: odakta ? t.surface : t.bg,
          borderRadius: SipRadius.br3,
          border: Border.all(color: odakta ? t.ink : t.line, width: odakta ? 2 : 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.etiket != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(widget.etiket!,
                    style: SipText.metin(12.5, w: 600).copyWith(color: t.muted)),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('₺', style: SipText.tutar(30, w: 700).copyWith(color: t.faint)),
                const SizedBox(width: 4),
                SizedBox(
                  width: genislik,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _odak,
                    autofocus: widget.otomatikOdak,
                    keyboardType: widget.klavye,
                    textAlign: TextAlign.center,
                    onChanged: widget.onChanged,
                    inputFormatters: widget.girdiFiltreleri ??
                        [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
                    cursorColor: t.ink,
                    style: stil,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      contentPadding: EdgeInsets.zero,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: widget.ipucu,
                      hintStyle: stil.copyWith(color: t.faint),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
