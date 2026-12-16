// Çağrı ekranının ZENGİN BÖLÜMLERİ — prototip `CallScreen`. Veri `cagri_ayrinti.dart`.
//
// Açık sipariş tereyağı kutuda (ne, ne kadar, ne zamandır, kimde, "Kuryeyi ara"); her zamanki
// siparişi ve hesap hareketleri %7 beyaz kutuda. Her bölüm yalnız verisi varsa çizilir.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'cagri_ayrinti.dart';
import 'cagri_karti_baslik.dart';
import 'cagri_karti_govde.dart';

/// "Açık siparişi var" — prototip `rounded-[22px] bg-butter text-ink p-4`.
class CagriAcikSiparisKutusu extends StatelessWidget {
  const CagriAcikSiparisKutusu({super.key, required this.siparis, this.onKuryeAra});

  final CagriAcikSiparis siparis;
  final VoidCallback? onKuryeAra;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final s = siparis;
    final ink = t.butterInk;
    final kimde = s.sizde
        ? 'Sizde'
        : s.kuryeAdi != null
            ? '${s.kuryeAdi} götürüyor'
            : 'Henüz kuryeye verilmedi';
    return CagriKutu(
      zemin: t.butter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  trBuyuk('Açık siparişi var'),
                  style: SipText.metin(11.5, w: 800)
                      .copyWith(color: ink.withValues(alpha: .6), letterSpacing: .92),
                ),
              ),
              Text(
                [if (s.kod != null) '#${s.kod}', s.yas].join(' · '),
                style: SipText.tutar(12.5, w: 700).copyWith(color: ink),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  s.ozet.isEmpty ? 'Sipariş' : s.ozet,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(16, w: 800).copyWith(color: ink),
                ),
              ),
              const SizedBox(width: 12),
              Text(sipPara(s.tutarKurus), style: SipText.tutar(16, w: 800).copyWith(color: ink)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SipIcon(s.kuryede ? 'Moped' : 'Hourglass', boyut: 15, renk: ink),
              const SizedBox(width: 6),
              Expanded(
                child: Text(kimde, style: SipText.metin(13.5, w: 700).copyWith(color: ink)),
              ),
              if (s.kuryeAranabilir && onKuryeAra != null)
                SipDokun(
                  onTap: onKuryeAra,
                  zemin: t.hero,
                  radius: SipRadius.brHap,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: SizedBox(
                    height: 36,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SipIcon(SipIcons.phone, boyut: 14, renk: CagriRenk.yazi),
                        const SizedBox(width: 6),
                        Text('Kuryeyi ara',
                            style: SipText.metin(12.5, w: 700).copyWith(color: CagriRenk.yazi)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Her zamanki siparişi" — son teslim edilen siparişin kalemleri, güncel ve özel fiyatla.
class CagriHerZamankiKutusu extends StatelessWidget {
  const CagriHerZamankiKutusu({super.key, required this.ayrinti});

  final CagriAyrinti ayrinti;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return CagriKutu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Expanded(child: CagriEtiket('Her zamanki siparişi')),
              Text(sipPara(ayrinti.herZamankiToplamKurus),
                  style: SipText.tutar(15, w: 800).copyWith(color: CagriRenk.yazi)),
            ],
          ),
          const SizedBox(height: 8),
          for (final k in ayrinti.herZamanki)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: Text('${k.adet}×',
                        style: SipText.tutar(14.5, w: 700).copyWith(color: CagriRenk.yazi55)),
                  ),
                  Expanded(
                    child: Text(
                      k.ad,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(14.5, w: 600).copyWith(color: CagriRenk.yazi),
                    ),
                  ),
                  if (k.ozelFiyat) ...[
                    const SizedBox(width: 8),
                    Container(
                      height: 24,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: t.butter.withValues(alpha: .2),
                        borderRadius: SipRadius.brHap,
                      ),
                      child: Text('Özel fiyat',
                          style: SipText.metin(11, w: 700).copyWith(color: t.butter)),
                    ),
                  ],
                  const SizedBox(width: 10),
                  Text(sipPara(k.birimKurus),
                      style: SipText.tutar(14.5, w: 700).copyWith(color: CagriRenk.yazi80)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "Hesap hareketleri" — son üç hareket, aralarında ince ayraç.
class CagriHareketlerKutusu extends StatelessWidget {
  const CagriHareketlerKutusu({super.key, required this.ayrinti});

  final CagriAyrinti ayrinti;

  @override
  Widget build(BuildContext context) {
    return CagriKutu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const CagriEtiket('Hesap hareketleri'),
          const SizedBox(height: 8),
          for (var i = 0; i < ayrinti.hareketler.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, color: CagriRenk.hareketAyrac),
            _HareketSatiri(h: ayrinti.hareketler[i]),
          ],
        ],
      ),
    );
  }
}

class _HareketSatiri extends StatelessWidget {
  const _HareketSatiri({required this.h});

  final CagriHareket h;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(h.tarih,
                style: SipText.tutar(13.5, w: 600).copyWith(color: CagriRenk.yazi50)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              h.etiket,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.metin(13.5, w: 600).copyWith(color: CagriRenk.yazi),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${h.borc ? '+' : '−'}${sipPara(h.tutarKurus)}',
            style: SipText.tutar(13.5, w: 700).copyWith(color: h.borc ? t.danger : CagriRenk.yazi),
          ),
        ],
      ),
    );
  }
}
