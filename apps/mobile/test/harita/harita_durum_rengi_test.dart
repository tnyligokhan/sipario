// HARİTA PİN RENGİ DURUMDAN GELİR — yeni arayüz (2026-12-03, ENVANTER D.24, prototip `MapPage`).
//
// Kilitlenen: durak rengi verilince grup rengi yerine o kullanılır (yol çizgisi kişi renginde
// kalır); açık (tereyağı) pinde numara koyu yazılır.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/orders/harita_ad_cipi.dart';
import 'package:sipario/screens/orders/harita_gruplari.dart';
import 'package:sipario/screens/orders/harita_sorgulari.dart';
import 'package:sipario/screens/orders/order_queries.dart' show AdresBilgi;
import 'package:sipario/screens/orders/siparis_gruplari.dart';

/// İki kişili örnek harita verisi.
class _OrnekHarita {
  static const kurye = Color(0xFF3366FF);
  static const kuryesizRenk = Color(0xFFF7D56E);
  static const kuryedeRenk = Color(0xFF181715);

  static HaritaDuragi durak(String id, {String? atanan}) => HaritaDuragi(
        orderId: id,
        baslik: id,
        adres: const AdresBilgi(metin: 'Lara', lat: 36.88, lng: 30.70),
        tutarKurus: 1000,
        occurredAt: DateTime.now().toUtc().toIso8601String(),
        atananId: atanan,
      );

  final gruplar = [
    SiparisGrubu<HaritaDuragi>(
        kullaniciId: 'p1', ad: 'Siz', kendi: true, ogeler: [durak('a')]),
    SiparisGrubu<HaritaDuragi>(
        kullaniciId: 'k1', ad: 'Mert', kendi: false, ogeler: [durak('b', atanan: 'k1')]),
  ];

  Map<String, Color> get renkler => {for (final g in gruplar) g.anahtar: kurye};
}

void main() {
  test('durak rengi verilince pin DURUM rengini alır, yol kişi renginde kalır', () {
    final o = _OrnekHarita();
    final icerik = grupluIcerik(
      gruplar: o.gruplar,
      renkler: o.renkler,
      durakRengi: (d) =>
          d.atananId == null ? _OrnekHarita.kuryesizRenk : _OrnekHarita.kuryedeRenk,
    );
    final renk = {for (final d in icerik.duraklar) d.id: d.renk};
    expect(renk['a'], _OrnekHarita.kuryesizRenk);
    expect(renk['b'], _OrnekHarita.kuryedeRenk);
    expect(icerik.rotalar.every((r) => r.renk == _OrnekHarita.kurye), isTrue,
        reason: 'kişi başına yol çizgisi kişi renginde kalır (D.24)');
  });

  test('durak rengi verilmezse eski kural (grup rengi) sürer', () {
    final o = _OrnekHarita();
    final icerik = grupluIcerik(gruplar: o.gruplar, renkler: o.renkler);
    expect(icerik.duraklar.firstWhere((d) => d.id == 'b').renk, _OrnekHarita.kurye);
  });

  test('tereyağı pinde numara koyu, siyah pinde beyaz yazılır', () {
    const temel = DurakCipRenkleri(
      vurgu: Color(0xFF181715),
      vurguUstu: Colors.white,
      yuzey: Colors.white,
      metin: Color(0xFF181715),
      cizgi: Color(0xFFEAE6E0),
    );
    expect(temel.pinRengiyle(_OrnekHarita.kuryesizRenk).vurguUstu, const Color(0xFF181715));
    expect(temel.pinRengiyle(_OrnekHarita.kuryedeRenk).vurguUstu, Colors.white);
  });
}
