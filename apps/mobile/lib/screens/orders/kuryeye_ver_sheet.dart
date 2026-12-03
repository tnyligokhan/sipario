// KURYEYE VER — prototip `AssignSheet` (docs/tasarim/sipario-v2.html, dilim 3c).
//
// Üstte siparişin özeti; "Kim götürecek" altında her kişi: elindeki açık sipariş sayısı ve kaçının
// bu siparişle AYNI SEMTTE olduğu ("2 tanesi aynı semtte"), en uygun olana "Öneri". En altta
// "Ben götürürüm". Kuryesi olmayan diğer açık siparişler isteğe bağlı işaretlenip aynı kişiye
// toplu verilir ("Hepsini ver" bu listeyi önceden işaretli açar). Alt düğme "Mert'e ver · 3 sipariş
// · ₺720"; sipariş zaten birindeyse "Kuryeden geri al" / "Üzerimden al".
//
// Semt = müşterinin birincil adresindeki bölge (`customer_addresses.region`). Veriler pencere
// açılırken bir kez okunur; atama `assign` / `unassign` olaylarıyla yazılır.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/order_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'kuryeye_ver_verisi.dart';
import 'order_queries.dart';
import 'siparis_detay_kartlari.dart' show yonelme;

export 'kuryeye_ver_verisi.dart';

part 'kuryeye_ver_satirlari.dart';

/// Pencereyi açar ve seçimi YAZAR. Dönüş: atanan kişinin adı ve sipariş sayısı (toast için);
/// geri alındıysa ad `null`; vazgeçildiyse `null` döner.
Future<({String? ad, int adet})?> kuryeyeVerSheetAc(
  BuildContext context, {
  required AppDatabase db,
  required AtamaVerisi veri,
  Set<String> onceden = const {},
}) async {
  final s = veri.siparis;
  final digerIdler = {for (final o in veri.kuryesizDigerleri()) o.order.id};
  final secim = AtamaSecimi(
    kime:
        s.order.assignedUserId ??
        veri.oneri() ??
        veri.siraliKisiler().firstOrNull?.id ??
        veri.benId,
    ekler: {
      for (final id in onceden)
        if (digerIdler.contains(id)) id,
    },
  );
  final sonuc = await sipSheet<({String? ad, int adet, List<String> idler, String? kime})>(
    context,
    baslik: s.order.assignedUserId == null ? 'Kuryeye ver' : 'Kim götürecek',
    tam: true,
    govde: (ctx) => ListenableBuilder(
      listenable: secim,
      builder: (ctx, _) => _Govde(veri: veri, secim: secim),
    ),
    altBolum: (ctx) => ListenableBuilder(
      listenable: secim,
      builder: (ctx, _) => _AltBolum(veri: veri, secim: secim),
    ),
  );
  // Seçim BURADA ATILMAZ: pencere kapanma animasyonu sürerken gövde hâlâ çizilir ve seçimi dinler;
  // erken dispose "used after being disposed" hatası verir (testte yakalandı). Nesne pencereyle
  // birlikte erişilmez olur ve çöpe gider.
  if (sonuc == null) return null;
  final repo = OrderRepository(db);
  for (final id in sonuc.idler) {
    sonuc.kime == null ? await repo.unassign(id) : await repo.assign(id, sonuc.kime!);
  }
  return (ad: sonuc.ad, adet: sonuc.adet);
}

class _Govde extends StatelessWidget {
  const _Govde({required this.veri, required this.secim});

