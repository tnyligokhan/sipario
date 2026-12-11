// BUGÜNÜN ÖZETİ — prototip `KasaScreen` özet kartı (dilim 6, B.6): ciro, ortalama, bekleyen,
// siparişlerin durumu, ödeme türleri, saatlere göre dağılım ve en çok satanlar.
//
// Ciro D.10'dur ([gunCirosu]); ödeme türü satırına dokunmak mevcut tahsilat dökümünü açar
// (C tablosu, gün arşivi ayrıntıları korunur).

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'kasa_verisi.dart';

const _etiketler = {'nakit': 'Nakit', 'kart': 'Kart', 'havale': 'Havale', 'veresiye': 'Veresiye'};

/// Ödeme türünün çubuk rengi (prototip `PAY_BAR`).
Color odemeRengi(SipTokens t, String tur) => switch (tur) {
  'nakit' => t.ink,
  'kart' => t.ink.withValues(alpha: .45),
  'havale' => t.ink.withValues(alpha: .2),
  _ => t.butter,
};

/// Özet kartı.
class BugununOzeti extends StatelessWidget {
  const BugununOzeti({
    super.key,
    required this.veri,
    required this.iskonto,
    required this.eskiBorcKartHavale,
    this.bugunMu = true,
  });

  final GunOzetKarti veri;

  /// Kapıda yapılan iskonto (pozitif kuruş).
  final int iskonto;

  /// Eski borçtan kart ve havale tahsilatı (pozitif kuruş).
  final int eskiBorcKartHavale;
  final bool bugunMu;

  @override
  Widget build(BuildContext context) {
    final v = veri;
    if (v.ciro.teslim == 0 && v.acikAdet == 0 && v.iptalAdet == 0) {
      return SipKart(
        radius: const BorderRadius.all(Radius.circular(30)),
        child: SipBosDurum(
          ikon: 'ChartColumn',
          baslik: bugunMu ? 'Bugün henüz teslim yok' : 'Bu gün teslim yok',
          aciklama: 'İlk teslimden sonra ciro, ödeme türleri ve saatler burada görünür',
        ),
      );
    }
    return SipKart(
      radius: const BorderRadius.all(Radius.circular(30)),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _Kpi(
                  etiket: 'Ciro',
                  deger: sipPara(v.ciro.kurus),
                  alt: '${v.ciro.teslim} teslim',
                  koyu: true,
                ),
              ),
              Expanded(
                child: _Kpi(etiket: 'Ortalama', deger: sipPara(v.ortalama), alt: 'sipariş başına'),
              ),
              Expanded(
                child: _Kpi(
                  etiket: 'Bekleyen',
                  deger: sipPara(v.acikKurus),
                  alt: '${v.acikAdet} açık sipariş',
                ),
              ),
            ],
          ),
          _Durumlar(veri: v),
          _OdemeTurleri(veri: v, iskonto: iskonto, eskiBorcKartHavale: eskiBorcKartHavale),
          if (v.saatler.isNotEmpty) _Saatler(veri: v),
          if (v.enCokSatanlar.isNotEmpty) _EnCokSatanlar(veri: v),
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.etiket, required this.deger, required this.alt, this.koyu = false});

  final String etiket;
  final String deger;
  final String alt;
  final bool koyu;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(color: koyu ? t.hero : t.surface2, borderRadius: SipRadius.br20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiket,
            style: SipText.metin(
              11.5,
              w: 600,
            ).copyWith(color: koyu ? Colors.white.withValues(alpha: .55) : t.muted),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              deger,
              style: SipText.tutar(
                17,
                w: 800,
              ).copyWith(color: koyu ? Colors.white : t.ink, letterSpacing: -.3, height: 1.2),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            alt,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SipText.tutar(11, w: 600).copyWith(color: koyu ? t.butter : t.faint),
          ),
        ],
      ),
    );
  }
}

class _Durumlar extends StatelessWidget {
  const _Durumlar({required this.veri});

  final GunOzetKarti veri;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final v = veri;
    final dilimler = [
      (v.ciro.teslim, t.ink, '${v.ciro.teslim} teslim'),
      (v.acikAdet, t.butter, '${v.acikAdet} açık'),
      (v.iptalAdet, t.danger.withValues(alpha: .6), '${v.iptalAdet} iptal'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        DefaultTextStyle.merge(
          style: SipText.tutar(12.5, w: 600).copyWith(color: t.muted),
          child: Row(
            children: [
              const Expanded(child: Text('Siparişlerin durumu')),
              Text('${v.tumAdet} sipariş'),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: SipRadius.brHap,
          child: Container(
            height: 10,
            color: t.ink.withValues(alpha: .06),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (n, renk, _) in dilimler)
                  if (n > 0)
                    Expanded(
                      flex: n,
                      child: ColoredBox(color: renk),
                    ),
              ],
            ),
          ),
        ),
        Wrap(
          spacing: 16,
          children: [for (final (_, renk, etiket) in dilimler) _Lejant(renk: renk, metin: etiket)],
        ),
      ],
    );
  }
}

class _Lejant extends StatelessWidget {
  const _Lejant({required this.renk, required this.metin});

  final Color renk;
  final String metin;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: renk, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(metin, style: SipText.tutar(12, w: 600).copyWith(color: t.muted)),
      ],
    );
  }
}

