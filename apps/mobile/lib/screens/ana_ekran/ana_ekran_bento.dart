// BUGÜN EKRANI — dört kutu, gider şeridi ve kuryeler kartı (prototip `HomeScreen`).
//
// Parçalar yalnız kendilerine verilen değeri çizer; akışlar `ana_ekran.dart`ta.

part of 'ana_ekran.dart';

/// Bento: solda siyah "Açık sipariş" (üç satır yüksek), sağda Kasadaki nakit · Bugünkü ciro · Alacak.
class _Bento extends StatelessWidget {
  const _Bento({
    required this.o,
    required this.atamaVar,
    required this.kasaGoster,
    required this.borclulariGoster,
    required this.onSiparisler,
    required this.onKasa,
    required this.onBorclular,
  });

  final BugunOzeti o;
  final bool atamaVar;
  final bool kasaGoster;
  final bool borclulariGoster;
  final VoidCallback onSiparisler;
  final VoidCallback onKasa;
  final VoidCallback onBorclular;

  static const double _kutu = 100;
  static const double _ara = 10;

  @override
  Widget build(BuildContext context) {
    final sag = <Widget>[
      if (kasaGoster)
        RehberHedef(
          id: 'ana.kasa',
          child: SipBento(
            ikon: 'Wallet',
            etiket: 'Kasadaki nakit',
            deger: sipPara(o.kasaNakitKurus),
            alt: o.kuryelerdeKurus > 0
                ? '${sipPara(o.kuryelerdeKurus)} kuryelerde'
                : 'Hepsi kasada',
            yukseklik: double.infinity,
            onTap: onKasa,
          ),
        ),
      RehberHedef(
        id: 'ana.ciro',
        child: SipBento(
          ikon: 'TrendingUp',
          etiket: 'Bugünkü ciro',
          deger: sipPara(o.ciroKurus),
          alt: o.teslimSayisi == 0
              ? 'Henüz teslim yok'
              : [
                  '${o.teslimSayisi} teslim',
                  if (o.dunCiroKurus != null) 'dün ${sipPara(o.dunCiroKurus!)}',
                ].join(' · '),
          yukseklik: double.infinity,
          onTap: onKasa,
        ),
      ),
      if (borclulariGoster)
        RehberHedef(
          id: 'ana.borclular',
          child: SipBento(
            ikon: 'NotebookPen',
            etiket: 'Alacak',
            deger: sipPara(o.alacakKurus),
            alt: o.bugunAlinanKurus > 0
                ? 'bugün ${sipPara(o.bugunAlinanKurus)} alındı'
                : (o.borcluSayisi > 0 ? '${o.borcluSayisi} müşteride' : 'Borçlu yok'),
            yukseklik: double.infinity,
            onTap: onBorclular,
          ),
        ),
    ];
    // Prototip ızgarası daima üç satırdır (auto-rows 100); rolün göremediği kutu çıkınca kalanlar
    // boşluğu paylaşır, siyah kutu küçülmez.
    return SizedBox(
      height: 3 * _kutu + 2 * _ara,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: RehberHedef(
              id: 'ana.acikSiparis',
              child: _AcikSiparisKutusu(o: o, atamaVar: atamaVar, onTap: onSiparisler),
            ),
          ),
          const SizedBox(width: _ara),
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < sag.length; i++) ...[
                  if (i > 0) const SizedBox(height: _ara),
                  Expanded(child: sag[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Siyah "Açık sipariş" kutusu: sayı, tutar, en uzun bekleyen, gecikmede ve kuryesiz noktaları.
class _AcikSiparisKutusu extends StatelessWidget {
  const _AcikSiparisKutusu({required this.o, required this.atamaVar, required this.onTap});

  final BugunOzeti o;
  final bool atamaVar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ValueListenableBuilder<DateTime>(
      valueListenable: SureTikleyici.ornek,
      builder: (context, simdi, _) {
        final gec = o.gecikmede(simdi);
        final kuryesiz = atamaVar ? o.kuryesiz : 0;
        final eski = o.enUzunBekleyen;
        Widget nokta(Color c, String metin) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(metin, style: SipText.metin(12, w: 700).copyWith(color: SipTokens.onHero)),
            ],
          ),
        );
        return SipBento(
          koyu: true,
          ikon: 'ClipboardList',
          etiket: 'Açık sipariş',
          onTap: onTap,
          yukseklik: double.infinity,
          govde: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                '${o.acik.length}',
                style: SipText.tutar(
                  44,
                  w: 800,
                ).copyWith(color: SipTokens.onHero, height: 1, letterSpacing: 44 * -0.04),
              ),
              const SizedBox(height: 4),
              Text(
                sipPara(o.acikToplamKurus),
                style: SipText.tutar(13, w: 700).copyWith(color: SipTokens.onHeroMid),
              ),
              if (eski != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0x14FFFFFF),
                    borderRadius: SipRadius.br14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'En uzun bekleyen',
                        style: SipText.metin(10.5, w: 700).copyWith(color: SipTokens.onHeroSoft),
                      ),
                      Text(
                        eski.musteriAd,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(12.5, w: 700).copyWith(color: SipTokens.onHero),
                      ),
                      Text(
                        _gecenSure(simdi.difference(eski.occurredAt)),
                        style: SipText.tutar(
                          11.5,
                          w: 700,
                        ).copyWith(color: eski.gecikmis(simdi) ? t.danger : SipTokens.onHeroMid),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              if (gec > 0) nokta(t.danger, '$gec gecikmede'),
              if (kuryesiz > 0) nokta(t.butter, '$kuryesiz kuryesiz'),
              if (gec == 0 && kuryesiz == 0)
                Text(
                  o.acik.isEmpty ? 'Bekleyen yok' : 'Hepsi yolunda',
                  style: SipText.metin(12, w: 600).copyWith(color: SipTokens.onHeroMid),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// "24 dk" / "1 sa 12 dk" (prototip `elapsed`).
String _gecenSure(Duration d) {
  final dk = d.inMinutes < 0 ? 0 : d.inMinutes;
  return dk < 60 ? '$dk dk' : '${dk ~/ 60} sa ${dk % 60} dk';
}

class _GiderSeridi extends StatelessWidget {
  const _GiderSeridi({required this.o, required this.onTap});

  final BugunOzeti o;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: t.surface,
      basiliZemin: t.surface,
      radius: SipRadius.br20,
      olcekle: true,
      golge: t.koyu ? null : SipGolge.soft,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            SipIcon('ReceiptTurkishLira', boyut: 14, renk: t.muted),
            const SizedBox(width: 6),
            Text('Bugünkü gider', style: SipText.metin(12, w: 600).copyWith(color: t.muted)),
            const Spacer(),
            Text(
              o.giderSayisi > 0 ? '${o.giderSayisi} kayıt' : 'yok',
              style: SipText.metin(12, w: 600).copyWith(color: t.muted),
            ),
            const SizedBox(width: 8),
            Text(sipPara(o.giderKurus), style: SipText.tutar(15, w: 800).copyWith(color: t.ink)),
          ],
        ),
      ),
    );
  }
}

