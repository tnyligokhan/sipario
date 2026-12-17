// Çağrı kartının BİLGİ KUTUSU — prototip `CallScreen`. Veri `cagri_ayrinti.dart`.
//
// Sipariş kutusu tektir: açık sipariş varsa tereyağı kutu (ne, ne kadar, ne zamandır, kimde,
// "Kuryeyi ara"); yoksa her zamanki sipariş tek satırda, kâğıt zemin kutuda. İkisi birlikte
// çizilmez (açık sipariş varken "Aynısını gönder" de çizilmez). Müşterinin favori ürünü varsa
// altında ayrıca "Favori ürünleri" kutusu durur (kullanıcı isteği 2026-12-17).

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'cagri_ayrinti.dart';

/// "Açık siparişi var" — prototip `rounded-[22px] bg-butter p-3.5 flex flex-col gap-2`.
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: t.butter, borderRadius: BorderRadius.circular(SipRadius.r3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Açık siparişi var',
                    style: SipText.metin(12.5, w: 700).copyWith(color: ink)),
              ),
              Text(
                [if (s.kod != null) '#${s.kod}', s.yas].join(' · '),
                style: SipText.tutar(12.5, w: 700).copyWith(color: ink.withValues(alpha: .6)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  s.ozet.isEmpty ? 'Sipariş' : s.ozet,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(15, w: 800).copyWith(color: ink),
                ),
              ),
              const SizedBox(width: 12),
              Text(sipPara(s.tutarKurus), style: SipText.tutar(15, w: 800).copyWith(color: ink)),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: Row(
              children: [
                SipIcon(s.kuryede ? 'Moped' : 'Hourglass', boyut: 15, renk: ink),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    kimde,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(13, w: 600).copyWith(color: ink),
                  ),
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
                          SipIcon(SipIcons.phone, boyut: 14, renk: SipTokens.onHero),
                          const SizedBox(width: 6),
                          Text('Kuryeyi ara',
                              style: SipText.metin(12.5, w: 700).copyWith(color: SipTokens.onHero)),
                        ],
                      ),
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

/// "Her zamanki siparişi" — son teslim edilen siparişin kalemleri tek satırda ("2 × Damacana,
/// 1 × Tüp") ve güncel (müşteriye özel dahil) toplamı. Prototip `rounded-[22px] bg-paper`.
class CagriHerZamankiKutusu extends StatelessWidget {
  const CagriHerZamankiKutusu({super.key, required this.ayrinti});

  final CagriAyrinti ayrinti;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final kalemler = [for (final k in ayrinti.herZamanki) '${k.adet} × ${k.ad}'].join(', ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(SipRadius.r3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Her zamanki siparişi', style: SipText.metin(12, w: 600).copyWith(color: t.muted)),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  kalemler,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(14.5, w: 700).copyWith(color: t.ink),
                ),
              ),
              const SizedBox(width: 12),
              Text(sipPara(ayrinti.herZamankiToplamKurus),
                  style: SipText.tutar(14.5, w: 800).copyWith(color: t.ink)),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Favori ürünleri" — müşteri kartında işaretlenen ürünler, bayinin sırasıyla, en çok iki
/// satır. Prototip `rounded-[22px] bg-paper` + yıldız.
class CagriFavoriKutusu extends StatelessWidget {
  const CagriFavoriKutusu({super.key, required this.favoriler});

  final List<String> favoriler;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(SipRadius.r3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SipIcon('Star', boyut: 13, renk: t.muted),
              const SizedBox(width: 6),
              Text('Favori ürünleri', style: SipText.metin(12, w: 600).copyWith(color: t.muted)),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            favoriler.join(', '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: SipText.metin(14.5, w: 700, h: 1.35).copyWith(color: t.ink),
          ),
        ],
      ),
    );
  }
}
