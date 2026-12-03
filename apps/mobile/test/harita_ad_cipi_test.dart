// HARİTA PİNLERİ — durak kapsülü (prototip `MapPage`, 2026-12-04) ve kurye ad çipi.
//
// Kilitlenen sözleşmeler: (1) durak kapsülünün seçili ve seçisiz görseli AYNI ölçüde, çapası
// aynı yerde (geç yüklenen görsel haritada kaymaz, 2026-09-30 dersi), (2) kurye çipinin çapası
// pinin merkezi, uzun ad kısaltılır.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/orders/harita_ad_cipi.dart';
import 'package:sipario/screens/orders/harita_durak_kapsulu.dart';
import 'package:sipario/screens/orders/harita_kurye_katmani.dart' show kKuryeMotorYolu;
import 'package:sipario/theme/tokens.dart';

/// Çizim fikstürü: temanın renkleri + yazı tipi yüklü bir ortamda pin/çip üretir.
class _CipOrtami {
  static const renkler = DurakCipRenkleri(
    vurgu: Color(0xFF3D5AFE),
    vurguUstu: Colors.white,
    yuzey: Colors.white,
    metin: Color(0xFF16151A),
    cizgi: Color(0xFFE6E4EC),
  );

  static Future<void> yaziTipiniYukle() async {
    final dosya = File('assets/fonts/PlusJakartaSans.ttf');
    final yukleyici = FontLoader(sipFontBody)
      ..addFont(Future.value(dosya.readAsBytesSync().buffer.asByteData()));
    await yukleyici.load();
  }

  DurakKapsulu kapsul({String kod = '#1043', int? sira, bool secili = false, double dpr = 3}) =>
      DurakKapsulu(
        dolgu: const Color(0xFFF6D77A),
        dpr: dpr,
        kod: kod,
        sira: sira,
        secili: secili,
      );

  KuryeAdCipi kurye({bool taze = true, String ad = 'Ali', String ek = '', Color? renk}) =>
      KuryeAdCipi(
        taze: taze,
        motorYolu: kKuryeMotorYolu,
        ad: ad,
        ek: ek,
        renkler: renkler.pinRengiyle(renk),
        dpr: 3,
      );
}

void main() {
  final o = _CipOrtami();
  setUpAll(_CipOrtami.yaziTipiniYukle);

  group('durak kapsülü', () {
    test('⭐ seçili ve seçisiz görsel AYNI ölçüde, çapa aynı yerde', () {
      final a = o.kapsul();
      final b = o.kapsul(secili: true);
      expect(b.genislik, a.genislik);
      expect(b.yukseklik, a.yukseklik);
      expect(b.capa, a.capa, reason: 'geç yüklenen seçili görsel pini kaydırmamalı');
    });

    test('çapa alttaki noktadır: yatayda orta, dikeyde kapsülün altı', () {
      final k = o.kapsul();
      expect(k.capa.x, 0.5);
      expect(k.capa.y * k.yukseklik, greaterThan(DurakKapsulu.kapsulBoyu));
    });

    test('kod başındaki # atılır; rota kipinde sıra + #kod yazar', () {
      expect(o.kapsul(kod: '#1043').kod, '1043');
      final rota = o.kapsul(sira: 2);
      expect(rota.sira, 2);
      expect(rota.genislik, greaterThan(o.kapsul(kod: '').genislik));
    });

    test('kodsuz kapsül yuvarlaktan dar olmaz', () {
      expect(o.kapsul(kod: '').kapsulGenisligi, greaterThanOrEqualTo(DurakKapsulu.kapsulBoyu));
    });
  });

  // 2026-09-29: "müşteri adını güncelledin fakat kuryeyi yapmamışsın" — kurye de aynı çipte.
  group('kurye çipi', () {
    test('kurye adı pinin sağında çipte, çapa pinin merkezi', () {
      final k = o.kurye(ad: 'Ali Kurye');
      expect(k.cipVar, isTrue);
      expect(k.capa.x * k.genislik, closeTo(k.pinKutusu / 2, 0.001));
    });

    test('bayat konumda süre çipin İÇİNDE, çip süre kadar uzar', () {
      final taze = o.kurye(ad: 'Veli');
      final bayat = o.kurye(ad: 'Veli', taze: false, ek: '12 dk önce');
      expect(bayat.sonuk, isTrue);
      expect(bayat.genislik, greaterThan(taze.genislik));
    });

    test('grup rengi yalnız pini boyar', () {
      final k = o.kurye(renk: const Color(0xFF0EA5E9));
      expect(k.renkler.vurgu, const Color(0xFF0EA5E9));
      expect(k.renkler.yuzey, _CipOrtami.renkler.yuzey);
    });
  });

  group('görsel', () {
    test('görsel ölçüsü yoğunlukla çarpılır', () async {
      final p = o.kapsul(dpr: 2.5);
      final resim = await p.ciz();
      expect(resim.width, (p.genislik * 2.5).ceil());
      expect(resim.height, (p.yukseklik * 2.5).ceil());
    });

    test('kapsülün gövdesi dolu, köşesi saydam', () async {
      final p = o.kapsul(dpr: 1);
      final resim = await p.ciz();
      final veri = (await resim.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      int alfa(double x, double y) =>
          veri.getUint8(((y.round() * resim.width) + x.round()) * 4 + 3);

      expect(alfa(p.genislik / 2, 7 + DurakKapsulu.kapsulBoyu / 2), greaterThan(200),
          reason: 'kapsülün ortası çizilmeli');
      expect(alfa(1, 1), 0, reason: 'görselin köşesi saydam kalmalı');
    });

    // Gözle inceleme (ekranı golden PNG ile gözle incele): SIPARIO_PNG ortam değişkeni
    // verilirse pin çeşitleri o klasöre yazılır. CI'da koşmaz.
    test('PNG dökümü (isteğe bağlı)', () async {
      final klasor = Platform.environment['SIPARIO_PNG'];
      if (klasor == null) return;
      final ornekler = <String, Future<ui.Image> Function()>{
        'kapsul': o.kapsul().ciz,
        'kapsul_secili': o.kapsul(secili: true).ciz,
        'kapsul_rota': o.kapsul(sira: 3).ciz,
        'kurye': o.kurye(ad: 'Ali Kurye', renk: const Color(0xFF0EA5E9)).ciz,
        'kurye_bayat': o.kurye(ad: 'Veli', taze: false, ek: '12 dk önce').ciz,
      };
      for (final e in ornekler.entries) {
        final resim = await e.value();
        final png = await resim.toByteData(format: ui.ImageByteFormat.png);
        File('$klasor/pin_${e.key}.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  });
}
