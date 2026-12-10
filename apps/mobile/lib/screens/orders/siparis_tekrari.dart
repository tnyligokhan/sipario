// SİPARİŞ TEKRARI — bir siparişin kalemlerinden yeni sipariş taslağı.
//
// İki yerden çağrılır: sipariş detayındaki "Tekrarla" ve müşteri detayındaki "Son siparişi
// tekrarla" (dilim 5, prototip `repeatLast`). Prototip tekrarı doğrudan sipariş olarak yazar;
// uygulama taslağı SİPARİŞ FORMUNDA açar (karar, DECISIONS 2026-12-10): fiyat o günden bugüne
// değişmiş ya da ürün satıştan kalkmış olabilir, bayi kaydetmeden önce görmelidir.
//
// Kurallar: GÜNCEL fiyat (müşteriye özel fiyat dahil), satıştan kalkmış ürün atlanır, katalog
// dışı iş aynen kopyalanır.

import 'package:drift/drift.dart' show BooleanExpressionOperators, OrderingTerm;

import '../../data/app_database.dart';
import '../../data/musteri_fiyatlari.dart';
import 'order_musteri_sorgulari.dart' show musteriOku;
import 'order_parts.dart';

/// [o] siparişinin kalemlerinden güncel fiyatlı taslak.
Future<List<LineDraft>> siparisTekrarTaslagi(AppDatabase db, Order o) async {
  final satirlar = await (db.select(
    db.orderLines,
  )..where((l) => l.orderId.equals(o.id) & l.deletedAt.isNull())).get();
  final idler = [for (final l in satirlar) ?l.productId];
  final urunler = await (db.select(
    db.products,
  )..where((p) => p.id.isIn(idler) & p.isActive.equals(true) & p.deletedAt.isNull())).get();
  final musteri = o.customerId == null ? null : await musteriOku(db, o.customerId!);
  final fiyatlar = MusteriFiyatlari.coz(musteri?.productPricesJson);
  final idden = {for (final u in urunler) u.id: u};
  return <LineDraft>[
    for (final l in satirlar)
      if (l.productId == null)
        LineDraft(name: l.productName, unitPriceKurus: l.unitPriceKurus, qty: l.qty)
      else if (idden[l.productId] case final u?)
        LineDraft(
          productId: u.id,
          name: u.name,
          unitPriceKurus: fiyatlar.birimFiyat(u.id, u.unitPriceKurus),
          unit: u.unit,
          qty: l.qty,
        ),
  ];
}

/// Müşterinin tekrarlanabilecek son siparişi: silinmemiş, iptal edilmemiş, en yeni. İptal
/// edilen sipariş "her zamanki" değildir; onu tekrarlamak çoğu zaman yanlış siparişi tekrarlar.
Stream<Order?> watchSonSiparis(AppDatabase db, String customerId) {
  final q = db.select(db.orders)
    ..where((t) =>
        t.customerId.equals(customerId) & t.deletedAt.isNull() & t.status.equals('cancelled').not())
    ..orderBy([(t) => OrderingTerm.desc(t.occurredAt), (t) => OrderingTerm.desc(t.id)])
    ..limit(1);
  return q.watchSingleOrNull();
}
