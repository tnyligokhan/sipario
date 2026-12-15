<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * TEK KİŞİLİK İŞLETME + ÇALIŞMA GÜNLERİ — `tenant_settings` (dilim 8, ENVANTER B.8, 2026-12-15).
 *
 * `solo_business`: bayi kurye çalıştırmıyor, teslimi kendisi yapıyor. Açıkken istemci kurye
 * adımlarını (atama, kurye seçimi, kurye menüsü) gizler; ekipte başka kullanıcı olsa da ayar
 * kazanır. NOT NULL, varsayılan false: bugünkü davranış (kurye varsa adımlar görünür) korunur.
 *
 * `working_days`: haftanın açık günleri, Pazartesiden başlayarak yedi karakter ("1111110").
 * Nullable: eski kayıtta bilinmez ve uydurulmaz, istemci "her gün" varsayar.
 *
 * Eski istemci iki anahtarı da göndermez → mevcut değer KORUNUR (SyncPayload::gonderilenler).
 * MINOR. Migration owner (sipario_owner) ile koşar.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE tenant_settings ADD COLUMN IF NOT EXISTS solo_business boolean NOT NULL DEFAULT false');
        DB::statement('ALTER TABLE tenant_settings ADD COLUMN IF NOT EXISTS working_days varchar(7)');
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE tenant_settings DROP COLUMN IF EXISTS working_days');
        DB::statement('ALTER TABLE tenant_settings DROP COLUMN IF EXISTS solo_business');
    }
};
