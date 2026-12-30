// YENİLİK ORTAMI — güncelleme sonrası pencere ve menüdeki sürüm satırı testlerinin fikstürü.
// Gerçek dosyaya yazan depoyu geçici dizinde kurar; "uygulama yeniden açıldı" yeni depo demektir.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/guncelleme/surum_notlari.dart';
import 'package:sipario/guncelleme/yenilik_deposu.dart';
import 'package:sipario/screens/isletme/yenilik_kapisi.dart';
import 'package:sipario/theme/app_theme.dart';

class YenilikOrtami {
  YenilikOrtami() : _dizin = Directory.systemTemp.createTempSync('sipario_yenilik') {
    _yeniDepo();
  }

  final Directory _dizin;
  final YenilikDeposu _eski = yenilikDeposu;

  static String get ilkMadde => kSurumNotlari.first.maddeler.first;

  YenilikDeposu get depo => yenilikDeposu;

  void _yeniDepo({String? surum}) =>
      yenilikDeposu = YenilikDeposu(dizin: () async => _dizin.path, surum: surum);

  /// Sahte saatte başlayan disk yazımı test bittikten sonra kapanabilir; Windows o sırada silmeye
  /// izin vermez, kısa süre yeniden denenir.
  Future<void> kapat() async {
    yenilikDeposu = _eski;
    for (var i = 0; i < 20; i++) {
      try {
        return _dizin.deleteSync(recursive: true);
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    }
  }

  /// Uygulamayı (yeniden) açar: depo diskten okunur. [surum] verilirse o sürümün derlemesidir.
  Future<void> ac({bool oturumVardi = true, String? surum}) {
    _yeniDepo(surum: surum);
    return depo.yukle(oturumVardi: oturumVardi);
  }

  Future<void> kabuguCiz(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: SipTheme.acik(),
      home: const YenilikKapisi(child: Scaffold(body: Text('kabuk'))),
    ));
    await tester.pump(kYenilikGecikmesi);
    await tester.pumpAndSettle();
  }

  /// Dokunup diske yazmanın bitmesini bekler.
  Future<void> dokun(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }
}
