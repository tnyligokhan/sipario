// "Oturumunuzun süresi doldu" penceresi — prototip `SessionSheet`.
//
// Sunucu oturumu düşürdüğünde (401) kök kullanıcıyı giriş ekranına alır ve bu pencereyi
// üstünde açar. Pencerenin tek işi iki soruyu cevaplamaktır: "ne oldu?" ve "yazdıklarım
// kayboldu mu?". Veri SİLİNMEZ (kırmızı çizgi #3); bekleyen kayıt sayısı bunu somut gösterir.
//
// "AYNI HESAPLA" ŞARTI BİLİNÇLİ: başka bir bayinin hesabıyla girilirse bu telefonun dosyası
// kenara alınır (bayi değişimi, 2026-12-01) ve bekleyen kayıtlar yeni bayiye GİTMEZ. "Girişten
// sonra gönderilir" demek o durumda yanlış bir söz olurdu.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Düşürülen oturumun pencereye taşıdığı bilgi.
class OturumKapanisi {
  const OturumKapanisi({required this.baskaCihaz, required this.bekleyen});

  /// Hesap başka bir telefonda açıldığı için mi düştü (sunucu kodu `oturum_baska_cihazda`)?
  final bool baskaCihaz;

  /// Bu telefonda gönderilmeyi bekleyen kayıt sayısı (outbox).
  final int bekleyen;

  String get baslik =>
      baskaCihaz ? 'Hesabınız başka bir cihazda açıldı' : 'Oturumunuzun süresi doldu';

  String get aciklama => baskaCihaz
      ? 'Aynı hesapla yalnız bir telefon açık kalır. Bu telefonda sürdürmek için yeniden '
          'giriş yapın'
      : 'Güvenlik için bir süre sonra yeniden giriş istenir. Yeniden giriş yapın';

  String get bekleyenMetni => bekleyen > 0
      ? '$bekleyen kayıt bu telefonda bekliyor, aynı hesapla girince gönderilir'
      : 'Gönderilmemiş kaydınız yok';
}

/// Pencereyi açar; "Yeniden giriş yap" yalnız pencereyi kapatır, altta giriş ekranı durur.
Future<void> oturumPenceresiGoster(BuildContext context, OturumKapanisi k) {
  return sipSheet<void>(
    context,
    baslik: k.baslik,
    govde: (ctx) => OturumPenceresiGovdesi(kapanis: k),
    altBolum: (ctx) => SipButon(
      etiket: 'Yeniden giriş yap',
      ikon: 'LogIn',
      yukseklik: SipButonBoy.buyuk,
      onTap: () => Navigator.of(ctx).pop(),
    ),
  );
}

/// Pencerenin gövdesi: açıklama ve bekleyen kayıt kutusu.
class OturumPenceresiGovdesi extends StatelessWidget {
  const OturumPenceresiGovdesi({super.key, required this.kapanis});

  final OturumKapanisi kapanis;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          kapanis.aciklama,
          style: SipText.metin(14.5, w: 500, h: 1.5).copyWith(color: t.muted),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              SipIcon('CloudOff', boyut: 18, renk: t.muted),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  kapanis.bekleyenMetni,
                  style: SipText.metin(13, w: 600).copyWith(color: t.ink),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
