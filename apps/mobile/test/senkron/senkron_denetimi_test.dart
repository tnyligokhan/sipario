// KENDİNİ ONARAN SENKRON — telefon tarafı (2026-12-01).
//
// Kullanıcının cümlesi: "böyle bir şey olduğunda sistem online olduğunda senkron sorunsuz işlesin".
// İki parça: (1) bağlı kaydı eksik olay karantinaya düşmez, sırada bekler; (2) denetim iki tarafın
// eksiğini tamamlar ve bekleyen olay bağlı kaydının arkasından geçer.

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/sync/sync_api.dart';
import 'package:sipario/sync/sync_engine.dart';
import 'package:sipario/sync/sync_service.dart';

import '../support/denetim_ortami.dart';

void main() {
  group('Özet kuralı — sunucuyla bit bit aynı', () {
    test('damga mikrosaniyeyi aşağı atar; çözülemeyen metin 0', () {
      expect(denetimDamgasi('2026-12-01T10:00:00.123999Z'), 1796119200123);
      expect(denetimDamgasi('bozuk'), 0);
    });

    test('kova kimliğin son karakteridir, küçük harf', () {
      expect(denetimKovaAdi('019F0000-0000-7000-8000-00000000002A'), 'a');
    });

    test('özet sabit vektörle bağımsız md5 hesabına eşittir (node crypto ile üretildi)', () {
      // md5("019f…2a:1764583200123:0,01a0…1a:1764583200000:1") — kimlik sırasıyla, girdi sırası
      // ters verildi: sıralama özetin içindedir.
      final ozet = denetimKovaOzeti([
        (id: '01a00000-0000-7000-8000-00000000001a', damga: 1764583200000, silindi: true),
        (id: '019f0000-0000-7000-8000-00000000002a', damga: 1764583200123, silindi: false),
      ]);
      expect(ozet, (2, 'aca6a30f635567dc84972707dc765138'));
    });
  });

  group('Denetim', () {
    late DenetimOrtami o;
    setUp(() async {
      o = DenetimOrtami();
      await o.bayi('bayi-a');
    });
    tearDown(() => o.kapat());

    const a = '019f0000-0000-7000-8000-00000000000a';
    const b = '019f0000-0000-7000-8000-00000000000b';

    test('iki taraf aynıysa hiçbir kova sorulmaz, hiçbir şey yazılmaz', () async {
      await o.yereldeMusteri(a, 'Ahmet', '2026-12-01T10:00:00.000Z');
      o.sunucudaMusteri(a, 'Ahmet', '2026-12-01T10:00:00.000000Z');

      final s = await o.motor.denetle();

      expect(o.sunucu.kovaCagrilari, isEmpty, reason: 'metin biçimi farklı, damga aynı: özet tutmalı');
      expect(s.birSeyYapti, isFalse);
    });

    test('sunucuda olup telefonda olmayan satır iner', () async {
      o.sunucudaMusteri(a, 'Sunucudaki', '2026-12-01T10:00:00.000000Z');

      final s = await o.motor.denetle();

      expect(s.indirilen, 1);
      expect((await o.musteri(a))?.name, 'Sunucudaki');
      expect(await o.kuyruk(), isEmpty);
    });

    test('telefonda olup sunucuda olmayan satır kuyruğun BAŞINA, damgalı ve kendi zamanıyla yazılır', () async {
      await o.kuyrugaYaz('bekleyen-siparis', 'baska-varlik', id: 5);
      await o.yereldeMusteri(a, 'Yalnız telefonda', '2026-11-14T12:00:00.000Z');

      final s = await o.motor.denetle();

      expect(s.gonderilecek, 1);
      final kuyruk = await o.kuyruk();
      expect(kuyruk.first.entityId, a, reason: 'bağlı kaydı bekleyen olay arkasından geçmeli');
      expect(kuyruk.first.op, 'upsert');
      expect(kuyruk.first.occurredAt, '2026-11-14T12:00:00.000Z');
      expect(kuyruk.first.tenantId, 'bayi-a');
      expect(kuyruk.last.clientEventId, 'bekleyen-siparis');
    });

    test('iki tarafta farklıysa yeni olan kazanır', () async {
      await o.yereldeMusteri(a, 'Telefon eski', '2026-12-01T10:00:00.000Z');
      o.sunucudaMusteri(a, 'Sunucu yeni', '2026-12-01T11:00:00.000000Z');
      await o.yereldeMusteri(b, 'Telefon yeni', '2026-12-01T11:00:00.000Z');
      o.sunucudaMusteri(b, 'Sunucu eski', '2026-12-01T10:00:00.000000Z');

      await o.motor.denetle();

      expect((await o.musteri(a))?.name, 'Sunucu yeni');
      expect((await o.musteri(b))?.name, 'Telefon yeni', reason: 'yerel yeni satır ezilmez');
      expect([for (final r in await o.kuyruk()) r.entityId], [b]);
    });

    test('gönderilmemiş düzenlemesi olan satıra dokunulmaz, ikinci kez kuyruğa yazılmaz', () async {
      await o.yereldeMusteri(a, 'Düzenleniyor', '2026-12-01T10:00:00.000Z');
      await o.kuyrugaYaz('duzenleme', a);

      await o.motor.denetle();

      expect([for (final r in await o.kuyruk()) r.clientEventId], ['duzenleme']);
    });

    test('silinmiş satır silme olarak gider; hiçbir yol yerel satırı silmez', () async {
      await o.yereldeMusteri(a, 'Silindi', '2026-12-01T10:00:00.000Z', silindi: '2026-12-01T10:00:00.000Z');

      await o.motor.denetle();

      expect((await o.kuyruk()).single.op, 'delete');
      expect(await o.musteri(a), isNotNull);
    });
  });

  group('Olay tipleri — uydurma olay yok, özgün olay oynatılır', () {
    late DenetimOrtami o;
    setUp(() async {
      o = DenetimOrtami();
      await o.bayi('bayi-a');
    });
    tearDown(() => o.kapat());

    const siparis = '019f0000-0000-7000-8000-0000000000a1';
    const olusturuldu = '019f0000-0000-7000-8000-0000000000e1';
    const teslim = '019f0000-0000-7000-8000-0000000000e2';

    test('sunucuda olmayan sipariş özgün olaylarıyla, aynı kimlik ve oluşma sırasıyla kuyruğa girer', () async {
      await o.yereldeSiparis(siparis, olusturuldu);
      await o.yereldeSiparisOlayi(siparis, teslim, 'delivered', '2026-11-15T12:00:00.000Z');

      await o.motor.denetle();

      final kuyruk = await o.kuyruk();
      expect([for (final r in kuyruk) (r.clientEventId, r.entityType, r.op, r.entityId)], [
        (olusturuldu, 'order', 'created', siparis),
        (teslim, 'order', 'delivered', siparis),
      ]);
      expect((jsonDecode(kuyruk.first.payload) as Map)['lines'], hasLength(1),
          reason: '"oluşturuldu" siparişi satırlarıyla birlikte kurar');
      expect(kuyruk.first.tenantId, 'bayi-a');
    });

    test('kuyrukta onaylanmış duran özgün olay ikinci kez yazılmaz, yeniden açılır', () async {
      await o.yereldeSiparis(siparis, olusturuldu);
      await o.kuyrugaYaz(olusturuldu, siparis, id: 40, durum: 'acked');

      final s = await o.motor.denetle();

      expect(s.gonderilecek, 1);
      final kuyruk = await o.kuyruk();
      expect(kuyruk, hasLength(1));
      expect(kuyruk.single.status, 'pending');
    });

    test('telefonda eksik olay iner ve siparişin güncel durumu da iner', () async {
      await o.yereldeSiparis(siparis, olusturuldu);
      o.sunucudaSiparisOlayi(siparis, olusturuldu, 'created', durum: 'delivered');
      o.sunucudaSiparisOlayi(siparis, teslim, 'delivered', durum: 'delivered');

      final s = await o.motor.denetle();

      expect(s.indirilen, greaterThanOrEqualTo(1));
      final olaylar = await o.db.select(o.db.orderEvents).get();
      expect(olaylar.map((e) => e.clientEventId), containsAll([olusturuldu, teslim]));
      expect(await o.siparisDurumu(siparis), 'delivered');
      expect(await o.kuyruk(), isEmpty, reason: 'iki tarafta da olan olay gönderilmez');
    });

    test('YÜKÜ EKSİK "oluşturuldu" yerel sipariş ve kalemlerden tamamlanır, aynı anlı olaylarda önce gider; '
        'kuyrukta reddedilmiş bozuk satır yeni yükle yeniden açılır', () async {
      // Test sunucusunda ölçülen durum: tohumlanmış olay yalnız {"order_id"} taşıyor, üç olay aynı
      // anı taşıyor ve ilk deneme "payload.order gerekli" ile reddedilmiş.
      const an = '2026-08-17T09:45:00.000Z';
      await o.db.into(o.db.orders).insert(OrdersCompanion.insert(
            id: siparis,
            occurredAt: an,
            customerId: const Value('musteri-1'),
            paymentType: const Value('havale'),
            code: const Value(108),
            assignedUserId: const Value('kurye-1'),
          ));
      await o.db.into(o.db.orderLines).insert(OrderLinesCompanion.insert(
            id: 'kalem-1',
            orderId: siparis,
            productName: 'Paket Su',
            unitPriceKurus: 6000,
            qty: 3,
            lineTotalKurus: 18000,
          ));
      // Teslim önce yazılmış: sıralama yerel ekleme sırasına bırakılmamalı.
      await o.yereldeSiparisOlayi(siparis, teslim, 'delivered', an);
      await o.db.into(o.db.orderEvents).insert(OrderEventsCompanion.insert(
            id: 'yerel-olusturuldu',
            orderId: siparis,
            eventType: 'created',
            clientEventId: olusturuldu,
            occurredAt: an,
            payload: Value(jsonEncode({'order_id': siparis})),
          ));
      await o.kuyrugaYaz(olusturuldu, siparis, id: 3, durum: 'rejected');
      // Tohumlanmış atama olayı atanan kişiyi taşımıyor.
      await o.db.into(o.db.orderEvents).insert(OrderEventsCompanion.insert(
            id: 'yerel-atama',
            orderId: siparis,
            eventType: 'assigned',
            clientEventId: 'atama-olayi',
            occurredAt: an,
            payload: Value(jsonEncode({'order_id': siparis})),
          ));

      await o.motor.denetle();

      final kuyruk = await o.kuyruk();
      final olustur = kuyruk.singleWhere((r) => r.clientEventId == olusturuldu);
      expect(olustur.status, 'pending');
      expect(kuyruk.where((r) => r.clientEventId == olusturuldu), hasLength(1), reason: 'ikinci satır yazılmaz');
      final yuk = jsonDecode(olustur.payload) as Map<String, dynamic>;
      expect(yuk['order'], containsPair('customer_id', 'musteri-1'));
      expect(yuk['order'], containsPair('payment_type', 'havale'));
      expect(yuk['order'], containsPair('code', 108), reason: 'bayinin numarası geri istenir');
      final atama = kuyruk.singleWhere((r) => r.clientEventId == 'atama-olayi');
      expect(jsonDecode(atama.payload), containsPair('assigned_user_id', 'kurye-1'));
      expect((yuk['lines'] as List).single, containsPair('qty', 3));
      final teslimSatiri = kuyruk.singleWhere((r) => r.clientEventId == teslim);
      expect(olustur.id, lessThan(teslimSatiri.id), reason: 'aynı anda "oluşturuldu" önce gitmeli');
    });

    test('defter kaydı özgün kimliğiyle gider; sipariş satırı hiç gönderilmez', () async {
      await o.yereldeDefter('019f0000-0000-7000-8000-0000000000d1', 'defter-olayi');
      await o.db.into(o.db.orderLines).insert(OrderLinesCompanion.insert(
            id: 'yalniz-satir',
            orderId: siparis,
            productName: 'Damacana',
            unitPriceKurus: 9000,
            qty: 1,
            lineTotalKurus: 9000,
          ));

      await o.motor.denetle();

      final kuyruk = await o.kuyruk();
      expect([for (final r in kuyruk) (r.clientEventId, r.entityType, r.op)], [
        ('defter-olayi', 'ledger', 'entry'),
      ]);
    });
  });

  group('Zamanlama', () {
    late DenetimOrtami o;
    setUp(() async {
      o = DenetimOrtami();
      await o.ilkIndirmeBitti();
    });
    tearDown(() => o.kapat());
    final t0 = DateTime.utc(2026, 12, 1, 10);

    test('ilk tur denetler, hemen ardından denetlemez', () async {
      expect(await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0), isNotNull);
      expect(await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0.add(const Duration(minutes: 5))),
          isNull);
      expect(o.sunucu.ozetCagrisi, 1);
    });

    test('bağlı kayıt eksikse kısa aralıkla, değilse uzun aralıkla yeniden denetler', () async {
      await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0);
      await o.motor.gerekirseDenetle(eksikBaglanti: true, simdi: t0.add(kDenetimEnKisaAralik));
      await o.motor.gerekirseDenetle(
          eksikBaglanti: false, simdi: t0.add(kDenetimEnKisaAralik + kDenetimAraligi));
      expect(o.sunucu.ozetCagrisi, 3);
    });

    PullResponse yanit({required int sayac, String? donem}) =>
        PullResponse(mode: 'delta', cursor: sayac, hasMore: false, currentSeq: sayac, syncEpoch: donem);

    test('SENKRON DÖNEMİ: ilk görülen dönem yalnız kaydedilir; değişen dönem aralığı beklemeden denetim açar',
        () async {
      await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0);
      o.sunucu.pullQueue.add(yanit(sayac: 0, donem: 'donem-1'));
      await o.motor.pull();
      expect((await o.db.syncState()).syncEpoch, 'donem-1');
      expect(await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0.add(const Duration(minutes: 5))),
          isNull, reason: 'yükseltme anı bir geri dönüş değildir');

      o.sunucu.pullQueue.add(yanit(sayac: 0, donem: 'donem-2'));
      await o.motor.pull();

      expect(await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0.add(const Duration(minutes: 6))),
          isNotNull, reason: 'sunucu yedekten döndü: 6 saat beklenmez');
      expect(await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0.add(const Duration(minutes: 7))),
          isNull, reason: 'zorunluluk denetim koşunca söner');
    });

    test('SAYAÇ GERİLEDİ: dönem komutu unutulsa da telefon geri dönüşü kendisi görür', () async {
      await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0);
      await (o.db.update(o.db.syncMeta)).write(const SyncMetaCompanion(lastPulledSeq: Value(500)));
      o.sunucu.pullQueue.add(yanit(sayac: 120));

      await o.motor.pull();

      expect(await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0.add(const Duration(minutes: 5))),
          isNotNull);
    });

    test('denetim ucu düşerse tur düşmez, null döner', () async {
      o.sunucu.bozuk = true;
      expect(await o.motor.gerekirseDenetle(eksikBaglanti: false, simdi: t0), isNull);
    });
  });

  group('Bağlı kayıt eksik', () {
    late DenetimOrtami o;
    setUp(() async {
      o = DenetimOrtami();
      await o.ilkIndirmeBitti();
    });
    tearDown(() => o.kapat());

    PushResponse eksikYaniti(List<Map<String, Object?>> olaylar) => PushResponse(
          currentSeq: 0,
          results: [
            for (final e in olaylar)
              EventResult(
                clientEventId: e['client_event_id'] as String,
                status: 'rejected',
                reason: 'missing_parent',
                eksikTip: 'customer',
                eksikKimlik: 'm1',
              ),
          ],
        );

    test('karantinaya düşmez: sırada bekler, servis denetimi tetikler', () async {
      await o.kuyrugaYaz('telefon', 'p1');
      o.sunucu.pushHandler = eksikYaniti;

      final ozet = await o.motor.pushPending();

      expect(ozet.eksikBaglanti, 1);
      expect(ozet.kaliciRed, isFalse, reason: 'bant "gönderilemedi" dememeli');
      final r = (await o.kuyruk()).single;
      expect(r.status, 'pending');
      expect(r.attempts, 1);
    });

    test('UÇTAN UCA: sunucu müşteriyi kaybetmiş, telefon numarası tek turda kendiliğinden geçer', () async {
      // 13.11'in küçük kopyası: müşteri telefonda var, sunucuda yok. Telefon numarası gönderiliyor.
      const musteri = '019f0000-0000-7000-8000-00000000000c';
      await (o.db.update(o.db.syncMeta)).write(const SyncMetaCompanion(authToken: Value('jeton')));
      await o.yereldeMusteri(musteri, 'Kaybolan Müşteri', '2026-11-14T12:00:00.000Z');
      await o.kuyrugaYaz('telefon-numarasi', 'tel-1', id: 7);
      o.sunucu.pushHandler = (olaylar) => PushResponse(currentSeq: 0, results: [
            for (final e in olaylar)
              if (e['entity_type'] == 'customer') ...[
                // Sunucu müşteriyi yazar.
                (() {
                  o.sunucudaMusteri(musteri, 'Kaybolan Müşteri', e['occurred_at'] as String);
                  return EventResult(clientEventId: e['client_event_id'] as String, status: 'applied');
                })(),
              ] else
                o.sunucu.satirlar['customer']?.containsKey(musteri) ?? false
                    ? EventResult(clientEventId: e['client_event_id'] as String, status: 'applied')
                    : EventResult(
                        clientEventId: e['client_event_id'] as String,
                        status: 'rejected',
                        reason: 'missing_parent',
                        eksikTip: 'customer',
                        eksikKimlik: musteri,
                      ),
          ]);
      final servis = SyncService(o.db, api: o.sunucu);

      final sonuc = await servis.syncNow();

      expect(sonuc.ok, isTrue, reason: 'bayi hiçbir bant görmemeli');
      expect({for (final r in await o.kuyruk()) r.clientEventId: r.status}['telefon-numarasi'], 'acked');
      expect(o.sunucu.satirlar['customer'], contains(musteri));
      servis.dispose();
    });

    test('eşiğe gelince karantinaya düşer: bağlı kayıt hiçbir yerde yok demektir', () async {
      await o.kuyrugaYaz('telefon', 'p1');
      o.sunucu.pushHandler = eksikYaniti;

      for (var i = 0; i < eksikBaglantiEsigi; i++) {
        await o.motor.pushPending();
      }

      expect((await o.kuyruk()).single.status, 'rejected');
    });
  });
}
