// İKİ SAHA İSTEĞİ, tek dosya — ikisi de "sipariş ekranında ne görünüyor, ne oluyor" sorusu.
//
//  A. YENİ SİPARİŞTE KURYE SEÇİMİ. Siparişi girerken kimin götüreceği çoğu zaman bellidir;
//     onu atamak için kaydedip listeye dönüp detayı açmak üç fazladan dokunuştu. Atama MEVCUT
//     yoldan (`assign` → `assigned` olayı → outbox) yazılır — formun kendine ait bir yazma yolu
//     YOKTUR.
//     ⚠️ SEÇİM 2026-08-13'TEN İTİBAREN ZORUNLU (kullanıcı kararı; önce opsiyoneldi). Zorunluluk
//     KOŞULSUZ DEĞİL: yalnız atama YAPILABİLDİĞİNDE geçer (`yetkiler().atama` =
//     `yönetici && aktif kurye var`). Tek kişilik bayide ve kurye rolünde kapı hiç kurulmaz —
//     kurulsaydı o iki kullanıcı hiç sipariş giremezdi. Üç test bu üç durumu birlikte kilitler.
//
//  B. ARAÇ ŞERİDİ (2026-08-01): harita ve kurye süzgeci başlıktaki çıplak ikon düğmelerinden
//     sekmelerin altındaki ETİKETLİ çiplere indi.
//
//  C. "OTO SIRALA" ARTIK HARİTADA. Düğme sıralama sheet'inin içindeydi; kullanıcı kontörlü bir
//     isteği sonucunu göremeyeceği bir yerden tetikliyordu. Kapılar (salt-okunur · hak yok ·
//     hak bilinmiyor · iki duraktan az) korundu, yeri değişti — ve gerekçe hâlâ DOKUNMADAN
//     ÖNCE, düğmenin hemen üstünde yazar.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/screens/orders/order_form_screen.dart';
import 'package:sipario/screens/orders/order_list_screen.dart';
import 'package:sipario/screens/orders/siparis_harita.dart';
import 'package:sipario/theme/components/atoms.dart' show SipButon;

import '../support/siparis_yardimci.dart';
import '../support/yeni_siparis_surucusu.dart';

