// Alt gezinme — prototip `TabBar` (docs/tasarim/sipario-v2.html).
//
// Dört sekme cam zeminli tek bir hapta: Bugün · Sipariş · Müşteri · Kasa. Seçili sekme mürekkep
// zeminde genişler ve etiketini yazar, diğerleri yalnız ikondur. Açık sipariş varken ve Sipariş
// sekmesinde değilken sekmenin üstünde kırmızı nokta durur. Yeni kayıt düğmesi hapın SAĞINDA,
// ayrı, 66 px tereyağı dairesidir. (5 sekmeli deneme kullanıcı tarafından reddedildi.)
//
// KURYE KİPİ (dilim 9, prototip `CourierShell`): iki sekme, Teslimatlar (Package, açık teslimat
// sayısı rozetli) ve Kasam (Wallet). Anahtarlar yine `SipSekme.ana` ve `SipSekme.gunSonu`dur;
// yalnız etiket ve ikon değişir. Seçili sekme hapın boşluğunu doldurur. Artı düğmesi yalnız
// sipariş açabilen kuryede çizilir (`fabGorunur`).
//
// `SipSekme` adları SÖZLEŞMEDİR (rehber hedefleri `nav.<ad>`, kabuk durumu): etiketler değişti
// ("Ana" → "Bugün", "Gün Özeti" → "Kasa"), anahtarlar değişmedi.


import 'package:flutter/material.dart';

import '../../rehber/rehber_hedef.dart';
import '../../theme/components/yerlesim.dart' show SipCamKutu;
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

/// Kurye kabuğunun sekmeleri (prototip `CourierShell`).
const List<SipSekme> kKuryeSekmeleri = [SipSekme.ana, SipSekme.gunSonu];

class SipAltNav extends StatelessWidget {
  const SipAltNav({
    super.key,
    required this.aktif,
    required this.onSec,
    required this.onEkle,
    this.acikSiparis = 0,
    this.kurye = false,
    this.fabGorunur = true,
  });

  final SipSekme aktif;
  final ValueChanged<SipSekme> onSec;

  /// null ise artı düğmesi çizilir ama pasiftir (abonelik kilidi).
  final VoidCallback? onEkle;

  /// 0'dan büyükse Sipariş sekmesinde kırmızı nokta; kurye kipinde Teslimatlar rozetinin sayısı.
  final int acikSiparis;

  /// Kurye kabuğu: iki sekme (Teslimatlar, Kasam).
  final bool kurye;

  /// false ise artı düğmesi hiç çizilmez (sipariş açamayan kurye).
  final bool fabGorunur;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 20 + MediaQuery.paddingOf(context).bottom),
      child: Row(
        children: [
          Expanded(
            child: SipCamKutu(
              yukseklik: 66,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: kurye
                  ? Row(
                      children: [
                        for (final (i, s) in kKuryeSekmeleri.indexed) ...[
                          if (i > 0) const SizedBox(width: 6),
                          _sar(
                            s == aktif,
                            RehberHedef(
                              id: 'nav.${s.name}',
                              child: _Sekme(
                                sekme: s,
                                secili: s == aktif,
                                nokta: false,
                                kurye: true,
                                rozet: s == SipSekme.ana ? acikSiparis : 0,
                                onSec: onSec,
                              ),
                            ),
                          ),
                        ],
                      ],
                    )
                  : Row(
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
          if (fabGorunur) ...[
            const SizedBox(width: 10),
            RehberHedef(id: 'nav.fab', child: _Fab(onTap: onEkle)),
          ],
        ],
      ),
    );
  }
}

/// Klavye açıkken çocuğunu çizmez (telefonda görüldü, 2026-12-16): alt menü içeriğin üstünde
/// yüzdüğü için klavyenin hemen üstüne biniyor ve "Kim arıyor?" sonuçlarının yarısını örtüyordu.
///
/// NEDEN `MediaQuery` değil: kabuk menüyü `Scaffold` gövdesine koyar ve `Scaffold` gövdenin
/// `viewInsets`ini sıfırlar; menü klavyeyi hiç göremez. Klavye doğrudan pencereden okunur.
/// NEDEN kabukta değil: kabuk klavye açılırken her karede yeniden kurulmasın; yalnız açık/kapalı
/// değiştiğinde bu küçük parça yeniden çizilir.
class KlavyeyleGizlenir extends StatefulWidget {
  const KlavyeyleGizlenir({super.key, required this.child});

