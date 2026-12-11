library;

import 'app_database.dart';

/// GÜN SINIRININ TEK TANIMI (inceleme bulgusu #9, 2026-08-06).
///
/// Kural SABİT +03:00'tür (Türkiye, 2016'dan beri DST yok): `occurred_at` (UTC ISO) +3 saat
/// kaydırılıp yerel takvim günü çıkarılır. Sabit offset DST karmaşasını kökten kapatır.
///
/// NEDEN TEK DOSYA: bu kural bir zamanlar DÖRT yerde kopyalanmıştı (`DayEndRepository`,
/// `CashHandoverRepository`, `DayClosingRepository`, `gun_sonu_ozet`). Kopyalardan birini
/// güncellemeyi unutmak, iki ekranın farklı gün konuşması demekti — ve hiçbir test bunu
/// yakalamazdı, çünkü her kopya kendi içinde tutarlı kalırdı.
///
/// TOPLANMA BİTTİ (2026-08-06 vardiya sonu). Üçüncü inceleme `+3`ün ekran katmanında ELLE yazılı
/// üç kopyası olduğunu bulmuştu (`gun_kapatma_sheet._trAn()`, `gun_sonu_kartlari.araTahsilatSaati`,
/// `ana_ozet._trOffset`); üçü de temizlendi. `lib/` içinde `Duration(hours: 3)` artık YALNIZ
/// aşağıdaki [kTrOffset] tanımında geçiyor — kalan çağrı yerleri o sabiti OKUYOR.
///
/// Kalan tek nüans: saat biçimlendiren üç yer kaydırmayı hâlâ satır içinde yazıyor
/// (`t.toUtc().add(kTrOffset)` — `ana_ozet.dart`, `gun_kapatma_sheet.dart`,
/// `gun_sonu_kartlari.dart`). Bu bir KOPYA DEĞİL: hepsi bu dosyadaki tek sabitten besleniyor,
/// yani kural değişirse tek satır düzenlenir. Gün sınırı KARARI zaten yalnız burada verilir.
///
/// TESTLERDEKİ `+3` KASITLI OLARAK BAĞIMSIZDIR (`ara_tahsilat_test`, `courier_test`,
/// `kapanis_*_test` kurgu yardımcıları): fikstür üretimini [kTrOffset]e bağlasaydık sabit
/// yanlışa dönse bile testler onunla birlikte kayar ve hatayı GÖREMEZDİ. Bu satırları "kalan
/// kopya" sanıp toplama.

const Duration kTrOffset = Duration(hours: 3);

/// Bir ANIN düştüğü TR takvim günü (saat sıfırlanmış, yerel DateTime olarak).
DateTime trGunu(DateTime an) {
  final tr = an.toUtc().add(kTrOffset);
  return DateTime(tr.year, tr.month, tr.day);
}

/// Bu AN verilen TR takvim gününe mi düşüyor?
bool ayniTrGunAn(DateTime an, DateTime gun) {
  final tr = an.toUtc().add(kTrOffset);
  return tr.year == gun.year && tr.month == gun.month && tr.day == gun.day;
}

/// Bu UTC ISO damgası verilen TR takvim gününe mi düşüyor? Okunamayan damga HİÇBİR güne düşmez.
bool ayniTrGunIso(String iso, DateTime gun) {
  final t = DateTime.tryParse(iso);
  return t != null && ayniTrGunAn(t, gun);
}

/// TR gününün başlangıcının GERÇEK UTC karşılığı (occurred_at ile karşılaştırılabilir).
DateTime trGunBasiUtc(DateTime gun) =>
    DateTime.utc(gun.year, gun.month, gun.day).subtract(kTrOffset);

/// TR takvim gününün METİN ANAHTARI ("2026-08-06"). Deterministik kimlik çekirdeklerinde kullanılır
/// (`kapanisOlayId`), bu yüzden BİÇİMİ SÖZLEŞMEDİR: değişirse iki cihaz aynı kapanış için farklı
/// id üretir ve idempotensi sessizce ölür.
///
/// [trGun] ZATEN bir TR takvim günü olmalı ([trGunu] / [bugunTrDuzeltilmis] çıktısı). Buraya ham
/// bir AN verilirse gün kaymış olabilir — dönüşümü burada tekrarlamıyoruz, çünkü çağıranların
/// hepsinin elinde gün zaten var ve ikinci bir kaydırma sessizce bir gün ileri/geri atardı.
String trGunAnahtari(DateTime trGun) => '${trGun.year.toString().padLeft(4, '0')}-'
    '${trGun.month.toString().padLeft(2, '0')}-'
    '${trGun.day.toString().padLeft(2, '0')}';

/// Bugünün TR günü — DÜZELTİLMİŞ SUNUCU SAATİNDEN (inceleme bulgusu #4, 2026-08-06).
///
/// Kayıtlar `correctedNowIso(serverTimeOffsetMs)` ile yazılıyor; gün sınırı da aynı saatten
/// türemek ZORUNDA. Cihaz saati 40 dk ileriyken 23:40'ta ham `DateTime.now()` YARINI hesaplar
/// ama kayıt BUGÜNE düşerdi — ekran ile defter farklı gün konuşurdu. Bu ürün zaten cihaz saatine
/// güvenmiyor (`correctedNowIso` tam olarak bunun için var); gün sınırı o disiplinin dışında
/// kalmıştı.
Future<DateTime> bugunTrDuzeltilmis(AppDatabase db) async {
  final meta = await db.syncState();
  return trGunu(DateTime.now().toUtc().add(Duration(milliseconds: meta.serverTimeOffsetMs)));
}

/// TR gününü KAPSAYAN `occurred_at` metin aralığı — dizinli DARALTMA içindir (HIZ, 2026-12-11).
///
/// Gün hesaplarının çoğu tabloyu baştan sona okuyup günü Dart'ta süzüyordu; 10 bin müşterili
/// bayide Kasa ekranı bu yüzden yüzlerce milisaniye bekliyordu. Bu aralık SQL'de satırları o
/// güne yakın olanlarla sınırlar (`idx_ledger_occurred`, `idx_orders_occurred`). Bir günlük pay
/// damgaların biçim/saat dilimi farkları içindir: KESİN gün ataması yine [ayniTrGunIso] ile
/// yapılır, yani pencere sonucu DEĞİŞTİRMEZ, yalnız okunan satır sayısını küçültür.
({String alt, String ust}) gunPenceresi(DateTime gun) {
  final bas = trGunBasiUtc(gun);
  return (
    alt: bas.subtract(const Duration(days: 1)).toIso8601String(),
    ust: bas.add(const Duration(days: 2)).toIso8601String(),
  );
}
