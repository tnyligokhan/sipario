// YENİ KAYIT MENÜSÜ — prototip artı düğmesinin açtığı yüzen hap menü.
//
// Perde (mürekkep %45) üstünde, sağ altta alt alta üç hap: Gider ekle · Müşteri ekle · Sipariş
// oluştur. Artı düğmesinin yerinde siyah kapat (X) düğmesi durur. Yetkisi olmayan satır hiç
// çizilmez (kabuk karar verir, menü yalnız çizer).

import 'package:flutter/material.dart';

import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Kullanıcının seçtiği kayıt türü: `gider` | `musteri` | `siparis`; kapatılırsa null.
Future<String?> yeniKayitMenusu(
  BuildContext context, {
  required bool gider,
  required bool musteri,
  required bool siparis,
}) {
  return showGeneralDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Menüyü kapat',
    barrierColor: const Color(0x73181715),
    transitionDuration: SipHareket.sure(context, const Duration(milliseconds: 220)),
    pageBuilder: (ctx, _, _) => _Menu(gider: gider, musteri: musteri, siparis: siparis),
    transitionBuilder: (ctx, a, _, child) => FadeTransition(opacity: a, child: child),
  );
}

class _Menu extends StatelessWidget {
  const _Menu({required this.gider, required this.musteri, required this.siparis});

  final bool gider;
  final bool musteri;
  final bool siparis;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final alt = MediaQuery.paddingOf(context).bottom;
    final satirlar = <(String, String, Color, String)>[
      if (gider) ('ReceiptTurkishLira', 'Gider ekle', t.dangerSoft, 'gider'),
      if (musteri) ('UserPlus', 'Müşteri ekle', t.ton, 'musteri'),
      if (siparis) ('ClipboardPlus', 'Sipariş oluştur', t.butter, 'siparis'),
    ];
    // MATERIAL ZEMİNİ ŞART: `showGeneralDialog` sayfası Material taşımaz ve altındaki Text
    // varsayılan stilin hata işaretini (sarı çift alt çizgi) çizer (saha hatası 2026-12-17).
    return Material(
      type: MaterialType.transparency,
      child: Stack(
      children: [
        Positioned(
          right: 16,
          bottom: 100 + alt,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (ikon, etiket, ton, deger) in satirlar)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Semantics(
                    button: true,
                    label: etiket,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).pop(deger),
                      child: Container(
                        height: 60,
                        padding: const EdgeInsets.only(left: 20, right: 6),
                        decoration: BoxDecoration(
                          color: t.surface,
                          borderRadius: SipRadius.brHap,
                          boxShadow: t.koyu ? null : SipGolge.lift,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(etiket, style: SipText.metin(15, w: 800).copyWith(color: t.ink)),
                            const SizedBox(width: 12),
                            Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: ton, shape: BoxShape.circle),
                              child: SipIcon(ikon, boyut: 20, kalinlik: 2.2, renk: t.ink),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          right: 16,
          bottom: 20 + alt,
          child: Semantics(
            button: true,
            label: 'Menüyü kapat',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 66,
                height: 66,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: t.hero,
                  shape: BoxShape.circle,
                  boxShadow: t.koyu ? null : SipGolge.lift,
                ),
                // `SipIcons.x` — ikon setinde 'X' adında anahtar YOK; adla çağrı boş kutu çiziyordu ve
                // düğme içi boş siyah bir daire olarak kalıyordu (saha hatası 2026-12-17).
                child: SipIcon(SipIcons.x, boyut: 26, kalinlik: 2.6, renk: SipTokens.onHero),
              ),
            ),
          ),
        ),
      ],
      ),
    );
  }
}
