<?php

namespace Tests\Feature\Api;

use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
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
    public function siparis_olayi_client_event_id_ile_damgasiz_denetlenir_ve_satiri_olay_kimligiyle_doner(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $olay = $this->orderCreated([$this->line()]);
        $cid = (string) $olay['client_event_id'];
        $siparis = (string) $olay['payload']['order']['id'];
        $this->pushEvents($token, [$olay])->assertJsonPath('results.0.status', 'applied');

        $tipler = $this->asToken($token)->getJson('/api/v1/sync/denetim')->assertOk()->json('tipler');

        // Olayın anahtarı olay kimliğidir (telefonun yerel olay satırı başka id taşır), damga 0.
        $this->assertSame([[substr($cid, -1), 1, md5("{$cid}:0:0")]], $tipler['order_event']);
        $this->assertSame([[substr($siparis, -1), 1, md5("{$siparis}:0:0")]], $tipler['order']);
        $this->assertCount(1, $tipler['order_line']);

        $satir = $this->asToken($token)
            ->postJson('/api/v1/sync/denetim/satirlar', ['tip' => 'order_event', 'ids' => [$cid]])
            ->assertOk()->json('satirlar.0');
        $this->assertSame($siparis, $satir['order_id']);
        $this->assertSame('created', $satir['event_type']);
    }

    #[Test]
    public function silinen_siparis_satiri_silindi_isaretiyle_ozetlenir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $satir = $this->line();
        $olay = $this->orderCreated([$satir]);
        $siparis = (string) $olay['payload']['order']['id'];
        $this->pushEvents($token, [$olay]);
        $this->pushEvents($token, [$this->orderEvent('line_removed', ['order_id' => $siparis, 'line_id' => $satir['id']])]);

        $kova = $this->asToken($token)
            ->getJson('/api/v1/sync/denetim/kova?tip=order_line&kova='.substr((string) $satir['id'], -1))
            ->assertOk()->json('satirlar');

        $this->assertSame([[(string) $satir['id'], 0, true]], $kova);
    }

    #[Test]
    public function islenmis_ama_izi_kaybolmus_olay_yeniden_uygulanir_izi_yerindeyse_duplicate_kalir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $siparis = $this->orderCreated([$this->line()]);
        $musteri = $this->customerUpsert();
        $defter = $this->ledgerEntry(['customer_id' => $musteri['payload']['id']]);
        $this->pushEvents($token, [$musteri, $siparis, $defter]);
        $siparisId = (string) $siparis['payload']['order']['id'];
        $defterId = (string) $defter['payload']['id'];

        // İzi yerinde: tekrar gönderim hâlâ duplicate (olağan idempotency bozulmadı).
        $this->pushEvents($token, [$siparis])->assertJsonPath('results.0.status', 'duplicate');

        // Kısmi kayıp: iş tabloları gitti, "işlendi" kayıtları kaldı.
        $this->asOwner(function () use ($siparisId, $defterId) {
            DB::table('order_events')->where('order_id', $siparisId)->delete();
            DB::table('order_lines')->where('order_id', $siparisId)->delete();
            DB::table('orders')->where('id', $siparisId)->delete();
            DB::table('ledger_entries')->where('id', $defterId)->delete();
        });

        $yanit = $this->pushEvents($token, [$siparis, $defter]);

        $yanit->assertJsonPath('results.0.status', 'applied');
        $yanit->assertJsonPath('results.1.status', 'applied');
        $this->assertSame(1, $this->asOwner(fn () => DB::table('orders')->where('id', $siparisId)->count()));
        $this->assertSame(1, $this->asOwner(fn () => DB::table('order_events')->where('order_id', $siparisId)->count()));
        $this->assertSame(1, $this->asOwner(fn () => DB::table('ledger_entries')->where('id', $defterId)->count()));
        $this->assertSame(1, $this->asOwner(
            fn () => DB::table('processed_events')->where('client_event_id', $siparis['client_event_id'])->count()
        ), 'eski "işlendi" kaydı kalır, ikincisi yazılmaz');
    }

    #[Test]
    public function yeniden_kurulan_kayit_eski_kodunu_bossa_korur_doluysa_siradakini_alir_var_olaninki_degismez(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $kod = fn (string $tablo, string $id) => (int) $this->asOwner(fn () => DB::table($tablo)->where('id', $id)->value('code'));

        // Sunucu iki müşteriye 100 ve 101'i verir (senkron günlüğüne yayılır).
        $ilk = $this->customerUpsert();
        $ikinciMusteri = $this->customerUpsert();
        $this->pushEvents($token, [$ilk, $ikinciMusteri]);
        $ilkId = (string) $ilk['payload']['id'];

        // Var olan müşterinin kodu, kod gönderilse bile değişmez.
        $this->pushEvents($token, [$this->customerUpsert(['id' => $ilkId, 'code' => 777])]);
        $this->assertSame(100, $kod('customers', $ilkId));

        // Kayıp: 100 numaralı müşteri gitti; denetim onu eski koduyla yeniden kurar.
        $this->asOwner(fn () => DB::table('customers')->where('id', $ilkId)->delete());
        $this->pushEvents($token, [$this->customerUpsert(['id' => $ilkId, 'code' => 100])]);
        $this->assertSame(100, $kod('customers', $ilkId), 'sunucunun bu kayda verdiği kod geri gelir');

        // Kanıtsız numara dayatılamaz (migration 801): sunucu bu kayda 500'ü hiç vermedi.
        $yabanci = $this->customerUpsert(['code' => 500]);
        $this->pushEvents($token, [$yabanci]);
        $this->assertSame(102, $kod('customers', $yabanci['payload']['id']));

        // Sipariş: aynı kural, "işlenmiş ama izi yok" yolundan (IslenmisIz) geçerek.
        $siparis = $this->orderCreated([$this->line()]);
        $siparisId = (string) $siparis['payload']['order']['id'];
        $this->pushEvents($token, [$siparis]);
        $eskiKod = $kod('orders', $siparisId);
        $this->pushEvents($token, [$this->orderCreated([$this->line()])]); // sıradakini tüketir
        $this->asOwner(function () use ($siparisId) {
            DB::table('order_events')->where('order_id', $siparisId)->delete();
            DB::table('order_lines')->where('order_id', $siparisId)->delete();
            DB::table('orders')->where('id', $siparisId)->delete();
        });
        $siparis['payload']['order']['code'] = $eskiKod;
        $this->pushEvents($token, [$siparis])->assertJsonPath('results.0.status', 'applied');
        $this->assertSame($eskiKod, $kod('orders', $siparisId));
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
