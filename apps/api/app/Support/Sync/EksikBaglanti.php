<?php

namespace App\Support\Sync;

use InvalidArgumentException;

/**
 * OLAYIN BAĞLI OLDUĞU KAYIT SUNUCUDA YOK (2026-12-01, API 1.33.0) — red değil, sıra sorunu.
 *
 * Müşteriye açılan sipariş, müşterisi sunucuya henüz ulaşmamışken gelirse bugüne kadar
 * `domain_rejected` alıyor ve telefonda kalıcı karantinaya düşüyordu. 13.11 yedek kaybında bu,
 * günlerce "kayıtlar gönderilemiyor" bandı demekti. Oysa bağlı kayıt çoğu zaman telefonda
 * duruyordur: iki yönlü denetim onu yeniden gönderir ve bekleyen olay sonraki turda geçer.
 *
 * Yanıt `reason = missing_parent` ve `missing = {type, id}` taşır. Yalnız KİMLİK döner, ad
 * ya da telefon değil (KVKK). Eski istemci bunu bugünkü `rejected` gibi işler. Telefonun
 * onaramayacağı bağlar (kullanıcı kimlikleri, ters kayıt hedefleri) bu sınıfı KULLANMAZ.
 *
 * InvalidArgumentException'dan türer: bu sınıfı tanımayan her yakalayıcı onu bugünkü gibi
 * alan reddi sayar, davranış sessizce değişmez.
 */
final class EksikBaglanti extends InvalidArgumentException
{
    private function __construct(public readonly string $tip, public readonly string $kimlik, string $mesaj)
    {
        parent::__construct($mesaj);
    }

    public static function musteri(string $kimlik): self
    {
        return new self('customer', $kimlik, 'customer_id bu bayide bulunamadı');
    }

    public static function siparis(string $kimlik, string $mesaj = 'related_order_id bu bayide bulunamadı'): self
    {
        return new self('order', $kimlik, $mesaj);
    }

    public static function urun(string $kimlik): self
    {
        return new self('product', $kimlik, 'product_id bu bayide bulunamadı');
    }
}
