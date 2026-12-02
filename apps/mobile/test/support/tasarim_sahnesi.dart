// TASARIM SİSTEMİ testlerinin fikstürü: bileşeni telefon ölçüsünde (430×900) yeni temayla
// çizer, dikte motorunun sahtesini yerine koyar ve testten sonra her şeyi geri alır.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/theme/app_theme.dart';
import 'package:sipario/theme/components/sesli_giris.dart';

/// Prototip görünümüyle aynı ölçüde (430×900, 1×) tek bileşen sahnesi.
class TasarimSahnesi {
  TasarimSahnesi(this.tester);

  final WidgetTester tester;
  SahteDikte? _dikte;
  SesliGiris Function()? _eskiUretici;

  static const Size telefon = Size(430, 900);

  Future<void> kur(Widget govde, {bool koyu = false}) async {
    tester.view.physicalSize = telefon;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: koyu ? SipTheme.koyu() : SipTheme.acik(),
      home: Scaffold(body: SafeArea(child: govde)),
    ));
  }

  /// Dikte motorunun yerine sahtesini koyar; testten sonra eskisine döner.
  SahteDikte dikteyiSahteyleDegistir() {
    _eskiUretici ??= sesliGirisUret;
    final d = _dikte ??= SahteDikte();
    sesliGirisUret = () => d;
    addTearDown(() {
      final eski = _eskiUretici;
      if (eski != null) sesliGirisUret = eski;
    });
    return d;
  }

  /// Bekleyen zamanlayıcıları (toast, kaydırma onayı gecikmesi) söndürüp ağacı boşaltır.
  Future<void> kapat() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  }
}

/// Eklentisiz dikte motoru: dinlemeyi başlatır, metni test söyler.
class SahteDikte implements SesliGiris {
  SesDurumu _durum = SesDurumu.bilinmiyor;
  void Function(String metin, {required bool nihai})? _onMetin;
  void Function(String? gerekce)? _onBitis;
  int dinlemeSayisi = 0;

  @override
  SesDurumu get durum => _durum;

  @override
  String? get gerekce => null;

  @override
  Future<bool> hazirla() async {
    _durum = SesDurumu.hazir;
    return true;
  }

  @override
  Future<void> dinle({
    required void Function(String metin, {required bool nihai}) onMetin,
    required void Function(String? gerekce) onBitis,
  }) async {
    dinlemeSayisi++;
    _durum = SesDurumu.dinliyor;
    _onMetin = onMetin;
    _onBitis = onBitis;
  }

  /// Motorun tanıdığı metni alana iletir.
  void soyle(String metin, {bool nihai = true}) => _onMetin?.call(metin, nihai: nihai);

  @override
  Future<void> durdur() async {
    _durum = SesDurumu.hazir;
    final b = _onBitis;
    _onBitis = null;
    b?.call(null);
  }

  @override
  void birak() {
    _onMetin = null;
    _onBitis = null;
  }
}
