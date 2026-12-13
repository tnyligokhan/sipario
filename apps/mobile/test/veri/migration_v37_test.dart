import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/repo/gider_repository.dart';

import '../support/migration_yardimcilari.dart';

/// v36→v37 — GİDER KATEGORİSİ (`ledger_entries.category`, 2026-12-11, dilim 6).
///
/// BEDELİ: gider yazımı kolonu okur; eksik kalırsa gider eklemek "no such column" ile düşerdi.
/// Adım kapıdan ÖNCE ve koşulsuz koşar.
void main() {
  test('v36→v37: kolon boş eklenir, eski gider korunur, yeni gider kategori taşır', () async {
    final db = await eskiCihaziYukselt(
      etiket: 'v36v37',
      surum: 36,
      veriYaz: (v37) => GiderRepository(v37).ekle(kurus: 2000, aciklama: 'Benzin'),
      geriSar: ['ALTER TABLE ledger_entries DROP COLUMN category'],
    );

    final eski = await db.select(db.ledgerEntries).getSingle();
    expect(eski.note, 'Benzin');
    expect(eski.category, isNull, reason: 'eski kayıt kategorisiz kalır, "Diğer"e sürülmez');

    await GiderRepository(db).ekle(kurus: 1000, aciklama: 'Öğle', kategori: 'Yemek');
    final yeni = await (db.select(db.ledgerEntries)..where((t) => t.note.equals('Öğle')))
        .getSingle();
    expect(yeni.category, 'Yemek');

    await semaTamOlmali(db);
  });
}
