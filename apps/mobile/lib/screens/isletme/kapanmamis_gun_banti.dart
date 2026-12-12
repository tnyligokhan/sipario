// KAPANMAMIŞ GÜN BANDI (kullanıcı isteği 2026-08-21; Kasa yeniden tasarımı 2026-12-12).
//
// "Kapanmayan günler bir sonraki güne aktarılıyor. Bunu bu şekilde değil de 'kapanmayan
// gün/günleriniz var' şeklinde göstermeliyiz."
//
// Prototip `KasaScreen` bandı: tereyağı zemin, takvim ikonu, en yeni kapatılmamış günün adı ve
// dokununca DOĞRUDAN o güne geçiş. Diğer kapatılmamış günler gün şeridinde "Açık" rozetiyle
// görünür; ayrı bir liste penceresi artık yok.
//
// ══ BANT NE SÖYLER, NE SÖYLEMEZ ═════════════════════════════════════════════════════════════
// Söyler: hangi gün (birden çoksa kaç gün) kapanmamış ve nereye dokunulacağı.
// SÖYLEMEZ: tutar. Altındaki kart zaten para konuşuyor; bir de "devreden 5.500 ₺" yazmak,
// hangi rakamın hangi güne ait olduğunu bulanıklaştırırdı.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/kapanmamis_gunler.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../kasa/kasa_gun_seridi.dart' show kasaGunBasligi;

/// Kasa'nın tepesindeki uyarı bandı. Kapanmamış gün YOKSA hiç çizilmez.
///
/// GÜNLERİ KENDİ OKUR (`FutureBuilder`) ve bu bilinçli: `GunSonuGorunumu` seçili KAPSAMIN o
/// GÜNE ait fotoğrafıdır; kapanmamış günler ise kapsamdan da seçili günden de bağımsızdır.
class KapanmamisGunBandi extends StatelessWidget {
  const KapanmamisGunBandi({
    super.key,
    required this.db,
    required this.onGunSec,
    this.yenilemeAnahtari = 0,
  });

  final AppDatabase db;

  /// Dokunulunca en yeni kapanmamış güne geçer.
  final ValueChanged<DateTime> onGunSec;

  /// Değişince günler yeniden okunur (bir gün kapatıldıktan sonra).
  final int yenilemeAnahtari;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<DateTime>>(
      key: ValueKey(yenilemeAnahtari),
      future: KapanmamisGunlerRepository(db).gunler(),
      builder: (context, snap) {
        final gunler = snap.data ?? const <DateTime>[];
        if (gunler.isEmpty) return const SizedBox.shrink();
        final enYeni = gunler.reduce((a, b) => a.isAfter(b) ? a : b);
        return _Bant(
          baslik: gunler.length == 1
              ? 'Kapatılmamış bir gün var'
              : 'Kapatılmamış ${gunler.length} gün var',
          alt: '${kasaGunBasligi(enYeni)}. Görüp kapatmak için dokunun',
          onTap: () => onGunSec(enYeni),
        );
      },
    );
  }
}

class _Bant extends StatelessWidget {
  const _Bant({required this.baslik, required this.alt, required this.onTap});

  final String baslik;
  final String alt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
      child: SipDokun(
        onTap: onTap,
        zemin: t.butter.withValues(alpha: .6),
        radius: SipRadius.br3,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SipIcon('CalendarX', boyut: 18, renk: t.butterInk),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(baslik, style: SipText.metin(14, w: 800).copyWith(color: t.butterInk)),
                  Text(
                    alt,
                    style: SipText.metin(12.5, w: 600)
                        .copyWith(color: t.butterInk.withValues(alpha: .6)),
                  ),
                ],
              ),
            ),
            SipIcon('ChevronRight', boyut: 16, renk: t.butterInk.withValues(alpha: .4)),
          ],
        ),
      ),
    );
  }
}
