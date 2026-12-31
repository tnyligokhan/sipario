// TAHSİLAT ORTAMI — aynı gün mahsubu ve tahsilat düzelt/iptal testlerinin fikstürü (2026-12-23).
// Bellek içi bayi: müşteri, veresiye teslim, siparişsiz tahsilat ve gün sonu okumaları tek nesnede.

import 'package:drift/native.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/day_end_repository.dart';
import 'package:sipario/repo/gun_veresiye_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/customers/customer_ledger.dart';

class TahsilatOrtami {
  TahsilatOrtami() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;
  final DateTime bugun = DayEndRepository.bugunTr();

  late final LedgerRepository defter = LedgerRepository(db);
  late final OrderRepository _siparis = OrderRepository(db);
  late final DayEndRepository _gunSonu = DayEndRepository(db);
  late final GunVeresiyeRepository _veresiye = GunVeresiyeRepository(db);

  Future<void> kapat() => db.close();

  Future<String> musteri(String ad) => CustomerRepository(db).create(name: ad);

  /// [musteriId]ye [kurus] tutarında sipariş açar ve VERESİYE teslim eder.
  Future<String> veresiyeTeslim(String musteriId, int kurus) async {
    final oid = await _siparis.create(customerId: musteriId, lines: [
      LineInput(productName: 'Damacana', unitPriceKurus: kurus, qty: 1),
    ]);
    await _siparis.deliver(oid, paymentType: 'veresiye', tahsilKurus: 0);
    return oid;
  }

  /// Teslimde para alınan sipariş; [alinan] verilmezse tutarın tamamı alınır.
  Future<String> odemeliTeslim(String musteriId, int kurus,
      {String tur = 'nakit', int? alinan}) async {
    final oid = await _siparis.create(customerId: musteriId, lines: [
      LineInput(productName: 'Damacana', unitPriceKurus: kurus, qty: 1),
    ]);
    await _siparis.deliver(oid, paymentType: tur, tahsilKurus: alinan);
    return oid;
  }

  /// Hesap hareketlerindeki borç satırının ekranda okunan adı.
  Future<String> borcSatiriAdi(String musteriId) async =>
      hareketAdi((await watchHesapHareketleri(db, musteriId).first)
          .singleWhere((h) => h.e.entryType == 'debit'));

  /// Müşteri ekranındaki gibi SİPARİŞSİZ tahsilat.
  Future<String> tahsilat(String musteriId, int kurus, {String tur = 'nakit'}) =>
      defter.tahsilat(musteriId, kurus, tur);

  /// Ardışık iki kaydın zaman damgası ayrışsın diye (sıra testleri).
  Future<void> bekle() => Future<void>.delayed(const Duration(milliseconds: 5));

  Future<int> gununVeresiyesi() => _veresiye.toplam(bugun);
  Future<int> eskiBorcTahsilati() => _gunSonu.eskiBorcTahsilati(bugun);
  Future<List<TahsilatSatiri>> tahsilatDokumu() => _gunSonu.tahsilatDetaylari(bugun);
  Future<int> kasaNakit() async => (await _gunSonu.kasaOzeti(bugun)).nakit;
  Future<int> kasaOzetiKart() async => (await _gunSonu.kasaOzeti(bugun)).kart;

  Future<int> bakiye(String musteriId) async =>
      (await (db.select(db.customers)..where((t) => t.id.equals(musteriId))).getSingle())
          .balanceKurus;

  Future<LedgerEntry> kayit(String id) =>
      (db.select(db.ledgerEntries)..where((t) => t.id.equals(id))).getSingle();
}
