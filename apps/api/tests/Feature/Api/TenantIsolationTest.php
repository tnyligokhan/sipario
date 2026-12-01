<?php

namespace Tests\Feature\Api;

use App\Livewire\Site\Hesap;
use App\Models\CashHandover;
use App\Models\Customer;
use App\Models\Device;
use App\Models\LedgerEntry;
use App\Models\Order;
use App\Models\OrderLine;
use App\Models\Product;
use App\Models\Tenant;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Livewire\Features\SupportLockedProperties\CannotUpdateLockedPropertyException;
use Livewire\Livewire;
use PHPUnit\Framework\Attributes\Test;
use Tests\ApiTestCase;
use Tests\Feature\Api\Concerns\BuildsSyncEvents;

/**
 * KIRMIZI ÇİZGİ #1 — bir bayi başka bayinin verisini ASLA göremez/değiştiremez.
 *
 * Matris: her tenant-scope endpoint için "B'nin kaydını A'nın token'ıyla iste" senaryosu.
 *  - Okuma (show):   B'nin id'si A token'ıyla → 404 (RLS satırı gizler, model binding düşer).
 *  - Liste (index):  A yalnız kendi kayıtlarını görür; B'nin hiçbir kaydı sızmaz.
 *  - Yazma (store):  A, B'nin device_id'sini gönderirse B'nin satırı ne görünür ne değişir → 409.
 *
 * Not (Faz 1 kapsamı): devices kaynağında ayrı PUT/DELETE route'u YOKTUR; yazma yolu idempotent
 * POST /devices'tır (updateOrCreate). Cross-tenant yazma izolasyonu bu yüzden store→409 + "B'nin
 * satırı değişmedi" doğrulamasıyla kanıtlanır. Yeni tenant-scope endpoint eklendiğinde bu matrise
 * satır eklenmelidir; RouteCoverageGuardTest testsiz eklemeyi build'de kırar.
 */
class TenantIsolationTest extends ApiTestCase
{
    use BuildsSyncEvents;

    #[Test]
    public function devices_show_baska_bayinin_kaydini_404_verir(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);

        // B'nin cihazının GERÇEK, geçerli id'si — ama A'nın bağlamında RLS onu gizler.
        $response = $this->asToken($tokenA)->getJson("/api/v1/devices/{$b['device']->id}");

