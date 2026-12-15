<?php

namespace Tests\Feature\Api;

use App\Models\TenantSetting;
use App\Support\Provisioning;
use PHPUnit\Framework\Attributes\Test;
use Tests\ApiTestCase;
use Tests\Feature\Api\Concerns\BuildsSyncEvents;

/**
 * TEK KİŞİLİK İŞLETME + ÇALIŞMA GÜNLERİ — sunucu sözleşmesi (dilim 8, 2026-12-15,
 * migration 2026_12_15_000102).
 *
 * İddialar: iki alan yazılır ve snapshot ile iner; alanları bilmeyen eski build ayarı
 * kaydederken onları SİLMEZ; biçimsiz gün dizisi null, "false" metni false yazılır.
 */
class TekKisilikIsletmeTest extends ApiTestCase
{
    use BuildsSyncEvents;

    private function ayar(string $tenantId): ?TenantSetting
    {
        return Provisioning::asOwner(fn () => TenantSetting::query()->where('tenant_id', $tenantId)->first());
    }

    #[Test]
    public function alanlar_yazilir_ve_snapshot_ile_iner(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $this->pushEvents($token, [$this->tenantSettingsUpsert([
            'solo_business' => true, 'working_days' => '1111110',
        ])])->assertJsonPath('results.0.status', 'applied');

        $ayar = $this->ayar($a['tenant']->id);
        $this->assertTrue($ayar?->solo_business);
        $this->assertSame('1111110', $ayar?->working_days);

        $snap = collect($this->pullSince($token, 0)->json('entities.tenant_settings'))->first();
        $this->assertTrue($snap['solo_business'] ?? null, 'solo_business snapshot ile inmiyor.');
        $this->assertSame('1111110', $snap['working_days'] ?? null);
    }

    #[Test]
    public function alanlari_bilmeyen_eski_build_silemez(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $this->pushEvents($token, [$this->tenantSettingsUpsert([
            'solo_business' => true, 'working_days' => '1111100',
        ])])->assertJsonPath('results.0.status', 'applied');

        // Eski build: iki anahtar da HİÇ yok, yalnız adı düzeltiyor.
        $this->pushEvents($token, [$this->tenantSettingsUpsert(
            ['business_name' => 'Yeni Ad'],
            ['occurred_at' => now()->addMinute()->toIso8601String()],
        )])->assertJsonPath('results.0.status', 'applied');

        $ayar = $this->ayar($a['tenant']->id);
        $this->assertSame('Yeni Ad', $ayar?->business_name);
        $this->assertTrue($ayar?->solo_business, 'Eski build tek kişilik ayarını sildi.');
        $this->assertSame('1111100', $ayar?->working_days);
    }

    #[Test]
    public function bicimsiz_degerler_guvenli_tarafa_duser(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $this->pushEvents($token, [$this->tenantSettingsUpsert([
            'solo_business' => 'false', 'working_days' => '12x',
        ])])->assertJsonPath('results.0.status', 'applied');

        $ayar = $this->ayar($a['tenant']->id);
        $this->assertFalse($ayar?->solo_business);
        $this->assertNull($ayar?->working_days);
    }
}