void main() {
  // ═════════════════════════════════════════════════════════════════════════════════════════
  // A. Yeni sipariş formunda KURYE SEÇİMİ
  // ═════════════════════════════════════════════════════════════════════════════════════════

  // Yeni arayüz (2026-12-03, prototip `Composer`, ENVANTER D.18): kurye seçimi "Siparişi kontrol
  // et" penceresinde 2×2 kutudur ve İSTEĞE BAĞLIDIR ("Sonra seçerim"); 2026-08-13'teki zorunluluk
  // prototip lehine değişti. Kuryesiz sipariş listede "Kuryesi yok" grubunda bekler.
  group('OrderFormScreen — kurye seçimi (isteğe bağlı, kontrol penceresinde)', () {
    Future<AppDatabase> kur({required String rol, bool kuryeVar = true}) async {
      final db = AppDatabase(NativeDatabase.memory());
      await ProductRepository(db)
          .create(name: 'Damacana 19 L', unitPriceKurus: 4500, unit: 'adet');
      await CustomerRepository(db).create(name: 'Ayşe Yılmaz');
      if (kuryeVar) {
        await db.into(db.users).insert(UsersCompanion.insert(
              id: 'k1',
              name: 'Kurye Ali',
              role: 'kurye',
              status: 'active',
            ));
      }
      await (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
          .write(SyncMetaCompanion(userRole: Value(rol)));
      return db;
    }

    /// Müşteri seç → bir ürün → "Sepete git" (kontrol penceresi).
    Future<YeniSiparisSurucusu> kontroleKadar(WidgetTester tester) async {
      final s = YeniSiparisSurucusu(tester);
      await s.musteriSec('Ayşe Yılmaz');
      await s.urunEkle('Damacana 19 L');
      await s.sepeteGit();
      return s;
    }

    Future<(List<Order>, List<OrderEvent>)> oku(WidgetTester tester, AppDatabase db) async {
      late List<Order> siparisler;
      late List<OrderEvent> olaylar;
      await tester.runAsync(() async {
        siparisler = await db.select(db.orders).get();
        olaylar = await db.select(db.orderEvents).get();
      });
      return (siparisler, olaylar);
    }

    testWidgets('patron kurye seçer → kayıt ATAMA OLAYI üretir (yeni yazma yolu YOK)',
        (tester) async {
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur(rol: 'patron'));
      await tester.pumpWidget(sipKabuk(OrderFormScreen(db: db, writable: true)));
      await akisiBekle(tester);
      final s = await kontroleKadar(tester);

      expect(find.text('Kim götürecek'), findsOneWidget);
      expect(find.text('Elinde sipariş yok'), findsOneWidget);
      await s.kuryeSec('Kurye');
      await s.siparisiAc();

      final (siparisler, olaylar) = await oku(tester, db);
      final atama = olaylar.where((e) => e.eventType == 'assigned').toList();
      expect(atama, hasLength(1),
          reason: 'atama TEK yazma yüzeyinden geçer: `assign` → `assigned` olayı → outbox');
      expect(atama.single.orderId, siparisler.single.id);
      expect(siparisler.single.assignedUserId, 'k1');

      await ekraniKapat(tester);
    });

    testWidgets('kurye seçilmeden ("Sonra seçerim") sipariş KAYDEDİLİR, atama olayı yazılmaz',
        (tester) async {
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur(rol: 'patron'));
      await tester.pumpWidget(sipKabuk(OrderFormScreen(db: db, writable: true)));
      await akisiBekle(tester);
      final s = await kontroleKadar(tester);

      expect(find.bySemanticsLabel('Sonra seçerim'), findsOneWidget);
      await s.siparisiAc();

      final (siparisler, olaylar) = await oku(tester, db);
      expect(siparisler, hasLength(1));
      expect(siparisler.single.assignedUserId, isNull);
      expect(olaylar.where((e) => e.eventType == 'assigned'), isEmpty);

      await ekraniKapat(tester);
    });

    testWidgets('TEK KİŞİLİK BAYİDE kurye bölümü çizilmez, sipariş kaydedilir', (tester) async {
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur(rol: 'patron', kuryeVar: false));
      await tester.pumpWidget(sipKabuk(OrderFormScreen(db: db, writable: true)));
      await akisiBekle(tester);
      final s = await kontroleKadar(tester);

      expect(find.text('Kim götürecek'), findsNothing, reason: 'atanacak kimse yok');
      await s.siparisiAc();

      final (siparisler, _) = await oku(tester, db);
      expect(siparisler, hasLength(1), reason: 'malı patron kendi götürür, sipariş yazılmalı');
      expect(siparisler.single.assignedUserId, isNull);

      await ekraniKapat(tester);
    });

    testWidgets('KURYE rolünde kurye bölümü hiç çizilmez (K2: atama yöneticinin işi)',
        (tester) async {
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur(rol: 'kurye'));
      await tester.pumpWidget(sipKabuk(OrderFormScreen(db: db, writable: true)));
      await akisiBekle(tester);
      final s = await kontroleKadar(tester);

      expect(s.kontrolPenceresiAcik, isTrue);
      expect(find.text('Sipariş notu'), findsOneWidget);
      expect(find.text('Kim götürecek'), findsNothing);
      await s.siparisiAc();

      final (siparisler, _) = await oku(tester, db);
      expect(siparisler, hasLength(1));

      await ekraniKapat(tester);
    });
  });

  // ═════════════════════════════════════════════════════════════════════════════════════════
  // B. LİSTE BAŞLIĞI — harita ve gün seçimi (2026-12-03 yeni arayüz)
  // ═════════════════════════════════════════════════════════════════════════════════════════

  group('Sipariş listesi başlığı', () {
    /// [acik] adet açık sipariş + bir aktif kurye. [rol] süzgeç çipinin görünürlüğünü belirler.
    Future<AppDatabase> kur({int acik = 2, String rol = 'patron'}) async {
      final db = AppDatabase(NativeDatabase.memory());
      final musteri = CustomerRepository(db);
      final repo = OrderRepository(db);
      await db.into(db.users).insert(UsersCompanion.insert(
            id: 'k1',
            name: 'Kurye Ali',
            role: 'kurye',
            status: 'active',
          ));
      for (var i = 0; i < acik; i++) {
        final m = await musteri.create(name: 'Açık Müşteri $i');
        await repo.create(customerId: m, lines: [
          LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 1),
        ]);
      }
      await (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
          .write(SyncMetaCompanion(userRole: Value(rol)));
      return db;
    }

    // Yeni arayüzde (2026-12-03) araç şeridi kalktı: harita başlıktaki yuvarlak düğmededir, kurye
    // süzgecinin yerini kuryeye göre gruplar aldı (bkz. ui_siparis_saha_test).
    testWidgets('başlıkta Harita ve Gün seç düğmeleri her rolde durur, süzgeç çipi yoktur',
        (tester) async {
      for (final rol in ['patron', 'kurye']) {
        genisYuzey(tester);
        late AppDatabase db;
        await tester.runAsync(() async => db = await kur(rol: rol));
        await tester.pumpWidget(sipKabuk(OrderListScreen(db: db, writable: true)));
        await akisiBekle(tester);

        expect(find.bySemanticsLabel('Sipariş haritası'), findsOneWidget, reason: rol);
        expect(find.bySemanticsLabel('Gün seç'), findsOneWidget, reason: rol);
        expect(find.textContaining('Kurye:'), findsNothing, reason: rol);

        await ekraniKapat(tester);
      }
    });

    testWidgets('elle sıralama kipinde liste dışındaki başlık yerinde kalır', (tester) async {
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur());
      await tester.pumpWidget(sipKabuk(OrderListScreen(db: db, writable: true, userId: 'p1')));
      await akisiBekle(tester);

      // Kurye var ama siparişler kuryesiz: tek grup, iki sipariş → grubun sırala düğmesi.
      await tester.tap(find.bySemanticsLabel('Sırayı elle düzenle'));
      await akisiBekle(tester);
      expect(find.text('Sırayı kaydet'), findsOneWidget, reason: 'elle kipi gerçekten açık');
      expect(find.bySemanticsLabel('Sipariş haritası'), findsOneWidget);

      await ekraniKapat(tester);
    });
  });

  // ═════════════════════════════════════════════════════════════════════════════════════════
  // C. HARİTADAKİ OTO SIRALAMA — prototip `MapPage` (2026-12-04): üstteki rota düğmesinin
  //    penceresi. Kullanılamıyorsa "Sırala" PASİF ve gerekçe pencerenin başında yazar.
  // ═════════════════════════════════════════════════════════════════════════════════════════

  group('Harita — oto sıralama penceresinin kapıları', () {
    setUp(haritaDikisleriniSahtele);

    /// [durak] adet KOORDİNATLI açık sipariş. [hak] null → kontör hiç yazılmaz; [oturum] false
    /// → token yok, yani kalan hak BİLİNEMEZ.
    Future<AppDatabase> kur({int durak = 2, int? hak = 34, bool oturum = true}) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = OrderRepository(db);
      for (var i = 0; i < durak; i++) {
        final cid = await CustomerRepository(db).create(
          name: 'Durak $i',
          addresses: [
            AddressInput(
              addressText: '$i. Sokak',
              lat: 36.88 + i * 0.01,
              lng: 30.70 + i * 0.01,
              isPrimary: true,
            ),
          ],
        );
        await repo.create(customerId: cid, lines: [
          LineInput(productName: 'Damacana', unitPriceKurus: 4500, qty: 1),
        ]);
      }
      await (db.update(db.syncMeta)..where((t) => t.id.equals(1))).write(
        SyncMetaCompanion(
          authToken: Value(oturum ? 'test-token' : null),
          routeCredits: Value(hak ?? 0),
        ),
      );
      return db;
    }

    /// Haritayı açar, rota düğmesine dokunur; "Sırala" düğmesinin etkin olup olmadığını döner.
    Future<bool> pencereyiAc(WidgetTester tester, AppDatabase db, {bool writable = true}) async {
      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: writable)));
      await akisiBekle(tester);
      await tester.tap(find.bySemanticsLabel('Oto sıralama'));
      await akisiBekle(tester, ms: 400);
      return tester.widget<SipButon>(find.widgetWithText(SipButon, 'Sırala')).onTap != null;
    }

    testWidgets('hak ve iki durak varken Sırala ETKİN — gerekçe yazmaz', (tester) async {
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur());

      expect(await pencereyiAc(tester, db), isTrue);
      expect(find.text('Bu ay 34 hakkınız kaldı'), findsOneWidget);
      expect(find.textContaining('en az iki gerekir'), findsNothing);
      expect(find.textContaining('Aboneliğiniz sona erdi'), findsNothing);

      await ekraniKapat(tester);
    });

    testWidgets('SALT-OKUNUR kipte Sırala pasif ve gerekçesi yazar', (tester) async {
      // Görünürlük ≠ kullanılabilirlik: düğme HEP çizilir. Yeteneği gizlemek kullanıcıya onun
      // yokluğunu öğretirdi.
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur());

      expect(await pencereyiAc(tester, db, writable: false), isFalse);
      expect(find.text('Aboneliğiniz sona erdiği için sıra kaydedilemiyor'), findsOneWidget);

      await ekraniKapat(tester);
    });

    testWidgets('HAK BİTTİYSE Sırala pasif ve gerekçesi yazar', (tester) async {
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur(hak: 0));

      expect(await pencereyiAc(tester, db), isFalse);
      expect(find.text('Oto sıralama hakkı kalmadı'), findsOneWidget);

      await ekraniKapat(tester);
    });

    testWidgets('hak BİLİNMİYORKEN Sırala pasif ve SAHTE KONTÖR yazmaz', (tester) async {
      // Kontör sunucu sahiplidir; token yokken kalan hak bilinemez. Uydurma bir sayı yazmak,
      // dokununca 409 yiyen bir düğme demekti.
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur(oturum: false));

      expect(await pencereyiAc(tester, db), isFalse);
      expect(find.textContaining('hakkınız kaldı'), findsNothing);
      expect(find.text('Kullanım hakkınız henüz görünmüyor. İnternete bağlanınca kullanabilirsiniz.'),
          findsOneWidget);

      await ekraniKapat(tester);
    });

    testWidgets('TEK durak varken Sırala pasif — rota iki noktadan başlar', (tester) async {
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur(durak: 1));

      expect(await pencereyiAc(tester, db), isFalse);
      expect(find.text('1 açık sipariş, rota için en az iki gerekir'), findsOneWidget);

      await ekraniKapat(tester);
    });

    testWidgets('kontör ekran AÇILDIKTAN SONRA senkronla gelince pencere güncel hakkı yazar',
        (tester) async {
      // CİHAZDA YAKALANAN GERİLEME: kalan hak `initState`te TEK ATIŞ okunuyordu. Kontör giriş
      // yanıtında GELMEZ, ilk senkron yazar — ekran sonsuza dek "0 hak" gösteriyordu.
      genisYuzey(tester);
      late AppDatabase db;
      await tester.runAsync(() async => db = await kur(hak: 0));

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);
      await tester.runAsync(() async {
        await (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
            .write(const SyncMetaCompanion(routeCredits: Value(34)));
      });
      await akisiBekle(tester);

      await tester.tap(find.bySemanticsLabel('Oto sıralama'));
      await akisiBekle(tester, ms: 400);
      expect(find.text('Bu ay 34 hakkınız kaldı'), findsOneWidget,
          reason: 'kontör senkronla gelince tazelenmeli — "0 hak"ta donmamalı');
      expect(find.text('Oto sıralama hakkı kalmadı'), findsNothing);

      await ekraniKapat(tester);
    });
  });
}
