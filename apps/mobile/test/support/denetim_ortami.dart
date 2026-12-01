// DENETİM TESTLERİNİN FİKSTÜRÜ (2026-12-01).
//
// Telefon dosyası, motoru ve satır tutan sahte bir sunucu tek nesnede. Sahte sunucu özeti,
// kovayı ve satırları gerçek sunucunun kuralıyla (`SenkronDenetimi`) üretir: kova son karakter,
// damga milisaniye, özet `id:damga:silindi`. Telefonun tarafı bu yüzden gerçeğe karşı koşar.

import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/sync/sync_api.dart';
import 'package:sipario/sync/sync_engine.dart';

import 'fake_sync_api.dart';

class DenetimOrtami {
  DenetimOrtami() : db = AppDatabase(NativeDatabase.memory()) {
    motor = SyncEngine(db, sunucu);
  }

  final AppDatabase db;
  final SahteDenetimSunucusu sunucu = SahteDenetimSunucusu();
  late final SyncEngine motor;

  Future<void> kapat() => db.close();

  /// Telefonun ilk indirmesi bitmiş sayılır: denetim ancak bundan sonra koşar.
  Future<void> ilkIndirmeBitti() => (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
      .write(const SyncMetaCompanion(snapshotDone: Value(true)));

  Future<void> bayi(String bayi) =>
      (db.update(db.syncMeta)..where((t) => t.id.equals(1))).write(SyncMetaCompanion(tenantId: Value(bayi)));

  /// Telefonda bir müşteri.
  Future<void> yereldeMusteri(String id, String ad, String damga, {String? silindi}) =>
      db.into(db.customers).insert(CustomersCompanion.insert(
            id: id,
            name: ad,
            updatedOccurredAt: damga,
            deletedAt: Value(silindi),
          ));

  /// Sunucuda bir müşteri (snapshot satırı biçiminde).
  void sunucudaMusteri(String id, String ad, String damga, {String? silindi}) =>
      sunucu.satirlar.putIfAbsent('customer', () => {})[id] = {
        'id': id,
        'name': ad,
        'updated_occurred_at': damga,
        'deleted_at': silindi,
        'balance_kurus': 0,
      };

  Future<Customer?> musteri(String id) =>
      (db.select(db.customers)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<OutboxData>> kuyruk() =>
      (db.select(db.outbox)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  /// Telefonda bir sipariş ve onu kuran "oluşturuldu" olayı (yük siparişi ve satırını taşır).
  Future<void> yereldeSiparis(String siparis, String olay, {String at = '2026-11-15T10:00:00.000Z'}) async {
    await db.into(db.orders).insert(OrdersCompanion.insert(id: siparis, occurredAt: at));
    await db.into(db.orderEvents).insert(OrderEventsCompanion.insert(
          id: 'yerel-$olay',
          orderId: siparis,
          eventType: 'created',
          clientEventId: olay,
          occurredAt: at,
          payload: Value(jsonEncode({
            'order': {'id': siparis, 'customer_id': null},
            'lines': [
              {'id': 'satir-$siparis', 'product_name': 'Damacana', 'unit_price_kurus': 9000, 'qty': 1},
            ],
          })),
        ));
  }

  /// Telefonda siparişe eklenmiş sonraki bir olay (ör. teslim).
  Future<void> yereldeSiparisOlayi(String siparis, String olay, String tur, String at) =>
      db.into(db.orderEvents).insert(OrderEventsCompanion.insert(
            id: 'yerel-$olay',
            orderId: siparis,
            eventType: tur,
            clientEventId: olay,
            occurredAt: at,
            payload: Value(jsonEncode({'order_id': siparis, 'payment_type': 'nakit'})),
          ));

  /// Telefonda bir defter kaydı.
  Future<void> yereldeDefter(String id, String olay) =>
      db.into(db.ledgerEntries).insert(LedgerEntriesCompanion.insert(
            id: id,
            entryType: 'payment',
            amountKurus: -5000,
            occurredAt: '2026-11-15T11:00:00.000Z',
            clientEventId: olay,
          ));

  /// Sunucuda bir sipariş olayı (anahtar `client_event_id`) ve ait olduğu sipariş.
  void sunucudaSiparisOlayi(String siparis, String olay, String tur, {String durum = 'open'}) {
    sunucu.satirlar.putIfAbsent('order_event', () => {})[olay] = {
      'id': 'sunucu-$olay',
      'order_id': siparis,
      'event_type': tur,
      'client_event_id': olay,
      'occurred_at': '2026-11-15T10:00:00.000000Z',
      'payload': {'order_id': siparis},
    };
    sunucu.satirlar.putIfAbsent('order', () => {})[siparis] = {
      'id': siparis,
      'status': durum,
      'total_kurus': 9000,
      'occurred_at': '2026-11-15T10:00:00.000000Z',
      'deleted_at': null,
    };
  }

  Future<String> siparisDurumu(String siparis) async =>
      (await (db.select(db.orders)..where((t) => t.id.equals(siparis))).getSingle()).status;

  Future<void> kuyrugaYaz(String olay, String varlik, {int id = 1, String durum = 'pending'}) =>
      db.into(db.outbox).insert(OutboxCompanion.insert(
            id: Value(id),
            clientEventId: olay,
            entityType: 'customer',
            op: 'upsert',
            entityId: Value(varlik),
            payload: jsonEncode({'id': varlik}),
            occurredAt: '2026-12-01T10:00:00Z',
            createdAt: '2026-12-01T10:00:00Z',
            status: Value(durum),
          ));
}

/// Satır tutan sahte sunucu: push/pull [FakeSyncApi]'den, denetim uçları gerçek kuralla.
class SahteDenetimSunucusu extends FakeSyncApi implements DenetimApi {
  /// tip → anahtar → satır. Anahtar sipariş olayında `client_event_id`, diğerlerinde `id`
  /// (gerçek sunucuyla aynı: `SenkronDenetimi::TIPLER`).
  final Map<String, Map<String, Map<String, dynamic>>> satirlar = {};

  static const _lwwTipleri = {
    'customer', 'customer_phone', 'customer_address', 'product', 'exempt_number', 'call_log', //
  };

  static String anahtarKolonu(String tip) => tip == 'order_event' ? 'client_event_id' : 'id';

  int ozetCagrisi = 0;
  final List<(String, String)> kovaCagrilari = [];
  final List<List<String>> satirCagrilari = [];

  /// Denetim ucu düşsün mü (eski sunucu/ağ arızası)?
  bool bozuk = false;

  Iterable<({String id, int damga, bool silindi})> _iz(String tip) =>
      (satirlar[tip] ?? const {}).values.map((m) => (
            id: m[anahtarKolonu(tip)] as String,
            damga: _lwwTipleri.contains(tip) ? denetimDamgasi(m['updated_occurred_at'] as String) : 0,
            silindi: m['deleted_at'] != null,
          ));

  @override
  Future<Map<String, Map<String, (int, String)>>> denetimOzeti() async {
    ozetCagrisi++;
    if (bozuk) throw SyncApiException('denetim', 404, '<html>yok</html>');
    final sonuc = <String, Map<String, (int, String)>>{};
    for (final tip in kDenetimTipleri) {
      final kovalar = <String, List<({String id, int damga, bool silindi})>>{};
      for (final s in _iz(tip)) {
        kovalar.putIfAbsent(denetimKovaAdi(s.id), () => []).add(s);
      }
      sonuc[tip] = {for (final MapEntry(:key, :value) in kovalar.entries) key: denetimKovaOzeti(value)};
    }
    return sonuc;
  }

  @override
  Future<List<(String, int, bool)>> denetimKovasi(String tip, String kova) async {
    kovaCagrilari.add((tip, kova));
    return [
      for (final s in _iz(tip))
        if (denetimKovaAdi(s.id) == kova) (s.id, s.damga, s.silindi),
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> denetimSatirlari(String tip, List<String> kimlikler) async {
    satirCagrilari.add(kimlikler);
    return [
      for (final id in kimlikler) ?satirlar[tip]?[id],
    ];
  }
}
