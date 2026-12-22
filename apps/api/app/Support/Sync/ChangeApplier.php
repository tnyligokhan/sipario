<?php

namespace App\Support\Sync;

use App\Enums\UserRole;
use App\Models\CallLog;
use App\Models\Customer;
use App\Models\CustomerAddress;
use App\Models\CustomerPhone;
use App\Models\ExemptNumber;
use App\Models\LedgerEntry;
use App\Models\Order;
use App\Models\Product;
use App\Models\User;
use App\Panel\PanelSyncYazici;
use App\Support\SiraKodu;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Carbon;
use InvalidArgumentException;

/**
 * Bir push olayını iş verisine uygular ve senkron günlüğüne (sync_changes) yazılacak "değişiklik
 * betimleyicilerini" döner. SyncService bu betimleyicilere seq atar. Bu sınıf seq/idempotency
 * bilmez — yalnız DOMAIN mutasyonu ve çakışma çözümüdür (LWW / append).
 *
 * Çakışma kuralları (DECISIONS senkron):
 *  - Varlık alanları (müşteri/telefon/adres/ürün): SON YAZAN KAZANIR. occurred_at daha yeni olan
 *    uygulanır; eşitlikte device_id ile deterministik ayrım. Eski olay 'stale' döner (uygulanmaz).
 *  - Defter/sipariş olayları: APPEND — çakışma yok, birleşme var. order_events/ledger_entries eklenir.
 *
 * Sipariş olayları OrderChangeApplier'a delege edilir (500 satır sınırı). İstemci-kaynaklı
 * geçersizlikler (bilinmeyen tip, cross-tenant referans, eksik alan) InvalidArgument fırlatır;
 * SyncService bunu olay bazında savepoint ile geri alıp 'rejected' işaretler (parti bozulmaz).
 *
 * tenant_id GÖVDEDEN ALINMAZ; her yazımda oturumdaki $tenantId kullanılır (RLS WITH CHECK de zorlar).
 */
class ChangeApplier
{
    /** Push'u YAPAN oturum kullanıcısı; yalnız `user_profile` yetki kapısı okur (ProfileChangeApplier). */
    public function __construct(private readonly User $aktor) {}

    /**
     * LWW ile yönetilen basit varlıklar (upsert/delete). exempt_number ve call_log tasarım
     * boşluğundan gelir (muaf numaralar / çağrı günlüğü): ikisi de düzenlenebilir varlıktır,
     * para/hareket kaydı DEĞİL — bu yüzden append değil aynı LWW + tombstone yolundan geçerler.
     */
    private const SIMPLE_ENTITIES = [
        'customer', 'customer_phone', 'customer_address', 'product', 'exempt_number', 'call_log',
    ];

    /**
     * Payload'da KARŞILIĞI OLMAYAN, başka bir alandan/olay zarfından hesaplanan kolonlar. Sürüm
     * çarpıklığı filtresi (SyncPayload::gonderilenler) bunları düşürmez — düşürseydi numara
     * güncellenirken `phone_last10` eski değerde donar, arayan tanıma yanlış müşteriyi açardı.
     *
     * @var array<string, list<string>>
     */
    private const TUREYEN_KOLONLAR = [
        'customer_phone' => ['phone_last10'],
        'exempt_number' => ['phone_last10'],
        'call_log' => ['phone_last10', 'occurred_at', 'device_id'],
    ];

    /**
     * @param  array<string, mixed>  $event
     * @return array{status: string, entity_id: string, changes: list<array<string, mixed>>}
     */
    public function apply(string $tenantId, array $event): array
    {
        $type = (string) ($event['entity_type'] ?? '');

        if (in_array($type, self::SIMPLE_ENTITIES, true)) {
            return $this->applySimpleEntity($tenantId, $type, $event);
        }

        return match ($type) {
            'order' => (new OrderChangeApplier)->apply($tenantId, $event),
            'ledger' => $this->applyLedger($tenantId, $event),
            'cash_handover' => (new CashHandoverChangeApplier)->apply($tenantId, $event),
            'tenant_settings', 'user_profile' => (new ProfileChangeApplier($this->aktor))->apply($tenantId, $event),
            'day_closing' => (new DayClosingChangeApplier)->apply($tenantId, $event),
            default => throw new InvalidArgumentException("Bilinmeyen entity_type: {$type}"),
        };
    }

    // ----------------------------------------------------------------------------------
    // Basit varlıklar — LWW upsert / delete (tombstone)
    // ----------------------------------------------------------------------------------

