// HARİTA KART RAYI — prototip `MapPage` alt rayı (yeni arayüz dilim 3d, 2026-12-04).
//
// Açık siparişlerin kartları yatayda yan yana; kaydırınca kart yerine oturur ve ORTADAKİ kartın
// siparişi seçilir (haritada pini beyaz halkalı). Pine dokunulunca ray o karta kayar. Seçili
// olmayan kartlar soluk (%70) çizilir.
//
// NEDEN PageView DEĞİL: PageView sabit yükseklik ister, kartların boyu içeriğe göre değişir
// (düğmeli/düğmesiz, uzun adres). Satır en uzun kart kadar boylanır; yerine oturma kart
// genişliğine göre [_KartaOturan] fiziğiyle yapılır.

import 'package:flutter/material.dart';

class HaritaKartRayi extends StatefulWidget {
  const HaritaKartRayi({
    super.key,
    required this.kimlikler,
    required this.secili,
    required this.onSec,
    required this.kart,
  });

  /// Kartların sırası — haritadaki duraklarla aynı sıra.
  final List<String> kimlikler;
  final String? secili;

  /// Kaydırma kartı değiştirdi.
  final ValueChanged<String> onSec;
  final Widget Function(BuildContext context, String kimlik) kart;

  /// Kart genişliği: ekranın %86'sı (prototip `w-[86%]`), aralık 10, kenar 20.
  static const double oran = 0.86;
  static const double aralik = 10;
  static const double kenar = 20;

  @override
  State<HaritaKartRayi> createState() => _HaritaKartRayiState();
}

class _HaritaKartRayiState extends State<HaritaKartRayi> {
  final ScrollController _kaydirma = ScrollController();
  double _adim = 1;

  @override
  void didUpdateWidget(HaritaKartRayi eski) {
    super.didUpdateWidget(eski);
    final i = widget.secili == null
        ? -1
        : widget.kimlikler.indexOf(widget.secili!);
    if (widget.secili != eski.secili && i >= 0 && _kaydirma.hasClients) {
      final hedef = (i * _adim).clamp(0.0, _kaydirma.position.maxScrollExtent);
      if ((_kaydirma.offset - hedef).abs() > 1) {
        _kaydirma.animateTo(
          hedef,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _kaydirma.dispose();
    super.dispose();
  }

  bool _durdu(ScrollEndNotification _) {
    if (!_kaydirma.hasClients || widget.kimlikler.isEmpty) return false;
    final i = (_kaydirma.offset / _adim).round().clamp(
      0,
      widget.kimlikler.length - 1,
    );
    final id = widget.kimlikler[i];
    if (id != widget.secili) widget.onSec(id);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, kisit) {
        final genislik = kisit.maxWidth * HaritaKartRayi.oran;
        _adim = genislik + HaritaKartRayi.aralik;
        return NotificationListener<ScrollEndNotification>(
          onNotification: _durdu,
          child: SingleChildScrollView(
            controller: _kaydirma,
            scrollDirection: Axis.horizontal,
            physics: _KartaOturan(adim: _adim),
            padding: const EdgeInsets.symmetric(
              horizontal: HaritaKartRayi.kenar,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < widget.kimlikler.length; i++) ...[
                  if (i > 0) const SizedBox(width: HaritaKartRayi.aralik),
                  SizedBox(
                    width: genislik,
                    child: AnimatedOpacity(
                      opacity: widget.kimlikler[i] == widget.secili ? 1 : 0.7,
                      duration: const Duration(milliseconds: 200),
                      child: widget.kart(context, widget.kimlikler[i]),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Kaydırma bırakılınca en yakın kartın başına oturur (prototip `snap-x snap-mandatory`).
class _KartaOturan extends ScrollPhysics {
  const _KartaOturan({required this.adim, super.parent});

  final double adim;

  @override
  _KartaOturan applyTo(ScrollPhysics? ancestor) =>
      _KartaOturan(adim: adim, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics konum, double hiz) {
    if ((hiz <= 0 && konum.pixels <= konum.minScrollExtent) ||
        (hiz >= 0 && konum.pixels >= konum.maxScrollExtent)) {
      return super.createBallisticSimulation(konum, hiz);
    }
    var sayfa = konum.pixels / adim;
    if (hiz < -toleranceFor(konum).velocity) {
      sayfa = sayfa.floorToDouble();
    } else if (hiz > toleranceFor(konum).velocity) {
      sayfa = sayfa.ceilToDouble();
    } else {
      sayfa = sayfa.roundToDouble();
    }
    final hedef = (sayfa * adim).clamp(
      konum.minScrollExtent,
      konum.maxScrollExtent,
    );
    if ((hedef - konum.pixels).abs() < 0.5) return null;
    return ScrollSpringSimulation(
      spring,
      konum.pixels,
      hedef,
      hiz,
      tolerance: toleranceFor(konum),
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}
