// TESLİM PENCERESİNİN DURUMU VE HESABI (`delivery_sheet.dart`).
//
// Gövde ve kaydırma şeridi aynı nesneyi dinler. Defter kuralları `delivery_rules.dart`ta; bu sınıf
// yalnız ekrandaki seçimi tutar ve onaylanabilir [TeslimSonucu]nu kurar.

import 'package:flutter/material.dart';

import '../../theme/components/bicim.dart';
import '../../data/money.dart';
import 'delivery_rules.dart';
import 'delivery_sheet.dart' show TeslimSonucu;
import 'order_queries.dart';

/// Pencerenin durumu ve hesabı — gövde ve kaydırma aynı nesneyi dinler.
class TeslimFormu extends ChangeNotifier {
  TeslimFormu({
    required this.toplamKurus,
    required this.musteriVar,
    required this.oncekiBakiyeKurus,
    required this.iskontoYetkisi,
  });

  final int toplamKurus;
  final bool musteriVar;
  final int oncekiBakiyeKurus;
  final bool iskontoYetkisi;

  final TextEditingController tutar = TextEditingController();
  String? odeme;
  bool farkliTutar = false;
  bool iskonto = false;

  @override
  void dispose() {
    tutar.dispose();
    super.dispose();
  }

  void odemeSec(String tip) {
    odeme = tip;
    iskonto = false;
    if (tip == 'veresiye') farkliTutar = false;
    notifyListeners();
  }

  void farkliTutarAc() {
    farkliTutar = true;
    tutar.text = _girdi(toplamKurus);
    notifyListeners();
  }

  void tutarYaz(int kurus) {
    tutar.text = _girdi(kurus);
    iskonto = false;
    notifyListeners();
  }

  void tutarDegisti() {
    iskonto = false;
    notifyListeners();
  }

  void iskontoDegistir(bool acik) {
    iskonto = acik;
    notifyListeners();
  }

  /// "900" ya da "900,50".
  static String _girdi(int kurus) =>
      kurus % 100 == 0 ? '${kurus ~/ 100}' : teslimTutarGirdisi(kurus);

  /// Alınan tutar; okunamıyorsa null.
  int? get alinan {
    if (odeme == 'veresiye') return 0;
    if (!farkliTutar) return toplamKurus;
    return parseKurus(tutar.text);
  }

  int get fark => (alinan ?? toplamKurus) - toplamKurus;

  bool get iskontoSorulur =>
      iskontoYetkisi &&
      musteriVar &&
      odeme != null &&
      odeme != 'veresiye' &&
      teslimIskontoSorulur(tahsilKurus: alinan, toplamKurus: toplamKurus);

  String? get hata => odeme == null
      ? null
      : teslimTahsilatHatasi(tahsilKurus: alinan, toplamKurus: toplamKurus, musteriVar: musteriVar);

  /// Onaylanabilir sonuç; ödeme seçilmemiş ya da tutar hatalıysa null.
  TeslimSonucu? get sonuc {
    final a = alinan;
    if (odeme == null || a == null || hata != null) return null;
    return TeslimSonucu(
      odemeTipi: teslimOdemeTipi(odeme!, a),
      tahsilKurus: a,
      iskontoKurus: iskontoSorulur
          ? teslimIskontoKurus(toplamKurus: toplamKurus, tahsilKurus: a, borcYazma: iskonto)
          : 0,
    );
  }

  /// Teslimden sonra müşterinin borcu.
  int get yeniBakiye {
    if (odeme == 'veresiye') return oncekiBakiyeKurus + toplamKurus;
    final f = fark;
    if (f < 0 && iskonto && iskontoSorulur) return oncekiBakiyeKurus;
    return oncekiBakiyeKurus - f;
  }

  String get onayEtiketi {
    final a = alinan;
    if (odeme == null || a == null) return 'Teslim et';
    if (odeme == 'veresiye') return '${sipPara(toplamKurus)} veresiye yaz';
    final f = fark;
    if (f < 0) {
      return '${sipPara(a)} al, ${sipPara(-f)} ${iskonto && iskontoSorulur ? 'iskonto' : 'borca yaz'}';
    }
    if (f > 0) return '${sipPara(a)} al, ${sipPara(f)} borçtan düş';
    return '${sipPara(toplamKurus)} ${odemeTipiEtiketi(odeme!).toLowerCase()} ile teslim et';
  }
}
