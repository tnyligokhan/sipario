// MÜŞTERİ DETAYI SORGU TESTLERİNİN FİKSTÜRÜ (dilim 5, 2026-12-10) — bellek içi veritabanı,
// müşteri, ürün, sipariş, defter ve işletme ayarı; detayın okuduğu her yüzeyi tek nesneden kurar.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/repo/tenant_settings_repository.dart';

class MusteriDetayOrtami {
  MusteriDetayOrtami() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;

  late final CustomerRepository _musteri = CustomerRepository(db);
  late final LedgerRepository _defter = LedgerRepository(db);
  late final OrderRepository _siparis = OrderRepository(db);
  late final ProductRepository _urun = ProductRepository(db);

  Future<void> kapat() => db.close();

  /// Müşteri ekler; [borc] > 0 ise defter borcu yazar.
  Future<String> musteriEkle(String ad, {int borc = 0}) async {
    final id = await _musteri.create(name: ad);
    if (borc > 0) await _defter.borcEkle(id, borc);
    return id;
  }

  /// Müşteriye birincil telefon ekler (E.164).
  Future<void> telefonEkle(String musteriId, String e164) =>
      _musteri.addPhone(musteriId, PhoneInput(phoneE164: e164, isPrimary: true));

  Future<Customer> musteri(String id) =>
      (db.select(db.customers)..where((t) => t.id.equals(id))).getSingle();

  Future<String> urunEkle(String ad, int fiyat) => _urun.create(name: ad, unitPriceKurus: fiyat);

  Future<void> urunuSatistanKaldir(String urunId) => _urun.deactivate(urunId);

  /// Ürüne o müşteriye özel birim fiyat yazar.
  Future<void> ozelFiyat(String musteriId, String urunId, int kurus) =>
      _musteri.musteriFiyatiKaydet(musteriId, urunId, kurus);

  /// Katalog ürünlü sipariş açar: her kalem (ürün kimliği, ad, birim fiyat, adet).
  Future<String> siparisAc(
    String musteriId,
    List<(String?, String, int, int)> kalemler,
  ) =>
      _siparis.create(
        customerId: musteriId,
        lines: [
          for (final (id, ad, fiyat, adet) in kalemler)
            LineInput(productId: id, productName: ad, unitPriceKurus: fiyat, qty: adet),
        ],
      );

  Future<void> veresiyeTeslim(String siparisId) =>
      _siparis.deliver(siparisId, paymentType: 'veresiye');

  Future<void> iptal(String siparisId) => _siparis.cancel(siparisId);

  Future<void> tahsilat(String musteriId, int kurus) =>
      _defter.tahsilat(musteriId, kurus, 'nakit');

  Future<void> alacak(String musteriId, int kurus) => _defter.alacak(musteriId, kurus);

  /// Borç hatırlatma şablonunun ön koşulu olan IBAN'ı yazar.
  Future<void> ibanTanimla() => TenantSettingsRepository(db).save(
        iban: const Value('TR330006100519786457841326'),
        businessName: const Value('Deneme Su'),
      );
}
