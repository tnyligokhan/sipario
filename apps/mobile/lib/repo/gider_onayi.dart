// GİDER ONAYI — kuryenin girdiği gideri yönetici onaylar ya da reddeder (kullanıcı isteği
// 2026-12-17: "kuryelerin gider girişi, işletme sahibinin onayı, onay sürecinin bildirimi").
//
// ══ MODEL ══════════════════════════════════════════════════════════════════════════════════
// Defter append-only'dir: giderin üstüne "onaylandı" yazılamaz. Onay, gidere `reverses_entry_id`
// ile bağlı İKİNCİ bir satırdır (`entry_type = 'expense_approval'`, tutar 0, ödeme türü yok) —
// kasaya, kuryenin cebine ve müşteri bakiyesine dokunmaz. RED ise mevcut gider iptalidir
// (`GiderRepository.iptal`): para kuryenin kasasına geri döner. Sunucu kapısı aynı kuralları
// tekrar uygular (yalnız yönetici, gider başına tek onay, iptal edilmiş gider onaylanmaz).
//
// ══ KİMİN GİDERİ ONAY BEKLER ═══════════════════════════════════════════════════════════════
// Harcayanı KURYE olan ve özellikten SONRA yazılmış gider. Yöneticinin bir kurye adına yazdığı
// gider kendi onayını aynı anda taşır (`yazilirkenOnayla`); eski giderler geriye dönük "bekliyor"
// gösterilmez — o kayıtları yazan bayi onay diye bir adımın varlığından habersizdi.
//
// Bildirimleri sunucu doğurur (`PushTetikleyici::giderEslestir`); burada yalnız kayıt yazılır.

import 'package:drift/drift.dart';

import '../data/app_database.dart';
import '../data/ids.dart' show correctedNowIso;
import '../data/tr_gun.dart';
import 'ledger_ops.dart';

/// Bir giderin onay hâli.
enum GiderOnayDurumu {
  /// Onay gerekmez: yöneticinin gideri ya da özellikten önceki kayıt.
  gerekmez,

  /// Kuryenin gideri, yönetici henüz karar vermedi.
  bekliyor,

  /// Yönetici onayladı.
  onaylandi,
}

/// Özelliğin başladığı an — bundan önceki giderler onay beklemez.
final String kGiderOnayiBaslangici = trGunBasiUtc(DateTime(2026, 12, 17)).toIso8601String();

/// Giderlerin onay hâlini çözmek için tek seferde okunan çizelge (satır başına sorgu yok).
class GiderOnayCizelgesi {
  const GiderOnayCizelgesi({required this.kuryeler, required this.onaylananlar});

  /// Rolü `kurye` olan kullanıcı kimlikleri.
  final Set<String> kuryeler;

  /// Onay satırı yazılmış gider kimlikleri.
  final Set<String> onaylananlar;

  GiderOnayDurumu durum(LedgerEntry gider) {
    final harcayan = gider.collectedByUserId;
    if (harcayan == null || !kuryeler.contains(harcayan)) return GiderOnayDurumu.gerekmez;
    final an = DateTime.tryParse(gider.occurredAt);
    final baslangic = DateTime.parse(kGiderOnayiBaslangici);
    if (an == null || an.isBefore(baslangic)) return GiderOnayDurumu.gerekmez;
    return onaylananlar.contains(gider.id) ? GiderOnayDurumu.onaylandi : GiderOnayDurumu.bekliyor;
  }
}

/// Gider onayı yazma ve okuma. Onay yazan tek yol burasıdır.
class GiderOnayi {
  GiderOnayi(this.db);
  final AppDatabase db;

  /// Oturumdaki kullanıcı onay verebilir mi (patron ya da operatör)?
  Future<bool> yoneticiMi() async {
    final rol = (await db.syncState()).userRole;
    return rol != null && rol != 'kurye';
  }

