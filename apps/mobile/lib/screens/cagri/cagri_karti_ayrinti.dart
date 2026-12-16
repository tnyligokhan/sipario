// Çağrı kartının ZENGİN BÖLÜMLERİ — prototip CallScreen (dilim 10). Veri `cagri_ayrinti.dart`.
//
// Sıra prototiple aynı: rozetler (kara liste, bugünkü arama), açık sipariş ve kuryesi, her
// zamanki siparişi, hesap hareketleri. Her bölüm yalnız verisi varsa çizilir.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'cagri_ayrinti.dart';

/// Kara liste ve "Bugün N kez aradı" rozetleri. İkisi de yoksa hiçbir şey çizmez.
class CagriRozetleri extends StatelessWidget {
  const CagriRozetleri({super.key, required this.ayrinti});

  final CagriAyrinti ayrinti;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final arama = ayrinti.bugunkuArama;
    if (!ayrinti.karaListede && arama < 2) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          if (ayrinti.karaListede)
            _Rozet(ikon: 'UserX', metin: 'Kara listede', zemin: t.danger, renk: t.durumInk),
          if (arama >= 2)
            _Rozet(
              ikon: 'PhoneIncoming',
              metin: 'Bugün $arama kez aradı',
              zemin: t.surface2,
              renk: t.ink,
            ),
        ],
      ),
    );
  }
}

class _Rozet extends StatelessWidget {
  const _Rozet({required this.ikon, required this.metin, required this.zemin, required this.renk});

  final String ikon;
  final String metin;
  final Color zemin;
  final Color renk;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(color: zemin, borderRadius: SipRadius.brHap),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SipIcon(ikon, boyut: 13, kalinlik: 2.3, renk: renk),
          const SizedBox(width: 6),
          Text(metin, style: SipText.metin(12.5, w: 700).copyWith(color: renk)),
        ],
      ),
    );
  }
}

/// Bölüm kutusu: küçük büyük harfli etiket + içerik.
class _Kutu extends StatelessWidget {
  const _Kutu({required this.etiket, required this.child, this.sag, this.vurgu = false});

  final String etiket;
  final Widget child;
  final Widget? sag;

  /// Açık sipariş kutusu sarı zeminde durur.
  final bool vurgu;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: vurgu ? t.butter : t.surface2,
        borderRadius: SipRadius.br3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  trBuyuk(etiket),
                  style: SipText.metin(11, w: 800).copyWith(
                    color: vurgu ? t.butterInk.withValues(alpha: .65) : t.muted,
                    letterSpacing: .9,
                  ),
                ),
              ),
              ?sag,
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

/// "Açık siparişi var" — ne, ne kadar, ne zamandır, kimde. Başka kuryedeyse "Kuryeyi ara".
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
    return _Kutu(
      etiket: 'Açık siparişi var',
      vurgu: true,
      sag: Text(
        [if (s.kod != null) '#${s.kod}', s.yas].join(' · '),
        style: SipText.tutar(12.5, w: 700).copyWith(color: ink),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  s.ozet.isEmpty ? 'Sipariş' : s.ozet,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(15.5, w: 800, h: 1.3).copyWith(color: ink),
                ),
              ),
              const SizedBox(width: 10),
              Text(sipTutar(s.tutarKurus),
                  style: SipText.tutar(15.5, w: 800).copyWith(color: ink)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SipIcon(s.kuryede ? 'Moped' : 'Hourglass', boyut: 15, renk: ink),
              const SizedBox(width: 6),
              Expanded(
                child: Text(kimde,
                    style: SipText.metin(13.5, w: 700).copyWith(color: ink)),
              ),
              if (s.kuryeAranabilir && onKuryeAra != null)
                SipDokun(
                  onTap: onKuryeAra,
                  zemin: t.ink,
                  basiliZemin: t.ink2,
                  radius: SipRadius.brHap,
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SipIcon(SipIcons.phone, boyut: 14, renk: t.bg),
                      const SizedBox(width: 6),
                      Text('Kuryeyi ara',
                          style: SipText.metin(12.5, w: 700).copyWith(color: t.bg)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Her zamanki siparişi" — son siparişin satıştaki kalemleri, güncel tutarla.
class CagriHerZamankiKutusu extends StatelessWidget {
  const CagriHerZamankiKutusu({super.key, required this.ayrinti});

  final CagriAyrinti ayrinti;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return _Kutu(
      etiket: 'Her zamanki siparişi',
      sag: Text(sipTutar(ayrinti.herZamankiToplamKurus),
          style: SipText.tutar(14.5, w: 800).copyWith(color: t.ink)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final k in ayrinti.herZamanki)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(
                    width: 34,
                    child: Text('${k.adet}×',
                        style: SipText.tutar(13.5, w: 700).copyWith(color: t.muted)),
                  ),
                  Expanded(
                    child: Text(k.ad,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(14, w: 600).copyWith(color: t.ink)),
                  ),
                  if (k.ozelFiyat) ...[
                    const SizedBox(width: 6),
                    SipPil(etiket: 'Özel fiyat', renk: t.butterInk, zemin: t.butter),
                  ],
                  const SizedBox(width: 8),
                  Text(sipTutar(k.birimKurus),
                      style: SipText.tutar(13.5, w: 700).copyWith(color: t.ink2)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Son üç hesap hareketi ve son tahsilat.
class CagriHareketlerKutusu extends StatelessWidget {
  const CagriHareketlerKutusu({super.key, required this.ayrinti});

  final CagriAyrinti ayrinti;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final odeme = ayrinti.sonOdeme;
    return _Kutu(
      etiket: 'Hesap hareketleri',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < ayrinti.hareketler.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            _HareketSatiri(h: ayrinti.hareketler[i]),
          ],
          if (odeme != null) ...[
            const SizedBox(height: 6),
            Text(
              'Son tahsilat ${sipTutar(odeme.tutarKurus)} · ${odeme.tarih}',
              style: SipText.metin(12.5, w: 600).copyWith(color: t.muted),
            ),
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
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(h.tarih,
                style: SipText.tutar(12.5, w: 600).copyWith(color: t.muted)),
          ),
          Expanded(
            child: Text(h.etiket,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SipText.metin(13.5, w: 600).copyWith(color: t.ink)),
          ),
          Text(
            '${h.borc ? '+' : '−'}${sipTutar(h.tutarKurus)}',
            style: SipText.tutar(13.5, w: 700).copyWith(color: h.borc ? t.danger : t.ink),
          ),
        ],
      ),
    );
  }
}
