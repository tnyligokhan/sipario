// MÜŞTERİLER LİSTESİ SÜZGEÇ TESTLERİNİN FİKSTÜRÜ (dilim 5, 2026-12-10) — bellek içi veritabanı,
// borç/alacak, konum, kara liste ve elle kimlikli müşteri ekleme; listenin iki sorgu yüzeyi
// (satırlar ve çip sayıları).

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/customers/customer_list_screen.dart';

class MusteriListeOrtami {
  MusteriListeOrtami() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;

  late final CustomerRepository _musteri = CustomerRepository(db);
  late final LedgerRepository _defter = LedgerRepository(db);
  late final OrderRepository _siparis = OrderRepository(db);

  /// Müşteri ekler. [borc] > 0 borç, < 0 alacak yazar; [adres] verilirse birincil adres,
  /// [konum] true ise o adrese koordinat da yazılır.
  Future<String> ekle(
    String ad, {
    int borc = 0,
    String? adres,
    String? ilce,
    bool konum = false,
    bool karaListe = false,
  }) async {
    final id = await _musteri.create(
      name: ad,
      addresses: [
        if (adres != null)
          AddressInput(
            addressText: adres,
            region: ilce,
            isPrimary: true,
            lat: konum ? 36.88 : null,
            lng: konum ? 30.70 : null,
          ),
      ],
    );
    if (borc > 0) await _defter.borcEkle(id, borc);
    if (borc < 0) await _defter.alacak(id, -borc);
    if (karaListe) await _musteri.karaListe(id, ekle: true);
    return id;
  }

  /// Kimliği elle verilmiş müşteri (sunucudan inmiş eski kayıt ya da başka sürüm UUID).
  Future<void> kimlikliEkle(String id, String ad) => db.into(db.customers).insert(
        CustomersCompanion.insert(
          id: id,
          name: ad,
          nameFolded: Value(ad.toLowerCase()),
          updatedOccurredAt: DateTime.now().toUtc().toIso8601String(),
        ),
      );

  /// Müşteriye bir sipariş açar; [kurye] verilirse ona atar. Sipariş kimliğini döner.
  Future<String> siparisAc(String musteriId, {String? kurye}) async {
    final id = await _siparis.create(
      customerId: musteriId,
      lines: [LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 1)],
    );
    if (kurye != null) await _siparis.assign(id, kurye);
    return id;
  }

  /// Liste satırlarının adları (sıralı).
  Future<List<String>> adlar({
    String sorgu = '',
    MusteriSuzgeci suzgec = MusteriSuzgeci.tumu,
    MusteriSirasi sira = MusteriSirasi.ad,
    bool adresteAra = true,
    String? kullaniciId,
  }) async =>
      (await satirlar(
        sorgu: sorgu,
        suzgec: suzgec,
        sira: sira,
        adresteAra: adresteAra,
        kullaniciId: kullaniciId,
      ))
          .map((r) => r.customer.name)
          .toList();

  Future<List<CustomerRow>> satirlar({
    String sorgu = '',
    MusteriSuzgeci suzgec = MusteriSuzgeci.tumu,
    MusteriSirasi sira = MusteriSirasi.ad,
    bool adresteAra = true,
    String? kullaniciId,
  }) =>
      watchCustomerRows(db, sorgu,
              suzgec: suzgec, sira: sira, adresteAra: adresteAra, kullaniciId: kullaniciId)
          .first;

  Future<MusteriSayilari> sayilar({String? kullaniciId}) =>
      watchMusteriSayilari(db, kullaniciId: kullaniciId).first;
}