  Future<GiderOnayCizelgesi> cizelge() async {
    final kuryeler = await (db.select(db.users)..where((u) => u.role.equals('kurye'))).get();
    final onaylar = await (db.select(db.ledgerEntries)
          ..where((t) => t.entryType.equals('expense_approval') & t.reversesEntryId.isNotNull()))
        .get();
    return GiderOnayCizelgesi(
      kuryeler: {for (final u in kuryeler) u.id},
      onaylananlar: {for (final o in onaylar) o.reversesEntryId!},
    );
  }

  /// Bekleyen gideri onaylar ve onay satırının kimliğini döner. Mesajlar ekrana OLDUĞU GİBİ
  /// basılır ([StateError]).
  Future<String> onayla(String giderId) async {
    if (!await yoneticiMi()) {
      throw StateError('Gideri yalnız işletme sahibi ya da operatör onaylar');
    }
    final gider = await (db.select(db.ledgerEntries)..where((t) => t.id.equals(giderId)))
        .getSingleOrNull();
    if (gider == null || gider.entryType != 'expense' || gider.reversesEntryId != null) {
      throw StateError('Gider kaydı bulunamadı; ekranı yenileyip tekrar deneyin');
    }
    final bagli = await (db.select(db.ledgerEntries)
          ..where((t) =>
              t.reversesEntryId.equals(giderId) &
              t.entryType.isIn(const ['expense', 'expense_approval'])))
        .get();
    if (bagli.any((e) => e.entryType == 'expense')) {
      throw StateError('Bu gider iptal edilmiş; onaylanamaz');
    }
    if (bagli.any((e) => e.entryType == 'expense_approval')) {
      throw StateError('Bu gider zaten onaylanmış');
    }
    late String id;
    await db.transaction(() async => id = await _yaz(giderId));
    return id;
  }

  /// Yöneticinin bir KURYE adına yazdığı gider: onay aynı işlemde yazılır, kayıt hiç
  /// "bekliyor" görünmez ve yöneticilere talep bildirimi doğmaz. Transaction İÇİNDE çağrılır.
  Future<void> yazilirkenOnayla(String giderId, String? harcayanId) async {
    if (harcayanId == null || !await yoneticiMi()) return;
    final harcayan = await (db.select(db.users)..where((u) => u.id.equals(harcayanId)))
        .getSingleOrNull();
    if (harcayan?.role != 'kurye') return;
    await _yaz(giderId);
  }

  Future<String> _yaz(String giderId) async {
    final meta = await db.syncState();
    return writeLedgerEntry(
      db,
      entryType: 'expense_approval',
      amountKurus: 0,
      reversesEntryId: giderId,
      occurredAt: correctedNowIso(meta.serverTimeOffsetMs),
      deviceId: meta.deviceId,
    );
  }
}

/// Yöneticinin kararını bekleyen kurye giderlerinin sayısı — Bugün ekranındaki satır.
///
/// Dizinler: gider `idx_ledger_occurred` ile daraltılır, bağlı onay/iptal
/// `idx_ledger_reverses` ile aranır (korelasyonlu alt sorguda tarama yok).
Stream<int> watchBekleyenGiderSayisi(AppDatabase db) => db
    .customSelect(
      '''
      SELECT COUNT(*) AS n
        FROM ledger_entries e
        JOIN users u ON u.id = e.collected_by_user_id
       WHERE e.entry_type = 'expense' AND e.reverses_entry_id IS NULL
         AND e.occurred_at >= ? AND u.role = 'kurye'
         AND NOT EXISTS (SELECT 1 FROM ledger_entries r
                          WHERE r.reverses_entry_id = e.id
                            AND r.entry_type IN ('expense', 'expense_approval'))
      ''',
      variables: [Variable<String>(kGiderOnayiBaslangici)],
      readsFrom: {db.ledgerEntries, db.users},
    )
    .watchSingle()
    .map((r) => r.read<int>('n'));
