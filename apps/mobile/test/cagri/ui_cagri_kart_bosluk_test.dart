// Çağrı ekranının YERLEŞİMİ.
//
// Uygulama içindeki çağrı ekranı prototip `CallScreen` gibi TAM EKRANDIR (`absolute inset-0`).
// 2026-07-27'deki "kart ekran kenarına dayanıyor" bildirimi o günkü kutu karta aitti; yerli kart
// (Kotlin) hâlâ çağrı ekranının ortasında kutu olarak durur ve 16 dp yan boşluğu pencereden
// alır (`CallerCard.YAN_BOSLUK_DP`), çünkü altında telefonun Cevapla/Reddet düğmeleri vardır.
// Bu dosya Flutter yüzeyini sınar: ekranı doldurur, dar telefonda taşmaz.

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
  testWidgets('uygulama içindeki çağrı ekranı ekranı doldurur (prototip inset-0)', (tester) async {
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

    final ekranGenisligi = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    final sol = tester.getTopLeft(find.byType(CagriKarti)).dx;
    final sag = tester.getBottomRight(find.byType(CagriKarti)).dx;

    expect(sol, 0);
    expect(sag, ekranGenisligi);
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