    /**
     * @param  array<string, mixed>  $event
     * @return array{status: string, entity_id: string, changes: list<array<string, mixed>>}
     */
    private function applySimpleEntity(string $tenantId, string $type, array $event): array
    {
        $op = (string) ($event['op'] ?? '');
        /** @var array<string, mixed> $payload */
        $payload = (array) ($event['payload'] ?? []);
        // UTC'ye normalize: aşağıdaki `updated_occurred_at` ve `deleted_at` yazımlarının hepsi
        // buradan türer (bkz. SyncPayload::zaman — offset'li damga 3 saat kayıyordu).
        $occurredAt = (string) SyncPayload::zaman((string) ($event['occurred_at'] ?? ''));
        $deviceId = $event['device_id'] ?? null;

        $id = (string) ($payload['id'] ?? throw new InvalidArgumentException('payload.id gerekli'));
        $class = $this->simpleModelClass($type);
        /** @var Model|null $existing */
        $existing = $class::query()->find($id);

        if ($op === 'delete') {
            if ($existing === null) {
                return ['status' => 'noop', 'entity_id' => $id, 'changes' => []];
            }
            if (! $this->lwwWins($existing, $occurredAt, $deviceId)) {
                return ['status' => 'stale', 'entity_id' => $id, 'changes' => []];
            }
            $existing->forceFill([
                'deleted_at' => $occurredAt,
                'updated_occurred_at' => $occurredAt,
                'updated_device_id' => $deviceId,
            ])->save();

            $changes = [SyncPayload::change($type, $id, 'delete', $existing)];
            if ($type === 'customer') {
                $changes = array_merge($changes, $this->cascadeCustomerDelete($id, $occurredAt, $deviceId));
            }

            return ['status' => 'applied', 'entity_id' => $id, 'changes' => $changes];
        }

        if ($op !== 'upsert') {
            throw new InvalidArgumentException("{$type} için geçersiz op: {$op}");
        }

        $this->validateEntityRefs($type, $payload);
        $cols = $this->simpleColumns($type, $payload, $event);

        if ($existing !== null && ! $this->lwwWins($existing, $occurredAt, $deviceId)) {
            return ['status' => 'stale', 'entity_id' => $id, 'changes' => []];
        }

        // SÜRÜM ÇARPIKLIĞI: mevcut satırda, payload'da HİÇ GEÇMEYEN kolonlar korunur (bkz.
        // SyncPayload::gonderilenler). YENİ satırda filtre YOK — korunacak bir değer yoktur ve
        // NOT NULL kolonların varsayılanı yazılmalıdır.
        if ($existing !== null) {
            $cols = SyncPayload::gonderilenler($cols, $payload, self::TUREYEN_KOLONLAR[$type] ?? []);
        }

        /** @var Model $model */
        $model = $existing ?? new $class;
        if ($existing === null) {
            $model->forceFill(['id' => $id, 'tenant_id' => $tenantId]);
            // Denetimin yeniden kurduğu müşteri eski kodunu taşır; boştaysa korunur (SiraKodu).
            if ($type === 'customer' && ! isset($cols['code'])) {
                $eski = SiraKodu::bossaKoru('customers', $tenantId, $id, $payload['code'] ?? null);
                if ($eski !== null) {
                    $model->forceFill(['code' => $eski]);
                }
            }
        }
        $model->forceFill($cols + [
            'updated_occurred_at' => $occurredAt,
            'updated_device_id' => $deviceId,
            'deleted_at' => null, // upsert bir tombstone'u dirilttir
        ])->save();

        return ['status' => 'applied', 'entity_id' => $id,
            'changes' => [SyncPayload::change($type, $id, 'upsert', $model)]];
    }

    /**
     * Müşteri silindiğinde telefon ve adres satırlarını da tombstone'la.
     *
     * NEDEN GEREKLİ: arayan tanıma `customer_phones` üzerinden çalışır ve müşteri satırına
     * BAKMAZ (1 sn bütçesi, tek-satır okuma). Telefonlar canlı kalsaydı silinen müşteri gelen
     * aramada kartıyla çıkmaya devam ederdi — özelliğin kullanıcı için ANLAMI budur ve silme
     * onu karşılamazdı. Ayrıca `snapshot` telefonu müşterisiz gönderir, yeni kurulan cihazda
     * öksüz satır kalırdı.
     *
     * Değişiklikler AYNI olayın change listesine eklenir: tek seq bloğu, tek transaction —
     * iki cihaz aynı sonuca varır. LWW damgası müşterininkiyle aynı occurred_at/device_id'dir
     * (silme tek bir karardır, parçalarının damgası ayrışmamalı).
     *
     * ZATEN SİLİNMİŞ satırlar atlanır: yoksa her tekrar silme gereksiz değişiklik üretirdi.
     * Silme GERİ ALINMAZ (upsert bir tombstone'u diriltir ama telefonları diriltmez) — silme
     * onaylı ve tek yönlü bir eylemdir, "geri al" bir ÜRÜN kararıdır, sessiz bir yan etki değil.
     *
     * @return list<array<string, mixed>>
     */
    private function cascadeCustomerDelete(string $customerId, string $occurredAt, ?string $deviceId): array
    {
        $changes = [];

        foreach ([['customer_phone', CustomerPhone::class], ['customer_address', CustomerAddress::class]] as [$tip, $sinif]) {
            $rows = $sinif::query()
                ->where('customer_id', $customerId)
                ->whereNull('deleted_at')
                ->get();

            foreach ($rows as $row) {
                $row->forceFill([
                    'deleted_at' => $occurredAt,
                    'updated_occurred_at' => $occurredAt,
                    'updated_device_id' => $deviceId,
                ])->save();
                $changes[] = SyncPayload::change($tip, (string) $row->getKey(), 'delete', $row);
            }
        }

        return $changes;
    }

