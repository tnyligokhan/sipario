// GİDER ONAYI (2026-12-17, kullanıcı isteği): kuryenin girdiği gider yöneticinin kararını bekler.
// Onay tutarı sıfır ikinci bir defter satırıdır, red mevcut gider iptalidir.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/data/tr_gun.dart';
import 'package:sipario/repo/gider_onayi.dart';
import 'package:sipario/repo/gider_repository.dart';

import '../support/ekran_yardimcilari.dart' show kuryeEkle;

/// Bir patron, bir kurye; oturum ikisi arasında değiştirilebilir.
class GiderOnayOrtami {
  GiderOnayOrtami() : db = AppDatabase(NativeDatabase.memory());

  static const patron = 'u-patron';
  static const kurye = 'u-kurye';

  final AppDatabase db;

  Future<void> kur() async {
    await kuryeEkle(db, id: patron, ad: 'Patron', rol: 'patron');
    await kuryeEkle(db, id: kurye, ad: 'Ali');
  }

  Future<void> oturum(String userId, String rol) =>
      (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
          .write(SyncMetaCompanion(userId: Value(userId), userRole: Value(rol)));

  Future<String> kuryeGideri() async {
    await oturum(kurye, 'kurye');
    return GiderRepository(db).ekle(kurus: 20000, aciklama: 'Yakıt');
  }

  Future<GiderSatiri> satir(String id) async {
    final bugun = trGunu(DateTime.now());
    return (await GiderRepository(db).gunGiderleri(bugun)).singleWhere((g) => g.id == id);
  }

  Future<int> bekleyen() => watchBekleyenGiderSayisi(db).first;

  Future<List<LedgerEntry>> onaySatirlari() => (db.select(db.ledgerEntries)
        ..where((t) => t.entryType.equals('expense_approval')))
      .get();

  Future<void> kapat() => db.close();
}

void main() {
  late GiderOnayOrtami o;

  setUp(() async {
    o = GiderOnayOrtami();
    await o.kur();
  });
  tearDown(() => o.kapat());

  test('kuryenin gideri onay bekler ve Bugün sayısına girer', () async {
    final id = await o.kuryeGideri();
    expect((await o.satir(id)).onayBekliyor, isTrue);
    expect(await o.bekleyen(), 1);
  });

  test('yönetici onaylayınca kasaya dokunmayan sıfır tutarlı satır yazılır', () async {
    final id = await o.kuryeGideri();
    await o.oturum(GiderOnayOrtami.patron, 'patron');
    await GiderOnayi(o.db).onayla(id);

    expect((await o.satir(id)).onay, GiderOnayDurumu.onaylandi);
    expect(await o.bekleyen(), 0);
    final onay = (await o.onaySatirlari()).single;
    expect(onay.amountKurus, 0);
    expect(onay.paymentType, isNull);
    expect(onay.reversesEntryId, id);
  });

  test('kurye onay veremez, aynı gider iki kez onaylanmaz', () async {
    final id = await o.kuryeGideri();
    expect(() => GiderOnayi(o.db).onayla(id), throwsStateError);

    await o.oturum(GiderOnayOrtami.patron, 'patron');
    await GiderOnayi(o.db).onayla(id);
    await expectLater(GiderOnayi(o.db).onayla(id), throwsA(isA<StateError>()
        .having((e) => e.message, 'mesaj', contains('zaten onaylanmış'))));
  });

  test('red gider iptalidir: bekleme biter, sonra onaylanamaz', () async {
    final id = await o.kuryeGideri();
    await o.oturum(GiderOnayOrtami.patron, 'patron');
    await GiderRepository(o.db).iptal(giderId: id);

    final s = await o.satir(id);
    expect(s.iptalEdildi, isTrue);
    expect(s.onayBekliyor, isFalse);
    expect(await o.bekleyen(), 0);
    await expectLater(GiderOnayi(o.db).onayla(id), throwsA(isA<StateError>()
        .having((e) => e.message, 'mesaj', contains('iptal edilmiş'))));
  });

  test('yöneticinin kurye adına yazdığı gider hiç beklemez', () async {
    await o.oturum(GiderOnayOrtami.patron, 'patron');
    final id = await GiderRepository(o.db)
        .ekle(kurus: 15000, aciklama: 'Lastik', harcayanId: GiderOnayOrtami.kurye);

    expect((await o.satir(id)).onay, GiderOnayDurumu.onaylandi);
    expect(await o.bekleyen(), 0);
  });

  test('yöneticinin kendi gideri onay gerektirmez', () async {
    await o.oturum(GiderOnayOrtami.patron, 'patron');
    final id = await GiderRepository(o.db).ekle(kurus: 5000, aciklama: 'Çay');

    expect((await o.satir(id)).onay, GiderOnayDurumu.gerekmez);
    expect(await o.onaySatirlari(), isEmpty);
  });

  test('özellikten önceki kurye gideri geriye dönük beklemez', () {
    final cizelge = GiderOnayCizelgesi(kuryeler: {GiderOnayOrtami.kurye}, onaylananlar: {});
    LedgerEntry gider(String an) => LedgerEntry(
          id: 'g',
          entryType: 'expense',
          amountKurus: 100,
          collectedByUserId: GiderOnayOrtami.kurye,
          occurredAt: an,
          clientEventId: 'c',
        );
    expect(cizelge.durum(gider('2026-12-10T10:00:00.000Z')), GiderOnayDurumu.gerekmez);
    expect(cizelge.durum(gider('2026-12-17T10:00:00.000Z')), GiderOnayDurumu.bekliyor);
  });
}