        $response->assertNotFound();
    }

    #[Test]
    public function devices_index_yalnizca_kendi_bayinin_cihazlarini_dondurur(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);

        $response = $this->asToken($tokenA)->getJson('/api/v1/devices');

        $response->assertOk();
        $ids = collect($response->json('data'))->pluck('id')->all();

        // A yalnız kendi cihazını görür; B'nin cihaz id'si listede ASLA yer almaz.
        $this->assertContains($a['device']->id, $ids);
        $this->assertNotContains($b['device']->id, $ids);
        $this->assertCount(1, $ids, 'A yalnız kendi tek cihazını görmeli.');
    }

    #[Test]
    public function devices_store_baska_bayinin_device_idsini_409_verir_ve_o_satiri_degistirmez(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);

        $bDeviceId = $b['device']->id;
        $bOriginalTenant = $b['device']->tenant_id;

        // A, B'ye ait mevcut device_id ile kayıt denemesi yapar.
        $response = $this->asToken($tokenA)->postJson('/api/v1/devices', [
            'device_id' => $bDeviceId,
            'platform' => 'android',
            'model' => 'A-nin-ele-gecirme-denemesi',
        ]);

        $response->assertStatus(409);

        // B'nin cihaz satırı ne A'ya geçti ne de modeli değişti (owner ile doğrula).
        $fresh = $this->asOwner(fn () => Device::query()->find($bDeviceId));
        $this->assertNotNull($fresh);
        $this->assertSame($bOriginalTenant, $fresh->tenant_id, 'B cihazının tenant_id\'si değişmemeli.');
        $this->assertNotSame('A-nin-ele-gecirme-denemesi', $fresh->model, 'B cihazının modeli ezilmemeli.');
    }

    #[Test]
    public function auth_me_yalnizca_kendi_tenant_baglamini_dondurur(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);

        $response = $this->asToken($tokenA)->getJson('/api/v1/auth/me');

        $response->assertOk();
        $response->assertJsonPath('tenant.id', $a['tenant']->id);
        $response->assertJsonPath('user.id', $a['patron']->id);
        // B'nin tenant/kullanıcı kimliği yanıtta hiçbir yerde geçmez.
        $this->assertStringNotContainsString($b['tenant']->id, $response->getContent());
        $this->assertStringNotContainsString($b['patron']->id, $response->getContent());
    }

    #[Test]
    public function bir_bayinin_tokeni_diger_bayinin_var_olmayan_cihaz_idsiyle_de_404_verir(): void
    {
        // Rastgele (hiç var olmayan) bir uuid de 404 vermeli — enumeration/kaçak yok.
        $a = $this->makeTenant('a');
        $tokenA = $this->tokenFor($a['patron']);

        $response = $this->asToken($tokenA)->getJson('/api/v1/devices/'.Str::uuid7());

        $response->assertNotFound();
    }

    #[Test]
    public function token_olmadan_korumali_endpointler_401_verir(): void
    {
        // Bağlam kurulamaz → RLS sıfır satır → auth:sanctum 401. (Güvenli varsayılanın uçtan ucu.)
        $this->getJson('/api/v1/devices')->assertUnauthorized();
        $this->getJson('/api/v1/auth/me')->assertUnauthorized();
        $this->postJson('/api/v1/devices', [
            'device_id' => (string) Str::uuid7(),
            'platform' => 'android',
        ])->assertUnauthorized();
        $this->getJson('/api/v1/sync/pull')->assertUnauthorized();
        $this->postJson('/api/v1/sync/push', ['events' => []])->assertUnauthorized();
    }

    #[Test]
    public function sync_pull_baska_bayinin_verisini_asla_dondurmez(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        // Her bayi kendi müşterisini push eder.
        $custA = $this->customerUpsert(['name' => 'A Müşterisi']);
        $custB = $this->customerUpsert(['name' => 'B Müşterisi']);
        $this->pushEvents($tokenA, [$custA])->assertOk();
        $this->pushEvents($tokenB, [$custB])->assertOk();

        // B'nin snapshot'ı yalnız kendi müşterisini içerir; A'nınki sızmaz.
        $snapB = $this->pullSince($tokenB, 0);
        $snapB->assertOk();
        $namesB = collect($snapB->json('entities.customer'))->pluck('id')->all();
        $this->assertContains($custB['payload']['id'], $namesB);
        $this->assertNotContains($custA['payload']['id'], $namesB);

        // A'nın seq akışı (delta) da B'nin değişikliklerini içermez: A'nın current_seq'i yalnız kendi
        // tek olayını sayar (B'nin push'u A'nın sayacını ilerletmez — tenant başına monoton).
        $this->assertSame(1, $snapB->json('current_seq'));
        $snapA = $this->pullSince($tokenA, 0);
        $this->assertSame(1, $snapA->json('current_seq'));
    }

    /**
     * DENETİM UÇLARI (2026-12-01): özet, kova ve satır uçları başka bayinin satırını ne sayar ne
     * listeler ne döndürür. Satır ucu kimliği GÖVDEDEN alır; kimliği bilen saldırgan bile
     * öteki bayinin satırını çekemez (RLS + açık `tenant_id` koşulu).
     */
    #[Test]
    public function sync_denetim_uclari_baska_bayinin_satirini_saymaz_listelemez_dondurmez(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $custB = $this->customerUpsert(['name' => 'B Müşterisi']);
        $this->pushEvents($this->tokenFor($b['patron']), [$custB])->assertOk();
        $idB = (string) $custB['payload']['id'];

        $this->asToken($tokenA)->getJson('/api/v1/sync/denetim')
            ->assertOk()->assertJsonPath('tipler.customer', []);
        $this->asToken($tokenA)->getJson('/api/v1/sync/denetim/kova?tip=customer&kova='.substr($idB, -1))
            ->assertOk()->assertJsonPath('satirlar', []);
        $this->asToken($tokenA)->postJson('/api/v1/sync/denetim/satirlar', ['tip' => 'customer', 'ids' => [$idB]])
            ->assertOk()->assertJsonPath('satirlar', []);
    }

    #[Test]
    public function oto_rota_baska_bayinin_siparisini_siralamaya_almaz(): void
    {
        // Matris satırı: `api.orders.auto-route`. B'nin sipariş kimliği A'nın isteğine konsa
        // bile RLS onu görünmez kılar → sıraya girmez, varlığı da sızmaz (yanıt yalnız A'nın
        // kimliklerini içerir). Kontör de yalnız A'nın bayisinden düşer.
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        $custA = $this->customerUpsert(['name' => 'A Müşterisi']);
        $orderA = $this->orderCreated([$this->line()], ['customer_id' => $custA['payload']['id']]);
        $this->pushEvents($tokenA, [$custA, $orderA])->assertOk();

        $custB = $this->customerUpsert(['name' => 'B Müşterisi']);
        $orderB = $this->orderCreated([$this->line()], ['customer_id' => $custB['payload']['id']]);
        $this->pushEvents($tokenB, [$custB, $orderB])->assertOk();

        $this->asOwner(fn () => Tenant::query()
            ->whereKey($a['tenant']->id)->update(['route_credits' => 3]));

        $yanit = $this->asToken($tokenA)->postJson('/api/v1/orders/auto-route', [
            'order_ids' => [$orderA['payload']['order']['id'], $orderB['payload']['order']['id']],
        ]);

        $yanit->assertOk();
        $this->assertSame([$orderA['payload']['order']['id']], $yanit->json('order'));

        // B'nin bayisinin kontörü A'nın işleminden ETKİLENMEZ.
        $bKontor = $this->asOwner(fn () => Tenant::query()
            ->whereKey($b['tenant']->id)->value('route_credits'));
        $this->assertSame(0, (int) $bKontor);
    }

    #[Test]
    public function yol_cizgisi_baska_bayinin_siparisinin_konumunu_cizgiye_katmaz(): void
    {
        // Matris satırı: `api.rota.cizgi`. B'nin sipariş kimliği A'nın isteğine konsa bile RLS onu
        // görünmez kılar → B'nin müşterisinin KAPISI ne Google'a gider ne yanıttaki `duraklar`a
        // girer (bir sipariş kimliği bilmek, o bayinin müşterisinin adresini sızdırmamalı).
        config()->set('rota.surucu', 'google');
        config()->set('rota.google.api_key', 'test-anahtari');
        Http::fake(['routes.googleapis.com/*' => Http::response([
            'routes' => [['polyline' => ['encodedPolyline' => '_p~iF~ps|U_ulLnnqC_mqNvxq`@']]],
        ])]);

        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        $siparis = function (string $token, string $ad, float $lat, float $lng): string {
            $musteriId = (string) Str::uuid7();
            $siparisId = (string) Str::uuid7();
            $this->pushEvents($token, [
                $this->customerUpsert(['id' => $musteriId, 'name' => $ad]),
                $this->event('customer_address', 'upsert', [
                    'id' => (string) Str::uuid7(),
                    'customer_id' => $musteriId,
                    'address_text' => $ad.' Sk.',
                    'lat' => $lat,
                    'lng' => $lng,
                    'is_primary' => true,
                ]),
                $this->orderCreated([$this->line()], ['id' => $siparisId, 'customer_id' => $musteriId]),
            ])->assertOk();

            return $siparisId;
        };
        $a1 = $siparis($tokenA, 'A Bir', 36.90, 30.70);
        $a2 = $siparis($tokenA, 'A İki', 36.88, 30.72);
        $b1 = $siparis($tokenB, 'B Gizli', 41.01, 28.97);

        $yanit = $this->asToken($tokenA)->postJson('/api/v1/rota/cizgi', ['order_ids' => [$a1, $b1, $a2]]);

        $yanit->assertOk();
        $this->assertSame([[36.9, 30.7], [36.88, 30.72]], $yanit->json('duraklar'));
        Http::assertSent(fn ($istek) => ! str_contains(json_encode($istek->data()) ?: '', '41.01'));
    }

    #[Test]
    public function geocode_kiraci_verisi_tasimaz_ve_kotayi_paylastirmaz(): void
    {
        // Matris satırı: `api.geocode.search`. Bu uç noktanın taşıdığı veri KİRACIYA AİT DEĞİLDİR
        // (serbest adres metni → kamuya açık koordinat); sızacak bir satır yoktur. İzolasyonun
        // burada anlamlı karşılığı İKİ tanedir ve ikisi de sınanır:
        //  1. Uç nokta kiracıya ait hiçbir kimliği KABUL ETMEZ (ad/telefon/müşteri kimliği
        //     doğrulamadan geçmez, sağlayıcıya taşınamaz — kırmızı çizgi #4).
        //  2. Kota kiracı başınadır: A'nın günlük hakkını tüketmesi B'yi KİLİTLEMEZ. Aksi halde
        //     tek bozuk istemci bütün bayilerin özelliğini kapatırdı.
        config()->set('geocoding.driver', 'yandex');
        config()->set('geocoding.yandex.api_key', 'test-anahtar');
        config()->set('geocoding.daily_limit', 1);
        Http::fake(['geocode-maps.yandex.ru/*' => Http::response([
            'response' => ['GeoObjectCollection' => ['featureMember' => []]],
        ])]);

        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        $this->asToken($tokenA)->postJson('/api/v1/geocode', [
            'query' => 'Izolasyon Sk. no:'.Str::uuid(),
        ])->assertOk();

        // A hakkını bitirdi.
        $this->asToken($tokenA)->postJson('/api/v1/geocode', [
            'query' => 'Izolasyon Sk. no:'.Str::uuid(),
        ])->assertStatus(429);

        // B'nin hakkı ETKİLENMEDİ.
        $this->asToken($tokenB)->postJson('/api/v1/geocode', [
            'query' => 'Izolasyon Sk. no:'.Str::uuid(),
        ])->assertOk();
    }

    #[Test]
    public function harita_karosu_kiraci_verisi_tasimaz_ve_siniri_paylastirmaz(): void
    {
        // Matris satırı: `api.harita.karo`. Taşıdığı veri KİRACIYA AİT DEĞİLDİR (kamuya açık
        // harita görseli) ve önbellek bilerek ortaktır. İzolasyonun anlamlı karşılığı: A'nın
        // hız sınırını tüketmesi B'nin haritasını BOŞALTMAZ.
        Storage::fake('local');
        config()->set('harita.carto_key', 'test-anahtari');
        config()->set('harita.dakika_limit', 1);
        Http::fake(['*.basemaps.cartocdn.com/*' => Http::response('png', 200)]);

        $tokenA = $this->tokenFor($this->makeTenant('a')['patron']);
        $tokenB = $this->tokenFor($this->makeTenant('b')['patron']);

        $this->asToken($tokenA)->get('/api/v1/harita/karo/light_all/5/10/12.png')->assertOk();
        $this->asToken($tokenA)->get('/api/v1/harita/karo/light_all/5/10/13.png')->assertStatus(429);

        $this->asToken($tokenB)->get('/api/v1/harita/karo/light_all/5/10/12.png')->assertOk();
    }

    #[Test]
    public function canli_konum_listesi_baska_bayinin_kuryesini_gostermez(): void
    {
        // Matris satırları: `api.locations.heartbeat` + `api.locations.live`. Her iki bayinin
        // kuryesi de kalp atışı gönderir; A'nın patronu YALNIZ kendi kuryesini görmelidir.
        // Bu uç noktada sızıntı en ağır KVKK ihlali olurdu: başka bir işletmenin çalışanının
        // anlık konumu.
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');

        $this->asToken($this->tokenFor($a['kurye']))->postJson('/api/v1/locations/heartbeat', [
            'lat' => 36.9125, 'lng' => 30.6689,
        ])->assertNoContent();

        $this->asToken($this->tokenFor($b['kurye']))->postJson('/api/v1/locations/heartbeat', [
            'lat' => 41.0082, 'lng' => 28.9784,
        ])->assertNoContent();

        $yanit = $this->asToken($this->tokenFor($a['patron']))->getJson('/api/v1/locations/live');

        $yanit->assertOk();
        $ids = collect($yanit->json('locations'))->pluck('user_id')->all();
        $this->assertSame([$a['kurye']->id], $ids, 'A yalnız kendi kuryesini görmeli.');

        // B'nin kullanıcı kimliği ve koordinatı yanıtın HİÇBİR yerinde geçmez.
        $govde = $yanit->getContent();
        $this->assertIsString($govde);
        $this->assertStringNotContainsString($b['kurye']->id, $govde);
        $this->assertStringNotContainsString('28.9784', $govde);
    }

    #[Test]
    public function baska_bayinin_kuryesinin_giris_bilgileri_degistirilemez(): void
    {
        // Matris satırı: `api.team.credentials` (2026-08-04). Bu uç noktada sızıntı, kiracı
        // izolasyonunun EN AĞIR biçimidir: A'nın patronu B'nin kuryesinin parolasını
        // değiştirebilseydi, B'nin hesabını ele geçirir ve B'nin bütün iş verisine erişirdi.
        // RLS zaten satırı gizler; test bunun 404'e çevrildiğini ve parolanın DEĞİŞMEDİĞİNİ
        // kanıtlar ("bulunamadı" cevabı, "denendi ama olmadı" ile karıştırılmamalı).
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');

        $eskiHash = $this->asOwner(fn () => User::query()->findOrFail($b['kurye']->id)->password);

        $this->asToken($this->tokenFor($a['patron']))
            ->patchJson("/api/v1/team/{$b['kurye']->id}/credentials", ['password' => 'yeni1234'])
            ->assertNotFound();

        $this->assertSame(
            $eskiHash,
            $this->asOwner(fn () => User::query()->findOrFail($b['kurye']->id)->password),
            'B kuryesinin parolası A tarafından değiştirilememeli.'
        );

        // Kullanıcı adı da aynı kapıya tabidir; ayrıca B'nin adı A'nın tekillik kontrolüne
        // takılmamalı (tekillik BAYİ İÇİNDEDİR — aynı ad iki bayide meşrudur).
        $this->asToken($this->tokenFor($a['patron']))
            ->patchJson("/api/v1/team/{$b['kurye']->id}/credentials", ['username' => 'devralindi'])
            ->assertNotFound();
    }

    #[Test]
    public function parola_dogrulama_yalniz_oturumdaki_kullaniciya_sorulur(): void
    {
        // Matris satırı: `api.auth.parola-dogrula` (2026-08-18). Uç nokta gövdeden KULLANICI ADI
        // ALMAZ ve bu, kiracı izolasyonunun kendisidir: alsaydı A'nın kuryesi kendi geçerli
        // token'ıyla B'nin patronunun parolasını deneyebilirdi — kimliği doğrulanmış, hız sınırı
        // dışında hiçbir engeli olmayan bir kaba kuvvet yüzeyi.
        //
        // "Gövdede kullanıcı adı yok" bir KOD DETAYIDIR; bu test onu DAVRANIŞA çevirir: fazladan
        // alan gönderilse bile doğrulanan parola HER ZAMAN oturumun sahibinindir.
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');

        // B'nin patronuna FARKLI bir parola verilir ki "yanlışlıkla doğru" olmasın.
        $this->asOwner(function () use ($b) {
            $u = User::query()->findOrFail($b['patron']->id);
            $u->password = Hash::make('bninParolasi9');
            $u->save();
        });

        // A'nın kuryesi, B'nin parolasını kendi oturumundan denerse: doğrulama A'nın kuryesine
        // sorulur ve BAŞARISIZ olur — B'nin parolası doğru olsa bile.
        $this->asToken($this->tokenFor($a['kurye']))
            ->postJson('/api/v1/auth/parola-dogrula', [
                'password' => 'bninParolasi9',
                'username' => 'patron',      // görmezden gelinmeli
                'user_id' => $b['patron']->id, // görmezden gelinmeli
            ])
            ->assertStatus(422);

        // Kendi parolası ise geçer — uç noktanın çalıştığı da kanıtlanmalı, yoksa yukarıdaki
        // 422 "her şeye 422 dönüyor" olabilirdi.
        $this->asToken($this->tokenFor($a['kurye']))
            ->postJson('/api/v1/auth/parola-dogrula', ['password' => 'password'])
            ->assertOk()
            ->assertJsonPath('ok', true);
    }

    #[Test]
    public function sync_push_baska_bayinin_customer_idsine_siparis_baglayamaz(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        // A bir müşteri oluşturur.
        $custA = $this->customerUpsert(['name' => 'A Müşterisi']);
        $this->pushEvents($tokenA, [$custA])->assertOk();
        $aCustomerId = $custA['payload']['id'];

        // B, A'nın customer_id'sine sipariş bağlamayı dener → RLS önden reddeder (FK zehirlenmez).
        $order = $this->orderCreated([$this->line()], ['customer_id' => $aCustomerId]);
        $response = $this->pushEvents($tokenB, [$order]);
        $response->assertOk();
        $this->assertSame('rejected', $response->json('results.0.status'));

        // B'de hiç sipariş oluşmadı; A'nın müşterisi B için görünmez kaldı.
        $snapB = $this->pullSince($tokenB, 0);
        $this->assertCount(0, $snapB->json('entities.order'));
        $this->assertCount(0, $snapB->json('entities.customer'));
    }

    #[Test]
    public function sync_push_baska_bayinin_order_idsine_satir_ekleyemez_veya_teslim_edemez(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        $orderA = $this->orderCreated([$this->line()]);
        $this->pushEvents($tokenA, [$orderA])->assertOk();
        $orderAId = $orderA['payload']['order']['id'];

        // B, A'nın order_id'sine satır eklemeyi dener — RLS altında Order::find() A'nın satırını
        // hiç göremez (bulunamadı → reddedilir), B'nin bağlamında sipariş "yok" sayılır.
        $lineAdd = $this->event('order', 'line_added', ['order_id' => $orderAId, 'line' => $this->line()]);
        $this->pushEvents($tokenB, [$lineAdd])
            ->assertJsonPath('results.0.status', 'rejected');

        // B, A'nın siparişini teslim etmeyi dener.
        $deliver = $this->event('order', 'delivered', ['order_id' => $orderAId, 'payment_type' => 'nakit']);
        $this->pushEvents($tokenB, [$deliver])
            ->assertJsonPath('results.0.status', 'rejected');

        // A'nın siparişi hiç değişmedi: hâlâ tek satır, hâlâ 'open'.
        $lineCount = $this->asOwner(fn () => OrderLine::query()->where('order_id', $orderAId)->count());
        $this->assertSame(1, $lineCount);
        $status = $this->asOwner(fn () => Order::query()->find($orderAId)?->status);
        $this->assertSame('open', $status);
    }

    #[Test]
    public function sync_push_ledger_baska_bayinin_customer_idsine_kayit_ekleyemez(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        $custA = $this->customerUpsert(['name' => 'A Müşterisi']);
        $this->pushEvents($tokenA, [$custA])->assertOk();
        $aCustomerId = $custA['payload']['id'];

        // B, A'nın customer_id'sine defter kaydı düşmeyi dener → reddedilir, A'nın bakiyesi etkilenmez.
        $ledger = $this->ledgerEntry(['customer_id' => $aCustomerId, 'amount_kurus' => 50000]);
        $this->pushEvents($tokenB, [$ledger])
            ->assertJsonPath('results.0.status', 'rejected');

        $balance = $this->asOwner(fn () => Customer::query()->find($aCustomerId)?->balance_kurus);
        $this->assertSame(0, $balance, 'B\'nin denemesi A\'nın bakiyesini etkilememeli.');
        $entryCount = $this->asOwner(fn () => LedgerEntry::query()->where('customer_id', $aCustomerId)->count());
        $this->assertSame(0, $entryCount);
    }

    #[Test]
    public function sync_delta_ic_ice_pushlarda_diger_bayinin_degisikligini_asla_gostermez(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        // A ve B sırayla, iç içe (interleaved) birden fazla olay push eder.
        $this->pushEvents($tokenA, [$this->customerUpsert(['name' => 'A1'])])->assertJsonPath('current_seq', 1);
        $this->pushEvents($tokenB, [$this->customerUpsert(['name' => 'B1'])])->assertJsonPath('current_seq', 1);
        $this->pushEvents($tokenA, [$this->customerUpsert(['name' => 'A2'])])->assertJsonPath('current_seq', 2);
        $this->pushEvents($tokenB, [$this->customerUpsert(['name' => 'B2'])])->assertJsonPath('current_seq', 2);

        // A'nın since=0 delta'sı yalnız kendi iki değişikliğini içerir; B'ninkiler hiç görünmez.
        $deltaA = $this->pullSince($tokenA, 0);
        $namesA = collect($deltaA->json('entities.customer'))->pluck('name')->all();
        sort($namesA);
        $this->assertSame(['A1', 'A2'], $namesA);

        $deltaB = $this->pullSince($tokenB, 1);
        $namesB = collect($deltaB->json('changes'))->pluck('payload.name')->all();
        $this->assertSame(['B2'], $namesB, 'B\'nin delta akışına A\'nın olayları asla karışmamalı.');
    }

    #[Test]
    public function sync_push_siparis_satirinda_baska_bayinin_product_idsine_referans_veremez(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        $prodA = $this->event('product', 'upsert', [
            'id' => (string) Str::uuid7(), 'name' => 'A Ürünü', 'unit_price_kurus' => 1000,
        ]);
        $this->pushEvents($tokenA, [$prodA])->assertOk();
        $aProductId = $prodA['payload']['id'];

        // B, siparişinde A'nın product_id'sine referans vermeyi dener → reddedilir.
        $order = $this->orderCreated([$this->line(['product_id' => $aProductId])]);
        $response = $this->pushEvents($tokenB, [$order]);
        $response->assertJsonPath('results.0.status', 'rejected');

        // B'de hiç sipariş oluşmadı; A'nın ürünü A'da hâlâ tek başına duruyor.
        $snapB = $this->pullSince($tokenB, 0);
        $this->assertCount(0, $snapB->json('entities.order'));
        $productCount = $this->asOwner(fn () => Product::query()->count());
        $this->assertSame(1, $productCount, 'A\'nın ürünü B\'nin denemesinden etkilenmemeli.');
    }

    #[Test]
    public function sync_push_ledger_related_order_idsinde_baska_bayinin_siparisine_referans_veremez(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        $orderA = $this->orderCreated([$this->line()]);
        $this->pushEvents($tokenA, [$orderA])->assertOk();
        $aOrderId = $orderA['payload']['order']['id'];

        // B, defter kaydında A'nın order_id'sini related_order_id olarak vermeyi dener → reddedilir.
        $ledger = $this->ledgerEntry(['related_order_id' => $aOrderId, 'customer_id' => null]);
        $response = $this->pushEvents($tokenB, [$ledger]);
        $response->assertJsonPath('results.0.status', 'rejected');

        $entryCount = $this->asOwner(fn () => LedgerEntry::query()->count());
        $this->assertSame(0, $entryCount, 'B için hiçbir defter kaydı oluşmamalı.');
    }

    #[Test]
    public function sync_push_ledger_reverses_entry_idsinde_baska_bayinin_kaydina_referans_veremez(): void
    {
        // Ters kayıt yalnız AYNI bayinin bir defter satırını düzeltebilir (bileşik self-FK + app kontrolü).
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);
        $tokenB = $this->tokenFor($b['patron']);

        $custA = $this->customerUpsert(['name' => 'A Müşterisi']);
        $this->pushEvents($tokenA, [$custA])->assertOk();
        $entryA = $this->ledgerEntry(['customer_id' => $custA['payload']['id'], 'entry_type' => 'debit', 'amount_kurus' => 5000]);
        $this->pushEvents($tokenA, [$entryA])->assertJsonPath('results.0.status', 'applied');
        $aEntryId = $entryA['payload']['id'];

        // B, kendi correction'ında A'nın entry'sini reverses_entry_id olarak vermeyi dener → reddedilir.
        $custB = $this->customerUpsert(['name' => 'B Müşterisi']);
        $this->pushEvents($tokenB, [$custB])->assertOk();
        $this->pushEvents($tokenB, [$this->ledgerEntry([
            'customer_id' => $custB['payload']['id'], 'entry_type' => 'correction',
            'amount_kurus' => -5000, 'reverses_entry_id' => $aEntryId,
        ])])->assertJsonPath('results.0.status', 'rejected');

        $bCount = $this->asOwner(fn () => LedgerEntry::query()->where('customer_id', $custB['payload']['id'])->count());
        $this->assertSame(0, $bCount, 'B için hiçbir düzeltme kaydı oluşmamalı.');
    }

    #[Test]
    public function sync_push_siparisi_baska_bayinin_kullanicisina_atayamaz(): void
    {
        // FAZ 4: assigned_user_id yazımdan önce RLS kapsamında doğrulanır — B, kendi siparişini
        // A'nın kullanıcısına atayamaz (kırmızı çizgi #1).
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenB = $this->tokenFor($b['patron']);

        $orderB = $this->orderCreated([$this->line()]);
        $this->pushEvents($tokenB, [$orderB])->assertOk();
        $orderBId = $orderB['payload']['order']['id'];

        // B, siparişini A'nın kuryesine atamayı dener → reddedilir.
        $this->pushEvents($tokenB, [$this->orderEvent('assigned', [
            'order_id' => $orderBId, 'assigned_user_id' => $a['kurye']->id,
        ])])->assertJsonPath('results.0.status', 'rejected');

        $assigned = $this->asOwner(fn () => Order::query()->find($orderBId)->assigned_user_id);
        $this->assertNull($assigned, 'B\'nin siparişi A\'nın kullanıcısına atanmamalı.');
    }

    #[Test]
    public function sync_push_kasa_devrini_baska_bayinin_kullanicisina_baglayamaz(): void
    {
        // FAZ 4: cash_handover from_user_id / to_user_id yazımdan önce RLS kapsamında doğrulanır.
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenB = $this->tokenFor($b['patron']);

        // B, from_user_id = A'nın kuryesi ile kasa devri dener → reddedilir.
        $this->pushEvents($tokenB, [$this->cashHandover([
            'from_user_id' => $a['kurye']->id, 'counted_cash_kurus' => 5000, 'expected_cash_kurus' => 5000,
        ])])->assertJsonPath('results.0.status', 'rejected');

        // to_user_id = A'nın patronu (from geçerli B kuryesi) ile de reddedilir.
        $this->pushEvents($tokenB, [$this->cashHandover([
            'from_user_id' => $b['kurye']->id, 'to_user_id' => $a['patron']->id,
            'counted_cash_kurus' => 5000, 'expected_cash_kurus' => 5000,
        ])])->assertJsonPath('results.0.status', 'rejected');

        $count = $this->asOwner(fn () => CashHandover::query()->count());
        $this->assertSame(0, $count, 'B için hiçbir kasa devri oluşmamalı.');
    }

    #[Test]
    public function sync_push_ledger_collected_by_baska_bayinin_kullanicisi_olamaz(): void
    {
        // FAZ 4: collected_by_user_id yazımdan önce RLS kapsamında doğrulanır (nakit atfı sızmaz).
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenB = $this->tokenFor($b['patron']);

        $custB = $this->customerUpsert(['name' => 'B Müşterisi']);
        $this->pushEvents($tokenB, [$custB])->assertOk();

        $this->pushEvents($tokenB, [$this->ledgerEntry([
            'customer_id' => $custB['payload']['id'], 'entry_type' => 'payment', 'amount_kurus' => -5000,
            'payment_type' => 'nakit', 'collected_by_user_id' => $a['kurye']->id,
        ])])->assertJsonPath('results.0.status', 'rejected');

        $count = $this->asOwner(fn () => LedgerEntry::query()->where('customer_id', $custB['payload']['id'])->count());
        $this->assertSame(0, $count, 'B için hiçbir defter kaydı oluşmamalı (cross-tenant collected_by reddi).');
    }

    /*
     * WEB YÜZEYİ — bayinin hesap paneli (`site.hesap`, 2026-08-04).
     *
     * Matristeki ilk TARAYICI route'u: yukarıdakilerin hepsi bearer token'lı API uçları, bu ise
     * oturum çerezli bir Livewire ekranı. Kimlik farklı taşınıyor ama kural aynı ve bu yüzden
     * matrise girmesi ZORUNLU: `tenant` middleware'i taşıyan her route izolasyon kanıtı almalı
     * (RouteCoverageGuardTest bunu build'de zorluyor — bu iki test o yüzden birlikte yazıldı).
     *
     * Tehdit modeli burada API'dekinden FARKLI: saldırgan bir id'yi URL'e koyamaz (route parametre
     * almaz), ama Livewire bileşeninin PUBLIC ÖZELLİĞİNİ istemciden değiştirmeyi deneyebilir.
     * `$bayiId` bu yüzden `#[Locked]` ve iki test bunu iki ayrı yönden kanıtlıyor.
     */

    #[Test]
    public function hesap_paneli_baska_bayinin_kimligine_gecirilemez(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');

        session(['subscription_tenant_id' => $a['tenant']->id]);

        // Sınıf adı bu Livewire sürümünde `Livewire\Exceptions\...` DEĞİL; yanlış namespace ile
        // yazılan bir beklenti "Class does not exist" hatasına düşer ve test SESSİZCE hiç koşmaz
        // (bu vardiyada `SiteHesapTest`te tam bu yaşandı — kırmızı çizgi #1'i koruyan iki test
        // aylarca koşmuş gibi görünüp hiç koşmamıştı). Tam yol o yüzden burada yazılı.
        $this->expectException(CannotUpdateLockedPropertyException::class);

        // B'nin GERÇEK, geçerli tenant id'si — ama `#[Locked]` istemcinin onu yazmasını reddeder.
        Livewire::actingAs($a['patron'], 'web')
            ->test(Hesap::class)
            ->set('bayiId', $b['tenant']->id);
    }

    #[Test]
    public function hesap_paneli_yalnizca_kendi_bayisinin_verisini_gosterir(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');

        session(['subscription_tenant_id' => $a['tenant']->id]);

        Livewire::actingAs($a['patron'], 'web')
            ->test(Hesap::class)
            ->assertSet('bayiId', $a['tenant']->id)
            ->assertSee($a['tenant']->name)
            ->assertDontSee($b['tenant']->name);
    }
}