    /** @return class-string<Model> */
    private function simpleModelClass(string $type): string
    {
        return match ($type) {
            'customer' => Customer::class,
            'customer_phone' => CustomerPhone::class,
            'customer_address' => CustomerAddress::class,
            'product' => Product::class,
            'exempt_number' => ExemptNumber::class,
            'call_log' => CallLog::class,
            default => throw new InvalidArgumentException("Bilinmeyen varlık: {$type}"),
        };
    }

    /**
     * İstemciden yazılabilir iş kolonları. NOT: customers.balance_kurus BURADA YOK — o defterden
     * türeyen önbellektir (DECISIONS), istemci ezemez; ledger olayında sunucu tazeler.
     *
     * @param  array<string, mixed>  $p
     * @param  array<string, mixed>  $event
     * @return array<string, mixed>
     */
    private function simpleColumns(string $type, array $p, array $event): array
    {
        return match ($type) {
            'customer' => [
                'name' => SyncPayload::req($p, 'name'),
                'note' => $p['note'] ?? null,
                // KARA LİSTE: ayrı bir op DEĞİL, müşterinin bir ALANI. Gerekçe: kara listeye
                // alma/çıkarma tam da LWW'nin çözdüğü şeydir (iki cihaz farklı yönde karar
                // verirse son karar kazanır) — ayrı op yazmak aynı çakışma çözümünü ikinci kez
                // kurmak olurdu.
                //
                // İSTEMCİ SÖZLEŞMESİ (2026-08-05'te DÜZELTİLDİ): anahtar payload'da VARSA yazılır
                // — null göndermek kara listeden ÇIKARMAK demektir ve bu ifade edilebilir kalır.
                // Anahtar HİÇ YOKSA mevcut değer korunur (SyncPayload::gonderilenler).
                //
                // Eski davranış "alan yoksa null yaz"dı ve gerekçesi "null hem bilmiyorum hem
                // çıkar olurdu" idi; ayrımı anahtarın VARLIĞINA bağlamak o ikilemi çözer. Eski
                // hâliyle, `blacklisted_at`i bilmeyen bir build (2026-08-01 öncesi) müşterinin
                // adını düzeltince kara listeyi sessizce kaldırıyordu.
                'blacklisted_at' => SyncPayload::zaman($p['blacklisted_at'] ?? null),
                // FAVORİ ÜRÜNLER (kullanıcı isteği 2026-08-11): sık alınan ürünlerin kimlik listesi;
                // sipariş ekranında hızlı seçim. Ayrı bir senkron varlığı DEĞİL, müşterinin bir
                // ALANI (lead kararı — gerekçe migration 004010'da). `blacklisted_at` ile aynı
                // sözleşme: anahtar VARSA yazılır (null = "favorisi yok"), anahtar HİÇ YOKSA
                // mevcut liste KORUNUR (SyncPayload::gonderilenler). Bu koruma pazarlıksız —
                // alanı bilmeyen sahadaki bir build müşterinin adını düzeltirken listeyi silerdi
                // ve bunu kimse görmezdi (2026-08-05'te iki kez yaşanan sınıf).
                // Biçim/tekillik/sayı kuralları FavoriUrunler'da (bu sınıf 500 satır sınırında).
                'favorite_product_ids' => FavoriUrunler::dogrula($p['favorite_product_ids'] ?? null),
                // ÜRÜN TERCİHLERİ (kullanıcı isteği 2026-08-18): "her seferinde sormak
                // istemeyebilir" — bu müşterinin hangi üründe neyi istemediği. Favori listesiyle
                // AYNI sözleşme: anahtar VARSA yazılır (null = tercih yok), anahtar HİÇ YOKSA
                // mevcut değer KORUNUR. Koruma pazarlıksız — alanı bilmeyen bir build müşterinin
                // adını düzeltirken bütün tercihlerini silerdi ve bunu kimse görmezdi.
                'product_options' => UrunSecenekleri::tercihler($p['product_options'] ?? null),
                // MÜŞTERİYE ÖZEL FİYAT (kullanıcı isteği 2026-11-05). Aynı sözleşme: anahtar HİÇ
                // YOKSA mevcut değer KORUNUR; alanı bilmeyen bir build fiyatları silemez.
                'product_prices' => MusteriFiyatlari::dogrula($p['product_prices'] ?? null),
            ] + $this->aktarimKodu($p, $event),
            'customer_phone' => [
                'customer_id' => SyncPayload::req($p, 'customer_id'),
                'phone_e164' => SyncPayload::req($p, 'phone_e164'),
                'phone_last10' => (string) ($p['phone_last10'] ?? self::last10((string) $p['phone_e164'])),
                'label' => $p['label'] ?? null,
                'is_primary' => (bool) ($p['is_primary'] ?? false),
            ],
            'customer_address' => [
                'customer_id' => SyncPayload::req($p, 'customer_id'),
                'label' => $p['label'] ?? null,
                'address_text' => SyncPayload::req($p, 'address_text'),
                'region' => $p['region'] ?? null, // tasarım: "Bölge" (Kepez/Muratpaşa/Lara)
                'lat' => isset($p['lat']) ? (float) $p['lat'] : null,
                'lng' => isset($p['lng']) ? (float) $p['lng'] : null,
                'is_primary' => (bool) ($p['is_primary'] ?? false),
            ],
            'product' => [
                'name' => SyncPayload::req($p, 'name'),
                'unit_price_kurus' => (int) SyncPayload::req($p, 'unit_price_kurus'),
                'unit' => (string) ($p['unit'] ?? 'adet'),
                // barcode tekilliği DB'de ZORLANMAZ (migration 605): çevrimdışı iki cihazın aynı
                // barkodu girmesi olayı reddedip veri kaybettirirdi; UI uyarır, DB kabul eder.
                'barcode' => $p['barcode'] ?? null,
                'image_url' => $p['image_url'] ?? null,
                'is_active' => (bool) ($p['is_active'] ?? true),
                // SEÇENEK LİSTESİ (2026-08-18) — ürünün içindekileri + eklenebilir ekstralar.
                // Biçim/tekillik/sayı/fiyat kuralları UrunSecenekleri'nde (bu sınıf 500 satır
                // sınırında ve FavoriUrunler ile aynı gerekçeyle ayrıldı).
                'options' => UrunSecenekleri::liste($p['options'] ?? null),
                // KATEGORİ (dilim 8, 2026-12-15): kısa anahtar (`su`, `tup`…). Anahtar HİÇ YOKSA
                // mevcut değer KORUNUR (alanı bilmeyen eski build kategoriyi silemez); biçimsiz
                // ya da boş değer null yazılır — istemci onu "Diğer" gösterir.
                'category' => self::urunKategorisi($p['category'] ?? null),
            ],
            'exempt_number' => [
                'phone_e164' => SyncPayload::req($p, 'phone_e164'),
                'phone_last10' => (string) ($p['phone_last10'] ?? self::last10((string) $p['phone_e164'])),
                'label' => $p['label'] ?? null,
            ],
            'call_log' => [
                'customer_id' => $p['customer_id'] ?? null,
                'phone_e164' => SyncPayload::req($p, 'phone_e164'),
                'phone_last10' => (string) ($p['phone_last10'] ?? self::last10((string) $p['phone_e164'])),
                'direction' => self::direction($p),
                'outcome' => $p['outcome'] ?? null,
                'related_order_id' => $p['related_order_id'] ?? null,
                // ÇAĞRIYI KİM KARŞILADI (2026-08-13). `device_id` CİHAZI anlatır, kişiyi değil.
                //
                // ⚠️ BU SATIR OLMADAN ALAN SESSİZCE DÜŞER: `simpleColumns` açık bir BEYAZ
                // LİSTEDİR — payload'da olsa bile burada adı geçmeyen anahtar yazılmaz. İlk
                // denemede migration, model `$fillable`'ı ve istemci tarafı hazırdı ama bu satır
                // eksikti; sonuç "applied" dönüyor, kolon NULL kalıyordu. Dahası, değer düştüğü
                // için ÇAPRAZ BAYİ KORUMASI da devreye girmiyordu: başka bayinin kullanıcısına
                // atıf yazan olay reddedilmesi gerekirken kabul ediliyor gibi görünüyordu
                // (bileşik FK ancak DEĞER yazıldığında tetiklenir). Beyaz listeye eklemek
                // yalnız bir özelliği değil, o özelliğin güvenlik kapısını da açar.
                'user_id' => $p['user_id'] ?? null,
                // Çağrının GERÇEKLEŞTİĞİ an; LWW'nin updated_occurred_at'inden ayrıdır (sonuç sonradan
                // yazılınca LWW damgası ilerler ama çağrı saati sabit kalmalı).
                'occurred_at' => SyncPayload::zaman((string) ($p['occurred_at'] ?? $event['occurred_at'] ?? '')),
                'device_id' => $event['device_id'] ?? null,
            ],
            default => throw new InvalidArgumentException("Bilinmeyen varlık: {$type}"),
        };
    }

