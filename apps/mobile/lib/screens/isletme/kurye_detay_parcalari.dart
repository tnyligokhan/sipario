// KURYE SAYFASININ PARÇALARI — koyu kart, nakit kartı, elindeki siparişler, teslimler, son
// yedi gün. Hiçbiri veri okumaz ya da yazmaz: verilen değeri çizer, dokunuşu bildirir.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../kasa/kasa_hareketleri.dart' show kasaSaat;
import '../kasa/kasa_teslimatlari.dart' show TeslimSatiri;
import '../kasa/kasa_verisi.dart' show KuryeKasaDurumu;
import '../orders/order_bicim.dart' show gecenSure, odemeTipiEtiketi;
import '../shell/bugun_ozeti.dart' show kGecikmeEsigi;
import 'kurye_ozeti.dart';

/// Bölüm başlığı: solda ad, sağda soluk sayı.
class KuryeBolumBasligi extends StatelessWidget {
  const KuryeBolumBasligi(this.baslik, {super.key, this.sag});

  final String baslik;
  final String? sag;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(baslik, style: SipText.metin(13, w: 700).copyWith(color: t.muted)),
          ),
          if (sag != null)
            Text(sag!, style: SipText.tutar(12, w: 600).copyWith(color: t.faint)),
        ],
      ),
    );
  }
}

/// Koyu kart üstündeki eylem düğmesi.
class KuryeEylemi extends StatelessWidget {
  const KuryeEylemi({super.key, required this.ikon, required this.etiket, required this.onTap});

  final String ikon;
  final String etiket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: SipDokun(
          onTap: onTap,
          zemin: SipTokens.onHeroFill,
          basiliZemin: SipTokens.onHeroFill2,
          radius: BorderRadius.circular(18),
          child: SizedBox(
            height: 62,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SipIcon(ikon, boyut: 18, renk: SipTokens.onHero),
                const SizedBox(height: 4),
                Text(etiket,
                    style: SipText.metin(11.5, w: 700).copyWith(color: SipTokens.onHero),
                    maxLines: 1),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Prototip `CourierPage` koyu kartı.
class KuryeHeroKarti extends StatelessWidget {
  const KuryeHeroKarti({
    super.key,
    required this.ad,
    required this.alt,
    required this.durum,
    required this.bilgi,
    required this.eylemler,
  });

  final String ad;
  final String alt;
  final Widget durum;
  final String bilgi;
  final List<KuryeEylemi> eylemler;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: t.hero, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ad,
                        style: SipText.metin(22, w: 800)
                            .copyWith(color: SipTokens.onHero, letterSpacing: -0.5)),
                    const SizedBox(height: 2),
                    Text(alt,
                        style: SipText.tutar(13, w: 500).copyWith(color: SipTokens.onHeroMid)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              durum,
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const SipIcon('MapPin', boyut: 14, renk: SipTokens.onHeroMid),
              const SizedBox(width: 6),
              Expanded(
                child: Text(bilgi,
                    style: SipText.metin(12.5, w: 500).copyWith(color: SipTokens.onHeroMid)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(children: eylemler),
        ],
      ),
    );
  }
}

/// "Bugünkü nakit": kuryedeki tutar, dökümü ve iki eylem.
class KuryeNakitKarti extends StatelessWidget {
  const KuryeNakitKarti({super.key, required this.kasa, this.onBirKismi, this.onHepsi});

  final KuryeKasaDurumu kasa;

  /// Null ise eylem çizilmez (yetki yok ya da salt-okunur kip).
  final VoidCallback? onBirKismi;
  final VoidCallback? onHepsi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final kalan = math.max(0, kasa.kalan);
    final eylem = kalan > 0 && !kasa.kapandi && onBirKismi != null && onHepsi != null;
    return SipKart(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(kasa.kapandi ? 'Kasaya devredildi' : 'Kuryede',
                    style: SipText.metin(13, w: 600).copyWith(color: t.muted)),
              ),
              Text(sipTutar(kalan), style: SipText.tutar(26, w: 800).copyWith(color: t.ink)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                _DokumSatiri(etiket: 'Nakit teslimler', tutar: sipTutar(kasa.toplanan)),
                if (kasa.alinan != 0)
                  _DokumSatiri(etiket: 'Ara tahsilat', tutar: '−${sipTutar(kasa.alinan)}'),
                if (kasa.harcanan != 0)
                  _DokumSatiri(etiket: 'Saha gideri', tutar: '−${sipTutar(kasa.harcanan)}'),
              ],
            ),
          ),
          if (eylem) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SipButon(
                    etiket: 'Bir kısmını al',
                    ikon: 'HandCoins',
                    tur: SipButonTuru.ikincil,
                    onTap: onBirKismi,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SipButon(etiket: 'Hepsini aldım', ikon: SipIcons.check, onTap: onHepsi),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DokumSatiri extends StatelessWidget {
  const _DokumSatiri({required this.etiket, required this.tutar});

  final String etiket;
  final String tutar;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(etiket, style: SipText.metin(12.5, w: 500).copyWith(color: t.muted)),
          ),
          Text(tutar, style: SipText.tutar(12.5, w: 700).copyWith(color: t.ink)),
        ],
      ),
    );
  }
}

