// ROTA KONUMU + SİPARİŞ HARİTASI (kullanıcı isteği 2026-07-29).
//
// İki iş, tek dert: "Oto Sırala" nereden başlıyor ve o sıra yeryüzünde neye benziyor?
//
//  A. Oto sıralama kuryenin BULUNDUĞU noktadan başlar (`start`). Konum alınamazsa istek yine
//     gider ama kullanıcıya HANGİ KİPTE sıralandığı söylenir — sessiz bozulma yasak.
//  B. Harita ekranı açık siparişleri rota sırasında numaralı pinlerle çizer.
//
// Bu dosyadaki widget testleri AĞA ve PLATFORM KANALINA hiç uzanmaz: `cihazKonumuOku`,
// `rotaApiUret` ve `haritaTuvaliUret` dikişleri sahtelenir. Sızan bir sahte bir sonraki testte
// sessizce yanlış sonuç üretir — üçü de tearDown'da geri alınır.


import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/konum/cihaz_konumu.dart';
import 'package:sipario/screens/orders/harita_icerigi.dart';
import 'package:sipario/screens/orders/harita_kart_rayi.dart';
import 'package:sipario/screens/orders/order_detail_screen.dart';
import 'package:sipario/screens/orders/siparis_harita.dart';

import '../support/harita_ortami.dart';
import '../support/siparis_yardimci.dart';


/// HARİTA EKRANI — pinler · kurye katmanı · boş durum.
///
/// Bölme gerekçesi: `ui_siparis_harita_test.dart` başlığı.

