// KASA KARTI — prototip `KasaScreen` ve `ArchiveView` üst bloğu (dilim 6).
//
// Büyük rakam ekrandan TÜRETİLMEZ: bugün için `DayClosingRepository.onizle`nin beklenen nakdi
// (kuryelerde kalan düşülmüş), geçmiş gün için kasaya giren net nakit. Üç kutu (Teslim ·
// Tahsilat · Gider) o rakamın dökümüdür ve toplamları kasaya giren nete eşittir; kuryelerde
// kalan varsa ayrı satırla söylenir — yoksa kutular toplamı büyük rakamı tutmazdı.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

const _heroRadius = BorderRadius.all(Radius.circular(34));

/// Kasa kartının bir kutusu (Teslim · Tahsilat/Ara tahsilat · Gider). Dokununca dökümü açar.
class KasaKutusu {
  const KasaKutusu({required this.etiket, required this.isaret, required this.tutar, this.onTap});

  final String etiket;

  /// "+" kasaya giren, "−" çıkan.
  final String isaret;
  final int tutar;
  final VoidCallback? onTap;
}

/// Koyu kasa kartı (prototip `KasaScreen` hero).
class KasaKarti extends StatelessWidget {
  const KasaKarti({
    super.key,
    required this.baslik,
    required this.tutar,
    required this.kutular,
    this.kuryelerde = 0,
    this.kuryelerdeAlt = 'Kasaya henüz gelmedi',
    this.onKuryelerde,
    this.alt,
  });

  final String baslik;
  final int tutar;
  final List<KasaKutusu> kutular;

  /// Kuryelerin cebinde kalan (büyük rakamdan düşülmüş) nakit; 0 ise satır çizilmez.
  final int kuryelerde;
  final String kuryelerdeAlt;
  final VoidCallback? onKuryelerde;

  /// Kartın alt bölümü: kapatma düğmesi, kapandı satırı ya da uyarı.
  final Widget? alt;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final soluk = Colors.white.withValues(alpha: .6);
    final cizgi = Colors.white.withValues(alpha: .08);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: t.hero, borderRadius: _heroRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(baslik, style: SipText.metin(13.5, w: 600).copyWith(color: soluk)),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              sipPara(tutar),
              style: SipText.tutar(48, w: 800)
                  .copyWith(color: Colors.white, letterSpacing: -2.4, height: 1),
            ),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: SipRadius.br24,
            child: ColoredBox(
              color: Colors.white.withValues(alpha: .06),
              child: Column(
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, k) in kutular.indexed) ...[
                          if (i > 0) VerticalDivider(width: 1, thickness: 1, color: cizgi),
                          Expanded(child: _Kutu(kutu: k)),
                        ],
                      ],
                    ),
                  ),
                  if (kuryelerde > 0) ...[
                    Divider(height: 1, thickness: 1, color: cizgi),
                    _KuryelerdeSatiri(tutar: kuryelerde, alt: kuryelerdeAlt, onTap: onKuryelerde),
                  ],
                ],
              ),
            ),
          ),
          if (alt != null) ...[const SizedBox(height: 24), alt!],
        ],
      ),
    );
  }
}

class _Kutu extends StatelessWidget {
  const _Kutu({required this.kutu});

  final KasaKutusu kutu;

  @override
  Widget build(BuildContext context) {
    final k = kutu;
    final arti = k.isaret == '+';
    return Semantics(
      button: k.onTap != null,
      label: '${k.etiket} ${k.isaret} ${sipPara(k.tutar)}, ayrıntı',
      excludeSemantics: true,
      child: SipDokun(
        onTap: k.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: arti
                          ? const Color(0xFF2E9E6B).withValues(alpha: .3)
                          : Colors.white.withValues(alpha: .1),
                      shape: BoxShape.circle,
                    ),
                    child: Text(k.isaret,
                        style: SipText.metin(11, w: 800).copyWith(
                            height: 1,
                            color: arti ? Colors.white : Colors.white.withValues(alpha: .7))),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(k.etiket,
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: SipText.metin(11.5, w: 600)
                            .copyWith(color: Colors.white.withValues(alpha: .5))),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(sipPara(k.tutar),
                    style: SipText.tutar(15, w: 800).copyWith(
                        letterSpacing: -.3,
                        color: k.tutar == 0 ? Colors.white.withValues(alpha: .35) : Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KuryelerdeSatiri extends StatelessWidget {
  const _KuryelerdeSatiri({required this.tutar, required this.alt, this.onTap});

  final int tutar;
  final String alt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.butter, shape: BoxShape.circle),
              child: SipIcon('Moped', boyut: 16, renk: t.butterInk),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kuryelerde',
                      style: SipText.metin(13, w: 700).copyWith(color: Colors.white)),
                  Text(alt,
                      style: SipText.metin(11.5, w: 600)
                          .copyWith(color: Colors.white.withValues(alpha: .5))),
                ],
              ),
            ),
            Text(sipPara(tutar),
                style: SipText.tutar(15, w: 800).copyWith(color: Colors.white)),
            const SizedBox(width: 2),
            SipIcon('ChevronRight', boyut: 14, renk: Colors.white.withValues(alpha: .35)),
          ],
        ),
      ),
    );
  }
}

