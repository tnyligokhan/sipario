// KURYENİN MENÜSÜ — prototip `CourierMenuSheet`.
//
// Kuryede soldan açılan çekmece yerine alttan pencere açılır (ENVANTER D.5). Başlıkta kuryenin
// adı ve "Kurye · {işletme}", altında satırlar, en altta sürüm.
//
// SATIRLARI KABUK VERİR: hangi sayfanın kuryeye açık olduğu yetki kararıdır ve o karar kabukta
// (`RolYetkileri`) verilir. Bu dosya yalnız çizer; prototipteki üç satırın dışındaki sayfalar
// (siparişler, müşteriler, çağrı geçmişi) kuryenin bugün de girebildiği yerlerdir, iki sekmeli
// kabuğa geçerken kaybolmasınlar diye buraya taşındılar.
//
// "Yardım hattını ara" destek numarası sunucu ayarı olana kadar çizilmez (ENVANTER F.2).

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Menünün bir satırı.
class KuryeMenuSatiri {
  const KuryeMenuSatiri({
    required this.ikon,
    required this.etiket,
    required this.onTap,
    this.rozet = 0,
  });

  final String ikon;
  final String etiket;
  final VoidCallback onTap;

  /// Sıfırdan büyükse satırın sağında sayı.
  final int rozet;
}

/// Menüyü açar. Satıra dokununca pencere kapanır, sonra satırın işi yapılır.
Future<void> kuryeMenusuAc(
  BuildContext context, {
  required String ad,
  required String isletme,
  required String surum,
  required List<KuryeMenuSatiri> satirlar,
}) async {
  final secilen = await sipSheet<KuryeMenuSatiri>(
    context,
    baslik: ad,
    alt: 'Kurye · $isletme',
    govde: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in satirlar) _Satir(s: s, onTap: () => Navigator.of(ctx).pop(s)),
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(
            'Sürüm $surum',
            textAlign: TextAlign.center,
            style: SipText.metin(12, w: 600).copyWith(color: ctx.sip.faint),
          ),
        ),
      ],
    ),
  );
  secilen?.onTap();
}

class _Satir extends StatelessWidget {
  const _Satir({required this.s, required this.onTap});

  final KuryeMenuSatiri s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      button: true,
      label: s.etiket,
      excludeSemantics: true,
      child: SipDokun(
        onTap: onTap,
        radius: SipRadius.br18,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle),
                child: SipIcon(s.ikon, boyut: 18, renk: t.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(s.etiket, style: SipText.metin(15, w: 600).copyWith(color: t.ink)),
              ),
              if (s.rozet > 0) ...[
                Container(
                  constraints: const BoxConstraints(minWidth: 22),
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.danger, borderRadius: SipRadius.brHap),
                  child: Text(
                    '${s.rozet}',
                    style: SipText.tutar(11.5, w: 800).copyWith(color: t.durumInk),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              SipIcon('ChevronRight', boyut: 16, renk: t.faint),
            ],
          ),
        ),
      ),
    );
  }
}
