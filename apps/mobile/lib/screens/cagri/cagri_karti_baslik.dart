// Çağrı kartının ÜST KISMI — prototip `CallScreen` (docs/tasarim/sipario-v2.html).
//
// Prototip: beyaz kart. Üstte nabız atan tereyağı nokta + "Gelen arama · numara" + 36 px kapat,
// altında 24 punto ad ve tek satır "#no adres, ilçe", sonra 28 px etiketler (kara liste, borç,
// bugünkü arama, müşteri notu). Kayıtsız numarada ad yerine 26 punto numara ve
// "Bu numara defterinizde yok".
//
// Parçalar `_` ile gizlenmiyor: aynı kartın dört dosyası birbirini görebilsin diye
// kütüphane-açık adlandırıldılar. Dışarıdan kullanılmaları beklenmez.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'cagri_ayrinti.dart';
import 'cagri_model.dart';

/// Prototip `head`: nokta + yön etiketi (+ kayıtlıda numara) + kapat. Cevapsız aramada nokta
/// mercan ve nabızsızdır. Numara ayrı yazı olarak durur, uzunsa yalnız o kırpılır.
class CagriUstSerit extends StatelessWidget {
  const CagriUstSerit({super.key, this.yon = AramaTipi.gelen, this.numara, this.onKapat});

  final AramaTipi yon;

  /// Kayıtlı müşteride numara başlıkta durur; kayıtsızda numara zaten büyük yazıdır (null).
  final String? numara;
  final VoidCallback? onKapat;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final cevapsiz = yon == AramaTipi.cevapsiz;
    final stil = SipText.metin(12.5, w: 600).copyWith(color: t.muted);
    return Row(
      children: [
        CagriCanliNokta(renk: cevapsiz ? t.danger : t.butter, nabiz: !cevapsiz),
        const SizedBox(width: 8),
        Text(cagriYonEtiketi(yon), style: stil),
        if (numara case final n?) ...[
          Text(' · ', style: stil),
          Flexible(
            child: Text(
              sipTelefon(n),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.tutar(12.5, w: 600).copyWith(color: t.muted),
            ),
          ),
        ],
        const Spacer(),
        SipIkonButon(
          ikon: SipIcons.x,
          etiket: 'Kapat',
          tur: SipYuvarlakTur.hayalet,
          cap: 36,
          onTap: onKapat,
        ),
      ],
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

/// Kayıtlı müşterinin başlığı: ad, tek satır "#no adres, ilçe", etiketler.
class CagriKimBlok extends StatelessWidget {
  const CagriKimBlok({super.key, required this.kisi, required this.ayrinti});

  final CagriKisi kisi;
  final CagriAyrinti ayrinti;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final no = kisi.noMetni;
    final adres = kisi.adres?.trim() ?? '';
    final ilce = kisi.ilce?.trim() ?? '';
    final yer = [
      if (adres.isEmpty) 'Adres girilmemiş' else adres,
      if (ilce.isNotEmpty) ilce,
    ].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          kisi.ad ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SipText.metin(24, w: 800, h: 1.2).copyWith(color: t.ink, letterSpacing: -.72),
        ),
        const SizedBox(height: 2),
        Text.rich(
          TextSpan(children: [
            if (no != null)
              TextSpan(text: '$no ', style: SipText.tutar(13.5, w: 600).copyWith(color: t.faint)),
            TextSpan(text: yer),
          ]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SipText.metin(13.5, w: 600).copyWith(color: t.muted),
        ),
        const SizedBox(height: 10),
        CagriEtiketler(kisi: kisi, ayrinti: ayrinti),
      ],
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
    final t = context.sip;
    final arama = ayrinti.bugunkuArama;
    final alt = SipText.metin(13.5, w: 600).copyWith(color: t.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          sipTelefon(numara),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SipText.tutar(26, w: 800).copyWith(color: t.ink, letterSpacing: -.78, height: 1.2),
        ),
        const SizedBox(height: 4),
        Wrap(
          children: [
            Text('Bu numara defterinizde yok', style: alt),
            if (arama >= 2) ...[
              Text(' · ', style: alt),
              Text('bugün $arama. araması', style: alt.copyWith(color: t.ink)),
            ],
          ],
        ),
      ],
    );
  }
}

/// Kara liste (dolu mercan), borç (mercan %10) ya da "Borcu yok" (nötr), bugünkü arama (nötr),
/// müşteri notu (tereyağı %45). Borç etiketi hep çizilir, öbürleri verisi varsa.
class CagriEtiketler extends StatelessWidget {
  const CagriEtiketler({super.key, required this.kisi, required this.ayrinti});

  final CagriKisi kisi;
  final CagriAyrinti ayrinti;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final bal = kisi.bakiyeKurus;
    final not = kisi.not?.trim() ?? '';
    final arama = ayrinti.bugunkuArama;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (ayrinti.karaListede)
          CagriEtiket(metin: 'Kara listede', ikon: 'UserX', zemin: t.danger, renk: t.durumInk),
        CagriEtiket(
          metin: bal > 0
              ? '${sipPara(bal)} borcu var'
              : bal < 0
                  ? '${sipPara(-bal)} alacağı var'
                  : 'Borcu yok',
          zemin: bal > 0 ? t.danger.withValues(alpha: .10) : t.surface2,
          renk: bal > 0 ? t.danger : t.muted,
        ),
        if (arama >= 2)
          CagriEtiket(
            metin: 'Bugün $arama. araması',
            ikon: 'PhoneIncoming',
            zemin: t.surface2,
            renk: t.muted,
          ),
        if (not.isNotEmpty)
          CagriEtiket(
            metin: not,
            ikon: 'StickyNote',
            zemin: t.butter.withValues(alpha: .45),
            renk: t.ink,
            agirlik: 600,
          ),
      ],
    );
  }
}

/// 28 px etiket (prototip `h-7 px-2.5 rounded-full text-[12px] font-bold`). Uzun metin
/// (müşteri notu) kartın genişliğinde tek satıra kırpılır.
class CagriEtiket extends StatelessWidget {
  const CagriEtiket({
    super.key,
    required this.metin,
    required this.zemin,
    required this.renk,
    this.ikon,
    this.agirlik = 700,
  });

  final String metin;
  final Color zemin;
  final Color renk;
  final String? ikon;
  final int agirlik;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: zemin, borderRadius: SipRadius.brHap),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikon case final i?) ...[
            SipIcon(i, boyut: 13, kalinlik: 2.2, renk: renk),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              metin,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.tutar(12, w: agirlik).copyWith(color: renk),
            ),
          ),
        ],
      ),
    );
  }
}
