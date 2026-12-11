<?php

namespace Database\Seeders\Demo;

use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

/**
 * GERÇEKÇİ DEMO BAYİSİ — Bursa'da orta boy bir su ve tüp bayisinin son 45 günü (2026-12-11).
 *
 * Yük testi bayisinin sentetik verisinin ("Yük Müşteri 123", "Yük Sokak No 1") yerini alır:
 * gerçekçi ad, adres, konum, katalog, kurye, sipariş saatleri, ödeme karışımı, veresiye ve
 * tahsilatı, giderler (kategorili), aramalar ve kapanmış günler. Ekranlar bununla demo ve
 * görsel kontrol için anlamlı görünür; hacim (1.200 müşteri, ~2.200 sipariş) hız ölçümünü de
 * hâlâ anlamlı tutar.
 *
 * BU SAHTE VERİDİR: adlar ve numaralar uydurmadır (KVKK). OWNER bağlantısında çalışır, her
 * satıra tenant_id açıkça yazılır. Tekrar üretilebilir: aynı tohumla aynı veri çıkar.
 */
class GercekciBayi
{
    private const MUSTERI = 1200;

    private const GUN = 45;

    /** @var array<string, list<array<string, mixed>>> */
    private array $kuyruk = [];

    private int $siparisKodu = 100;

    /** @var array<string, int> */
    private array $bakiye = [];

    /** @var array<string, array{teslim: int, nakit: int, kart: int, havale: int, gider: int, kurye: array<string, array{teslim: int, nakit: int, gider: int}>}> */
    private array $gunler = [];

    public function __construct(private readonly string $t, private readonly int $tohum = 20261211)
    {
        mt_srand($this->tohum);
    }

    /** @return array<string, int> üretilen satır sayıları */
    public function kur(string $patronId): array
    {
        $ekip = $this->ekip($patronId);
        $urun = $this->katalog();
        $musteri = $this->musteriler();
        $this->isletme();
        $this->siparisler($ekip, $urun, $musteri);
        $this->tahsilatlar($ekip, $musteri);
        $this->giderler($ekip);
        $this->kapanislar($ekip);
        $this->aramalar($musteri);
        $this->bosalt();
        foreach ($this->bakiye as $id => $b) {
            DB::table('customers')->where('id', $id)->update(['balance_kurus' => $b]);
        }

        return [
            'musteri' => count($musteri),
            'siparis' => $this->siparisKodu - 100,
            'urun' => count($urun),
            'kurye' => count($ekip['kuryeler']),
        ];
    }

    // ── Ekip ─────────────────────────────────────────────────────────────────────────────────

    /** @return array{patron: string, tezgah: string, kuryeler: list<string>} */
    private function ekip(string $patronId): array
    {
        DB::table('users')->where('id', $patronId)->update(['name' => 'Hasan Yıldız', 'phone' => '0532 418 22 10']);
        $kisi = function (string $ad, string $kadi, string $rol, string $tel): string {
            $id = (string) Str::uuid7();
            DB::table('users')->insert([
                'id' => $id, 'tenant_id' => $this->t, 'name' => $ad, 'username' => $kadi,
                'email' => $kadi.'.'.substr($this->t, 0, 8).'@demo.sipario.test',
                'password' => Hash::make('demo1234'), 'role' => $rol, 'status' => 'active',
                'phone' => $tel, 'created_at' => now(), 'updated_at' => now(),
            ]);

            return $id;
        };

        return [
            'patron' => $patronId,
            'tezgah' => $kisi('Ayşe Demir', 'ayse', 'operator', '0533 418 22 11'),
            'kuryeler' => [
                $kisi('Murat Şahin', 'murat', 'kurye', '0541 702 18 33'),
                $kisi('Emre Kılıç', 'emre', 'kurye', '0544 219 60 07'),
                $kisi('Serkan Aydın', 'serkan', 'kurye', '0555 384 91 26'),
            ],
        ];
    }

    // ── Katalog ──────────────────────────────────────────────────────────────────────────────