  final Widget child;

  @override
  State<KlavyeyleGizlenir> createState() => _KlavyeyleGizlenirState();
}

class _KlavyeyleGizlenirState extends State<KlavyeyleGizlenir> with WidgetsBindingObserver {
  bool _acik = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _acik = _olc();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool _olc() => View.of(context).viewInsets.bottom > 0;

  @override
  void didChangeMetrics() {
    if (!mounted) return;
    final acik = _olc();
    if (acik != _acik) setState(() => _acik = acik);
  }

  @override
  Widget build(BuildContext context) => _acik ? const SizedBox.shrink() : widget.child;
}

/// Kurye kipinde etiket sığmazsa kısalır, sığarsa ortada durur.
Widget _esnek(bool esnek, Widget w) => esnek ? Flexible(child: w) : w;

/// Kurye kipinde seçili sekme hapın boşluğunu doldurur.
Widget _sar(bool secili, Widget w) => secili ? Expanded(child: w) : w;

class _Sekme extends StatelessWidget {
  const _Sekme({
    required this.sekme,
    required this.secili,
    required this.nokta,
    required this.onSec,
    this.kurye = false,
    this.rozet = 0,
  });

  final SipSekme sekme;
  final bool secili;
  final bool nokta;
  final ValueChanged<SipSekme> onSec;
  final bool kurye;

  /// Kurye kipinde Teslimatlar sekmesindeki sayı; 0 ise çizilmez.
  final int rozet;

  static ({String ikon, String etiket}) bilgi(SipSekme s, {bool kurye = false}) => switch (s) {
        SipSekme.ana when kurye => (ikon: 'Package', etiket: 'Teslimatlar'),
        SipSekme.gunSonu when kurye => (ikon: 'Wallet', etiket: 'Kasam'),
        SipSekme.ana => (ikon: 'House', etiket: 'Bugün'),
        SipSekme.siparis => (ikon: 'ClipboardList', etiket: 'Sipariş'),
        SipSekme.musteri => (ikon: 'Users', etiket: 'Müşteri'),
        SipSekme.gunSonu => (ikon: 'Wallet', etiket: 'Kasa'),
      };

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final b = bilgi(sekme, kurye: kurye);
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
                    // Kurye kipinde sekme sınırlı genişlikte (Expanded); yöneticide sınırsız, orada
                    // Flexible satırı patlatır.
                    _esnek(
                      kurye,
                      Text(
                        b.etiket,
                        style: SipText.sekmeEtiket.copyWith(color: SipTokens.onHero),
                        maxLines: 1,
                        softWrap: false,
                        overflow: kurye ? TextOverflow.fade : null,
                      ),
                    ),
                    if (rozet > 0) ...[
                      const SizedBox(width: 8),
                      _Rozet(sayi: rozet, zemin: t.butter, murekkep: t.butterInk),
                    ],
                  ],
                ],
              ),
              if (!secili && rozet > 0)
                Positioned(
                  top: 2,
                  right: -2,
                  child: _Rozet(sayi: rozet, zemin: t.hero, murekkep: SipTokens.onHero, kucuk: true),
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

/// Kurye Teslimatlar sekmesinin sayı rozeti (prototip: seçiliyken tereyağı, değilken mürekkep).
class _Rozet extends StatelessWidget {
  const _Rozet({required this.sayi, required this.zemin, required this.murekkep, this.kucuk = false});

  final int sayi;
  final Color zemin;
  final Color murekkep;
  final bool kucuk;

  @override
  Widget build(BuildContext context) {
    final boy = kucuk ? 18.0 : 22.0;
    return Container(
      constraints: BoxConstraints(minWidth: boy),
      height: boy,
      padding: EdgeInsets.symmetric(horizontal: kucuk ? 4 : 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: zemin,
        borderRadius: SipRadius.brHap,
        border: kucuk ? Border.all(color: context.sip.surface, width: 2) : null,
      ),
      child: Text(
        '$sayi',
        style: SipText.tutar(kucuk ? 10 : 11.5, w: 800).copyWith(color: murekkep),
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
