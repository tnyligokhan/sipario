<?php

namespace Tests\Feature\Api;

use App\Bildirim\PushOlayi;
use App\Jobs\PushGonderimi;
use App\Models\LedgerEntry;
use Illuminate\Support\Facades\Bus;
use PHPUnit\Framework\Attributes\Test;
use Tests\ApiTestCase;
use Tests\Feature\Api\Concerns\BuildsSyncEvents;

/**
 * GİDER ONAYI — `entry_type = 'expense_approval'` (kullanıcı isteği 2026-12-17: kuryenin girdiği
 * gideri işletme sahibi onaylasın, süreç bildirimle iletilsin).
 *
 * Onay bir beyandır, para değil: kasaya dokunmaz, yalnız yönetici verir, gider başına tektir.
 * Red mevcut gider iptalidir. Bildirimler: kuryenin gideri yöneticilere, sonuç harcayan kuryeye.
 */
class GiderOnayiTest extends ApiTestCase
{
    use BuildsSyncEvents;

    private const GIDER = 20000;

    /** Kurye kendi cebinden gider yazar; olayın kendisini döner. */
    private function kuryeGideri(string $kuryeToken, string $kuryeId): array
    {
        $gider = $this->ledgerEntry([
            'entry_type' => 'expense', 'amount_kurus' => self::GIDER,
            'payment_type' => 'nakit', 'collected_by_user_id' => $kuryeId, 'note' => 'Yakıt',
        ]);
        $this->pushEvents($kuryeToken, [$gider])->assertJsonPath('results.0.status', 'applied');

        return $gider;
    }

    private function onay(string $giderId): array
    {
        return $this->ledgerEntry([
            'entry_type' => 'expense_approval', 'amount_kurus' => 0, 'reverses_entry_id' => $giderId,
        ]);
    }

    #[Test]
    public function kuryenin_gideri_yoneticilere_onay_talebi_dogurur(): void
    {
        Bus::fake();
        $a = $this->makeTenant('a');
        $gider = $this->kuryeGideri($this->tokenFor($a['kurye']), $a['kurye']->id);

        Bus::assertDispatched(
            PushGonderimi::class,
            fn (PushGonderimi $is) => $is->olay === PushOlayi::GiderOnayTalebi
                && $is->varlikId === $gider['payload']['id']
                && $is->aliciUserId === null,
        );
    }

    #[Test]
    public function yoneticinin_yazdigi_gider_onay_talebi_dogurmaz(): void
    {
        Bus::fake();
        $a = $this->makeTenant('a');
        $this->pushEvents($this->tokenFor($a['patron']), [$this->ledgerEntry([
            'entry_type' => 'expense', 'amount_kurus' => self::GIDER,
            'payment_type' => 'nakit', 'collected_by_user_id' => $a['kurye']->id,
        ])])->assertJsonPath('results.0.status', 'applied');

        Bus::assertNotDispatched(
            PushGonderimi::class,
            fn (PushGonderimi $is) => $is->olay === PushOlayi::GiderOnayTalebi,
        );
    }

    #[Test]
    public function onay_kasaya_dokunmaz_ve_kuryeye_bildirilir(): void
    {
        Bus::fake();
        $a = $this->makeTenant('a');
        $gider = $this->kuryeGideri($this->tokenFor($a['kurye']), $a['kurye']->id);

        $this->pushEvents($this->tokenFor($a['patron']), [$this->onay($gider['payload']['id'])])
            ->assertJsonPath('results.0.status', 'applied');

        $kasa = $this->asOwner(fn () => (int) LedgerEntry::query()
            ->whereNotNull('payment_type')->sum('amount_kurus'));
        $this->assertSame(self::GIDER, $kasa, 'onay kasadaki rakamı değiştirmemeli');

        Bus::assertDispatched(
            PushGonderimi::class,
            fn (PushGonderimi $is) => $is->olay === PushOlayi::GiderOnaylandi
                && $is->aliciUserId === $a['kurye']->id,
        );
    }

    #[Test]
    public function kurye_onay_veremez(): void
    {
        $a = $this->makeTenant('a');
        $kuryeToken = $this->tokenFor($a['kurye']);
        $gider = $this->kuryeGideri($kuryeToken, $a['kurye']->id);

        $this->pushEvents($kuryeToken, [$this->onay($gider['payload']['id'])])
            ->assertJsonPath('results.0.status', 'rejected');
    }

    #[Test]
    public function ayni_gider_iki_kez_onaylanamaz(): void
    {
        $a = $this->makeTenant('a');
        $gider = $this->kuryeGideri($this->tokenFor($a['kurye']), $a['kurye']->id);
        $patron = $this->tokenFor($a['patron']);

        $this->pushEvents($patron, [$this->onay($gider['payload']['id'])])
            ->assertJsonPath('results.0.status', 'applied');
        $this->pushEvents($patron, [$this->onay($gider['payload']['id'])])
            ->assertJsonPath('results.0.status', 'rejected');
    }

    #[Test]
    public function onay_tutari_sifir_olmali_ve_kasaya_yazilamaz(): void
    {
        $a = $this->makeTenant('a');
        $gider = $this->kuryeGideri($this->tokenFor($a['kurye']), $a['kurye']->id);
        $patron = $this->tokenFor($a['patron']);

        $this->pushEvents($patron, [$this->ledgerEntry([
            'entry_type' => 'expense_approval', 'amount_kurus' => 100,
            'reverses_entry_id' => $gider['payload']['id'],
        ])])->assertJsonPath('results.0.status', 'rejected');
        $this->pushEvents($patron, [$this->ledgerEntry([
            'entry_type' => 'expense_approval', 'amount_kurus' => 0, 'payment_type' => 'nakit',
            'reverses_entry_id' => $gider['payload']['id'],
        ])])->assertJsonPath('results.0.status', 'rejected');
    }

    #[Test]
    public function iptal_edilmis_gider_onaylanamaz_ve_red_kuryeye_bildirilir(): void
    {
        Bus::fake();
        $a = $this->makeTenant('a');
        $gider = $this->kuryeGideri($this->tokenFor($a['kurye']), $a['kurye']->id);
        $patron = $this->tokenFor($a['patron']);

        $this->pushEvents($patron, [$this->ledgerEntry([
            'entry_type' => 'expense', 'amount_kurus' => -self::GIDER, 'payment_type' => 'nakit',
            'collected_by_user_id' => $a['kurye']->id, 'reverses_entry_id' => $gider['payload']['id'],
        ])])->assertJsonPath('results.0.status', 'applied');

        Bus::assertDispatched(
            PushGonderimi::class,
            fn (PushGonderimi $is) => $is->olay === PushOlayi::GiderReddedildi
                && $is->aliciUserId === $a['kurye']->id,
        );

        $this->pushEvents($patron, [$this->onay($gider['payload']['id'])])
            ->assertJsonPath('results.0.status', 'rejected');
    }
}
