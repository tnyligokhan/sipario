// TARİH ARALIĞI — prototip `RangeBar` + `RangeSheet` (dilim 6 Giderler; dilim 7 Raporlar da
// kullanır). Hazır aralıklar (Bugün · Dün · 7 gün · 14 gün) ve iki dokunuşla özel aralık.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

const _aylar = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

/// TR takvim günleriyle kapalı aralık ([ilk] ≤ [son], ikisi dahil).
@immutable
class TarihAraligi {
  TarihAraligi(DateTime ilk, DateTime son)
      : ilk = DateTime(ilk.year, ilk.month, ilk.day),
        son = DateTime(son.year, son.month, son.day);

  /// Bugünden geriye [gun] gün (bugün dahil).
  factory TarihAraligi.son(DateTime bugun, int gun) =>
      TarihAraligi(bugun.subtract(Duration(days: gun - 1)), bugun);

  final DateTime ilk;
  final DateTime son;

  int get gunSayisi => son.difference(ilk).inDays + 1;

  @override
  bool operator ==(Object other) =>
      other is TarihAraligi && other.ilk == ilk && other.son == son;

  @override
  int get hashCode => Object.hash(ilk, son);

  /// Prototip `rangeLabel`: "Bugün" · "Dün" · "27 Kasım" · "21–27 Kasım" · "28 Ekim–3 Kasım".
  String etiket(DateTime bugun) {
    final b = DateTime(bugun.year, bugun.month, bugun.day);
    String gun(DateTime d) => '${d.day} ${_aylar[d.month - 1]}';
    if (ilk == son) {
      if (ilk == b) return 'Bugün';
      if (ilk == b.subtract(const Duration(days: 1))) return 'Dün';
      return gun(ilk);
    }
    if (ilk.month == son.month && ilk.year == son.year) {
      return '${ilk.day}–${son.day} ${_aylar[son.month - 1]}';
    }
    return '${gun(ilk)}–${gun(son)}';
  }
}

/// Hazır aralık çipleri ve "Özel aralık". [yalnizBugun] true ise (geçmişi görme yetkisi yok)
/// çubuk hiç çizilmez — kalıcı olarak kapalı seçenek göstermek, kapalı bir kapı göstermektir.
class AralikCubugu extends StatelessWidget {
  const AralikCubugu({
    super.key,
    required this.secili,
    required this.bugun,
    required this.onSec,
  });

  final TarihAraligi secili;
  final DateTime bugun;
  final ValueChanged<TarihAraligi> onSec;

  @override
  Widget build(BuildContext context) {
    final dun = bugun.subtract(const Duration(days: 1));
    final hazir = [
      ('Bugün', TarihAraligi(bugun, bugun)),
      ('Dün', TarihAraligi(dun, dun)),
      ('7 gün', TarihAraligi.son(bugun, 7)),
      ('14 gün', TarihAraligi.son(bugun, 14)),
    ];
    final ozel = !hazir.any((h) => h.$2 == secili);
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
        children: [
          for (final (etiket, aralik) in hazir) ...[
            SipCip(etiket: etiket, secili: secili == aralik, onTap: () => onSec(aralik)),
            const SizedBox(width: 8),
          ],
          SipCip(
            etiket: ozel ? secili.etiket(bugun) : 'Özel aralık',
            ikon: 'CalendarRange',
            secili: ozel,
            onTap: () async {
              final yeni = await aralikSecimiAc(context, bugun: bugun, secili: secili);
              if (yeni != null) onSec(yeni);
            },
          ),
        ],
      ),
    );
  }
}

/// Özel aralık penceresi: ay ızgarası, iki dokunuş (başlangıç → bitiş). Gelecek seçilemez.
Future<TarihAraligi?> aralikSecimiAc(
  BuildContext context, {
  required DateTime bugun,
  required TarihAraligi secili,
}) =>
    sipSheet<TarihAraligi>(
      context,
      baslik: 'Tarih aralığı',
      govde: (ctx) => _AralikTakvimi(bugun: bugun, secili: secili),
    );

