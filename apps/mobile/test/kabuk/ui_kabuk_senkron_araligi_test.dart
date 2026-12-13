// KABUK → SENKRON ARALIĞI KABLOLAMASI — "hesaplanıyor ama kimse çağırmıyor" kapısı.
//
// `SyncService.aralikDegistir`in KENDİ davranışı üç birim testiyle kilitli
// (`sync_yazim_tetigi_test.dart`: aynı değerde yeniden kurulum yok · durdurulmuş servisi
// diriltmez · tur atmaz). Kilitli OLMAYAN şey, kabuğun onu ÇAĞIRDIĞIYDI: `home_shell.dart`teki
// iki satır (paused dalında `arkaPlanAralik`, resumed dalında `onPlanAralik`) silinse o üç test
// de, yazım tetiğinin 14 testi de yeşil kalırdı — arka planda 30 sn'de bir uyanma sessizce geri
// gelir, kimse görmez.
//
// Bu deponun daha önce ödediği ders bu sınıftandır (2026-07-28): `sessizKontrol()` çalışıyor,
// yeni yapımı buluyor, bildirimleri dolduruyordu — ama bandı hiçbir ekran mount etmemişti.
// Boru hattının son halkası koptuğunda hiçbir şey çökmez, hiçbir şey de olmaz.
//
// BURADA ÖLÇÜLEN: kabuğun ÇAĞRIYI yapması. Çağrının ETKİSİ (zamanlayıcının gerçekten yeniden
// kurulması) birim testlerinin işi — widget testinde gerçek `Timer.periodic` kurdurmak
// "Timer is still pending" ile testi düşürürdü ve ölçtüğü şey zaten orada ölçülüyor.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/auth/session.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/screens/shell/home_shell.dart';
import 'package:sipario/sync/sync_service.dart';

import '../support/kabuk_yardimcilari.dart';

/// Kabuğun senkron servisine yaptığı ÇAĞRILARI kaydeden vekil.
///
/// [aralikDegistir] gerçeğini de koşar (`super`): kabuk `start()` çağırmadığı için servis
/// durdurulmuş sayılır ve gerçek uygulama hiçbir `Timer` KURMAZ — widget testinde bekleyen
/// zamanlayıcı bırakmadan asıl kodun içinden geçmiş oluruz.
///
/// [syncNow] BİLEREK `super`e gitmez: `resumed` dalı bir tur atıyor ve o tur gerçek veritabanı
/// + gerçek HTTP taşıması demek olurdu. Burada sınanan tur DEĞİL, aralık çağrısıdır.
class _KayitliSync extends SyncService {
  _KayitliSync(super.db);

  final aralikCagrilari = <Duration>[];
  int syncNowSayaci = 0;

  @override
  void aralikDegistir(Duration every) {
    aralikCagrilari.add(every);
    super.aralikDegistir(every);
  }

  @override
  Future<SyncOutcome> syncNow() async {
    syncNowSayaci++;
    return const SyncOutcome(ok: true);
  }
}

/// Kabuğu KANONİK yardımcılarla kurar (`test/support/kabuk_yardimcilari.dart`).
///
/// ⚠️ BU DOSYA ÖNCE KENDİ KOPYASINI YAZDI ve üç testi "Timer is still pending" ile düştü.
/// Fark mount'taydı: kopya `pumpAndSettle()` kullanıyordu, kanonik helper ise sahte zamanı
/// ilerletmek yerine `runAsync` ile GERÇEK bir olay döngüsü turu döndürüp tek `pump()` atıyor.
/// Kabuk beş Drift aboneliği taşır (kurye · izin · meta · karantina · senkron durumu); sahte
/// zamanda "yerleşene kadar" pompalamak bu akışların iptal zamanlayıcılarını teardown'a
/// taşıyordu. Kabuk testleri için ekran yardımcıları DEĞİL, kabuk yardımcıları kullanılır —
/// dosyanın kendi başlığı bunu yazıyor.
Future<_KayitliSync> _kabuguKur(WidgetTester tester) async {
  final db = AppDatabase(NativeDatabase.memory());
  final sync = _KayitliSync(db);
  await ekranaKoy(
    tester,
    HomeShell(db: db, session: Session(db), sync: sync, onLoggedOut: () {}),
  );
  sync.aralikCagrilari.clear(); // kuruluş gürültüsü sayılmasın
  return sync;
}

/// Yaşam döngüsünü GERÇEK CİHAZIN izlediği zincirle taşır: resumed ⇄ inactive ⇄ hidden ⇄
/// paused ⇄ detached (detached'tan resumed'a doğrudan dönülebilir).
///
/// ⚠️ NEDEN (2026-12-03): Bugün ekranına arama kutusu gelince ağaçta Flutter'ın kendi
/// `AppLifecycleListener`ı da var (yazı alanı) ve o, "paused → resumed" gibi cihazda hiç
/// olmayan atlamaları assert ile reddediyor. Test eskiden durumu tek adımda atlatıyordu.
void _gec(WidgetTester tester, AppLifecycleState hedef) {
  const zincir = [
    AppLifecycleState.resumed,
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.detached,
  ];
  final simdi = tester.binding.lifecycleState ?? AppLifecycleState.resumed;
  if (simdi == AppLifecycleState.detached && hedef == AppLifecycleState.resumed) {
    tester.binding.handleAppLifecycleStateChanged(hedef);
    return;
  }
  var i = zincir.indexOf(simdi);
  final j = zincir.indexOf(hedef);
  while (i != j) {
    i += j > i ? 1 : -1;
    tester.binding.handleAppLifecycleStateChanged(zincir[i]);
  }
}

