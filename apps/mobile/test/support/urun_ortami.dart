// ÜRÜN TESTLERİNİN FİKSTÜRÜ — bellek içi veritabanı + kayıtlı ürün + giden kutusu olayının okunması
// + ürünlü sipariş (bugünkü satış ve açık sipariş sayıları için).

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/product_repository.dart';

class UrunOrtami {
  UrunOrtami() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;

  late final ProductRepository repo = ProductRepository(db);

  Future<String> ekle(String ad, {int kurus = 4500, String? kategori}) =>
      repo.create(name: ad, unitPriceKurus: kurus, kategori: kategori);

  /// [urunId]'den [adet] taşıyan bir sipariş açar; [teslim] ise nakit teslim eder.
  Future<String> siparis(String urunId, int adet, {bool teslim = false}) async {
    final u = await oku(urunId);
    final orders = OrderRepository(db);
    final id = await orders.create(lines: [
      LineInput(productId: u.id, productName: u.name, unitPriceKurus: u.unitPriceKurus, qty: adet),
    ]);
    if (teslim) await orders.deliver(id, paymentType: 'cash');
    return id;
  }

  Future<Product> oku(String id) =>
      (db.select(db.products)..where((t) => t.id.equals(id))).getSingle();

  /// Ürün için giden kutusuna yazılan SON olay (op + çözülmüş yük).
  Future<({String op, Map<String, dynamic> yuk})> sonOlay(String id) async {
    final satirlar = await (db.select(db.outbox)
          ..where((t) => t.entityType.equals('product') & t.entityId.equals(id)))
        .get();
    final son = satirlar.last;
    return (op: son.op, yuk: jsonDecode(son.payload) as Map<String, dynamic>);
  }

  Future<void> kapat() => db.close();
}
