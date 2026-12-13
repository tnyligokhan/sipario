// SİPARİŞLER EKRANININ YARDIMCI VERİSİ — kartın ihtiyaç duyduğu ama sipariş satırında olmayan her
// şey: kalemler, adres, telefon, kod tercihi, ekip adları, kapanış saatleri, gönderilmemiş işareti.
//
// NEDEN TEK NESNE: eski ekran bunları yedi iç içe StreamBuilder ile birleştiriyordu. Bu sınıf
// akışlara BİR KEZ abone olur, son değerleri tutar ve değişince dinleyicilerine haber verir;
// ekran tek bir `ListenableBuilder` ile çizer. Akışlar build içinde kurulmadığı için her
// setState'te abonelik kopup liste bir kare boşalmaz (bu depoda iki kez ödenmiş ders).

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/ad_anahtari.dart';
import '../../data/app_database.dart';
import '../../repo/team.dart';
import 'order_queries.dart';
import 'siparis_karti.dart';
import 'siparis_liste_sorgulari.dart';

class SiparisListeKaynagi extends ChangeNotifier {
  SiparisListeKaynagi(AppDatabase db) {
    _dinle(watchOrderLinesByOrder(db), (v) => _satirlar = v);
    _dinle(watchBirincilAdresler(db), (v) => _adresler = v);
    _dinle(watchBirincilTelefonlar(db), (v) => _telefonlar = v);
    _dinle(watchSiparisKoduTercihi(db), (v) => _kodTercihi = v);
    _dinle(watchTeam(db), (v) => _ekip = v);
    _dinle(watchKapanisZamanlari(db), (v) => _kapanis = v);
    _dinle(watchGonderilmemisSiparisler(db), (v) => _gonderilmemis = v);
  }

  final List<StreamSubscription<Object?>> _abonelikler = [];

  Map<String, List<OrderLine>> _satirlar = const {};
  Map<String, AdresBilgi> _adresler = const {};
  Map<String, String> _telefonlar = const {};
  String _kodTercihi = 'musteri';
  List<User> _ekip = const [];
  Map<String, String> _kapanis = const {};
  Set<String> _gonderilmemis = const {};

  void _dinle<T>(Stream<T> akis, void Function(T) yaz) {
    _abonelikler.add(
      akis.listen((v) {
        yaz(v);
        notifyListeners();
      }),
    );
  }

  @override
  void dispose() {
    for (final a in _abonelikler) {
      a.cancel();
    }
    super.dispose();
  }

  /// Bütün kullanıcılar (ad bulmak için).
  List<User> get ekip => _ekip;

  /// Grup olarak görünen aktif kuryeler.
  List<User> get aktifKuryeler => [
    for (final u in _ekip)
      if (u.role == 'kurye' && u.status == 'active') u,
  ];

  /// "2 × Damacana, 1 × Tüp".
  String kalemler(OrderListItem o) {
    final satirlar = _satirlar[o.order.id] ?? const <OrderLine>[];
    return satirlar
        .map((l) => serbestMi(l) ? l.productName : '${l.qty} × ${l.productName}')
        .join(', ');
  }

  String? kod(OrderListItem o) =>
      satirKodu(tercih: _kodTercihi, musteriCode: o.customerCode, siparisCode: o.order.code);

  String? adres(OrderListItem o) {
    final id = o.order.customerId;
    if (id == null) return null;
    final a = _adresler[id]?.tamMetin;
    return (a == null || a.isEmpty) ? null : a;
  }

  /// Elle sıralama satırının alt metni: semt (yoksa adres) · kalemler.
  String siraAltSatiri(OrderListItem o) {
    final id = o.order.customerId;
    final a = id == null ? null : _adresler[id];
    final yer = (a?.bolge?.isNotEmpty ?? false) ? a!.bolge! : (a?.metin ?? '');
    return [yer, kalemler(o)].where((p) => p.isNotEmpty).join(' · ');
  }

  /// Kişinin kısa adı ("Mert Aydın" → "Mert").
  String? kisaAd(String? kullaniciId) {
    if (kullaniciId == null) return null;
    for (final u in _ekip) {
      if (u.id == kullaniciId) return u.name.trim().split(RegExp(r'\s+')).first;
    }
    return null;
  }

  /// Arama: müşteri adı, telefon (rakamlar) ya da sipariş/müşteri numarası.
  bool eslesir(OrderListItem o, String sorgu) {
    final q = sorgu.trim();
    if (q.isEmpty) return true;
    final ad = o.customerName;
    if (ad != null && adAnahtari(ad).contains(adAnahtari(q))) return true;
    final numara = q.replaceAll('#', '');
    if (numara.isNotEmpty &&
        ('${o.order.code ?? ''}'.contains(numara) ||
            (o.customerCode != null && '${o.customerCode}' == numara))) {
      return true;
    }
    final rakam = q.replaceAll(RegExp(r'\D'), '');
    final tel = o.order.customerId == null ? null : _telefonlar[o.order.customerId];
    return rakam.length >= 3 && tel != null && tel.replaceAll(RegExp(r'\D'), '').contains(rakam);
  }

  SiparisKartVerisi kart(OrderListItem o, {bool kuryeGoster = false}) => SiparisKartVerisi(
    item: o,
    kalemler: kalemler(o),
    kod: kod(o),
    adres: adres(o),
    kuryeAd: kuryeGoster ? kisaAd(o.order.assignedUserId) : null,
    kapanisZamani: _kapanis[o.order.id],
    gonderilmedi: _gonderilmemis.contains(o.order.id),
  );
}
