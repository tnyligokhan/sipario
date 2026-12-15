import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/repo/tenant_settings_repository.dart';

import '../support/migration_yardimcilari.dart';

/// v39→v40 — DÜKKÂN KONUMU (`tenant_settings.shop_lat`, `shop_lng`, 2026-12-16).
///
/// BEDELİ: ayar yazımı iki kolonu da okur; eksik kalırsa işletme bilgisini kaydetmek
/// "no such column" ile düşerdi. Eski bayinin dükkân konumu yoktur.
void main() {
  test('v39→v40: eski bayinin konumu yok, IBAN korunur, konum yazılır ve silinir', () async {
    final db = await eskiCihaziYukselt(
      etiket: 'v39v40',
      surum: 39,
      veriYaz: (v40) => TenantSettingsRepository(v40)
          .save(businessName: const Value('Yıldız Su'), iban: const Value('TR000000')),
      geriSar: [
        'ALTER TABLE tenant_settings DROP COLUMN shop_lat',
        'ALTER TABLE tenant_settings DROP COLUMN shop_lng',
      ],
    );

    final eski = await db.select(db.tenantSettings).getSingle();
    expect(eski.businessName, 'Yıldız Su');
    expect(dukkanKonumuCoz(eski), isNull);

    final repo = TenantSettingsRepository(db);
    await repo.dukkanKonumuKaydet((lat: 36.8841, lng: 30.7056));
    final yeni = await db.select(db.tenantSettings).getSingle();
    expect(dukkanKonumuCoz(yeni), (lat: 36.8841, lng: 30.7056));
    expect(yeni.iban, 'TR000000', reason: 'kısmi kayıt IBAN\'ı silmemeli');

    await repo.save(businessName: const Value('Yeni Ad'));
    expect(dukkanKonumuCoz(await db.select(db.tenantSettings).getSingle()), isNotNull,
        reason: 'başka bir ayar yazımı dükkân konumunu silmemeli');

    await repo.dukkanKonumuKaydet(null);
    expect(dukkanKonumuCoz(await db.select(db.tenantSettings).getSingle()), isNull);

    await semaTamOlmali(db);
  });

  test('yarım konum yok sayılır', () {
    expect(dukkanKonumuCoz(null), isNull);
  });
}
