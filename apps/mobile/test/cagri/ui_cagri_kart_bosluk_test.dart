// Çağrı ekranının YERLEŞİMİ.
//
// Uygulama içindeki çağrı kartı prototip `CallScreen` gibi EKRANIN ORTASINDA tek karttır
// (`flex items-center px-3`, kullanıcı kararı 2026-12-17; 2026-12-16'daki tam ekranın yerini
// aldı). Yerli kart (Kotlin) da ortada, iki yandan 12 dp boşlukla durur.
// Bu dosya Flutter yüzeyini sınar: ortadadır, yanlarda boşluk bırakır, dar telefonda taşmaz.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/cagri/cagri_karti.dart';
import 'package:sipario/screens/cagri/cagri_model.dart';
import 'package:sipario/theme/app_theme.dart';

const _kisi = CagriKisi(
  numara: '0532 415 22 90',
  musteriId: 'm1',
  ad: 'Ahmet Yılmaz',
  bakiyeKurus: 34000,
  adres: 'Cumhuriyet Mah. 5. Sk. No:12/4',
);

/// Ekranın canlı noktası sonsuz nabız atar — `pumpAndSettle` asılır, geçişi elle ilerletiyoruz.
Future<void> _gecis(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('uygulama içindeki çağrı kartı ortadadır, yanlarda 12 px boşluk', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
      theme: SipTheme.acik(),
      home: Scaffold(body: Builder(builder: (c) {
        ctx = c;
        return const SizedBox.shrink();
      })),
    ));

    cagriKartiGoster(ctx, kisi: _kisi);
    await _gecis(tester);

    final ekran = tester.view.physicalSize / tester.view.devicePixelRatio;
    final kart = tester.getRect(find.byType(CagriKarti));

    expect(kart.left, 12);
    expect(kart.right, ekran.width - 12);
    // Tam ekran değil: kart içeriği kadar yüksektir ve dikeyde ortalanır.
    expect(kart.height, lessThan(ekran.height / 2));
    expect(kart.center.dy, moreOrLessEquals(ekran.height / 2, epsilon: 1));
  });

  testWidgets('dar telefonda uzun ad, uzun adres ve not TAŞMAZ', (tester) async {
    // Taşma testi dar bir ekranda yapılır: 320dp, desteklenen en dar telefon sınıfı.
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
      theme: SipTheme.acik(),
      home: Scaffold(body: Builder(builder: (c) {
        ctx = c;
        return const SizedBox.shrink();
      })),
    ));

    cagriKartiGoster(
      ctx,
      kisi: const CagriKisi(
        numara: '+90 532 415 22 90',
        musteriId: 'm1',
        ad: 'Abdurrahman Muhammedoğlu Karahisarlıoğulları',
        bakiyeKurus: 1234567,
        adres: 'Cumhuriyet Mahallesi 5. Sokak Numara 12 Daire 4 Zemin Kat Sarı Bina',
        not: 'Zil çalışmıyor, gelince arayın; köpek var, bahçe kapısından girmeyin.',
        sonHareket: 'Son sipariş: Damacana 19 L ×2, Pet Su 0,5 L ×24 (10:24)',
        sonSiparisDurumu: 'Teslim edildi',
      ),
    );
    await _gecis(tester);

    // Taşma, Flutter'da çizim sırasında istisna olarak raporlanır (`RenderFlex overflowed`).
    expect(tester.takeException(), isNull);
    expect(find.byType(CagriKarti), findsOneWidget);
    // Uzun içerik kartı ekran dışına da taşırmamalı.
    final sag = tester.getBottomRight(find.byType(CagriKarti)).dx;
    expect(sag, lessThanOrEqualTo(320));
  });
}