/// Testi ÖN PLANDA bitirir — kapanıştan hemen önce çağrılır.
///
/// ⚠️ NEDEN GEREKLİ (üç test bunsuz "Timer is still pending" ile düştü): testi
/// `paused`/`hidden`/`detached` durumunda bırakmak Flutter'ın KENDİ bağlayıcısını arka plan
/// kipinde bırakıyor — kare üretimi kapalıyken sökme sırasında doğan sıfır süreli zamanlayıcılar
/// tüketilmiyor. Bunun ürün koduyla ilgisi yok; ölçtüğümüz çağrılar `expect`lerde ZATEN
/// doğrulanmış oluyor, bu satır yalnız cihazın gerçekte yaptığı şeyi taklit ediyor: kullanıcı
/// uygulamayı arka planda sonsuza dek bırakmaz, geri döner.
Future<void> _onPlanaDondur(WidgetTester tester) async {
  _gec(tester, AppLifecycleState.resumed);
  await tester.pump();
}

void main() {
  group('Yaşam döngüsü → senkron aralığı (kablolama)', () {
    testWidgets('paused ARKA PLAN aralığına gevşetir', (tester) async {
      final sync = await _kabuguKur(tester);

      _gec(tester, AppLifecycleState.paused);
      await tester.pump();

      expect(sync.aralikCagrilari, contains(SyncService.arkaPlanAralik),
          reason: 'ekrana bakılmayan cihazda 30 sn\'de bir uyanmak pili boşuna yakar; '
              'kabuk bu çağrıyı yapmazsa aralık ön planda takılı kalır');
      expect(sync.syncNowSayaci, 0, reason: 'arka plana geçerken tur ATILMAZ');

      await _onPlanaDondur(tester);
      await kapat(tester);
    });

    testWidgets('hidden ve detached da arka plandır', (tester) async {
      final sync = await _kabuguKur(tester);

      _gec(tester, AppLifecycleState.hidden);
      await tester.pump();
      expect(sync.aralikCagrilari, contains(SyncService.arkaPlanAralik));

      sync.aralikCagrilari.clear();
      _gec(tester, AppLifecycleState.detached);
      await tester.pump();
      expect(sync.aralikCagrilari, contains(SyncService.arkaPlanAralik),
          reason: 'üç durum da "kullanıcı ekrana bakmıyor" demektir');

      await _onPlanaDondur(tester);
      await kapat(tester);
    });

    testWidgets('resumed ÖN PLAN aralığına döner ve tek tur atar', (tester) async {
      final sync = await _kabuguKur(tester);

      _gec(tester, AppLifecycleState.paused);
      await tester.pump();
      sync.aralikCagrilari.clear();

      _gec(tester, AppLifecycleState.resumed);
      await tester.pump();

      expect(sync.aralikCagrilari, contains(SyncService.onPlanAralik),
          reason: 'patronun yazımı anında push ediliyor ama KURYE onu ancak kendi pull\'unda '
              'görür; öne gelen cihaz 2 dk\'da değil 30 sn\'de bakmalı');
      expect(sync.syncNowSayaci, 1,
          reason: 'öne gelişte TEK tur: `aralikDegistir` tur atmıyor, turu resumed dalı atıyor. '
              'İkisi birden atsaydı her öne gelişte çift istek olurdu');

      await kapat(tester);
    });

    testWidgets('inactive arka plan SAYILMAZ (bildirim perdesi / izin diyaloğu)', (tester) async {
      final sync = await _kabuguKur(tester);

      _gec(tester, AppLifecycleState.inactive);
      await tester.pump();

      expect(sync.aralikCagrilari, isEmpty,
          reason: 'bildirim perdesini açmak da izin diyaloğu da `inactive` üretir — kullanıcı '
              'hâlâ uygulamanın başındadır. Burada aralığı gevşetmek, telefonu her elleyende '
              'senkronu yavaşlatırdı (konum sayacının aynı gerekçesi)');
      expect(sync.syncNowSayaci, 0, reason: 'inactive resumed değildir, tur da atılmaz');

      await kapat(tester);
    });

    testWidgets('arka plan ⇄ ön plan gidiş gelişi aralığı doğru sırada taşır', (tester) async {
      final sync = await _kabuguKur(tester);

      _gec(tester, AppLifecycleState.paused);
      await tester.pump();
      _gec(tester, AppLifecycleState.resumed);
      await tester.pump();
      _gec(tester, AppLifecycleState.paused);
      await tester.pump();

      // Gerçek zincirde hidden ve paused İKİSİ de arka plan çağrısı yapar; `aralikDegistir`
      // aynı değerde hiçbir şey yapmadığı için ardışık tekrarlar tek geçiş sayılır.
      final gecisler = <Duration>[];
      for (final a in sync.aralikCagrilari) {
        if (gecisler.isEmpty || gecisler.last != a) gecisler.add(a);
      }
      expect(gecisler, [
        SyncService.arkaPlanAralik,
        SyncService.onPlanAralik,
        SyncService.arkaPlanAralik,
      ], reason: 'her geçişte bir çağrı — biri eksikse cihaz yanlış aralıkta takılı kalır');

      await _onPlanaDondur(tester);
      await kapat(tester);
    });
  });
}
