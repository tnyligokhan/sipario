// RAPOR SAYFASI — prototip `ReportPage` (dilim 7): başlık + paylaş düğmesi, ortak aralık çubuğu,
// "önceki N günle karşılaştırılıyor" satırı ve rapor türünün gövdesi ([RaporGovdesi]).
//
// Sayfa tek bir [CustomScrollView]dır: Ürün raporu yüzlerce satır olabilir ve tembel kurulur
// (hız kuralı 4), bu yüzden gövdeler widget değil SLIVER listesi döndürür.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../kasa/tarih_araligi.dart';
import 'rapor_govdeleri.dart';
import 'rapor_pdf.dart';
import 'rapor_verisi.dart';

/// Beş rapor (prototip `REPORTS`).
enum RaporTuru {
  satis('Satış raporu'),
  urun('Ürün raporu'),
  kurye('Kurye raporu'),
  musteri('Müşteri raporu'),
  tahsilat('Tahsilat ve veresiye');

  const RaporTuru(this.baslik);

  final String baslik;
}

/// Raporlar merkezi ile sayfaları arasında ORTAK seçili aralık.
class RaporAraligi extends ValueNotifier<TarihAraligi> {
  RaporAraligi(super.value);
}

/// Bir raporu dışarı verir (varsayılan: PDF paylaşımı). Testte sahtesi geçilir.
typedef RaporPaylasici =
    Future<void> Function(BuildContext context, RaporBelgesi belge);

/// Bir rapor sayfasının okuduğu her şey.
class RaporSayfaVerisi {
  const RaporSayfaVerisi({required this.kiyas, this.toplamAlacak});

  final RaporKiyasi kiyas;

  /// Yalnız tahsilat raporunda okunur (Borçlular sayfasıyla aynı rakam).
  final int? toplamAlacak;

  /// Önceki dönemde hiç hareket yoksa karşılaştırma satırı yazılmaz.
  bool get kiyasVar {
    final p = kiyas.onceki;
    return p.teslim + p.iptal + p.veresiye + p.tahsilat > 0;
  }
}

/// Tek rapor sayfası.
class RaporSayfasi extends StatefulWidget {
  const RaporSayfasi({
    super.key,
    required this.db,
    required this.bugun,
    required this.tur,
    required this.aralik,
    this.onMusteri,
    this.onBorclular,
    this.paylas,
  });

  final AppDatabase db;
  final DateTime bugun;
  final RaporTuru tur;
  final RaporAraligi aralik;
  final void Function(String musteriId)? onMusteri;
  final void Function()? onBorclular;
  final RaporPaylasici? paylas;

  @override
  State<RaporSayfasi> createState() => _RaporSayfasiState();
}

class _RaporSayfasiState extends State<RaporSayfasi> {
  late Future<RaporSayfaVerisi> _veri = _oku();
  bool _paylasiliyor = false;

  Future<RaporSayfaVerisi> _oku() async => RaporSayfaVerisi(
    kiyas: await RaporKiyasi.oku(widget.db, widget.aralik.value),
    toplamAlacak: widget.tur == RaporTuru.tahsilat
        ? await toplamAlacak(widget.db)
        : null,
  );

  @override
  void initState() {
    super.initState();
    widget.aralik.addListener(_aralikDegisti);
  }

  void _aralikDegisti() {
    if (!mounted) return;
    setState(() {
      _veri = _oku();
    });
  }

  @override
  void dispose() {
    widget.aralik.removeListener(_aralikDegisti);
    super.dispose();
  }

  Future<void> _paylas() async {
    if (_paylasiliyor) return;
    setState(() => _paylasiliyor = true);
    try {
      final veri = await _veri;
      if (!mounted) return;
      final belge = RaporBelgesi(
        tur: widget.tur,
        veri: veri,
        bugun: widget.bugun,
      );
      await (widget.paylas ?? raporPdfPaylas)(context, belge);
    } on Object {
      if (mounted) SipToast.goster(context, 'Rapor hazırlanamadı');
    } finally {
      if (mounted) setState(() => _paylasiliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final a = widget.aralik.value;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SipUst(
              baslik: widget.tur.baslik,
              onGeri: () => Navigator.of(context).maybePop(),
              sag: [
                SipIkonButon(
                  ikon: 'Share2',
                  etiket: 'Raporu paylaş',
                  onTap: _paylasiliyor ? null : _paylas,
                ),
              ],
            ),
            Expanded(
              child: FutureBuilder<RaporSayfaVerisi>(
                future: _veri,
                builder: (context, snap) {
                  final v = snap.data;
                  final ust = <Widget>[
                    SliverToBoxAdapter(
                      child: AralikCubugu(
                        secili: a,
                        bugun: widget.bugun,
                        onSec: (yeni) => widget.aralik.value = yeni,
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        SipSpace.govde + 4,
                        6,
                        SipSpace.govde,
                        16,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          '${a.etiket(widget.bugun)} · ${a.gunSayisi} gün'
                          '${v != null && v.kiyasVar ? ' · önceki ${a.gunSayisi} günle karşılaştırılıyor' : ''}',
                          style: SipText.metin(
                            12.5,
                            w: 600,
                          ).copyWith(color: t.muted),
                        ),
                      ),
                    ),
                  ];
                  final List<Widget> govde;
                  if (snap.hasError) {
                    govde = const [
                      SliverToBoxAdapter(
                        child: SipBosDurum(
                          ikon: 'ChartColumn',
                          baslik: 'Rapor okunamadı',
                          aciklama: 'Sayfayı kapatıp yeniden açın',
                        ),
                      ),
                    ];
                  } else if (v == null) {
                    govde = const [
                      SliverToBoxAdapter(child: SipIskelet(adet: 3)),
                    ];
                  } else {
                    govde = RaporGovdesi.icin(
                      widget.tur,
                      veri: v,
                      bugun: widget.bugun,
                      onMusteri: widget.onMusteri,
                      onBorclular: widget.onBorclular,
                    ).slivers(context);
                  }
                  return CustomScrollView(
                    slivers: [
                      ...ust,
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          SipSpace.govde,
                          0,
                          SipSpace.govde,
                          48,
                        ),
                        sliver: SliverMainAxisGroup(slivers: _araliklar(govde)),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Gövde sliver'ları arasına 16 piksel boşluk (prototip `gap-4`).
  List<Widget> _araliklar(List<Widget> s) => [
    for (var i = 0; i < s.length; i++) ...[
      if (i > 0) const SliverToBoxAdapter(child: SizedBox(height: 16)),
      s[i],
    ],
  ];
}
