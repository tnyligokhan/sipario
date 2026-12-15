// KURYENİN SİYAH "SIRADAKİ" KARTI — prototip `CourierHome` içindeki ilk teslimat.
//
// Kart ekranın durumunu okumaz; eylemler ana dosyadan geri çağrım olarak gelir.

part of 'kurye_ana_ekrani.dart';

/// Siyah "Sıradaki" kartı.
class _Siradaki extends StatelessWidget {
  const _Siradaki({
    required this.s,
    required this.onAc,
    required this.onHarita,
    required this.onYol,
    required this.onAra,
    required this.onTeslim,
  });

  final KuryeTeslimati s;
  final VoidCallback onAc;
  final VoidCallback onHarita;
  final VoidCallback onYol;
  final VoidCallback onAra;
  final VoidCallback onTeslim;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final adres = s.adres;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BolumBasi(baslik: 'Sıradaki', dugme: 'Haritada gör', ikon: 'Map', onTap: onHarita),
        const SizedBox(height: 8),
        RehberHedef(
          id: 'kurye.siradaki',
          child: Container(
            padding: const EdgeInsets.all(SipSpace.govde),
            decoration: BoxDecoration(color: t.hero, borderRadius: SipRadius.br4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.kod ?? '',
                        style: SipText.tutar(12.5, w: 700).copyWith(color: SipTokens.onHeroMid),
                      ),
                    ),
                    ValueListenableBuilder<DateTime>(
                      valueListenable: SureTikleyici.ornek,
                      builder: (context, simdi, _) {
                        final gec = siparisGecikti(s.occurredAt, simdi);
                        return Container(
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: gec ? t.danger : SipTokens.onHeroFill2,
                            borderRadius: SipRadius.brHap,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SipIcon('Timer', boyut: 13, kalinlik: 2.4, renk: SipTokens.onHero),
                              const SizedBox(width: 4),
                              Text(
                                gecenSure(s.occurredAt, simdi: simdi),
                                style: SipText.tutar(12, w: 700).copyWith(color: SipTokens.onHero),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Semantics(
                  button: true,
                  label: '${s.musteriAd} siparişini aç',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onAc,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.musteriAd,
                          style: SipText.metin(24, w: 800, h: 1.15)
                              .copyWith(color: SipTokens.onHero, letterSpacing: 24 * -0.03),
                        ),
                        if (adres != null) ...[
                          const SizedBox(height: 6),
                          Text.rich(
                            TextSpan(children: [
                              TextSpan(text: adres.metin),
                              if ((adres.bolge ?? '').trim().isNotEmpty)
                                TextSpan(
                                  text: ', ${adres.bolge!.trim()}',
                                  style: const TextStyle(color: SipTokens.onHeroMid),
                                ),
                            ]),
                            style: SipText.metin(16, w: 700, h: 1.3).copyWith(color: SipTokens.onHero),
                          ),
                        ],
                        if (s.not != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: SipIcon('StickyNote', boyut: 15, renk: t.butter),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  s.not!,
                                  style: SipText.metin(13.5, w: 600).copyWith(color: t.butter),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border.symmetric(
                      horizontal: BorderSide(color: SipTokens.onHeroLine),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          s.kalemler,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SipText.metin(14.5, w: 600).copyWith(color: SipTokens.onHeroStrong),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        sipPara(s.tutarKurus),
                        style: SipText.tutar(22, w: 800).copyWith(color: SipTokens.onHero),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (s.iptalIstendi)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      color: SipTokens.onHeroFill,
                      borderRadius: SipRadius.br18,
                    ),
                    child: Row(
                      children: [
                        SipIcon('Hourglass', boyut: 16, renk: t.butter),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'İptal isteği gönderildi, patron onayı bekleniyor',
                            style: SipText.metin(13.5, w: 600).copyWith(color: SipTokens.onHero),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: SipButon(
                          etiket: 'Yol tarifi',
                          ikon: 'Navigation',
                          tur: SipButonTuru.butter,
                          onTap: onYol,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SipButon(
                          etiket: 'Ara',
                          ikon: 'Phone',
                          tur: SipButonTuru.cam,
                          onTap: onAra,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                // İptal istense de teslim edilebilir (ENVANTER D.23): müşteri vazgeçmekten vazgeçmiş
                // olabilir, karar patronundur ve kurye o arada kapıdadır.
                SipButon(
                  etiket: 'Teslim et',
                  ikon: 'Check',
                  tur: SipButonTuru.beyaz,
                  yukseklik: SipButonBoy.buyuk,
                  onTap: onTeslim,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