    /** Ürün kategorisi anahtarı: küçük harf ve alt çizgi, en çok 20; değilse null. */
    private static function urunKategorisi(mixed $v): ?string
    {
        $k = is_string($v) ? strtolower(trim($v)) : '';

        return preg_match('/^[a-z_]{1,20}$/', $k) === 1 ? $k : null;
    }

    /**
     * MÜŞTERİ KODU — normalde SUNUCU atar (`Customer::booted`, migration 801) ve istemci ezemez.
     * TEK İSTİSNA: panelin toplu içe aktarımı, bayinin eski sisteminden gelen numarayı KORUMAK
     * zorundadır; bayi o numarayı kâğıda yazmış, müşteriye söylemiş, telefonda onunla arıyor.
     * Yeniden numaralamak, taşımanın kendisini işe yaramaz kılardı.
     *
     * NEDEN CİHAZ KİMLİĞİNE BAĞLI: kodu her istemciye açmak migration 801'in çözdüğü sorunu geri
     * getirirdi — çevrimdışı iki cihaz aynı numarayı üretir, biri kısmi unique indekse çarpar ve
     * olay 'rejected' olur (kırmızı çizgi #3: kayıt kaybolmaz). Panelin sentetik cihazı TEK bir
     * dağıtıcıdır ve dosyayı bütün olarak görür; tekilliği yazmadan ÖNCE denetleyebilen tek yer
     * orasıdır (PanelImportService::kodCakismasi). Mobil push bu anahtarı gönderse bile yok sayılır.
     *
     * Anahtar YOKSA dizi boş döner; mevcut satırın kodu `SyncPayload::gonderilenler` sayesinde
     * korunur, yeni satırda `Customer::booted` sıradaki numarayı atar. "Anahtar yok ≠ null" dersi
     * (2026-08-05) burada da geçerlidir.
     *
     * @param  array<string, mixed>  $p
     * @param  array<string, mixed>  $event
     * @return array<string, int>
     */
    private function aktarimKodu(array $p, array $event): array
    {
        if (($event['device_id'] ?? null) !== PanelSyncYazici::PANEL_DEVICE_ID) {
            return [];
        }
        if (! isset($p['code']) || ! is_numeric($p['code'])) {
            return [];
        }
        $kod = (int) $p['code'];

        return $kod > 0 ? ['code' => $kod] : [];
    }

