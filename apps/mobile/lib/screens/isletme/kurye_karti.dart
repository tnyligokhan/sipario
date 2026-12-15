// KURYE KARTI — Kuryeler listesindeki tek kurye (prototip `CouriersPage` kartı, dilim 8).
//
// Ad, "Özel yetki" rozeti, telefon ve son görülme, durum çipi (Sahada · Boşta · Pasif) ve üç
// kutu: Teslim, Kuryede nakit, Devir. Veri okumaz: [KuryeOzeti]ni çizer, dokunuşu bildirir.
//
// "ÖZEL YETKİ" ROZETİ EZMEDEN okunur, etkin yetkiden değil: soru "bu kurye bayi varsayılanından
// ayrık mı?". Varsayılanla aynı değere ELLE ayarlanmış kurye de ayrıktır (varsayılan değişince
// onunla birlikte kaymaz) ve patron bunu listeye bakarak görmelidir.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../repo/team.dart';
import '../orders/harita_kurye_katmani.dart' show kuryeSonGorulme;
import 'kurye_kisisel_yetkiler.dart' show kuryeOzelYetkiRozeti;
import 'kurye_ozeti.dart';

class KuryeKarti extends StatelessWidget {
  const KuryeKarti({super.key, required this.ozet, required this.onTap, this.sonGorulmeIso});

  final KuryeOzeti ozet;
  final VoidCallback onTap;

  /// Son canlı konum bildiriminin sunucu damgası; bilinmiyorsa null.
  final String? sonGorulmeIso;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final k = ozet.kurye;
    final tel = (k.phone ?? '').trim();
    final ozelYetki = !kuryeEzmeleriOku(k).hepsiDevralindi;
    final gorulme = sonGorulmeIso == null ? '' : kuryeSonGorulme(sonGorulmeIso!);

    return Opacity(
      opacity: ozet.aktif ? 1 : 0.6,
      child: SipDokun(
        onTap: onTap,
        zemin: t.surface,
        basiliZemin: t.surface2,
        radius: SipRadius.br3,
        golge: t.koyu ? null : SipGolge.soft,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              k.name,
                              style: SipText.metin(17, w: 800).copyWith(color: t.ink),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (ozelYetki) ...[
                            const SizedBox(width: 8),
                            KuryeRozeti(metin: kuryeOzelYetkiRozeti, zemin: t.butter, renk: t.butterInk),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(text: tel.isEmpty ? 'Telefon yok' : sipTelefon(tel)),
                          if (gorulme.isNotEmpty) TextSpan(text: ', son görülme $gorulme'),
                        ]),
                        style: SipText.metin(12.5, w: 500).copyWith(color: t.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                KuryeDurumCipi(ozet: ozet),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _Kutu(etiket: 'Teslim', deger: '${ozet.teslim}'),
                const SizedBox(width: 8),
                _Kutu(etiket: 'Kuryede nakit', deger: sipTutar(ozet.kalanKurus)),
                const SizedBox(width: 8),
                _Kutu(etiket: 'Devir', deger: ozet.devir),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Durum çipi: Sahada (koyu), Boşta (yeşil), Pasif (soluk). [koyuZemin] hero kart üstü içindir.
class KuryeDurumCipi extends StatelessWidget {
  const KuryeDurumCipi({super.key, required this.ozet, this.koyuZemin = false});

  final KuryeOzeti ozet;
  final bool koyuZemin;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final (zemin, renk) = !ozet.aktif
        ? (koyuZemin ? SipTokens.onHeroFill2 : t.surface2, koyuZemin ? SipTokens.onHeroMid : t.muted)
        : ozet.sahada
            ? (koyuZemin ? t.butter : t.hero, koyuZemin ? t.butterInk : SipTokens.onHero)
            : (koyuZemin ? SipTokens.onHeroFill2 : t.okSoft, koyuZemin ? SipTokens.onHero : t.ok);
    return KuryeRozeti(metin: ozet.durum, zemin: zemin, renk: renk, buyuk: true);
  }
}

/// Hap biçimli küçük rozet.
class KuryeRozeti extends StatelessWidget {
  const KuryeRozeti({
    super.key,
    required this.metin,
    required this.zemin,
    required this.renk,
    this.buyuk = false,
  });

  final String metin;
  final Color zemin;
  final Color renk;
  final bool buyuk;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: buyuk ? 28 : 20,
      padding: EdgeInsets.symmetric(horizontal: buyuk ? 10 : 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: zemin, borderRadius: SipRadius.brHap),
      child: Text(
        metin,
        style: SipText.metin(buyuk ? 11.5 : 10.5, w: 700).copyWith(color: renk),
        maxLines: 1,
      ),
    );
  }
}

class _Kutu extends StatelessWidget {
  const _Kutu({required this.etiket, required this.deger});

  final String etiket;
  final String deger;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(etiket,
                style: SipText.metin(11, w: 600).copyWith(color: t.muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 1),
            Text(deger,
                style: SipText.tutar(14.5, w: 800).copyWith(color: t.ink),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
