// Sipariş LİSTESİNİN eylemleri — harita, kurye süzgeci, satırın kurye çipi, sıralama seçimi ve
// elle sıranın kalıcı yazımı. CSS `.ust-sirala` + araç şeridi.
//
// NEDEN AYRI DOSYA: `order_list_screen.dart` 565 satıra çıkmıştı (500 satır kuralı).
// `order_detail_eylemler.dart` ile aynı sınır: ekran DURUM tutar (seçili sekme, süzgeç, sıra
// kipi) ve akışları birleştirir; buradaki her fonksiyon ise sheet açar, kapıları uygular ve
// sonucu DÖNDÜRÜR — hiçbiri `setState` çağırmaz, ekranın alanlarını görmez. Böylece kapıların
// (kapalı sipariş, salt-okunur kip, aday yokluğu) tek bir yeri olur.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/order_repository.dart';
import '../../theme/components/overlays.dart';
import 'order_queries.dart';
import 'kuryeye_ver_sheet.dart';
import 'siparis_detay_kartlari.dart' show yonelme;
import 'siparis_harita.dart';

/// Kurye süzgecinin seçimi: [id] null = "tümü" (süzme yok). [ad] üst başlıkta yazılır ve
/// kimliğiyle BİRLİKTE döner — ekran adı ayrıca sorgulamak zorunda kalmasın.
class KuryeSuzgecSecimi {
  const KuryeSuzgecSecimi({this.id, this.ad});
  final String? id;
  final String? ad;
}

/// Harita ekranı — açık siparişlerin durakları, rota sırasında numaralı. "Oto Sırala" ORADA
/// durur; dönen `true`, orada sıra yazıldığını söyleyen SİNYALDİR.
///
/// Oto sıralamadan sonra liste ELLE kipine ALINMAZ (2026-08-01 kullanıcı şikâyeti: "oto
/// sıralamadan sonra tekrar elle sıralama alanı geliyor, mantıksız"). Kullanıcı sonucu
/// görmek istiyordu, düzenlemek değil; `rota` kipi aynı sırayı tutamaçsız gösterir ve ince
/// ayar isteyen Sırala → "Elle sırala"yı kendisi seçer.
Future<bool> siparisHaritasiAc(
  BuildContext context, {
  required AppDatabase db,
  required bool writable,
  required bool canAssign,
}) async {
  final otoYapildi = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      builder: (_) => SiparisHaritaEkrani(db: db, writable: writable, canAssign: canAssign),
    ),
  );
  return otoYapildi == true;
}

/// Satırın kurye çipi: kapılar → sheet → atama → toast. Ekran durumu tutmaz; atama `assign`
/// olayıyla yazılır ve liste akışı sonucu kendiliğinden gösterir.
///
/// Kapılar SESSİZ DEĞİL: kapalı siparişte ve salt-okunur kipte dokunuş YUTULMAZ, nedeni söylenir
/// (tasarım s-siparisler.jsx:24).
Future<void> siparisKuryesiniDegistir(
  BuildContext context, {
  required AppDatabase db,
  required OrderListItem item,
  required bool writable,

  /// "Hepsini ver": pencerede önceden işaretli gelen diğer kuryesiz siparişler.
  Set<String> onceden = const {},
}) async {
  if (item.order.status != 'open') {
    SipToast.goster(context, 'Kapalı siparişte kurye değiştirilemez');
    return;
  }
  if (!writable) {
    SipToast.goster(context, 'Aboneliğiniz sona erdiği için görevli atanamıyor');
    return;
  }
  // ATAMA HEDEFLERİ: kuryeler değil TÜM aktif personel (2026-08-20; gerekçe `team.dart`).
  // Pencere prototip `AssignSheet` (2026-12-03): semt önerisi, toplu seçim, geri alma.
  final veri = await AtamaVerisi.oku(db, item);
  if (!context.mounted) return;
  if (veri.kisiler.isEmpty) {
    SipToast.goster(context, 'Atanacak aktif personel yok');
    return;
  }
  final sonuc = await kuryeyeVerSheetAc(context, db: db, veri: veri, onceden: onceden);
  if (sonuc == null || !context.mounted) return;
  final ad = sonuc.ad;
  final adet = sonuc.adet > 1 ? '${sonuc.adet} sipariş ' : '';
  SipToast.goster(
    context,
    ad == null
        ? 'Sipariş geri alındı'
        : ad == 'Siz'
        ? '${adet.isEmpty ? 'Sipariş ' : adet}sizde'
        : '$adet${yonelme(ad.trim().split(RegExp(r'\s+')).first)} verildi',
  );
}

/// Elle sıranın KALICI yazımı. Yazma yolu repo → olay → outbox; `sort_index` yalnız türetilmiş
/// önbellektir. Yalnız DEĞİŞEN satırlar yazılır ([elleSiraYazimi]).
Future<void> elleSirayiYaz(AppDatabase db, List<OrderListItem> yeniSira) async {
  final repo = OrderRepository(db);
  for (final girdi in elleSiraYazimi(yeniSira).entries) {
    await repo.setSortIndex(girdi.key, girdi.value);
  }
}
