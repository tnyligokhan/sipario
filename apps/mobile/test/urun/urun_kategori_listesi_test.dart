// ÜRÜN KATEGORİLERİ LİSTESİ (2026-12-17): bayi kendi kategorisini ekler; kimlik sunucu biçimindedir
// (`^[a-z_]{1,20}$`), silinen kategorinin ürünü "Diğer"e düşer, kayıttaki kimlik kaybolmaz.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/data/urun_kategorileri.dart';
import 'package:sipario/repo/tenant_settings_repository.dart';
import 'package:sipario/screens/products/urun_karti.dart';

/// Bellek içi bayi + kategori listesini kaydedip okuyan fikstür.
class KategoriOrtami {
  KategoriOrtami() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;

  TenantSettingsRepository get _repo => TenantSettingsRepository(db);

  Future<UrunKategorileri> oku() => _repo.watchUrunKategorileri().first;

  Future<void> kaydet(UrunKategorileri k) => _repo.urunKategorileriKaydet(k);

  Future<void> kapat() => db.close();
}

final _bicim = RegExp(r'^[a-z_]{1,20}$');

void main() {
  group('kimlik üretimi', () {
    test('Türkçe ad sunucu biçimine çevrilir', () {
      expect(UrunKategorileri.kimlikUret('Şarküteri', {}), 'sarkuteri');
      expect(UrunKategorileri.kimlikUret('Kuru Gıda 2', {}), 'kuru_gida');
      expect(UrunKategorileri.kimlikUret('123', {}), 'kategori');
    });

    test('çakışan ve uzun adlar biçimde kalır', () {
      final k = UrunKategorileri.kimlikUret('Su', {'su'});
      expect(k, isNot('su'));
      expect(k, matches(_bicim));
      final uzun = UrunKategorileri.kimlikUret('Çok uzun bir kategori adı burada', {});
      expect(uzun, matches(_bicim));
    });
  });

  group('liste', () {
    late KategoriOrtami o;
    setUp(() => o = KategoriOrtami());
    tearDown(() => o.kapat());

    test('düzenlenmemiş bayi yerleşik altı kategoriyi görür', () async {
      expect((await o.oku()).liste, UrunKategorisi.values);
    });

    test('eklenen kategori kaydedilir, outbox yükü listeyi taşır', () async {
      await o.kaydet((await o.oku()).ile('Şarküteri'));
      final liste = await o.oku();
      expect(liste.liste.last.etiket, 'Şarküteri');
      expect(liste.liste.last.kimlik, 'sarkuteri');
      final ayar = (await o.db.select(o.db.outbox).get())
          .where((e) => e.entityType == 'tenant_settings')
          .last;
      expect(ayar.payload, contains('product_categories'));
    });

    test('aynı ad ikinci kez eklenemez, son kategori silinemez', () {
      final tek = UrunKategorileri.varsayilan;
      expect(tek.eklemeHatasi('su'), 'Bu kategori zaten var');
      var k = tek;
      for (final x in UrunKategorisi.values.skip(1)) {
        k = k.haric(x.kimlik);
      }
      expect(k.silinebilir, isFalse);
    });

    test('silinen kategorinin ürünü Diğer bölümüne düşer', () async {
      final liste = (await o.oku()).ile('Şarküteri');
      final urun = Product(
        id: 'p1',
        name: 'Sucuk',
        unitPriceKurus: 1000,
        unit: 'adet',
        isActive: true,
        category: 'sarkuteri',
        updatedOccurredAt: '2026-12-17T10:00:00.000Z',
      );
      expect(UrunSuzgeci([urun], kategoriler: liste).kategoriSayilari.keys.single?.etiket,
          'Şarküteri');
      final silinmis = liste.haric('sarkuteri');
      expect(UrunSuzgeci([urun], kategoriler: silinmis).kategoriSayilari.keys.single, isNull);
    });

    test('bozuk JSON yerleşik listeye düşer', () {
      expect(UrunKategorileri.coz('{bozuk').liste, UrunKategorisi.values);
      expect(UrunKategorileri.coz('[{"id":"su"}]').liste, UrunKategorisi.values);
    });
  });

  test('tenant_settings satırında liste alanı yerinde', () async {
    final o = KategoriOrtami();
    await o.db.into(o.db.tenantSettings).insertOnConflictUpdate(
        const TenantSettingsCompanion(id: Value(1), productCategoriesJson: Value('[{"id":"a","ad":"A"}]')));
    expect((await o.oku()).liste.single.etiket, 'A');
    await o.kapat();
  });
}
