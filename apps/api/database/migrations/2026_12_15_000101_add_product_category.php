<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * ÜRÜN KATEGORİSİ — `products.category` (dilim 8, ENVANTER B.8, 2026-12-15).
 *
 * Ürünler ekranı ve sipariş kataloğu ürünleri kategoriye göre böler (Su, Tüp, İçecek, Gıda,
 * Temizlik, Ekipman). Kimlik kısa bir anahtardır (`su`, `tup`…); ad ve ikon yalnız istemcidedir.
 *
 * NULLABLE ve öyle kalır: eski ürünlerin kategorisi yoktur ve uydurulmaz — istemci onları
 * "Diğer" bölümünde gösterir. Liste kodda değil istemcide durduğu için burada CHECK yok; sunucu
 * yalnız biçimi süzer (ChangeApplier), bilinmeyen bir anahtarı istemci "Diğer" sayar.
 *
 * Eski istemci alanı göndermez → mevcut değer KORUNUR (SyncPayload::gonderilenler); yeni
 * istemcinin gönderdiği alanı eski sunucu yok sayar. MINOR.
 *
 * Migration owner (sipario_owner) ile koşar: `artisan migrate --database=pgsql_owner --force`.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE products ADD COLUMN IF NOT EXISTS category varchar(20)');
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE products DROP COLUMN IF EXISTS category');
    }
};
