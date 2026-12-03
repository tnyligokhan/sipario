// HARİTA DURAK KAPSÜLÜ — prototip `MapPage` pini (yeni arayüz dilim 3d, 2026-12-04).
//
// Kapsül: durum renginde (kuryesiz tereyağı, kuryede mürekkep, gecikmede mercan) yuvarlak uçlu
// bir hap; içinde ClipboardList ikonu + sipariş kodu. Rota kipinde (bir kişinin rotasına
// odaklanınca) ikon yerine sıra numarası, kod soluk: "1  #1043". Altında haritadaki noktayı
// gösteren küçük bir nokta; ÇAPA o noktanın merkezidir.
//
// SEÇİLİ HÂL: kapsülün dışında 3 dp beyaz halka (prototipteki `ring-[3px] ring-white`).
// 2026-09-30'da seçili hâl kaldırılmıştı, çünkü seçili görsel BÜYÜK çiziliyor, MapKit onu geç
// yükleyince yanlış çapayla boş bir yere düşüyordu. Burada halkanın yeri seçili olmasa da
// AYRILIR: iki hâlin görseli aynı ölçüde, çapası aynı yerdedir; geç gelen görsel yer değiştirmez.
// Prototipteki büyüme (`scale-110`) bu yüzden taşınmadı.
//
// SAF ÇİZİM: MapKit'e bağlı değildir, `flutter test` içinde gerçek resim olarak üretilip sınanır.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/lucide.dart';
import '../../theme/svg_path.dart';
import '../../theme/tokens.dart' show sipFontBody;

class DurakKapsulu {
  DurakKapsulu({
    required this.dolgu,
    required this.dpr,
    required String kod,
    this.sira,
    this.secili = false,
  }) : kod = kod.trim().replaceFirst(RegExp(r'^#'), '');

  /// Durum rengi. Yazı ve ikon açık zeminde koyu, koyu zeminde beyaz.
  final Color dolgu;
  final double dpr;

  /// Sipariş kodu, başındaki `#` atılmış ("1043"). Boşsa yalnız ikon (ya da sıra) çizilir.
  final String kod;

  /// Rota kipinde sıra numarası (1'den); null = ikon + kod.
  final int? sira;
  final bool secili;

  static const double kapsulBoyu = 36;
  static const double _yatayIc = 12;
  static const double _arali = 6;
  static const double _ikon = 14;

  /// Halka (3) + gölge (4) payı — seçili olmasa da ayrılır.
  static const double _pay = 7;
  static const double _noktaAraligi = 4;
  static const double _noktaYaricapi = 4;
  static const double _noktaHalkasi = 2;

  static const Color _murekkep = Color(0xFF181715);

  Color get _yazi => dolgu.computeLuminance() > 0.5 ? _murekkep : Colors.white;

  TextPainter _metin(String s, double boy, {double saydamlik = 1}) =>
      TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: sipFontBody,
            fontSize: boy,
            fontVariations: const [FontVariation('wght', 800)],
            color: _yazi.withValues(alpha: saydamlik),
            height: 1.1,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

  late final TextPainter? _siraYazisi = sira == null
      ? null
      : _metin('$sira', 14);
  late final TextPainter? _kodYazisi = kod.isEmpty
      ? null
      : _metin(
          sira == null ? kod : '#$kod',
          12.5,
          saydamlik: sira == null ? 1 : 0.6,
        );

  /// Kapsülün iç genişliği (ikon/sıra + kod).
  double get _icerik {
    final bas = _siraYazisi?.width ?? _ikon;
    final kodG = _kodYazisi?.width ?? 0;
    return bas + (kodG > 0 ? _arali + kodG : 0);
  }

  double get kapsulGenisligi => math.max(kapsulBoyu, _icerik + 2 * _yatayIc);
  double get genislik => kapsulGenisligi + 2 * _pay;

  double get _noktaMerkeziY =>
      _pay + kapsulBoyu + _noktaAraligi + _noktaHalkasi + _noktaYaricapi;
  double get yukseklik => _noktaMerkeziY + _noktaYaricapi + _noktaHalkasi + 2;

  /// Görselin haritadaki noktaya oturan yeri (0..1): alttaki noktanın merkezi.
  math.Point<double> get capa => math.Point(0.5, _noktaMerkeziY / yukseklik);

  Future<ui.Image> ciz() {
    final kaydedici = ui.PictureRecorder();
    final c = Canvas(kaydedici)..scale(dpr);
    final kutu = RRect.fromLTRBR(
      _pay,
      _pay,
      _pay + kapsulGenisligi,
      _pay + kapsulBoyu,
      const Radius.circular(kapsulBoyu / 2),
    );
    c.drawRRect(
      kutu.shift(const Offset(0, 2)),
      Paint()
        ..color = const Color(0x38000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
        ..isAntiAlias = true,
    );
    if (secili) {
      c.drawRRect(
        kutu.inflate(3),
        Paint()
          ..color = Colors.white
          ..isAntiAlias = true,
      );
    }
    c.drawRRect(
      kutu,
      Paint()
        ..color = dolgu
        ..isAntiAlias = true,
    );

    var x = _pay + (kapsulGenisligi - _icerik) / 2;
    final ortaY = _pay + kapsulBoyu / 2;
    final siraYazisi = _siraYazisi;
    if (siraYazisi != null) {
      siraYazisi.paint(c, Offset(x, ortaY - siraYazisi.height / 2));
      x += siraYazisi.width;
    } else {
      _ikonCiz(c, Offset(x, ortaY - _ikon / 2));
      x += _ikon;
    }
    final kodYazisi = _kodYazisi;
    if (kodYazisi != null) {
      kodYazisi.paint(c, Offset(x + _arali, ortaY - kodYazisi.height / 2));
    }

    final nokta = Offset(genislik / 2, _noktaMerkeziY);
    c.drawCircle(
      nokta,
      _noktaYaricapi + _noktaHalkasi,
      Paint()
        ..color = Colors.white
        ..isAntiAlias = true,
    );
    c.drawCircle(
      nokta,
      _noktaYaricapi,
      Paint()
        ..color = _murekkep.withValues(alpha: secili ? 1 : 0.5)
        ..isAntiAlias = true,
    );
    return kaydedici.endRecording().toImage(
      (genislik * dpr).ceil(),
      (yukseklik * dpr).ceil(),
    );
  }

  void _ikonCiz(Canvas c, Offset sol) {
    c
      ..save()
      ..translate(sol.dx, sol.dy)
      ..scale(_ikon / 24);
    final firca = Paint()
      ..style = PaintingStyle.stroke
      ..color = _yazi
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    for (final d in SipLucide.clipboardList.split('|')) {
      c.drawPath(svgYoluCoz(d), firca);
    }
    c.restore();
  }
}
