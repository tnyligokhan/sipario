// KONUM — iki ayrı yol, iki ayrı dikiş.
//
//  1. "Adresten Konum Al": kendi sunucumuza sorar (`POST /geocode`), ADAY döner, doğrusunu
//     KULLANICI seçer. Sağlayıcı (Yandex/Google) anahtarı APK'da DEĞİL sunucudadır.
//  2. "Konum Güncelle": cihazın BULUNDUĞU noktayı yazar — adresten kodlama sokağı bulur, kapıyı
//     bulmaz; doğru pin ancak orada durup alınır.
//
// İkisi de widget testinde platform kanalına/ağa UZANMAZ: `adresAdaylariGetir` ve
// `cihazKonumuOku` dikişlerinden sahte verilir (`sesliGirisUret` deseninin aynısı). Sızan sahte
// bir sonraki testte sessizce yanlış sonuç üretir — tearDown'da ikisi de geri alınır.

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/konum/cihaz_konumu.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/screens/customers/customer_detail_screen.dart';
import 'package:sipario/screens/customers/customer_location_picker.dart';
import 'package:sipario/screens/orders/harita_icerigi.dart';
import 'package:sipario/sync/geocode_api.dart';
import 'package:sipario/theme/app_theme.dart';
import '../support/sahte_harita_tuvali.dart';
import '../support/yetki_yardimcilari.dart';

