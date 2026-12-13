// İLK İNDİRME KALDIĞI YERDEN SÜRER (2026-12-02, şema v35).
//
// Yük testinde ölçüldü: 54.000 satırlık bayide (~110 sayfa) ilk indirme hiç bitmiyordu. Sayfa
// imleci bellekteydi, tur en çok 100 sayfa çekiyor ve 90 sn ile sınırlı; her tur BAŞTAN başlıyordu
// ve bant "bağlantı kurulamıyor" diyordu. Gizli ikinci kusur: bitişte imleç SON sayfanın sayacına
// yazılıyor, ilk ve son sayfa arasındaki değişiklikler hiç inmiyordu.

import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/sync/sync_api.dart';
import 'package:sipario/sync/sync_engine.dart';
import 'package:sipario/sync/yenileme.dart' show senkronBastanIndir;

import '../support/denetim_ortami.dart';

PullResponse sayfa(String musteri, {required int sayac, required bool devami, String? imlec}) =>
    PullResponse(
      mode: 'snapshot',
      cursor: sayac,
      currentSeq: sayac,
      hasMore: devami,
      snapshotImleci: imlec,
      entities: {
        'customer': [
          {'id': musteri, 'name': 'Müşteri $musteri', 'updated_occurred_at': '2026-12-01T10:00:00Z'},
        ],
      },
    );

void main() {
  late DenetimOrtami o;
  setUp(() => o = DenetimOrtami());
  tearDown(() => o.kapat());

  test('tura sığmayan indirme sonraki turda KALDIĞI SAYFADAN sürer, baştan başlamaz', () async {
    o.sunucu.pullQueue.addAll([
      sayfa('m1', sayac: 100, devami: true, imlec: 'customer:m1'),
      sayfa('m2', sayac: 105, devami: true, imlec: 'customer:m2'),
    ]);

    await o.motor.pull(maxPages: 2);

    final yarim = await o.db.syncState();
    expect(yarim.lastPulledSeq, 0, reason: 'yarım indirme tamamlanmış sayılmaz');
    expect(yarim.snapshotDone, isFalse);
    expect((yarim.snapshotImleci, yarim.snapshotSeq), ('customer:m2', 100));

    o.sunucu.pullQueue.add(sayfa('m3', sayac: 110, devami: false));
    await o.motor.pull(maxPages: 2);

    expect(o.sunucu.pullCagrilari.last.snapshotImleci, 'customer:m2', reason: 'kaldığı yerden istedi');
    expect(await o.db.select(o.db.customers).get(), hasLength(3));
  });

  test('bitişte imleç indirmenin BAŞLADIĞI sayaca yazılır, son sayfanınkine değil', () async {
    o.sunucu.pullQueue.addAll([
      sayfa('m1', sayac: 100, devami: true, imlec: 'customer:m1'),
      sayfa('m2', sayac: 140, devami: false),
    ]);

    await o.motor.pull();

    final meta = await o.db.syncState();
    expect(meta.lastPulledSeq, 100, reason: '100–140 arası değişiklikler delta olarak inmeli');
    expect(meta.snapshotDone, isTrue);
    expect((meta.snapshotImleci, meta.snapshotSeq), (null, null));
  });

  test('ilk indirme bitmeden denetim koşmaz ve zamanını harcamaz', () async {
    final t0 = DateTime.utc(2026, 12, 2);

    expect(await o.motor.gerekirseDenetle(eksikBaglanti: true, simdi: t0), isNull);
    expect(o.sunucu.ozetCagrisi, 0);

    await o.ilkIndirmeBitti();
    expect(await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0), isNotNull,
        reason: 'indirme bitince ilk fırsatta koşar');
  });

  test('"verileri baştan indir" yarım indirmenin imlecini de siler', () async {
    o.sunucu.pullQueue.add(sayfa('m1', sayac: 100, devami: true, imlec: 'customer:m1'));
    await o.motor.pull(maxPages: 1);

    await senkronBastanIndir(o.db);

    final meta = await o.db.syncState();
    expect((meta.lastPulledSeq, meta.snapshotImleci, meta.snapshotSeq), (0, null, null));
  });
}
