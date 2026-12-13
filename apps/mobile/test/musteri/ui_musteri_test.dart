import 'package:drift/drift.dart' hide Column, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/screens/customers/customer_detail_cards.dart';
import 'package:sipario/screens/customers/customer_detail_screen.dart';
import 'package:sipario/screens/customers/customer_list_screen.dart';
import 'package:sipario/theme/app_theme.dart';
import 'package:sipario/theme/components/atoms.dart';
import 'package:sipario/theme/tokens.dart';
import '../support/yetki_yardimcilari.dart';

/// SİPARİO 3.0 müşteri ekranları — liste satırı, bakiye kartı, tahsilat, düzeltme, çoklu telefon,
/// adres bölgesi ve salt-okunur kapısı.
///
/// Widget-test sahte zamanında HER gerçek drift çağrısı `tester.runAsync` içinde beklenir
/// (Dilim 1-3 dersi: düz Future sorgular da asılır). Akışa abone db widget-testte KAPATILMAZ —
/// bellek-içi db süreç sonunda gider. Dar ekranda taşma olmasın diye viewport büyütülür.
/// MÜŞTERİ — LİSTE ve DETAY ekranları.
///
/// DOSYA İKİYE BÖLÜNDÜ (2026-08-17, 500 satır kuralı — 715 satırdı): defter, tahsilat ve
/// form testleri `ui_musteri_form_test.dart`ta. Yardımcılar iki dosyada da duruyor (küçük
/// ve ekrana özgü; ortak dosyaya çıkarmak dolaylılık ekler, kural değil kalıp taşırlar).
void main() {
  final t = SipTokens.acik;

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
  /// Kaydet düğmesine basıp asenkron yazmanın (mükerrer sorgusu + repo) bitmesini bekler.
  Future<void> kaydetVeBekle(WidgetTester tester, String etiket) async {
    await tester.tap(find.text(etiket));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
  }

  group('Müşteri listesi (CSS .mrow)', () {
    testWidgets('satırda ad ve borç görünür; borcu olmayanda tutar YOK (prototip Row)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        final repo = CustomerRepository(db);
        final borclu = await repo.create(
            name: 'Ayşe Yılmaz',
            phones: [PhoneInput(phoneE164: '+905321112233', isPrimary: true)]);
        await LedgerRepository(db).borcEkle(borclu, 12345);
        await repo.create(name: 'Temiz Müşteri');
      });

      await ekranaKoy(tester, CustomerListScreen(db: db, writable: true, yetki: tamYetki));

      expect(find.text('Ayşe Yılmaz'), findsOneWidget);
      expect(find.text('Temiz Müşteri'), findsOneWidget);
      // Borçlunun satırı tutarı mercan renkte yazar…
      expect(tester.widget<Text>(find.text('₺123,45')).style?.color, t.danger);
      // …bakiyesi 0 olanda tutar hiç yazılmaz (prototip: yalnız b > 0).
      expect(find.text('₺0'), findsNothing);

      await kapat(tester);
    });

    testWidgets('satırda avatar YOK (tasarımın MusteriSatir\'ı avatar çizmiyor)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await CustomerRepository(db).create(
            name: 'Ayşe Yılmaz',
            phones: [PhoneInput(phoneE164: '+905321112233', isPrimary: true)]);
      });

      await ekranaKoy(tester, CustomerListScreen(db: db, writable: true, yetki: tamYetki));

      expect(find.text('Ayşe Yılmaz'), findsOneWidget);
      // `.mrow-av` ölü CSS: baş harf rozeti listede yer almaz.
      expect(find.byType(SipAvatar), findsNothing);
      expect(find.text('AY'), findsNothing);

      await kapat(tester);
    });

    testWidgets('borçlunun tutarı mercan; alacaklıda listede tutar yazılmaz (prototip)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        final repo = CustomerRepository(db);
        final borclu = await repo.create(name: 'Borçlu Kişi');
        await LedgerRepository(db).borcEkle(borclu, 5000);
        final alacakli = await repo.create(name: 'Alacaklı Kişi');
        await LedgerRepository(db).alacak(alacakli, 2500);
      });

      await ekranaKoy(tester, CustomerListScreen(db: db, writable: true, yetki: tamYetki));

      expect(tester.widget<Text>(find.text('₺50')).style?.color, t.danger);
      expect(find.text('₺25'), findsNothing, reason: 'alacak detayda görünür, listede değil');

      await kapat(tester);
    });

    testWidgets('satır adresi adres + ilçe yazar (D.28: ilçe geri geldi)', (tester) async {
      // 2026-07-28'de bölge alanı kaldırılmıştı; 2026-12-10 prototip geçişiyle (ENVANTER D.28)
      // ilçe geri geldi ve `region` kolonu yeniden okunur: satır "adres, ilçe" yazar.
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await CustomerRepository(db).create(
          name: 'Adresli Kişi',
          addresses: [
            AddressInput(
                addressText: 'Bahçe Sk. no:5', region: 'Kepez', isPrimary: true, label: 'Ev'),
          ],
        );
      });

      await ekranaKoy(tester, CustomerListScreen(db: db, writable: true, yetki: tamYetki));
      expect(find.text('Bahçe Sk. no:5, Kepez'), findsOneWidget);
      await kapat(tester);
    });

    testWidgets('salt-okunur kipte "Müşteri ekle" uyarı verir, form açılmaz', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());

      await ekranaKoy(tester, CustomerListScreen(db: db, writable: false, yetki: tamYetki));
      // Boş bayide karşılama kartının düğmesi; başlıktaki yuvarlak düğme de aynı kapıdan geçer.
      await tester.tap(find.text('Müşteri ekle'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Aboneliğiniz sona erdiği için yeni kayıt eklenemiyor'), findsOneWidget);
      // Sheet'in AÇILMADIĞINI kaydet düğmesinden anlıyoruz.
      expect(find.text('Müşteriyi Kaydet'), findsNothing, reason: 'sheet hiç açılmamalı');

      await tester.pump(const Duration(seconds: 5));
      await kapat(tester);
    });
  });

  group('Müşteri detayı (bakiye kartı)', () {
    Future<String> musteriKur(WidgetTester tester, AppDatabase db, String ad, int borcKurus) async {
      late String id;
      await tester.runAsync(() async {
        id = await CustomerRepository(db).create(
            name: ad, phones: [PhoneInput(phoneE164: '+905321112233', isPrimary: true)]);
        if (borcKurus > 0) await LedgerRepository(db).borcEkle(id, borcKurus);
        if (borcKurus < 0) await LedgerRepository(db).alacak(id, -borcKurus);
      });
      return id;
    }

    /// Bakiye kartındaki tutar metninin rengi (kart tekil çizilir).
    Color? tutarRengi(WidgetTester tester, String metin) {
      final yazi = tester.widget<Text>(find.descendant(
        of: find.byType(MusteriBakiyeKarti),
        matching: find.text(metin),
      ));
      return yazi.style?.color;
    }

    /// Sağ üstteki "Müşteri işlemleri" menüsünü açar ve verilen satıra dokunur.
    Future<void> menudenSec(WidgetTester tester, String satir) async {
      await tester.tap(find.bySemanticsLabel('Müşteri işlemleri'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(satir));
      await tester.pumpAndSettle();
    }

    testWidgets('borçluda "Veresiye borcu" ve tutar kırmızı yazılır', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final id = await musteriKur(tester, db, 'Borçlu Kişi', 12345);

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));

      // Prototip `CustomerDetail` bakiye kartı: etiket + tek satır tutar (₺ önde).
      expect(find.text('Veresiye borcu'), findsOneWidget);
      expect(find.text('₺123,45'), findsOneWidget);
      expect(find.text('123,45 ₺ Borç'), findsNothing, reason: 'eski ince şerit kalktı');
      expect(tutarRengi(tester, '₺123,45'), t.danger);

      await kapat(tester);
    });

    testWidgets('fazla ödemede yeşil tutar, temizde "Borcu yok"', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final alacakli = await musteriKur(tester, db, 'Alacaklı Kişi', -2500);

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: alacakli, writable: true, yetki: tamYetki));
      expect(find.text('Fazla ödeme'), findsOneWidget);
      expect(tutarRengi(tester, '₺25'), t.ok);
      expect(find.text('Tahsilat al'), findsNothing, reason: 'borç yokken kartta tahsilat düğmesi yok');
      await kapat(tester);

      final temiz = await musteriKur(tester, db, 'Temiz Kişi', 0);
      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: temiz, writable: true, yetki: tamYetki));
      expect(find.text('Borcu yok'), findsOneWidget);
      expect(find.text('₺0'), findsNothing);
      await kapat(tester);
    });

    testWidgets('kartta Tahsilat al, altta Sipariş oluştur; düzeltme menüde', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final id = await musteriKur(tester, db, 'İki Eylem', 5000);

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));

      expect(find.text('Tahsilat al'), findsOneWidget);
      expect(find.text('Sipariş oluştur'), findsOneWidget);
      expect(find.text('Bakiye düzeltme'), findsNothing, reason: 'düzeltme ekranda değil, menüde');
      expect(find.text('Kupon'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Müşteri işlemleri'));
      await tester.pumpAndSettle();
      expect(find.text('Bakiye düzeltme'), findsOneWidget);
      expect(find.text('Tahsilat al'), findsOneWidget,
          reason: 'borçluda tahsilat menüde tekrarlanmaz, kartta durur');

      await kapat(tester);
    });

    testWidgets('telefonsuz müşteride "Telefon yok" metni YAZILMAZ', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      late String id;
      await tester.runAsync(() async {
        id = await CustomerRepository(db).create(name: 'Telefonsuz');
      });

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));

      expect(find.text('Telefonsuz'), findsOneWidget);
      expect(find.text('Telefon yok'), findsNothing);

      await kapat(tester);
    });

    testWidgets('tahsilat sheet\'i deftere payment yazar ve bakiye önbelleği düşer', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final id = await musteriKur(tester, db, 'Tahsilatlı', 10000);

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));

      await tester.tap(find.text('Tahsilat al'));
      await tester.pumpAndSettle();
      // Tutar açık borcun TAMAMIYLA ön-dolu gelir, kuruşuyla.
      expect(find.text('Tahsil edilen'), findsOneWidget);
      expect(find.text('Tahsilatlı, borcu ₺100'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField).first).controller?.text, '100');

      await kaydetVeBekle(tester, '₺100 tahsil et');

      late List<LedgerEntry> hareketler;
      late Customer sonrasi;
      await tester.runAsync(() async {
        hareketler = await (db.select(db.ledgerEntries)
              ..where((e) => e.customerId.equals(id) & e.entryType.equals('payment')))
            .get();
        sonrasi = await (db.select(db.customers)..where((c) => c.id.equals(id))).getSingle();
      });

      expect(hareketler, hasLength(1));
      expect(hareketler.single.amountKurus, -10000, reason: 'tahsilat deftere payment(−) düşer');
      expect(hareketler.single.paymentType, 'nakit');
      // Bakiye ELLE EZİLMEZ; defterden yeniden hesaplanan önbellek 0'a iner.
      expect(sonrasi.balanceKurus, 0);

      await kapat(tester);
    });

    testWidgets('düzeltme sheet\'i correction yazar; açıklama ZORUNLU', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final id = await musteriKur(tester, db, 'Düzeltmeli', 5000);

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));

      await menudenSec(tester, 'Bakiye düzeltme');
      expect(find.text('Bakiye düzeltme'), findsOneWidget, reason: 'açılan sayfanın başlığı');
      expect(find.text('Tutar (₺)'), findsOneWidget);

      // Sheet'in alanları: 0 = tutar, 1 = açıklama.
      await tester.enterText(find.byType(TextField).at(0), '20');
      await tester.pump();

      // Açıklama boşken kayıt DURUR (defter düzeltmesinin nedeni yazılmadan işlenmez).
      await kaydetVeBekle(tester, 'Düzeltmeyi Kaydet');
      expect(find.text('Düzeltmenin nedenini yazın, deftere kaydedilir'), findsOneWidget);
      expect(find.text('Düzeltmeyi Kaydet'), findsOneWidget, reason: 'sayfa açık kalmalı');

      late List<LedgerEntry> erken;
      await tester.runAsync(() async {
        erken = await (db.select(db.ledgerEntries)
              ..where((e) => e.entryType.equals('correction')))
            .get();
      });
      expect(erken, isEmpty, reason: 'açıklamasız düzeltme deftere YAZILMAZ');

      await tester.enterText(find.byType(TextField).at(1), 'Eksik yazılan tutar');
      await tester.pump();
      await kaydetVeBekle(tester, 'Düzeltmeyi Kaydet');

      late List<LedgerEntry> kayitlar;
      late Customer sonrasi;
      await tester.runAsync(() async {
        kayitlar = await (db.select(db.ledgerEntries)
              ..where((e) => e.customerId.equals(id) & e.entryType.equals('correction')))
            .get();
        sonrasi = await (db.select(db.customers)..where((c) => c.id.equals(id))).getSingle();
      });

      expect(kayitlar, hasLength(1));
      expect(kayitlar.single.amountKurus, 2000, reason: '"Borç Ekle (+)" imzalı + yazar');
      expect(kayitlar.single.note, 'Eksik yazılan tutar');
      expect(sonrasi.balanceKurus, 7000, reason: 'bakiye defterden yeniden hesaplanır');

      await kapat(tester);
    });

    testWidgets('salt-okunur kipte tahsilat uyarı verir, sheet açılmaz', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final id = await musteriKur(tester, db, 'Salt Okunur', 10000);

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: false, yetki: tamYetki));

      await tester.tap(find.text('Tahsilat al'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Aboneliğiniz sona erdiği için yeni kayıt eklenemiyor'), findsOneWidget);
      expect(find.text('Tahsil edilen'), findsNothing);

      await tester.pump(const Duration(seconds: 5));
      await kapat(tester);
    });

    testWidgets('salt-okunur kipte düzeltme de engellenir', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final id = await musteriKur(tester, db, 'Salt Okunur Düzeltme', 10000);

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: false, yetki: tamYetki));

      // Menü satırı salt-okunurda da ÇİZİLİR — kapı toast'la kendini söyler.
      await tester.tap(find.bySemanticsLabel('Müşteri işlemleri'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bakiye düzeltme'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Aboneliğiniz sona erdiği için yeni kayıt eklenemiyor'), findsOneWidget);
      expect(find.text('Düzeltmeyi Kaydet'), findsNothing, reason: 'sayfa hiç açılmamalı');

      await tester.pump(const Duration(seconds: 5));
      await kapat(tester);
    });

    testWidgets('mağaza kuralı: satın alma/abonelik dili yok', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final id = await musteriKur(tester, db, 'Mağaza Kural', 4500);

      await ekranaKoy(tester, CustomerDetailScreen(db: db, customerId: id, writable: true, yetki: tamYetki));

      for (final yasak in ['Abone', 'Satın al', 'Üye ol', 'Kaydol', 'Kayıt ol']) {
        expect(find.textContaining(yasak), findsNothing, reason: '"$yasak" mobilde gösterilemez');
      }

      await kapat(tester);
    });
  });

}
