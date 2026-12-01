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
use App\Models\OrderEvent;
use App\Models\Product;

/**
 * "İŞLENDİ" KAYDI VAR AMA İZİ YOK MU? (2026-12-01, API 1.34.0)
 *
 * Sunucu bir olay kimliğini daha önce işlediyse `duplicate` döner ve olayı uygulamaz; tekrar
 * gönderimi güvenli kılan budur. Ama kısmi bir veri kaybında (iş tablosu eski bir yedeğe döndü,
 * `processed_events` dönmedi) bu kural kaybı KALICI yapar: telefon kaybı fark edip özgün olayı
 * yeniden oynatır, sunucu "zaten işledim" der, telefon olayı onaylanmış sayar ve kayıp hiçbir zaman
 * kapanmaz. Denetimin yeniden oynatması tam da bu durum için var.
 *
 * Bu sınıf olayın sunucuda bıraktığı izin YERİNDE olup olmadığını söyler. İz yoksa push olayı
 * yeniden uygular. Push bayi başına `tenant_sync_state` kilidi altında sırayla koştuğu için aynı
 * olay iki kez uygulanamaz. `processed_events` güncellenmez (uygulama rolü yazamaz); eski kayıt
 * kalır, yeni ekleme çakışmada sessizce geçer.
 *
 * İZ: sipariş olayında olay satırı (`order_events.client_event_id`), defter/kasa devri/kapanışta
 * kaydın kendisi, tek satırlık tiplerde satırın kendisi. Tanınmayan tip (profil, ayarlar) için iz
 * VAR sayılır: bu sınıf yalnız onarabildiği yerde yeniden uygulatır.
 */
final class IslenmisIz
{
    public static function yerinde(string $tip, ?string $varlik, string $olay): bool
    {
        if ($tip === 'order') {
            return OrderEvent::query()->where('client_event_id', $olay)->exists();
        }
        $sinif = match ($tip) {
            'ledger' => LedgerEntry::class,
            'cash_handover' => CashHandover::class,
            'day_closing' => DayClosing::class,
            'customer' => Customer::class,
            'customer_phone' => CustomerPhone::class,
            'customer_address' => CustomerAddress::class,
            'product' => Product::class,
            'exempt_number' => ExemptNumber::class,
            'call_log' => CallLog::class,
            default => null,
        };

        return $sinif === null || $varlik === null || $sinif::query()->whereKey($varlik)->exists();
    }
}
