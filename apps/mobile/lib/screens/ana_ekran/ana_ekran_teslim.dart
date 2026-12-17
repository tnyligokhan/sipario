// BUGÜN EKRANI — aktif sipariş şeridi ve teslim kartı (prototip `DeliveryCard`).
//
// Parçalar yalnız kendilerine verilen değeri çizer; akışlar `ana_ekran.dart`ta.

part of 'ana_ekran.dart';

/// "Aktif siparişler" başlığı + yatay kayan kart şeridi + sayfa noktaları; boşsa boş durum kartı.
class _AktifSiparisler extends StatefulWidget {
  const _AktifSiparisler({
    required this.o,
    required this.atamaVar,
    required this.onTumu,
    required this.onSiparis,
    this.onTeslim,
    this.onKuryeyeVer,
  });

  final BugunOzeti o;
  final bool atamaVar;
  final VoidCallback onTumu;
  final ValueChanged<String> onSiparis;
  final ValueChanged<BugunSiparis>? onTeslim;
  final ValueChanged<BugunSiparis>? onKuryeyeVer;

  @override
  State<_AktifSiparisler> createState() => _AktifSiparislerState();
}

class _AktifSiparislerState extends State<_AktifSiparisler> {
  static const double _kart = 250;
  static const double _ara = 12;
  final ScrollController _kaydirma = ScrollController();
  int _sira = 0;

  @override
  void initState() {
    super.initState();
    _kaydirma.addListener(() {
      final i = (_kaydirma.offset / (_kart + _ara)).round();
      if (i != _sira) setState(() => _sira = i);
    });
  }

