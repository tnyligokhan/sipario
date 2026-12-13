import 'package:flutter_test/flutter_test.dart';

import '../support/migration_yardimcilari.dart';

/// v35→v36 — SORGU DİZİNLERİ (2026-12-10).
///
/// BEDELİ: dizin eksikliği hiçbir sorguyu patlatmaz, yalnız yavaşlatır — 10 bin müşterili
/// bayide Müşteriler sekmesi 6,8 sn'de açılıyordu. Dizinler göç kapısına bağlı DEĞİL, her
/// açılışta kurulur; bu test eski cihazın (dizinsiz v35) açılışta tamamlandığını kilitler.
void main() {
  test('v35→v36: dizinsiz eski cihaz açılışta bütün sorgu dizinlerini kazanır', () async {
    const yeniDizinler = [
      'idx_phones_customer',
      'idx_addresses_customer',
      'idx_orders_customer_occurred',
      'idx_orders_status_occurred',
      'idx_orders_occurred',
      'idx_orders_assigned',
      'idx_order_lines_order',
      'idx_order_events_order',
      'idx_ledger_customer_occurred',
      'idx_ledger_related_order',
      'idx_call_logs_last10',
    ];
    final db = await eskiCihaziYukselt(
      etiket: 'v35v36',
      surum: 35,
      veriYaz: (v36) => v36.syncState(), // tembel açılışı tetikler
      geriSar: [for (final d in yeniDizinler) 'DROP INDEX $d'],
    );

    final mevcut = await indeksler(db);
    for (final d in yeniDizinler) {
      expect(mevcut, contains(d), reason: '$d açılışta kurulmalı');
    }
    await semaTamOlmali(db);
  });
}
