<?php

namespace App\Support\Sync;

use App\Models\CallLog;
use App\Models\CashHandover;
use App\Models\Customer;
use App\Models\CustomerAddress;
use App\Models\CustomerPhone;
use App\Models\DayClosing;
use App\Models\ExemptNumber;
use App\Models\LedgerEntry;
use App\Models\Order;
use App\Models\OrderEvent;
use App\Models\OrderLine;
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
 * İKİ TÜR TİP (2026-12-01, ikinci yarı):
 *  • LWW tipleri (müşteri, ürün, telefon, adres, muaf numara, arama): damga değişir, yeni olan kazanır.
 *  • Olay/ekleme tipleri (sipariş olayı, sipariş, sipariş satırı, defter, kasa devri, kapanış):
 *    DAMGA 0'dır. Satır ya vardır ya yoktur (sipariş ve satırında bir de silinme işareti). Sipariş
 *    olayının anahtarı `client_event_id`dir, `id` değil: telefonun yerel olay satırı başka bir id
 *    taşır, iki tarafta aynı olan tek kimlik olay kimliğidir. Sipariş ve satırı yalnız telefona
 *    İNER; sunucuya yolları, telefonun sakladığı özgün sipariş olaylarının yeniden oynatılmasıdır
 *    (sipariş durumu, toplamı ve ataması olaylardan türer).
 */
final class SenkronDenetimi
{
    private const DAMGA_LWW = 'floor(extract(epoch from updated_occurred_at) * 1000)::bigint';

    private const DAMGA_YOK = '0::bigint';

    private const SILINDI = 'CASE WHEN deleted_at IS NULL THEN 0 ELSE 1 END';

    private const SILINMEZ = '0';

    /**
     * tip → [model, tablo, anahtar kolonu, damga ifadesi, silindi ifadesi].
     *
     * @var array<string, array{0: class-string<Model>, 1: string, 2: string, 3: string, 4: string}>
     */
    public const TIPLER = [
        'customer' => [Customer::class, 'customers', 'id', self::DAMGA_LWW, self::SILINDI],
        'customer_phone' => [CustomerPhone::class, 'customer_phones', 'id', self::DAMGA_LWW, self::SILINDI],
        'customer_address' => [CustomerAddress::class, 'customer_addresses', 'id', self::DAMGA_LWW, self::SILINDI],
        'product' => [Product::class, 'products', 'id', self::DAMGA_LWW, self::SILINDI],
        'exempt_number' => [ExemptNumber::class, 'exempt_numbers', 'id', self::DAMGA_LWW, self::SILINDI],
        'call_log' => [CallLog::class, 'call_logs', 'id', self::DAMGA_LWW, self::SILINDI],
        'order' => [Order::class, 'orders', 'id', self::DAMGA_YOK, self::SILINDI],
        'order_line' => [OrderLine::class, 'order_lines', 'id', self::DAMGA_YOK, self::SILINDI],
        'order_event' => [OrderEvent::class, 'order_events', 'client_event_id', self::DAMGA_YOK, self::SILINMEZ],
        'ledger_entry' => [LedgerEntry::class, 'ledger_entries', 'id', self::DAMGA_YOK, self::SILINMEZ],
        'cash_handover' => [CashHandover::class, 'cash_handovers', 'id', self::DAMGA_YOK, self::SILINMEZ],
        'day_closing' => [DayClosing::class, 'day_closings', 'id', self::DAMGA_YOK, self::SILINMEZ],
    ];

    /** Tek istekte istenebilecek azami satır (snapshot sayfasıyla aynı mertebe). */
    public const SATIR_TAVANI = 500;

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
        foreach (self::TIPLER as $tip => [, $tablo, $anahtar, $damga, $silindi]) {
            $satirlar = DB::select(
                "SELECT right({$anahtar}::text, 1) AS kova, count(*) AS sayi,
                        md5(string_agg({$anahtar}::text || ':' || {$damga} || ':' || {$silindi}, ',' ORDER BY {$anahtar})) AS ozet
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
        [, $tablo, $anahtar, $damga, $silindi] = self::TIPLER[$tip];

        return array_map(
            fn (object $s) => [(string) $s->id, (int) $s->damga, (bool) $s->silindi],
            DB::select(
                "SELECT {$anahtar}::text AS id, {$damga} AS damga, {$silindi} AS silindi
                 FROM {$tablo} WHERE tenant_id = ? AND right({$anahtar}::text, 1) = ? ORDER BY {$anahtar}",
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
        [$sinif, , $anahtar] = self::TIPLER[$tip];

        /** @var list<array<string, mixed>> */
        return $sinif::query()->whereIn($anahtar, $kimlikler)->orderBy($anahtar)->get()->toArray();
    }
}
