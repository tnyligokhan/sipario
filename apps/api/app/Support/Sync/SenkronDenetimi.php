<?php

namespace App\Support\Sync;

use App\Models\CallLog;
use App\Models\Customer;
use App\Models\CustomerAddress;
use App\Models\CustomerPhone;
use App\Models\ExemptNumber;
use App\Models\Product;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;

/**
 * İKİ YÖNLÜ DENETİM — sunucu tarafı (2026-12-01, API 1.33.0).
 *
 * Telefon ile sunucu "aynı veriye sahip miyiz" sorusunu hiç sormuyordu. 13.11 yedek kaybında
 * 9.000 müşteri sunucudan gitti, telefonlarda duruyordu ve dört gün kimse görmedi; senkron yalnız
 * DEĞİŞİKLİK taşır, eksik bir durumu fark etmez. Denetim bu soruyu ucuz sorar:
 *
 *  1. ÖZET: tip başına, kimliğin SON hex karakterine göre 16 kova; her kovada satır sayısı ve
 *     `md5(id:damga:silindi, id sırasıyla)`. Son karakter, çünkü UUIDv7 kimlikler hep `01…` ile
 *     başlar ve ilk karaktere göre her şey tek kovaya düşerdi.
 *  2. KOVA: yalnız özeti uyuşmayan kovanın `[id, damga, silindi]` listesi istenir.
 *  3. SATIRLAR: telefonun eksik ya da eski bulduğu satırlar tam hâliyle (snapshot biçimi) iner.
 *
 * DAMGA = `updated_occurred_at`ın epoch MİLİSANİYESİ (aşağı yuvarlanmış). Telefon metin saklar,
 * sunucu mikrosaniyeli timestamptz; metin biçimi karşılaştırılsaydı iki tarafın yazımı hiç
 * tutmazdı. Telefon aynı tamsayıyı kendi metninden üretir (`sync_denetim.dart`).
 *
 * YALNIZ OKUR. Telefonda olup sunucuda olmayan satırı telefon olağan push yoluyla gönderir; bu
 * sınıf yazma yüzeyi açmaz.
 *
 * KAPSAM: şimdilik tek satırlık LWW tipleri. Sipariş/defter/olay olay tabanlıdır ve yerel
 * satırdan yeniden gönderilmeleri ayrı bir sözleşme ister (PLAN 2. adım, ikinci yarı).
 */
final class SenkronDenetimi
{
    /** @var array<string, array{0: class-string<Model>, 1: string}> tip → [model, tablo] */
    public const TIPLER = [
        'customer' => [Customer::class, 'customers'],
        'customer_phone' => [CustomerPhone::class, 'customer_phones'],
        'customer_address' => [CustomerAddress::class, 'customer_addresses'],
        'product' => [Product::class, 'products'],
        'exempt_number' => [ExemptNumber::class, 'exempt_numbers'],
        'call_log' => [CallLog::class, 'call_logs'],
    ];

    /** Tek istekte istenebilecek azami satır (snapshot sayfasıyla aynı mertebe). */
    public const SATIR_TAVANI = 500;

    private const DAMGA = 'floor(extract(epoch from updated_occurred_at) * 1000)::bigint';

    private const SILINDI = 'CASE WHEN deleted_at IS NULL THEN 0 ELSE 1 END';

    /**
     * Tip → `[kova, sayı, özet]` listesi, kova sırasıyla. Boş kova yer almaz; telefon olmayan
     * kovayı "0 satır" sayar.
     *
     * ⚠️ LİSTE, kova anahtarlı sözlük DEĞİL: PHP `'0'..'9'` anahtarlarını tamsayıya çevirir ve
     * yalnız 0,1,2 kovaları dolu bir tip SIRALI dizi sayılıp JSON'da liste olarak çıkardı; telefon
     * o tipin özetini sessizce boş okurdu. Liste biçimi her durumda aynıdır.
     *
     * @return array<string, list<array{0: string, 1: int, 2: string}>>
     */
    public function ozet(string $tenantId): array
    {
        $sonuc = [];
        foreach (self::TIPLER as $tip => [, $tablo]) {
            $satirlar = DB::select(
                "SELECT right(id::text, 1) AS kova, count(*) AS sayi,
                        md5(string_agg(id::text || ':' || ".self::DAMGA." || ':' || ".self::SILINDI.", ',' ORDER BY id)) AS ozet
                 FROM {$tablo} WHERE tenant_id = ? GROUP BY 1 ORDER BY 1",
                [$tenantId]
            );
            $sonuc[$tip] = array_map(
                fn (object $s) => [(string) $s->kova, (int) $s->sayi, (string) $s->ozet],
                $satirlar
            );
        }

        return $sonuc;
    }

    /**
     * Bir kovanın `[id, damga, silindi]` listesi, id sırasıyla.
     *
     * @return list<array{0: string, 1: int, 2: bool}>
     */
    public function kova(string $tenantId, string $tip, string $kova): array
    {
        $tablo = self::TIPLER[$tip][1];

        return array_map(
            fn (object $s) => [(string) $s->id, (int) $s->damga, (bool) $s->silindi],
            DB::select(
                'SELECT id::text AS id, '.self::DAMGA.' AS damga, '.self::SILINDI." AS silindi
                 FROM {$tablo} WHERE tenant_id = ? AND right(id::text, 1) = ? ORDER BY id",
                [$tenantId, $kova]
            )
        );
    }

    /**
     * İstenen satırların tam hâli (snapshot satırıyla aynı biçim). Silinmiş satır da döner:
     * telefonda silinmemiş görünen bir kayıt, silindiğini ancak böyle öğrenir.
     *
     * @param  list<string>  $kimlikler
     * @return list<array<string, mixed>>
     */
    public function satirlar(string $tip, array $kimlikler): array
    {
        $sinif = self::TIPLER[$tip][0];

        /** @var list<array<string, mixed>> */
        return $sinif::query()->whereIn('id', $kimlikler)->orderBy('id')->get()->toArray();
    }
}
