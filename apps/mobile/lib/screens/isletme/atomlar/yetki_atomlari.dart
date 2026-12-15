// KURYE YETKİ ekranlarının PAYLAŞILAN parçaları — prototip `PermsPage`, `PermGroup`,
// `SetToggle` (dilim 8, 2026-12-15). Barrel: `../isletme_atomlari.dart`.
//
// İKİ KİP aynı 14 satırı aynı kabukla gösterir:
//   • VARSAYILAN kipi (`tenant_settings`) — anahtar açık/kapalı.
//   • KİŞİ kipi (`users` ezmeleri) — anahtar kuryenin ETKİN değerini gösterir; dokunuş o
//     kuryeye özel karar yazar ve satır "Özel" rozeti alır. "varsayılana dön" kararı siler.
// Eskiden kişi kipi üç durumlu bir seçim rayıydı (Varsayılan · Açık · Kapalı); prototip ikisini
// tek anahtar ve bir bağlantıyla anlatıyor, devralınan değer satırın altında yazıyor.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/components/atoms.dart';
import '../../../theme/icons.dart';
import '../../../theme/tokens.dart';
import '../../../theme/typography.dart';

/// Kategoriye göre ikon — iki kip de aynı ikonları kullanır.
String yetkiKategoriIkonu(String kategori) => switch (kategori) {
      'Sipariş ve teslimat' => 'ClipboardList',
      'Kasa ve tahsilat' => 'Wallet',
      'Gün sonu ve devir' => 'CalendarCheck',
      'Müşteri ve gizlilik' => 'Users',
      'Ürün ve stok' => 'Boxes',
      'Çağrı' => 'PhoneIncoming',
      _ => 'Settings',
    };

/// Bir yetki kategorisinin kartı: sarı daire ikon, başlık, "N/M açık" ve ayraçlı satırlar.
class YetkiKategoriKarti extends StatelessWidget {
  const YetkiKategoriKarti({
    super.key,
    required this.kategoriAdi,
    required this.ozet,
    required this.satirlar,
  });

  final String kategoriAdi;

  /// Sağ üstteki özet (ör. "2/4 açık").
  final String ozet;

  final List<Widget> satirlar;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: t.koyu ? null : SipGolge.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.butter, shape: BoxShape.circle),
                  child: SipIcon(yetkiKategoriIkonu(kategoriAdi), boyut: 16, renk: t.butterInk),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(kategoriAdi,
                      style: SipText.metin(15, w: 800).copyWith(color: t.ink)),
                ),
                Text(ozet, style: SipText.tutar(12, w: 700).copyWith(color: t.muted)),
              ],
            ),
          ),
          for (var i = 0; i < satirlar.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            satirlar[i],
          ],
        ],
      ),
    );
  }
}

/// Prototip `SetToggle` — etiket, açıklama, sağda anahtar. Kişi kipinde altında devralınan
/// değer ve "varsayılana dön" bağlantısı çizilir.
class YetkiAnahtarSatiri extends StatelessWidget {
  const YetkiAnahtarSatiri({
    super.key,
    required this.anahtar,
    required this.etiket,
    required this.aciklama,
    required this.acik,
    required this.onDegis,
    this.ozel = false,
    this.varsayilan,
    this.onVarsayilanaDon,
  });

  /// Satırın makine kimliği; dokunulan alanın anahtarı buradan üretilir ([satirAnahtari]).
  final String anahtar;
  final String etiket;
  final String aciklama;
  final bool acik;
  final ValueChanged<bool> onDegis;

  /// Kişiye özel karar var mı ("Özel" rozeti).
  final bool ozel;

  /// Kişi kipinde bayi varsayılanının değeri; null ise varsayılan kipidir, alt satır çizilmez.
  final bool? varsayilan;

  /// Kişiye özel kararı siler; null ise bağlantı çizilmez.
  final VoidCallback? onVarsayilanaDon;

  /// Testlerin dokunacağı anahtar.
  static Key satirAnahtari(String anahtar) => Key('yetki-$anahtar');

  /// "varsayılana dön" bağlantısının anahtarı.
  static Key donusAnahtari(String anahtar) => Key('yetki-$anahtar-don');

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          toggled: acik,
          child: GestureDetector(
            key: satirAnahtari(anahtar),
            behavior: HitTestBehavior.opaque,
            onTap: () => onDegis(!acik),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, varsayilan == null ? 12 : 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(etiket,
                                  style: SipText.metin(14, w: 700).copyWith(color: t.ink)),
                            ),
                            if (ozel) ...[
                              const SizedBox(width: 6),
                              Container(
                                height: 20,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    color: t.butter, borderRadius: SipRadius.brHap),
                                child: Text('Özel',
                                    style: SipText.metin(10.5, w: 700)
                                        .copyWith(color: t.butterInk)),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(aciklama,
                            style: SipText.metin(12, w: 500, h: 1.35).copyWith(color: t.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SipKnob(acik: acik),
                ],
              ),
            ),
          ),
        ),
        if (varsayilan != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Text('Varsayılanı ${varsayilan! ? 'açık' : 'kapalı'}',
                    style: SipText.metin(12, w: 500).copyWith(color: t.muted)),
                if (onVarsayilanaDon != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    key: donusAnahtari(anahtar),
                    behavior: HitTestBehavior.opaque,
                    onTap: onVarsayilanaDon,
                    child: Text(
                      'varsayılana dön',
                      style: SipText.metin(12, w: 700).copyWith(
                        color: t.ink,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Prototip `PermsPage` koyu kartı: X/14 halkası, başlık ve açıklama.
class YetkiHeroKarti extends StatelessWidget {
  const YetkiHeroKarti({
    super.key,
    required this.acikSayi,
    required this.toplam,
    required this.baslik,
    required this.aciklama,
  });

  final int acikSayi;
  final int toplam;
  final String baslik;
  final String aciklama;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: t.hero, borderRadius: BorderRadius.circular(26)),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 64,
            child: CustomPaint(
              painter: _Halka(oran: toplam == 0 ? 0 : acikSayi / toplam, renk: t.butter),
              child: Center(
                child: Text('$acikSayi/$toplam',
                    style: SipText.tutar(15, w: 800).copyWith(color: SipTokens.onHero)),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: SipText.metin(16, w: 800).copyWith(color: SipTokens.onHero)),
                const SizedBox(height: 2),
                Text(aciklama,
                    style: SipText.metin(12.5, w: 500, h: 1.35)
                        .copyWith(color: SipTokens.onHeroMid)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Halka extends CustomPainter {
  const _Halka({required this.oran, required this.renk});

  final double oran;
  final Color renk;

  @override
  void paint(Canvas canvas, Size size) {
    const kalinlik = 6.0;
    final r = (math.min(size.width, size.height) - kalinlik) / 2;
    final merkez = size.center(Offset.zero);
    final zemin = Paint()
      ..color = SipTokens.onHeroFill2
      ..style = PaintingStyle.stroke
      ..strokeWidth = kalinlik;
    canvas.drawCircle(merkez, r, zemin);
    if (oran <= 0) return;
    final yay = Paint()
      ..color = renk
      ..style = PaintingStyle.stroke
      ..strokeWidth = kalinlik
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: merkez, radius: r), -math.pi / 2,
        2 * math.pi * oran.clamp(0, 1), false, yay);
  }

  @override
  bool shouldRepaint(_Halka eski) => eski.oran != oran || eski.renk != renk;
}