    /**
     * Çağrı yönü beyaz listesi — CHECK ihlalinin transaction'ı zehirlemesini önle (önden reddet).
     *
     * @param  array<string, mixed>  $p
     */
    private static function direction(array $p): string
    {
        $direction = (string) SyncPayload::req($p, 'direction');
        if (! in_array($direction, ['incoming', 'missed', 'outgoing'], true)) {
            throw new InvalidArgumentException("Geçersiz direction: {$direction}");
        }

        return $direction;
    }

    /**
     * Cross-tenant referans poison'unu ÖNLE: telefon/adres customer_id'sini yazımdan ÖNCE RLS
     * kapsamında doğrula (yoksa FK ihlali transaction'ı zehirlerdi; savepoint yerine önden reddet).
     *
     * @param  array<string, mixed>  $payload
     */
    private function validateEntityRefs(string $type, array $payload): void
    {
        if (in_array($type, ['customer_phone', 'customer_address'], true)) {
            $cid = (string) SyncPayload::req($payload, 'customer_id');
            if (! Customer::query()->whereKey($cid)->exists()) {
                throw EksikBaglanti::musteri($cid);
            }
        }

        // call_log referansları OPSİYONELDİR (kayıtsız numara → customer_id null, sipariş doğmadıysa
        // related_order_id null) ama verilmişlerse AYNI simetriyle doğrulanır (kırmızı çizgi #1).
        if ($type === 'call_log') {
            $cid = isset($payload['customer_id']) ? (string) $payload['customer_id'] : null;
            if ($cid !== null && ! Customer::query()->whereKey($cid)->exists()) {
                throw EksikBaglanti::musteri($cid);
            }
            $oid = isset($payload['related_order_id']) ? (string) $payload['related_order_id'] : null;
            if ($oid !== null && ! Order::query()->whereKey($oid)->exists()) {
                throw EksikBaglanti::siparis($oid);
            }
        }
    }

    // ----------------------------------------------------------------------------------
    // Defter — append-only (FAZ 2: minimal kabul; iş akışları FAZ 3)
    // ----------------------------------------------------------------------------------

