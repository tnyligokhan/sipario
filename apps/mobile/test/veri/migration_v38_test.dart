import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/repo/product_repository.dart';

import '../support/migration_yardimcilari.dart';

/// v37→v38 — ÜRÜN KATEGORİSİ (`products.category`, 2026-12-15, dilim 8).
///
/// BEDELİ: ürün yazımı ve senkron çekme kolonu okur; eksik kalırsa ürün eklemek "no such column"
/// ile düşerdi. Adım kapıdan ÖNCE ve koşulsuz koşar.
void main() {
  test('v37→v38: kolon boş eklenir, eski ürün korunur, yeni ürün kategori taşır', () async {
    final db = await eskiCihaziYukselt(
      etiket: 'v37v38',
      surum: 37,
      veriYaz: (v38) =>
          ProductRepository(v38).create(name: 'Damacana', unitPriceKurus: 4500, unit: 'adet'),
      geriSar: ['ALTER TABLE products DROP COLUMN category'],
    );

    final eski = await db.select(db.products).getSingle();
    expect(eski.name, 'Damacana');
    expect(eski.category, isNull, reason: 'eski ürün kategorisiz kalır, "Gıda"ya sürülmez');

    await ProductRepository(db)
        .create(name: 'Tüp 12 kg', unitPriceKurus: 90000, unit: 'adet', kategori: 'tup');
    final yeni =
        await (db.select(db.products)..where((t) => t.name.equals('Tüp 12 kg'))).getSingle();
    expect(yeni.category, 'tup');

    await semaTamOlmali(db);
  });
}
