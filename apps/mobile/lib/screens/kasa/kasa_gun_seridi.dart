// GÜN ŞERİDİ — prototip `DayStrip` (dilim 6, B.6): son 14 günün kasası, kapanmamış gün noktası.
//
// Veri tek aralık sorgusundan gelir ([kasaGunleri]). Şeridin sonundaki takvim düğmesi 14 günden
// eski günlere gider (mevcut `gunTakvimiAc`, C tablosu).

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'kasa_verisi.dart';

const _r22 = BorderRadius.all(Radius.circular(22));
const _kisaGunler = ['Pzt', 'Sal', 'Çar', 'Prş', 'Cum', 'Cmt', 'Paz'];

/// Yatay gün şeridi.
class KasaGunSeridi extends StatelessWidget {
  const KasaGunSeridi({
    super.key,
    required this.gunler,
    required this.secili,
    required this.onSec,
    this.onTakvim,
  });

  /// En yeni (bugün) başta.
  final List<KasaGunu> gunler;
  final DateTime secili;
  final ValueChanged<DateTime> onSec;
  final VoidCallback? onTakvim;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
        children: [
          for (final (i, g) in gunler.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            _GunCipi(gun: g, bugun: i == 0, secili: g.gun == secili, onTap: () => onSec(g.gun)),
          ],
          if (onTakvim != null) ...[
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: 'Takvimden gün seç',
              excludeSemantics: true,
              child: SipDokun(
                onTap: onTakvim,
                radius: _r22,
                child: Container(
                  width: 70,
                  height: 86,
                  decoration: BoxDecoration(color: t.surface, borderRadius: _r22),
                  alignment: Alignment.center,
                  child: SipIcon('CalendarDays', boyut: 20, renk: t.muted),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GunCipi extends StatelessWidget {
  const _GunCipi({
    required this.gun,
    required this.bugun,
    required this.secili,
    required this.onTap,
  });

  final KasaGunu gun;
  final bool bugun;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final g = gun;
    final ust = bugun ? 'Bugün' : _kisaGunler[g.gun.weekday - 1];
    final alt = bugun ? (g.kapali ? 'kapandı' : 'açık') : sipPara(g.nakitKurus);
    final nokta = !bugun && g.kayitVar && !g.kapali;
    return Semantics(
      button: true,
      selected: secili,
      label: bugun ? 'Bugün' : '${g.gun.day} ${_aylar[g.gun.month - 1]}',
      excludeSemantics: true,
      child: SipDokun(
        onTap: onTap,
        radius: _r22,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 70,
          height: 86,
          decoration: BoxDecoration(
            color: secili ? t.hero : t.surface,
            borderRadius: _r22,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(ust,
                  style: SipText.metin(11.5, w: 600).copyWith(
                      color: secili ? Colors.white.withValues(alpha: .6) : t.muted)),
              Text('${g.gun.day}',
                  style: SipText.tutar(20, w: 800)
                      .copyWith(color: secili ? Colors.white : t.ink, height: 1.2)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(alt,
                      style: SipText.tutar(10.5, w: 700)
                          .copyWith(color: secili ? t.butter : t.muted)),
                ),
              ),
              if (nokta) ...[
                const SizedBox(height: 3),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: t.danger, shape: BoxShape.circle),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

const _aylar = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

const _gunAdlari = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

/// Kasa başlığının gün satırı (prototip "27 Kasım Cuma").
String kasaGunBasligi(DateTime g) => '${g.day} ${_aylar[g.month - 1]} ${_gunAdlari[g.weekday - 1]}';