    /**
     * @param  array<string, mixed>  $event
     * @return array{status: string, entity_id: string, changes: list<array<string, mixed>>}
     */
    private function applyLedger(string $tenantId, array $event): array
    {
        /** @var array<string, mixed> $payload */
        $payload = (array) ($event['payload'] ?? []);
        $id = (string) SyncPayload::req($payload, 'id');
        if (LedgerEntry::query()->find($id) !== null) {
            // Aynı bayide (RLS altında) bu defter satırı zaten varsa 'duplicate' ile yakınsar
            // (deterministik teslim/kapanış kimliği veya yedek dönüşü tekrar gönderimi). Başka
            // bayinin kaydı RLS altında görünmez → null → INSERT 23505 ile reddedilir.
            return ['status' => 'duplicate', 'entity_id' => $id, 'changes' => []];
        }

        $entryType = (string) SyncPayload::req($payload, 'entry_type');
        $amount = (int) SyncPayload::req($payload, 'amount_kurus');
        $paymentType = isset($payload['payment_type']) ? (string) $payload['payment_type'] : null;
        $customerId = isset($payload['customer_id']) ? (string) $payload['customer_id'] : null;
        // reverses_entry_id BURADA ÇÖZÜLÜR (aşağıdaki RLS aramasından ÖNCE): gider iptalinin
        // işaret kuralı ona bakıyor ve doğrulama, veritabanına gitmeden yapılabilecek her şeyi
        // önce yapmalı — geçersiz bir yük için sorgu açmak gereksiz.
        $reversesEntryId = isset($payload['reverses_entry_id']) ? (string) $payload['reverses_entry_id'] : null;
        $this->validateLedgerEntry($entryType, $amount, $paymentType, $customerId, $reversesEntryId);

        if ($customerId !== null && ! Customer::query()->whereKey($customerId)->exists()) {
            throw EksikBaglanti::musteri($customerId);
        }

        // related_order_id de RLS kapsamında doğrulanır (customer_id ile simetrik) — başka bayinin
        // siparişine defter kaydı bağlanamaz. Verilmemişse (null) kontrol atlanır.
        $relatedOrderId = isset($payload['related_order_id']) ? (string) $payload['related_order_id'] : null;
        if ($relatedOrderId !== null && ! Order::query()->whereKey($relatedOrderId)->exists()) {
            throw EksikBaglanti::siparis($relatedOrderId);
        }

        // reverses_entry_id: ters kayıt yalnız AYNI bayinin bir defter satırını düzeltebilir.
        // Satırın KENDİSİ çekiliyor (`exists()` değil): aşağıdaki atıf kapısı ters çevrilen kaydın
        // `collected_by_user_id`sini karşılaştırmak zorunda. Sorgu RLS altında koştuğu için
        // bulunamama hem "yok" hem "başka bayinin" hâlini kapsar.
        $reversed = $reversesEntryId === null ? null : LedgerEntry::query()->find($reversesEntryId);
        if ($reversesEntryId !== null && $reversed === null) {
            throw new InvalidArgumentException('reverses_entry_id bu bayide bulunamadı');
        }

        // GİDER İPTALİ, GİDERDEN BAŞKA BİR ŞEYİ GERİ ALAMAZ ve tutarı orijinalin TAM TERSİ
        // olmalıdır (2026-08-25). İkisi de kasa aritmetiğini korur: serbest bırakılsaydı bir
        // "iptal" satırı, geri aldığı giderden büyük bir tutarla kasaya para EKLEYEBİLİRDİ ve
        // kayıt append-only olduğu için düzeltmesi ancak üçüncü bir satırla olurdu.
        //
        // ÇİFT İPTAL burada DEĞİL, kısmi unique indekste kapanır: iki çevrimdışı cihaz aynı
        // gideri iptal ettiğinde ikisi de bu kapıdan geçer, ama ikincisi indekse takılır.
        if ($entryType === 'expense' && $reversed !== null) {
            if ($reversed->entry_type !== 'expense') {
                throw new InvalidArgumentException('gider iptali yalnız bir gideri geri alabilir');
            }
            if ($amount !== -((int) $reversed->amount_kurus)) {
                throw new InvalidArgumentException('gider iptali, iptal ettiği tutarın tam tersi olmalı');
            }
        }

        // TAHSİLAT İPTALİ/DÜZELTMESİ (2026-12-23): bir tahsilatı ters çeviren kaydı yalnız PATRON
        // yazar. Mobilde kapı `defterDuzeltme` (patron) yetkisidir; burada da kapanmazsa kurye
        // kendi aldığı parayı offline kuyruktan sessizce geri alabilirdi — kasa ve müşteri borcu
        // birlikte değişir. Serbest bakiye düzeltmesi (`reverses_entry_id` yok) kapıya uğramaz.
        if ($entryType === 'correction' && $reversed !== null && $reversed->entry_type === 'payment'
            && $this->aktor->role !== UserRole::Patron) {
            throw new InvalidArgumentException('tahsilatı yalnız patron iptal edebilir');
        }

        // GİDER ONAYI (2026-12-17): yalnız YÖNETİCİ (patron/operatör) verir, yalnız iptal edilmemiş
        // ORİJİNAL bir gideri onaylar. Kurye kendi giderini onaylayabilseydi onayın anlamı kalmazdı.
        // Çift onay kısmi unique indekste kapanır (iki çevrimdışı yönetici).
        if ($entryType === 'expense_approval' && $reversed !== null) {
            if (! $this->aktor->role->kuryeYetkisiAtayabilir()) {
                throw new InvalidArgumentException('gider onayını yalnız yönetici verebilir');
            }
            if ($reversed->entry_type !== 'expense' || $reversed->reverses_entry_id !== null) {
                throw new InvalidArgumentException('gider onayı yalnız bir gideri onaylayabilir');
            }
            $iptalli = LedgerEntry::query()
                ->where('entry_type', 'expense')
                ->where('reverses_entry_id', $reversed->id)
                ->exists();
            if ($iptalli) {
                throw new InvalidArgumentException('iptal edilmiş gider onaylanamaz');
            }
        }

        // collected_by_user_id (FAZ 4): tahsilatı KİM aldı — kasa devri mutabakatının dayanağı.
        // customer/product referans deseniyle simetrik: yazımdan önce RLS-kapsamlı doğrula (başka
        // bayinin kullanıcısına nakit atfedilemez, kırmızı çizgi #1). Verilmemişse (null) atlanır.
        $collectedByUserId = isset($payload['collected_by_user_id']) ? (string) $payload['collected_by_user_id'] : null;
        if ($collectedByUserId !== null && ! User::query()->whereKey($collectedByUserId)->exists()) {
            throw new InvalidArgumentException('collected_by_user_id bu bayide bulunamadı');
        }

        // KASAYA DOKUNAN DÜZELTME, TERS ÇEVİRDİĞİ KAYDIN NAKİT ATFINI TAŞIMALI (inceleme #⑥).
        // Atıf düzeltmeyi YAZAN kişiye kayarsa gün beklenen negatife düşer ve kurye hiç var olmamış
        // paradan "EKSİK" sorumlu tutulur — ikisi de append-only DONAR (senaryo: DuzeltmeAtfiTest).
        //
        // SUNUCU ATFI YENİDEN YAZMAZ, ÇELİŞKİYİ REDDEDER (lead kararı 2026-08-06): atıf da bir
        // İSTEMCİ BEYANIDIR ve sunucu para kaydını yeniden hesaplamaz (DECISIONS Faz 4). Sunucunun
        // işi beyanı düzeltmek değil, kendi içinde çelişeni reddetmektir.
        //
        // KAPSAM DAR: `payment_type` yoksa kayıt kasaya dokunmaz (kapı meşru bakiye düzeltmelerini
        // reddederdi); `reverses_entry_id` yoksa karşılaştıracak kaynak yoktur. NULL atıf da bir
        // beyandır. DB kısıtına TAŞINAMAZ: kural başka bir satıra bakar, CHECK bunu yapamaz.
        if ($entryType === 'correction' && $paymentType !== null && $reversed !== null
            && $collectedByUserId !== $reversed->collected_by_user_id) {
            throw new InvalidArgumentException(
                'kasaya dokunan düzeltme, ters çevirdiği kaydın nakit atfını taşımalı'
            );
        }

        // GİDER KATEGORİSİ (2026-12-11, dilim 6): yalnız 'expense' satırı taşır; başka türde
        // gelirse YOK SAYILIR (veritabanı kısıtı da reddederdi — sessiz düşürmek eski/yanlış bir
        // istemcinin tahsilatını reddetmekten iyidir: para kaydı kategoriden önemlidir).
        // Boş metin null'dır; 60 karakterden uzunu kırpılır (ekranın sınırı aynı).
        $category = null;
        if ($entryType === 'expense' && isset($payload['category'])) {
            $c = trim((string) $payload['category']);
            $category = $c === '' ? null : mb_substr($c, 0, 60);
        }

        $entry = new LedgerEntry;
        $entry->forceFill([
            'id' => $id,
            'tenant_id' => $tenantId,
            'customer_id' => $customerId,
            'entry_type' => $entryType,
            'amount_kurus' => $amount,
            'payment_type' => $paymentType,
            'collected_by_user_id' => $collectedByUserId,
            'related_order_id' => $relatedOrderId,
            'reverses_entry_id' => $reversesEntryId,
            'note' => $payload['note'] ?? null,
            'category' => $category,
            'occurred_at' => SyncPayload::zaman((string) ($event['occurred_at'] ?? '')),
            'device_id' => $event['device_id'] ?? null,
            'client_event_id' => (string) ($event['client_event_id'] ?? ''),
        ])->save();

        $changes = [SyncPayload::change('ledger_entry', $id, 'upsert', $entry)];

        // Bakiye önbelleğini DEFTERDEN yeniden kur (DECISIONS: önbellek bozulursa defterden kurulur).
        // Tüm entry_type'lar borç-deltası taşır (debit+, payment/credit/discount−); filtresiz SUM
        // net borcu verir — iskonto da bakiyeyi bu yoldan kapatır, ayrıcalıklı bir dalı yoktur.
        if ($customerId !== null) {
            /** @var Customer $customer */
            $customer = Customer::query()->findOrFail($customerId);
            $customer->balance_kurus = (int) LedgerEntry::query()
                ->where('customer_id', $customerId)->sum('amount_kurus');
            $customer->save();
            $changes[] = SyncPayload::change('customer', $customerId, 'upsert', $customer);
        }

        return ['status' => 'applied', 'entity_id' => $id, 'changes' => $changes];
    }

