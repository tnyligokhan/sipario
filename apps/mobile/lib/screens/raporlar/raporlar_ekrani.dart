// RAPORLAR — prototip `ReportsPage` (dilim 7, B.7): aralık çubuğu, koyu geniş Satış kutusu ve
// Ürünler · Kuryeler · Müşteriler · Tahsilat · Giderler kutuları.
//
// YETKİ: yalnız `gecmisHesapArsivi` (patron) açar — kapı kabuktadır. Tek kişilik işletmede
// Kuryeler kutusu çizilmez ve Giderler tek sütuna iner (prototip `app.solo`).
//
// Seçili aralık bütün rapor sayfalarında ORTAKTIR ([RaporAraligi]): sayfada değiştirilen aralık
// geri dönünce merkezde de seçili kalır (prototip `app.repRange`).

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../kasa/tarih_araligi.dart';
import 'rapor_parcalari.dart';
import 'rapor_sayfasi.dart';
import 'rapor_verisi.dart';

/// Raporlar merkezi.
class RaporlarEkrani extends StatefulWidget {
  const RaporlarEkrani({
    super.key,
    required this.db,
    required this.bugun,
    this.kuryeGoster = true,
    this.onGiderler,
    this.onMusteri,
    this.onBorclular,
    this.paylas,
  });

  final AppDatabase db;
  final DateTime bugun;

  /// Tek kişilik işletmede false: Kuryeler kutusu yok.
  final bool kuryeGoster;

  /// Giderler sayfasını açar (Kasa ile aynı sayfa); null ise kutu dokunulmaz.
  final void Function()? onGiderler;

  /// Müşteri raporunda satıra dokununca müşteri kartı.
  final void Function(String musteriId)? onMusteri;

  /// Tahsilat raporunda "Bugünkü toplam alacak" satırı.
  final void Function()? onBorclular;

  /// Raporu paylaşır; null ise varsayılan PDF paylaşımı.
  final RaporPaylasici? paylas;

  @override
  State<RaporlarEkrani> createState() => _RaporlarEkraniState();
}

class _RaporlarEkraniState extends State<RaporlarEkrani> {
  late final RaporAraligi _aralik = RaporAraligi(
    TarihAraligi.son(widget.bugun, 7),
  );
  late Future<RaporKiyasi> _veri = _oku();

  Future<RaporKiyasi> _oku() => RaporKiyasi.oku(widget.db, _aralik.value);

  @override
  void initState() {
    super.initState();
    _aralik.addListener(_aralikDegisti);
  }

  void _aralikDegisti() {
    if (!mounted) return;
    setState(() {
      _veri = _oku();
    });
  }

  @override
  void dispose() {
    _aralik.removeListener(_aralikDegisti);
    _aralik.dispose();
    super.dispose();
  }