    /** @return array<string, array{id: string, ad: string, fiyat: int, birim: string, agirlik: int}> */
    private function katalog(): array
    {
        $liste = [
            'd19' => ['Damacana 19 L', 16000, 'adet', 62],
            'd10' => ['Damacana 10 L', 11000, 'adet', 6],
            'p05' => ['Pet Su 0,5 L (12li)', 9000, 'koli', 8],
            'p15' => ['Pet Su 1,5 L (6lı)', 10500, 'koli', 5],
            'p5' => ['Pet Su 5 L (4lü)', 14000, 'koli', 4],
            'maden' => ['Maden Suyu (24lü)', 21000, 'koli', 3],
            't12' => ['Tüp 12 kg', 135000, 'adet', 6],
            't2' => ['Tüp 2 kg', 42000, 'adet', 2],
            'pompa' => ['Damacana Pompası', 25000, 'adet', 2],
            'sebil' => ['Sebil Temizliği', 40000, 'hizmet', 1],
            'depozito' => ['Damacana Depozitosu', 25000, 'adet', 1],
        ];
        $urun = [];
        foreach ($liste as $k => [$ad, $fiyat, $birim, $agirlik]) {
            $id = (string) Str::uuid7();
            DB::table('products')->insert([
                'id' => $id, 'tenant_id' => $this->t, 'name' => $ad, 'unit_price_kurus' => $fiyat,
                'unit' => $birim, 'is_active' => true, 'updated_occurred_at' => now(),
            ]);
            $urun[$k] = ['id' => $id, 'ad' => $ad, 'fiyat' => $fiyat, 'birim' => $birim, 'agirlik' => $agirlik];
        }

        return $urun;
    }

    // ── Müşteriler ───────────────────────────────────────────────────────────────────────────

