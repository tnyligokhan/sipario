<?php

namespace App\Console\Commands;

use App\Support\Provisioning;
use Database\Seeders\Demo\GercekciBayi;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * DEMO BAYİSİNİ GERÇEKÇİ VERİYLE YENİDEN KURAR (2026-12-11) — yük testi bayisi demoya döndü.
 *
 * ⚠️ BAYİNİN İŞ VERİSİNİ SİLER (müşteri, sipariş, defter, kapanış, arama, ürün) ve yeniden
 * üretir. Bu yüzden yalnız [IZINLI] listesindeki SENTETİK bayilerde çalışır ve kodun
 * `--onay` ile bir kez daha yazılmasını ister. Gerçek bir bayinin kodu listeye eklenmez.
 *
 * Patron hesabı korunur (giriş bilgisi değişmez); diğer kullanıcılar yeniden kurulur. Bitince
 * senkron dönemi yenilenir. Telefondaki eski kopya YEREL veridir: uygulama verisi temizlenip
 * yeniden giriş yapılmalıdır — yoksa denetim, sunucuda artık olmayan eski müşterileri geri
 * yüklemeye çalışır.
 */
class DemoBayiDoldur extends Command
{
    /** Yalnız bu SENTETİK bayiler yeniden kurulabilir. */
    private const IZINLI = ['yuk-testi-bayi'];

    protected $signature = 'sipario:demo-bayi
                            {kod : Bayinin firma kodu}
                            {--onay= : Onay için firma kodunu bir kez daha yazın}';

    protected $description = 'Sentetik test bayisini gerçekçi demo verisiyle yeniden kurar (iş verisini siler)';

    public function handle(): int
    {
        $kod = (string) $this->argument('kod');
        if (! in_array($kod, self::IZINLI, true)) {
            $this->error("{$kod} yeniden kurulabilir bayiler listesinde değil.");

            return self::INVALID;
        }
        if ($this->option('onay') !== $kod) {
            $this->error('Onay için --onay='.$kod.' verin. Bu işlem bayinin iş verisini siler.');

            return self::INVALID;
        }

        $sonuc = Provisioning::asOwner(fn () => DB::transaction(function () use ($kod) {
            $bayi = DB::table('tenants')->where('slug', $kod)->first();
            if ($bayi === null) {
                return null;
            }
            $patron = DB::table('users')->where('tenant_id', $bayi->id)->where('role', 'patron')
                ->orderBy('created_at')->first();
            if ($patron === null) {
                return null;
            }
            $this->temizle($bayi->id, $patron->id);

            return (new GercekciBayi($bayi->id))->kur($patron->id) + ['bayi' => $bayi->id];
        }));

        if ($sonuc === null) {
            $this->error('Bayi ya da patron hesabı bulunamadı.');

            return self::FAILURE;
        }
        $this->call('sipario:senkron-donemi-yenile', ['bayi' => $sonuc['bayi']]);
        $this->info(sprintf(
            '%s yeniden kuruldu: %d müşteri, %d sipariş, %d ürün, %d kurye. Telefonda uygulama verisini temizleyip yeniden giriş yapın.',
            $kod, $sonuc['musteri'], $sonuc['siparis'], $sonuc['urun'], $sonuc['kurye'],
        ));

        return self::SUCCESS;
    }

    /** Bayinin iş verisini yabancı anahtar sırasıyla siler; patron hesabı kalır. */
    private function temizle(string $bayi, string $patron): void
    {
        DB::table('day_closings')->where('tenant_id', $bayi)->update(['cash_handover_id' => null]);
        foreach ([
            'day_closings', 'cash_handovers', 'order_events', 'order_lines', 'ledger_entries', 'orders',
            'call_logs', 'customer_addresses', 'customer_phones', 'customers', 'products', 'exempt_numbers',
        ] as $tablo) {
            DB::table($tablo)->where('tenant_id', $bayi)->delete();
        }
        $digerleri = DB::table('users')->where('tenant_id', $bayi)->where('id', '!=', $patron)->pluck('id');
        foreach (['courier_locations', 'devices'] as $tablo) {
            if (Schema::hasTable($tablo) && Schema::hasColumn($tablo, 'user_id')) {
                DB::table($tablo)->whereIn('user_id', $digerleri)->delete();
            }
        }
        DB::table('users')->whereIn('id', $digerleri)->delete();
    }
}
