// Marka işareti — prototip `BrandMark` (docs/tasarim/sipario-v2.html).
//
// Mürekkep zeminli yuvarlak kare, içinde tereyağı renkli "gelen arama" ikonu, sağ üst köşede
// tereyağı nokta. Giriş, ilk indirme ve izin sihirbazı aynı işareti kullanır.
//
// Prototipteki noktanın nabzı (`a-pulse`) TAŞINMAZ: süs animasyonudur (ENVANTER F.3).

import 'package:flutter/material.dart';

import '../icons.dart';
import '../tokens.dart';

class SipMarka extends StatelessWidget {
  const SipMarka({super.key, this.boyut = 64});

  final double boyut;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    // Koyu temada mürekkep açık renge döner; işaret yine koyu kalsın diye zemin `hero`dur.
    final zemin = t.koyu ? t.hero2 : t.ink;
    return SizedBox.square(
      dimension: boyut + 8,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(
              width: boyut,
              height: boyut,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: zemin,
                borderRadius: BorderRadius.circular(boyut * 22 / 64),
              ),
              child: SipIcon('PhoneIncoming',
                  boyut: (boyut * .42).roundToDouble(), kalinlik: 2.3, renk: t.butter),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: t.butter,
                shape: BoxShape.circle,
                border: Border.all(color: t.bg, width: 4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
