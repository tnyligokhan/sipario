// Sipario paylaşılan atomlar — YERLEŞİM SARMALAYICILARI.
// Kaynak CSS: `.ayar-kart`, `.gs-kasa`, `.ana-baslik`, `.md-baslik`, `.gs-baslik`, `.sdx-sec`,
// `.md-not`, `.srow-not`.

import 'package:flutter/material.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Kart ve bölüm sarmalayıcıları
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Prototip kartı (`bg-card soft rounded-[22px]`) — beyaz yüzey, yumuşak gölge.
/// [golge] false ise düz (gruplu form kartı kâğıt zemininde, ince halkayla durur).
class SipKart extends StatelessWidget {
  const SipKart({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: SipSpace.x3),
    this.radius = SipRadius.br3,
    this.zemin,
    this.golge = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;
  final Color? zemin;
  final bool golge;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: zemin ?? t.surface,
        borderRadius: radius,
        boxShadow: golge && !t.koyu ? SipGolge.soft : null,
      ),
      child: child,
    );
  }
}

/// Prototip `SectionHead` — 17/700 başlık, sağda isteğe bağlı "eylem ›" bağlantısı.
class SipBolumBaslik extends StatelessWidget {
  const SipBolumBaslik(
    this.metin, {
    super.key,
    this.sag,
    this.eylem,
    this.onEylem,
    this.ustBosluk = 20,
    this.altBosluk = 8,
  });

  final String metin;

  /// Sağdaki serbest öğe. [eylem] verilirse onun yerine "eylem ›" çizilir.
  final Widget? sag;

  /// Sağdaki bağlantı metni (ör. "Tümü").
  final String? eylem;
  final VoidCallback? onEylem;

  final double ustBosluk;
  final double altBosluk;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final baglanti = eylem == null
        ? sag
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onEylem,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(eylem!, style: SipText.metin(13, w: 600).copyWith(color: t.muted)),
                SipIcon('ChevronRight', boyut: 15, renk: t.muted),
              ],
            ),
          );
    return Padding(
      padding: EdgeInsets.fromLTRB(4, ustBosluk, 4, altBosluk),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              metin,
              style: SipText.bolumBaslik.copyWith(color: t.ink),
            ),
          ),
          ?baglanti,
        ],
      ),
    );
  }
}

/// CSS `.md-not` / `.srow-not` — sarı zeminli not/uyarı kutusu.
class SipNotKutusu extends StatelessWidget {
  const SipNotKutusu({
    super.key,
    required this.metin,
    this.ikon = SipIcons.info,
    this.tur = SipNotTuru.uyari,
    this.onEtiket,
  });

  final String metin;
  final String ikon;
  final SipNotTuru tur;

  /// Metnin başına kalın olarak eklenecek etiket (CSS `.srow-not b`).
  final String? onEtiket;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final (zemin, renk) = switch (tur) {
      SipNotTuru.uyari => (t.warnSoft, t.warn),
      SipNotTuru.bilgi => (t.surface2, t.ink),
      SipNotTuru.hata => (t.dangerSoft, t.danger),
      SipNotTuru.basari => (t.okSoft, t.ok),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.x2, vertical: SipSpace.xl),
      decoration: BoxDecoration(color: zemin, borderRadius: SipRadius.br18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: SipIcon(ikon, boyut: 16, kalinlik: 2, renk: renk),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  if (onEtiket != null)
                    TextSpan(
                      text: '$onEtiket ',
                      style: SipText.not.copyWith(
                        color: renk,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  TextSpan(text: metin),
                ],
              ),
              style: SipText.not.copyWith(
                color: tur == SipNotTuru.uyari ? t.ink2 : renk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum SipNotTuru { uyari, bilgi, hata, basari }

