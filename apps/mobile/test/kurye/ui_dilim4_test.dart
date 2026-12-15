import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/auth/session.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/cash_handover_repository.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/shell/home_shell.dart';
import 'package:sipario/screens/orders/order_detail_screen.dart';
import 'package:sipario/repo/team.dart';
import 'package:sipario/sync/sync_api.dart';
import 'package:sipario/sync/sync_engine.dart';
import 'package:sipario/sync/sync_service.dart';
import 'package:sipario/theme/components/atoms.dart';

import '../support/ekran_yardimcilari.dart' show akislariBekle, sheetAnimasyonu;
import '../support/fake_sync_api.dart';

/// Dilim 4 UI testleri: kurye + kasa devri. Sorgu/yetki mantığı ekrandan bağımsız fonksiyonlarda
/// tutulur ve saf async sınanır; widget ilk-çizim testleri gizleme kapılarını doğrular. Widget-test
/// sahte zamanında HER gerçek drift async çağrısı tester.runAsync içinde await edilir (Dilim 1-3 dersi:
/// düz Future sorgular da asılır); db widget-testte close edilmez; test sonunda ağaç boşaltılır.
///
/// NOT (2026-07-26): AYRI `CashHandoverScreen` KALDIRILDI — tasarımda `kasaDevri` rotası yok, devir
/// Gün Özeti'nin "Hesabı Kapat · Kasa Devri" sheet'inin içindedir. `CashHandoverRepository` ve
/// `cash_handovers` tablosu YERİNDE: kurye kapanışı devri yazmaya devam ediyor
/// (`DayClosingRepository.kapat(alsoHandover: true)`), o yüzden repo testleri burada KALDI —
/// yalnız ekranın kendi görünüm testleri gitti.
void main() {
  Future<void> addUser(AppDatabase db, String id, String name, String role,
          {String status = 'active'}) =>
      db.into(db.users).insert(
          UsersCompanion.insert(id: id, name: name, role: role, status: status));

  Future<void> setUser(AppDatabase db, {String? id, String? role}) async {
    await db.syncState(); // meta satırı (id=1) hazır olsun
    await (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
        .write(SyncMetaCompanion(userId: Value(id), userRole: Value(role)));
  }

  // ---------------------------------------------------------------------------
  // K2 rol matrisi — tek kişilik gizleme regresyonu (pazarlıksız, BRIEF)
  // ---------------------------------------------------------------------------
  group('yetkiler() — K2 rol matrisi', () {
    test('patron: ürün+gün-sonu+düzeltme AÇIK', () {
      final y = yetkiler(rol: 'patron', atamaHedefiVar: true);
      expect(y.urunYonetimi, isTrue);
      expect(y.gunSonu, isTrue);
      expect(y.defterDuzeltme, isTrue);
      expect(y.tahsilat, isTrue);
    });

    test('TEZGÂH: dükkânı çevirir ama PARA KONTROLÜNE dokunamaz (2026-08-20)', () {
      final y = yetkiler(rol: 'operator', atamaHedefiVar: true);
      // Dükkânın günlük işi AÇIK — telefona bakan kişi bunları yapamazsa rolün anlamı kalmaz.
      expect(y.siparisAcma, isTrue);
      expect(y.atama, isTrue);
      expect(y.siparisIptal, isTrue);
      expect(y.tahsilat, isTrue);
      expect(y.gunSonu, isTrue, reason: 'kasayı OKUR');
      expect(y.toplamBorclulariGorme, isTrue);
      // Defterin ve katalogun sahibi TEKTİR: bunlar patronda kalır.
      expect(y.gunuKapatma, isFalse);
      expect(y.defterDuzeltme, isFalse);
      expect(y.gecmisHesapArsivi, isFalse);
      expect(y.musteriBorcSilme, isFalse);
      expect(y.urunYonetimi, isFalse);
      expect(y.musteriYonetimi, isFalse);
      expect(y.muafTelefonYonetimi, isFalse);
      expect(y.isletmeAbonelikAyarlari, isFalse);
    });

    test('KURYE: yönetici işleri KAPALI; tahsilat AÇIK (kuryeVar önemsiz)', () {
      final y = yetkiler(rol: 'kurye', atamaHedefiVar: false);
      expect(y.urunYonetimi, isFalse);
      expect(y.gunSonu, isFalse);
      expect(y.defterDuzeltme, isFalse);
      expect(y.atama, isFalse, reason: 'kurye atama yapmaz');
      expect(y.tahsilat, isTrue, reason: 'kurye sahada tahsilat alır (collected_by ondan)');
    });

    test('TEK KİŞİLİK BAYİ (patron, aktif kurye YOK): atama GİZLİ', () {
      final y = yetkiler(rol: 'patron', atamaHedefiVar: false);
      expect(y.atama, isFalse, reason: 'tek kişilikte atama görünmez (BRIEF)');
      // İş yönetimi yine açık.
      expect(y.urunYonetimi, isTrue);
      expect(y.gunSonu, isTrue);
    });

    test('patron + aktif kurye VAR: atama AÇILIR', () {
      final y = yetkiler(rol: 'patron', atamaHedefiVar: true);
      expect(y.atama, isTrue);
    });

    test('rol null (giriş öncesi): yönetici/atama kapalı, tahsilat açık', () {
      final y = yetkiler(rol: null, atamaHedefiVar: true);
      expect(y.urunYonetimi, isFalse);
      expect(y.atama, isFalse);
      expect(y.tahsilat, isTrue);
    });
  });

  // ---------------------------------------------------------------------------
  // SyncEngine team önbelleği (_applyTeam) — toptan tazeleme + null koruması
  // ---------------------------------------------------------------------------
  group('SyncEngine team önbelleği (_applyTeam)', () {
    late AppDatabase db;
    late FakeSyncApi api;
    late SyncEngine engine;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      api = FakeSyncApi();
      engine = SyncEngine(db, api);
    });
    tearDown(() => db.close());

    PullResponse withTeam(List<Map<String, dynamic>>? team) => PullResponse(
        mode: 'delta', cursor: 0, hasMore: false, currentSeq: 0, team: team);

    test('team bloğu users aynasını TOPTAN yazar', () async {
      api.pullQueue.add(withTeam([
        {'id': 'u1', 'name': 'Ali', 'role': 'patron', 'status': 'active'},
        {'id': 'u2', 'name': 'Veli', 'role': 'kurye', 'status': 'active'},
      ]));
      await engine.pull();
      final ids = (await db.select(db.users).get()).map((u) => u.id).toSet();
      expect(ids, {'u1', 'u2'});
    });

    test('team=null (anahtar yok) yerel users\'a DOKUNMAZ (KRİTİK — eski sunucu)', () async {
      await addUser(db, 'u1', 'Ali', 'patron');
      // pullQueue boş → varsayılan yanıt team taşımaz (null).
      await engine.pull();
      expect(await db.select(db.users).get(), hasLength(1),
          reason: 'team null → önbellek korunur; silinirse kurye adımları yanlış gizlenir');
    });

    test('listeden düşen kullanıcı yerelden silinir (toptan değişim)', () async {
      await addUser(db, 'eski', 'Eski Kurye', 'kurye');
      api.pullQueue.add(withTeam([
        {'id': 'u1', 'name': 'Ali', 'role': 'patron', 'status': 'active'},
      ]));
      await engine.pull();
      final ids = (await db.select(db.users).get()).map((u) => u.id).toSet();
      expect(ids, {'u1'});
    });

    test('team boş liste [] önbelleği temizler', () async {
      await addUser(db, 'u1', 'Ali', 'patron');
      api.pullQueue.add(withTeam(const []));
      await engine.pull();
      expect(await db.select(db.users).get(), isEmpty);
    });
  });

  // ---------------------------------------------------------------------------
  // Ekip sorguları (team.dart)
  // ---------------------------------------------------------------------------
  group('ekip sorguları (team.dart)', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await addUser(db, 'p', 'Patron', 'patron');
      await addUser(db, 'o', 'Operator', 'operator');
      await addUser(db, 'k1', 'Kurye Bir', 'kurye');
      await addUser(db, 'k2', 'Kurye İki', 'kurye', status: 'disabled');
    });
    tearDown(() => db.close());

    test('watchAktifKuryeler yalnız AKTİF kuryeleri döner', () async {
      final list = await watchAktifKuryeler(db).first;
      expect(list.map((u) => u.id).toList(), ['k1'],
          reason: 'pasif kurye k2 atama hedefi olamaz');
    });

    test('watchYoneticiler aktif patron+operator döner (kurye hariç)', () async {
      final list = await watchYoneticiler(db).first;
      expect(list.map((u) => u.id).toSet(), {'p', 'o'});
    });

    test('kullaniciAdi çözer; pasif de çözülür; bulunamazsa/null → null', () async {
      final team = await watchTeam(db).first;
      expect(kullaniciAdi(team, 'k1'), 'Kurye Bir');
      expect(kullaniciAdi(team, 'k2'), 'Kurye İki',
          reason: 'pasif kullanıcı adı eski atamalarda gösterilmeli');
      expect(kullaniciAdi(team, 'yok'), isNull);
      expect(kullaniciAdi(team, null), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // Kasa devri — onizle == devret tutarlılığı (ekran gösterimi = kayıt)
  // ---------------------------------------------------------------------------
  group('kasa devri: onizle == devret', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('onizle beklenen = kayıttaki expectedCashKurus; fark = sayılan − beklenen', () async {
      await setUser(db, id: 'k1', role: 'kurye');
      final custId = await CustomerRepository(db).create(name: 'Nakitçi');
      await LedgerRepository(db).tahsilat(custId, 5000, 'nakit'); // collected_by=k1
      await LedgerRepository(db).tahsilat(custId, 3000, 'kart'); // fiziksel kasa değil

      final repo = CashHandoverRepository(db);
      final on = await repo.onizle('k1');
      expect(on.expectedKurus, 5000, reason: 'yalnız nakit; kart hariç');

      final id = await repo.devret(fromUserId: 'k1', countedCashKurus: 4500);
      final row = await (db.select(db.cashHandovers)..where((t) => t.id.equals(id))).getSingle();
      expect(row.expectedCashKurus, on.expectedKurus,
          reason: 'ekran önizlemesi ile kayıt AYNI koddan çıkar');
      expect(row.diffKurus, 4500 - 5000, reason: 'fark kanıt olarak yazılır (−500)');
    });

    test('ikinci onizle penceresi son devrin occurredAt\'inden başlar', () async {
      await setUser(db, id: 'k1', role: 'kurye');
      final repo = CashHandoverRepository(db);
      final firstId = await repo.devret(fromUserId: 'k1', countedCashKurus: 0);
      final first =
          await (db.select(db.cashHandovers)..where((t) => t.id.equals(firstId))).getSingle();

      final on = await repo.onizle('k1');
      expect(on.periodStartIso, first.occurredAt,
          reason: 'sonraki mutabakat penceresi son devirden başlar (period_start)');
    });

    test(
        'ikinci devir ÖNCEKİNİ DEĞİŞTİRMEZ (append-only); eksik para (negatif fark) kanıt olarak durur',
        () async {
      await setUser(db, id: 'k1', role: 'kurye');
      final custId = await CustomerRepository(db).create(name: 'Eksik Kasa');
      await LedgerRepository(db).tahsilat(custId, 5000, 'nakit'); // beklenen 5000

      final repo = CashHandoverRepository(db);
      // Sayılan 4500 < beklenen 5000 → fark −500: eksik para, BRIEF'e göre devir yine de yazılır.
      final firstId = await repo.devret(fromUserId: 'k1', countedCashKurus: 4500);
      final oncekiSatirlar = await db.select(db.cashHandovers).get();
      expect(oncekiSatirlar, hasLength(1));
      final ilkOnce = oncekiSatirlar.single;
      expect(ilkOnce.diffKurus, -500, reason: 'eksik para negatif fark olarak yazılır (kanıt)');

      // uuid7 aynı ms'de monoton değil → sıralamanın dayanağı occurred_at ayrışsın diye bekle.
      await Future<void>.delayed(const Duration(milliseconds: 5));
      // İkinci devir (yeni dönem, sıfır sayım) — birinci satırı ASLA EZMEZ (silme/UPDATE yok).
      await repo.devret(fromUserId: 'k1', countedCashKurus: 0);

      final sonrakiSatirlar = await db.select(db.cashHandovers).get();
      expect(sonrakiSatirlar, hasLength(2),
          reason: 'ikinci devir YENİ satırdır, öncekinin yerine geçmez');

      final ilkSonra = sonrakiSatirlar.firstWhere((h) => h.id == firstId);
      expect(ilkSonra, equals(ilkOnce),
          reason: 'append-only: ilk devir satırının TEK bir alanı bile değişmemiş olmalı');
      expect(ilkSonra.diffKurus, -500,
          reason: 'eksik para kanıtı ikinci devirden sonra da GÖRÜNÜR kalır (BRIEF)');
    });
  });

  // KALDIRILAN İKİ TEST GRUBU (2026-07-26), ikisi de ÖLÜ YÜZEY savunuyordu:
  //  • `watchCashHandovers` — sorgu silinen `cash_handover_screen.dart` içindeydi, tek tüketicisi
  //    o ekrandı. Devrin append-only olduğunu yukarıdaki grup + `courier_test.dart` kanıtlıyor;
  //    geçmiş yeniden gösterilecekse sorgu `CashHandoverRepository`ye taşınmalı, test geri gelir.
  //  • `OrderFilter.benim` — "Benim" sekmesi kullanıcı kararıyla kalktı (tasarımda yoktu, atama
  //    kullanmayan bayide boş sekme karşılıyordu). Enum değeri ve `order_queries.dart` dalı da
  //    temizlenecek. Şeridin yeni sözleşmesi: test/siparis/ui_siparis_test.dart (dört sekme, "Benim" YOK).

  // ---------------------------------------------------------------------------
  // Widget ilk-çizim: gizleme kapıları (runAsync ŞART).
  // db BİLEREK kapatılmaz (Dilim 1 dersi: akış-abonelikli drift db'yi widget-test
  // zonunda kapatmak ASILI KALIR); bellek-içi db süreç sonunda gider. Test sonunda
  // ağaç boşaltılıp sahte saat ilerletilir (bekleyen zamanlayıcılar sönsün — !timersPending).
  // ---------------------------------------------------------------------------
  group('ekran görünürlüğü (widget ilk-çizim)', () {
    // ATAMA YÜZEYİ YİNE DEĞİŞTİ (2026-08-01, saha: "açık siparişe kurye ataması yapamıyorum"):
    // 2026-07-26'da "Kuryeye ata" bağlantısı kaldırılmış, çip yalnız DOLUYKEN çizilir olmuştu.
    // Ama sipariş formu "sonra da atanabilir" der oldu ve atanmamış açık siparişin HİÇBİR
    // yüzeyinde atama yolu kalmamıştı. Yeni sözleşme:
    //  • atanmamış + AÇIK + canAssign → SOLUK "Kurye ata" çipi; dokununca seçim sheet'i açılır
    //    ve seçim atamayı yazar (tek kişilik ilkesi canAssign'da korunur: yetkiler().atama =
    //    yönetici VE aktif kurye var — kuryesiz bayide çip hiç çizilmez)
    //  • atanmamış + !canAssign → hiç çip yok (eski davranış)
    //  • atanmış + canAssign → çip kuryenin adıyla ve DOKUNULABİLİR (atama değişebilir)
    //  • atanmış + !canAssign → çip var, dokunma KAPALI (K2: kurye atama yapmaz)
    // BEKLEME: çip `assignedUserId`yi EKİP AKIŞINDAN çözüyor ve ekran İÇ İÇE dört akış dinliyor
    // (sipariş · satırlar · ekip · adresler). Tek 150 ms turu ekip akışına yetmiyordu: çip
    // `kuryeAd == null` sanıp hiç çizilmiyordu. Paylaşılan `akislariBekle` (4×80 ms) kullanılıyor.
    // Yeni arayüzde (2026-12-03) atama girişi detayın alt bölümündeki "Kuryeye ver" /
    // "Götüreni değiştir" düğmesidir (prototip `OrderSheet`).
    testWidgets('sipariş detayı: atanmamış + canAssign → "Kuryeye ver", seçim atamayı YAZAR',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      late String orderId;
      await tester.runAsync(() async {
        await addUser(db, 'k1', 'Emre', 'kurye');
        orderId = await OrderRepository(db)
            .create(lines: [LineInput(productName: 'D', unitPriceKurus: 100, qty: 1)]);
      });

      // UZUN yüzey ŞART: varsayılan 600 piksellik yüzeyde sheet'in satırı ekranın ALTINDA
      // kalıyor ve dokunuş sessizce ıskalıyor (ölçüldü: hedef y=690) — siparis_yardimci dersi.
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(
          home: OrderDetailScreen(db: db, orderId: orderId, writable: true, canAssign: true)));
      await akislariBekle(tester);

      expect(find.text('Kuryeye ver'), findsOneWidget,
          reason: 'atanmamış açık siparişte atama girişi olmalı — form "sonra da atanabilir" diyor');

      await tester.tap(find.text('Kuryeye ver'));
      // İKİ aşama: dokunuş önce GERÇEK drift sorgusunu bekler (watchAktifKuryeler.first) — sheet
      // ancak sheetAnimasyonu'nun runAsync turunda AÇILIR; kayma animasyonunu bitirmek için
      // AÇILIŞTAN SONRA ayrıca süreli pump gerekir, yoksa satır ağaçta var ama ekran dışında
      // kalır ve dokunuş sessizce ıskalar (ölçüldü: hedef y=2490 > 2400).
      await sheetAnimasyonu(tester);
      await tester.pump(const Duration(milliseconds: 600));
      // Yeni pencere (2026-12-03, prototip `AssignSheet`): "Kim götürecek" altında aktif
      // personel, elindeki açık sipariş sayısıyla; alt düğme "Emre'ye ver".
      // Pencere açılmadan önce beş yerel okuma yapar (kişiler, açık siparişler, adresler,
      // kalemler, oturum): her biri gerçek zamanda bir tur ister.
      await sheetAnimasyonu(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Emre'), findsOneWidget, reason: 'aktif personel listelenir');
      expect(find.text('Elinde sipariş yok'), findsOneWidget);

      await tester.tap(find.text('Emre'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel("Emre'ye ver"));
      await sheetAnimasyonu(tester);

      final atanmis = await tester.runAsync(
          () => (db.select(db.orders)..where((o) => o.id.equals(orderId))).getSingle());
      expect(atanmis!.assignedUserId, 'k1',
          reason: 'çipten yapılan seçim mevcut atama yolundan (assign → olay) yazılmalı');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('sipariş detayı: atanmamış + canAssign=false → "Kuryeye ver" YOK',
        (tester) async {
      // Tek kişilik bayi / kurye rolü: atama yetkisi olmayana kurye kavramı hatırlatılmaz.
      final db = AppDatabase(NativeDatabase.memory());
      late String orderId;
      await tester.runAsync(() async {
        await addUser(db, 'k1', 'Emre', 'kurye');
        orderId = await OrderRepository(db)
            .create(lines: [LineInput(productName: 'D', unitPriceKurus: 100, qty: 1)]);
      });

      await tester.pumpWidget(MaterialApp(
          home: OrderDetailScreen(db: db, orderId: orderId, writable: true, canAssign: false)));
      await akislariBekle(tester);

      expect(find.text('Kuryeye ver'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('sipariş detayı: atanmış + canAssign=true → "Götüreni değiştir"', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      late String orderId;
      await tester.runAsync(() async {
        await addUser(db, 'k1', 'Emre', 'kurye');
        final orders = OrderRepository(db);
        orderId = await orders
            .create(lines: [LineInput(productName: 'D', unitPriceKurus: 100, qty: 1)]);
        await orders.assign(orderId, 'k1');
      });

      await tester.pumpWidget(MaterialApp(
          home: OrderDetailScreen(db: db, orderId: orderId, writable: true, canAssign: true)));
      await akislariBekle(tester);

      expect(find.text('Emre'), findsOneWidget, reason: 'bilgi kutusu götüreni yazar');
      expect(find.text('Götüreni değiştir'), findsOneWidget,
          reason: 'yönetici atamayı alt bölümden değiştirebilir');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('sipariş detayı: atanmış + canAssign=false → çip var, dokunma KAPALI (K2)',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      late String orderId;
      await tester.runAsync(() async {
        await addUser(db, 'k1', 'Emre', 'kurye');
        final orders = OrderRepository(db);
        orderId = await orders
            .create(lines: [LineInput(productName: 'D', unitPriceKurus: 100, qty: 1)]);
        await orders.assign(orderId, 'k1');
      });

      await tester.pumpWidget(MaterialApp(
          home: OrderDetailScreen(db: db, orderId: orderId, writable: true, canAssign: false)));
      await akislariBekle(tester);

      // Bilgi KAYBOLMAZ (kurye kime atandığını görür), yalnız EYLEM kapanır.
      expect(find.text('Emre'), findsOneWidget);
      final cip = tester.widget<SipDokun>(
        find.ancestor(of: find.text('Emre'), matching: find.byType(SipDokun)).first,
      );
      expect(cip.onTap, isNull, reason: 'kurye atama yapmaz (K2)');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });

    // NOT — 'kurye → "Benim" sekmesi VAR' testi de KALDIRILDI: sekme hiçbir rolde çizilmiyor.
  });

  // ---------------------------------------------------------------------------
  // HomeShell menü gizleme (entegrasyon: doğru bayraklar menüye geçiyor mu)
  // ---------------------------------------------------------------------------
  group('HomeShell menü gizleme (tek kişilik regresyonu)', () {
    Future<void> pumpShell(WidgetTester tester, AppDatabase db) async {
      final session = Session(db);
      final sync = SyncService(db); // kuruluşta ağ/timer YOK; start() çağrılmaz
      tester.view.physicalSize = const Size(430, 1400); // bento ve çekmece aynı anda görünsün
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
          home: HomeShell(db: db, session: session, sync: sync, onLoggedOut: () {})));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      // SİPARİO 3.0: menüyü açan şey artık bir metin değil, ana ekran hero'sundaki ikon
      // düğmesi (`SipIkonButon(ikon: menu, etiket: 'Menü')`). Tasarımda o düğmenin yanında
      // yazı YOK — bilinçli bir görsel karar — bu yüzden etiketi semantikten okuyoruz.
      await tester.tap(find.bySemanticsLabel('Menü'));
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
    }

    /// Ürünler, Kuryeler ve Muaf Numaralar katlanır Tanımlamalar başlığının altındadır (2026-11-05).
    Future<void> tanimlamalariAc(WidgetTester tester) async {
      await tester.pumpAndSettle(); // çekmecenin açılış animasyonu bitsin, yoksa dokunuş ıskalar
      await tester.tap(find.text('Tanımlamalar'));
      await tester.pumpAndSettle();
    }

    // CİHAZDA YAKALANAN GERİLEME (2026-07-26): kabuk `onMenu`yu YALNIZ ana ekrana geçiyordu.
    // Diğer üç sekmede hamburger hiç çizilmiyordu (Gün Özeti'nde yerine işlevsiz bir geri oku
    // vardı) — yani çekmece, dolayısıyla Ürünler/Kuryeler/Muaf/Ayarlar/çıkış, o sekmelerdeyken
    // ERİŞİLEMEZDİ. Tasarımda (s-uygulama.jsx) dört ana ekranın dördü de `onMenu` alır.
    testWidgets('çekmece DÖRT sekmenin hepsinden açılabilir', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await setUser(db, id: 'p', role: 'patron');
        await addUser(db, 'p', 'Patron', 'patron');
      });

      final session = Session(db);
      final sync = SyncService(db);
      tester.view.physicalSize = const Size(430, 1400); // bento ve çekmece aynı anda görünsün
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
          home: HomeShell(db: db, session: session, sync: sync, onLoggedOut: () {})));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();

      // Sekmelere METİNLE dokunulamaz: tasarımda yalnız SEÇİLİ sekmenin etiketi görünür
      // (CSS `.altnav-b span { display: none }`), diğerleri sadece ikon. Erişilebilirlik
      // etiketi ise her zaman var — dokunuş oradan.
      for (final sekme in ['Bugün', 'Müşteri', 'Sipariş', 'Kasa']) {
        if (sekme != 'Bugün') {
          await tester.tap(find.bySemanticsLabel(sekme).last);
          await tester.pump();
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
          await tester.pump();
        }
        expect(find.bySemanticsLabel('Menü'), findsWidgets,
            reason: '$sekme sekmesinde çekmeceyi açacak düğme yok — '
                'Ürünler/Kuryeler/Muaf/Ayarlar/çıkış oradan erişiliyor');
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    });

    // Aynı turda bulunan ikinci kopukluk: Ayarlar ekranı yazılmıştı ama çekmecede girişi yoktu,
    // ve Kuryeler/Muaf/İşletme Profili yalnız Ayarlar'dan açıldığı için o dalın TAMAMI ölüydü.
    testWidgets('çekmecede Kuryeler · Muaf Telefonlar · Ayarlar girişleri VAR', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await setUser(db, id: 'p', role: 'patron');
        await addUser(db, 'p', 'Patron', 'patron');
      });

      await pumpShell(tester, db);
      await tanimlamalariAc(tester);

      for (final giris in ['Ürünler', 'Kuryeler', 'Muaf numaralar']) {
        expect(find.text(giris), findsOneWidget, reason: '$giris çekmecede yok');
      }
      // Ayarlar artık başlıktaki sarı yuvarlak düğme (prototip): metni yok, etiketi var.
      expect(find.bySemanticsLabel('Ayarlar'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    });

    // ÇEKMECE 2026-08-13'TE YENİDEN KURULDU: alt navigasyonu tekrarlayan dört satır (Ana Sayfa ·
    // Müşteriler · Siparişler · Gün Özeti) kaldırıldı — alt bar o hedeflere zaten tek dokunuşla
    // gidiyordu. Dolayısıyla "Kasa Devri" / "Gün Özeti & Kasa Devri" etiketleri artık YOK.
    //
    // BU TESTLERİN KORUDUĞU ŞEY DEĞİŞMEDİ ve etiket değildi: ROL KAPISININ KABUĞUN TAMAMINDA
    // çalıştığı. Çekmecenin kendi sözleşmesi test/kabuk/ui_kabuk_test.dart'ta; burası kapının
    // gerçek `HomeShell` içinde, gerçek yetki çözümüyle kurulduğunu doğrular.
    testWidgets('kurye kabuğu: YÖNETİM girişleri YOK, kendi iş ekranları VAR', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await setUser(db, id: 'k1', role: 'kurye');
        await addUser(db, 'k1', 'Kurye', 'kurye');
      });

      await pumpShell(tester, db);

      // Dilim 9 (2026-12-16): kuryede menü düğmesi çekmece yerine alttan kurye menüsünü açar
      // (prototip `CourierMenuSheet`). Kapalı çekmece ağaçta durduğu için ortak satırlar iki
      // kez bulunur; kapının sözleşmesi aynı: yönetim girişleri hiçbir yüzeyde yok.
      expect(find.text('Ürünler'), findsNothing);
      expect(find.text('Kuryeler'), findsNothing);
      expect(find.textContaining('Kurye · '), findsOneWidget, reason: 'kurye menüsü açıldı');
      expect(find.text('Siparişler'), findsOneWidget,
          reason: 'kuryenin kendi iş ekranı — YÖNETİM kapısıyla ilgisi yok');
      expect(find.text('Hesap ve cihazlar'), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    });

    testWidgets('patron + aktif kurye YOK: Ürünler/Gün sonu VAR (tek kişilik)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await setUser(db, id: 'p', role: 'patron');
        await addUser(db, 'p', 'Patron', 'patron'); // kurye YOK
      });

      await pumpShell(tester, db);

      await tanimlamalariAc(tester);
      expect(find.text('Ürünler'), findsOneWidget);
      // İKİ TANE olması DOĞRUDUR ve bilinçlidir: biri ana ekrandaki bento kutusu (bir RAKAM
      // gösterir, rakama dokunmak doğal), diğeri çekmece satırı (hangi sekmede olursan ol
      // ulaşılabilir). İkisi kabukta AYNI fonksiyonu çağırır, yani tek yetki kapısından geçer.
      expect(find.text('Alacak'), findsOneWidget); // bento kutusu (prototip adı)
      expect(find.text('Borçlular'), findsOneWidget,
          reason: 'tek kişilik bayide de günlük iş ekranları menüden ulaşılabilir');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    });

    testWidgets('patron kabuğu + aktif kurye VAR: menü kuryeVar\'a göre DEĞİŞMEZ',
        (tester) async {
      // Eski davranış: kasa devri girişi yöneticide yalnız aktif kurye varken açılıyordu.
      // Menü artık kurye SAYISINA göre değişmiyor — yönetici girişlerini her hâlde görür.
      // (Değişen tek şey rol kapılarıdır, kadro değil.)
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await setUser(db, id: 'p', role: 'patron');
        await addUser(db, 'p', 'Patron', 'patron');
        await addUser(db, 'k1', 'Kurye', 'kurye'); // aktif kurye VAR → çok kişilik
      });

      await pumpShell(tester, db);

      await tanimlamalariAc(tester);
      expect(find.text('Ürünler'), findsOneWidget);
      expect(find.text('Alacak'), findsOneWidget); // bento kutusu (prototip adı)
      expect(find.text('Borçlular'), findsOneWidget); // çekmece satırı
      expect(find.text('Kuryeler'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    });

    // NOT — "Ekran 4 / Menü sekmesi" testleri KALDIRILDI (2026-07-26): o ekran tasarımda YOK,
    // yerini Çekmece aldı; çekmecenin görünüm sözleşmesi test/kabuk/ui_kabuk_test.dart'ta.
  });
}
