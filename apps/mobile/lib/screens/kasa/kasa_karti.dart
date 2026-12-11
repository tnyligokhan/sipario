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

/// Koyu kasa kartı.
class KasaKarti extends StatelessWidget {
  const KasaKarti({
    super.key,
    required this.baslik,
    required this.tutar,
    required this.teslim,
    required this.tahsilat,
    required this.gider,
    this.kuryelerde = 0,
    this.alt,
  });

  final String baslik;
  final int tutar;

  /// Teslimde alınan nakit.
  final int teslim;

  /// Eski borçtan nakit tahsilat.
  final int tahsilat;

  /// Kasadan çıkan gider.
  final int gider;

  /// Kuryelerin cebinde kalan (büyük rakamdan düşülmüş) nakit; 0 ise satır çizilmez.
  final int kuryelerde;

  /// Kartın alt satırı: kapatma düğmesi, kapandı satırı ya da uyarı.
  final Widget? alt;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final soluk = Colors.white.withValues(alpha: .6);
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
          Row(
            spacing: 8,
            children: [
              Expanded(child: _Kutu(etiket: 'Teslim', isaret: '+', tutar: teslim)),
              Expanded(child: _Kutu(etiket: 'Tahsilat', isaret: '+', tutar: tahsilat)),
              Expanded(child: _Kutu(etiket: 'Gider', isaret: '−', tutar: gider)),
            ],
          ),
          if (kuryelerde > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                SipIcon('Moped', boyut: 15, renk: soluk),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Kuryelerde ${sipPara(kuryelerde)}, kasaya henüz gelmedi',
                      style: SipText.tutar(12.5, w: 600).copyWith(color: soluk)),
                ),
              ],
            ),
          ],
          if (alt != null) ...[const SizedBox(height: 24), alt!],
        ],
      ),
    );
  }
}

class _Kutu extends StatelessWidget {
  const _Kutu({required this.etiket, required this.isaret, required this.tutar});

  final String etiket;
  final String isaret;
  final int tutar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: SipRadius.br20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiket,
              style: SipText.metin(11.5, w: 600)
                  .copyWith(color: Colors.white.withValues(alpha: .5))),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text('$isaret ${sipPara(tutar)}',
                style: SipText.tutar(14.5, w: 700).copyWith(color: Colors.white)),
          ),
        ],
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
    required this.konu,
    required this.onTap,
  });

  final String etiket;
  final int konu;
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
              Text(konu > 0 ? '$konu konu açık' : 'Hazır',
                  style: SipText.tutar(12.5, w: 700)
                      .copyWith(color: t.butterInk.withValues(alpha: .6))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kapanmış günün kart altı satırı ("Gün 18:40'ta kapandı…" + Geri al).
class KasaKapaliSatiri extends StatelessWidget {
  const KasaKapaliSatiri({super.key, required this.metin, this.onGeriAl});

  final String metin;
  final VoidCallback? onGeriAl;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(metin,
              style: SipText.metin(13).copyWith(color: Colors.white.withValues(alpha: .7))),
        ),
        if (onGeriAl != null) ...[
          const SizedBox(width: 12),
          SipButon(
            etiket: 'Geri al',
            ikon: 'Undo2',
            tur: SipButonTuru.cam,
            yukseklik: 40,
            genisle: false,
            onTap: onGeriAl,
          ),
        ],
      ],
    );
  }
}

/// Kartın içindeki mercan uyarı satırı (kapanmamış geçmiş gün).
class KasaUyariSatiri extends StatelessWidget {
  const KasaUyariSatiri({super.key, required this.metin, this.eylem});

  final String metin;

  /// Varsa satırın altında (ör. "Bu günü kapat").
  final Widget? eylem;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: t.danger.withValues(alpha: .2),
        borderRadius: SipRadius.br20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
          if (eylem != null) ...[const SizedBox(height: 12), eylem!],
        ],
      ),
    );
  }
}
