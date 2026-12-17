// GÜN ÖZETİ — GEÇMİŞ GÜNLERE GEZİNME (kullanıcı kararı 2026-08-06, yeniden tasarım 2026-08-25).
//
// ══ EKRAN BİRLEŞTİ ══════════════════════════════════════════════════════════════════════════
// Bu dosya bir zamanlar AYRI bir `GecmisGunEkrani`ni sınıyordu. O ekran 2026-08-25'te silindi:
// kullanıcı *"geçmiş için ayrı bir yere gitmek gerekiyor, oysa sayfanın içinde takvimle geçmişe
// gidebilmeli"* dedi. Artık tek ekran var (`DayEndScreen`) ve gün üstteki şeritten seçiliyor;
// testler de aynı ekrana bakıyor. Kararların kendisi DEĞİŞMEDİ, yalnız hangi ekranda
// doğrulandıkları değişti.
//
// Burada çivilenen kararlar:
//  1. Ekran BUGÜNDE açılır (eski Geçmiş ekranı dünde açılıyordu — artık geri gitmek bir dokunuş).
//  2. İleri ok BUGÜNÜ GEÇEMEZ.
//  3. Kapatılmamış geçmiş gün de gösterilir — ama bant sayım yapılmadığını söyler.
//  4. Ürün dökümü YALNIZ teslim edilenleri sayar (kasa özetiyle aynı küme) ve artık BUGÜN için
//     de var; varsayılan KAPALI (özet bir özettir).
//  5. Kapsam seçici geçmişte de çalışır; kurye YALNIZ kendini görür (K2).
//  6. Boş gün ile boş KAPSAM ayrı cümlelerdir.
//  7. GÜN GEZİNMESİ YETKİYE BAĞLI: `gecmisHesapArsivi` yalnız yöneticidedir, kuryede tarih
//     şeridi HİÇ çizilmez.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/kasa/day_end_screen.dart';
import 'package:sipario/theme/components/form_grubu.dart' show SipCip;
import 'package:sipario/screens/isletme/gun_arsivi.dart';
import 'package:sipario/screens/kasa/kasa_gun_seridi.dart' show kasaGunBasligi;

import '../support/ekran_yardimcilari.dart';
// Yalnız `semantikDugme`: iki yardımcı dosya da `kapat` tanımlıyor, tam import belirsizlik olur.
import '../support/kabuk_yardimcilari.dart' show semantikDugme;

/// Belirli bir TR gününe düşen ISO damgası (öğlen — gün sınırına yakın oynamalardan uzak).
String _damga(DateTime gun) =>
    DateTime.utc(gun.year, gun.month, gun.day, 9).toIso8601String();

