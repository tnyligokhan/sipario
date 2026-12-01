<?php

namespace Tests\Feature\Api;

use Illuminate\Support\Carbon;
use Illuminate\Support\Str;
use PHPUnit\Framework\Attributes\Test;
use Tests\ApiTestCase;
use Tests\Feature\Api\Concerns\BuildsSyncEvents;

/**
 * KENDİNİ ONARAN SENKRON — sunucu tarafı (2026-12-01, API 1.33.0).
 *
 * İki sözleşme: (1) bağlı kaydı eksik olay `missing_parent` ve eksik kaydın kimliğiyle döner,
 * (2) denetim uçları telefonun kendi verisinden AYNI özeti üretebileceği biçimde konuşur.
 * Özet testleri beklenen md5'i burada, telefonun yapacağı gibi elle kurar: iki taraf bir
 * karakter bile ayrışırsa her denetim "her şey farklı" der ve tam indirmeye döner.
 */
class SenkronDenetimiTest extends ApiTestCase
{
    use BuildsSyncEvents;

    #[Test]
    public function musterisi_olmayan_telefon_kaydi_missing_parent_ve_eksik_kimlikle_doner(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $musteri = (string) Str::uuid7();

        $yanit = $this->pushEvents($token, [$this->event('customer_phone', 'upsert', [
            'id' => (string) Str::uuid7(),
            'customer_id' => $musteri,
            'phone_e164' => '+905321234567',
        ])]);

        $yanit->assertJsonPath('results.0.status', 'rejected');
        $yanit->assertJsonPath('results.0.reason', 'missing_parent');
        $yanit->assertJsonPath('results.0.missing', ['type' => 'customer', 'id' => $musteri]);
    }

    #[Test]
    public function bagli_kayit_gelince_ayni_olay_uygulanir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $musteri = (string) Str::uuid7();
        $telefon = $this->event('customer_phone', 'upsert', [
            'id' => (string) Str::uuid7(),
            'customer_id' => $musteri,
            'phone_e164' => '+905321234567',
        ]);

        $this->pushEvents($token, [$telefon])->assertJsonPath('results.0.reason', 'missing_parent');
        $this->pushEvents($token, [$this->customerUpsert(['id' => $musteri])]);

        $this->pushEvents($token, [$telefon])->assertJsonPath('results.0.status', 'applied');
    }

    #[Test]
    public function ozet_telefonun_ayni_kurali_ile_elle_hesaplanan_md5_ile_birebir_tutar(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $an = '2026-12-01T10:00:00.123456Z';
        $kimlikler = [];
        foreach (['Bir', 'İki', 'Üç'] as $ad) {
            $id = (string) Str::uuid7();
            $kimlikler[] = $id;
            $this->pushEvents($token, [$this->customerUpsert(['id' => $id, 'name' => $ad], ['occurred_at' => $an])]);
        }

        $liste = $this->asToken($token)->getJson('/api/v1/sync/denetim')->assertOk()->json('tipler.customer');
        $this->assertIsList($liste, 'kova anahtarlı sözlük değil liste: PHP sayısal anahtarları sıralı diziye çevirir');
        $ozet = [];
        foreach ($liste as [$kova, $sayi, $md5]) {
            $ozet[$kova] = [$sayi, $md5];
        }

        $damga = Carbon::parse($an)->getTimestampMs(); // 1796119200123: mikrosaniye aşağı atılır
        $beklenen = [];
        foreach ($kimlikler as $id) {
            $beklenen[substr($id, -1)][] = $id;
        }
        foreach ($beklenen as $kova => $ids) {
            sort($ids);
            $metin = implode(',', array_map(fn ($id) => "{$id}:{$damga}:0", $ids));
            $this->assertSame([count($ids), md5($metin)], $ozet[$kova], "kova {$kova}");
        }
        $this->assertCount(count($beklenen), $ozet, 'boş kova yer almamalı');
    }

    #[Test]
    public function kova_ve_satirlar_silinmis_kaydi_da_dondurur(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $id = (string) Str::uuid7();
        $this->pushEvents($token, [$this->customerUpsert(['id' => $id])]);
        $this->pushEvents($token, [$this->event('customer', 'delete', ['id' => $id])]);

        $kova = $this->asToken($token)
            ->getJson('/api/v1/sync/denetim/kova?tip=customer&kova='.substr($id, -1))
            ->assertOk()->json('satirlar');
        $this->assertSame($id, $kova[0][0]);
        $this->assertTrue($kova[0][2], 'silindi işareti');

        $satir = $this->asToken($token)
            ->postJson('/api/v1/sync/denetim/satirlar', ['tip' => 'customer', 'ids' => [$id]])
            ->assertOk()->json('satirlar.0');
        $this->assertSame($id, $satir['id']);
        $this->assertNotNull($satir['deleted_at']);
    }

    #[Test]
    public function baska_bayinin_satiri_hicbir_uctan_gorunmez(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $id = (string) Str::uuid7();
        $this->pushEvents($this->tokenFor($b['patron']), [$this->customerUpsert(['id' => $id])]);
        $tokenA = $this->tokenFor($a['patron']);

        $this->asToken($tokenA)->getJson('/api/v1/sync/denetim')->assertJsonPath('tipler.customer', []);
        $this->asToken($tokenA)->getJson('/api/v1/sync/denetim/kova?tip=customer&kova='.substr($id, -1))
            ->assertJsonPath('satirlar', []);
        $this->asToken($tokenA)->postJson('/api/v1/sync/denetim/satirlar', ['tip' => 'customer', 'ids' => [$id]])
            ->assertJsonPath('satirlar', []);
    }

    #[Test]
    public function gecersiz_tip_ve_kova_reddedilir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $this->asToken($token)->getJson('/api/v1/sync/denetim/kova?tip=users&kova=a')->assertStatus(422);
        $this->asToken($token)->getJson('/api/v1/sync/denetim/kova?tip=customer&kova=g')->assertStatus(422);
        $this->asToken($token)->postJson('/api/v1/sync/denetim/satirlar', ['tip' => 'customer', 'ids' => ['x']])
            ->assertStatus(422);
    }
}
