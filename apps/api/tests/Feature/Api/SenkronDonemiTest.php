<?php

namespace Tests\Feature\Api;

use Illuminate\Support\Str;
use PHPUnit\Framework\Attributes\Test;
use Tests\ApiTestCase;
use Tests\Feature\Api\Concerns\BuildsSyncEvents;

/**
 * SENKRON DÖNEMİ (2026-12-02, API 1.36.0) — sunucu geri yüklendiğini telefona söyler.
 *
 * Dönem pull ve push yanıtında gider. Yedek dönüşü/onarım sonrası `sipario:senkron-donemi-yenile`
 * yenilediğinde telefon o turda tam denetim yapar. Bayi kimliği verilince yalnız o bayinin dönemi
 * değişir: başka bayinin telefonlarını boş yere denetime sokmak, bayiler arası bir etkidir.
 */
class SenkronDonemiTest extends ApiTestCase
{
    use BuildsSyncEvents;

    #[Test]
    public function donem_push_ve_pull_yanitinda_ayni_ve_sabit_gider(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $push = $this->pushEvents($token, [$this->customerUpsert()])->json('sync_epoch');
        $this->assertTrue(Str::isUuid((string) $push));
        $this->assertSame($push, $this->pullSince($token, 0)->json('sync_epoch'));
        $this->assertSame($push, $this->pullSince($token, 1)->json('sync_epoch'));
        $this->assertSame($push, $this->pushEvents($token, [$this->customerUpsert()])->json('sync_epoch'));
    }

    #[Test]
    public function hic_push_etmemis_bayinin_donemi_bilinmez(): void
    {
        $a = $this->makeTenant('a');

        $this->pullSince($this->tokenFor($a['patron']), 0)->assertJsonPath('sync_epoch', null);
    }

    #[Test]
    public function komut_yalniz_verilen_bayinin_donemini_yeniler_hepsi_secenegi_hepsini(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);
        $eskiA = $this->pushEvents($tokenA, [$this->customerUpsert()])->json('sync_epoch');
        $eskiB = $this->pushEvents($tokenB, [$this->customerUpsert()])->json('sync_epoch');

        $this->artisan('sipario:senkron-donemi-yenile', ['bayi' => (string) $a['tenant']->id])->assertSuccessful();

        $yeniA = $this->pullSince($tokenA, 1)->json('sync_epoch');
        $this->assertNotSame($eskiA, $yeniA);
        $this->assertSame($eskiB, $this->pullSince($tokenB, 1)->json('sync_epoch'), 'öteki bayi etkilenmez');

        $this->artisan('sipario:senkron-donemi-yenile', ['--hepsi' => true])->assertSuccessful();

        $this->assertNotSame($yeniA, $this->pullSince($tokenA, 1)->json('sync_epoch'));
        $this->assertNotSame($eskiB, $this->pullSince($tokenB, 1)->json('sync_epoch'));
    }

    #[Test]
    public function komut_ya_bayi_ya_hepsi_ister_ve_uuid_olmayani_reddeder(): void
    {
        $this->artisan('sipario:senkron-donemi-yenile')->assertFailed();
        $this->artisan('sipario:senkron-donemi-yenile', ['bayi' => 'bayi-a'])->assertFailed();
        $this->artisan('sipario:senkron-donemi-yenile', ['bayi' => (string) Str::uuid7(), '--hepsi' => true])
            ->assertFailed();
    }
}