    /**
     * İşaret tiple tutarlı olmalı (DECISIONS Faz 3 çift-satır): debit ≥ 0 (borç artışı),
     * payment/credit/discount ≤ 0 (borç azalışı), correction serbest (ters kayıt imzalı olabilir).
     *
     * payment_type payment VE correction'da olabilir (debit/credit/discount'ta YASAK): kasa =
     * "payment_type taşıyan kayıt = kasaya dokundu" invariant'ı (DECISIONS Faz 3). Yanlış tahsilatı
     * ters çeviren correction, ters çevirdiği payment'ın tipini taşıyarak kasayı da düzeltir
     * (bakiye + kasa birlikte).
     *
     * discount = KAPIDA KIRILAN tutar (2026-07-30). Borcu payment gibi düşürür ama kasaya HİÇ
     * girmez; payment_type yasağı bunun teminatıdır ve aşağıdaki mevcut kural onu zaten kapsar —
     * yeni tip kasa sorgularına kendiliğinden sızamaz.
     *
     * expense = SAHA GİDERİ (2026-08-25) ve öbür tiplerin TERSİ yönde çalışır: kasadan ÇIKAN
     * nakit. Üç kuralı vardır ve üçü de bu kapıda durur:
     *  1. `payment_type` ZORUNLU ve yalnız 'nakit'. Taşımasaydı kasa sorguları onu HİÇ görmez,
     *     kasadan çıkan para görünmez bir kayda dönerdi — yani özelliğin tek amacı boşa çıkardı.
     *     'kart'/'havale' gider kabul edilmez: bu özelliğin sorusu "ÇEKMECEDE ne kalmalı"dır ve
     *     karttan ödenen bir masraf çekmeceye dokunmaz. Kâr-zarar defteri ayrı bir iştir.
     *  2. `customer_id` NULL olmalı. Tüm entry_type'lar borç-deltası taşır ve dolu bir müşteriyle
     *     yazılan gider, `applyLedger`in bakiye yeniden hesabında o müşterinin borcunu benzin
     *     parası kadar ŞİŞİRİRDİ. Bu, tek bir alan unutulduğunda sessizce yanlış bakiye üreten
     *     türden bir hatadır; kapı o yüzden sunucudadır.
     *  3. İşaret POZİTİF — İPTAL SATIRI HARİÇ. İptal, ters işaretli ikinci bir 'expense'tir
     *     (`reverses_entry_id` dolu) ve o satırın tutarı NEGATİF olmak ZORUNDADIR; `correction`
     *     gibi serbest bırakmak, iptal adıyla ikinci bir gider yazmaya kapı açardı.
     */
    private function validateLedgerEntry(
        string $entryType,
        int $amount,
        ?string $paymentType,
        ?string $customerId = null,
        ?string $reversesEntryId = null,
    ): void {
        $signOk = match ($entryType) {
            'debit' => $amount >= 0,
            'payment', 'credit', 'discount' => $amount <= 0,
            // Ters satır NEGATİF, olağan gider POZİTİF (bkz. doc kural 3).
            'expense' => $reversesEntryId !== null ? $amount < 0 : $amount > 0,
            // Onay bir beyandır, para değil (2026-12-17): tutarı her zaman sıfır.
            'expense_approval' => $amount === 0,
            'correction' => true,
            default => throw new InvalidArgumentException("Geçersiz entry_type: {$entryType}"),
        };
        if (! $signOk) {
            throw new InvalidArgumentException("{$entryType} için tutar işareti geçersiz");
        }

        if ($entryType === 'expense') {
            if ($paymentType !== 'nakit') {
                throw new InvalidArgumentException('gider kaydı yalnız nakit olabilir');
            }
            if ($customerId !== null) {
                throw new InvalidArgumentException('gider kaydı bir müşteriye bağlanamaz');
            }
        }

        if ($entryType === 'expense_approval') {
            if ($reversesEntryId === null) {
                throw new InvalidArgumentException('gider onayı onayladığı gideri göstermeli');
            }
            if ($customerId !== null) {
                throw new InvalidArgumentException('gider onayı bir müşteriye bağlanamaz');
            }
        }

        if ($paymentType !== null) {
            if (! in_array($entryType, ['payment', 'correction', 'expense'], true)) {
                throw new InvalidArgumentException('payment_type yalnız payment/correction/expense kaydında olabilir');
            }
            if (! in_array($paymentType, ['nakit', 'kart', 'havale'], true)) {
                throw new InvalidArgumentException("Geçersiz payment_type: {$paymentType}");
            }
        }
    }

    // ----------------------------------------------------------------------------------
    // Ortak yardımcılar
    // ----------------------------------------------------------------------------------

    /**
     * Son yazan kazanır: gelen occurred_at daha yeni mi? Eşitse device_id ile deterministik ayrım.
     */
    private function lwwWins(Model $existing, string $occurredAt, ?string $deviceId): bool
    {
        $incoming = Carbon::parse($occurredAt);
        /** @var Carbon $current */
        $current = $existing->getAttribute('updated_occurred_at');

        if (! $incoming->equalTo($current)) {
            return $incoming->greaterThan($current);
        }

        return (string) $deviceId > (string) $existing->getAttribute('updated_device_id');
    }

    /** Son 10 hane (arayan tanıma eşleşme anahtarı) — istemci göndermezse türet. */
    private static function last10(string $raw): string
    {
        $digits = preg_replace('/\D/', '', $raw) ?? '';

        return strlen($digits) >= 10 ? substr($digits, -10) : $digits;
    }
}
