import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/screens/customers/customer_detail_screen.dart';
import 'package:sipario/screens/customers/customer_form_ops.dart';
import 'package:sipario/screens/customers/customer_form_screen.dart';
import 'package:sipario/screens/customers/customer_widgets.dart';
import 'package:sipario/theme/app_theme.dart';
import '../support/yetki_yardimcilari.dart';

/// SİPARİO 3.0 müşteri ekranları — liste satırı, bakiye kartı, tahsilat, düzeltme, çoklu telefon,
/// adres bölgesi ve salt-okunur kapısı.
///
/// Widget-test sahte zamanında HER gerçek drift çağrısı `tester.runAsync` içinde beklenir
/// (Dilim 1-3 dersi: düz Future sorgular da asılır). Akışa abone db widget-testte KAPATILMAZ —
/// bellek-içi db süreç sonunda gider. Dar ekranda taşma olmasın diye viewport büyütülür.
/// MÜŞTERİ — DEFTER, TAHSİLAT ve FORM.
///
/// Bölme gerekçesi: `ui_musteri_test.dart` başlığı.
void main() {

  /// Gerçek zamanda birkaç tur bekleyip kare çizer. TEK tur YETMEZ: müşteri detayındaki
  /// StreamBuilder'lar iç içedir (müşteri → telefon/adres → defter); içteki akış ancak
  /// dıştaki veri gösterildikten SONRA abone olur, yani her katman kendi turunu ister.
  Future<void> akislariBekle(WidgetTester tester, {int tur = 4}) async {
    for (var i = 0; i < tur; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pump();
    }
  }

  /// Test ağacı: gerçek tema (jetonlar ThemeExtension'dan gelsin) + geniş viewport.
  Future<void> ekranaKoy(WidgetTester tester, Widget ekran) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: SipTheme.acik(), home: ekran));
    await akislariBekle(tester);
  }

  /// Kapanış: ağacı boşalt + bekleyen zamanlayıcılar (toast/parıltı) sönsün.
  Future<void> kapat(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  /// Müşteri formunu (sheet) tek başına açar — liste ekranının arama kutusu ağaca karışmasın,
  /// böylece `find.byType(TextField)` sırası formun kendi alanlarıdır: ad · telefon(lar) ·
  /// adres · bölge · not.
  Future<void> formuAc(WidgetTester tester, AppDatabase db) async {
    await ekranaKoy(
      tester,
      Builder(
        builder: (ctx) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => musteriEkleSheet(ctx, db: db),
              child: const Text('AÇ'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('AÇ'));
    await tester.pumpAndSettle();
  }

  /// Kaydet düğmesine basıp asenkron yazmanın (mükerrer sorgusu + repo) bitmesini bekler.
  Future<void> kaydetVeBekle(WidgetTester tester, String etiket) async {
    await tester.tap(find.text(etiket));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
  }

  group('Defter (prototip hesap hareketleri)', () {
    testWidgets('etiketler prototipin sözcükleri: Veresiye · Tahsilat · Alacak',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      late String id;
      await tester.runAsync(() async {
        id = await CustomerRepository(db).create(name: 'Dört Hareket');
        final ledger = LedgerRepository(db);
        await ledger.borcEkle(id, 10000);
        await ledger.tahsilat(id, 2000, 'nakit');
        await ledger.alacak(id, 1000);
      });

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));

      expect(find.text('Veresiye'), findsOneWidget);
      expect(find.text('Tahsilat'), findsOneWidget);
      expect(find.text('· Nakit'), findsOneWidget, reason: 'tahsilatın türü başlığın yanında');
      expect(find.text('Alacak'), findsOneWidget);
      expect(find.text('Borç'), findsNothing, reason: 'eski etiket');
      // Tasarımda olmayan iki etiket:
      expect(find.text('Sipariş borcu'), findsNothing);
      expect(find.text('Alacak / indirim'), findsNothing);

      await kapat(tester);
    });

    testWidgets('hareket satırına dokunmak ters kayıt AÇMAZ (prototipte satır tıklanmaz)',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      late String id;
      await tester.runAsync(() async {
        id = await CustomerRepository(db).create(name: 'Dokunulmaz Defter');
        await LedgerRepository(db).borcEkle(id, 4500);
      });

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));

      await tester.tap(find.text('Veresiye'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Ters kayıtla düzelt'), findsNothing);
      // APPEND-ONLY değişmedi: kaynak satır yerinde, hiçbir kayıt eklenmedi/silinmedi.
      late List<LedgerEntry> hepsi;
      await tester.runAsync(() async {
        hepsi = await (db.select(db.ledgerEntries)..where((e) => e.customerId.equals(id))).get();
      });
      expect(hepsi, hasLength(1));

      await kapat(tester);
    });
  });

  group('Tahsilat tutarı (çip yuvarlak tutar, alan KURUŞ)', () {
    testWidgets('kısayollar borçtan küçük tutarlardır; Tamamı kuruşuyla doldurur', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      late String id;
      await tester.runAsync(() async {
        id = await CustomerRepository(db).create(name: 'Küsuratlı Borç');
        await LedgerRepository(db).borcEkle(id, 35050);
      });

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));
      await tester.tap(find.text('Tahsilat al'));
      await tester.pumpAndSettle();

      final alan = find.byType(TextField).first;
      // Ön dolgu açık borcun TAMAMI, kuruşuyla: "borcu tam kapat" en sık iştir ve kart/havale
      // tahsilatında kuruş gerçektir (payment_type nakit|kart|havale).
      expect(tester.widget<TextField>(alan).controller?.text, '350,50');
      expect(find.text('Yarısı'), findsNothing, reason: 'prototipte yok');
      expect(find.text('₺500'), findsNothing, reason: 'borçtan büyük kısayol önerilmez');

      await tester.tap(find.text('₺100'));
      await tester.pump();
      expect(tester.widget<TextField>(alan).controller?.text, '100');
      expect(find.text('Kalan borç ₺250,50'), findsOneWidget);

      await tester.tap(find.text('Tamamı'));
      await tester.pump();
      expect(tester.widget<TextField>(alan).controller?.text, '350,50');

      // Kuruş YAZILABİLİR: ayraç süzülmez, TR yazımını `parseKurus` çözer.
      await tester.enterText(alan, '12,34');
      await tester.pump();
      expect(tester.widget<TextField>(alan).controller?.text, '12,34');

      await kapat(tester);
    });
  });

  group('Müşteri formu (prototip CustomerFormSheet / CustomerEditSheet)', () {
    /// Mükerrer numara sorgusu gerçek drift'e gider — yazdıktan sonra gerçek zamanda beklenir.
    Future<void> yazVeBekle(WidgetTester tester, Finder alan, String metin) async {
      await tester.enterText(alan, metin);
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();
    }

    Finder ipucuylu(String ipucu) =>
        find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == ipucu);

    Future<(Customer, List<CustomerPhone>, CustomerAddressesData)> kayitliMusteri(
        WidgetTester tester, AppDatabase db) async {
      late Customer musteri;
      late List<CustomerPhone> telefonlar;
      late CustomerAddressesData adres;
      await tester.runAsync(() async {
        final id = await CustomerRepository(db).create(
          name: 'Düzenlenen',
          phones: [PhoneInput(phoneE164: '+905321112233', isPrimary: true)],
          addresses: [
            AddressInput(
                addressText: 'Bahçe Sk. no:5', region: 'Kepez', lat: 36.9, lng: 30.7, isPrimary: true),
          ],
        );
        musteri = await (db.select(db.customers)..where((c) => c.id.equals(id))).getSingle();
        telefonlar = await db.select(db.customerPhones).get();
        adres = await db.select(db.customerAddresses).getSingle();
      });
      return (musteri, telefonlar, adres);
    }

    Future<void> duzenlemeyiAc(WidgetTester tester, AppDatabase db, Customer m,
        List<CustomerPhone> tel, CustomerAddressesData adres) async {
      await ekranaKoy(
        tester,
        Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    musteriDuzenleSheet(ctx, db: db, musteri: m, telefonlar: tel, adres: adres),
                child: const Text('AÇ'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('AÇ'));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();
    }

    testWidgets('gruplar prototipteki gibi; konum formda değil, kayıttan sonra karttan', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await formuAc(tester, db);

      expect(find.text('Yeni müşteri'), findsOneWidget);
      expect(find.text('Ad ve telefon yeterli, gerisi sonra da eklenir'), findsOneWidget);
      for (final baslik in ['Kişi', 'Teslimat adresi', 'Kurye notu']) {
        expect(find.text(baslik), findsOneWidget);
      }
      expect(find.text('İlçe'), findsOneWidget, reason: 'ilçe geri geldi (ENVANTER karar 28)');
      expect(find.text('Konum Al'), findsNothing);
      expect(find.text('Konumu adres satırındaki işaretten ya da sonra müşteri kartından ekleyebilirsiniz'), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('telefon alanı eklenip silinebilir (en çok 3)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await formuAc(tester, db);

      // Açılışta: ad · telefon · adres · ilçe · not
      expect(find.byType(TextField), findsNWidgets(5));
      expect(find.text('Telefon ekle (1/3)'), findsOneWidget);

      await tester.tap(find.text('Telefon ekle (1/3)'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNWidgets(6));
      expect(find.text('Telefon 2'), findsOneWidget);
      expect(find.text('Telefon ekle (2/3)'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Telefonu sil'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNWidgets(5));
      expect(find.text('Telefon 2'), findsNothing);

      await kapat(tester);
    });

    testWidgets('kaydet düğmesi eksik olanı söyler', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await formuAc(tester, db);

      expect(find.text('Ad ve telefon girin'), findsOneWidget);
      await yazVeBekle(tester, ipucuylu('Örn. Gül Tekin'), 'Gül Tekin');
      expect(find.text('Telefonu tamamlayın'), findsOneWidget);
      await yazVeBekle(tester, ipucuylu('05xx xxx xx xx'), '0532');
      expect(find.text('Telefonu tamamlayın'), findsOneWidget);
      await yazVeBekle(tester, ipucuylu('05xx xxx xx xx'), '0532 444 55 66');
      expect(find.text('Müşteriyi kaydet'), findsOneWidget);
      await yazVeBekle(tester, ipucuylu('Örn. Gül Tekin'), '');
      expect(find.text('Ad girin'), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('aynı numara başka müşterideyse kayıt DURUR, "Kartı aç" o müşteriyi döner',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      late String ayse;
      await tester.runAsync(() async {
        ayse = await CustomerRepository(db).create(
            name: 'Ayşe Yılmaz',
            phones: [PhoneInput(phoneE164: '+905321112233', isPrimary: true)]);
      });
      MusteriFormSonucu? sonuc;
      await ekranaKoy(
        tester,
        Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async => sonuc = await musteriEkleSheet(ctx, db: db),
                child: const Text('AÇ'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('AÇ'));
      await tester.pumpAndSettle();

      await yazVeBekle(tester, ipucuylu('Örn. Gül Tekin'), 'Yeni Kişi');
      await yazVeBekle(tester, ipucuylu('05xx xxx xx xx'), '0532 111 22 33');

      expect(find.text('Bu numara kayıtlı'), findsNWidgets(2), reason: 'satır hatası + düğme');
      expect(find.textContaining('bu numarayla kayıtlı', findRichText: true), findsOneWidget);

      await tester.tap(find.text('Kartı aç'));
      await tester.pumpAndSettle();
      expect(sonuc?.id, ayse);
      expect(sonuc?.yeni, isFalse);

      late List<Customer> hepsi;
      await tester.runAsync(() async => hepsi = await db.select(db.customers).get());
      expect(hepsi.map((c) => c.name), ['Ayşe Yılmaz'], reason: 'mükerrer kayıt yazılmaz');

      await kapat(tester);
    });

    testWidgets('aynı numarayı iki alana yazmak HATA DEĞİL (sessizce tekilleşir)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await formuAc(tester, db);

      await tester.tap(find.text('Telefon ekle (1/3)'));
      await tester.pumpAndSettle();

      final teller = ipucuylu('05xx xxx xx xx');
      await yazVeBekle(tester, ipucuylu('Örn. Gül Tekin'), 'Tek Numara');
      await yazVeBekle(tester, teller.at(0), '0532 111 22 33');
      await yazVeBekle(tester, teller.at(1), '0532 111 22 33');
      await kaydetVeBekle(tester, 'Müşteriyi kaydet');

      late List<CustomerPhone> telefonlar;
      await tester.runAsync(() async => telefonlar = await db.select(db.customerPhones).get());
      expect(telefonlar, hasLength(1), reason: 'aynı numara bir kez yazılır');
      expect(telefonlar.single.phoneE164, '+905321112233');

      await kapat(tester);
    });

    testWidgets('ilçe yazılır ve kayıtlı ilçeler öneri olarak gelir', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await kayitliMusteri(tester, db); // Kepez'de bir müşteri
      await formuAc(tester, db);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();

      await yazVeBekle(tester, ipucuylu('Örn. Gül Tekin'), 'İlçeli Kişi');
      await yazVeBekle(tester, ipucuylu('05xx xxx xx xx'), '0532 999 88 77');
      await yazVeBekle(tester, ipucuylu('Mahalle, sokak, kapı no'), 'Lara Cad. no:3');
      await tester.tap(find.text('Kepez'));
      await tester.pump();
      await kaydetVeBekle(tester, 'Müşteriyi kaydet');

      late List<CustomerAddressesData> adresler;
      await tester.runAsync(() async => adresler = await db.select(db.customerAddresses).get());
      final yeni = adresler.firstWhere((a) => a.addressText == 'Lara Cad. no:3');
      expect(yeni.region, 'Kepez');
      expect(yeni.lat, isNull, reason: 'konum formdan alınmaz');

      await kapat(tester);
    });

    testWidgets('düzenleme: değişiklik yokken kaydet kapalı, adres aynıysa konum KORUNUR',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final (m, tel, adres) = await kayitliMusteri(tester, db);
      await duzenlemeyiAc(tester, db, m, tel, adres);

      expect(find.text('Bilgileri düzenle'), findsOneWidget);
      expect(find.text('Değişiklik yok'), findsOneWidget);
      expect(find.text('Kurye bu notu siparişin üstünde görür'), findsOneWidget);

      await yazVeBekle(tester, ipucuylu('Örn. zil bozuk, kapıyı çalın'), 'Zil bozuk');
      await kaydetVeBekle(tester, 'Değişiklikleri kaydet');

      late Customer sonra;
      late CustomerAddressesData adresSonra;
      await tester.runAsync(() async {
        sonra = await (db.select(db.customers)..where((c) => c.id.equals(m.id))).getSingle();
        adresSonra = await db.select(db.customerAddresses).getSingle();
      });
      expect(sonra.note, 'Zil bozuk');
      expect(adresSonra.lat, 36.9, reason: 'adres değişmedi, konum yerinde');
      expect(adresSonra.region, 'Kepez');

      await kapat(tester);
    });

    testWidgets('düzenleme: adres değişince eski konum DÜŞER', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final (m, tel, adres) = await kayitliMusteri(tester, db);
      await duzenlemeyiAc(tester, db, m, tel, adres);

      await yazVeBekle(tester, ipucuylu('Mahalle, sokak, kapı no'), 'Yeni Sk. no:9');
      await kaydetVeBekle(tester, 'Değişiklikleri kaydet');

      late CustomerAddressesData adresSonra;
      await tester.runAsync(() async => adresSonra = await db.select(db.customerAddresses).getSingle());
      expect(adresSonra.addressText, 'Yeni Sk. no:9');
      expect(adresSonra.lat, isNull, reason: 'eski koordinat başka adrese aittir');

      await kapat(tester);
    });

    testWidgets('düzenleme: numara başka müşterideyse sahibinin adı yazılır', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final (m, tel, adres) = await kayitliMusteri(tester, db);
      await tester.runAsync(() async {
        await CustomerRepository(db).create(
            name: 'Başka Biri', phones: [PhoneInput(phoneE164: '+905324445566', isPrimary: true)]);
      });
      await duzenlemeyiAc(tester, db, m, tel, adres);

      await yazVeBekle(tester, ipucuylu('05xx xxx xx xx'), '0532 444 55 66');
      expect(find.text('Başka Biri bu numarayla kayıtlı'), findsOneWidget);
      expect(find.text('Bu numara başka müşteride'), findsOneWidget);

      await kapat(tester);
    });
  });

  group('Form yardımcıları (saf)', () {
    test('normalizePhoneTR üç yazımı da E.164 yapar', () {
      expect(normalizePhoneTR('0532 111 22 33'), '+905321112233');
      expect(normalizePhoneTR('5321112233'), '+905321112233');
      expect(normalizePhoneTR('+90 532 111 22 33'), '+905321112233');
      expect(normalizePhoneTR('12345'), isNull);
    });

    // trBuyuk/trKucuk paylaşılan katmanındır — sağlaması ui_temel_test.dart'ta durur, burada
    // tekrarlanmaz (iki kopya = biri düzeltilip diğeri unutulur).

    // BÖLGE KALDIRILDI (2026-07-28): `adresGosterimi` artık yalnız adres metnini döner.
    // Boş/whitespace `null` döner ki çağıran satırı hiç çizmesin — tek başına "—" gösterilmez.
    test('adresGosterimi boş adresi null yapar, doluyu kırpar', () {
      expect(adresGosterimi('Bahçe Sk. no:5'), 'Bahçe Sk. no:5');
      expect(adresGosterimi('  Bahçe Sk. no:5  '), 'Bahçe Sk. no:5');
      expect(adresGosterimi(''), isNull);
      expect(adresGosterimi('   '), isNull);
      expect(adresGosterimi(null), isNull);
    });

    test('tutarGirdisi kuruşu ayrıştırılabilir metne çevirir', () {
      expect(tutarGirdisi(12345), '123,45');
      expect(tutarGirdisi(10000), '100', reason: 'tam lirada kuruş yazılmaz');
    });
  });

  group('mukerrerTelefonSahibi (aynı numara iki müşteride olamaz)', () {
    test('kayıtlı numaranın sahibini döner, kendi kaydını saymaz', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = CustomerRepository(db);
      final id = await repo.create(
          name: 'Ayşe Yılmaz',
          phones: [PhoneInput(phoneE164: '+905321112233', isPrimary: true)]);

      expect(await mukerrerTelefonSahibi(db, '+905321112233'), 'Ayşe Yılmaz');
      expect(await mukerrerTelefonSahibi(db, '+905321112233', haricCustomerId: id), isNull);
      expect(await mukerrerTelefonSahibi(db, '+905339998877'), isNull);
    });
  });

  group('konumKaydet (adresi bozmadan koordinat ekler)', () {
    test('adres metni ve bölge korunur, lat/lng yazılır', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await CustomerRepository(db).create(
        name: 'Konumlu',
        addresses: [
          AddressInput(
              addressText: 'Bahçe Sk. no:5', region: 'Kepez', label: 'Ev', isPrimary: true),
        ],
      );

      final once = await db.select(db.customerAddresses).getSingle();
      await konumKaydet(db, once, 36.8969, 30.7133);
      final sonra = await db.select(db.customerAddresses).getSingle();

      expect(sonra.lat, 36.8969);
      expect(sonra.lng, 30.7133);
      expect(sonra.addressText, 'Bahçe Sk. no:5');
      expect(sonra.region, 'Kepez');
      expect(sonra.label, 'Ev');
      expect(sonra.isPrimary, isTrue);
    });
  });
}
