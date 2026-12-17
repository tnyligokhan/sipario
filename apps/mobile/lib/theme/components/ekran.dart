// EKRAN YAPI TAŞLARI — sekme başlığı, zemin, bento kutusu, uyarı kapsülü.
// Kaynak: docs/tasarim/sipario-v2.html → `Title`, `.mesh-bg`, Bugün bento kutuları, `Bands`.

import 'package:flutter/material.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'dokunma.dart';

/// Prototip `Title` — sekme ekranının büyük başlığı: üstte sönük satır (tarih / sayı),
/// altında 30/800 başlık, sağda eylemler (senkron düğmesi, zil, menü).
class SipSekmeBaslik extends StatelessWidget {
  const SipSekmeBaslik({super.key, required this.baslik, this.ust, this.sag = const []});

  final String baslik;

  /// Başlığın üstündeki sönük satır (13/500).
  final String? ust;

  final List<Widget> sag;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde + 4, 8, SipSpace.govde, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (ust != null) Text(ust!, style: SipText.selam.copyWith(color: t.muted)),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    baslik,
                    style: SipText.sekmeBaslik.copyWith(color: t.ink),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < sag.length; i++) ...[SizedBox(width: i == 0 ? 12 : 8), sag[i]],
        ],
      ),
    );
  }
}

/// Prototip `MenuBtn` — sekme başlıklarındaki baş harfli siyah yuvarlak; çekmeceyi açar.
class SipMenuDugmesi extends StatelessWidget {
  const SipMenuDugmesi({super.key, required this.basHarf, required this.onTap});

  final String basHarf;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      container: true,
      button: true,
      label: 'Menü',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: t.hero, shape: BoxShape.circle),
          // Menü İKONU (kullanıcı kararı 2026-12-17): baş harfler profil fotoğrafı gibi okunuyordu.
          // [basHarf] çağıranların imzası bozulmasın diye duruyor, çizilmez.
          child: SipIcon(SipIcons.menu, boyut: 20, kalinlik: 2.4, renk: t.butter),
        ),
      ),
    );
  }
}

/// Prototip `.mesh-bg` — kâğıt zemin + üstte üç DURAĞAN yumuşak renk lekesi (520 px).
/// Hareket etmez (kullanıcı tercihi). Koyu temada düz zemin.
class SipMeshZemin extends StatelessWidget {
  const SipMeshZemin({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    if (t.koyu) return ColoredBox(color: t.bg, child: child);
    return CustomPaint(painter: _MeshBoya(t.bg, t.butter), child: child);
  }
}

class _MeshBoya extends CustomPainter {
  const _MeshBoya(this.zemin, this.butter);

  final Color zemin;
  final Color butter;

  static const double _yukseklik = 520;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = zemin);
    final w = size.width;
    // CSS'te ilk yazılan en üsttedir; burada sondan başa boyanır.
    void leke(double cx, double cy, double rx, double ry, Color renk, double bitis) {
      canvas.save();
      canvas.translate(cx * w, cy * _yukseklik);
      canvas.scale(rx * w, ry * _yukseklik);
      final boya = Paint()
        ..shader = RadialGradient(
          colors: [renk, renk.withValues(alpha: 0)],
          stops: [0, bitis],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));
      canvas.drawCircle(Offset.zero, 1, boya);
      canvas.restore();
    }

    leke(0.50, 0.00, 0.70, 0.30, const Color(0xFFFADEC4).withValues(alpha: 0.35), 0.75);
    leke(0.95, 0.04, 0.55, 0.34, const Color(0xFFFFFFFF).withValues(alpha: 0.85), 0.70);
    leke(0.12, 0.00, 0.60, 0.38, butter.withValues(alpha: 0.30), 0.70);
  }

  @override
  bool shouldRepaint(_MeshBoya eski) => eski.zemin != zemin || eski.butter != butter;
}

/// Bugün ekranının bento kutusu. Beyaz kutu: başlık satırı (ikon + etiket), altta büyük değer
/// ve sönük alt satır. [koyu] true ise siyah kutu (prototip "Açık sipariş"); serbest içerik
/// [govde] ile verilir.
class SipBento extends StatelessWidget {
  const SipBento({
    super.key,
    required this.ikon,
    required this.etiket,
    this.deger,
    this.alt,
    this.govde,
    this.onTap,
    this.koyu = false,
    this.uyari = false,
    this.yukseklik,
  });