void main() {
  // ═════════════════════════════════════════════════════════════════════════════════════════
  // GeocodeApi — sunucu yanıtının çözümü
  // ═════════════════════════════════════════════════════════════════════════════════════════

  group('GeocodeApi', () {
    GeocodeApi apiKur(MockClient client) =>
        GeocodeApi(baseUrl: 'https://ornek.test/api/v1', token: 'tk', client: client);

    test('adayları çözer; BOZUK kayıt atlanır, sağlamlar kalır', () async {
      // Tek bozuk kayıt yüzünden bütün listeyi düşürmek kullanıcıyı boş yere adressiz bırakırdı.
      final api = apiKur(MockClient((_) async => http.Response(
            jsonEncode({
              'results': [
                {'text': 'Antalya, Kepez, Bahçe Sk., 5', 'lat': 36.8969, 'lng': 30.7133, 'precision': 'bina'},
                {'text': 'Metinsiz değil ama koordinatsız', 'lat': null, 'lng': 30.7},
                {'text': '', 'lat': 36.9, 'lng': 30.7},
                {'text': 'Antalya, Kepez, Bahçe Sk.', 'lat': 36.9014, 'lng': 30.7221},
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          )));

      final adaylar = await api.ara('Bahçe Sk. no:5', bolge: 'Kepez');

      expect(adaylar, hasLength(2));
      expect(adaylar.first.metin, 'Antalya, Kepez, Bahçe Sk., 5');
      expect(adaylar.first.lat, 36.8969);
      expect(adaylar.first.lng, 30.7133);
      expect(adaylar.first.kesinlik, 'bina');
      // Sunucu kesinlik bildirmediyse en TEMKİNLİ kademe varsayılır.
      expect(adaylar.last.kesinlik, 'semt');
    });

    test('kaynak alanı çözülür; alan YOKSA boş kalır (eski sunucu)', () async {
      final api = apiKur(MockClient((_) async => http.Response(
            jsonEncode({
              'results': [
                {'text': 'Bahçe Sk. 5', 'lat': 36.8969, 'lng': 30.7133, 'source': 'google'},
                {'text': 'Bahçe Sk.', 'lat': 36.9014, 'lng': 30.7221},
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          )));

      final adaylar = await api.ara('Bahçe Sk. no:5');

      expect(adaylar.first.kaynak, 'google');
      // Alanı hiç göndermeyen sunucu bir ARIZA değildir: aday yine gösterilir, etiketi çizilmez.
      expect(adaylar.last.kaynak, '');
    });

    test('bölge yalnız DOLUYSA gövdeye konur', () async {
      late Map<String, dynamic> govde;
      final api = apiKur(MockClient((istek) async {
        govde = jsonDecode(istek.body) as Map<String, dynamic>;
        return http.Response('{"results":[]}', 200);
      }));

      await api.ara('Bahçe Sk. no:5', bolge: '   ');
      expect(govde.containsKey('region'), isFalse, reason: 'boş bölge sorguyu bozar');

      await api.ara('Bahçe Sk. no:5', bolge: 'Kepez');
      expect(govde['region'], 'Kepez');
    });

    test('503: sağlayıcı ayrıntısı taşınmaz, genel ve Türkçe cümle gösterilir', () async {
      final api = apiKur(MockClient((_) async => http.Response(
            jsonEncode({'message': 'Adres servisine ulaşılamadı — birazdan tekrar deneyin.'}),
            503,
            headers: {'content-type': 'application/json; charset=utf-8'},
          )));

      expect(
        () => api.ara('Bahçe Sk. no:5'),
        throwsA(isA<GeocodeException>().having(
          (e) => e.message, 'mesaj', allOf(startsWith('Adres araması yapılamadı'), isNot(contains('servis'))))),
      );
    });

    test('ağ düşerse kullanıcıya çevrimdışı gerçeği söylenir', () async {
      final api = apiKur(MockClient((_) async => throw http.ClientException('kopuk')));

      expect(
        () => api.ara('Bahçe Sk. no:5'),
        throwsA(isA<GeocodeException>()
            .having((e) => e.message, 'mesaj', contains('İnternet bağlantısı kurulamadı'))),
      );
    });
  });

  group('AdresAdayi.kaynakNotu', () {
    test('her sağlayıcı KENDİ adıyla görünür — birleştirme/mutabakat yok', () {
      // Kullanıcı kararı (2026-07-29/2): sonuçlar birleştirilmez. "Google şunu buldu,
      // Yandex bunu" ayrı satırlar hâlinde görünür ve doğrusunu kullanıcı seçer;
      // etiket bu okumanın anahtarıdır.
      const y = AdresAdayi(metin: 'x', lat: 36.9, lng: 30.7, kaynak: 'yandex');
      const g = AdresAdayi(metin: 'x', lat: 36.9, lng: 30.7, kaynak: 'google');
      expect(y.kaynakNotu, 'Yandex');
      expect(g.kaynakNotu, 'Google');
    });

    test('kaynak BİLİNMİYORSA satır sessizce eski gibi çizilir', () {
      // Eski sunucu `source` alanını hiç göndermez; bu, boş bir etiket çizmek için sebep değil.
      const bilinmeyen = AdresAdayi(metin: 'x', lat: 36.9, lng: 30.7);
      expect(bilinmeyen.kaynakNotu, isNull);
    });

    test('tanınmayan kaynak değeri OLDUĞU GİBİ gösterilir', () {
      // Sunucu yarın üçüncü bir sağlayıcı eklerse eski uygulama onu gizlememeli —
      // ham ad göstermek, hiç göstermemekten dürüsttür.
      const yeni = AdresAdayi(metin: 'x', lat: 36.9, lng: 30.7, kaynak: 'opencage');
      expect(yeni.kaynakNotu, 'opencage');
    });
  });

  group('AdresAdayi.kesinlikNotu', () {
    test('yalnız BİNA kesinliğinde uyarı YOKTUR', () {
      const bina = AdresAdayi(metin: 'x', lat: 36.9, lng: 30.7, kesinlik: 'bina');
      const sokak = AdresAdayi(metin: 'x', lat: 36.9, lng: 30.7, kesinlik: 'sokak');
      const semt = AdresAdayi(metin: 'x', lat: 36.9, lng: 30.7, kesinlik: 'semt');

      // "Sokak" kesinliğindeki pin kuryeyi doğru sokağa götürür, doğru kapıya götürmez —
      // bunu sessizce "konum kayıtlı" saymak, güvenilen bir yanlış üretir.
      expect(bina.kesinlikNotu, isNull);
      expect(sokak.kesinlikNotu, 'sokak yaklaşık');
      expect(semt.kesinlikNotu, 'semt yaklaşık');
    });
  });

  group('CihazKonumu.guvenilir', () {
    test('100 m üstü ölçüm kapı adresi sayılmaz', () {
      expect(const CihazKonumu(lat: 36.9, lng: 30.7, dogrulukM: 12).guvenilir, isTrue);
      expect(const CihazKonumu(lat: 36.9, lng: 30.7, dogrulukM: 100).guvenilir, isTrue);
      expect(const CihazKonumu(lat: 36.9, lng: 30.7, dogrulukM: 480).guvenilir, isFalse);
      // Doğruluk bilinmiyorsa (0) güvenilir SAYILMAZ — bilinmeyeni iyi varsaymak yanlış yön.
      expect(const CihazKonumu(lat: 36.9, lng: 30.7, dogrulukM: 0).guvenilir, isFalse);
    });
  });

  // ═════════════════════════════════════════════════════════════════════════════════════════
  // Ekran akışları
  // ═════════════════════════════════════════════════════════════════════════════════════════

  group('Ekranlar', () {
    /// Sahte bulucuya giden adres metinleri — servise NE gönderildiğini kanıtlar.
    late List<String> aramalar;

    setUp(() {
      aramalar = [];
    });

    tearDown(() {
      // Sızan sahte, sonraki testte sessizce yanlış sonuç üretir.
      adresAdaylariGetir = sunucudanAdresAdaylari;
      cihazKonumuOku = gercekCihazKonumu;
    });

    void bulucuKur(List<AdresAdayi> sonuc) {
      adresAdaylariGetir = (db, metin) async {
        aramalar.add(metin);
        return sonuc;
      };
    }

    void bulucuPatlat(String mesaj) {
      adresAdaylariGetir = (db, metin) async => throw GeocodeException(mesaj);
    }

    Future<void> ekranaKoy(WidgetTester tester, Widget ekran) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(theme: SipTheme.acik(), home: ekran));
      await tester.pumpAndSettle();
    }

    Future<void> kapat(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    }

    /// Detayın "Müşteri işlemleri" menüsünden konum sayfasını açar (prototip `LocSheet`).
    Future<void> konumSayfasiniAc(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel('Müşteri işlemleri'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konumu güncelle'));
      await tester.pumpAndSettle();
    }

    /// Sayfanın ana düğmesine basıp gerçek drift yazımının bitmesini bekler.
    Future<void> konumuKaydet(WidgetTester tester) async {
      await tester.tap(find.text('Konumu kaydet'));
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pumpAndSettle();
    }

    Future<String> konumluMusteri(WidgetTester tester, AppDatabase db) async {
      late String id;
      await tester.runAsync(() async {
        id = await CustomerRepository(db).create(
          name: 'Konumlu',
          phones: [PhoneInput(phoneE164: '+905321112233', isPrimary: true)],
          addresses: [
            AddressInput(
              addressText: 'Bahçe Sk. no:5',
              region: 'Kepez',
              label: 'Ev',
              lat: 36.9014,
              lng: 30.7221,
              isPrimary: true,
            ),
          ],
        );
      });
      return id;
    }

    // ── Konum penceresi (prototip LocSheet) ──────────────────────────────────────────────
    // Dilim 5'ten beri konum formda alınmaz; müşteri kartındaki "Konum ekle" / menüdeki
    // "Konumu güncelle" penceresinden alınır. Adres araması, cihaz konumu ve haritaya dokunma
    // aynı pencerededir.

    Future<String> konumsuzMusteri(WidgetTester tester, AppDatabase db, {String? adres}) async {
      late String id;
      await tester.runAsync(() async {
        id = await CustomerRepository(db).create(
          name: 'Konumsuz',
          phones: [PhoneInput(phoneE164: '+905321112233', isPrimary: true)],
          addresses: [if (adres != null) AddressInput(addressText: adres, isPrimary: true)],
        );
      });
      return id;
    }

    /// Detaydaki ilk "Konum ekle" düğmesiyle konum penceresini açar.
    Future<void> konumEkle(WidgetTester tester) async {
      await tester.tap(find.text('Konum ekle').first);
      await tester.pumpAndSettle();
    }

    /// Penceredeki bir seçeneğe dokunup gerçek zamanlı işin (sahte servis) bitmesini bekler.
    Future<void> secenek(WidgetTester tester, String metin) async {
      await tester.tap(find.text(metin));
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
    }

    testWidgets('adresten bul: adaylar çizilir, SEÇİLEN koordinat kaydedilir', (tester) async {
      SahteHaritaTuvali.kur();
      final db = AppDatabase(NativeDatabase.memory());
      bulucuKur(const [
        AdresAdayi(metin: 'Antalya, Kepez, Bahçe Sk.', lat: 36.9014, lng: 30.7221, kesinlik: 'sokak'),
        AdresAdayi(metin: 'Antalya, Kepez, Bahçe Sk., 5', lat: 36.8969, lng: 30.7133, kesinlik: 'bina'),
      ]);
      final id = await konumsuzMusteri(tester, db, adres: 'Bahçe Sk. no:5');
      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));
      await konumEkle(tester);

      expect(find.text('Konum ekle'), findsWidgets, reason: 'pencere başlığı');
      expect(find.text('Haritada bir nokta seçin'), findsOneWidget, reason: 'iğne yokken kayıt kapalı');
      await secenek(tester, 'Adresten bul');

      // Servise giden TEK şey adres metnidir.
      expect(aramalar.single, 'Bahçe Sk. no:5');
      // Konum OTOMATİK atanmaz: iki aday da listede, hiçbiri seçili değil.
      expect(find.text('Antalya, Kepez, Bahçe Sk.'), findsOneWidget);
      expect(find.text('Antalya, Kepez, Bahçe Sk., 5'), findsOneWidget);
      expect(find.text('Haritada bir nokta seçin'), findsOneWidget);
      // Kapı kesinliği olmayan aday uyarısıyla gösterilir.
      expect(find.text('sokak yaklaşık'), findsOneWidget);

      await tester.tap(find.text('Antalya, Kepez, Bahçe Sk., 5'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konumu kaydet'));
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pumpAndSettle();

      late CustomerAddressesData adres;
      await tester.runAsync(() async => adres = await db.select(db.customerAddresses).getSingle());
      expect(adres.lat, 36.8969);
      expect(adres.lng, 30.7133);
      expect(adres.addressText, 'Bahçe Sk. no:5', reason: 'adres metni adayla EZİLMEZ');

      await kapat(tester);
    });

    testWidgets('sonuç yoksa ARIZA denmez — adresi açık yazması istenir', (tester) async {
      SahteHaritaTuvali.kur();
      final db = AppDatabase(NativeDatabase.memory());
      bulucuKur(const []);
      final id = await konumsuzMusteri(tester, db, adres: 'zzz qqq');
      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));
      await konumEkle(tester);
      await secenek(tester, 'Adresten bul');

      expect(find.text(konumBulunamadiMesaji), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('servis arızası ile "bulunamadı" AYRI cümlelerdir', (tester) async {
      SahteHaritaTuvali.kur();
      final db = AppDatabase(NativeDatabase.memory());
      bulucuPatlat('Adres servisine ulaşılamadı — birazdan tekrar deneyin.');
      final id = await konumsuzMusteri(tester, db, adres: 'Bahçe Sk. no:5');
      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));
      await konumEkle(tester);
      await secenek(tester, 'Adresten bul');

      // Kullanıcı beklemeli; adresi tekrar tekrar düzeltmemeli.
      expect(find.text('Adres servisine ulaşılamadı — birazdan tekrar deneyin.'), findsOneWidget);
      expect(find.text(konumBulunamadiMesaji), findsNothing);

      await kapat(tester);
    });

    testWidgets('adres yokken pencere açılmaz, servise HİÇ gidilmez', (tester) async {
      SahteHaritaTuvali.kur();
      final db = AppDatabase(NativeDatabase.memory());
      bulucuKur(const [AdresAdayi(metin: 'Aday', lat: 36.9, lng: 30.7)]);
      final id = await konumsuzMusteri(tester, db);
      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));
      await konumEkle(tester);

      expect(aramalar, isEmpty, reason: 'boş sorgu kota yakar, sunucu da reddederdi');
      expect(find.text('Önce müşteriye adres ekleyin'), findsOneWidget);
      expect(find.text('Bulunduğum yeri kullan'), findsNothing);

      await kapat(tester);
    });

    testWidgets('konum izni yoksa sebep SÖYLENİR, kayıtlı konum korunur', (tester) async {
      final harita = SahteHaritaTuvali.kur();
      final db = AppDatabase(NativeDatabase.memory());
      cihazKonumuOku = () async => throw const KonumHatasi(
            'Konum izni kapalı — telefon ayarlarından Sipario için konum iznini açın.',
            ayarlaraYonlendir: true,
          );
      final id = await konumsuzMusteri(tester, db, adres: 'Bahçe Sk. no:5');
      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));
      await konumEkle(tester);
      harita.zemineDokun(const HaritaNoktasi(36.9014, 30.7221));
      await tester.pumpAndSettle();

      await secenek(tester, 'Bulunduğum yeri kullan');

      expect(find.textContaining('telefon ayarlarından'), findsOneWidget);
      // Haritadan konan iğne hata yüzünden silinmez; pencere kullanılabilir kalır.
      expect(find.text('Konumu kaydet'), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('detayda kayıtlı konum CİHAZ konumuyla güncellenir, adres metni bozulmaz',
        (tester) async {
      SahteHaritaTuvali.kur();
      final db = AppDatabase(NativeDatabase.memory());
      final customerId = await konumluMusteri(tester, db);
      cihazKonumuOku = () async => const CihazKonumu(lat: 36.8969, lng: 30.7133, dogrulukM: 9);

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: customerId, writable: true, yetki: tamYetki));

      expect(find.text('Konum kayıtlı'), findsOneWidget);
      await konumSayfasiniAc(tester);
      await tester.tap(find.text('Bulunduğum yeri kullan'));
      await tester.pumpAndSettle();
      await konumuKaydet(tester);

      late CustomerAddressesData adres;
      await tester.runAsync(() async {
        adres = await db.select(db.customerAddresses).getSingle();
      });
      expect(adres.lat, 36.8969);
      expect(adres.lng, 30.7133);
      // Bu akış YALNIZ koordinat yazar: metin, bölge ve etiket olduğu gibi kalır.
      expect(adres.addressText, 'Bahçe Sk. no:5');
      expect(adres.region, 'Kepez');
      expect(adres.label, 'Ev');

      await kapat(tester);
    });

    testWidgets('haritaya dokunulan nokta kaydedilir; dokunmadan kaydet kapalıdır', (tester) async {
      final harita = SahteHaritaTuvali.kur();
      final db = AppDatabase(NativeDatabase.memory());
      final customerId = await konumluMusteri(tester, db);

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: customerId, writable: true, yetki: tamYetki));
      await konumSayfasiniAc(tester);
      expect(find.text('Kapının yerine dokunun'), findsNothing, reason: 'iğne varken ipucu gizli');

      // Kayıtlı iğne zaten var ama DEĞİŞMEDİ: aynı noktayı yeniden yazmak boş bir outbox olayıdır.
      await konumuKaydet(tester);
      late CustomerAddressesData once;
      await tester.runAsync(() async => once = await db.select(db.customerAddresses).getSingle());
      expect(once.lat, 36.9014, reason: 'değişmeyen iğne yazılmaz');

      harita.zemineDokun(const HaritaNoktasi(36.88, 30.70));
      await tester.pumpAndSettle();
      await konumuKaydet(tester);

      late CustomerAddressesData adres;
      await tester.runAsync(() async => adres = await db.select(db.customerAddresses).getSingle());
      expect(adres.lat, 36.88);
      expect(adres.lng, 30.70);
      expect(adres.addressText, 'Bahçe Sk. no:5', reason: 'yalnız koordinat yazılır');

      await kapat(tester);
    });

    testWidgets('salt-okunur kipte konum güncellenmez', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      var okundu = false;
      late String customerId;
      await tester.runAsync(() async {
        customerId = await CustomerRepository(db).create(
          name: 'Konumlu',
          addresses: [
            AddressInput(
                addressText: 'Bahçe Sk. no:5', lat: 36.9014, lng: 30.7221, isPrimary: true),
          ],
        );
      });
      cihazKonumuOku = () async {
        okundu = true;
        return const CihazKonumu(lat: 36.8969, lng: 30.7133, dogrulukM: 9);
      };

      SahteHaritaTuvali.kur();
      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: customerId, writable: false, yetki: tamYetki));
      await konumSayfasiniAc(tester);
      expect(find.text('Bulunduğum yeri kullan'), findsNothing, reason: 'sayfa hiç açılmamalı');
      expect(find.text('Aboneliğiniz sona erdiği için yeni kayıt eklenemiyor'), findsOneWidget);

      // Yazma kapısı ÖNCE çalışır: izin yokken cihazın konumu hiç okunmaz (izin diyaloğu bile
      // açılmaz — kullanıcıya yapamayacağı bir işi teklif etmeyiz).
      expect(okundu, isFalse);
      late CustomerAddressesData adres;
      await tester.runAsync(() async {
        adres = await db.select(db.customerAddresses).getSingle();
      });
      expect(adres.lat, 36.9014);

      await kapat(tester);
    });

    testWidgets('oturum yoksa adres araması dürüstçe reddedilir', (tester) async {
      // Dikiş SAHTELENMEZ: gerçek `sunucudanAdresAdaylari` koşar ve token olmadığı için ağa
      // hiç çıkmaz. Testin ağa uzanmadığının kanıtı da budur.
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
            .write(const SyncMetaCompanion(authToken: Value(null)));
      });

      await expectLater(
        () => sunucudanAdresAdaylari(db, 'Bahçe Sk. no:5'),
        throwsA(isA<GeocodeException>()
            .having((e) => e.message, 'mesaj', contains('oturum gerekir'))),
      );

      await tester.runAsync(db.close);
    });

    test('3 karakterden kısa sorgu sunucuya HİÇ gitmez', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      // Sunucu da reddederdi; buradan çıkmaması bir tur ağ ve bir tur kota tasarrufudur.
      await expectLater(
        () => sunucudanAdresAdaylari(db, 'ab'),
        throwsA(isA<GeocodeException>()
            .having((e) => e.message, 'mesaj', contains('en az 3 karakter'))),
      );
    });
  });
}
