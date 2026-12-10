// YÜK HACMİ — hız denetiminin fikstürleri (kural, 2026-12-10; CLAUDE.md "Hız ve veritabanı").
//
// Neden var: testlerin hemen hepsi 3-5 satırlık veritabanında koşar ve o hacimde HER sorgu
// hızlıdır. Telefonda 10 bin müşterili bayide Müşteriler sekmesi 6,8 sn'de açılıyordu; hiçbir
// test görmedi, çünkü birleştirme kolonlarında dizin eksikliği küçük tabloda görünmez.
//
// İki sınıf: [YukHacmi] veritabanını sahadaki büyük bayi hacminde doldurur, [SorguDenetcisi]
// koşan her SELECT'i yakalayıp planını (`EXPLAIN QUERY PLAN`) yasak desenlere karşı denetler.

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sipario/data/app_database.dart';

/// Sahadaki büyük bayinin hacmi (Yük Testi Bayi, 2026-12-10 ölçümü).
class YukHacmi {
  YukHacmi._(this.db);

  static const musteri = 10000;
  static const siparis = 2000;
  static const acikSiparis = 500;
  static const defter = 4000;
  static const cagri = 3000;

  /// Örnek kimlikler — tek kayıt alan sorgular bunlarla çağrılır.
  static const ornekMusteri = 'c00005';
  static const ornekSiparis = 'o00001';
  static const kurye = 'kurye-1';

  final AppDatabase db;

  /// Hacmi tek işlemde yazar. SQL içi sayı üreteciyle (özyinelemeli CTE) — 30 bin satır
  /// Dart döngüsüyle dakikalar sürerdi.
  static Future<YukHacmi> kur(AppDatabase db) async {
    const sayac = 'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < ';
    await db.transaction(() async {
      await db.customStatement('$sayac$musteri) '
          'INSERT INTO customers (id, name, name_folded, code, balance_kurus, blacklisted_at, '
          'updated_occurred_at) '
          "SELECT printf('c%05d', i), 'Müşteri ' || i, 'musteri ' || i, i, "
          'CASE WHEN i % 5 = 0 THEN i * 10 ELSE 0 END, '
          "CASE WHEN i % 997 = 0 THEN '2026-12-01T00:00:00.000Z' END, "
          "'2026-12-01T00:00:00.000Z' FROM n");
      await db.customStatement('$sayac$musteri) '
          'INSERT INTO customer_phones (id, customer_id, phone_e164, phone_last10, is_primary, '
          'updated_occurred_at) '
          "SELECT printf('p%05d', i), printf('c%05d', i), printf('+90555%07d', i), "
          "printf('555%07d', i), 1, '2026-12-01T00:00:00.000Z' FROM n");
      await db.customStatement('$sayac$musteri) '
          'INSERT INTO customer_addresses (id, customer_id, address_text, is_primary, lat, lng, '
          'updated_occurred_at) '
          "SELECT printf('a%05d', i), printf('c%05d', i), 'Fener Mah. ' || i || ' Sk.', 1, "
          "CASE WHEN i % 3 = 0 THEN 36.88 END, CASE WHEN i % 3 = 0 THEN 30.70 END, "
          "'2026-12-01T00:00:00.000Z' FROM n");
      // Siparişler son 20 güne yayılır; ilk [acikSiparis] tanesi bugün ve açık.
      await db.customStatement('$sayac$siparis) '
          'INSERT INTO orders (id, customer_id, code, assigned_user_id, delivered_by_user_id, '
          'status, total_kurus, occurred_at) '
          "SELECT printf('o%05d', i), printf('c%05d', (i * 5) % $musteri + 1), i, "
          "CASE WHEN i % 3 = 0 THEN '$kurye' END, "
          "CASE WHEN i > $acikSiparis AND i % 3 = 0 THEN '$kurye' END, "
          "CASE WHEN i <= $acikSiparis THEN 'open' WHEN i % 10 = 0 THEN 'cancelled' "
          "ELSE 'delivered' END, 4500, "
          "strftime('%Y-%m-%dT%H:%M:%fZ', 'now', "
          "CASE WHEN i <= $acikSiparis THEN '-' || (i % 300) || ' minutes' "
          "ELSE '-' || (i % 20) || ' days' END) FROM n");
      await db.customStatement('$sayac${siparis + 200}) '
          'INSERT INTO order_lines (id, order_id, product_name, unit_price_kurus, qty, '
          'line_total_kurus) '
          "SELECT printf('l%05d', i), printf('o%05d', (i - 1) % $siparis + 1), 'Damacana', "
          '4500, 1, 4500 FROM n');
      await db.customStatement('$sayac$defter) '
          'INSERT INTO ledger_entries (id, customer_id, entry_type, amount_kurus, '
          'related_order_id, occurred_at, client_event_id) '
          "SELECT printf('e%05d', i), printf('c%05d', (i * 5) % $musteri + 1), "
          "CASE WHEN i % 2 = 0 THEN 'debit' ELSE 'payment' END, "
          'CASE WHEN i % 2 = 0 THEN 4500 ELSE -4500 END, '
          "CASE WHEN i % 2 = 0 THEN printf('o%05d', (i / 2 - 1) % $siparis + 1) END, "
          "strftime('%Y-%m-%dT%H:%M:%fZ', 'now', '-' || (i % 20) || ' days'), "
          "printf('ce%05d', i) FROM n");
      // Çağrılar: üçte biri cevapsız, aynı numaralar tekrar arar (geri arandı mı sorgusu).
      await db.customStatement('$sayac$cagri) '
          'INSERT INTO call_logs (id, phone_e164, phone_last10, direction, occurred_at, '
          'updated_occurred_at) '
          "SELECT printf('k%05d', i), printf('+90555%07d', i % 900), printf('555%07d', i % 900), "
          "CASE WHEN i % 3 = 0 THEN 'missed' ELSE 'incoming' END, "
          "strftime('%Y-%m-%dT%H:%M:%fZ', 'now', '-' || (i % 600) || ' minutes'), "
          "'2026-12-01T00:00:00.000Z' FROM n");
    });
    return YukHacmi._(db);
  }
}

