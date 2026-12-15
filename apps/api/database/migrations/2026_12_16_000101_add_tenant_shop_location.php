<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * DÜKKÂN KONUMU — `tenant_settings.shop_lat` / `shop_lng` (kullanıcı isteği 2026-12-15).
 *
 * Bayi dükkânının yerini haritadan seçer (adresle arayarak ya da haritaya dokunarak); sipariş
 * haritasında dükkân işareti olarak çizilir. İkisi birlikte ya dolu ya boştur; uygulayıcı tek
 * başına gelen ya da aralık dışı koordinatı null yazar.
 *
 * Nullable: eski kayıtta bilinmez ve uydurulmaz. Eski istemci anahtarları göndermez, mevcut
 * değer KORUNUR (SyncPayload::gonderilenler). MINOR. Migration owner (sipario_owner) ile koşar.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE tenant_settings ADD COLUMN IF NOT EXISTS shop_lat double precision');
        DB::statement('ALTER TABLE tenant_settings ADD COLUMN IF NOT EXISTS shop_lng double precision');
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE tenant_settings DROP COLUMN IF EXISTS shop_lng');
        DB::statement('ALTER TABLE tenant_settings DROP COLUMN IF EXISTS shop_lat');
    }
};
