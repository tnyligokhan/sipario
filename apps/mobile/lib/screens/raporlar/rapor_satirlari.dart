// RAPOR SATIRLARI — rapor gövdelerinin tekrar eden satır ve kartları (dilim 7): ürün satırı,
// kurye kartı, müşteri satırı. Gövdeler (`rapor_govdeleri.dart`) bunları liste içinde dizer.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'rapor_parcalari.dart';
import 'rapor_verisi.dart';

class RaporUrunSatiri extends StatelessWidget {
  const RaporUrunSatiri({
    super.key,
    required this.sira,
    required this.urun,
    required this.oran,
  });

  final int sira;
  final UrunSatisi urun;
  final double oran;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$sira',
                style: SipText.tutar(12, w: 800).copyWith(color: t.faint),
              ),
            ),
            Expanded(
              child: Text(
                urun.ad,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SipText.metin(14, w: 600),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${urun.adet} adet',
              style: SipText.tutar(12.5).copyWith(color: t.muted),
            ),
            SizedBox(
              width: 86,
              child: Text(
                sipPara(urun.kurus),
                textAlign: TextAlign.right,
                style: SipText.tutar(14, w: 800),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 28),
          child: RaporOranCubugu(
            oran: oran,
            renk: sira == 1 ? t.ink : t.ink.withValues(alpha: .25),
          ),
        ),
      ],
    );
  }
}

class RaporKuryeKarti extends StatelessWidget {
  const RaporKuryeKarti({super.key, required this.kurye, required this.toplam});

  final KuryeTeslimi kurye;
  final int toplam;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final oran = toplam == 0 ? 0.0 : kurye.teslim / toplam;
    return RaporKarti(
      baslik: kurye.ad,
      sag: 'teslimlerin %${(oran * 100).round()}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          RaporOranCubugu(oran: oran, yukseklik: 8),
          Row(
            spacing: 8,
            children: [
              for (final (etiket, deger) in [
                ('Teslim', '${kurye.teslim}'),
                ('Nakit', sipPara(kurye.nakit)),
                ('Günlük ort.', '${kurye.gunlukOrtalama}'),
              ])
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: t.bg,
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          etiket,
                          style: SipText.metin(
                            11,
                            w: 600,
                          ).copyWith(color: t.muted),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(deger, style: SipText.tutar(15, w: 800)),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class RaporMusteriSatiri extends StatelessWidget {
  const RaporMusteriSatiri({
    super.key,
    required this.sira,
    required this.musteri,
    this.onTap,
  });

  final int sira;
  final MusteriAlisi musteri;
  final void Function(String musteriId)? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap == null ? null : () => onTap!(musteri.id),
      radius: const BorderRadius.all(Radius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sira <= 3 ? t.butter : t.bg,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$sira',
                style: SipText.tutar(
                  12,
                  w: 800,
                ).copyWith(color: sira <= 3 ? t.butterInk : t.ink),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    musteri.ad,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(14, w: 700),
                  ),
                  Text(
                    '${musteri.siparis} sipariş',
                    style: SipText.tutar(12).copyWith(color: t.muted),
                  ),
                ],
              ),
            ),
            Text(sipPara(musteri.kurus), style: SipText.tutar(14, w: 800)),
          ],
        ),
      ),
    );
  }
}
