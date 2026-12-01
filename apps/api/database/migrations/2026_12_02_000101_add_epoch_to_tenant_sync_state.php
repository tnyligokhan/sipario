<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * SENKRON DÖNEMİ (2026-12-02, API 1.36.0) — sunucu geri yüklendiğini telefona söyler.
 *
 * 17.11'de sunucu 13.11 yedeğine döndü, telefonlar bunu bilmedi ve dört gün "gönderilemiyor"
 * dedi. Denetim (API 1.33.0+) eksikleri iki yönde tamamlıyor ama 6 saatte bir koşuyor. Dönem
 * kimliği yedek dönüşü ya da onarım sonrası `sipario:senkron-donemi-yenile` ile yenilenir; telefon
 * yanıtta değiştiğini görünce O TURDA tam denetim yapar.
 *
 * Mevcut satırlar rastgele bir dönemle başlar. Telefon ilk gördüğü dönemi yalnız kaydeder,
 * denetim tetiklemez: yükseltme anı bir geri dönüş değildir.
 */
return new class extends Migration
{
    public function up(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            return;
        }
        DB::statement('ALTER TABLE tenant_sync_state ADD COLUMN IF NOT EXISTS epoch uuid NOT NULL DEFAULT gen_random_uuid()');
    }

    public function down(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            return;
        }
        DB::statement('ALTER TABLE tenant_sync_state DROP COLUMN IF EXISTS epoch');
    }
};
