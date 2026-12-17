// RAPOR ORTAMI — dilim 7 Raporlar testlerinin fikstürü. Kasa fikstürünü SARAR (sipariş, teslim,
// kurye, gider aynı dilde yazılır) ve raporun ihtiyacı olan iki şeyi ekler: kaydı geçmiş bir
// güne taşımak ve eski borç tahsilatı.

import 'package:drift/drift.dart' show Value;
import 'package:sipario/data/app_database.dart';
import 'package:sipario/data/tr_gun.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/screens/kasa/day_end_screen.dart' show bugunTr;
import 'package:sipario/screens/kasa/tarih_araligi.dart';
import 'package:sipario/screens/raporlar/rapor_verisi.dart';

import 'kasa_ortami.dart';

/// Bellek içi bayi + rapor okuma.
class RaporOrtami {
  final KasaOrtami kasa = KasaOrtami();
  final DateTime bugun = bugunTr();

  AppDatabase get db => kasa.db;

  /// [gun] gün önce.
  DateTime gunOnce(int gun) =>
      DateTime(bugun.year, bugun.month, bugun.day - gun);

  /// Siparişi ve ona bağlı bütün defter satırlarını [gun] gün önceye, günün ortasına taşır
  /// (gün sınırına yakın saatte koşan test yazı-turaya dönmesin).
  Future<void> geceyeTasi(String siparisId, int gun) async {
    final damga = trGunBasiUtc(
      gunOnce(gun),
    ).add(const Duration(hours: 12)).toIso8601String();
    // Teslim anı da taşınır: gün hesapları teslim anını okur (2026-12-17). Açık siparişte
    // alan okunmaz (durum `delivered` değil).
    await (db.update(db.orders)..where((t) => t.id.equals(siparisId))).write(
      OrdersCompanion(occurredAt: Value(damga), deliveredAt: Value(damga)),
    );
    await (db.update(db.ledgerEntries)
          ..where((t) => t.relatedOrderId.equals(siparisId)))
        .write(LedgerEntriesCompanion(occurredAt: Value(damga)));
  }

  /// Siparişe bağlı olmayan ESKİ BORÇ ödemesi (rapordaki "Tahsil edilen"). Borcun kendisi
  /// yazılmaz: bugün yazılan borç raporda bugünün veresiyesi sayılırdı ve senaryoyu bulandırırdı.
  Future<void> eskiBorcTahsilati(int kurus, {String odeme = 'nakit'}) async {
    final cid = await CustomerRepository(db).create(name: 'Eski borçlu');
    await LedgerRepository(db).tahsilat(cid, kurus, odeme);
  }

  TarihAraligi sonGunler(int n) => TarihAraligi.son(bugun, n);

  Future<RaporOzeti> oku(TarihAraligi a) => raporOku(db, a);

  Future<void> kapat() => kasa.kapat();
}