/// Elindeki açık siparişler (numaralı; ilk sıradaki vurgulu).
class KuryeElindekiler extends StatelessWidget {
  const KuryeElindekiler({super.key, required this.siparisler, required this.onSiparis});

  final List<ElindekiSiparis> siparisler;
  final ValueChanged<String> onSiparis;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    if (siparisler.isEmpty) {
      return SipKart(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text('Elinde sipariş yok',
              textAlign: TextAlign.center,
              style: SipText.metin(13.5, w: 500).copyWith(color: t.muted)),
        ),
      );
    }
    final simdi = DateTime.now();
    return SipKart(
      child: Column(
        children: [
          for (var i = 0; i < siparisler.length; i++)
            SipDokun(
              onTap: () => onSiparis(siparisler[i].id),
              radius: BorderRadius.circular(16),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == 0 ? t.butter : t.bg,
                      shape: BoxShape.circle,
                    ),
                    child: Text('${i + 1}',
                        style: SipText.tutar(12, w: 800)
                            .copyWith(color: i == 0 ? t.butterInk : t.ink)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(siparisler[i].musteriAd,
                            style: SipText.metin(14.5, w: 700).copyWith(color: t.ink),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        if (siparisler[i].kalemler.isNotEmpty)
                          Text(siparisler[i].kalemler,
                              style: SipText.metin(12, w: 500).copyWith(color: t.muted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(sipTutar(siparisler[i].tutarKurus),
                          style: SipText.tutar(14, w: 800).copyWith(color: t.ink)),
                      Text(
                        gecenSure(siparisler[i].occurredAt.toIso8601String(), simdi: simdi),
                        style: SipText.tutar(11, w: 700).copyWith(
                          color: simdi.difference(siparisler[i].occurredAt) >= kGecikmeEsigi
                              ? t.danger
                              : t.faint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Bugün teslim ettikleri.
class KuryeTeslimleri extends StatelessWidget {
  const KuryeTeslimleri({super.key, required this.teslimler});

  final List<TeslimSatiri> teslimler;

  static String _ikon(String odeme) => switch (odeme) {
        'nakit' => 'Banknote',
        'kart' => 'CreditCard',
        'havale' => 'Landmark',
        'veresiye' => 'NotebookPen',
        _ => 'Banknote',
      };

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipKart(
      child: Column(
        children: [
          for (var i = 0; i < teslimler.length; i++) ...[
            if (i > 0) Divider(height: 1, color: t.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(teslimler[i].musteriAd,
                            style: SipText.metin(14, w: 700).copyWith(color: t.ink),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        Text(
                          [
                            if (teslimler[i].code != null) '#${teslimler[i].code}',
                            kasaSaat(teslimler[i].occurredAt),
                          ].join(', '),
                          style: SipText.tutar(12, w: 500).copyWith(color: t.muted),
                        ),
                      ],
                    ),
                  ),
                  SipIcon(_ikon(teslimler[i].odemeTuru), boyut: 13, renk: t.muted),
                  const SizedBox(width: 4),
                  Text(odemeTipiEtiketi(teslimler[i].odemeTuru),
                      style: SipText.metin(12, w: 700).copyWith(color: t.muted)),
                  SizedBox(
                    width: 76,
                    child: Text(sipTutar(teslimler[i].kurus),
                        textAlign: TextAlign.right,
                        style: SipText.tutar(14, w: 800).copyWith(color: t.ink)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Son yedi günün teslim çubukları; bugün koyu.
class KuryeHaftaKarti extends StatelessWidget {
  const KuryeHaftaKarti({super.key, required this.hafta, this.onRapor});

  final List<KuryeGunu> hafta;

  /// "Kurye raporunu aç"; null ise düğme çizilmez (geçmiş hesabı görme yetkisi yok).
  final VoidCallback? onRapor;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final enCok = hafta.fold(1, (a, g) => math.max(a, g.adet));
    return SipKart(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 110,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final g in hafta)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('${g.adet}',
                              style: SipText.tutar(10.5, w: 700).copyWith(color: t.muted)),
                          const SizedBox(height: 4),
                          Container(
                            height: math.max(4, g.adet / enCok * 60),
                            decoration: BoxDecoration(
                              color: g.bugun ? t.hero : t.line,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('${g.gun.day}',
                              style: SipText.tutar(10.5, w: 700)
                                  .copyWith(color: g.bugun ? t.ink : t.faint)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (onRapor != null) ...[
            const SizedBox(height: 12),
            SipDokun(
              onTap: onRapor,
              zemin: t.bg,
              radius: SipRadius.brHap,
              child: SizedBox(
                height: 36,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Kurye raporunu aç',
                        style: SipText.metin(12.5, w: 700).copyWith(color: t.ink)),
                    const SizedBox(width: 4),
                    SipIcon(SipIcons.right, boyut: 14, renk: t.ink),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