  Future<void> _ac(RaporTuru tur) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RaporSayfasi(
          db: widget.db,
          bugun: widget.bugun,
          tur: tur,
          aralik: _aralik,
          onMusteri: widget.onMusteri,
          onBorclular: widget.onBorclular,
          paylas: widget.paylas,
        ),
      ),
    );
    // Dönüşte yeniden oku: arada sipariş teslim edilmiş ya da gider girilmiş olabilir.
    if (!mounted) return;
    setState(() {
      _veri = _oku();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SipUst(
              baslik: 'Raporlar',
              onGeri: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 48),
                children: [
                  AralikCubugu(
                    secili: _aralik.value,
                    bugun: widget.bugun,
                    onSec: (a) => _aralik.value = a,
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SipSpace.govde,
                    ),
                    child: FutureBuilder<RaporKiyasi>(
                      future: _veri,
                      builder: (context, snap) {
                        final k = snap.data;
                        if (snap.hasError) {
                          return const SipBosDurum(
                            ikon: 'ChartColumn',
                            baslik: 'Rapor okunamadı',
                            aciklama: 'Sayfayı kapatıp yeniden açın',
                          );
                        }
                        return k == null
                            ? const SipIskelet(adet: 3)
                            : _kutular(k);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kutular(RaporKiyasi k) {
    final r = k.simdi;
    final enCok = r.urunler.isEmpty ? null : r.urunler.first;
    final degisim = r.alacakDegisimi;
    final kuryeTeslim = r.kuryeler.fold<int>(0, (s, x) => s + x.teslim);
    final giderOrani = r.ciro > 0 ? (r.gider * 100 / r.ciro).round() : null;
    final kutular = <Widget>[
      _RaporKutusu(
        ikon: 'Package',
        baslik: 'Ürünler',
        deger: enCok?.ad ?? '—',
        alt: enCok == null ? 'Satış yok' : 'En çok satan · ${enCok.adet} adet',
        onTap: () => _ac(RaporTuru.urun),
      ),
      if (widget.kuryeGoster)
        _RaporKutusu(
          ikon: 'Moped',
          baslik: 'Kuryeler',
          deger: '$kuryeTeslim teslim',
          alt: r.kuryeler.isEmpty ? 'Kurye yok' : '${r.kuryeler.length} kurye',
          onTap: () => _ac(RaporTuru.kurye),
        ),
      _RaporKutusu(
        ikon: 'Users',
        baslik: 'Müşteriler',
        deger: '${r.musteriler.length}',
        alt: 'sipariş veren · ${r.yeniMusteri} yeni',
        onTap: () => _ac(RaporTuru.musteri),
      ),
      _RaporKutusu(
        ikon: 'NotebookPen',
        baslik: 'Tahsilat',
        deger: sipPara(r.tahsilat),
        alt: degisim > 0
            ? 'Alacak ${sipPara(degisim)} arttı'
            : degisim < 0
            ? 'Alacak ${sipPara(-degisim)} azaldı'
            : 'Alacak değişmedi',
        onTap: () => _ac(RaporTuru.tahsilat),
      ),
    ];
    final gider = _RaporKutusu(
      ikon: 'ReceiptTurkishLira',
      baslik: 'Giderler',
      deger: sipPara(r.gider),
      alt: giderOrani == null
          ? 'Bu aralıkta'
          : 'Cironun %$giderOrani${yuzdeIyelik(giderOrani)}',
      onTap: widget.onGiderler,
    );
    // Kuryeler varken dört kutu iki sıra doldurur, Giderler geniş iner; yoksa Giderler
    // dördüncü kutu olur.
    if (!widget.kuryeGoster) kutular.add(gider);
    final satirlar = <Widget>[];
    for (var i = 0; i < kutular.length; i += 2) {
      satirlar.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Expanded(child: kutular[i]),
              Expanded(
                child: i + 1 < kutular.length
                    ? kutular[i + 1]
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        _SatisKutusu(
          kiyas: k,
          bugun: widget.bugun,
          onTap: () => _ac(RaporTuru.satis),
        ),
        ...satirlar,
        if (widget.kuryeGoster) IntrinsicHeight(child: gider),
      ],
    );
  }
}

/// Koyu geniş Satış kutusu: ciro, teslim sayısı, önceki döneme göre değişim, mini çubuklar.
class _SatisKutusu extends StatelessWidget {
  const _SatisKutusu({
    required this.kiyas,
    required this.bugun,
    required this.onTap,
  });

  final RaporKiyasi kiyas;
  final DateTime bugun;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final r = kiyas.simdi;
    final p = kiyas.onceki;
    final yuzde = yuzdeDegisim(r.ciro, p.ciro);
    final mx = r.gunler.fold<int>(1, (m, g) => g.ciro > m ? g.ciro : m);
    final soluk = Colors.white.withValues(alpha: .6);
    return SipDokun(
      onTap: onTap,
      radius: const BorderRadius.all(Radius.circular(26)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: t.hero,
          borderRadius: const BorderRadius.all(Radius.circular(26)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              children: [
                _IkonYuvasi(
                  ikon: 'TrendingUp',
                  zemin: Colors.white.withValues(alpha: .1),
                  renk: Colors.white,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Satış · ${r.aralik.etiket(bugun)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(
                      13,
                      w: 700,
                    ).copyWith(color: Colors.white.withValues(alpha: .65)),
                  ),
                ),
                SipIcon(
                  'ChevronRight',
                  boyut: 15,
                  renk: Colors.white.withValues(alpha: .4),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 58,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          sipPara(r.ciro),
                          style: SipText.tutar(32, w: 800).copyWith(
                            color: Colors.white,
                            letterSpacing: -1.2,
                            height: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '${r.teslim} teslim'),
                            if (yuzde != null) ...[
                              const TextSpan(text: ' · '),
                              TextSpan(
                                text:
                                    '%${yuzde.abs()} ${yuzde >= 0 ? 'artış' : 'düşüş'}',
                                style: TextStyle(
                                  color: yuzde >= 0 ? t.butter : t.danger,
                                ),
                              ),
                            ],
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.tutar(
                          12.5,
                          w: 600,
                        ).copyWith(color: soluk),
                      ),
                    ],
                  ),
                ),
                if (r.gunler.length > 1) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 42,
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 3,
                        children: [
                          for (final g in r.gunler)
                            Expanded(
                              child: FractionallySizedBox(
                                heightFactor: (g.ciro / mx)
                                    .clamp(.08, 1)
                                    .toDouble(),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: g.gun == bugun
                                        ? t.butter
                                        : Colors.white.withValues(alpha: .25),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(3),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Beyaz rapor kutusu (prototip `Tile`).
class _RaporKutusu extends StatelessWidget {
  const _RaporKutusu({
    required this.ikon,
    required this.baslik,
    required this.deger,
    required this.alt,
    this.onTap,
  });

  final String ikon;
  final String baslik;
  final String deger;
  final String alt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      radius: const BorderRadius.all(Radius.circular(24)),
      child: Container(
        constraints: const BoxConstraints(minHeight: 132),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          boxShadow: t.koyu ? null : SipGolge.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _IkonYuvasi(
                  ikon: ikon,
                  zemin: t.ink.withValues(alpha: .06),
                  renk: t.ink,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    baslik,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(13, w: 700).copyWith(color: t.muted),
                  ),
                ),
                if (onTap != null)
                  SipIcon('ChevronRight', boyut: 14, renk: t.faint),
              ],
            ),
            const Spacer(),
            const SizedBox(height: 8),
            Text(
              deger,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.tutar(
                20,
                w: 800,
              ).copyWith(letterSpacing: -.5, height: 1.2),
            ),
            const SizedBox(height: 4),
            Text(
              alt,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.metin(12, w: 600).copyWith(color: t.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _IkonYuvasi extends StatelessWidget {
  const _IkonYuvasi({
    required this.ikon,
    required this.zemin,
    required this.renk,
  });

  final String ikon;
  final Color zemin;
  final Color renk;

  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: zemin, shape: BoxShape.circle),
    child: SipIcon(ikon, boyut: 15, renk: renk),
  );
}
