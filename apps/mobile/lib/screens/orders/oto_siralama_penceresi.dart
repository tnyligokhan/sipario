// OTO SIRALAMA PENCERESİ — prototip `MapPage` rota düğmesinin penceresi (dilim 3d, 2026-12-04).
//
// Üstte kalan hak ve kuralın kısa anlatımı, altında kişi başına bir satır: ad, açık sipariş
// sayısı ve "Sırala". Eski alt ortadaki "Oto Sırala" düğmesinin yerini aldı; sıralamanın
// kendisi değişmedi (`otoSiralaKos`, kişi başına bir hak).
//
// Pencere yalnız SEÇİMİ döner (sıralanacak grubun anahtarı); isteği ekran atar. Böylece kilit,
// bekleme ve toast ekranda tek yerde kalır.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'oto_siralama.dart';
import 'siparis_gruplari.dart';

/// Penceredeki bir kişi: grup anahtarı, görünen ad ve açık sipariş sayısı.
class OtoSiralamaKisisi {
  const OtoSiralamaKisisi({
    required this.anahtar,
    required this.ad,
    required this.adet,
  });

  factory OtoSiralamaKisisi.gruptan(SiparisGrubu<Object?> g) =>
      OtoSiralamaKisisi(anahtar: g.anahtar, ad: g.ad, adet: g.ogeler.length);

  final String anahtar;
  final String ad;
  final int adet;
}

/// Pencereyi açar; "Sırala"ya basılan kişinin grup anahtarını döner (vazgeçilirse null).
Future<String?> otoSiralamaPenceresiAc(
  BuildContext context, {
  required List<OtoSiralamaKisisi> kisiler,
  required int? hak,
  required bool yazilabilir,
}) => sipSheet<String>(
  context,
  baslik: 'Oto sıralama',
  govde: (ctx) =>
      _OtoSiralamaGovde(kisiler: kisiler, hak: hak, yazilabilir: yazilabilir),
);

class _OtoSiralamaGovde extends StatelessWidget {
  const _OtoSiralamaGovde({
    required this.kisiler,
    required this.hak,
    required this.yazilabilir,
  });

  final List<OtoSiralamaKisisi> kisiler;
  final int? hak;
  final bool yazilabilir;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    // Kişiye bakmayan engel (salt-okunur, hak bilinmiyor ya da bitti) kutunun başlığında yazar.
    final genelEngel = otoKilitNedeni(
      yazilabilir: yazilabilir,
      hak: hak,
      durakSayisi: 2,
    );
    final h = hak;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: t.bg, borderRadius: SipRadius.br20),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: t.surface,
                  shape: BoxShape.circle,
                ),
                child: Center(child: SipIcon('Route', boyut: 18, renk: t.ink)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      genelEngel ?? 'Bu ay ${h ?? 0} hakkınız kaldı',
                      style: SipText.metin(14.5, w: 700).copyWith(color: t.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Teslim sırası dükkândan başlayarak en kısa yola göre dizilir. '
                      'Hak ay başında yenilenir',
                      style: SipText.metin(12.5).copyWith(color: t.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final k in kisiler) ...[
          _KisiSatiri(kisi: k, acik: genelEngel == null && k.adet >= 2),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _KisiSatiri extends StatelessWidget {
  const _KisiSatiri({required this.kisi, required this.acik});

  final OtoSiralamaKisisi kisi;
  final bool acik;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final alt = kisi.adet == 0
        ? 'Açık siparişi yok'
        : '${kisi.adet} açık sipariş${kisi.adet == 1 ? ', rota için en az iki gerekir' : ''}';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: SipRadius.br20,
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kisi.ad,
                  style: SipText.metin(15, w: 700).copyWith(color: t.ink),
                ),
                Text(alt, style: SipText.metin(12.5).copyWith(color: t.muted)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            enabled: acik,
            label: '${kisi.ad} sırala',
            excludeSemantics: true,
            child: SipButon(
              etiket: 'Sırala',
              ikon: 'Route',
              tur: acik ? SipButonTuru.birincil : SipButonTuru.ikincil,
              yukseklik: SipButonBoy.kucuk,
              genisle: false,
              onTap: acik
                  ? () => Navigator.of(context).pop(kisi.anahtar)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
