// Çağrı kartı + çağrı günlüğü UI testleri.
// Tasarım kaynağı: prototip CallScreen (docs/tasarim/sipario-v2.html), muaf numara kuralı.
//
// KAPSAM NOTU: gerçek cihazda çağrı anında çizilen kart saf Kotlin'dir
// (android/.../CallerCard.kt) ve buradan test EDİLEMEZ. Bu dosya Flutter karşılığını
// (uygulama önplandayken ve Ayarlar'daki simülasyonda kullanılan kart) doğrular.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/cagri/cagri_karti.dart';
import 'package:sipario/screens/cagri/cagri_model.dart';
import 'package:sipario/theme/app_theme.dart';

Widget _kabuk(Widget govde, {bool koyu = false}) => MaterialApp(
      theme: koyu ? SipTheme.koyu() : SipTheme.acik(),
      home: Scaffold(body: govde),
    );

/// Kartın canlı noktası sonsuz nabız atar, yani ağaç HİÇ oturmaz — `pumpAndSettle`
/// zaman aşımına düşer. Geçişleri elle ilerletiyoruz.
Future<void> _gecis(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

const _ahmet = CagriKisi(
  numara: '0532 415 22 90',
  musteriId: 'm1',
  ad: 'Ahmet Yılmaz',
  bakiyeKurus: 34000,
  adres: 'Cumhuriyet Mah. 5. Sk. No:12/4',
  konumVar: true,
  not: 'Zil çalışmıyor, gelince arayın.',
  sonHareket: 'Son sipariş: Damacana 19 L ×2 (10:24)',
  musteriNo: 1297,
);

const _selin = CagriKisi(
  numara: '0533 220 78 41',
  musteriId: 'm2',
  ad: 'Selin Kaya',
);

const _murat = CagriKisi(
  numara: '0542 907 63 22',
  musteriId: 'm3',
  ad: 'Murat Öz',
  bakiyeKurus: -12000,
);

/// ÇAĞRI KARTI — kayıtlı müşteri · kayıtsız numara · muaf numara.
///
/// DOSYA İKİYE BÖLÜNDÜ (2026-08-17, 500 satır kuralı — 709 satırdı): çağrı günlüğü ve saf
/// kurallar `ui_cagri_gunlugu_test.dart`ta.
void main() {
  group('sonOnHane / numaraMuafMi', () {
    test('üç yazım biçimi de aynı son 10 haneye iner', () {
      expect(sonOnHane('+90 532 415 22 90'), '5324152290');
      expect(sonOnHane('0532 415 22 90'), '5324152290');
      expect(sonOnHane('5324152290'), '5324152290');
    });

    test('muaf listesi biçimden bağımsız eşleşir', () {
      expect(numaraMuafMi('+905331111111', ['0533 111 11 11']), isTrue);
      expect(numaraMuafMi('0533 111 11 11', ['5331111111']), isTrue);
      expect(numaraMuafMi('0532 415 22 90', ['0533 111 11 11']), isFalse);
      expect(numaraMuafMi('0532 415 22 90', const []), isFalse);
    });

    test('10 haneden kısa numara asla muaf sayılmaz', () {
      // Gizli numara / kısa servis numarası boş bir muaf kaydıyla eşleşip kartı susturmamalı.
      expect(numaraMuafMi('', ['']), isFalse);
      expect(numaraMuafMi('112', ['112']), isFalse);
    });
  });

  // Prototip CallScreen (docs/tasarim/sipario-v2.html): koyu zemin, büyük ad, "#no telefon",
  // Adres kutusu, Bakiye + Son sipariş ikilisi, altta "Sipariş aç" ve "Müşteri kartı".
  group('CagriKarti — kayıtlı müşteri (prototip "Kayıtlı müşteri arıyor")', () {
    testWidgets('borçluda ad, numara, adres kutusu ve mercan bakiye görünür', (tester) async {
      await tester.pumpWidget(_kabuk(CagriKarti(kisi: _ahmet, onSiparis: () {}, onDefter: () {})));

      expect(find.text('Gelen arama'), findsOneWidget);
      expect(find.text('Ahmet Yılmaz'), findsOneWidget);
      expect(find.text('#1297'), findsOneWidget);
      expect(find.text('0532 415 22 90'), findsOneWidget);

      expect(find.text('ADRES'), findsOneWidget);
      expect(find.textContaining('Cumhuriyet Mah. 5. Sk. No:12/4', findRichText: true), findsOneWidget);
      expect(find.text('Zil çalışmıyor, gelince arayın.'), findsOneWidget);
      expect(find.text('Konum kayıtlı'), findsOneWidget);

      expect(find.text('BAKİYE'), findsOneWidget);
      expect(find.text('₺340'), findsOneWidget);
      expect(find.text('borcu var'), findsOneWidget);
      expect(find.text('SON SİPARİŞ'), findsOneWidget);

      // Her zamanki sipariş yokken birincil düğme "Sipariş aç"tır (prototip).
      expect(find.text('Sipariş aç'), findsOneWidget);
      expect(find.text('Müşteri kartı'), findsOneWidget);
      expect(find.text('Aynısını gönder'), findsNothing);
      expect(find.text('Yalnız müşteri olarak kaydet'), findsNothing);
    });

    testWidgets('alacaklıda bakiye "alacağı var" der', (tester) async {
      await tester.pumpWidget(_kabuk(const CagriKarti(kisi: _murat)));

      expect(find.text('₺120'), findsOneWidget);
      expect(find.text('alacağı var'), findsOneWidget);
      expect(find.text('borcu var'), findsNothing);
    });

    testWidgets('bakiyesi temiz müşteride "Temiz · borcu yok" yazar', (tester) async {
      await tester.pumpWidget(_kabuk(const CagriKarti(kisi: _selin)));

      expect(find.text('Temiz'), findsOneWidget);
      expect(find.text('borcu yok'), findsOneWidget);
      expect(find.text('Adres girilmemiş'), findsOneWidget);
      expect(find.text('Konum alınmamış'), findsOneWidget);
    });

    testWidgets('zemin temadan bağımsız koyu mürekkeptir', (tester) async {
      await tester.pumpWidget(_kabuk(const CagriKarti(kisi: _ahmet)));
      final zemin = tester.widget<Material>(
        find.descendant(of: find.byType(CagriKarti), matching: find.byType(Material)).first,
      );
      expect(zemin.color, const Color(0xFF181715));
    });

    testWidgets('eylemler doğru geri çağrıyı tetikler', (tester) async {
      var siparis = 0;
      var kart = 0;
      var kapat = 0;
      await tester.pumpWidget(_kabuk(CagriKarti(
        kisi: _ahmet,
        onSiparis: () => siparis++,
        onDefter: () => kart++,
        onKapat: () => kapat++,
      )));

      await tester.tap(find.text('Sipariş aç'));
      await tester.tap(find.text('Müşteri kartı'));
      await tester.tap(find.bySemanticsLabel('Kapat'));
      await tester.pump();

      expect(siparis, 1);
      expect(kart, 1);
      expect(kapat, 1);
    });
  });

  group('CagriKarti — kayıtsız numara (prototip "Yeni numara arıyor")', () {
    testWidgets('numara baskın, üç eylem prototipteki adlarıyla', (tester) async {
      var yeni = 0;
      var kaydet = 0;
      var muaf = 0;
      await tester.pumpWidget(_kabuk(CagriKarti(
        kisi: const CagriKisi.kayitsiz('0216 555 01 88'),
        onYeniSiparis: () => yeni++,
        onKaydet: () => kaydet++,
        onMuaf: () => muaf++,
      )));

      expect(find.text('0216 555 01 88'), findsOneWidget);
      expect(find.text('Bu numara defterinizde yok'), findsOneWidget);
      // Kayıtsızda bakiye/adres dili hiç görünmez.
      expect(find.text('BAKİYE'), findsNothing);
      expect(find.text('ADRES'), findsNothing);
      expect(find.text('Müşteri kartı'), findsNothing);

      await tester.tap(find.text('Sipariş aç ve kaydet'));
      await tester.tap(find.text('Yalnız müşteri olarak kaydet'));
      await tester.tap(find.text('Kişisel numara, bir daha gösterme'));
      await tester.pump();
      expect((yeni, kaydet, muaf), (1, 1, 1));
    });

    testWidgets('koyu temada da aynı içerik çizilir', (tester) async {
      await tester.pumpWidget(_kabuk(const CagriKarti(kisi: _ahmet), koyu: true));
      expect(find.text('Ahmet Yılmaz'), findsOneWidget);
      expect(find.text('₺340'), findsOneWidget);
    });
  });

  group('cagriKartiGoster — muaf numara', () {
    testWidgets('muaf numarada kart HİÇ açılmaz', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(_kabuk(Builder(builder: (c) {
        ctx = c;
        return const SizedBox.shrink();
      })));

      final sonuc = await cagriKartiGoster(
        ctx,
        kisi: const CagriKisi.kayitsiz('0533 111 11 11'),
        muafNumaralar: const ['+90 533 111 11 11'],
      );
      await tester.pumpAndSettle();

      expect(sonuc, isNull);
      expect(find.text('Gelen arama'), findsNothing);
    });

    testWidgets('muaf olmayan numarada kart açılır ve eylemle kapanır', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(_kabuk(Builder(builder: (c) {
        ctx = c;
        return const SizedBox.shrink();
      })));

      final bekleyen = cagriKartiGoster(
        ctx,
        kisi: _ahmet,
        muafNumaralar: const ['0533 111 11 11'],
      );
      await _gecis(tester);
      expect(find.text('Gelen arama'), findsOneWidget);

      await tester.tap(find.text('Müşteri kartı'));
      await _gecis(tester);

      expect(await bekleyen, CagriEylemi.defter);
      expect(find.text('Gelen arama'), findsNothing);
    });
  });

}
