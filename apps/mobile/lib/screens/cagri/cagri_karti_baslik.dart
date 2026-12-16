// Çağrı ekranının ÜST KISMI — prototip `CallScreen` (docs/tasarim/sipario-v2.html).
//
// Prototip: mürekkep zemin, beyaz yazı. Üstte nabız atan tereyağı nokta + "Gelen arama" + kapat,
// altında 32 punto ad, "#no · telefon", kara liste ve bugünkü arama hapları. Kayıtsız numarada
// ad yerine 34 punto numara ve "Bu numara defterinizde yok".
//
// Parçalar `_` ile gizlenmiyor: aynı ekranın dört dosyası birbirini görebilsin diye
// kütüphane-açık adlandırıldılar. Dışarıdan kullanılmaları beklenmez.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'cagri_ayrinti.dart';
import 'cagri_model.dart';

/// Çağrı ekranının renkleri — prototipin `text-white/NN` ve `bg-white/[.07]` sınıfları.
/// Zemin temadan bağımsız koyu mürekkeptir (`hero`), üstündeki her şey beyazın opaklığıdır.
abstract final class CagriRenk {
  static const Color yazi = SipTokens.onHero;
  static const Color yazi80 = Color(0xCCFFFFFF);
  static const Color yazi60 = Color(0x99FFFFFF);
  static const Color yazi55 = SipTokens.onHeroMid;
  static const Color yazi50 = Color(0x80FFFFFF);
  static const Color yazi45 = SipTokens.onHeroIcon;
  static const Color yazi40 = Color(0x66FFFFFF);
  static const Color kutu = SipTokens.onHeroFill; // %7
  static const Color cam = Color(0x1AFFFFFF); // %10, prototip `glass` hap ve kapat düğmesi
  static const Color camBasili = Color(0x2EFFFFFF);
  static const Color ayrac = Color(0x0FFFFFFF); // %6, alt eylem şeridinin üst çizgisi
  static const Color hareketAyrac = Color(0x12FFFFFF); // %7
}

/// Prototip `top`: nokta + yön etiketi + kapat. Cevapsız aramada nokta mercan ve nabızsızdır.
class CagriUstSerit extends StatelessWidget {
  const CagriUstSerit({super.key, this.yon = AramaTipi.gelen, this.onKapat});

  final AramaTipi yon;
  final VoidCallback? onKapat;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final cevapsiz = yon == AramaTipi.cevapsiz;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          CagriCanliNokta(renk: cevapsiz ? t.danger : t.butter, nabiz: !cevapsiz),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              cagriYonEtiketi(yon),
              style: SipText.metin(13, w: 600).copyWith(color: CagriRenk.yazi60),
            ),
          ),
          SipDokun(
            onTap: onKapat,
            zemin: CagriRenk.cam,
            basiliZemin: CagriRenk.camBasili,
            radius: SipRadius.brHap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Semantics(
                label: 'Kapat',
                button: true,
                child: Center(
                  child: SipIcon(SipIcons.x, boyut: 18, kalinlik: 2, renk: CagriRenk.yazi),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Prototip `a-pulse` nokta (8 px): `box-shadow 0 0 0 0 → 0 0 0 22px`, tereyağı %55 → %0,
/// 1.6 sn ease-out, sonsuz. Nabız yalnız işlevseldir: çağrının sürdüğünü söyler.
class CagriCanliNokta extends StatefulWidget {
  const CagriCanliNokta({super.key, required this.renk, this.nabiz = true});

  final Color renk;
  final bool nabiz;

  @override
  State<CagriCanliNokta> createState() => _CagriCanliNoktaState();
}

class _CagriCanliNoktaState extends State<CagriCanliNokta> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Nabız YOKSA denetleyici hiç başlatılmaz: sonsuz animasyon `pumpAndSettle`ı kilitler.
    // Hareketi azalt açıksa da durur (F.3: yalnız işlevsel hareket).
    final calissin = widget.nabiz && !SipHareket.azaltilmis(context);
    if (calissin && !_c.isAnimating) {
      _c.repeat();
    } else if (!calissin && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 8,
      height: 8,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final v = Curves.easeOut.transform(_c.value);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: widget.renk,
              shape: BoxShape.circle,
              boxShadow: widget.nabiz
                  ? [
                      BoxShadow(
                        color: widget.renk.withValues(alpha: .55 * (1 - v)),
                        spreadRadius: 22 * v,
                      ),
                    ]
                  : null,
            ),
          );
        },
      ),
    );
  }
}

/// Kayıtlı müşterinin başlığı: ad, "#no telefon", kara liste ve bugünkü arama hapları.
class CagriKimBlok extends StatelessWidget {
  const CagriKimBlok({super.key, required this.kisi, required this.ayrinti});

  final CagriKisi kisi;
  final CagriAyrinti ayrinti;

  @override
  Widget build(BuildContext context) {
    final no = kisi.noMetni;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            kisi.ad ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: SipText.tutar(32, w: 800).copyWith(
              color: CagriRenk.yazi,
              letterSpacing: -1.1,
              height: 1.15,
              fontFeatures: const [],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (no != null) ...[
                Text(no, style: SipText.tutar(14.5, w: 600).copyWith(color: CagriRenk.yazi40)),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  sipTelefon(kisi.numara),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.tutar(14.5, w: 600).copyWith(color: CagriRenk.yazi60),
                ),
              ),
            ],
          ),
          CagriHaplar(ayrinti: ayrinti),
        ],
      ),
    );
  }
}

/// Kayıtsız numaranın başlığı (prototip `!c` dalı).
class CagriKayitsizBlok extends StatelessWidget {
  const CagriKayitsizBlok({super.key, required this.numara, required this.ayrinti});

  final String numara;
  final CagriAyrinti ayrinti;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            sipTelefon(numara),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SipText.tutar(34, w: 800)
                .copyWith(color: CagriRenk.yazi, letterSpacing: -1.2, height: 1.15),
          ),
          const SizedBox(height: 8),
          Text(
            'Bu numara defterinizde yok',
            style: SipText.metin(15, w: 600).copyWith(color: CagriRenk.yazi60),
          ),
          CagriHaplar(ayrinti: ayrinti, karaListe: false),
        ],
      ),
    );
  }
}

/// Kara liste (mercan) ve "Bugün N. araması" (cam) hapları; ikisi de yoksa çizilmez.
class CagriHaplar extends StatelessWidget {
  const CagriHaplar({super.key, required this.ayrinti, this.karaListe = true});

  final CagriAyrinti ayrinti;
  final bool karaListe;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final kara = karaListe && ayrinti.karaListede;
    final arama = ayrinti.bugunkuArama;
    if (!kara && arama < 2) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (kara) CagriHap(ikon: 'UserX', metin: 'Kara listede', zemin: t.danger),
          if (arama >= 2)
            CagriHap(ikon: 'PhoneIncoming', metin: 'Bugün $arama. araması', zemin: CagriRenk.cam),
        ],
      ),
    );
  }
}

/// 32 px yükseklikte ikonlu hap (prototip `h-8 px-3 rounded-full text-[12.5px] font-bold`).
class CagriHap extends StatelessWidget {
  const CagriHap({super.key, required this.ikon, required this.metin, required this.zemin});

  final String ikon;
  final String metin;
  final Color zemin;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: zemin, borderRadius: SipRadius.brHap),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SipIcon(ikon, boyut: 13, kalinlik: 2.2, renk: CagriRenk.yazi),
          const SizedBox(width: 6),
          Text(metin, style: SipText.tutar(12.5, w: 700).copyWith(color: CagriRenk.yazi)),
        ],
      ),
    );
  }
}
