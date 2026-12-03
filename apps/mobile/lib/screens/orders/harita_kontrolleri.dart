// HARİTANIN ÜSTÜNDEKİ KATMAN — prototip `MapPage` (yeni arayüz dilim 3d, 2026-12-04): geri
// düğmesi + cam başlık çipi + sağda yuvarlak düğmeler, lejant çipleri ve rota bandı.
//
// NEDEN AYRI DOSYA: `siparis_harita.dart` haritanın VERİ ve KAMERA akışını yönetiyor; bunlar ise
// saf çizimdir (durumları yok, callback alırlar).
//
// Eski sağ alt kontrol sütunu (yakınlaş, uzaklaş, sığdır, konumum) ve alt ortadaki "Oto Sırala"
// düğmesi prototipte yok; oto sıralama üstteki rota düğmesinin penceresine taşındı
// (`oto_siralama_penceresi.dart`). Yakınlaşma parmakla yapılır.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Prototip `MapPage` üst satırı: beyaz yuvarlak geri düğmesi + cam başlık çipi
/// ("Sipariş haritası · 6 açık"). Haritanın üstünde yüzer.
class HaritaBaslikCipi extends StatelessWidget {
  const HaritaBaslikCipi({
    super.key,
    required this.baslik,
    required this.alt,
    required this.onGeri,
    this.sonda = const [],
  });

  final String baslik;
  final String alt;
  final VoidCallback onGeri;

  /// Çipin sağındaki yuvarlak düğmeler (Oto sıralama, Kuryeler, Sıradakine odakla).
  final List<Widget> sonda;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Row(
      children: [
        SipIkonButon(ikon: 'ChevronLeft', etiket: 'Geri', onTap: onGeri),
        const SizedBox(width: 10),
        Expanded(
          child: SipCamKutu(
            yukseklik: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    baslik,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(15, w: 800).copyWith(color: t.ink),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  alt,
                  style: SipText.tutar(13, w: 600).copyWith(color: t.muted),
                ),
              ],
            ),
          ),
        ),
        for (final d in sonda) ...[const SizedBox(width: 10), d],
      ],
    );
  }
}

/// Prototip `MapPage` lejantı: pin renklerinin anlamı — Kuryesiz (sarı), Kuryede (siyah),
/// Gecikmede (kırmızı); kurye kendi haritasında Sıradaki (sarı), Sonra (siyah), Gecikmede.
/// Pin rengi `SiparisHaritaGorunumu._durumRengi` ile AYNI kuraldır.
class HaritaLejanti extends StatelessWidget {
  const HaritaLejanti({super.key, this.kuryeKipi = false});

  final bool kuryeKipi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final ogeler = <(Color, String)>[
      (t.butter, kuryeKipi ? 'Sıradaki' : 'Kuryesiz'),
      (const Color(0xFF181715), kuryeKipi ? 'Sonra' : 'Kuryede'),
      (t.danger, 'Gecikmede'),
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (renk, etiket) in ogeler)
          SipCamKutu(
            yukseklik: 28,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: renk,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  etiket,
                  style: SipText.metin(11.5, w: 700).copyWith(color: t.muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Bir kişinin rotasına odaklanınca lejantın yerine çıkan siyah bant: "Mert rotası · 3 durak".
/// Çarpı odağı kaldırır, bütün kişilerin durakları yeniden görünür.
class HaritaRotaBandi extends StatelessWidget {
  const HaritaRotaBandi({
    super.key,
    required this.ad,
    required this.durak,
    required this.onKapat,
  });

  final String ad;
  final int durak;
  final VoidCallback onKapat;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      height: 40,
      padding: const EdgeInsets.only(left: 12, right: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF181715),
        borderRadius: SipRadius.brHap,
        boxShadow: SipGolge.lift,
      ),
      child: Row(
        children: [
          SipIcon('Route', boyut: 16, renk: t.butter),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$ad rotası · $durak durak',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.metin(13, w: 700).copyWith(color: Colors.white),
            ),
          ),
          Semantics(
            button: true,
            label: 'Rotayı gizle',
            excludeSemantics: true,
            child: SipDokun(
              onTap: onKapat,
              zemin: Colors.white.withValues(alpha: 0.1),
              radius: SipRadius.brHap,
              child: SizedBox(
                width: 32,
                height: 32,
                child: Center(
                  child: SipIcon(SipIcons.x, boyut: 15, renk: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