/// Kuryeler kartı: kurye başına çubuk (siyah teslim + sarı açık), "N teslim, M açık".
class _KuryelerKarti extends StatelessWidget {
  const _KuryelerKarti({required this.kuryeler, this.onTap});

  final List<BugunKurye> kuryeler;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final sahada = kuryeler.where((k) => k.acik > 0).length;
    final enCok = kuryeler.fold<int>(1, (m, k) => (k.teslim + k.acik) > m ? k.teslim + k.acik : m);
    return SipDokun(
      onTap: onTap,
      zemin: t.surface,
      basiliZemin: t.surface,
      radius: SipRadius.br24,
      olcekle: true,
      golge: t.koyu ? null : SipGolge.soft,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SipIcon('Moped', boyut: 14, renk: t.muted),
              const SizedBox(width: 6),
              Text(
                'Kuryeler · $sahada sahada',
                style: SipText.metin(12, w: 600).copyWith(color: t.muted),
              ),
            ],
          ),
          for (final k in kuryeler)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Text(
                      k.ad.split(' ').first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(12.5, w: 700).copyWith(color: t.ink),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: SipRadius.brHap,
                      child: Container(
                        height: 8,
                        color: t.surface2,
                        // stretch ŞART: çocuksuz ColoredBox gevşek yükseklikte sıfır boy alır,
                        // çubuk boş görünürdü (ilk golden'da yakalandı).
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (k.teslim > 0)
                              Expanded(
                                flex: k.teslim,
                                child: ColoredBox(color: t.ink),
                              ),
                            if (k.acik > 0)
                              Expanded(
                                flex: k.acik,
                                child: ColoredBox(color: t.butter),
                              ),
                            if (enCok - k.teslim - k.acik > 0)
                              Expanded(flex: enCok - k.teslim - k.acik, child: const SizedBox()),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${k.teslim} teslim, ${k.acik} açık',
                    style: SipText.tutar(11.5, w: 600).copyWith(color: t.muted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
