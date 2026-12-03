// YENİ SİPARİŞ KATALOĞUNUN SATIRLARI — ürün satırı, adet düğmeleri, "genelde bunları alıyor".

part of 'pos_catalog.dart';

/// Prototip `ProductRow`: ikon kutusu, ad, fiyat (özel fiyatta liste fiyatı üstü çizili); sağda
/// "+" ya da sepetteyse eksi / adet / artı.
class UrunSatiri extends StatelessWidget {
  const UrunSatiri({
    super.key,
    required this.urun,
    required this.fiyatKurus,
    required this.adet,
    required this.onEkle,
    required this.onAzalt,
    required this.onAdetYaz,
  });

  final Product urun;
  final int fiyatKurus;
  final int adet;
  final VoidCallback onEkle;
  final VoidCallback onAzalt;
  final VoidCallback onAdetYaz;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final ozel = fiyatKurus != urun.unitPriceKurus;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
      decoration: BoxDecoration(
        color: adet > 0 ? t.butter.withValues(alpha: 0.3) : null,
        borderRadius: const BorderRadius.all(Radius.circular(22)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SipDokun(
              onTap: onEkle,
              radius: SipRadius.br18,
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.ton, borderRadius: SipRadius.br18),
                    child: SipIcon('Package', boyut: 19, renk: t.ink),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          urun.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SipText.metin(14.5, w: 700).copyWith(color: t.ink),
                        ),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: sipPara(fiyatKurus),
                                style: TextStyle(color: ozel ? t.ink : t.muted),
                              ),
                              if (ozel) ...[
                                const TextSpan(text: ' '),
                                TextSpan(
                                  text: sipPara(urun.unitPriceKurus),
                                  style: TextStyle(
                                    color: t.faint,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          style: SipText.tutar(12.5, w: 600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (adet > 0)
            AdetDugmeleri(
              adet: adet,
              ad: urun.name,
              onAzalt: onAzalt,
              onArtir: onEkle,
              onAdet: onAdetYaz,
            )
          else
            SipIkonButon(
              ikon: SipIcons.plus,
              cap: 42,
              tur: SipYuvarlakTur.hayalet,
              etiket: '${urun.name} ekle',
              onTap: onEkle,
            ),
        ],
      ),
    );
  }
}

/// Prototip `Stepper`: eksi (1'de çöp kutusu) · adet (dokununca tuş takımı) · tereyağı artı.
class AdetDugmeleri extends StatelessWidget {
  const AdetDugmeleri({
    super.key,
    required this.adet,
    required this.ad,
    required this.onAzalt,
    required this.onArtir,
    required this.onAdet,
    this.acik = false,
  });

  final int adet;
  final String ad;
  final VoidCallback onAzalt;
  final VoidCallback onArtir;
  final VoidCallback onAdet;

  /// Açık zeminli hâli (kontrol penceresinde).
  final bool acik;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final yazi = acik ? t.ink : Colors.white;
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: acik ? t.bg : t.hero, borderRadius: SipRadius.brHap),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SipIkonButon(
            ikon: adet == 1 ? 'Trash2' : 'Minus',
            cap: 36,
            ikonBoyut: 15,
            tur: acik ? SipYuvarlakTur.beyaz : SipYuvarlakTur.cam,
            etiket: '$ad azalt',
            onTap: onAzalt,
          ),
          Semantics(
            button: true,
            container: true,
            label: '$ad adedini yaz',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAdet,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 36),
                child: Center(
                  child: Text('$adet', style: SipText.tutar(15, w: 800).copyWith(color: yazi)),
                ),
              ),
            ),
          ),
          SipIkonButon(
            ikon: SipIcons.plus,
            cap: 36,
            ikonBoyut: 15,
            tur: SipYuvarlakTur.butter,
            etiket: '$ad ekle',
            onTap: onArtir,
          ),
        ],
      ),
    );
  }
}

/// "{ad} genelde bunları alıyor": siyah "Son siparişi ekle" hapı + yatay favori kutuları.
class _GeneldeAlir extends StatelessWidget {
  const _GeneldeAlir({
    required this.baslik,
    required this.son,
    required this.favoriler,
    required this.fiyatlar,
    required this.adet,
    required this.onSonSiparis,
    required this.onEkle,
  });

  final String baslik;
  final List<OrderLine> son;
  final List<Product> favoriler;
  final MusteriFiyatlari fiyatlar;
  final int Function(String) adet;
  final VoidCallback onSonSiparis;
  final ValueChanged<Product> onEkle;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(baslik, style: SipText.metin(16, w: 800).copyWith(color: t.ink)),
        ),
        const SizedBox(height: 12),
        if (son.isNotEmpty) ...[
          Semantics(
            button: true,
            container: true,
            label: 'Son siparişi ekle',
            excludeSemantics: true,
            child: SipDokun(
              onTap: onSonSiparis,
              zemin: t.hero,
              radius: SipRadius.brHap,
              olcekle: true,
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.butter, shape: BoxShape.circle),
                    child: SipIcon('Repeat', boyut: 18, kalinlik: 2.4, renk: t.butterInk),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Son siparişi ekle',
                          style: SipText.metin(14, w: 700).copyWith(color: Colors.white),
                        ),
                        Text(
                          son.map((l) => '${l.qty} × ${l.productName}').join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SipText.metin(
                            12,
                          ).copyWith(color: Colors.white.withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                  ),
                  SipIcon(SipIcons.plus, boyut: 18, kalinlik: 2.4, renk: Colors.white),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (favoriler.isNotEmpty)
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: favoriler.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final u = favoriler[i];
                final n = adet(u.id);
                return Semantics(
                  button: true,
                  container: true,
                  label: '${u.name} ekle',
                  excludeSemantics: true,
                  child: SipDokun(
                    onTap: () => onEkle(u),
                    zemin: n > 0 ? t.hero : t.surface,
                    radius: const BorderRadius.all(Radius.circular(22)),
                    golge: n > 0 || t.koyu ? null : SipGolge.soft,
                    olcekle: true,
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: 94,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: n > 0 ? Colors.white.withValues(alpha: 0.12) : t.ton,
                                  shape: BoxShape.circle,
                                ),
                                child: SipIcon(
                                  'Package',
                                  boyut: 15,
                                  renk: n > 0 ? Colors.white : t.ink,
                                ),
                              ),
                              const Spacer(),
                              if (n > 0)
                                Container(
                                  constraints: const BoxConstraints(minWidth: 28),
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: t.butter,
                                    borderRadius: SipRadius.brHap,
                                  ),
                                  child: Text(
                                    '$n',
                                    style: SipText.tutar(13, w: 800).copyWith(color: t.butterInk),
                                  ),
                                )
                              else
                                SipIcon(SipIcons.plus, boyut: 16, renk: t.faint),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            u.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SipText.metin(
                              13,
                              w: 700,
                            ).copyWith(color: n > 0 ? Colors.white : t.ink),
                          ),
                          Text(
                            sipPara(fiyatlar.birimFiyat(u.id, u.unitPriceKurus)),
                            style: SipText.tutar(12, w: 600).copyWith(
                              color: n > 0 ? Colors.white.withValues(alpha: 0.6) : t.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
