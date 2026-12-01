<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * SENKRON DÖNEMİNİ YENİLE (2026-12-02) — yedek dönüşü ya da veritabanı onarımı SONRASI koşulur.
 *
 * Telefonlar bir sonraki senkron turunda dönemin değiştiğini görür ve o turda tam denetim yapar:
 * sunucuda olmayan ama telefonda duran kayıtlar yeniden gönderilir, sunucuda olup telefonda
 * olmayanlar iner (bkz. `SenkronDenetimi`, mobil `sync_denetim.dart`). Hiçbir şey silinmez.
 *
 * Komut unutulsa da telefon geri dönüşü çoğu zaman kendisi fark eder (sunucunun sayacı telefonun
 * bildiğinin gerisindeyse). Komut, sayacın gerilemediği onarımlar için ve beklemeyi sıfırlamak
 * için vardır.
 *
 * `pgsql_owner`: konsoldan koşar, RLS kiracı değişkeni kurulu değildir (RotaKontoruYenile ile
 * aynı gerekçe).
 */
class SenkronDonemiYenile extends Command
{
    protected $signature = 'sipario:senkron-donemi-yenile
                            {bayi? : Bayi kimliği (uuid)}
                            {--hepsi : Bütün bayilerin dönemini yenile}';

    protected $description = 'Yedek dönüşü/onarım sonrası telefonların tam denetim yapması için senkron dönemini yeniler';

    public function handle(): int
    {
        $bayi = $this->argument('bayi');
        $hepsi = (bool) $this->option('hepsi');
        if (($bayi === null) === ! $hepsi) {
            $this->error('Ya bir bayi kimliği ya da --hepsi verin (ikisi birden değil).');

            return self::INVALID;
        }
        if ($bayi !== null && ! Str::isUuid((string) $bayi)) {
            $this->error('Bayi kimliği uuid olmalı.');

            return self::INVALID;
        }

        $sorgu = DB::connection('pgsql_owner')->table('tenant_sync_state');
        if (! $hepsi) {
            $sorgu->where('tenant_id', (string) $bayi);
        }
        $adet = $sorgu->update(['epoch' => DB::raw('gen_random_uuid()'), 'updated_at' => now()]);

        $this->info("{$adet} bayinin senkron dönemi yenilendi. Telefonlar bir sonraki turda tam denetim yapacak.");

        return self::SUCCESS;
    }
}
