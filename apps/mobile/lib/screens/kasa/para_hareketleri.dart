// PARA HAREKETLERİ — prototip `KasaMoney` (Kasa yeniden tasarımı, 2026-12-12).
//
// Kasaya girenler, çıkanlar ve sonuç tek kartta; kasaya girmeyen ödemeler (kart · havale ·
// veresiye) altta soluk kutularda. Her satır ve kutu aynı dökümü (`kasaHareketSheetAc`) açar.
// Kart hiçbir rakam TÜRETMEZ: satır tutarları dökümün toplamıdır, sonuç rakamı ekrandan gelir
// (hero ile aynı rakam — ikisi ayrışamaz).

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'kapatmadan_once.dart' show KasaBolumBasligi;
import 'kasa_hareketleri.dart';

/// "Para hareketleri" bölümü.
class ParaHareketleri extends StatelessWidget {
  const ParaHareketleri({
    super.key,
    required this.hareketler,
    required this.dukkan,
    required this.kuryeKapsami,
    required this.gunKapsami,
    required this.kuryelerde,
    required this.sonucEtiket,
    required this.sonuc,
    required this.onAc,
    this.iskonto = 0,
    this.onGiderEkle,
  });

  final KasaHareketleri hareketler;

  /// Dükkân kapsamı (Tümü · Ben · tezgâh kişisi): borç tahsilatı satırı çizilir.
  final bool dukkan;

  /// Kurye ya da "Elemanlar" kapsamı: ara tahsilat satırı çizilir.
  final bool kuryeKapsami;

  /// "Tümü": kuryelerdeki nakit satırı çizilir.
  final bool gunKapsami;

  /// Kuryelerde kalan (hero'daki "Kuryelerde" ile aynı rakam).
  final int kuryelerde;
  final String sonucEtiket;
  final int sonuc;
  final int iskonto;
  final ValueChanged<KasaHareketTuru> onAc;

  /// Gider satırının yanındaki "+" (yalnız bugün ve yetki varsa).
  final VoidCallback? onGiderEkle;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final h = hareketler;
    int adet(KasaHareketTuru k) => h.adet(k);
    final girenler = [
      (KasaHareketTuru.teslim, '+', '${adet(KasaHareketTuru.teslim)} nakit teslim'),
      if (dukkan)
        (
          KasaHareketTuru.tahsilat,
          '+',
          adet(KasaHareketTuru.tahsilat) > 0
              ? '${adet(KasaHareketTuru.tahsilat)} kayıt, eski borçtan'
              : 'Bugün yok',
        ),
    ];
    final cikanlar = [
      (
        KasaHareketTuru.gider,
        '−',
        adet(KasaHareketTuru.gider) > 0 ? '${adet(KasaHareketTuru.gider)} kayıt' : 'Girilmedi',
      ),
      if (kuryeKapsami)
        (
          KasaHareketTuru.ara,
          '−',
          adet(KasaHareketTuru.ara) > 0
              ? '${adet(KasaHareketTuru.ara)} kez kasaya verildi'
              : 'Henüz alınmadı',
        )
      else if (gunKapsami)
        (KasaHareketTuru.kurye, '−', kuryelerde > 0 ? 'Henüz kasaya gelmedi' : 'Hepsi kasada'),
    ];

    Widget satir((KasaHareketTuru, String, String) s) {
      final (tur, isaret, alt) = s;
      final deger = tur == KasaHareketTuru.kurye ? kuryelerde : h.toplam(tur);
      return Row(
        children: [
          Expanded(
            child: SipDokun(
              onTap: () => onAc(tur),
              radius: SipRadius.br18,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isaret == '+' ? t.ok.withValues(alpha: .12) : t.ink.withValues(alpha: .06),
                        shape: BoxShape.circle,
                      ),
                      child: SipIcon(tur.ikon, boyut: 17, renk: isaret == '+' ? t.ok : t.ink),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tur.baslik,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SipText.metin(14.5, w: 700)),
                          Text(alt,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SipText.metin(12).copyWith(color: t.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Altı haneli tutar dar ekranda satırı taşırmasın: tavanı aşınca küçülür.
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('$isaret ${sipPara(deger)}',
                            style: SipText.tutar(15, w: 800)
                                .copyWith(color: deger == 0 ? t.faint : t.ink)),
                      ),
                    ),
                    const SizedBox(width: 2),
                    SipIcon('ChevronRight', boyut: 16, renk: t.faint),
                  ],
                ),
              ),
            ),
          ),
          if (tur == KasaHareketTuru.gider && onGiderEkle != null) ...[
            const SizedBox(width: 4),
            SipIkonButon(
              ikon: 'Plus',
              etiket: 'Gider ekle',
              cap: 36,
              tur: SipYuvarlakTur.hayalet,
              onTap: onGiderEkle,
            ),
          ],
        ],
      );
    }

    Widget ustBaslik(String metin, {double ust = 12}) => Padding(
          padding: EdgeInsets.fromLTRB(12, ust, 12, 4),
          child: Text(
            metin.toUpperCase(),
            style: SipText.metin(11, w: 700).copyWith(color: t.faint, letterSpacing: 1.1),
          ),
        );

    const yan = [
      (KasaHareketTuru.kart, 'Kart', 'CreditCard'),
      (KasaHareketTuru.havale, 'Havale', 'Landmark'),
      (KasaHareketTuru.veresiye, 'Veresiye', 'NotebookPen'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const KasaBolumBasligi(baslik: 'Para hareketleri', alt: 'Satıra dokunun, tek tek görün'),
        SipKart(
          radius: SipRadius.br26,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ustBaslik('Giren', ust: 8),
              for (final g in girenler) satir(g),
              ustBaslik('Çıkan'),
              for (final c in cikanlar) satir(c),
              Container(
                margin: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(color: t.hero, borderRadius: SipRadius.br18),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(sonucEtiket,
                          style: SipText.metin(13, w: 600)
                              .copyWith(color: Colors.white.withValues(alpha: .7))),
                    ),
                    Text(sipPara(sonuc),
                        style: SipText.tutar(20, w: 800)
                            .copyWith(color: Colors.white, letterSpacing: -.4)),
                  ],
                ),
              ),
              ustBaslik('Kasaya girmez', ust: 16),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                child: Row(
                  spacing: 6,
                  children: [
                    for (final (tur, etiket, ikon) in yan)
                      Expanded(
                        child: SipDokun(
                          onTap: () => onAc(tur),
                          zemin: t.surface2,
                          radius: SipRadius.br14,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    SipIcon(ikon, boyut: 13, renk: t.muted),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(etiket,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: SipText.metin(11.5, w: 600)
                                              .copyWith(color: t.muted)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    sipPara(h.toplam(tur)),
                                    style: SipText.tutar(15, w: 800).copyWith(
                                      color: h.toplam(tur) == 0
                                          ? t.faint
                                          : tur == KasaHareketTuru.veresiye
                                              ? t.danger
                                              : t.ink,
                                    ),
                                  ),
                                ),
                                Text('${h.adet(tur)} kayıt',
                                    style: SipText.tutar(11, w: 600).copyWith(color: t.faint)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (iskonto > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: Text('Kapıda ${sipPara(iskonto)} iskonto yapıldı',
                      style: SipText.tutar(12, w: 600).copyWith(color: t.muted)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
