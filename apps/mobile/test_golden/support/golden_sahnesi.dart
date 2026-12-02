// GOLDEN SAHNESİ — prototiple yan yana koymak için ekran görüntüsü üretir.
//
// NEDEN AYRI DİZİN (DECISIONS 2026-12-03): golden'lar işletim sistemi ve font çizimine bağlıdır;
// varsayılan `flutter test` takımında dururlarsa makineden makineye sahte kırmızı üretirler.
// Bu dizin ne varsayılan takıma ne CI'a girer. Üretim ve karşılaştırma elle yapılır:
//
//   cd apps/mobile && flutter test test_golden --update-goldens
//   node scripts/prototip-cek.mjs <dizin> ad=#kanca …     (depo kökünden, prototip tarafı)
//
// Ölçü prototip görünümüyle aynıdır: 430×900, 1×. Plus Jakarta Sans gerçek dosyadan yüklenir;
// yüklenmezse yazılar test fontunda kutu kutu çıkar ve karşılaştırma anlamsızlaşır.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/theme/app_theme.dart';
import 'package:sipario/theme/tokens.dart';

class GoldenSahnesi {
  GoldenSahnesi(this.tester);

  final WidgetTester tester;

  static const Size telefon = Size(430, 900);
  static bool _fontYuklendi = false;

  static Future<void> fontlariYukle() async {
    if (_fontYuklendi) return;
    final dosya = File('assets/fonts/PlusJakartaSans.ttf');
    final yukleyici = FontLoader(sipFontAile)
      ..addFont(Future.value(dosya.readAsBytesSync().buffer.asByteData()));
    await yukleyici.load();
    _fontYuklendi = true;
  }

  /// [govde]yi telefon ölçüsünde çizer ve `goldens/<ad>.png` ile karşılaştırır (ya da üretir).
  Future<void> ciz(String ad, Widget govde, {bool koyu = false, Size boyut = telefon}) async {
    await fontlariYukle();
    tester.view.physicalSize = boyut;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: koyu ? SipTheme.koyu() : SipTheme.acik(),
      home: govde,
    ));
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$ad.png'));
  }
}