/// Planın bir satırı (`EXPLAIN QUERY PLAN`: id, parent, detail).
typedef _PlanSatiri = ({int id, int parent, String detay});

/// Koşan her SELECT'i yakalar ve planını denetler.
///
/// YASAK DESENLER (her biri sahada ölçülmüş bir yavaşlığın imzasıdır):
///  1. `AUTOMATIC ... INDEX` — SQLite dizin bulamadığı için sorgu başına GEÇİCİ dizin kuruyor;
///     her okumada büyük tabloyu baştan dizer. Çaresi kalıcı `@TableIndex`.
///  2. Korelasyonlu alt sorgu içinde `SCAN` — dış sorgunun HER satırı için tablonun tamamı
///     taranır (10 bin müşteri × 2 bin sipariş). Müşteriler sekmesinin 5,4 sn'si buydu.
///  3. Birleştirmenin İÇ döngüsünde `SCAN` — aynı çarpım, JOIN biçiminde.
///
/// Dış döngüdeki tek `SCAN` serbesttir: listeyi okumak tabloyu bir kez taramaktır.
class SorguDenetcisi extends QueryInterceptor {
  final Map<String, List<Object?>> _sorgular = {};
  bool _kayit = true;

  /// Denetçiyle sarılı bellek-içi veritabanı.
  AppDatabase veritabani() => AppDatabase(NativeDatabase.memory().interceptWith(this));

  @override
  Future<List<Map<String, Object?>>> runSelect(
      QueryExecutor executor, String statement, List<Object?> args) {
    if (_kayit) _sorgular.putIfAbsent(statement, () => args);
    return super.runSelect(executor, statement, args);
  }

  /// Şimdiye kadar yakalananları unutur (ölçüm/denetim yalnız ilgili akışı kapsasın).
  void sifirla() => _sorgular.clear();

  Iterable<String> get sorgular => _sorgular.keys;

  /// Yakalanan sorguların planlarındaki ihlaller (boş liste = temiz).
  Future<List<String>> ihlaller(AppDatabase db) async {
    _kayit = false;
    try {
      final sonuc = <String>[];
      for (final MapEntry(key: sql, value: args) in _sorgular.entries) {
        if (!sql.trimLeft().toUpperCase().startsWith('SELECT') &&
            !sql.trimLeft().toUpperCase().startsWith('WITH')) {
          continue;
        }
        final satirlar = await db.executor.runSelect('EXPLAIN QUERY PLAN $sql', args);
        final plan = [
          for (final r in satirlar)
            (id: r['id']! as int, parent: r['parent']! as int, detay: r['detail']! as String),
        ];
        for (final hata in _planIhlalleri(plan)) {
          sonuc.add('$hata\n    SORGU: ${sql.length > 400 ? '${sql.substring(0, 400)}…' : sql}');
        }
      }
      return sonuc;
    } finally {
      _kayit = true;
    }
  }

  /// Küçük tablolar (bayi başına birkaç–birkaç yüz satır) taranabilir.
  static const _kucukTablolar = {
    'users', 'tenant_settings', 'sync_meta', 'products', 'day_closings', 'cash_handovers',
    'bildirimler', 'exempt_numbers', 'outbox',
  };

  static Iterable<String> _planIhlalleri(List<_PlanSatiri> plan) sync* {
    final byId = {for (final s in plan) s.id: s};
    bool korelasyonlu(_PlanSatiri s) {
      var p = byId[s.parent];
      while (p != null) {
        if (p.detay.startsWith('CORRELATED')) return true;
        p = byId[p.parent];
      }
      return false;
    }

    bool dongu(_PlanSatiri s) => s.detay.startsWith('SCAN') || s.detay.startsWith('SEARCH');

    for (final s in plan) {
      if (s.detay.contains('AUTOMATIC')) {
        yield 'GEÇİCİ DİZİN (kalıcı dizin eksik): ${s.detay}';
        continue;
      }
      final m = RegExp(r'^SCAN (\w+)').firstMatch(s.detay);
      if (m == null || m.group(1) == 'CONSTANT') continue;
      if (_kucukTablolar.contains(m.group(1))) continue;
      if (korelasyonlu(s)) {
        yield 'KORELASYONLU ALT SORGUDA TARAMA (satır başına tam tarama): ${s.detay}';
        continue;
      }
      final kardesler = plan.where((k) => k.parent == s.parent && dongu(k)).toList();
      if (kardesler.isNotEmpty && kardesler.first.id != s.id) {
        yield 'BİRLEŞTİRMENİN İÇ DÖNGÜSÜNDE TARAMA: ${s.detay}';
      }
    }
  }
}