  final AtamaVerisi veri;
  final AtamaSecimi secim;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final s = veri.siparis;
    final oneri = veri.oneri();
    final digerleri = veri.kuryesizDigerleri();
    final benimkiler = veri.benId == null ? 0 : veri.elindekiler(veri.benId!).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: t.bg, borderRadius: SipRadius.br20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.customerName ?? 'Tezgâh satışı',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(15, w: 700).copyWith(color: t.ink),
                    ),
                    Text(
                      veri.kalemler(s),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(12.5).copyWith(color: t.muted),
                    ),
                    if (s.order.customerId != null &&
                        veri.adresler[s.order.customerId]?.tamMetin != null)
                      Text(
                        veri.adresler[s.order.customerId]!.tamMetin,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(12.5).copyWith(color: t.faint),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    sipPara(s.order.totalKurus),
                    style: SipText.tutar(15, w: 800).copyWith(color: t.ink),
                  ),
                  Text(
                    [
                      if (s.order.code != null) '#${s.order.code}',
                      gecenSure(s.order.occurredAt),
                    ].join(' · '),
                    style: SipText.tutar(12, w: 500).copyWith(color: t.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _baslik(context, 'Kim götürecek'),
        const SizedBox(height: 8),
        for (final k in veri.siraliKisiler()) ...[
          _KisiSatiri(
            ad: k.name,
            alt: _kisiAlt(k),
            secili: secim.kime == k.id,
            oneri: oneri == k.id,
            suAnda: s.order.assignedUserId == k.id ? 'Şu an onda' : null,
            onTap: () => secim.sec(k.id),
          ),
          const SizedBox(height: 8),
        ],
        if (veri.benId != null)
          _KisiSatiri(
            ad: 'Ben götürürüm',
            alt: benimkiler > 0
                ? 'Sizde $benimkiler açık sipariş var'
                : 'Teslimi siz yaparsınız, kasaya siz yazılırsınız',
            secili: secim.kime == veri.benId,
            oneri: false,
            suAnda: s.order.assignedUserId == veri.benId ? 'Şu an sizde' : null,
            onTap: () => secim.sec(veri.benId!),
          ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SipIcon(secim.kime == veri.benId ? 'Info' : 'BellRing', boyut: 15, renk: t.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  secim.kime == veri.benId
                      ? 'Hemen çıkıyorsanız atamaya gerek yok, kapıda doğrudan teslim et deyin'
                      : 'Kuryenin telefonuna bildirim gider, sipariş listesinin sonuna eklenir. '
                            'Sahadaysa yolundaki teslimleri bitirince alır',
                  style: SipText.metin(12.5, w: 500).copyWith(color: t.muted),
                ),
              ),
            ],
          ),
        ),
        if (digerleri.isNotEmpty) ...[
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _baslik(context, 'Kuryesi olmayan diğer siparişler')),
              Text('İsteğe bağlı', style: SipText.metin(12, w: 600).copyWith(color: t.faint)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: SipRadius.br20,
              border: Border.all(color: t.line),
            ),
            child: Column(
              children: [
                for (final o in digerleri)
                  _EkSatir(
                    ad: o.customerName ?? 'Tezgâh satışı',
                    alt: [
                      veri.bolge(o) ?? (veri.adresler[o.order.customerId]?.metin ?? ''),
                      if (veri.ayniSemt(o)) 'aynı semt',
                      gecenSure(o.order.occurredAt),
                    ].where((p) => p.isNotEmpty).join(' · '),
                    tutar: o.order.totalKurus,
                    secili: secim.ekler.contains(o.order.id),
                    onTap: () => secim.ekDegistir(o.order.id),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _kisiAlt(User k) {
    final el = veri.elindekiler(k.id);
    if (el.isEmpty) return 'Elinde sipariş yok';
    final ayni = el.where(veri.ayniSemt).length;
    if (ayni > 0) {
      final ek = ayni == el.length
          ? (ayni == 1 ? 'aynı semtte' : 'hepsi aynı semtte')
          : '$ayni tanesi aynı semtte';
      return '${el.length} açık sipariş · $ek';
    }
    final bolgeler = {for (final o in el) ?veri.bolge(o)};
    return bolgeler.isEmpty
        ? '${el.length} açık sipariş'
        : '${el.length} açık sipariş · ${bolgeler.join(', ')}';
  }

  Widget _baslik(BuildContext context, String metin) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Text(metin, style: SipText.metin(13, w: 700).copyWith(color: context.sip.muted)),
  );
}

class _AltBolum extends StatelessWidget {
  const _AltBolum({required this.veri, required this.secim});

  final AtamaVerisi veri;
  final AtamaSecimi secim;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final s = veri.siparis;
    final mevcut = s.order.assignedUserId;
    final ben = secim.kime != null && secim.kime == veri.benId;
    final idler = [s.order.id, ...secim.ekler];
    final toplam =
        veri.acik
            .where((o) => secim.ekler.contains(o.order.id))
            .fold(0, (a, o) => a + o.order.totalKurus) +
        s.order.totalKurus;
    final degismedi = mevcut == secim.kime && secim.ekler.isEmpty;
    String? ad;
    for (final k in veri.kisiler) {
      if (k.id == secim.kime) ad = k.name;
    }
    final kisa = (ad ?? 'Kurye').trim().split(RegExp(r'\s+')).first;
    final etiket = ben
        ? (degismedi ? 'Zaten sizde' : 'Ben götürüyorum')
        : (degismedi ? 'Zaten $kisa götürüyor' : '${yonelme(kisa)} ver');
    final onTap = secim.kime == null || degismedi
        ? null
        : () => Navigator.of(
            context,
          ).pop((ad: ben ? 'Siz' : ad, adet: idler.length, idler: idler, kime: secim.kime));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          enabled: onTap != null,
          label: etiket,
          excludeSemantics: true,
          child: SipDokun(
            onTap: onTap,
            zemin: onTap == null ? t.ink.withValues(alpha: 0.08) : t.hero,
            radius: SipRadius.brHap,
            padding: const EdgeInsets.fromLTRB(24, 0, 8, 0),
            child: SizedBox(
              height: 60,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          etiket,
                          style: SipText.metin(
                            15.5,
                            w: 800,
                          ).copyWith(color: onTap == null ? t.faint : Colors.white),
                        ),
                        Text(
                          '${idler.length} sipariş · ${sipPara(toplam)}',
                          style: SipText.tutar(12, w: 500).copyWith(
                            color: onTap == null ? t.faint : Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: onTap == null ? t.ink.withValues(alpha: 0.06) : t.butter,
                      shape: BoxShape.circle,
                    ),
                    child: SipIcon(
                      ben ? 'UserRound' : 'Moped',
                      boyut: 19,
                      kalinlik: 2.4,
                      renk: onTap == null ? t.faint : t.butterInk,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (mevcut != null)
          SipMetinButon(
            etiket: mevcut == veri.benId ? 'Üzerimden al' : 'Kuryeden geri al',
            onTap: () =>
                Navigator.of(context).pop((ad: null, adet: 1, idler: [s.order.id], kime: null)),
          ),
      ],
    );
  }
}
