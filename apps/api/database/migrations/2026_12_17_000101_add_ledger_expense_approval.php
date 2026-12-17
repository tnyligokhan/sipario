<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * GİDER ONAYI — `ledger_entries.entry_type` kümesine 'expense_approval' eklenir (kullanıcı isteği
 * 2026-12-17: kuryenin girdiği gideri işletme sahibi onaylasın, süreç bildirimle iletilsin).
 *
 * ══ NEDEN DEFTER SATIRI ═════════════════════════════════════════════════════════════════════
 * Defter append-only'dir (BRIEF kırmızı çizgi #2): giderin üstüne "onaylandı" yazılamaz. Onay,
 * gidere `reverses_entry_id` ile bağlanan İKİNCİ bir satırdır; RED ise zaten var olan gider
 * iptalidir (ters işaretli 'expense', para kuryenin cebine döner). Yeni bir senkron varlığı ya
 * da tablo açılmadı: onay kuryenin cebini değiştirmez, yalnız bir beyandır.
 *
 * ══ KASAYA DOKUNMAZ ════════════════════════════════════════════════════════════════════════
 * `amount_kurus = 0`, `payment_type IS NULL`, `customer_id IS NULL` — kısıt üçünü de kapatır.
 * Kasa sorguları `payment_type` taşımayan satırı görmez, bakiye yeniden hesabı müşterisiz satıra
 * dokunmaz; yani eski istemci bu satırı indirse bile hiçbir rakamı değişmez.
 *
 * ══ ÇİFT ONAY ══════════════════════════════════════════════════════════════════════════════
 * İki yönetici çevrimdışıyken aynı gideri onaylayabilir; kısmi unique indeks ikincisini kapatır
 * (gider iptalindeki `ledger_entries_expense_reversal_uniq` ile aynı gerekçe).
 *
 * Eski istemci yeni türü göndermez; yeni istemcinin gönderdiğini eski sunucu reddeder (karantina),
 * bu yüzden sunucu istemciden ÖNCE yayınlanır. MINOR.
 *
 * Migration owner (sipario_owner) ile koşar: `artisan migrate --database=pgsql_owner --force`.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE ledger_entries DROP CONSTRAINT ledger_entries_type_check');
        DB::statement(
            'ALTER TABLE ledger_entries ADD CONSTRAINT ledger_entries_type_check '.
            "CHECK (entry_type IN ('debit','credit','payment','correction','discount','expense','expense_approval'))"
        );
        DB::statement(
            'ALTER TABLE ledger_entries ADD CONSTRAINT ledger_entries_expense_approval_check '.
            "CHECK (entry_type <> 'expense_approval' OR (amount_kurus = 0 AND payment_type IS NULL "
            .'AND customer_id IS NULL AND reverses_entry_id IS NOT NULL))'
        );
        DB::unprepared(
            'CREATE UNIQUE INDEX IF NOT EXISTS ledger_entries_expense_approval_uniq '.
            'ON ledger_entries (reverses_entry_id) '.
            "WHERE entry_type = 'expense_approval';"
        );
    }

    public function down(): void
    {
        DB::unprepared('DROP INDEX IF EXISTS ledger_entries_expense_approval_uniq;');
        DB::statement('ALTER TABLE ledger_entries DROP CONSTRAINT IF EXISTS ledger_entries_expense_approval_check');
        // Onay satırı KALMIŞSA CHECK eklenemez ve geri alma haklı olarak düşer: kayıt silerek
        // yol açmak append-only'yi kırardı.
        DB::statement('ALTER TABLE ledger_entries DROP CONSTRAINT ledger_entries_type_check');
        DB::statement(
            'ALTER TABLE ledger_entries ADD CONSTRAINT ledger_entries_type_check '.
            "CHECK (entry_type IN ('debit','credit','payment','correction','discount','expense'))"
        );
    }
};
