// BAYİ AYRIMI (2026-12-01, şema v33) — telefonda başka bayiyle giriş hiçbir kaydı silmez ve
// hiçbir kaydı öteki bayiye taşımaz.
//
// Arıza (test sunucusunda ölçüldü): telefon Test Bayi'den demo hesabına geçti; Test Bayi'nin
// müşterileri ve gönderilmemiş arama kayıtları demo bayinin oturumuyla gitti. Bir kısmı yanlış
// bayiye yazıldı, kalanı kalıcı karantinaya düştü ve tek "çözüm" uygulama verisini silmekti.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sipario/auth/session.dart';
import 'package:sipario/data/bayi_dosyalari.dart';
import 'package:sipario/data/outbox.dart';
import 'package:sipario/sync/sync_api.dart';
import 'package:sipario/sync/sync_engine.dart';

import '../support/bayi_ortami.dart';

void main() {
  final an = DateTime.utc(2026, 12, 1);

  group('BayiKarari — kimin dosyası', () {
    BayiKarari ver({String? dosyaBayisi, String? dosyaKullanicisi, bool veri = true, String? yeni = 'b'}) =>
        BayiKarari.ver(
          dosyaBayisi: dosyaBayisi,
          dosyaKullanicisi: dosyaKullanicisi,
          dosyadaVeriVar: veri,
          yeniBayi: yeni,
          yeniKullanici: 'u2',
          an: an,
        );

    test('aynı bayi: dosya değişmez (harf farkı aynı bayidir)', () {
      expect(ver(dosyaBayisi: 'B').degisim, isFalse);
    });

    test('başka bayi: eski dosya bayi adıyla kenara, yenisi bayi sonra kullanıcı adıyla aranır', () {
      final k = ver(dosyaBayisi: 'a');
      expect(k.degisim, isTrue);
      expect(k.eskiAnahtar, 'a');
      expect(k.yeniAdaylar, ['b', 'kullanici_u2']);
    });

    test('bayisi bilinmeyen BOŞ dosya kimseye ait değildir: değişmez', () {
      expect(ver(veri: false).degisim, isFalse);
    });

    test('bayisi bilinmeyen dolu dosyaya aynı kullanıcı girerse değişmez', () {
      expect(ver(dosyaKullanicisi: 'U2').degisim, isFalse);
    });

    test('bayisi bilinmeyen dolu dosyaya başka kullanıcı girerse kullanıcı adıyla kenara alınır', () {
      final k = ver(dosyaKullanicisi: 'u1');
      expect(k.degisim, isTrue);
      expect(k.eskiAnahtar, 'kullanici_u1');
    });

    test('sahibi hiç bilinmeyen dolu dosya zaman damgalı adla kenara alınır, silinmez', () {
      expect(ver().eskiAnahtar, 'bilinmeyen_${an.millisecondsSinceEpoch}');
    });

    test('bayisini söylemeyen yanıtla değişim aranmaz', () {
      expect(ver(dosyaBayisi: 'a', yeni: null).degisim, isFalse);
    });
  });

  group('DiskBayiDosyalari — taşıma', () {
    late Directory dizin;
    late DiskBayiDosyalari dosyalar;

    String yol(String ad) => p.join(dizin.path, ad);
    void yaz(String ad, String icerik) => File(yol(ad)).writeAsStringSync(icerik);
    String? oku(String ad) => File(yol(ad)).existsSync() ? File(yol(ad)).readAsStringSync() : null;

    setUp(() {
      dizin = Directory.systemTemp.createTempSync('bayi_dosyalari_');
      dosyalar = DiskBayiDosyalari(dizin: () async => dizin.path, saat: () => an);
    });
    tearDown(() => dizin.deleteSync(recursive: true));

    test('etkin dosya eşlikçisiyle kenara alınır, yeni bayinin dosyası etkin olur', () async {
      yaz('sipario.db', 'A verisi');
      yaz('sipario.db-journal', 'A günlüğü');
      yaz('sipario_b.db', 'B verisi');

      final etkin = await dosyalar.degistir(eskiAnahtar: 'a', yeniAdaylar: ['b']);

      expect(etkin, 'b');
      expect(oku('sipario.db'), 'B verisi');
      expect(oku('sipario_a.db'), 'A verisi');
      expect(oku('sipario_a.db-journal'), 'A günlüğü');
      expect(oku('sipario.db-journal'), isNull, reason: 'A\'nın günlüğü B\'nin dosyasına uygulanmamalı');
    });

    test('yeni bayinin dosyası yoksa etkin dosya kalmaz; açılınca boş kurulur', () async {
      yaz('sipario.db', 'A verisi');

      expect(await dosyalar.degistir(eskiAnahtar: 'a', yeniAdaylar: ['b']), isNull);
      expect(oku('sipario.db'), isNull);
      expect(oku('sipario_a.db'), 'A verisi');
    });

    test('kenarda aynı adla dosya varsa ÜSTÜNE YAZILMAZ, ikisi de korunur', () async {
      yaz('sipario.db', 'A yeni');
      yaz('sipario_a.db', 'A eski');

      await dosyalar.degistir(eskiAnahtar: 'a', yeniAdaylar: ['b']);

      expect(oku('sipario_a.db'), 'A eski');
      expect(oku('sipario_a_${an.millisecondsSinceEpoch}.db'), 'A yeni');
    });

    test('A → B → A: A\'nın dosyası kaldığı yerden geri gelir', () async {
      yaz('sipario.db', 'A verisi');
      await dosyalar.degistir(eskiAnahtar: 'a', yeniAdaylar: ['b']);
      yaz('sipario.db', 'B verisi'); // B için açılan yeni dosya

      await dosyalar.degistir(eskiAnahtar: 'b', yeniAdaylar: ['a']);

      expect(oku('sipario.db'), 'A verisi');
      expect(oku('sipario_b.db'), 'B verisi');
    });
  });

  group('Kuyruk damgası', () {
    late BayiOrtami o;
    setUp(() => o = BayiOrtami());
    tearDown(() => o.kapat());

    test('yazılan olay dosyanın bayisini taşır', () async {
      await o.dosyaSahibi(bayi: 'bayi-a');
      await enqueueOutbox(o.db,
          entityType: 'customer', op: 'upsert', payload: {'id': 'm1'}, occurredAt: 'x', clientEventId: 'e1');

      expect((await o.satir('e1')).tenantId, 'bayi-a');
    });

    test('bayisi bilinmeyen dosyada damgasız yazılır', () async {
      await enqueueOutbox(o.db,
          entityType: 'customer', op: 'upsert', payload: {'id': 'm1'}, occurredAt: 'x', clientEventId: 'e1');

      expect((await o.satir('e1')).tenantId, isNull);
    });
  });

  group('Gönderim ve yanıt', () {
    late BayiOrtami o;
    setUp(() => o = BayiOrtami());
    tearDown(() => o.kapat());

    test('damgalı olay damgasını taşır, damgasız olay anahtarı hiç taşımaz', () async {
      await o.dosyaSahibi(bayi: 'bayi-a');
      await o.kuyrukSatiri('damgali', bayi: 'bayi-a');
      await o.kuyrukSatiri('eski');

      await o.motor.pushPending();

      expect(o.gidenDamga('damgali'), 'bayi-a');
      expect(o.gidenDamga('eski'), '<yok>');
    });

    test('başka bayinin damgasını taşıyan satır GÖNDERİLMEZ ve SİLİNMEZ', () async {
      await o.dosyaSahibi(bayi: 'bayi-a');
      await o.kuyrukSatiri('benim', bayi: 'bayi-a');
      await o.kuyrukSatiri('yabanci', bayi: 'bayi-b');

      await o.motor.pushPending();

      expect(o.gidenOlaylar(), ['benim']);
      expect((await o.satir('yabanci')).status, 'pending');
    });

    test('bayisi bilinmeyen dosya ilk yanıtla bayiyi öğrenir ve damgasız kuyruğu damgalar', () async {
      await o.kuyrukSatiri('gonderilecek');
      await o.kuyrukSatiri('karantinada', durum: 'rejected');
      o.api.tenantId = 'bayi-a';

      await o.motor.pushPending();

      expect((await o.meta()).tenantId, 'bayi-a');
      expect((await o.satir('karantinada')).tenantId, 'bayi-a');
    });

    test('yanıtın bayisi dosyanınkiyle uyuşmazsa çekme HİÇBİR ŞEY YAZMAZ ve durur', () async {
      await o.dosyaSahibi(bayi: 'bayi-a', imlec: 5);
      o.api.tenantId = 'bayi-b';
      o.api.pullQueue.add(PullResponse(
        mode: 'delta',
        cursor: 6,
        hasMore: false,
        currentSeq: 6,
        tenantId: 'bayi-b',
        changes: [
          {
            'seq': 6,
            'entity_type': 'customer',
            'entity_id': 'm-b',
            'op': 'upsert',
            'payload': {'id': 'm-b', 'name': 'B Müşterisi', 'updated_occurred_at': 'x'},
            'occurred_at': 'x',
          },
        ],
      ));

      await expectLater(o.motor.pull(), throwsA(isA<BayiUyusmazligi>()));

      expect(await o.db.select(o.db.customers).get(), isEmpty);
      expect((await o.meta()).lastPulledSeq, 5, reason: 'imleç ilerlerse o değişiklik bir daha gelmez');
    });

    test('karantina yeniden denemesi yalnız reddedilenleri sıraya alır, onaylananlara dokunmaz', () async {
      await o.kuyrukSatiri('red', durum: 'rejected');
      await o.kuyrukSatiri('onay', durum: 'acked');

      expect(await o.motor.karantinayiYenidenDene(yapim: 1), 1);

      expect((await o.satir('red')).status, 'pending');
      expect((await o.satir('onay')).status, 'acked',
          reason: '1.17.0 penceresi onaylanmış olayları yeniden gönderiyordu; kayıt kayması buradan çıktı');
    });
  });

  group('Giriş', () {
    late BayiOrtami o;
    setUp(() => o = BayiOrtami());
    tearDown(() => o.kapat());

    test('aynı bayiye giriş oturumu bu dosyaya yazar ve bayiyi kaydeder', () async {
      await o.dosyaSahibi(bayi: 'bayi-a', kullanici: 'kullanici-1', imlec: 10);

      expect(await o.girisYap(), isA<GirisTamam>());

      final meta = await o.meta();
      expect(meta.authToken, 'jeton-kullanici-1');
      expect(meta.tenantId, 'bayi-a');
    });

    test('başka bayiye giriş bu dosyaya HİÇBİR ŞEY yazmaz ve değişimi döndürür', () async {
      await o.dosyaSahibi(bayi: 'bayi-a', kullanici: 'kullanici-1', imlec: 10);
      await o.kuyrukSatiri('a-kaydi', bayi: 'bayi-a');
      o.giris
        ..bayi = 'bayi-b'
        ..kullanici = 'kullanici-2';

      final sonuc = await o.girisYap();

      expect(sonuc, isA<BayiDegisimi>());
      final degisim = sonuc as BayiDegisimi;
      expect(degisim.karar.eskiAnahtar, 'bayi-a');
      expect(degisim.karar.yeniAdaylar.first, 'bayi-b');
      final meta = await o.meta();
      expect(meta.authToken, isNull);
      expect(meta.tenantId, 'bayi-a');
      expect((await o.satir('a-kaydi')).status, 'pending', reason: 'A\'nın kaydı A\'nın dosyasında bekler');
    });

    test('değişim oturumu YENİ dosyaya yazar; cihaz kimliği telefonla birlikte taşınır', () async {
      await o.dosyaSahibi(bayi: 'bayi-a', kullanici: 'kullanici-1', imlec: 10);
      o.giris.bayi = 'bayi-b';
      final degisim = await o.girisYap() as BayiDegisimi;
      final yeni = BayiOrtami();
      addTearDown(yeni.kapat);

      await degisim.yaz(yeni.db);

      final meta = await yeni.meta();
      expect(meta.tenantId, 'bayi-b');
      expect(meta.authToken, isNotNull);
      expect(meta.deviceId, degisim.deviceId);
    });

    test('bayisi bilinmeyen eski dosyaya aynı kullanıcı girince damgasız kuyruk o bayiyle damgalanır', () async {
      await o.dosyaSahibi(kullanici: 'kullanici-1', imlec: 10);
      await o.kuyrukSatiri('eski');

      expect(await o.girisYap(), isA<GirisTamam>());

      expect((await o.satir('eski')).tenantId, 'bayi-a');
    });
  });
}