void main() {
  final bugun = DateTime(2026, 7, 29);
  final dun = DateTime(2026, 7, 28);
  final onceki = DateTime(2026, 7, 27);

  /// Verilen güne teslim edilmiş bir sipariş + tahsilat yazar.
  ///
  /// Repo damgayı `correctedNowIso` ile KENDİ koyar (istemci saatini uydurmaz — doğru tasarım),
  /// bu yüzden geçmişe kayıt yazmanın tek yolu oluşturduktan sonra damgayı geri almaktır.
  /// Sipariş VE onun defter satırı birlikte kaydırılır: ikisi ayrı günde kalırsa teslimat
  /// sayısı bir güne, tahsilat başka güne düşer ve test gerçekte olmayan bir durumu sınar.
  Future<void> gunEkle(
    AppDatabase db,
    DateTime gun, {
    required String urun,
    required int adet,
    required int birimKurus,
    String odeme = 'nakit',
    String? kuryeId,
  }) async {
    final cid = await CustomerRepository(db).create(name: 'M-${gun.day}-$urun-$birimKurus');
    final oid = await OrderRepository(db).create(
      customerId: cid,
      lines: [LineInput(productName: urun, unitPriceKurus: birimKurus, qty: adet)],
    );
    if (kuryeId != null) await OrderRepository(db).assign(oid, kuryeId);
    await OrderRepository(db).deliver(oid, paymentType: odeme, collectedByUserId: kuryeId);

    final damga = _damga(gun);
    // Teslim de o gündedir: gün hesapları teslim anını okur (2026-12-17).
    await (db.update(db.orders)..where((t) => t.id.equals(oid)))
        .write(OrdersCompanion(occurredAt: Value(damga), deliveredAt: Value(damga)));
    await (db.update(db.ledgerEntries)..where((t) => t.relatedOrderId.equals(oid)))
        .write(LedgerEntriesCompanion(occurredAt: Value(damga)));
  }

  /// Ekranı patron olarak açar — gün gezinmesi `gecmisHesapArsivi` yetkisine bağlıdır ve o
  /// yalnız yöneticidedir. Rolsüz açılan bir ekranda tarih şeridi HİÇ çizilmez.
  Future<void> ekraniAc(WidgetTester tester, AppDatabase db) async {
    await ekranaKoy(
      tester,
      DayEndScreen(db: db, bugun: bugun, rol: 'patron', kullaniciId: 'p1'),
    );
    await akislariBekle(tester, tur: 6);
  }

  /// Gün şeridinden bir güne geçer (dilim 6: oklar yerine son 14 günün şeridi).
  Future<void> gunSec(WidgetTester tester, DateTime gun) async {
    const aylar = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos',
      'Eylül', 'Ekim', 'Kasım', 'Aralık'];
    await tester.tap(semantikDugme('${gun.day} ${aylar[gun.month - 1]}'));
    await akislariBekle(tester, tur: 6);
  }

  group('satilanUrunler — yalnız teslim edilenler', () {
    test('çok satandan aza sıralanır, adet ve tutar toplanır', () async {
      final db = AppDatabase(NativeDatabase.memory());
      await gunEkle(db, dun, urun: 'Bardak Su', adet: 3, birimKurus: 700);
      await gunEkle(db, dun, urun: 'Damacana', adet: 5, birimKurus: 4500);
      await gunEkle(db, dun, urun: 'Damacana', adet: 2, birimKurus: 4500);

      final urunler = await satilanUrunler(db, dun);

      expect(urunler.map((u) => u.ad), ['Damacana', 'Bardak Su']);
      expect(urunler.first.adet, 7, reason: 'aynı ürün AD üzerinden birleşir');
      expect(urunler.first.tutar, 7 * 4500);
      expect(urunler.last.adet, 3);

      await db.close();
    });

    test('AÇIK sipariş sayılmaz — kasa özetiyle aynı kümeye bakılır', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final cid = await CustomerRepository(db).create(name: 'Bekleyen');
      final oid = await OrderRepository(db).create(
        customerId: cid,
        lines: [LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 9)],
      );
      await (db.update(db.orders)..where((t) => t.id.equals(oid)))
          .write(OrdersCompanion(occurredAt: Value(_damga(dun))));

      expect(await satilanUrunler(db, dun), isEmpty,
          reason: 'teslim edilmemiş mal henüz satılmış değildir');

      await db.close();
    });
  });

  group('İZİNLİ KURYE — kapsam boş, gün dolu', () {
    // ESKİDEN `gunDetayi()` kurye kartları üretir, o gün işi olmayan kuryenin kartını çizmezdi
    // ("izinli kuryenin sıfırlarla dolu kartı ekranı uzatır"). Kurye kırılımı artık KAPSAM
    // SEÇİCİDE; aynı kural boş-durum cümlesine dönüştü. Sıfırlarla dolu bir kasa kartı çizmek,
    // o kuryenin çalışıp kasayı boş getirdiği izlenimini verirdi.
    testWidgets('kasa kartı değil, "bu gün çalışmamış" cümlesi çizilir', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await db.into(db.users).insert(UsersCompanion.insert(
            id: 'k1', name: 'Emre', role: 'kurye', status: 'active'));
        await db.into(db.users).insert(UsersCompanion.insert(
            id: 'k2', name: 'Hakan', role: 'kurye', status: 'active'));
        // İş YALNIZ Emre'de; Hakan izinli.
        await gunEkle(db, dun,
            urun: 'Damacana', adet: 2, birimKurus: 4500, kuryeId: 'k1');
      });

      await ekraniAc(tester, db);
      await gunSec(tester, dun);
      // Kapsam başlığın altındaki çip sırasıdır; çip ilk adı yazar (Kasa yeniden tasarımı).
      await tester.tap(find.widgetWithText(SipCip, 'Hakan'));
      await akislariBekle(tester, tur: 6);

      expect(find.text('Hakan bu gün çalışmamış'), findsOneWidget);
      expect(find.text('Hakan elinde olması gereken nakit'), findsNothing,
          reason: 'sıfırlarla dolu kart, çalışıp kasayı boş getirmiş gibi okunurdu');
      // GÜNÜN kendisi boş DEĞİL — iki boşluk ayrı cümlelerdir.
      expect(find.text('Bu güne ait hareket yok'), findsNothing);

      await kapat(tester);
    });
  });

  group('Gün gezinmesi — tek ekran, her gün', () {
    testWidgets('BUGÜNDE açılır; şeritte düne geçince o günün kasası ve satılanları gelir',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await gunEkle(db, dun, urun: 'Damacana', adet: 4, birimKurus: 4500);
      });

      await ekraniAc(tester, db);
      expect(find.text('29 Temmuz Çarşamba'), findsOneWidget,
          reason: 'ekran BUGÜNDE açılır — geçmiş bir dokunuş uzakta');

      await gunSec(tester, dun);
      expect(find.text('28 Temmuz Salı'), findsOneWidget, reason: 'başlık seçili günü yazar');
      // Kapatılmamış geçmiş gün: kasa "giren" değil "olması gereken" nakdi yazar — sayılmadı.
      expect(find.text('Kasada olması gereken nakit'), findsOneWidget);
      expect(find.text('Günün özeti'), findsOneWidget);

      // "En çok satanlar" (prototip) — eski "Ürün dökümü" bölümünün yerini aldı.
      expect(find.text('En çok satanlar'), findsOneWidget);
      expect(find.text('4 adet'), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('şeritte günler arasında gidip gelinir, veri günle birlikte değişir',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await gunEkle(db, dun, urun: 'Damacana', adet: 4, birimKurus: 4500);
        await gunEkle(db, onceki, urun: 'Bardak Su', adet: 3, birimKurus: 700);
      });

      await ekraniAc(tester, db);
      await gunSec(tester, dun);
      expect(find.text('4 adet'), findsOneWidget);

      await gunSec(tester, onceki);
      expect(find.text('27 Temmuz Pazartesi'), findsOneWidget);
      // AÇIK DÖKÜM GÜN DEĞİŞİNCE TAZELENİR (2026-08-25): eskiden liste bir kez okunup duruyordu
      // ve tek bir günü gösteren ekranda bu görünmüyordu. Artık aynı widget günler arasında
      // gidip geliyor — tazelemeseydi bayi dünün gününde bugünün dökümünü okurdu.
      expect(find.text('3 adet'), findsOneWidget);
      expect(find.text('4 adet'), findsNothing, reason: 'gün değişti, veri de değişmeli');

      await gunSec(tester, dun);

      expect(find.text('28 Temmuz Salı'), findsOneWidget);
      expect(find.text('4 adet'), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('ŞERİT BUGÜNÜ GEÇEMEZ — yarın hiç çizilmez', (tester) async {
      // Yarının teslimatı yoktur; boş bir ekranda "acaba veri mi kayboldu" diye düşündürmek,
      // engellemekten pahalıdır. Şerit bugünden geriye 14 gün sayar.
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await gunEkle(db, bugun, urun: 'Damacana', adet: 1, birimKurus: 4500);
      });

      await ekraniAc(tester, db);
      expect(find.text('29 Temmuz Çarşamba'), findsOneWidget);
      expect(semantikDugme('Bugün'), findsOneWidget);
      expect(semantikDugme('30 Temmuz'), findsNothing, reason: 'bugünün ötesine geçilemez');

      await kapat(tester);
    });

    testWidgets('KAPATILMAMIŞ geçmiş gün de gösterilir — bant uyarır', (tester) async {
      // Kullanıcı kararı 2026-07-29: bayi bir günü kapatmayı unuttuğunda o günün cirosunun
      // okunamaz hâle gelmesi, en çok ihtiyaç duyulan anda veriyi gizlerdi. Rakam GÖSTERİLİR,
      // ama sayım yapılmadığı SÖYLENİR.
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await gunEkle(db, dun, urun: 'Damacana', adet: 2, birimKurus: 4500);
      });

      await ekraniAc(tester, db);
      await gunSec(tester, dun);

      expect(find.textContaining('Bu gün kapatılmadı'), findsOneWidget);
      expect(find.text('Kasada olması gereken nakit'), findsOneWidget,
          reason: 'kapatılmamış gün de rakamlarını gösterir');
      expect(find.text('Bu günü kapat'), findsOneWidget, reason: 'geçmiş gün buradan kapatılır');

      await kapat(tester);
    });

    testWidgets('KAPATILMIŞ geçmiş gün yeşil bant + kapanış kaydı gösterir', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await gunEkle(db, dun, urun: 'Damacana', adet: 2, birimKurus: 4500);
        await db.into(db.dayClosings).insert(DayClosingsCompanion.insert(
              id: 'kapanis-dun',
              scope: 'day',
              occurredAt: _damga(dun),
              countedCashKurus: const Value(9000),
            ));
      });

      await ekraniAc(tester, db);
      await gunSec(tester, dun);

      expect(find.textContaining('sayılarak kapandı'), findsOneWidget);
      expect(find.textContaining('Bu gün kapatılmadı'), findsNothing);
      expect(find.text('Kasaya giren nakit'), findsWidgets, reason: 'kapanmış gün sayılanı yazar');
      // Kapanış kaydı ayrı bir listede değil, kasa kartının "Ayrıntı"sındadır.
      expect(find.text('Ayrıntı'), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('HAREKETSİZ günde nötr boş durum çizilir', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await gunEkle(db, onceki, urun: 'Damacana', adet: 2, birimKurus: 4500);
      });

      await ekraniAc(tester, db);
      await gunSec(tester, dun); // dün — hareket bir gün öncesinde

      expect(find.text('Bu güne ait hareket yok'), findsOneWidget);
      expect(find.text('Kasaya giren nakit'), findsNothing,
          reason: 'boş günde sıfırlarla dolu kart gürültüdür');

      await kapat(tester);
    });

    testWidgets('KURYE gün gezinmesini GÖREMEZ — ekran bugüne kilitli (K2)', (tester) async {
      // `gecmisHesapArsivi` yalnız yöneticidedir (kullanıcı isteği 2026-08-09: "kurye geçmişi
      // göremeyecek"). Şerit kalıcı olarak kapalı bir kapı göstermek yerine HİÇ çizilmez.
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await db.into(db.users).insert(UsersCompanion.insert(
            id: 'k1', name: 'Emre', role: 'kurye', status: 'active'));
        await db.into(db.users).insert(UsersCompanion.insert(
            id: 'k2', name: 'Hakan', role: 'kurye', status: 'active'));
        await gunEkle(db, bugun,
            urun: 'Damacana', adet: 2, birimKurus: 4500, kuryeId: 'k1');
      });

      await ekranaKoy(
        tester,
        DayEndScreen(db: db, bugun: bugun, rol: 'kurye', kullaniciId: 'k1'),
      );
      await akislariBekle(tester, tur: 6);

      expect(semantikDugme('28 Temmuz'), findsNothing,
          reason: 'kurye geçmiş güne gidemez; şerit hiç çizilmez');
      expect(semantikDugme('Takvimden gün seç'), findsNothing);
      expect(find.text('Hakan'), findsNothing,
          reason: 'kurye başka kuryenin kasasını OKUYAMAZ — göremediğini de kapatamaz');

      await kapat(tester);
    });
  });

  group('Tarih biçimi', () {
    test('arşiv TAM tarih yazar — yıl dahil', () {
      // Yıl arşiv kaydında yazılır: tek başına ay/gün hangi yıl olduğunu söylemez.
      expect(gunTamBasligi(DateTime(2026, 7, 28)), '28 Temmuz 2026, Salı');
      expect(gunTamBasligi(DateTime(2026, 1, 5)), '5 Ocak 2026, Pazartesi');
    });

    test('Kasa başlığı gün ve gün adını yazar (prototip "27 Kasım Cuma")', () {
      expect(kasaGunBasligi(DateTime(2026, 11, 27)), '27 Kasım Cuma');
      expect(kasaGunBasligi(DateTime(2026, 7, 28)), '28 Temmuz Salı');
    });
  });
}
