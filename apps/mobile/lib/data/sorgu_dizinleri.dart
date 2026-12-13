import 'package:drift/drift.dart';

/// Sorgu dizinlerinin kurulumu ve planlayıcı istatistikleri (2026-12-10).
///
/// **Neden göç merdiveninde değil:** dizin veri taşımaz, kaybı veri kaybı değil yavaşlıktır;
/// ama yokluğu sahada ölçüldü — 10 bin müşterili bayide Müşteriler sekmesi 6,8 sn'de açılıyordu,
/// çünkü `orders.customer_id`, `customer_addresses.customer_id` gibi birleştirme kolonlarında
/// dizin yoktu ve her müşteri için tablo baştan sona taranıyordu. Göç adımına bağlanırsa
/// "kendini onarma" kapısının hangi tarafında kaldığına göre bazı cihazlarda hiç koşmaz.
/// Burada her açılışta `IF NOT EXISTS` ile kurulur: var olan dizin için maliyet sıfırdır,
/// eksik olan (eski cihaz, yarım göç, elle silinmiş) kendiliğinden tamamlanır.
///
/// **Tek kaynak tablo sınıflarındaki `@TableIndex`tir.** Yeni dizin eklemek = ilgili tabloya
/// `@TableIndex` yazıp `build_runner` koşmak; bu dosyaya dokunmak gerekmez. Taze kurulumda
/// drift `createAll` zaten kurar, burası yükseltme yolunu kapatır.
///
/// `test/veri/sorgu_plani_test.dart` ekranların ana sorgularını yük hacminde çalıştırıp planı
/// denetler: dizinsiz tarama ya da geçici "AUTOMATIC" dizin görürse kırmızı verir.
Future<void> sorguDizinleriniKur(GeneratedDatabase db) async {
  for (final dizin in db.allSchemaEntities.whereType<Index>()) {
    final sql = dizin.createStatementsByDialect.values.first;
    await db.customStatement(
        sql.replaceFirst(RegExp('^CREATE INDEX ', caseSensitive: false), 'CREATE INDEX IF NOT EXISTS '));
  }
  // Planlayıcı istatistikleri: dizin varken bile SQLite hangi dizinin seçici olduğunu
  // istatistiksiz tahmin eder. `optimize` yalnız gereken tabloları, sınırlı satır örnekleyerek
  // analiz eder (SQLite önerisi: uzun ömürlü bağlantıda açılışta 0x10002).
  await db.customStatement('PRAGMA analysis_limit=400');
  await db.customStatement('PRAGMA optimize=0x10002');
}
