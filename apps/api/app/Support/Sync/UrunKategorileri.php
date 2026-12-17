<?php

namespace App\Support\Sync;

use InvalidArgumentException;

/**
 * `tenant_settings.product_categories` sınır doğrulaması — bayinin ürün kategorileri
 * (kullanıcı isteği 2026-12-17). Eleman `{id, ad}`: `id` ürüne yazılan kısa anahtar
 * (`ChangeApplier::urunKategorisi` ile aynı biçim), `ad` ekrandaki ad.
 *
 * Aynı `id` ikinci kez gelirse ilki kalır. Boş liste null'a iner (istemcide "yerleşik liste");
 * istemci son kategorinin silinmesini bu yüzden engeller.
 */
final class UrunKategorileri
{
    public const AZAMI_KATEGORI = 40;

    public const AZAMI_HANE = 30;

    /**
     * @return list<array{id: string, ad: string}>|null
     */
    public static function dogrula(mixed $ham): ?array
    {
        if ($ham === null || $ham === []) {
            return null;
        }
        if (! is_array($ham) || ! array_is_list($ham)) {
            throw new InvalidArgumentException('product_categories düz bir dizi olmalı');
        }

        $temiz = [];
        $kimlikler = [];
        foreach ($ham as $eleman) {
            if (! is_array($eleman)) {
                throw new InvalidArgumentException('product_categories elemanı {id, ad} olmalı');
            }
            $id = is_string($eleman['id'] ?? null) ? strtolower(trim($eleman['id'])) : '';
            $ad = is_string($eleman['ad'] ?? null) ? trim($eleman['ad']) : '';
            if (preg_match('/^[a-z_]{1,20}$/', $id) !== 1) {
                throw new InvalidArgumentException('product_categories kimliği küçük harf ve alt çizgiden oluşmalı');
            }
            if ($ad === '' || mb_strlen($ad) > self::AZAMI_HANE) {
                throw new InvalidArgumentException('product_categories adı en çok '.self::AZAMI_HANE.' karakter olabilir');
            }
            if (in_array($id, $kimlikler, true)) {
                continue;
            }
            $kimlikler[] = $id;
            $temiz[] = ['id' => $id, 'ad' => $ad];
        }
        if (count($temiz) > self::AZAMI_KATEGORI) {
            throw new InvalidArgumentException('product_categories en çok '.self::AZAMI_KATEGORI.' kategori taşıyabilir');
        }

        return $temiz;
    }
}
