<?php

namespace Tests\Feature\Api;

use App\Models\Customer;
use Illuminate\Support\Facades\DB;
use PHPUnit\Framework\Attributes\Test;
use Tests\ApiTestCase;
use Tests\Feature\Api\Concerns\BuildsSyncEvents;

/**
 * BAYİ DAMGASI (2026-12-01, API 1.32.0) — telefonun gönderdiği olay hangi bayi adına yazıldıysa
 * yalnız o bayiye uygulanır.
 *
 * Arıza (test sunucusunda ölçüldü): telefon başka bayiyle giriş yapınca önceki bayinin kuyruğu
 * yeni oturumla geldi; sunucu tenant'ı oturumdan aldığı için müşteriler yanlış bayiye yazıldı.
 * Damga isteğe bağlıdır: eski istemci göndermez ve bugünkü yoldan geçer.
 */
class BayiDamgasiTest extends ApiTestCase
{
    use BuildsSyncEvents;

    #[Test]
    public function baska_bayinin_damgasini_tasiyan_olay_uygulanmaz_ve_islenmis_sayilmaz(): void
    {
        $a = $this->makeTenant('a');
        $b = $this->makeTenant('b');
        $tokenA = $this->tokenFor($a['patron']);

        $olay = $this->damgali($this->customerUpsert(['name' => 'B Müşterisi']), (string) $b['tenant']->id);
        $yanit = $this->pushEvents($tokenA, [$olay]);

        $yanit->assertOk();
        $yanit->assertJsonPath('results.0.status', 'rejected');
        $yanit->assertJsonPath('results.0.reason', 'wrong_tenant');
        $yanit->assertJsonPath('current_seq', 0);
        $this->assertSame(0, $this->asOwner(fn () => Customer::query()->count()));
        // İşlenmiş sayılmadı: sahibi bayiden geldiğinde 'duplicate' değil 'applied' dönmeli.
        $this->assertSame(0, $this->asOwner(fn () => DB::table('processed_events')->count()));

        $tokenB = $this->tokenFor($b['patron']);
        $this->pushEvents($tokenB, [$olay])->assertJsonPath('results.0.status', 'applied');
        $sahibi = $this->asOwner(fn () => Customer::query()->sole()->tenant_id);
        $this->assertSame((string) $b['tenant']->id, (string) $sahibi);
    }

    #[Test]
    public function kendi_damgasini_tasiyan_olay_uygulanir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        // Büyük harfli uuid de aynı bayidir: karşılaştırma harf duyarsız.
        $olay = $this->damgali($this->customerUpsert(), strtoupper((string) $a['tenant']->id));

        $this->pushEvents($token, [$olay])->assertJsonPath('results.0.status', 'applied');
    }

    #[Test]
    public function damgasiz_olay_bugunku_yoldan_uygulanir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $this->pushEvents($token, [$this->customerUpsert()])->assertJsonPath('results.0.status', 'applied');
    }

    #[Test]
    public function uuid_olmayan_damga_reddedilir_ve_partinin_gerisi_yazilir(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);

        $yanit = $this->pushEvents($token, [
            $this->damgali($this->customerUpsert(), 'bayi-a'),
            $this->customerUpsert(['name' => 'Geçerli']),
        ]);

        $yanit->assertJsonPath('results.0.status', 'rejected');
        $yanit->assertJsonPath('results.0.reason', 'invalid_tenant_id');
        $yanit->assertJsonPath('results.1.status', 'applied');
    }

    #[Test]
    public function pull_ve_push_yanitlari_oturumdaki_bayiyi_soyler(): void
    {
        $a = $this->makeTenant('a');
        $token = $this->tokenFor($a['patron']);
        $bayi = (string) $a['tenant']->id;

        $this->pushEvents($token, [$this->customerUpsert()])->assertJsonPath('tenant_id', $bayi);
        $this->pullSince($token, 0)->assertJsonPath('tenant_id', $bayi);
        $this->pullSince($token, 1)->assertJsonPath('tenant_id', $bayi);
    }

    /**
     * @param  array<string, mixed>  $olay
     * @return array<string, mixed>
     */
    private function damgali(array $olay, string $bayi): array
    {
        return $olay + ['tenant_id' => $bayi];
    }
}
