// SİPARİŞLER EKRANININ YARDIMCI SORGULARI — prototip `OrdersScreen` (docs/tasarim/sipario-v2.html).
//
// Liste satırlarının kendisi `watchOrders`tan gelir (sözleşme, değişmez). Buradakiler yeni
// arayüzün ek ihtiyaçlarıdır: sekme sayaçları (Açık / Teslim / İptal), kartın "Teslim 14:32"
// saati, internete gitmemiş sipariş işareti ve gün seçimindeki "N sipariş" sayıları.
//
// Hepsi yerel veridir, çevrimdışı çalışır.

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../../data/teslim_zamani.dart';
import '../../data/tr_gun.dart';

/// Sekme başlıklarındaki sayılar.
///
/// Açık: kapsamdaki BÜTÜN açık siparişler (dün açılıp teslim edilmemiş olan da işi bekliyor).
/// Teslim: TESLİM günü bugün olanlar; İptal: açıldığı gün bugün olanlar (`gunAni`) — listedeki
/// gün süzgeciyle aynı ölçüt (`watchOrders(gun:)`), yoksa sayaç ile liste ayrışırdı.
class SekmeSayilari {
  const SekmeSayilari({this.acik = 0, this.teslim = 0, this.iptal = 0});

  final int acik;
  final int teslim;
  final int iptal;
}

/// [assignedTo] verilirse (kurye kendi siparişlerine kilitliyse) sayılar da o kapsamdandır: listeyi
/// süzen kapı sayacını da süzer.
Stream<SekmeSayilari> watchSekmeSayilari(
  AppDatabase db, {
  required DateTime gun,
  String? assignedTo,
}) {
  // Gün sınırı Dart'ta (`ayniTrGunIso`) uygulanır; SQL yalnız son üç günle daraltır ki bütün
  // geçmiş her tikte taranmasın. Üç gün: cihaz saati ve +03:00 sınırı için pay.
  final esik = trGunBasiUtc(gun).subtract(const Duration(days: 2)).toIso8601String();
  final q = db.select(db.orders)
    ..where(
      (o) =>
          o.deletedAt.isNull() &
          (o.status.equals('open') |
              o.occurredAt.isBiggerOrEqualValue(esik) |
              o.deliveredAt.isBiggerOrEqualValue(esik)),
    );
  if (assignedTo != null) q.where((o) => o.assignedUserId.equals(assignedTo));
  return q.watch().map((satirlar) {
    var acik = 0, teslim = 0, iptal = 0;
    for (final o in satirlar) {
      if (o.status == 'open') {
        acik++;
      } else if (ayniTrGunIso(o.gunAni, gun)) {
        if (o.status == 'delivered') teslim++;
        if (o.status == 'cancelled') iptal++;
      }
    }
    return SekmeSayilari(acik: acik, teslim: teslim, iptal: iptal);
  });
}

/// müşteri id → açık sipariş sayısı (yeni siparişte "1 açık" işareti).
Stream<Map<String, int>> watchAcikSiparisSayilari(AppDatabase db) {
  final sayi = db.orders.id.count();
  final q = db.selectOnly(db.orders)
    ..addColumns([db.orders.customerId, sayi])
    ..where(db.orders.status.equals('open') &
        db.orders.deletedAt.isNull() &
        db.orders.customerId.isNotNull())
    ..groupBy([db.orders.customerId]);
  return q.watch().map((r) => {for (final s in r) s.read(db.orders.customerId)!: s.read(sayi)!});
}

/// sipariş id → teslim ya da iptal olayının zamanı (ISO). Kartın "Teslim 14:32" yazısı.
///
/// Sipariş satırında teslim zamanı kolonu yok; zaman olay günlüğündedir ve tek doğru kaynak orası.
Stream<Map<String, String>> watchKapanisZamanlari(AppDatabase db) {
  final q = db.selectOnly(db.orderEvents)
    ..addColumns([db.orderEvents.orderId, db.orderEvents.occurredAt])
    ..where(db.orderEvents.eventType.isIn(const ['delivered', 'cancelled']));
  return q.watch().map(
    (satirlar) => {
      for (final r in satirlar) r.read(db.orderEvents.orderId)!: r.read(db.orderEvents.occurredAt)!,
    },
  );
}

/// İnternete henüz gitmemiş (outbox'ta bekleyen) siparişlerin id'leri — kartta bulut işareti.
Stream<Set<String>> watchGonderilmemisSiparisler(AppDatabase db) {
  final q = db.selectOnly(db.outbox, distinct: true)
    ..addColumns([db.outbox.entityId])
    ..where(
      db.outbox.entityType.equals('order') &
          db.outbox.status.isNotValue('acked') &
          db.outbox.entityId.isNotNull(),
    );
  return q.watch().map((r) => {for (final s in r) s.read(db.outbox.entityId)!});
}

/// Gün seçiminin bir hücresi: TR günü ve o gün açılmış (silinmemiş) sipariş sayısı.
class GunHucresi {
  const GunHucresi({required this.gun, required this.siparis});

  final DateTime gun;
  final int siparis;
}

/// Bugünden geriye [gunSayisi] gün (bugün dahil, en yeni önce) ve her günün sipariş sayısı.
Stream<List<GunHucresi>> watchSonGunler(
  AppDatabase db, {
  required DateTime bugun,
  int gunSayisi = 14,
  String? assignedTo,
}) {
  final gunler = [for (var i = 0; i < gunSayisi; i++) bugun.subtract(Duration(days: i))];
  final esik = trGunBasiUtc(gunler.last).subtract(const Duration(days: 1)).toIso8601String();
  final q = db.select(db.orders)
    ..where((o) =>
        o.deletedAt.isNull() &
        (o.occurredAt.isBiggerOrEqualValue(esik) | o.deliveredAt.isBiggerOrEqualValue(esik)));
  if (assignedTo != null) q.where((o) => o.assignedUserId.equals(assignedTo));
  return q.watch().map(
    (satirlar) => [
      for (final g in gunler)
        GunHucresi(gun: g, siparis: satirlar.where((o) => ayniTrGunIso(o.gunAni, g)).length),
    ],
  );
}
