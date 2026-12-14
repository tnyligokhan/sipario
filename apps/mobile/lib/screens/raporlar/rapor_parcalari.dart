// RAPORLARIN ORTAK PARÇALARI — prototip `Delta`, `Kpi`, `Card`, `Bars` (dilim 7).
//
// Çubuklar elle çizilir (grafik paketi yok, A.7). Büyüyerek gelme animasyonu YOK (F.3: çubukların
// büyüyerek gelmesi kaldırılanlar listesinde).

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'rapor_verisi.dart';

const _aylar = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

/// "12 Aralık".
String raporGunAdi(DateTime g) => '${g.day} ${_aylar[g.month - 1]}';

/// Sayının iyelik eki — "%12'si", "%40'ı", "%5'i" (okunuşun son hecesine göre).
String yuzdeIyelik(int n) {
  final s = n.abs();
  if (s == 0) return "'ı";
  final birler = s % 10;
  if (birler != 0) {
    return const [
      "'ı",
      "'i",
      "'si",
      "'ü",
      "'ü",
      "'i",
      "'sı",
      "'si",
      "'i",
      "'u",
    ][birler];
  }
  if (s % 100 != 0) {
    return const [
      '',
      "'u",
      "'si",
      "'u",
      "'ı",
      "'si",
      "'ı",
      "'i",
      "'i",
      "'ı",
    ][(s ~/ 10) % 10];
  }
  return s % 1000 == 0 ? "'i" : "'ü"; // yüz → yüzü, bin → bini
}

/// Önceki döneme göre değişim (prototip `Delta`). [ters] true ise azalış iyidir (iptal,
/// veresiye). null ise hiçbir şey çizilmez.
class RaporDegisim extends StatelessWidget {
  const RaporDegisim({super.key, required this.yuzde, this.ters = false});

  final int? yuzde;
  final bool ters;

  @override
  Widget build(BuildContext context) {
    final v = yuzde;
    if (v == null) return const SizedBox.shrink();
    final t = context.sip;
    final iyi = ters ? v < 0 : v >= 0;
    final renk = iyi ? t.ok : t.danger;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SipIcon(
          v >= 0 ? 'ArrowUpRight' : 'ArrowDownRight',
          boyut: 13,
          renk: renk,
        ),
        const SizedBox(width: 2),
        Text(
          '%${v.abs()}',
          style: SipText.tutar(11.5, w: 700).copyWith(color: renk),
        ),
      ],
    );
  }
}

/// Prototip `Kpi`: etiket, büyük değer, altında değişim.
class RaporKpi extends StatelessWidget {
  const RaporKpi({
    super.key,
    required this.etiket,
    required this.deger,
    this.degisim,
    this.koyu = false,
    this.ters = false,
  });

  final String etiket;
  final String deger;
  final int? degisim;
  final bool koyu;
  final bool ters;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: koyu ? t.hero : t.surface,
        borderRadius: SipRadius.br20,
        boxShadow: koyu || t.koyu ? null : SipGolge.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiket,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SipText.metin(11.5, w: 600).copyWith(
              color: koyu ? Colors.white.withValues(alpha: .55) : t.muted,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              deger,
              style: SipText.tutar(19, w: 800).copyWith(
                color: koyu ? Colors.white : t.ink,
                letterSpacing: -.4,
                height: 1.2,
              ),
            ),
          ),
          SizedBox(
            height: 18,
            child: RaporDegisim(yuzde: degisim, ters: ters),
          ),
        ],
      ),
    );
  }
}

/// KPI'ları eşit sütunlarda dizer (prototip `grid grid-cols-N gap-2`).
class RaporKpiSirasi extends StatelessWidget {
  const RaporKpiSirasi({super.key, required this.kpiler});

  final List<RaporKpi> kpiler;

  @override
  Widget build(BuildContext context) {
    final satirlar = <List<RaporKpi>>[];
    final sutun = kpiler.length == 3 ? 3 : 2;
    for (var i = 0; i < kpiler.length; i += sutun) {
      satirlar.add(kpiler.sublist(i, (i + sutun).clamp(0, kpiler.length)));
    }
    return Column(
      spacing: 8,
      children: [
        for (final s in satirlar)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [for (final k in s) Expanded(child: k)],
            ),
          ),
      ],
    );
  }
}

/// Prototip `Card`: beyaz kart, başlık ve sağda küçük not.
class RaporKarti extends StatelessWidget {
  const RaporKarti({super.key, this.baslik, this.sag, required this.child});

