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
import 'package:sipario/screens/orders/harita_icerigi.dart';
import 'package:sipario/screens/orders/harita_yandex.dart';
import 'package:sipario/screens/orders/order_list_screen.dart';
import 'package:sipario/screens/orders/siparis_harita.dart';

import '../support/harita_ortami.dart';
import '../support/siparis_yardimci.dart';

/// HARİTA EKRANI — STİL ve KAMERA KONTROLLERİ.
///
/// Bölme gerekçesi: `ui_siparis_harita_test.dart` başlığı. Kamera yerel motordadır ve widget
/// testinde çizilemez; testler kameraya verilen KOMUTLARI sahte tuvalden okur.
void main() {
  group('Sipariş haritası — stil ve kamera', () {
    late SahteHaritaTuvali harita;
    setUp(() => harita = haritaDikisleriniSahtele());

    Future<AppDatabase> ikiDurak(WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await siparisEkle(db, ad: 'Ayşe Yılmaz', lat: 36.8841, lng: 30.7056, sira: 0);
        await siparisEkle(db, ad: 'Mehmet Kaya', lat: 36.9200, lng: 30.7600, sira: 10);
      });
      return db;
    }

    testWidgets('AÇIK temada harita gündüz kipinde açılır', (tester) async {
      genisYuzey(tester);
      final db = await ikiDurak(tester);

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      expect(harita.sonAyar!.koyu, isFalse);

      await ekraniKapat(tester);
    });

    testWidgets('KOYU temada harita gece kipine geçer', (tester) async {
      // Saha bulgusu (2026-07-29): uygulama koyu temadayken harita bembeyaz açılıyordu —
      // hem göz alıyor hem "bozuk" izlenimi veriyordu. Harita temayı İZLER (MapKit gece modu).
      genisYuzey(tester);
      final db = await ikiDurak(tester);

      await tester.pumpWidget(sipKabukKoyu(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      expect(harita.sonAyar!.koyu, isTrue);

      await ekraniKapat(tester);
    });

    test('MapKit Türkçe yerel ayarla kurulur ve anahtar derlemeden gelir', () {
      // Yer adları Türkçe olmalı; anahtar kaynak koda YAZILMAZ (dart-define). Testte anahtar
      // verilmediği için boştur — üretim tuvali bu durumda sebebi ekrana yazar.
      expect(YandexHaritaMotoru.yerelAyar, 'tr_TR');
      expect(YandexHaritaMotoru.anahtar, isEmpty);
    });

    testWidgets('kadraj üstteki başlığın ve alttaki kart rayının payını bırakır', (tester) async {
      // Prototip `MapPage` (2026-12-04): üstte başlık + lejant, altta kart rayı. Sığdırılan bir
      // pin onların altında kalırsa dokunulamaz.
      genisYuzey(tester);
      final db = await ikiDurak(tester);

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      final pay = harita.sonAyar!.kenarBoslugu;
      expect(pay.top, greaterThan(12 + 44 + 12 + 28));
      expect(pay.bottom, greaterThan(200), reason: 'kart rayı');

      await ekraniKapat(tester);
    });

    testWidgets('tek kişilik bayide "Sıradakine odakla" ilk durağı seçer ve ona yaklaşır',
        (tester) async {
      genisYuzey(tester);
      final db = await ikiDurak(tester);

      await tester.pumpWidget(sipKabuk(SiparisHaritaEkrani(db: db, writable: true)));
      await akisiBekle(tester);

      expect(find.bySemanticsLabel('Kuryeleri gizle'), findsNothing, reason: 'ekip yok');
      expect(find.bySemanticsLabel('Yakınlaş'), findsNothing,
          reason: 'eski kontrol sütunu prototipte yok');
      await tester.tap(find.bySemanticsLabel('Sıradakine odakla'));
      await akisiBekle(tester);

      final yaklas = harita.komutlar.whereType<DurakaYaklasKomutu>().single;
      expect(yaklas.nokta, const HaritaNoktasi(36.8841, 30.7056));
      expect(harita.icerik.duraklar.firstWhere((d) => d.secili).ad, 'Ayşe Yılmaz');

      await ekraniKapat(tester);
    });

    testWidgets('sipariş listesinden başlıktaki harita düğmesiyle açılır', (tester) async {
      // Yeni arayüz (2026-12-03): harita başlıktaki yuvarlak düğmededir; erişilebilirlik etiketi
      // "Sipariş haritası".
      genisYuzey(tester);
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await siparisEkle(db, ad: 'Ayşe Yılmaz', lat: 36.8841, lng: 30.7056, sira: 0);
      });

      await tester.pumpWidget(sipKabuk(OrderListScreen(db: db, writable: true)));
      await akisiBekle(tester);

      await tester.tap(find.bySemanticsLabel('Sipariş haritası'));
      await akisiBekle(tester, ms: 400);
      await akisiBekle(tester, ms: 400);

      expect(find.byType(SiparisHaritaEkrani), findsOneWidget);
      expect(harita.duraklar, findsOneWidget);

      await ekraniKapat(tester);
    });
  });
}