/// "Günü kapat" kapsülü — prototipte kartın altındaki tereyağı düğme. [konu] açık madde sayısı
/// (0 = "Hazır").
class KasaKapatDugmesi extends StatelessWidget {
  const KasaKapatDugmesi({
    super.key,
    required this.etiket,
    this.konu = 0,
    this.sag,
    required this.onTap,
  });

  final String etiket;
  final int konu;

  /// Sağdaki soluk metin; verilmezse [konu]dan ("N konu açık" / "Hazır").
  final String? sag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      button: true,
      label: etiket,
      excludeSemantics: true,
      child: SipDokun(
        onTap: onTap,
        child: Container(
          height: 60,
          padding: const EdgeInsets.only(left: 8, right: 20),
          decoration: BoxDecoration(color: t.butter, borderRadius: SipRadius.brHap),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: t.hero, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: SipIcon('Lock', boyut: 18, kalinlik: 2.4, renk: t.butter),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(etiket,
                    style: SipText.metin(15.5, w: 800).copyWith(color: t.butterInk)),
              ),
              Text(sag ?? (konu > 0 ? '$konu konu açık' : 'Hazır'),
                  style: SipText.tutar(12.5, w: 700)
                      .copyWith(color: t.butterInk.withValues(alpha: .6))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kart altı bilgi satırı: kapanmış hesap ("18:40'ta ₺3.020 sayılarak kapandı") ya da açıklama.
/// [kilit] satırın başına kilit çizer; [eylemEtiket] sağda cam düğme (Ayrıntı · Geri al).
class KasaKapaliSatiri extends StatelessWidget {
  const KasaKapaliSatiri({
    super.key,
    required this.metin,
    this.kilit = false,
    this.eylemEtiket,
    this.eylemIkon,
    this.onEylem,
  });

  final String metin;
  final bool kilit;
  final String? eylemEtiket;
  final String? eylemIkon;
  final VoidCallback? onEylem;

  @override
  Widget build(BuildContext context) {
    final soluk = Colors.white.withValues(alpha: kilit ? .7 : .55);
    return Row(
      children: [
        if (kilit) ...[
          SipIcon('Lock', boyut: 15, renk: Colors.white.withValues(alpha: .6)),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(metin,
              style: SipText.tutar(kilit ? 13 : 12.5, w: kilit ? 600 : 500)
                  .copyWith(color: soluk, height: 1.5)),
        ),
        if (onEylem != null && eylemEtiket != null) ...[
          const SizedBox(width: 12),
          SipButon(
            etiket: eylemEtiket!,
            ikon: eylemIkon,
            tur: SipButonTuru.cam,
            yukseklik: SipButonBoy.kucuk,
            genisle: false,
            onTap: onEylem,
          ),
        ],
      ],
    );
  }
}

/// Kartın içindeki mercan uyarı kutusu (kapanmamış geçmiş gün); [eylem] kutunun altında.
class KasaUyariSatiri extends StatelessWidget {
  const KasaUyariSatiri({super.key, required this.metin, this.eylem});

  final String metin;
  final Widget? eylem;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: t.danger.withValues(alpha: .2),
            borderRadius: SipRadius.br20,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: SipIcon('TriangleAlert', boyut: 16, renk: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(metin,
                    style: SipText.metin(13, w: 600).copyWith(color: Colors.white)),
              ),
            ],
          ),
        ),
        ?eylem,
      ],
    );
  }
}
