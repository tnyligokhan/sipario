<?php

namespace Tests\Feature\Api;

use App\Models\Product;
use App\Support\Provisioning;
use Illuminate\Support\Str;
use PHPUnit\Framework\Attributes\Test;
use Tests\ApiTestCase;
use Tests\Feature\Api\Concerns\BuildsSyncEvents;

/**
 * ÜRÜN KATEGORİSİ — sunucu sözleşmesi (dilim 8, 2026-12-15, migration 2026_12_15_000101).
 *
 * Üç iddia:
 *  - Kategori yazılır ve snapshot yolundan telefona iner (inmeyen alan o telefonda hiç yoktur).
 *  - Alanı bilmeyen eski build ürünü düzenlerse kategori KORUNUR (anahtar yoksa dokunulmaz).
 *  - Biçimsiz değer null yazılır; null göndermek kategoriyi kaldırır.
 */
class UrunKategorisiTest extends ApiTestCase
{
    use BuildsSyncEvents;

    #[Test]
    public function kategori_yazilir_ve_snapshot_ile_iner(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $id = (string) Str::uuid7();

        $this->pushEvents($token, [
            $this->event('product', 'upsert', [
                'id' => $id, 'name' => 'Tüp 12 kg', 'unit_price_kurus' => 90000, 'category' => 'tup',
            ]),
        ])->assertJsonPath('results.0.status', 'applied');

        $this->assertSame('tup', Provisioning::asOwner(fn () => Product::query()->find($id))?->category);

        $snapshot = $this->pullSince($token, 0);
        $urun = collect($snapshot->json('entities.product'))->firstWhere('id', $id);
        $this->assertSame('tup', $urun['category'] ?? null, 'Kategori snapshot yolundan inmiyor.');
    }

    #[Test]
    public function alani_bilmeyen_eski_build_kategoriyi_silemez(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $id = (string) Str::uuid7();

        $this->pushEvents($token, [
            $this->event('product', 'upsert', [
                'id' => $id, 'name' => 'Damacana', 'unit_price_kurus' => 4500, 'category' => 'su',
            ]),
        ])->assertJsonPath('results.0.status', 'applied');

        // Eski build: `category` anahtarı HİÇ yok, yalnız fiyatı düzeltiyor.
        $this->pushEvents($token, [
            $this->event('product', 'upsert', [
                'id' => $id, 'name' => 'Damacana', 'unit_price_kurus' => 5000,
            ], ['occurred_at' => now()->addMinute()->toIso8601String()]),
        ])->assertJsonPath('results.0.status', 'applied');

        $urun = Provisioning::asOwner(fn () => Product::query()->find($id));
        $this->assertSame(5000, $urun?->unit_price_kurus);
        $this->assertSame('su', $urun?->category, 'Eski build kategoriyi sildi.');
    }

    #[Test]
    public function bicimsiz_deger_ve_null_kategoriyi_bosaltir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $id = (string) Str::uuid7();
        $ikinci = (string) Str::uuid7();

        $this->pushEvents($token, [
            $this->event('product', 'upsert', [
                'id' => $id, 'name' => 'Bardak', 'unit_price_kurus' => 500, 'category' => '<script>',
            ]),
            $this->event('product', 'upsert', [
                'id' => $ikinci, 'name' => 'Pet su', 'unit_price_kurus' => 1500, 'category' => ' SU ',
            ]),
        ])->assertJsonPath('results.0.status', 'applied');

        $this->assertNull(Provisioning::asOwner(fn () => Product::query()->find($id))?->category);
        $this->assertSame('su', Provisioning::asOwner(fn () => Product::query()->find($ikinci))?->category);

        $this->pushEvents($token, [
            $this->event('product', 'upsert', [
                'id' => $ikinci, 'name' => 'Pet su', 'unit_price_kurus' => 1500, 'category' => null,
            ], ['occurred_at' => now()->addMinute()->toIso8601String()]),
        ])->assertJsonPath('results.0.status', 'applied');
        $this->assertNull(Provisioning::asOwner(fn () => Product::query()->find($ikinci))?->category);
    }
}
