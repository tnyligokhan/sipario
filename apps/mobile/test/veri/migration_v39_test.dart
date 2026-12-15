import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/repo/tenant_settings_repository.dart';

import '../support/migration_yardimcilari.dart';

/// v38→v39 — TEK KİŞİLİK İŞLETME + ÇALIŞMA GÜNLERİ (`tenant_settings.solo_business`,
/// `working_days`, 2026-12-15, dilim 8).
///
/// BEDELİ: ayar yazımı ve kabuk iki kolonu da okur; eksik kalırsa işletme bilgisini kaydetmek
/// "no such column" ile düşerdi. Eski bayi kapalı ve "her gün açık" sayılır.
void main() {
  test('v38→v39: eski bayi kapalı kalır, IBAN korunur, yeni ayarlar yazılır', () async {
    final db = await eskiCihaziYukselt(
      etiket: 'v38v39',
      surum: 38,
      veriYaz: (v39) => TenantSettingsRepository(v39)
          .save(businessName: const Value('Yıldız Su'), iban: const Value('TR000000')),
      geriSar: [
        'ALTER TABLE tenant_settings DROP COLUMN solo_business',
        'ALTER TABLE tenant_settings DROP COLUMN working_days',
      ],
    );

    final eski = await db.select(db.tenantSettings).getSingle();
    expect(eski.businessName, 'Yıldız Su');
    expect(eski.soloBusiness, isFalse, reason: 'eski bayi kurye adımlarını kaybetmemeli');
    expect(eski.workingDays, isNull);
    expect(calismaGunleriCoz(eski.workingDays), List.filled(7, true));

    final repo = TenantSettingsRepository(db);
    await repo.tekKisilikKaydet(true);
    await repo.calismaGunleriKaydet([true, true, true, true, true, true, false]);
    final yeni = await db.select(db.tenantSettings).getSingle();
    expect(yeni.soloBusiness, isTrue);
    expect(yeni.workingDays, '1111110');
    expect(yeni.iban, 'TR000000', reason: 'kısmi kayıt IBAN\'ı silmemeli');

    await semaTamOlmali(db);
  });

  test('biçimsiz gün dizisi her gün açık okunur', () {
    expect(calismaGunleriCoz('12x'), List.filled(7, true));
    expect(calismaGunleriCoz('0000000'), List.filled(7, false));
  });
}
