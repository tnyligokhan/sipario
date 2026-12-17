// ÜRÜN SAYILARI — Ürünler ekranındaki "N satıldı" rozeti ve ürün penceresindeki "Bugün N adet
// satıldı, M açık siparişte" satırı (dilim 8, prototip ProductsPage / ProductSheet).
//
// "Satıldı" BUGÜN TESLİM EDİLEN siparişlerin satırlarıdır (Kasa'nın ciro tanımıyla aynı gün ve
// durum). Sorgu gün penceresiyle `idx_orders_occurred` üzerinden daraltılır, kesin gün sınırı
// `datetime()` ile ayrıca uygulanır; satırlar `idx_order_lines_order` ile bulunur.

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../kasa/kasa_verisi.dart' show kasaGunSiniri;

const _bugunTeslimSatirlari = '''
  FROM orders o
  JOIN order_lines l ON l.order_id = o.id
 WHERE o.deleted_at IS NULL AND l.deleted_at IS NULL AND o.status = 'delivered'
   AND COALESCE(o.delivered_at, o.occurred_at) >= ? AND COALESCE(o.delivered_at, o.occurred_at) < ?
   AND datetime(COALESCE(o.delivered_at, o.occurred_at)) >= datetime(?) AND datetime(COALESCE(o.delivered_at, o.occurred_at)) < datetime(?)
''';

List<Variable<String>> _gunDegiskenleri(DateTime gun) {
  final p = gunPenceresi(gun);
  final s = kasaGunSiniri(gun);
  return [
    Variable<String>(p.alt),
    Variable<String>(p.ust),
    Variable<String>(s.bas),
    Variable<String>(s.son),
  ];
}

/// Ürün kimliği → bugün teslim edilen adet.
Stream<Map<String, int>> watchBugunSatilanlar(AppDatabase db, DateTime gun) => db
    .customSelect(
      'SELECT l.product_id AS pid, SUM(l.qty) AS adet $_bugunTeslimSatirlari'
      ' AND l.product_id IS NOT NULL GROUP BY l.product_id',
      variables: _gunDegiskenleri(gun),
      readsFrom: {db.orders, db.orderLines},
    )
    .watch()
    .map((satirlar) => {
          for (final r in satirlar) r.read<String>('pid'): r.read<int>('adet'),
        });

/// Bir ürünün bugünkü satışı ve içinde geçtiği açık sipariş sayısı.
Future<({int satilan, int acikSiparis})> urunKullanimi(
  AppDatabase db,
  String urunId,
  DateTime gun,
) async {
  final satilan = await db.customSelect(
    'SELECT COALESCE(SUM(l.qty), 0) AS adet $_bugunTeslimSatirlari AND l.product_id = ?',
    variables: [..._gunDegiskenleri(gun), Variable<String>(urunId)],
    readsFrom: {db.orders, db.orderLines},
  ).getSingle();
  final acik = await db.customSelect(
    '''
    SELECT COUNT(DISTINCT o.id) AS n
      FROM orders o
      JOIN order_lines l ON l.order_id = o.id
     WHERE o.deleted_at IS NULL AND l.deleted_at IS NULL AND o.status = 'open'
       AND l.product_id = ?
    ''',
    variables: [Variable<String>(urunId)],
    readsFrom: {db.orders, db.orderLines},
  ).getSingle();
  return (satilan: satilan.read<int>('adet'), acikSiparis: acik.read<int>('n'));
}