/// HARİTA EKRANI — PİNLER ve KART RAYI (prototip `MapPage`, 2026-12-04; özet penceresi kalktı).
///
/// Bölme gerekçesi: `ui_siparis_harita_test.dart` başlığı. Stil/kamera kontrolleri
/// `ui_siparis_harita_kontrol_test.dart`ta; ortak fikstür `support/harita_ortami.dart`.
void main() {
  group('Sipariş haritası — pinler ve kart rayı', () {
    late SahteHaritaTuvali harita;
    setUp(() => harita = haritaDikisleriniSahtele());


    testWidgets('koordinatlı AÇIK siparişler numaralı pin olur; teslim edilen olmaz',
        (tester) async {
      genisYuzey(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await siparisEkle(db, ad: 'Ayşe Yılmaz', lat: 36.8841, lng: 30.7056, sira: 0);
        await siparisEkle(db, ad: 'Mehmet Kaya', lat: 36.8900, lng: 30.7100, sira: 10);
        await siparisEkle(db,
            ad: 'Teslim Edilmiş', lat: 36.8700, lng: 30.7200, sira: 20, teslim: true);
      });

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      expect(harita.duraklar, findsNWidgets(2));
      expect(harita.durak(1), findsOneWidget);
      expect(harita.durak(2), findsOneWidget);
      expect(harita.durak(3), findsNothing,
          reason: 'teslim edilmiş sipariş rotada bir durak değildir');
      // Üst başlıkta durak sayısı — kullanıcı haritayı saymak zorunda kalmasın.
      expect(find.text('2 açık'), findsOneWidget);
      // Konumsuz sipariş yok → bant hiç çizilmez.
      expect(find.byType(KonumsuzBant), findsNothing);

      await ekraniKapat(tester);
    });

    testWidgets('konumsuz açık siparişin SAYISI bantta yazar', (tester) async {
      genisYuzey(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await siparisEkle(db, ad: 'Ayşe Yılmaz', lat: 36.8841, lng: 30.7056, sira: 0);
        await siparisEkle(db, ad: 'Konumsuz Müşteri', sira: 10);
      });

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      expect(harita.duraklar, findsOneWidget);
      // Metin SÖZLEŞMEDİR: sessizce yutulan sipariş, eksik koşulan rota demektir.
      expect(find.text('1 siparişin konumu yok, haritada görünmüyor'), findsOneWidget);

      await ekraniKapat(tester);
    });

    /// Seçili durağın adı (sahte tuval içeriğinden).
    String? seciliAd() => harita.icerik.duraklar.where((d) => d.secili).firstOrNull?.ad;

    testWidgets('açılışta ilk durak seçilidir; altta her durağın kartı vardır', (tester) async {
      genisYuzey(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await siparisEkle(db, ad: 'Ayşe Yılmaz', lat: 36.8841, lng: 30.7056, sira: 0);
        await siparisEkle(db, ad: 'Mehmet Kaya', lat: 36.8900, lng: 30.7100, sira: 10);
      });

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      expect(find.byType(HaritaKartRayi), findsOneWidget);
      expect(find.text('Ayşe Yılmaz'), findsOneWidget);
      expect(find.text('Mehmet Kaya'), findsOneWidget);
      expect(seciliAd(), 'Ayşe Yılmaz');
      expect(harita.icerik.duraklar.where((d) => d.secili), hasLength(1),
          reason: 'aynı anda tek pin halkalı');

      await ekraniKapat(tester);
    });

    testWidgets('pine dokununca o sipariş seçilir ve kamera pine yaklaşır; detay AÇILMAZ',
        (tester) async {
      genisYuzey(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await siparisEkle(db, ad: 'Ayşe Yılmaz', lat: 36.8841, lng: 30.7056, sira: 0);
        await siparisEkle(db, ad: 'Mehmet Kaya', lat: 36.8900, lng: 30.7100, sira: 10);
      });

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      await tester.tap(harita.durak(2));
      await akisiBekle(tester, ms: 400);

      expect(seciliAd(), 'Mehmet Kaya');
      // Kart rayı alttan örter: pin onun ÜSTÜNDE kalan bölgeye oturtulur.
      final yaklas = harita.komutlar.whereType<DurakaYaklasKomutu>().single;
      expect(yaklas.nokta, const HaritaNoktasi(36.8900, 30.7100));
      expect(yaklas.ortulenOran, SiparisHaritaGorunumu.rayOrtusu);
      expect(find.byType(SiparisDetayGovde), findsNothing);

      // Başka pine dokunmak seçimi taşır.
      await tester.tap(harita.durak(1));
      await akisiBekle(tester, ms: 400);
      expect(seciliAd(), 'Ayşe Yılmaz');

      await ekraniKapat(tester);
    });

    testWidgets('kart rayı kaydırılınca seçim sonraki siparişe geçer', (tester) async {
      genisYuzey(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await siparisEkle(db, ad: 'Ayşe Yılmaz', lat: 36.8841, lng: 30.7056, sira: 0);
        await siparisEkle(db, ad: 'Mehmet Kaya', lat: 36.8900, lng: 30.7100, sira: 10);
      });

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      await tester.drag(find.byType(HaritaKartRayi), const Offset(-500, 0));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await akisiBekle(tester);
      expect(seciliAd(), 'Mehmet Kaya');

      await ekraniKapat(tester);
    });

    testWidgets('karta dokununca sipariş detayı açılır', (tester) async {
      genisYuzey(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await siparisEkle(db, ad: 'Mehmet Kaya', lat: 36.8900, lng: 30.7100, sira: 0);
      });

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);
      await tester.tap(find.text('Mehmet Kaya'));
      await akisiBekle(tester, ms: 600);

      expect(find.byType(SiparisDetayGovde), findsOneWidget);

      await ekraniKapat(tester);
    });

    testWidgets('hiç durak yoksa boş durum çizilir, harita kurulmaz', (tester) async {
      // Veri yokken haritayı bir şehre sabitlemek kullanıcıya "pinlerim nerede" dedirtir.
      genisYuzey(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await siparisEkle(db, ad: 'Konumsuz Müşteri');
      });

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      expect(harita.sonAyar, isNull, reason: 'harita tuvali hiç kurulmadı');
      expect(find.text('Haritada gösterilecek sipariş yok'), findsOneWidget);
      expect(find.text('1 siparişin konumu yok, haritada görünmüyor'), findsOneWidget);

      await ekraniKapat(tester);
    });

    testWidgets('cihaz konumu alınabiliyorsa AYRI bir işaret çizilir', (tester) async {
      cihazKonumuOku =
          () async => const CihazKonumu(lat: 36.8850, lng: 30.7060, dogrulukM: 15);

      genisYuzey(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await siparisEkle(db, ad: 'Ayşe Yılmaz', lat: 36.8841, lng: 30.7056, sira: 0);
      });

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      expect(harita.cihaz, findsOneWidget);
      expect(harita.icerik.cihaz, const HaritaNoktasi(36.8850, 30.7060));
      // Cihaz bir DURAK değildir: numara almaz, durak sayısını da değiştirmez.
      expect(harita.duraklar, findsOneWidget);
      expect(find.text('1 açık'), findsOneWidget);
      // Rota çizgisi CİHAZDAN başlar: oto sıralama da oradan başlıyor.
      expect(harita.icerik.rotaNoktalari, const [
        HaritaNoktasi(36.8850, 30.7060),
        HaritaNoktasi(36.8841, 30.7056),
      ]);

      await ekraniKapat(tester);
    });

    // ───────────────────────────────────────────────────────────────────────────────────────
    // Stil ve kontroller (kullanıcı isteği 2026-07-29: "harita stili uygulamaya yakın olmalı,
    // gereksiz şeyler kaldırılmalı, harita butonları eklenmeli")
    // ───────────────────────────────────────────────────────────────────────────────────────

  });
}
