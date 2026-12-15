// KURYE TESLİMATLAR SEKMESİNİN PARÇALARI — prototip `CourierHome` kutuları ve satırları.
//
// Buradaki widget'lar ekranın DURUMUNU okumaz: kendilerine verilen değeri çizerler. Akış ve
// geri çağrımlar ana dosyada (`kurye_ana_ekrani.dart`).

part of 'kurye_ana_ekrani.dart';

const Map<String, String> _odemeIkonu = {
  'nakit': 'Banknote',
  'kart': 'CreditCard',
  'havale': 'Landmark',
  'veresiye': 'NotebookPen',
};

/// "Teslim edilecek" ve tereyağı "Üstümdeki nakit" kutuları.
class _Kutular extends StatelessWidget {
  const _Kutular({required this.g, required this.onKasam});

  final KuryeGunu g;
  final VoidCallback onKasam;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    Widget kutu({
      required String ust,
      required String rakam,
      required String alt,
      required Color zemin,
      required Color soluk,
      VoidCallback? onTap,
    }) =>
        SipDokun(
          onTap: onTap,
          zemin: zemin,
          radius: SipRadius.br24,
          golge: zemin == t.surface && !t.koyu ? SipGolge.soft : null,
          padding: const EdgeInsets.all(SipSpace.x3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ust, style: SipText.metin(12.5, w: 600).copyWith(color: soluk)),
              const SizedBox(height: 4),
              Text(
                rakam,
                style: SipText.tutar(26, w: 800).copyWith(color: t.ink, letterSpacing: 26 * -0.03),
                maxLines: 1,
              ),
              Text(alt, style: SipText.metin(12.5, w: 600).copyWith(color: soluk), maxLines: 1),
            ],
          ),
        );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: kutu(
              ust: 'Teslim edilecek',
              rakam: '${g.acik.length}',
              alt: '${sipPara(g.tahsilKurus)} tutarında',
              zemin: t.surface,
              soluk: t.muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RehberHedef(
              id: 'kurye.nakit',
              child: kutu(
                ust: 'Üstümdeki nakit',
                rakam: sipPara(g.nakitKurus),
                alt: g.devredildi ? 'Kasaya devredildi' : 'Gün sonunda devret',
                zemin: t.butter,
                soluk: t.butterInk.withValues(alpha: 0.6),
                onTap: onKasam,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Elinde teslimat olmayan kurye.
class _BosTeslimat extends StatelessWidget {
  const _BosTeslimat();

  @override
  Widget build(BuildContext context) => const SipKart(
        radius: SipRadius.br4,
        child: SipBosDurum(
          ikon: 'PartyPopper',
          baslik: 'Şu an teslimatın yok',
          aciklama: 'Sana sipariş verildiğinde telefonun bildirim alır',
        ),
      );
}

/// Bölüm başlığı ve sağındaki küçük metin düğmesi ("Haritada gör", "Sırayı düzenle").
class _BolumBasi extends StatelessWidget {
  const _BolumBasi({required this.baslik, this.dugme, this.ikon, this.onTap});

  final String baslik;
  final String? dugme;
  final String? ikon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(baslik, style: SipText.metin(13, w: 700).copyWith(color: t.muted)),
          ),
          if (dugme != null)
            SipDokun(
              onTap: onTap,
              radius: SipRadius.brHap,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ikon != null) ...[
                    SipIcon(ikon!, boyut: 14, renk: t.muted),
                    const SizedBox(width: 4),
                  ],
                  Text(dugme!, style: SipText.metin(12.5, w: 700).copyWith(color: t.muted)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Liste satırlarını tek bir kartın dilimleri gibi çizer: ilk ve son dilim köşeyi yuvarlar,
/// aralarda ince çizgi. Liste tembel kurulur (`SliverList.builder`), kart yine tek parça görünür.
class _KartDilimi extends StatelessWidget {
  const _KartDilimi({required this.ilk, required this.son, required this.child});

  final bool ilk;
  final bool son;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    const r = Radius.circular(SipRadius.r24);
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.vertical(top: ilk ? r : Radius.zero, bottom: son ? r : Radius.zero),
        border: son ? null : Border(bottom: BorderSide(color: t.line)),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// "Sonra" listesinin numaralı satırı.
class _SonraSatiri extends StatelessWidget {
  const _SonraSatiri({required this.sira, required this.s, required this.onTap});

  final int sira;
  final KuryeTeslimati s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final adres = s.adres;
    return SipDokun(
      onTap: onTap,
      radius: BorderRadius.zero,
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.x3, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle),
            child: Text('$sira', style: SipText.tutar(13, w: 800).copyWith(color: t.ink)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        s.musteriAd,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(15, w: 700).copyWith(color: t.ink),
                      ),
                    ),
                    if (s.iptalIstendi) ...[
                      const SizedBox(width: 8),
                      Text('İptal istendi', style: SipText.metin(11.5, w: 700).copyWith(color: t.danger)),
                    ],
                  ],
                ),
                if (adres != null)
                  Text(
                    (adres.bolge ?? '').trim().isEmpty
                        ? adres.metin
                        : '${adres.metin}, ${adres.bolge!.trim()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(12.5).copyWith(color: t.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ValueListenableBuilder<DateTime>(
            valueListenable: SureTikleyici.ornek,
            builder: (context, simdi, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(sipPara(s.tutarKurus), style: SipText.tutar(14.5, w: 800).copyWith(color: t.ink)),
                Text(
                  gecenSure(s.occurredAt, simdi: simdi),
                  style: SipText.tutar(11.5, w: 600).copyWith(
                    color: siparisGecikti(s.occurredAt, simdi) ? t.danger : t.faint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Katlanır "Bugün teslim ettiklerin · N" başlığı.
class _TeslimlerBasi extends StatelessWidget {
  const _TeslimlerBasi({required this.g, required this.acik, required this.onTap});

  final KuryeGunu g;
  final bool acik;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      button: true,
      expanded: acik,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 0, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Bugün teslim ettiklerin · ${g.teslimler.length}',
                  style: SipText.metin(13, w: 700).copyWith(color: t.muted),
                ),
              ),
              Text(
                sipPara(g.teslimToplamKurus),
                style: SipText.tutar(13, w: 700).copyWith(color: t.ink),
              ),
              const SizedBox(width: 8),
              SipIcon(acik ? 'ChevronUp' : 'ChevronDown', boyut: 16, renk: t.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bugün teslim edilmiş bir siparişin satırı.
class _TeslimSatiri extends StatelessWidget {
  const _TeslimSatiri({required this.t});

  final TeslimSatiri t;

  @override
  Widget build(BuildContext context) {
    final r = context.sip;
    final kod = t.code == null ? '' : '#${t.code} · ';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.x3, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.musteriAd,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(14.5, w: 700).copyWith(color: r.ink),
                ),
                Text(
                  '$kod${saatBicimi(t.occurredAt)}',
                  style: SipText.tutar(12, w: 400).copyWith(color: r.muted),
                ),
              ],
            ),
          ),
          SipIcon(_odemeIkonu[t.odemeTuru] ?? 'Banknote', boyut: 14, renk: r.muted),
          const SizedBox(width: 4),
          Text(
            odemeTipiEtiketi(t.odemeTuru),
            style: SipText.metin(12.5, w: 700).copyWith(color: r.muted),
          ),
          SizedBox(
            width: 78,
            child: Text(
              sipPara(t.kurus),
              textAlign: TextAlign.right,
              style: SipText.tutar(14, w: 800).copyWith(color: r.ink),
            ),
          ),
        ],
      ),
    );
  }
}