  final String? baslik;
  final String? sag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SipKart(
      radius: const BorderRadius.all(Radius.circular(26)),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (baslik != null) RaporKartBasligi(baslik: baslik!, sag: sag),
          child,
        ],
      ),
    );
  }
}

/// Kart başlığı satırı (tembel listeli kartlar başlığı ayrı çizer).
class RaporKartBasligi extends StatelessWidget {
  const RaporKartBasligi({super.key, required this.baslik, this.sag});

  final String baslik;
  final String? sag;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(child: Text(baslik, style: SipText.metin(14.5, w: 700))),
        if (sag != null)
          Text(sag!, style: SipText.tutar(12, w: 600).copyWith(color: t.muted)),
      ],
    );
  }
}

/// İnce ilerleme çubuğu (oran 0–1).
class RaporOranCubugu extends StatelessWidget {
  const RaporOranCubugu({
    super.key,
    required this.oran,
    this.renk,
    this.yukseklik = 6,
  });

  final double oran;
  final Color? renk;
  final double yukseklik;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ClipRRect(
      borderRadius: SipRadius.brHap,
      child: Container(
        height: yukseklik,
        color: t.ink.withValues(alpha: .06),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: oran.clamp(0, 1).toDouble(),
          heightFactor: 1,
          child: ColoredBox(color: renk ?? t.ink),
        ),
      ),
    );
  }
}

/// Günlük çubuklar (prototip `Bars`): en iyi gün koyu, diğerleri soluk; altında gün numarası.
class RaporGunCubuklari extends StatelessWidget {
  const RaporGunCubuklari({
    super.key,
    required this.gunler,
    required this.deger,
    required this.bicim,
    required this.bugun,
  });

  final List<RaporGunu> gunler;
  final int Function(RaporGunu g) deger;
  final String Function(int v) bicim;
  final DateTime bugun;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final mx = gunler.fold<int>(1, (m, g) => deger(g) > m ? deger(g) : m);
    final enIyi = gunler.reduce((a, b) => deger(b) > deger(a) ? b : a);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        SizedBox(
          height: 110,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 4,
            children: [
              for (final g in gunler)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: FractionallySizedBox(
                          heightFactor: (deger(g) / mx)
                              .clamp(.04, 1)
                              .toDouble(),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: g == enIyi
                                  ? t.ink
                                  : t.ink.withValues(alpha: .14),
                              borderRadius: const BorderRadius.all(
                                Radius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${g.gun.day}',
                        style: SipText.tutar(
                          10,
                          w: 700,
                        ).copyWith(color: g.gun == bugun ? t.ink : t.faint),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'En iyi gün '),
              TextSpan(
                text: enIyi.gun == bugun ? 'bugün' : raporGunAdi(enIyi.gun),
                style: TextStyle(color: t.ink, fontWeight: FontWeight.w700),
              ),
              TextSpan(text: ', ${bicim(deger(enIyi))}'),
            ],
          ),
          style: SipText.tutar(12).copyWith(color: t.muted),
        ),
      ],
    );
  }
}

/// Günlük veresiye (sarı) ve tahsilat (koyu) çift çubukları.
class RaporCiftCubuk extends StatelessWidget {
  const RaporCiftCubuk({super.key, required this.gunler});

  final List<RaporGunu> gunler;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final mx = gunler.fold<int>(
      1,
      (m, g) => [m, g.veresiye, g.tahsilat].reduce((a, b) => a > b ? a : b),
    );
    Widget cubuk(int v, Color renk) => Expanded(
      child: FractionallySizedBox(
        heightFactor: (v / mx).clamp(.03, 1).toDouble(),
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: BoxDecoration(
            color: renk,
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SizedBox(
          height: 110,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 4,
            children: [
              for (final g in gunler)
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 2,
                          children: [
                            cubuk(g.veresiye, t.butter),
                            cubuk(g.tahsilat, t.ink),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${g.gun.day}',
                        style: SipText.tutar(
                          10,
                          w: 700,
                        ).copyWith(color: t.faint),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Row(
          spacing: 16,
          children: [
            _Lejant(renk: t.butter, metin: 'Veresiye'),
            _Lejant(renk: t.ink, metin: 'Tahsilat'),
          ],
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
      spacing: 6,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: renk, shape: BoxShape.circle),
        ),
        Text(metin, style: SipText.metin(12, w: 600).copyWith(color: t.muted)),
      ],
    );
  }
}
