<?php

namespace Tests\Feature\Api;

use App\Models\TenantSetting;
use App\Support\Provisioning;
use PHPUnit\Framework\Attributes\Test;
use Tests\ApiTestCase;
use Tests\Feature\Api\Concerns\BuildsSyncEvents;

/**
 * DÜKKÂN KONUMU — sunucu sözleşmesi (2026-12-16, migration 2026_12_16_000101).
 *
 * İddialar: koordinat çifti yazılır ve snapshot ile iner; anahtarları bilmeyen eski build
 * ayarı kaydederken konumu SİLMEZ; tek başına ya da aralık dışı gelen koordinat ikisini birden
 * null yapar (yarım konum haritada yanlış yere işaret koyardı).
 */
class DukkanKonumuTest extends ApiTestCase
{
    use BuildsSyncEvents;

    private function ayar(string $tenantId): ?TenantSetting
    {
        return Provisioning::asOwner(fn () => TenantSetting::query()->where('tenant_id', $tenantId)->first());
    }

    #[Test]
    public function konum_yazilir_ve_snapshot_ile_iner(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $this->pushEvents($token, [$this->tenantSettingsUpsert([
            'shop_lat' => 36.8841, 'shop_lng' => 30.7056,
        ])])->assertJsonPath('results.0.status', 'applied');

        $ayar = $this->ayar($a['tenant']->id);
        $this->assertEqualsWithDelta(36.8841, $ayar?->shop_lat, 0.000001);
        $this->assertEqualsWithDelta(30.7056, $ayar?->shop_lng, 0.000001);

        $snap = collect($this->pullSince($token, 0)->json('entities.tenant_settings'))->first();
        $this->assertEqualsWithDelta(36.8841, $snap['shop_lat'] ?? null, 0.000001, 'shop_lat snapshot ile inmiyor.');
        $this->assertEqualsWithDelta(30.7056, $snap['shop_lng'] ?? null, 0.000001);
    }

    #[Test]
    public function anahtarlari_bilmeyen_eski_build_silemez(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $this->pushEvents($token, [$this->tenantSettingsUpsert([
            'shop_lat' => 36.88, 'shop_lng' => 30.70,
        ])])->assertJsonPath('results.0.status', 'applied');

        $this->pushEvents($token, [$this->tenantSettingsUpsert(
            ['business_name' => 'Yeni Ad'],
            ['occurred_at' => now()->addMinute()->toIso8601String()],
        )])->assertJsonPath('results.0.status', 'applied');

        $ayar = $this->ayar($a['tenant']->id);
        $this->assertSame('Yeni Ad', $ayar?->business_name);
        $this->assertEqualsWithDelta(36.88, $ayar?->shop_lat, 0.000001, 'Eski build dükkân konumunu sildi.');
        $this->assertEqualsWithDelta(30.70, $ayar?->shop_lng, 0.000001);
    }

    #[Test]
    public function aralik_disi_koordinat_ikisini_de_bosaltir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $this->pushEvents($token, [$this->tenantSettingsUpsert([
            'shop_lat' => 136.0, 'shop_lng' => 30.70,
        ])])->assertJsonPath('results.0.status', 'applied');

        $ayar = $this->ayar($a['tenant']->id);
        $this->assertNull($ayar?->shop_lat);
        $this->assertNull($ayar?->shop_lng);
    }

    #[Test]
    public function null_gonderilince_konum_silinir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $this->pushEvents($token, [$this->tenantSettingsUpsert([
            'shop_lat' => 36.88, 'shop_lng' => 30.70,
        ])])->assertJsonPath('results.0.status', 'applied');
        $this->pushEvents($token, [$this->tenantSettingsUpsert(
            ['shop_lat' => null, 'shop_lng' => null],
            ['occurred_at' => now()->addMinute()->toIso8601String()],
        )])->assertJsonPath('results.0.status', 'applied');

        $ayar = $this->ayar($a['tenant']->id);
        $this->assertNull($ayar?->shop_lat);
        $this->assertNull($ayar?->shop_lng);
    }
}
