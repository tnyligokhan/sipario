// YENİ SİPARİŞ KATALOĞUNUN SORGULARI — prototip `Composer` katalog adımı (dilim 4, 2026-12-03).
//
// "Çok satanlar": silinmemiş, iptal edilmemiş siparişlerin satırlarında en çok adet satılan
// ürünler (yerel `order_lines`). "Son siparişi ekle": müşterinin en son siparişinin kalemleri.
// İkisi de yerel veridir, çevrimdışı çalışır.

import 'package:drift/drift.dart';

import '../../data/app_database.dart';

/// En çok satılan ürünlerin kimlikleri, çoktan aza. [sinir] kadar.
Stream<List<String>> watchCokSatanlar(AppDatabase db, {int sinir = 10}) => db
    .customSelect(
      '''
      SELECT l.product_id AS urun, SUM(l.qty) AS adet
        FROM order_lines l
        JOIN orders o ON o.id = l.order_id
       WHERE l.product_id IS NOT NULL AND l.deleted_at IS NULL
         AND o.deleted_at IS NULL AND o.status <> 'cancelled'
       GROUP BY l.product_id
       ORDER BY adet DESC
       LIMIT ?
      ''',
      variables: [Variable<int>(sinir)],
      readsFrom: {db.orderLines, db.orders},
    )
    .watch()
    .map((r) => [for (final s in r) s.read<String>('urun')]);

/// Müşterinin en son siparişinin (iptal dahil değil) katalog kalemleri; yoksa boş.
Future<List<OrderLine>> sonSiparisKalemleri(AppDatabase db, String musteriId) async {
  final son =
      await (db.select(db.orders)
            ..where(
              (o) =>
                  o.customerId.equals(musteriId) &
                  o.deletedAt.isNull() &
                  o.status.isNotValue('cancelled'),
            )
            ..orderBy([(o) => OrderingTerm.desc(o.occurredAt)])
            ..limit(1))
          .getSingleOrNull();
  if (son == null) return const [];
  return (db.select(
    db.orderLines,
  )..where((l) => l.orderId.equals(son.id) & l.deletedAt.isNull() & l.productId.isNotNull())).get();
}

/// kullanıcı id → elindeki açık sipariş sayısı (kontrol penceresindeki "2 açık siparişi var").
Future<Map<String, int>> kisiBasinaAcikSiparis(AppDatabase db) async {
  final sayi = db.orders.id.count();
  final q = db.selectOnly(db.orders)
    ..addColumns([db.orders.assignedUserId, sayi])
    ..where(
      db.orders.status.equals('open') &
          db.orders.deletedAt.isNull() &
          db.orders.assignedUserId.isNotNull(),
    )
    ..groupBy([db.orders.assignedUserId]);
  final r = await q.get();
  return {for (final s in r) s.read(db.orders.assignedUserId)!: s.read(sayi)!};
}
