// KURYE KABUĞU ORTAMI — dilim 9 Teslimatlar, Kasam ve kurye menüsü testlerinin fikstürü.
//
// Kasa ortamının üstüne: oturumdaki kurye, kuryeye atanmış adresli teslimatlar, iptal isteği ve
// ekranların kurulumu. Ekranların geri çağrımları burada sayılır (harita, Kasam, menü, gider).
//
// ⚠️ `sort_index` AÇIKÇA VERİLİR: aynı milisaniyede üretilen uuid7 kimliklerinin sırası
// yazı-turadır; teslim sırasını sınayan test, sırayı kendisi yazmalı.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/kurye/kurye_ana_ekrani.dart';
import 'package:sipario/screens/kurye/kurye_kasasi.dart';
import 'package:sipario/screens/kurye/kurye_verisi.dart';

import 'harita_ortami.dart' show siparisEkle;
import 'kasa_ortami.dart';

class KuryeKabuguOrtami extends KasaOrtami {
  /// Oturumdaki kurye.
  static const String kuryeId = 'k1';

  int haritaSayisi = 0;
  int kasamSayisi = 0;
  int menuSayisi = 0;
  int giderSayisi = 0;

  OrderRepository get _siparis => OrderRepository(db);

  /// Kurye kullanıcısını ve oturumunu yazar.
  Future<void> kur() async {
    await kurye(kuryeId, 'Mert Aydın');
    await (db.update(db.syncMeta)..where((t) => t.id.equals(1))).write(const SyncMetaCompanion(
      userId: Value(kuryeId),
      userRole: Value('kurye'),
      userName: Value('Mert Aydın'),
      tenantName: Value('Demir Su'),
    ));
  }

  /// Kuryeye atanmış açık teslimat; [sira] teslim sırasıdır.
  Future<String> teslimat(
    String ad, {
    int? sira,
    String? not,
    String? telefon,
    int tutarKurus = 4500,
    String atanan = kuryeId,
  }) async {
    final oid = await siparisEkle(
      db,
      ad: ad,
      sira: sira,
      not: not,
      telefon: telefon,
      tutarKurus: tutarKurus,
    );
    await _siparis.assign(oid, atanan);
    return oid;
  }

  /// Kuryenin teslimatı için iptal isteği.
  Future<void> iptalIste(String orderId) =>
      _siparis.iptalTalepEt(orderId, gerekce: 'Müşteri evde yok');

  /// Kuryenin şu anki teslim sırası (müşteri adlarıyla).
  Future<List<String>> sira() async =>
      [for (final t in await kuryeTeslimatlari(db, kuryeId)) t.musteriAd];

  Widget anaEkran({bool writable = true}) => KuryeAnaEkrani(
        db: db,
        kuryeId: kuryeId,
        ad: 'Mert Aydın',
        basHarf: 'MA',
        writable: writable,
        onMenu: () => menuSayisi++,
        onHarita: () => haritaSayisi++,
        onKasam: () => kasamSayisi++,
      );

  Widget kasam({bool giderYetkisi = false}) => KuryeKasasiEkrani(
        db: db,
        kuryeId: kuryeId,
        basHarf: 'MA',
        onMenu: () => menuSayisi++,
        onGiderEkle: giderYetkisi ? () => giderSayisi++ : null,
      );
}
