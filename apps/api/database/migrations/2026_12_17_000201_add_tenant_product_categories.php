<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * ÜRÜN KATEGORİLERİ — `tenant_settings.product_categories` (kullanıcı isteği 2026-12-17:
 * "Tanımlamalar menüsünün altına ürün kategorisi ekleme alanı").
 *
 * Bayinin kategori listesi `[{id, ad}]` dizisidir. `id` ürünün `products.category` alanına yazılan
 * kısa anahtardır (`^[a-z_]{1,20}$`, mevcut kural); `ad` ekranda görünür. NULL = bayi listeye hiç
 * dokunmadı, istemci altı yerleşik kategoriyi (Su, Tüp, İçecek, Gıda, Temizlik, Ekipman) gösterir.
 * Listeden silinen kategori ürünleri değiştirmez; o ürünler istemcide "Diğer" bölümüne düşer.
 *
 * Anahtar hiç gelmezse mevcut değer korunur (eski istemci listeyi silemez). MINOR.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('tenant_settings', function (Blueprint $t) {
            $t->json('product_categories')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('tenant_settings', fn (Blueprint $t) => $t->dropColumn('product_categories'));
    }
};