    /** @return list<array{id: string, sik: int, veresiye: bool, tup: bool, tel: string}> */
    private function musteriler(): array
    {
        $erkek = ['Ahmet', 'Mehmet', 'Mustafa', 'Ali', 'Hüseyin', 'Hasan', 'İbrahim', 'Murat', 'Ömer', 'Yusuf',
            'Osman', 'Kemal', 'Halil', 'Recep', 'Ramazan', 'Emre', 'Burak', 'Serkan', 'Kadir', 'Erkan',
            'Volkan', 'Cem', 'Onur', 'Tolga', 'Barış', 'Can', 'Uğur', 'Oğuz', 'Selim', 'Fatih'];
        $kadin = ['Ayşe', 'Fatma', 'Emine', 'Hatice', 'Zeynep', 'Elif', 'Meryem', 'Şerife', 'Sultan', 'Hacer',
            'Hülya', 'Gülsüm', 'Esra', 'Merve', 'Büşra', 'Selin', 'Derya', 'Özlem', 'Sevgi', 'Nermin',
            'Gülay', 'Aslı', 'Ebru', 'Seda', 'Pınar', 'Tuğba', 'Burcu', 'Dilek', 'Filiz', 'Canan'];
        $soyad = ['Yılmaz', 'Kaya', 'Demir', 'Şahin', 'Çelik', 'Yıldız', 'Yıldırım', 'Öztürk', 'Aydın', 'Özdemir',
            'Arslan', 'Doğan', 'Kılıç', 'Aslan', 'Çetin', 'Kara', 'Koç', 'Kurt', 'Özkan', 'Şimşek',
            'Polat', 'Korkmaz', 'Erdoğan', 'Güneş', 'Aksoy', 'Tekin', 'Ünal', 'Bulut', 'Turan', 'Keskin',
            'Uçar', 'Bayram', 'Erdem', 'Avcı', 'Tunç', 'Karaca', 'Sarı', 'Akın', 'Coşkun', 'Ateş'];
        $isyeri = ['Bereket Fırını', 'Güneş Eczanesi', 'Lale Kuaför', 'Atlas Oto Servis', 'Mavi Kafe',
            'Özkan Market', 'Çınar Apt. Yönetimi', 'Yeşil Vadi Sitesi', 'Doğa Diş Kliniği', 'Kardelen Kreş',
            'Anadolu Sigorta Acentesi', 'Uludağ Emlak', 'Nilüfer Kırtasiye', 'Demir Hukuk Bürosu',
            'Saray Kebap', 'Kuzey Mobilya', 'Elif Butik', 'Akın Tesisat', 'Huzur Cami Derneği', 'Kent Spor Salonu'];
        // Bursa mahalleleri — yaklaşık merkez koordinatlarıyla (Osmangazi, Nilüfer, Yıldırım).
        $mahalle = [
            ['Kükürtlü', 'Osmangazi', 40.1919, 29.0396], ['Çekirge', 'Osmangazi', 40.1986, 29.0183],
            ['Hamitler', 'Osmangazi', 40.2311, 29.0436], ['Panayır', 'Osmangazi', 40.2203, 29.0606],
            ['Altıparmak', 'Osmangazi', 40.1900, 29.0510], ['Soğukkuyu', 'Osmangazi', 40.1957, 29.0306],
            ['Demirtaş', 'Osmangazi', 40.2652, 29.0794], ['Hocaalizade', 'Osmangazi', 40.1873, 29.0597],
            ['Beşevler', 'Nilüfer', 40.2163, 28.9772], ['Görükle', 'Nilüfer', 40.2275, 28.8745],
            ['Fethiye', 'Nilüfer', 40.2240, 28.9958], ['İhsaniye', 'Nilüfer', 40.2056, 29.0100],
            ['Ertuğrul', 'Nilüfer', 40.2132, 28.9620], ['Odunluk', 'Nilüfer', 40.2120, 28.9846],
            ['Ataevler', 'Nilüfer', 40.2170, 28.9900], ['Yavuzselim', 'Yıldırım', 40.1872, 29.0897],
            ['Değirmenönü', 'Yıldırım', 40.1919, 29.1018], ['Millet', 'Yıldırım', 40.1800, 29.0790],
            ['Mimarsinan', 'Yıldırım', 40.2055, 29.1105], ['Emirsultan', 'Yıldırım', 40.1840, 29.0800],
        ];
        $sokak = ['Atatürk Cad.', 'Cumhuriyet Cad.', 'Gazi Sk.', 'Lale Sk.', 'Menekşe Sk.', 'Çınar Sk.',
            'Fatih Sultan Mehmet Blv.', 'İstiklal Sk.', 'Zambak Sk.', 'Papatya Sk.', 'Bağlar Sk.', 'Okul Sk.',
            'Kardelen Sk.', 'Gül Sk.', 'Yıldız Sk.', 'Söğüt Sk.', 'Ihlamur Sk.', 'Pınar Sk.', 'Uludağ Cad.', 'Bahar Sk.'];
        $apt = ['Yeşil Apt.', 'Güneş Apt.', 'Huzur Sitesi', 'Park Evleri', 'Deniz Apt.', 'Bahçe Konutları', 'Ak Apt.'];
        $notlar = ['Zil çalışmıyor, gelince arayın', 'Boş damacanayı kapının önüne bırakıyor', '3. kat, asansör yok',
            'Öğleden sonra evde', 'Kapıcıya bırakılabilir', 'Köpek var, bahçe kapısını kapatın', 'Fatura isteyecek'];

        $kullanilan = [];
        $musteri = [];
        $satir = ['customers' => [], 'customer_phones' => [], 'customer_addresses' => []];
        for ($i = 0; $i < self::MUSTERI; $i++) {
            $is = mt_rand(1, 100) <= 7;
            $ad = $is
                ? $isyeri[$i % count($isyeri)].($i >= count($isyeri) ? ' '.$mahalle[$i % count($mahalle)][0] : '')
                : (mt_rand(0, 1) ? $erkek[array_rand($erkek)] : $kadin[array_rand($kadin)]).' '.$soyad[array_rand($soyad)];
            $id = (string) Str::uuid7();
            [$mah, $ilce, $lat, $lng] = $mahalle[mt_rand(0, count($mahalle) - 1)];
            do {
                $tel = '05'.[30, 32, 33, 35, 36, 38, 41, 42, 43, 44, 45, 50, 52, 53, 55][mt_rand(0, 14)]
                    .mt_rand(100, 999).mt_rand(1000, 9999);
            } while (isset($kullanilan[$tel]));
            $kullanilan[$tel] = true;
            $zaman = now()->subDays(mt_rand(50, 900))->subMinutes(mt_rand(0, 1440));
            $satir['customers'][] = [
                'id' => $id, 'tenant_id' => $this->t, 'name' => $ad, 'code' => 100 + $i,
                'note' => mt_rand(1, 100) <= 6 ? $notlar[array_rand($notlar)] : null,
                'balance_kurus' => 0, 'updated_occurred_at' => $zaman,
            ];
            $telefonlar = [$tel];
            if ($is || mt_rand(1, 100) <= 12) {
                $telefonlar[] = '0224'.mt_rand(200, 499).mt_rand(1000, 9999);
            }
            foreach ($telefonlar as $j => $no) {
                $satir['customer_phones'][] = [
                    'id' => (string) Str::uuid7(), 'tenant_id' => $this->t, 'customer_id' => $id,
                    'phone_e164' => '+90'.substr($no, 1), 'phone_last10' => substr($no, 1),
                    'label' => $j === 0 ? ($is ? 'İş' : 'Cep') : 'Sabit', 'is_primary' => $j === 0,
                    'updated_occurred_at' => $zaman,
                ];
            }
            $konum = mt_rand(1, 100) <= 82;
            $satir['customer_addresses'][] = [
                'id' => (string) Str::uuid7(), 'tenant_id' => $this->t, 'customer_id' => $id,
                'label' => $is ? 'İş yeri' : 'Ev',
                'address_text' => "{$mah} Mah. ".$sokak[array_rand($sokak)].' No:'.mt_rand(1, 140)
                    .(mt_rand(0, 2) ? ' '.$apt[array_rand($apt)].' D:'.mt_rand(1, 24) : ''),
                'region' => $ilce,
                'lat' => $konum ? round($lat + (mt_rand(-600, 600) / 100000), 6) : null,
                'lng' => $konum ? round($lng + (mt_rand(-800, 800) / 100000), 6) : null,
                'is_primary' => true, 'updated_occurred_at' => $zaman,
            ];
            // Sıklık: müşterilerin %20'si siparişlerin çoğunu verir (gerçek bayi dağılımı).
            $musteri[] = [
                'id' => $id,
                'sik' => $is ? 6 : (mt_rand(1, 100) <= 20 ? 5 : (mt_rand(1, 100) <= 50 ? 2 : 1)),
                'veresiye' => $is || mt_rand(1, 100) <= 14,
                'tup' => mt_rand(1, 100) <= 18,
                'tel' => $tel,
            ];
            $this->bakiye[$id] = 0;
        }
        foreach ($satir as $tablo => $s) {
            foreach (array_chunk($s, 500) as $parca) {
                DB::table($tablo)->insert($parca);
            }
        }

        return $musteri;
    }

