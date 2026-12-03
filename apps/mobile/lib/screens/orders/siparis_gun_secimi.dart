// GEÇMİŞ GÜN — prototip `PastDaySheet` + `PastDayList` (docs/tasarim/sipario-v2.html).
//
// Siparişler başlığındaki takvim düğmesi "Gün seçin" penceresini açar: bugün ve önceki on üç
// gün, her biri o gün açılmış sipariş sayısıyla. Geçmiş bir gün seçilince ekran o günün yalnız
// görüntüleme listesine döner (teslim ve iptaller, ciro); "Bugüne dön" geri getirir.
//
// Geçmiş günlere gezinme yetkiye bağlıdır (`gecmisTeslimatlariGorme`): kapalıysa takvim düğmesi
// hiç çizilmez (ekran kararı).

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'order_bicim.dart';
import 'order_queries.dart' show OrderListItem;
import 'siparis_liste_sorgulari.dart';

const List<String> _gunKisa = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
const List<String> _gunUzun = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];
const List<String> _aylar = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

/// "Dün" / "Çarşamba, 25 Kasım" — başlığın üst satırı ve geçmiş gün kartı.
String gunEtiketi(DateTime gun, DateTime bugun) {
  final fark = DateTime(
    bugun.year,
    bugun.month,
    bugun.day,
  ).difference(DateTime(gun.year, gun.month, gun.day)).inDays;
  if (fark == 0) return 'Bugün';
  if (fark == 1) return 'Dün';
  return '${_gunUzun[gun.weekday - 1]}, ${gun.day} ${_aylar[gun.month - 1]}';
}

/// "Gün seçin" penceresi. Seçilen TR gününü döner (bugün seçilirse bugün); kapatılırsa null.
Future<DateTime?> gunSecimiAc(
  BuildContext context, {
  required AppDatabase db,
  required DateTime bugun,
  required DateTime secili,
  String? assignedTo,
}) {
  final akis = watchSonGunler(db, bugun: bugun, assignedTo: assignedTo);
  return sipSheet<DateTime>(
    context,
    baslik: 'Gün seçin',
    govde: (ctx) => StreamBuilder<List<GunHucresi>>(
      stream: akis,
      builder: (ctx, snap) {
        final gunler =
            snap.data ??
            [
              for (var i = 0; i < 14; i++)
                GunHucresi(gun: bugun.subtract(Duration(days: i)), siparis: 0),
            ];
        return GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.1,
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            for (final (i, h) in gunler.indexed)
              _GunHucresi(
                hucre: h,
                bugunMu: i == 0,
                secili: DateUtils.isSameDay(h.gun, secili),
                onTap: () => Navigator.of(ctx).pop(h.gun),
              ),
          ],
        );
      },
    ),
  );
}

class _GunHucresi extends StatelessWidget {
  const _GunHucresi({
    required this.hucre,
    required this.bugunMu,
    required this.secili,
    required this.onTap,
  });

  final GunHucresi hucre;
  final bool bugunMu;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final yazi = secili ? Colors.white : t.ink;
    return Semantics(
      selected: secili,
      child: SipDokun(
        onTap: onTap,
        zemin: secili ? t.hero : t.bg,
        radius: SipRadius.br20,
        olcekle: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              bugunMu ? 'Bugün' : _gunKisa[hucre.gun.weekday - 1],
              style: SipText.metin(
                11.5,
                w: 600,
              ).copyWith(color: secili ? Colors.white.withValues(alpha: 0.6) : t.muted),
            ),
            Text('${hucre.gun.day}', style: SipText.tutar(19, w: 800).copyWith(color: yazi)),
            if (!bugunMu)
              Text(
                '${hucre.siparis} sipariş',
                style: SipText.tutar(10.5, w: 700).copyWith(color: secili ? t.butter : t.faint),
              ),
          ],
        ),
      ),
    );
  }
}

/// Geçmiş günün yalnız görüntüleme listesi: siyah gün kartı, özet satırı, sipariş satırları.
class GecmisGunListesi extends StatelessWidget {
  const GecmisGunListesi({
    super.key,
    required this.etiket,
    required this.siparisler,
    required this.kalemler,
    required this.kuryeAdi,
    required this.onBugune,
    required this.onAc,
  });

  final String etiket;

  /// O gün açılmış, açık olmayan (teslim ya da iptal) siparişler.
  final List<OrderListItem> siparisler;
  final String Function(OrderListItem) kalemler;
  final String? Function(OrderListItem) kuryeAdi;
  final VoidCallback onBugune;
  final ValueChanged<OrderListItem> onAc;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final teslim = [
      for (final o in siparisler)
        if (o.order.status == 'delivered') o,
    ];
    final iptal = siparisler.length - teslim.length;
    final ciro = teslim.fold(0, (s, o) => s + o.order.totalKurus);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.hero,
            borderRadius: const BorderRadius.all(Radius.circular(22)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const SipIcon('CalendarDays', boyut: 18, renk: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(etiket, style: SipText.metin(15, w: 800).copyWith(color: Colors.white)),
                    Text(
                      'Geçmiş gün · yalnız görüntüleme',
                      style: SipText.metin(
                        12.5,
                      ).copyWith(color: Colors.white.withValues(alpha: 0.6)),
                    ),
                  ],
                ),
              ),
              SipButon(
                etiket: 'Bugüne dön',
                tur: SipButonTuru.butter,
                yukseklik: SipButonBoy.kucuk,
                genisle: false,
                yatayPadding: 14,
                onTap: onBugune,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${teslim.length} teslim${iptal > 0 ? ' · $iptal iptal' : ''}',
                  style: SipText.tutar(13, w: 600).copyWith(color: t.muted),
                ),
              ),
              Text(
                '${sipPara(ciro)} ciro',
                style: SipText.tutar(13, w: 700).copyWith(color: t.ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (siparisler.isEmpty)
          const SipKart(
            child: SipBosDurum(ikon: 'ClipboardList', baslik: 'Bu gün sipariş yok'),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: SipRadius.br24,
              boxShadow: t.koyu ? null : SipGolge.soft,
            ),
            child: Column(
              children: [
                for (final (i, o) in siparisler.indexed) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                  _GecmisSatir(item: o, alt: _altSatir(o), onTap: () => onAc(o)),
                ],
              ],
            ),
          ),
      ],
    );
  }

  String _altSatir(OrderListItem o) {
    final iptalMi = o.order.status == 'cancelled';
    final parcalar = [
      kalemler(o),
      saatBicimi(o.order.occurredAt),
      if (iptalMi)
        'iptal'
      else ...[
        if (kuryeAdi(o) != null) kuryeAdi(o)!,
        if (o.order.paymentType != null) odemeTipiEtiketi(o.order.paymentType!),
      ],
    ];
    return parcalar.where((p) => p.isNotEmpty).join(' · ');
  }
}

class _GecmisSatir extends StatelessWidget {
  const _GecmisSatir({required this.item, required this.alt, required this.onTap});

  final OrderListItem item;
  final String alt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final iptal = item.order.status == 'cancelled';
    return SipDokun(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.customerName ?? 'Tezgâh satışı',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(14.5, w: 700).copyWith(
                    color: iptal ? t.faint : t.ink,
                    decoration: iptal ? TextDecoration.lineThrough : null,
                    decorationColor: t.faint,
                  ),
                ),
                Text(
                  alt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.tutar(12, w: 500).copyWith(color: t.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            sipPara(item.order.totalKurus),
            style: SipText.tutar(14, w: 800).copyWith(color: iptal ? t.faint : t.ink),
          ),
        ],
      ),
    );
  }
}
