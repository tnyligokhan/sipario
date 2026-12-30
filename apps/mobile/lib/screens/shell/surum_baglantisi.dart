// MENÜDEKİ SÜRÜM SATIRI — "Sürüm 1.19.0 · Yenilikler", ikonsuz (kullanıcı isteği 2026-12-31).
//
// Eskiden çekmecenin dibinde soluk bir "Sürüm" yazısıydı; dokunulabildiği anlaşılmıyordu, kurye
// menüsünde ise hiç dokunulamıyordu. İki menü de bu parçayı başlıkta çizer.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

class SurumBaglantisi extends StatelessWidget {
  const SurumBaglantisi({super.key, required this.surum, required this.yeni, required this.onTap});

  final String surum;

  /// Bu sürümün notları henüz okunmadı.
  final bool yeni;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        child: SipDokun(
          onTap: onTap,
          radius: SipRadius.br14,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text.rich(
                  TextSpan(
                    text: 'Sürüm $surum · ',
                    style: SipText.metin(13, w: 500).copyWith(color: t.muted),
                    children: [
                      TextSpan(
                        text: 'Yenilikler',
                        style: SipText.metin(13, w: 700).copyWith(color: t.ink),
                      ),
                    ],
                  ),
                ),
                if (yeni) SipPil(etiket: 'Yeni', renk: t.butterInk, zemin: t.butter),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
