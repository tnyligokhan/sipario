// Alt gezinme — prototip `TabBar` (docs/tasarim/sipario-v2.html).
//
// Dört sekme cam zeminli tek bir hapta: Bugün · Sipariş · Müşteri · Kasa. Seçili sekme mürekkep
// zeminde genişler ve etiketini yazar, diğerleri yalnız ikondur. Açık sipariş varken ve Sipariş
// sekmesinde değilken sekmenin üstünde kırmızı nokta durur. Yeni kayıt düğmesi hapın SAĞINDA,
// ayrı, 66 px tereyağı dairesidir. (5 sekmeli deneme kullanıcı tarafından reddedildi.)
//
// `SipSekme` adları SÖZLEŞMEDİR (rehber hedefleri `nav.<ad>`, kabuk durumu): etiketler değişti
// ("Ana" → "Bugün", "Gün Özeti" → "Kasa"), anahtarlar değişmedi.

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../rehber/rehber_hedef.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

enum SipSekme { ana, musteri, siparis, gunSonu }

/// Prototip sırası.
const List<SipSekme> kSekmeSirasi = [
  SipSekme.ana,
  SipSekme.siparis,
  SipSekme.musteri,
  SipSekme.gunSonu,
];

class SipAltNav extends StatelessWidget {
  const SipAltNav({
    super.key,
    required this.aktif,
    required this.onSec,
    required this.onEkle,
    this.acikSiparis = 0,
  });

  final SipSekme aktif;
  final ValueChanged<SipSekme> onSec;

  /// null ise artı düğmesi çizilir ama pasiftir (abonelik kilidi).
  final VoidCallback? onEkle;

  /// 0'dan büyükse Sipariş sekmesinde kırmızı nokta.
  final int acikSiparis;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 20 + MediaQuery.paddingOf(context).bottom),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: SipRadius.brHap,
              child: BackdropFilter(
                filter: ImageFilter.blur(
                    sigmaX: SipCam.bulaniklik / 2, sigmaY: SipCam.bulaniklik / 2),
                child: Container(
                  height: 66,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: SipCam.kutu(t, SipRadius.brHap),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final s in kSekmeSirasi)
                        RehberHedef(
                          id: 'nav.${s.name}',
                          child: _Sekme(
                            sekme: s,
                            secili: s == aktif,
                            nokta: s == SipSekme.siparis && acikSiparis > 0 && s != aktif,
                            onSec: onSec,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          RehberHedef(id: 'nav.fab', child: _Fab(onTap: onEkle)),
        ],
      ),
    );
  }
}

class _Sekme extends StatelessWidget {
  const _Sekme({
    required this.sekme,
    required this.secili,
    required this.nokta,
    required this.onSec,
  });

  final SipSekme sekme;
  final bool secili;
  final bool nokta;
  final ValueChanged<SipSekme> onSec;

  static ({String ikon, String etiket}) bilgi(SipSekme s) => switch (s) {
        SipSekme.ana => (ikon: 'House', etiket: 'Bugün'),
        SipSekme.siparis => (ikon: 'ClipboardList', etiket: 'Sipariş'),
        SipSekme.musteri => (ikon: 'Users', etiket: 'Müşteri'),
        SipSekme.gunSonu => (ikon: 'Wallet', etiket: 'Kasa'),
      };

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final b = bilgi(sekme);
    final sure = SipHareket.sure(context, const Duration(milliseconds: 300));
    return Semantics(
      button: true,
      selected: secili,
      label: b.etiket,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSec(sekme),
        child: AnimatedContainer(
          duration: sure,
          curve: SipHareket.egri,
          height: 50,
          constraints: const BoxConstraints(minWidth: 50),
          padding: EdgeInsets.symmetric(horizontal: secili ? 16 : 0),
          decoration: BoxDecoration(
            color: secili ? t.hero : Colors.transparent,
            borderRadius: SipRadius.brHap,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SipIcon(
                    b.ikon,
                    boyut: 21,
                    kalinlik: secili ? 2.3 : 2,
                    renk: secili ? SipTokens.onHero : t.muted,
                  ),
                  if (secili) ...[
                    const SizedBox(width: 8),
                    Text(
                      b.etiket,
                      style: SipText.sekmeEtiket.copyWith(color: SipTokens.onHero),
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ],
                ],
              ),
              if (nokta)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: t.danger, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Prototip artı düğmesi — 66 px tereyağı dairesi, `lift` gölge.
class _Fab extends StatelessWidget {
  const _Fab({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final pasif = onTap == null;
    return Semantics(
      button: true,
      enabled: !pasif,
      label: 'Yeni kayıt ekle',
      child: Opacity(
        opacity: pasif ? 0.4 : 1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 66,
            height: 66,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.butter,
              shape: BoxShape.circle,
              boxShadow: t.koyu ? null : SipGolge.lift,
            ),
            child: SipIcon('Plus', boyut: 28, kalinlik: 2.6, renk: t.butterInk),
          ),
        ),
      ),
    );
  }
}