  final String ikon;
  final String etiket;

  /// Büyük değer (21/800).
  final String? deger;

  /// Değerin altındaki sönük satır (11.5/600).
  final String? alt;

  /// Değer/alt yerine serbest içerik.
  final Widget? govde;

  final VoidCallback? onTap;
  final bool koyu;

  /// Başlık ikonu kırmızı.
  final bool uyari;
  final double? yukseklik;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final murekkep = koyu ? SipTokens.onHero : t.ink;
    final sonuk = koyu ? SipTokens.onHeroMid : t.muted;
    final baslik = Row(
      children: [
        SipIcon(ikon, boyut: 14, renk: uyari ? t.danger : sonuk),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            etiket,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SipText.metin(12, w: 600).copyWith(color: sonuk),
          ),
        ),
      ],
    );
    final icerik =
        govde ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (deger != null)
              Text(
                deger!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SipText.tutar(
                  21,
                  w: 800,
                ).copyWith(color: murekkep, letterSpacing: 21 * -0.03, height: 1),
              ),
            if (alt != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  alt!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(11.5, w: 600).copyWith(color: sonuk),
                ),
              ),
          ],
        );
    return SipDokun(
      onTap: onTap,
      zemin: koyu ? t.hero : t.surface,
      basiliZemin: koyu ? t.hero2 : t.surface,
      radius: koyu ? SipRadius.br26 : SipRadius.br24,
      olcekle: true,
      golge: koyu || t.koyu ? null : SipGolge.soft,
      padding: EdgeInsets.all(koyu ? 16 : 14),
      child: SizedBox(
        height: yukseklik,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            baslik,
            if (yukseklik != null) Expanded(child: icerik) else icerik,
          ],
        ),
      ),
    );
  }
}

/// Prototip `Bands` kapsülü — 48 px hap, solda 36 px ikon dairesi, metin, sağda kısa bilgi ve ok.
/// [koyu] true: siyah kapsül (abonelik, güncelleme). Değilse beyaz + ince halka.
class SipKapsul extends StatelessWidget {
  const SipKapsul({
    super.key,
    required this.ikon,
    required this.metin,
    this.meta,
    this.onTap,
    this.koyu = false,
    this.ikonZemin,
    this.ikonRenk,
    this.metaRenk,
    this.sag,
    this.ilerleme,
  });

  final String ikon;
  final String metin;
  final String? meta;
  final VoidCallback? onTap;
  final bool koyu;
  final Color? ikonZemin;
  final Color? ikonRenk;
  final Color? metaRenk;

  /// Ok yerine sağ uçta çizilecek öğe (ör. "Güncelle" düğmesi).
  final Widget? sag;

  /// 0–1 arası doluluk (indirme); arkada soluk dolgu olarak çizilir.
  final double? ilerleme;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final zemin = koyu ? t.hero : t.surface;
    final yazi = koyu ? SipTokens.onHero : t.ink;
    return Semantics(
      button: onTap != null,
      label: metin,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 48,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: zemin,
            borderRadius: SipRadius.brHap,
            border: koyu ? null : Border.all(color: t.line),
            boxShadow: t.koyu ? null : SipGolge.soft,
          ),
          child: Stack(
            children: [
              if (ilerleme != null)
                FractionallySizedBox(
                  widthFactor: ilerleme!.clamp(0, 1),
                  heightFactor: 1,
                  child: const ColoredBox(color: Color(0x21FFFFFF)),
                ),
              Padding(
                padding: const EdgeInsets.only(left: 6, right: 8),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: ikonZemin ?? (koyu ? t.butter : t.dangerSoft),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: SipIcon(
                        ikon,
                        boyut: 16,
                        kalinlik: 2.3,
                        renk: ikonRenk ?? (koyu ? t.butterInk : t.danger),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        metin,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(13.5, w: 700).copyWith(color: yazi),
                      ),
                    ),
                    if (meta != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        meta!,
                        style: SipText.metin(
                          12.5,
                          w: 700,
                        ).copyWith(color: metaRenk ?? (koyu ? t.butter : t.muted)),
                      ),
                    ],
                    const SizedBox(width: 4),
                    sag ??
                        SipIcon(
                          'ChevronRight',
                          boyut: 16,
                          renk: koyu ? SipTokens.onHeroSoft : t.faint,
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