    private function isletme(): void
    {
        $alan = [
            'business_name' => 'Yıldız Su ve Tüp', 'owner_name' => 'Hasan Yıldız',
            'phone' => '0224 418 22 10', 'whatsapp' => '0532 418 22 10',
            'address_text' => 'Kükürtlü Mah. Uludağ Cad. No:48/A, Osmangazi / Bursa',
            'tax_office' => 'Osmangazi', 'tax_number' => '9876543210',
            'opens_at' => '08:00', 'closes_at' => '20:00',
            'receipt_note' => 'Bizi tercih ettiğiniz için teşekkürler.',
            'updated_occurred_at' => now(),
        ];
        if (Schema::hasColumn('tenant_settings', 'expense_categories')) {
            $alan['expense_categories'] = json_encode(['Yakıt', 'Yemek', 'Bakım', 'Kırtasiye', 'Diğer'], JSON_UNESCAPED_UNICODE);
        }
        DB::table('tenant_settings')->updateOrInsert(['tenant_id' => $this->t], $alan);
    }

    // ── Siparişler ───────────────────────────────────────────────────────────────────────────

    /**
     * @param  array{patron: string, tezgah: string, kuryeler: list<string>}  $ekip
     * @param  array<string, array{id: string, ad: string, fiyat: int, birim: string, agirlik: int}>  $urun
     * @param  list<array{id: string, sik: int, veresiye: bool, tup: bool, tel: string}>  $musteri
     */
    private function siparisler(array $ekip, array $urun, array $musteri): void
    {
        $havuz = [];
        foreach ($musteri as $i => $m) {
            for ($k = 0; $k < $m['sik']; $k++) {
                $havuz[] = $i;
            }
        }
        $simdi = now('Europe/Istanbul');
        for ($g = self::GUN; $g >= 0; $g--) {
            $gun = $simdi->copy()->subDays($g)->startOfDay();
            $haftaGunu = $gun->dayOfWeekIso;
            $adet = (int) round(($haftaGunu === 7 ? 22 : ($haftaGunu === 6 ? 40 : 52)) * mt_rand(85, 118) / 100);
            $saatler = [];
            for ($i = 0; $i < $adet; $i++) {
                // Yoğunluk: sabah 10–12 ve akşam 17–19 tepe.
                $saat = [8, 9, 9, 10, 10, 10, 11, 11, 11, 12, 12, 13, 14, 15, 16, 17, 17, 18, 18, 19][mt_rand(0, 19)];
                $saatler[] = $gun->copy()->setTime($saat, mt_rand(0, 59), mt_rand(0, 59));
            }
            usort($saatler, fn ($a, $b) => $a <=> $b);
            foreach ($saatler as $an) {
                if ($an->greaterThan($simdi)) {
                    continue;
                }
                $m = $musteri[$havuz[array_rand($havuz)]];
                $this->siparis($m, $an, $g === 0 && $an->diffInMinutes($simdi) < 80, $ekip, $urun);
            }
        }
    }

