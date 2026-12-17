<?php

namespace Tests\Feature\Api;

use App\Models\TenantSetting;
use App\Support\Provisioning;
use PHPUnit\Framework\Attributes\Test;
use Tests\ApiTestCase;
use Tests\Feature\Api\Concerns\BuildsSyncEvents;

/**
 * ÜRÜN KATEGORİLERİ — `tenant_settings.product_categories` (kullanıcı isteği 2026-12-17).
 * Liste `{id, ad}` dizisidir; anahtarı bilmeyen eski build listeyi silemez, biçimsiz kimlik reddedilir.
 */
class UrunKategorileriTest extends ApiTestCase
{
    use BuildsSyncEvents;

    #[Test]
    public function liste_yazilir_iner_ve_eski_build_silemez(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $liste = [['id' => 'su', 'ad' => 'Su'], ['id' => 'sarkuteri', 'ad' => 'Şarküteri']];

        $this->pushEvents($token, [
            $this->event('tenant_settings', 'upsert', ['business_name' => 'Bayi', 'product_categories' => $liste]),
        ])->assertJsonPath('results.0.status', 'applied');

        $inen = collect($this->pullSince($token, 0)->json('entities.tenant_settings'))->first();
        $this->assertSame($liste, $inen['product_categories'] ?? null);

        $this->pushEvents($token, [
            $this->event('tenant_settings', 'upsert', ['business_name' => 'Yeni Ad']),
        ])->assertJsonPath('results.0.status', 'applied');

        $ayar = Provisioning::asOwner(fn () => TenantSetting::query()->find($a['tenant']->id));
        $this->assertSame($liste, $ayar->product_categories);
    }

    #[Test]
    public function bicimsiz_kimlik_reddedilir_tekrar_teklenir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $this->pushEvents($token, [
            $this->event('tenant_settings', 'upsert', ['product_categories' => [['id' => 'Su 1', 'ad' => 'Su']]]),
        ])->assertJsonPath('results.0.status', 'rejected');

        $this->pushEvents($token, [
            $this->event('tenant_settings', 'upsert', ['product_categories' => [
                ['id' => 'su', 'ad' => 'Su'], ['id' => 'su', 'ad' => 'Su tekrar'],
            ]]),
        ])->assertJsonPath('results.0.status', 'applied');

        $ayar = Provisioning::asOwner(fn () => TenantSetting::query()->find($a['tenant']->id));
        $this->assertSame([['id' => 'su', 'ad' => 'Su']], $ayar->product_categories);
    }
}