class _OdemeTurleri extends StatelessWidget {
  const _OdemeTurleri({
    required this.veri,
    required this.iskonto,
    required this.eskiBorcKartHavale,
  });

  final GunOzetKarti veri;
  final int iskonto;
  final int eskiBorcKartHavale;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final odeme = veri.odeme;
    final toplam = odeme.values.fold<int>(0, (s, v) => s + v);
    int yuzde(int v) => toplam == 0 ? 0 : (v * 100 / toplam).round();
    Widget not(String etiket, String deger) => Row(
      children: [
        Expanded(child: Text(etiket)),
        Text(
          deger,
          style: TextStyle(fontWeight: FontWeight.w700, color: t.ink),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text('Ödeme türleri', style: SipText.metin(13.5, w: 700)),
        if (toplam > 0)
          ClipRRect(
            borderRadius: SipRadius.brHap,
            child: SizedBox(
              height: 14,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 3,
                children: [
                  for (final tur in GunOzetKarti.odemeSirasi)
                    if ((odeme[tur] ?? 0) > 0)
                      Expanded(
                        flex: odeme[tur]!,
                        child: ColoredBox(color: odemeRengi(t, tur)),
                      ),
                ],
              ),
            ),
          ),
        // İKİ SÜTUN geniş alanda; dar ekranda (büyük yazı tipi) tek sütun — tutar kırpılmaz.
        LayoutBuilder(
          builder: (context, kisit) {
            final ikili = kisit.maxWidth >= 320;
            final genislik = ikili ? (kisit.maxWidth - 16) / 2 : kisit.maxWidth;
            return Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                for (final tur in GunOzetKarti.odemeSirasi)
                  SizedBox(
                    width: genislik,
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: odemeRengi(t, tur),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: '${_etiketler[tur]} '),
                                TextSpan(
                                  text: '%${yuzde(odeme[tur] ?? 0)}',
                                  style: TextStyle(color: t.faint),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SipText.tutar(13, w: 600),
                          ),
                        ),
                        Text(sipPara(odeme[tur] ?? 0), style: SipText.tutar(13.5, w: 800)),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.br14),
          child: DefaultTextStyle.merge(
            style: SipText.tutar(12.5).copyWith(color: t.muted),
            child: Column(
              spacing: 4,
              children: [
                not('Teslimde nakit alınan', sipPara(odeme['nakit'] ?? 0)),
                if ((odeme['veresiye'] ?? 0) > 0)
                  not('Veresiyeye yazılan, kasaya girmez', sipPara(odeme['veresiye']!)),
                if (iskonto > 0) not('Kapıda yapılan iskonto', '−${sipPara(iskonto)}'),
                if (eskiBorcKartHavale > 0)
                  not('Eski borçtan kart ve havale tahsilatı', sipPara(eskiBorcKartHavale)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Saatler extends StatelessWidget {
  const _Saatler({required this.veri});

  final GunOzetKarti veri;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final (enSaat, enAdet) = veri.enYogun;
    final mx = veri.saatler.fold<int>(1, (m, s) => s.$2 > m ? s.$2 : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('Saatlere göre', style: SipText.metin(13.5, w: 700)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'En yoğun $enSaat:00, $enAdet sipariş',
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SipText.tutar(12, w: 600).copyWith(color: t.muted),
              ),
            ),
          ],
        ),
        SizedBox(
          height: 92,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 6,
            children: [
              for (final (saat, adet) in veri.saatler)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Çubuk, etiketten KALAN yüksekliğin oranıdır: büyük yazı tipinde etiket
                      // büyüyünce çubuk kısalır, sütun taşmaz.
                      Flexible(
                        child: FractionallySizedBox(
                          heightFactor: (adet / mx).clamp(.06, 1).toDouble(),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: saat == enSaat
                                  ? t.ink
                                  : t.ink.withValues(alpha: adet > 0 ? .14 : .05),
                              borderRadius: const BorderRadius.all(Radius.circular(6)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$saat',
                        style: SipText.tutar(
                          10.5,
                          w: 700,
                        ).copyWith(color: saat == enSaat ? t.ink : t.faint),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EnCokSatanlar extends StatelessWidget {
  const _EnCokSatanlar({required this.veri});

  final GunOzetKarti veri;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final liste = veri.enCokSatanlar;
    final ilk = liste.first.$2 == 0 ? 1 : liste.first.$2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text('En çok satanlar', style: SipText.metin(13.5, w: 700)),
        for (final (i, (ad, adet)) in liste.take(4).indexed)
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == 0 ? t.butter : t.surface2,
                  shape: BoxShape.circle,
                ),
                child: Text('${i + 1}', style: SipText.tutar(12, w: 800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ad,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(13.5, w: 600),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: SipRadius.brHap,
                      child: Container(
                        height: 6,
                        color: t.ink.withValues(alpha: .06),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: (adet / ilk).clamp(0, 1).toDouble(),
                            heightFactor: 1,
                          child: ColoredBox(color: t.ink),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text('$adet adet', style: SipText.tutar(13.5, w: 800)),
            ],
          ),
        if (liste.length > 4)
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: Text(
              've ${liste.length - 4} ürün daha',
              style: SipText.tutar(12).copyWith(color: t.muted),
            ),
          ),
      ],
    );
  }
}