    /**
     * @param  array{id: string, sik: int, veresiye: bool, tup: bool, tel: string}  $m
     * @param  array{patron: string, tezgah: string, kuryeler: list<string>}  $ekip
     * @param  array<string, array{id: string, ad: string, fiyat: int, birim: string, agirlik: int}>  $urun
     */
    private function siparis(array $m, Carbon $an, bool $acik, array $ekip, array $urun): void
    {
        $id = (string) Str::uuid7();
        $kalemler = [];
        $secilecek = $m['tup'] && mt_rand(1, 100) <= 30 ? 't12' : $this->agirlikliSec($urun);
        $kalemler[$secilecek] = $secilecek === 'd19' ? [1, 1, 2, 2, 2, 3, 4][mt_rand(0, 6)] : 1;
        if (mt_rand(1, 100) <= 12) {
            $ek = $this->agirlikliSec($urun);
            $kalemler[$ek] = ($kalemler[$ek] ?? 0) + 1;
        }
        $toplam = 0;
        $satirlar = [];
        foreach ($kalemler as $k => $adet) {
            $toplam += $urun[$k]['fiyat'] * $adet;
            $satirlar[] = [
                'id' => (string) Str::uuid7(), 'tenant_id' => $this->t, 'order_id' => $id,
                'product_id' => $urun[$k]['id'], 'product_name' => $urun[$k]['ad'],
                'unit_price_kurus' => $urun[$k]['fiyat'], 'unit' => $urun[$k]['birim'],
                'is_custom' => false, 'qty' => $adet, 'line_total_kurus' => $urun[$k]['fiyat'] * $adet,
            ];
        }
        $iptal = ! $acik && mt_rand(1, 100) <= 3;
        // Teslimlerin %75'i kuryede, kalanı dükkândan (patron ya da tezgâh) gider.
        $kurye = mt_rand(1, 100) <= 75 ? $ekip['kuryeler'][mt_rand(0, count($ekip['kuryeler']) - 1)] : null;
        $teslimEden = $kurye ?? (mt_rand(0, 1) ? $ekip['patron'] : $ekip['tezgah']);
        $atanan = $acik && mt_rand(1, 100) <= 35 ? null : $kurye;
        $teslimAni = $an->copy()->addMinutes(mt_rand(18, 75));
        $durum = $acik ? 'open' : ($iptal ? 'cancelled' : 'delivered');
        $odeme = null;
        if ($durum === 'delivered') {
            $r = mt_rand(1, 100);
            $odeme = $r <= 54 ? 'nakit' : ($r <= 76 ? 'kart' : ($r <= 83 ? 'havale' : 'veresiye'));
            if ($odeme === 'veresiye' && ! $m['veresiye']) {
                $odeme = 'nakit';
            }
        }
        $this->ekle('orders', [
            'id' => $id, 'tenant_id' => $this->t, 'customer_id' => $m['id'], 'code' => $this->siparisKodu++,
            'assigned_user_id' => $atanan, 'delivered_by_user_id' => $durum === 'delivered' ? $teslimEden : null,
            'status' => $durum, 'total_kurus' => $toplam, 'payment_type' => $odeme,
            'note' => mt_rand(1, 100) <= 4 ? 'Boşları da alın' : null, 'occurred_at' => $an->copy()->utc(),
        ]);
        // Satırlar siparişten SONRA kuyruğa girer: ara boşaltma siparişi önce yazar (FK).
        foreach ($satirlar as $satir) {
            $this->ekle('order_lines', $satir);
        }
        $olay = fn (string $tip, Carbon $z, array $ek = []) => $this->ekle('order_events', [
            'id' => (string) Str::uuid7(), 'tenant_id' => $this->t, 'order_id' => $id, 'event_type' => $tip,
            'payload' => json_encode(['order_id' => $id] + $ek), 'client_event_id' => (string) Str::uuid7(),
            'occurred_at' => $z->copy()->utc(),
        ]);
        $olay('created', $an);
        if ($atanan !== null) {
            $olay('assigned', $an->copy()->addMinutes(2), ['assigned_user_id' => $atanan]);
        }
        if ($durum === 'cancelled') {
            $olay('cancelled', $teslimAni);
        }
        if ($durum !== 'delivered') {
            return;
        }
        $olay('delivered', $teslimAni, ['delivered_by_user_id' => $teslimEden]);
        $this->defter($m['id'], 'debit', $toplam, null, $teslimAni, $id, $teslimEden);
        if ($odeme !== 'veresiye') {
            $this->defter($m['id'], 'payment', -$toplam, $odeme, $teslimAni, $id, $teslimEden);
        }
        $gk = $an->toDateString();
        $this->gunlerHazirla($gk);
        $this->gunler[$gk]['teslim']++;
        if ($kurye !== null) {
            $this->gunler[$gk]['kurye'][$kurye] ??= ['teslim' => 0, 'nakit' => 0, 'gider' => 0];
            $this->gunler[$gk]['kurye'][$kurye]['teslim']++;
            if ($odeme === 'nakit') {
                $this->gunler[$gk]['kurye'][$kurye]['nakit'] += $toplam;
            }
        }
    }

