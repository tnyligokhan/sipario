// Dükkân konumu testlerinin fikstürü: bellek içi cihaz, sahte harita tuvali, sahte adres
// araması ve işletme bilgileri ekranının kurulumu.

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/tenant_settings_repository.dart';
import 'package:sipario/screens/customers/customer_location_picker.dart';
import 'package:sipario/screens/isletme/isletme_profili_ekrani.dart';

import 'sahte_harita_tuvali.dart';

class DukkanKonumuOrtami {
  DukkanKonumuOrtami() : db = AppDatabase(NativeDatabase.memory()) {
    harita = SahteHaritaTuvali.kur();
    final eski = adresAdaylariGetir;
    adresAdaylariGetir = (db, metin) async {
      aramalar.add(metin);
      return adaylar;
    };
    addTearDown(() => adresAdaylariGetir = eski);
  }

  final AppDatabase db;
  late final SahteHaritaTuvali harita;

  /// Sahte aramanın döndüreceği adaylar ve ona yazılan metinler.
  List<AdresAdayi> adaylar = const [];
  final List<String> aramalar = [];

  TenantSettingsRepository get repo => TenantSettingsRepository(db);

  Widget sayfa({bool writable = true}) => IsletmeProfiliEkrani(db: db, writable: writable);

  /// Kayıtlı dükkân konumu (yoksa null).
  Future<({double lat, double lng})?> konum() async => dukkanKonumuCoz(await repo.get());
}
