// SEPET SATIRI ve adet stepper'ı — CSS `.ys-satir`, `.ys-stepper`, `.ys-sil`.
// Kaynak: Sipario.html 259–331 + s-siparisler.jsx.
//
// NEDEN AYRI DOSYA: `order_parts.dart` 582 satıra çıkmıştı (500 satır kuralı). Sepet satırı kendi
// içinde kapalı bir parçadır — yeni sipariş formu, düzenleme sheet'i ve serbest satır sheet'i onu
// aynı imzayla çizer; dosyadaki başka hiçbir parçayı çağırmaz, çağıran da olmaz.
// `order_parts.dart` bu dosyayı yeniden dışa aktarır: çağıranlar tek import ile erişmeye devam eder.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// CSS `.ys-stepper` — hap ray + iki 28'lik yuvarlak düğme. Adet 1 iken azaltma düğmesi
/// tasarımdaki gibi KIRMIZI ÇARPI olur (bir daha basınca satır silinir).
class YsStepper extends StatelessWidget {
  const YsStepper({super.key, required this.adet, this.onAzalt, this.onArtir});

  final int adet;
  final VoidCallback? onAzalt;
  final VoidCallback? onArtir;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final sonSatir = adet <= 1;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.brHap),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Yuvarlak(
            ikon: sonSatir ? SipIcons.x : SipIcons.down,
            renk: sonSatir ? t.danger : t.ink,
            etiket: sonSatir ? 'Satırı sil' : 'Azalt',
            onTap: onAzalt,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SipSpace.md),
            child: SizedBox(
              width: 18,
              child: Text('$adet',
                  textAlign: TextAlign.center,
                  style: SipText.metin(13.5, w: 700).copyWith(color: t.ink)),
            ),
          ),
          _Yuvarlak(
            ikon: SipIcons.plus,
            renk: t.ink,
            etiket: 'Artır',
            onTap: onArtir,
          ),
        ],
      ),
    );
  }
}

class _Yuvarlak extends StatelessWidget {
  const _Yuvarlak({required this.ikon, required this.renk, required this.etiket, this.onTap});

  final String ikon;
  final Color renk;
  final String etiket;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      button: true,
      label: etiket,
      child: SipDokun(
        onTap: onTap,
        zemin: t.knob,
        basiliZemin: t.line,
        radius: SipRadius.brHap,
        child: SizedBox.square(
          dimension: 28,
          child: Center(child: SipIcon(ikon, boyut: 14, kalinlik: 2.6, renk: renk)),
        ),
      ),
    );
  }
}
