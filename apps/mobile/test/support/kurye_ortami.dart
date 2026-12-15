// KURYE ORTAMI — dilim 8 Kuryeler, kurye sayfası ve yetki sayfası testlerinin fikstürü.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/team.dart';
import 'package:sipario/screens/isletme/kurye_detay_ekrani.dart';
import 'package:sipario/screens/isletme/kurye_ozeti.dart';
import 'package:sipario/screens/isletme/kurye_yetkileri_ekrani.dart';
import 'package:sipario/screens/isletme/kuryeler_ekrani.dart';

import 'ekran_yardimcilari.dart' show kuryeEkle;
import 'kasa_ortami.dart';
import 'yetki_yardimcilari.dart';

/// Kasa ortamının üstüne kuryeye ATANMIŞ açık sipariş, son görülme sahtesi ve ekranlar.
class KuryeOrtami extends KasaOrtami {
  /// Pasif ya da telefonlu kurye.
  Future<void> kuryeYaz(String id, String ad, {String durum = 'active', String? telefon}) =>
      kuryeEkle(db, id: id, ad: ad, durum: durum, telefon: telefon);

  /// Kuryenin elindeki açık sipariş.
  Future<String> elinde(String kuryeId, {int birimKurus = 4500}) async {
    final oid = await acik(birimKurus: birimKurus);
    await OrderRepository(db).assign(oid, kuryeId);
    return oid;
  }

  /// Bayi varsayılan satırı (yetki sayfası için).
  Future<void> ayarSatiri() => db
      .into(db.tenantSettings)
      .insertOnConflictUpdate(const TenantSettingsCompanion(id: Value(1)));

  Future<TenantSetting?> ayar() =>
      (db.select(db.tenantSettings)..where((t) => t.id.equals(1))).getSingleOrNull();

  /// "Son görülme" dikişini sahteler; [kayitlar] kullanıcı kimliğinden damgaya.
  void sonGorulme(Map<String, String> kayitlar, void Function(void Function()) geriAl) {
    final eski = kuryeSonGorulmeleri;
    kuryeSonGorulmeleri = (_) async => kayitlar;
    geriAl(() => kuryeSonGorulmeleri = eski);
  }

  Widget liste({RolYetkileri? yetki, String rol = 'patron'}) =>
      KuryelerEkrani(db: db, rol: rol, yetki: yetki ?? tamYetki, kullaniciId: 'p1');

  Widget sayfa(String kuryeId, {RolYetkileri? yetki, String rol = 'patron'}) => KuryeDetayEkrani(
        db: db,
        kuryeId: kuryeId,
        rol: rol,
        yetki: yetki ?? tamYetki,
        kullaniciId: 'p1',
      );

  Widget varsayilanYetkiler() => KuryeYetkileriEkrani(db: db, rol: 'patron');
}
