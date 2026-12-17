// DEVREDEN SİPARİŞ (2026-12-17, kullanıcı bildirdi): önceki gün açılıp bugün teslim edilen sipariş
// geçmiş günün teslimatına ve cirosuna yazılıyordu. Teslimin günü TESLİM anıdır
// (`orders.delivered_at`); bu dosya o kuralı her gün hesabı için kilitler.

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/data/teslim_zamani.dart';
import 'package:sipario/data/tr_gun.dart';
import 'package:sipario/repo/day_end_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/kasa/kasa_teslimatlari.dart';
import 'package:sipario/screens/kasa/kasa_verisi.dart';
import 'package:sipario/screens/orders/order_queries.dart';
import 'package:sipario/screens/orders/siparis_liste_sorgulari.dart';

import '../support/kasa_ortami.dart';

/// Dün açılmış, bugün teslim edilmiş tek siparişli bayi.
class DevredenOrtami {
  DevredenOrtami() : _kasa = KasaOrtami();

  final KasaOrtami _kasa;
  late final String siparisId;

  AppDatabase get db => _kasa.db;
  DateTime get bugun => trGunu(DateTime.now());
  DateTime get dun => bugun.subtract(const Duration(days: 1));

  /// Siparişi açar, açılış anını ve olaylarını bir gün geriye çeker, sonra bugün teslim eder.
  Future<void> kur() async {
    siparisId = await _kasa.acik();
    final dunAni = DateTime.now().toUtc().subtract(const Duration(days: 1)).toIso8601String();
    await db.customStatement('UPDATE orders SET occurred_at = ? WHERE id = ?', [dunAni, siparisId]);
    await db.customStatement(
        'UPDATE order_events SET occurred_at = ? WHERE order_id = ?', [dunAni, siparisId]);
    await OrderRepository(db).deliver(siparisId, paymentType: 'nakit', tahsilKurus: 4500);
  }

  Future<int> teslimSayisi(DateTime gun) async =>
      (await gunCirosu(db, kasaGunSiniri(gun))).teslim;

  Future<void> kapat() => db.close();
}

void main() {
  late DevredenOrtami o;

  setUp(() async {
    o = DevredenOrtami();
    await o.kur();
  });
  tearDown(() => o.kapat());

  test('teslim anı sipariş satırına yazılır', () async {
    final s = await (o.db.select(o.db.orders)..where((t) => t.id.equals(o.siparisId))).getSingle();
    expect(s.deliveredAt, isNotNull);
    expect(ayniTrGunIso(s.deliveredAt!, o.bugun), isTrue);
    expect(ayniTrGunIso(s.occurredAt, o.dun), isTrue);
  });

  test('ciro ve teslim sayısı bugüne yazılır, düne yazılmaz', () async {
    expect(await o.teslimSayisi(o.bugun), 1);
    expect(await o.teslimSayisi(o.dun), 0);
    expect((await gunCirosu(o.db, kasaGunSiniri(o.bugun))).kurus, 4500);
  });

  test('günün teslimat listesi ve gün sonu sayısı bugünü gösterir', () async {
    expect((await gunTeslimleri(o.db, o.bugun)).map((t) => t.orderId), [o.siparisId]);
    expect(await gunTeslimleri(o.db, o.dun), isEmpty);
    expect(await DayEndRepository(o.db).teslimatSayisi(o.bugun), 1);
    expect(await DayEndRepository(o.db).teslimatSayisi(o.dun), 0);
  });

  test('özet kartının ödeme dağılımı bugündedir, dünün kartında yoktur', () async {
    expect((await gunOzetKarti(o.db, o.bugun)).odeme['nakit'], 4500);
    final dunku = await gunOzetKarti(o.db, o.dun);
    expect(dunku.odeme['nakit'], 0);
    expect(dunku.acikAdet, 0);
  });

  test('Siparişler: bugünün Teslim sekmesinde, dünün listesinde değil', () async {
    final bugunku = await watchOrders(o.db, OrderFilter.teslim, gun: o.bugun).first;
    expect(bugunku.map((i) => i.order.id), [o.siparisId]);
    expect(await watchOrders(o.db, OrderFilter.teslim, gun: o.dun).first, isEmpty);
    expect((await watchSekmeSayilari(o.db, gun: o.bugun).first).teslim, 1);
    expect((await watchSekmeSayilari(o.db, gun: o.dun).first).teslim, 0);
  });

  test('önbellek silinirse olay günlüğünden yeniden kurulur', () async {
    await o.db.customStatement(
        'UPDATE orders SET delivered_at = NULL WHERE id = ?', [o.siparisId]);
    await teslimZamanlariniTazele(o.db);
    final r = await o.db.customSelect('SELECT delivered_at FROM orders WHERE id = ?',
        variables: [Variable<String>(o.siparisId)]).getSingle();
    expect(ayniTrGunIso(r.read<String>('delivered_at'), o.bugun), isTrue);
  });
}