    // ── Tahsilat · gider · kapanış · arama ───────────────────────────────────────────────────

    /**
     * Veresiye müşterileri borcunu birkaç günde bir dükkâna gelip ya da havaleyle kapatır.
     *
     * @param  array{patron: string, tezgah: string, kuryeler: list<string>}  $ekip
     * @param  list<array{id: string, sik: int, veresiye: bool, tup: bool, tel: string}>  $musteri
     */
    private function tahsilatlar(array $ekip, array $musteri): void
    {
        $simdi = now('Europe/Istanbul');
        foreach ($musteri as $m) {
            if (! $m['veresiye'] || $this->bakiye[$m['id']] <= 0 || mt_rand(1, 100) > 70) {
                continue;
            }
            $tutar = (int) (round($this->bakiye[$m['id']] * mt_rand(40, 100) / 100 / 5000) * 5000);
            if ($tutar <= 0) {
                continue;
            }
            $an = $simdi->copy()->subDays(mt_rand(0, 12))->setTime(mt_rand(9, 18), mt_rand(0, 59));
            if ($an->greaterThan($simdi)) {
                $an = $simdi->copy()->subMinutes(30);
            }
            $odeme = mt_rand(1, 100) <= 65 ? 'nakit' : 'havale';
            $this->defter($m['id'], 'payment', -$tutar, $odeme, $an, null, $ekip['patron'], 'Eski borç ödemesi');
        }
    }

    /** @param  array{patron: string, tezgah: string, kuryeler: list<string>}  $ekip */
    private function giderler(array $ekip): void
    {
        $kategori = Schema::hasColumn('ledger_entries', 'category');
        $simdi = now('Europe/Istanbul');
        $yaz = function (int $tutar, string $kat, string $not, string $kim, Carbon $an) use ($kategori): void {
            $satir = [
                'id' => (string) Str::uuid7(), 'tenant_id' => $this->t, 'customer_id' => null,
                'entry_type' => 'expense', 'amount_kurus' => $tutar, 'payment_type' => 'nakit',
                'note' => $not, 'occurred_at' => $an->copy()->utc(), 'client_event_id' => (string) Str::uuid7(),
                'collected_by_user_id' => $kim,
            ];
            if ($kategori) {
                $satir['category'] = $kat;
            }
            $this->ekle('ledger_entries', $satir);
            $gk = $an->toDateString();
            $this->gunlerHazirla($gk);
            $this->gunler[$gk]['gider'] += $tutar;
            if (isset($this->gunler[$gk]['kurye'][$kim])) {
                $this->gunler[$gk]['kurye'][$kim]['gider'] += $tutar;
            }
        };
        for ($g = self::GUN; $g >= 0; $g--) {
            $gun = $simdi->copy()->subDays($g);
            foreach ($ekip['kuryeler'] as $k) {
                if (mt_rand(1, 100) <= 40) {
                    $an = $gun->copy()->setTime(mt_rand(8, 11), mt_rand(0, 59));
                    if ($an->lessThan($simdi)) {
                        $yaz(mt_rand(45, 95) * 1000, 'Yakıt', 'Benzin', $k, $an);
                    }
                }
            }
            $an = $gun->copy()->setTime(12, mt_rand(10, 50));
            if ($gun->dayOfWeekIso !== 7 && $an->lessThan($simdi)) {
                $yaz(mt_rand(28, 60) * 1000, 'Yemek', 'Öğle yemeği', $ekip['patron'], $an);
            }
            if (mt_rand(1, 100) <= 9) {
                $an = $gun->copy()->setTime(mt_rand(13, 17), mt_rand(0, 59));
                if ($an->lessThan($simdi)) {
                    $yaz(mt_rand(15, 60) * 5000, 'Bakım', ['Lastik tamiri', 'Yağ değişimi', 'Fren balatası'][mt_rand(0, 2)],
                        $ekip['patron'], $an);
                }
            }
        }
    }

