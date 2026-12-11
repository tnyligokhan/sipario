<?php

namespace Tests\Feature;

use App\Models\Tenant;
use App\Support\Provisioning;
use Illuminate\Support\Facades\DB;
use PHPUnit\Framework\Attributes\Test;
use Tests\ApiTestCase;

/**
 * `sipario:demo-bayi` — sentetik bayiyi gerçekçi demo verisiyle yeniden kurar (2026-12-11).
 * İş verisini SİLDİĞİ için kapıları burada kilitlenir: yalnız izinli kod, yalnız onayla,
 * başka bayiye dokunmaz, patron hesabı korunur.
 */
class DemoBayiDoldurTest extends ApiTestCase
{
    #[Test]
    public function izinli_olmayan_kod_ve_onaysiz_cagri_reddedilir(): void
    {
        $this->artisan('sipario:demo-bayi', ['kod' => 'gercek-bayi', '--onay' => 'gercek-bayi'])
            ->assertExitCode(2);
        $this->artisan('sipario:demo-bayi', ['kod' => 'yuk-testi-bayi'])->assertExitCode(2);
    }

    #[Test]
    public function bayi_yeniden_kurulur_patron_korunur_baska_bayi_etkilenmez(): void
    {
        $yuk = $this->makeTenant('yuk');
        $diger = $this->makeTenant('diger');
        Provisioning::asOwner(fn () => Tenant::query()->whereKey($yuk['tenant']->id)
            ->update(['slug' => 'yuk-testi-bayi']));
        $digerMusteri = $this->asOwner(fn () => DB::table('customers')
            ->where('tenant_id', $diger['tenant']->id)->count());

        $this->artisan('sipario:demo-bayi', ['kod' => 'yuk-testi-bayi', '--onay' => 'yuk-testi-bayi'])
            ->assertExitCode(0);

        $say = fn (string $tablo, string $bayi) => $this->asOwner(
            fn () => DB::table($tablo)->where('tenant_id', $bayi)->count());
        $b = $yuk['tenant']->id;
        $this->assertSame(1200, $say('customers', $b));
        $this->assertGreaterThan(1500, $say('orders', $b));
        $this->assertGreaterThan(0, $say('day_closings', $b));
        $this->assertGreaterThan(0, $this->asOwner(fn () => DB::table('ledger_entries')
            ->where('tenant_id', $b)->where('entry_type', 'expense')->whereNotNull('category')->count()),
            'giderler kategori taşır');
        $this->assertTrue($this->asOwner(fn () => DB::table('users')
            ->where('id', $yuk['patron']->id)->exists()), 'patron hesabı korunur');
        $this->assertSame(3, $this->asOwner(fn () => DB::table('users')->where('tenant_id', $b)
            ->where('role', 'kurye')->count()));
        $this->assertSame($digerMusteri, $say('customers', $diger['tenant']->id), 'başka bayi etkilenmez');

        // Bakiye önbelleği defterle tutarlı.
        $tutarsiz = $this->asOwner(fn () => DB::selectOne(
            'SELECT count(*) AS n FROM customers c WHERE c.tenant_id = ? AND c.balance_kurus <> '
            .'(SELECT COALESCE(SUM(amount_kurus), 0) FROM ledger_entries e WHERE e.customer_id = c.id)', [$b]));
        $this->assertSame(0, (int) $tutarsiz->n);
    }
}
