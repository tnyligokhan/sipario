<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * GİDER KATEGORİSİ — `ledger_entries.category` (dilim 6, ENVANTER B.6, 2026-12-11).
 *
 * Gider kaydı artık kategorisini (Yakıt, Yemek, Bakım…) bir ALAN olarak taşır; eskiden kategori
 * çipi yalnız açıklamayı dolduruyordu ve Giderler sayfası kategoriye göre kırılım yapamıyordu.
 *
 * NULLABLE ve öyle kalır: eski kayıtların kategorisi yoktur ve uydurulmaz ("Diğer"e SÜRÜLMEZ —
 * bilinmeyen bir şeyi "diğer" diye yazmak, bayinin gerçekten "diğer" seçtiği kayıtlarla
 * karışırdı). Yalnız `expense` satırı taşıyabilir: tahsilata kategori yazmak anlamsızdır ve
 * kısıt bunu veritabanında kapatır. Uzunluk sınırı ekrandaki kategori adı sınırıyla aynı.
 *
 * Eski istemci alanı göndermez → null; yeni istemcinin gönderdiği alanı eski sunucu yok sayar
 * (ChangeApplier yalnız tanıdığı alanları okur). MINOR.
 *
 * Migration owner (sipario_owner) ile koşar: `artisan migrate --database=pgsql_owner --force`.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE ledger_entries ADD COLUMN IF NOT EXISTS category varchar(60)');
        DB::statement(
            'ALTER TABLE ledger_entries ADD CONSTRAINT ledger_entries_category_scope_check '.
            "CHECK (category IS NULL OR entry_type = 'expense')"
        );
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE ledger_entries DROP CONSTRAINT IF EXISTS ledger_entries_category_scope_check');
        DB::statement('ALTER TABLE ledger_entries DROP COLUMN IF EXISTS category');
    }
};
