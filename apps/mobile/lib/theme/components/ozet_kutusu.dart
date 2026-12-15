// ÖZET KUTUSU — sayfa başındaki üçlü sayı şeridinin tek kutusu (prototip: Kuryeler ve Çağrı
// geçmişi sayfalarının üst şeridi). Etiket, büyük değer, altında kısa açıklama.

import 'package:flutter/material.dart';

import '../tokens.dart';
import '../typography.dart';

/// Kutunun zemini: [koyu] şeridin ilk kutusu, [uyari] dikkat isteyen sayı (cevapsız arama).
enum OzetKutuTuru { normal, koyu, uyari }

/// Üçlü şeritte bir kutu. Kendisi [Expanded] döner, doğrudan bir [Row] içine konur.
class SipOzetKutusu extends StatelessWidget {
  const SipOzetKutusu({
    super.key,
    required this.etiket,
    required this.deger,
    required this.alt,
    this.tur = OzetKutuTuru.normal,
  });

  final String etiket;
  final String deger;
  final String alt;
  final OzetKutuTuru tur;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final koyu = tur == OzetKutuTuru.koyu;
    final uyari = tur == OzetKutuTuru.uyari;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: koyu ? t.hero : (uyari ? t.dangerSoft : t.surface),
          borderRadius: BorderRadius.circular(20),
          boxShadow: koyu || uyari || t.koyu ? null : SipGolge.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiket,
                style: SipText.metin(11.5, w: 600)
                    .copyWith(color: koyu ? SipTokens.onHeroMid : t.muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(deger,
                  style: SipText.tutar(19, w: 800).copyWith(
                      color: koyu ? SipTokens.onHero : (uyari ? t.danger : t.ink))),
            ),
            Text(alt,
                style: SipText.metin(11, w: 600).copyWith(color: koyu ? t.butter : t.faint),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