    /**
     * Geçmiş günler akşam kapatılır: önce kuryeler sayılıp devralınır, sonra gün. Üç gün önceki
     * gün kapatılmamış bırakılır (gerçek bayide de olur; "kapanmamış gün" uyarısı görünsün).
     *
     * @param  array{patron: string, tezgah: string, kuryeler: list<string>}  $ekip
     */
    private function kapanislar(array $ekip): void
    {
        $bugun = now('Europe/Istanbul')->toDateString();
        $atla = now('Europe/Istanbul')->subDays(3)->toDateString();
        ksort($this->gunler);
        foreach ($this->gunler as $gk => $g) {
            if ($gk >= $bugun || $gk === $atla) {
                continue;
            }
            $aksam = Carbon::parse($gk.' 21:30', 'Europe/Istanbul');
            foreach ($g['kurye'] as $kurye => $k) {
                $beklenen = $k['nakit'] - $k['gider'];
                $sayilan = mt_rand(1, 100) <= 8 ? $beklenen - mt_rand(1, 4) * 500 : $beklenen;
                $devir = (string) Str::uuid7();
                $this->ekle('cash_handovers', [
                    'id' => $devir, 'tenant_id' => $this->t, 'from_user_id' => $kurye, 'to_user_id' => $ekip['patron'],
                    'counted_cash_kurus' => $sayilan, 'expected_cash_kurus' => $beklenen,
                    'diff_kurus' => $sayilan - $beklenen, 'occurred_at' => $aksam->copy()->utc(),
                ]);
                $this->ekle('day_closings', [
                    'id' => (string) Str::uuid7(), 'tenant_id' => $this->t, 'scope' => 'courier', 'user_id' => $kurye,
                    'delivery_count' => $k['teslim'], 'total_collected_kurus' => $k['nakit'],
                    'cash_nakit_kurus' => $k['nakit'], 'cash_kart_kurus' => 0, 'cash_havale_kurus' => 0, 'open_credit_kurus' => 0, 'expected_cash_kurus' => $beklenen,
                    'counted_cash_kurus' => $sayilan, 'diff_kurus' => $sayilan - $beklenen,
                    'cash_handover_id' => $devir, 'occurred_at' => $aksam->copy()->utc(),
                ]);
            }
            $beklenen = $g['nakit'] - $g['gider'];
            $this->ekle('day_closings', [
                'id' => (string) Str::uuid7(), 'tenant_id' => $this->t, 'scope' => 'day', 'user_id' => null,
                'delivery_count' => $g['teslim'], 'total_collected_kurus' => $g['nakit'] + $g['kart'] + $g['havale'],
                'cash_nakit_kurus' => $g['nakit'], 'cash_kart_kurus' => $g['kart'], 'cash_havale_kurus' => $g['havale'],
                'open_credit_kurus' => 0, 'expected_cash_kurus' => $beklenen, 'counted_cash_kurus' => $beklenen, 'diff_kurus' => 0,
                'occurred_at' => $aksam->copy()->addMinutes(25)->utc(),
            ]);
        }
    }

