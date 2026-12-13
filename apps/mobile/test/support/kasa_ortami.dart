// KASA ORTAMI — dilim 6 Kasa ekranı testlerinin fikstürü (sipariş, teslim, kurye, gider).

import 'package:drift/native.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/gider_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/kasa/day_end_screen.dart';

import 'ekran_yardimcilari.dart' show kuryeEkle;

/// Bellek içi bayi: siparişleri, teslimleri ve kuryeleri tek nesnede kurar.
class KasaOrtami {
  KasaOrtami() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;
  int _sayac = 0;

  OrderRepository get _siparis => OrderRepository(db);

  Future<void> kurye(String id, String ad) => kuryeEkle(db, id: id, ad: ad);

  /// Açık sipariş yazar ve kimliğini döner.
  Future<String> acik({String urun = 'Damacana', int birimKurus = 4500, int adet = 1}) async {
    final cid = await CustomerRepository(db).create(name: 'Müşteri ${++_sayac}');
    return _siparis.create(
      customerId: cid,
      lines: [LineInput(productName: urun, unitPriceKurus: birimKurus, qty: adet)],
    );
  }

  /// Teslim edilmiş sipariş: [odeme] nakit/kart/havale/veresiye; [kuryeId] verilirse atanır.
  Future<String> teslim({
    String urun = 'Damacana',
    int birimKurus = 4500,
    int adet = 1,
    String odeme = 'nakit',
    String? kuryeId,
    int iskonto = 0,
  }) async {
    final oid = await acik(urun: urun, birimKurus: birimKurus, adet: adet);
    if (kuryeId != null) await _siparis.assign(oid, kuryeId);
    await _siparis.deliver(
      oid,
      paymentType: odeme,
      collectedByUserId: kuryeId,
      tahsilKurus: odeme == 'veresiye' ? 0 : birimKurus * adet - iskonto,
      iskontoKurus: iskonto,
    );
    return oid;
  }

  Future<void> iptal() async => _siparis.cancel(await acik());

  Future<String> gider(int kurus, {String? harcayanId, String aciklama = 'Yakıt', String? kategori}) =>
      GiderRepository(db)
          .ekle(kurus: kurus, aciklama: aciklama, kategori: kategori, harcayanId: harcayanId);

  Future<void> giderIptal(String id) => GiderRepository(db).iptal(giderId: id);

  /// Patronun Kasa ekranı (bugün).
  DayEndScreen patronEkrani() => DayEndScreen(db: db, rol: 'patron', kullaniciId: 'p1');

  Future<void> kapat() => db.close();
}