  @override
  void dispose() {
    _kaydirma.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final acik = widget.o.acik;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
          child: SipBolumBaslik(
            'Aktif siparişler',
            eylem: 'Tümü',
            onEylem: widget.onTumu,
            ustBosluk: 0,
            altBosluk: 14,
          ),
        ),
        if (acik.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
            child: SipKart(
              radius: BorderRadius.circular(30),
              child: SipBosDurum(
                ikon: 'PartyPopper',
                ton: t.ton,
                baslik: 'Açık sipariş yok',
                aciklama: 'Telefon çaldığında müşteri kartı kendiliğinden açılır',
              ),
            ),
          )
        else ...[
          SizedBox(
            height: 196,
            child: ListView.separated(
              controller: _kaydirma,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
              physics: const _KartFizigi(adim: _kart + _ara),
              itemCount: acik.length,
              separatorBuilder: (_, _) => const SizedBox(width: _ara),
              itemBuilder: (_, i) => _TeslimKarti(
                s: acik[i],
                koduMusteri: widget.o.siparisKoduMusteri,
                atamaVar: widget.atamaVar,
                onAc: () => widget.onSiparis(acik[i].id),
                onTeslim: widget.onTeslim == null ? null : () => widget.onTeslim!(acik[i]),
                onKuryeyeVer: widget.onKuryeyeVer == null
                    ? null
                    : () => widget.onKuryeyeVer!(acik[i]),
              ),
            ),
          ),
          if (acik.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < acik.length; i++)
                    AnimatedContainer(
                      duration: SipHareket.sure(context, SipHareket.sayfa),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _sira ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _sira ? t.ink : t.line2,
                        borderRadius: SipRadius.brHap,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// Kartları tek tek oturtan kaydırma fiziği (prototip `snap-x snap-mandatory`).
class _KartFizigi extends ScrollPhysics {
  const _KartFizigi({required this.adim, super.parent});

  final double adim;

  @override
  _KartFizigi applyTo(ScrollPhysics? ancestor) =>
      _KartFizigi(adim: adim, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    var hedef = (position.pixels / adim).round().toDouble();
    if (velocity > 300) hedef = (position.pixels / adim).floorToDouble() + 1;
    if (velocity < -300) hedef = (position.pixels / adim).ceilToDouble() - 1;
    final yer = (hedef * adim).clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((yer - position.pixels).abs() < 0.5) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      yer,
      velocity,
      tolerance: toleranceFor(position),
    );
  }
}

/// Prototip `DeliveryCard` — 250 px kart: renkli üst (gecikmiş soluk kırmızı, kuryede ton2,
/// kuryesiz ton) kod, süre, müşteri, kalemler; altta kurye ya da "Kuryeye ver", tutar ve teslim (✓).
class _TeslimKarti extends StatelessWidget {
  const _TeslimKarti({
    required this.s,
    required this.koduMusteri,
    required this.atamaVar,
    required this.onAc,
    this.onTeslim,
    this.onKuryeyeVer,
  });

  final BugunSiparis s;
  final bool koduMusteri;
  final bool atamaVar;
  final VoidCallback onAc;
  final VoidCallback? onTeslim;
  final VoidCallback? onKuryeyeVer;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ValueListenableBuilder<DateTime>(
      valueListenable: SureTikleyici.ornek,
      builder: (context, simdi, _) {
        final gec = s.gecikmis(simdi);
        final devreden = !ayniTrGunAn(s.occurredAt, simdi);
        final ust = gec ? t.dangerSoft : (s.kuryeId != null ? t.ton2 : t.ton);
        final kod = koduMusteri && s.musteriKodu != null
            ? 'Müşteri ${s.musteriKodu}'
            : (s.kod != null ? '#${s.kod}' : 'Yeni');
        return Container(
          width: 250,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(30),
            boxShadow: t.koyu ? null : SipGolge.soft,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SipDokun(
                onTap: onAc,
                zemin: ust,
                basiliZemin: ust,
                radius: SipRadius.br24,
                olcekle: true,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            kod,
                            style: SipText.tutar(
                              12,
                              w: 700,
                            ).copyWith(color: t.ink.withValues(alpha: 0.6)),
                          ),
                        ),
                        Container(
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0x99FFFFFF),
                            borderRadius: SipRadius.brHap,
                          ),
                          child: Row(
                            children: [
                              // Önceki günden kalan: süre yerine "Devreden" (2026-12-17).
                              SipIcon(devreden ? 'CalendarClock' : 'Timer',
                                  boyut: 12, kalinlik: 2.4, renk: t.ink),
                              const SizedBox(width: 4),
                              Text(
                                devreden ? 'Devreden' : _gecenSure(simdi.difference(s.occurredAt)),
                                style: SipText.tutar(11.5, w: 700).copyWith(color: t.ink),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.musteriAd,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(
                        18,
                        w: 800,
                      ).copyWith(color: t.ink, letterSpacing: 18 * -0.025),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.kalemOzeti,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(
                        13,
                        w: 500,
                      ).copyWith(color: t.ink.withValues(alpha: 0.7)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 0, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: !atamaVar
                            ? const SizedBox.shrink()
                            : s.kuryeAd != null
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SipIcon('Moped', boyut: 15, kalinlik: 2.2, renk: t.muted),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      s.kuryeAd!.split(' ').first,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SipText.metin(12.5, w: 700).copyWith(color: t.muted),
                                    ),
                                  ),
                                ],
                              )
                            : SipDokun(
                                onTap: onKuryeyeVer,
                                zemin: t.danger.withValues(alpha: 0.10),
                                basiliZemin: t.danger.withValues(alpha: 0.16),
                                radius: SipRadius.brHap,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                child: Text(
                                  'Kuryeye ver',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SipText.metin(12.5, w: 700).copyWith(color: t.danger),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      sipPara(s.tutarKurus),
                      style: SipText.tutar(15, w: 800).copyWith(color: t.ink),
                    ),
                    const SizedBox(width: 6),
                    SipIkonButon(
                      ikon: 'Check',
                      cap: 40,
                      tur: SipYuvarlakTur.murekkep,
                      etiket: '${s.kod != null ? '#${s.kod} ' : ''}teslim et',
                      onTap: onTeslim,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