    /** @param  list<array{id: string, sik: int, veresiye: bool, tup: bool, tel: string}>  $musteri */
    private function aramalar(array $musteri): void
    {
        $simdi = now('Europe/Istanbul');
        for ($g = 14; $g >= 0; $g--) {
            $adet = mt_rand(25, 45);
            for ($i = 0; $i < $adet; $i++) {
                $an = $simdi->copy()->subDays($g)->setTime(mt_rand(8, 19), mt_rand(0, 59));
                if ($an->greaterThan($simdi)) {
                    continue;
                }
                $kayitsiz = mt_rand(1, 100) <= 8;
                $m = $musteri[mt_rand(0, count($musteri) - 1)];
                $no = $kayitsiz ? '05'.mt_rand(30, 55).mt_rand(1000000, 9999999) : $m['tel'];
                $yon = mt_rand(1, 100) <= 12 ? 'missed' : 'incoming';
                $this->ekle('call_logs', [
                    'id' => (string) Str::uuid7(), 'tenant_id' => $this->t,
                    'customer_id' => $kayitsiz ? null : $m['id'],
                    'phone_e164' => '+90'.substr($no, 1), 'phone_last10' => substr($no, 1),
                    'direction' => $yon, 'outcome' => $yon === 'missed' ? null : 'Sipariş alındı',
                    'occurred_at' => $an->copy()->utc(), 'updated_occurred_at' => $an->copy()->utc(),
                ]);
            }
        }
    }

    // ── Yardımcılar ──────────────────────────────────────────────────────────────────────────

    private function defter(
        string $musteri, string $tip, int $tutar, ?string $odeme, Carbon $an,
        ?string $siparis, ?string $kim, ?string $not = null,
    ): void {
        $this->ekle('ledger_entries', [
            'id' => (string) Str::uuid7(), 'tenant_id' => $this->t, 'customer_id' => $musteri,
            'entry_type' => $tip, 'amount_kurus' => $tutar, 'payment_type' => $odeme,
            'related_order_id' => $siparis, 'note' => $not, 'occurred_at' => $an->copy()->utc(),
            'client_event_id' => (string) Str::uuid7(), 'collected_by_user_id' => $kim,
        ]);
        $this->bakiye[$musteri] += $tutar;
        if ($odeme !== null) {
            $gk = $an->toDateString();
            $this->gunlerHazirla($gk);
            // Ödeme türüne göre kova; tutar imzalıdır (payment eksi), kasaya giren artıdır.
            match ($odeme) {
                'nakit' => $this->gunler[$gk]['nakit'] -= $tutar,
                'kart' => $this->gunler[$gk]['kart'] -= $tutar,
                'havale' => $this->gunler[$gk]['havale'] -= $tutar,
                default => null,
            };
        }
    }

    private function gunlerHazirla(string $gk): void
    {
        $this->gunler[$gk] ??= ['teslim' => 0, 'nakit' => 0, 'kart' => 0, 'havale' => 0, 'gider' => 0, 'kurye' => []];
    }

    /** @param  array<string, array{id: string, ad: string, fiyat: int, birim: string, agirlik: int}>  $urun */
    private function agirlikliSec(array $urun): string
    {
        $r = mt_rand(1, array_sum(array_column($urun, 'agirlik')));
        foreach ($urun as $k => $u) {
            $r -= $u['agirlik'];
            if ($r <= 0) {
                return $k;
            }
        }

        return 'd19';
    }

    /** @param  array<string, mixed>  $satir */
    private function ekle(string $tablo, array $satir): void
    {
        $this->kuyruk[$tablo][] = $satir;
        if (count($this->kuyruk[$tablo]) >= 500) {
            $this->bosalt();
        }
    }

    /** FK sırasıyla yazar: önce siparişler, sonra onlara bağlananlar. */
    private function bosalt(): void
    {
        foreach (['orders', 'order_lines', 'order_events', 'ledger_entries', 'cash_handovers', 'day_closings', 'call_logs'] as $tablo) {
            // TOPLU EKLEME TEK KOLON KÜMESİ İSTER: gider satırı `category` taşır, diğerleri
            // taşımaz; eksik kolon null ile tamamlanır, yoksa değerler yanlış kolona kayar.
            $satirlar = $this->kuyruk[$tablo] ?? [];
            $kolonlar = [];
            foreach ($satirlar as $satir) {
                $kolonlar += array_fill_keys(array_keys($satir), null);
            }
            foreach (array_chunk($satirlar, 500) as $parca) {
                DB::table($tablo)->insert(array_map(fn (array $r) => $r + $kolonlar, $parca));
            }
            $this->kuyruk[$tablo] = [];
        }
    }
}
