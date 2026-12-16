// Sipariş listesinin küçük seçim sheet'leri — CSS `.sr-list`, `.sr-row`, `.sr-oto`.
// Kaynak: s-siparisler.jsx `SiparislerEkran` içindeki "Kurye Seç" ve "Sıralama" sheet'leri.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// CSS `.sr-row` — seçim listesi satırı; seçili olan accent-soft zeminli ve onay işaretli.
class SecimSatiri extends StatelessWidget {
  const SecimSatiri({
    super.key,
    required this.etiket,
    required this.secili,
    required this.onTap,
    this.ikon,
    this.zemin,
  });

  final String etiket;
  final bool secili;
  final VoidCallback onTap;
  final String? ikon;

  /// Seçili DEĞİLKEN satırın zemini. Varsayılan `bg` — satır bir SHEET'in içinde yaşıyor ve
  /// sheet zemini `surface` olduğu için orada zıtlık verir.
  ///
  /// EKRAN GÖVDESİNDE bu varsayılan görünmezdir: gövde zaten `bg`dir, satır zeminine karışır ve
  /// dokunulabilir bir satır çıplak metne dönerdi (yeni sipariş özetindeki kurye satırı böyle
  /// çizilmişti — koyu temada özellikle). Oradaki çağıran `surface2` geçer ve satır komşusu
  /// kartlarla aynı dili konuşur.
  final Color? zemin;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.only(bottom: SipSpace.sm),
      child: SipDokun(
        onTap: onTap,
        // Prototip seçenek satırı (sepet "Kim götürecek"): seçili `bg-ink text-white`, onay
        // işareti tereyağı dairede.
        zemin: secili ? t.hero : (zemin ?? t.bg),
        radius: SipRadius.br2,
        padding: const EdgeInsets.symmetric(horizontal: SipSpace.x2, vertical: 13),
        child: Row(
          children: [
            if (ikon != null) ...[
              SipIcon(ikon!, boyut: 16, kalinlik: 2, renk: secili ? SipTokens.onHero : t.muted),
              const SizedBox(width: 9),
            ],
            Expanded(
              child: Text(
                etiket,
                style: SipText.metin(13.5, w: secili ? 700 : 600)
                    .copyWith(color: secili ? SipTokens.onHero : t.ink2),
              ),
            ),
            if (secili)
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.butter, shape: BoxShape.circle),
                child: SipIcon(SipIcons.check, boyut: 12, kalinlik: 3, renk: t.butterInk),
              ),
          ],
        ),
      ),
    );
  }
}