class _AralikTakvimi extends StatefulWidget {
  const _AralikTakvimi({required this.bugun, required this.secili});

  final DateTime bugun;
  final TarihAraligi secili;

  @override
  State<_AralikTakvimi> createState() => _AralikTakvimiState();
}

class _AralikTakvimiState extends State<_AralikTakvimi> {
  late DateTime _ay = DateTime(widget.secili.son.year, widget.secili.son.month);
  late DateTime _ilk = widget.secili.ilk;
  late DateTime _son = widget.secili.son;
  bool _bitisBekleniyor = false;

  void _dokun(DateTime g) => setState(() {
        if (!_bitisBekleniyor) {
          _ilk = _son = g;
          _bitisBekleniyor = true;
        } else {
          if (g.isBefore(_ilk)) {
            _son = _ilk;
            _ilk = g;
          } else {
            _son = g;
          }
          _bitisBekleniyor = false;
        }
      });

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final bugun = DateTime(widget.bugun.year, widget.bugun.month, widget.bugun.day);
    final ilkGun = DateTime(_ay.year, _ay.month);
    final gunSayisi = DateTime(_ay.year, _ay.month + 1, 0).day;
    final bosluk = ilkGun.weekday - 1;
    final sonrakiAyVar = DateTime(_ay.year, _ay.month + 1).isBefore(bugun.add(const Duration(days: 1)));
    final aralik = TarihAraligi(_ilk, _son);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SipIkonButon(
              ikon: 'ChevronLeft',
              etiket: 'Önceki ay',
              cap: 40,
              onTap: () => setState(() => _ay = DateTime(_ay.year, _ay.month - 1)),
            ),
            Expanded(
              child: Text('${_aylar[_ay.month - 1]} ${_ay.year}',
                  textAlign: TextAlign.center, style: SipText.metin(16, w: 800)),
            ),
            SipIkonButon(
              ikon: 'ChevronRight',
              etiket: 'Sonraki ay',
              cap: 40,
              onTap: sonrakiAyVar
                  ? () => setState(() => _ay = DateTime(_ay.year, _ay.month + 1))
                  : null,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            _bitisBekleniyor ? 'Bitiş gününü seçin' : 'Başlangıç gününü seçin',
            textAlign: TextAlign.center,
            style: SipText.metin(12.5, w: 600).copyWith(color: t.muted),
          ),
        ),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: 1.1,
          children: [
            for (final g in const ['Pzt', 'Sal', 'Çar', 'Prş', 'Cum', 'Cmt', 'Paz'])
              Center(
                child: Text(g, style: SipText.metin(11.5, w: 700).copyWith(color: t.faint)),
              ),
            for (var i = 0; i < bosluk; i++) const SizedBox.shrink(),
            for (var d = 1; d <= gunSayisi; d++)
              () {
                final g = DateTime(_ay.year, _ay.month, d);
                final gecerli = !g.isAfter(bugun);
                final uc = g == _ilk || g == _son;
                final icinde = !g.isBefore(_ilk) && !g.isAfter(_son);
                return SipDokun(
                  onTap: gecerli ? () => _dokun(g) : null,
                  radius: SipRadius.br14,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: uc
                          ? t.hero
                          : icinde
                              ? t.butter.withValues(alpha: .6)
                              : null,
                      borderRadius: SipRadius.br14,
                    ),
                    child: Text('$d',
                        style: SipText.tutar(14, w: 700).copyWith(
                            color: uc
                                ? Colors.white
                                : gecerli
                                    ? t.ink
                                    : t.faint.withValues(alpha: .5))),
                  ),
                );
              }(),
          ],
        ),
        const SizedBox(height: SipSpace.x3),
        SipButon(
          etiket: '${aralik.etiket(bugun)} aralığını göster',
          onTap: () => Navigator.of(context).pop(aralik),
        ),
      ],
    );
  }
}
