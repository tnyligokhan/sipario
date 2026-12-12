// GÜN ŞERİDİ — prototip `DayStrip` (Kasa yeniden tasarımı, 2026-12-12): bugün ve son 6 gün,
// rahat kutular, yana kayar. Daha eskisi başlıktaki takvim düğmesinden seçilir (`gunTakvimiAc`).
//
// Kapatılmamış geçmiş gün mercan zeminli ve üstünde "Açık" rozetiyle çizilir; bugün kapandıysa
// sağ üstte kilit durur. Veri tek aralık sorgusundan gelir ([kasaGunleri]).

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
  });

  /// En yeni (bugün) başta.
  final List<KasaGunu> gunler;
  final DateTime secili;
  final ValueChanged<DateTime> onSec;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.fromLTRB(SipSpace.govde, 10, SipSpace.govde, 4),
        children: [
          for (final (i, g) in gunler.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            _GunKutusu(gun: g, bugun: i == 0, secili: g.gun == secili, onTap: () => onSec(g.gun)),
          ],
        ],
      ),
    );
  }
}

class _GunKutusu extends StatelessWidget {
  const _GunKutusu({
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
    final acik = !g.kapali;
    // UYARI yalnız GEÇMİŞTE ve hareketi olan günde: kaydı olmayan gün kapatılacak bir şey taşımaz.
    final uyari = !bugun && g.kayitVar && acik;
    final ust = bugun ? 'Bugün' : _kisaGunler[g.gun.weekday - 1];
    final ustRenk = secili ? Colors.white.withValues(alpha: .6) : uyari ? t.danger : t.muted;
    final altRenk = secili ? t.butter : uyari ? t.danger : t.muted;
    final durum = bugun ? (acik ? ', gün açık' : ', gün kapandı') : (uyari ? ', kapatılmadı' : '');
    return Semantics(
      button: true,
      selected: secili,
      label: bugun ? 'Bugün' : '${g.gun.day} ${_aylar[g.gun.month - 1]}',
      value: '${sipPara(g.nakitKurus)}$durum',
      excludeSemantics: true,
      child: SipDokun(
        onTap: onTap,
        radius: _r22,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 76,
              height: 88,
              decoration: BoxDecoration(
                color: secili
                    ? t.hero
                    : uyari
                        ? t.danger.withValues(alpha: .1)
                        : t.surface,
                borderRadius: _r22,
                border: !secili && uyari
                    ? Border.all(color: t.danger.withValues(alpha: .4), width: 2)
                    : null,
                boxShadow: !secili && !uyari && !t.koyu ? SipGolge.soft : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 4,
                children: [
                  Text(ust, style: SipText.metin(11.5, w: 600).copyWith(color: ustRenk, height: 1)),
                  Text('${g.gun.day}',
                      style: SipText.tutar(21, w: 800)
                          .copyWith(color: secili ? Colors.white : t.ink, height: 1)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(sipPara(g.nakitKurus),
                          style: SipText.tutar(11, w: 700).copyWith(color: altRenk, height: 1)),
                    ),
                  ),
                ],
              ),
            ),
            if (uyari)
              Positioned(
                top: -8,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.danger, borderRadius: SipRadius.brHap),
                    child: Text('Açık',
                        style: SipText.metin(10, w: 800).copyWith(color: Colors.white, height: 1)),
                  ),
                ),
              ),
            if (bugun && !acik)
              Positioned(
                top: 10,
                right: 10,
                child: SipIcon('Lock', boyut: 11, kalinlik: 2.6, renk: secili ? t.butter : t.ok),
              ),
          ],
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
