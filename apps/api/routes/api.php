<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DeviceController;
use App\Http\Controllers\Api\GeocodeController;
use App\Http\Controllers\Api\HaritaController;
use App\Http\Controllers\Api\LocationController;
use App\Http\Controllers\Api\RotaCizgisiController;
use App\Http\Controllers\Api\RouteController;
use App\Http\Controllers\Api\SenkronDenetimController;
use App\Http\Controllers\Api\SyncController;
use App\Http\Controllers\Api\TeamController;
use App\Http\Controllers\Api\VersionController;
use Illuminate\Support\Facades\Route;

/*
| Sipario API v1.
| Public: giriş + sürüm. Kayıt YOKTUR (mobilde üyelik açma kırmızı çizgidir; hesap yalnız
| sitede açılır). İkisi de kiracı verisine dokunmaz.
| Korumalı grup: önce `tenant` (kiracı bağlamını token'dan kurar + isteği transaction'a sarar),
| sonra `auth:sanctum` (kullanıcıyı RLS altında yükler). Sıra önemlidir.
*/

Route::prefix('v1')->group(function () {
    // --- Public -----------------------------------------------------------------
    // throttle:login — kaba kuvvet / kimlik bilgisi doldurma sınırı (F1). Limitler AppServiceProvider'da.
    Route::post('/auth/login', [AuthController::class, 'login'])
        ->middleware('throttle:login')
        ->name('api.auth.login');

    // Parola sıfırlama isteği (public) — mobilde kurtarma yolu YOKTU (2026-08-13).
    // Yanıt HER KOŞULDA nötrdür (hesap numaralandırması), gerekçe controller'da.
    // Ayrı sınırlayıcı: `login`in kotasını paylaşmaz — parolasını unutan kullanıcının giriş
    // hakkını tüketmemeli (gerekçe AppServiceProvider'da).
    Route::post('/auth/parola-sifirla', [AuthController::class, 'parolaSifirla'])
        ->middleware('throttle:parola-sifirla')
        ->name('api.auth.parola-sifirla');

    // Sözleşme sürümü — kimliksiz okunabilir (gerekçe controller'da). Token'ı olmayan taraf
    // (durum çubuğu, dağıtım doğrulaması, saha arızasında "sunucu mu eski, telefon mu") da
    // sunucunun hangi sürümü koştuğunu sorabilmeli.
    Route::get('/version', [VersionController::class, 'show'])
        ->middleware('throttle:api')
        ->name('api.version');

    // --- Korumalı ---------------------------------------------------------------
    // throttle:api — kullanıcı/IP başına genel hız sınırı (çalınan token istismarı + DoS yüzeyi).
    // `oturum` ara katmanı `auth:sanctum`tan ÖNCE: düşürülmüş token'a sebebini söyleyen tek yer
    // (tek hesap = tek cihaz). Sanctum sırayı ona bırakmaz — süresi geçmiş token'ı çıplak 401 ile
    // reddederdi ve eski telefon neden çıktığını öğrenemezdi.
    Route::middleware(['throttle:api', 'tenant', 'oturum', 'auth:sanctum'])->group(function () {
        Route::get('/auth/me', [AuthController::class, 'me'])->name('api.auth.me');
        Route::post('/auth/logout', [AuthController::class, 'logout'])->name('api.auth.logout');

        // YÖNETİCİ ONAYI (2026-08-18) — "bu ekrana dokunan gerçekten sen misin?".
        // Kapatılmış bir gün hesabını geri almak gibi geri döndürülebilir ama ağır işlemler
        // önce buradan geçer. `throttle:login` bilinçli: bu bir parola denemesidir ve giriş
        // ekranıyla AYNI kaba kuvvet bütçesini paylaşmalı — ayrı bir kota açmak, kilitli giriş
        // ekranını yan kapıdan zorlamaya izin vermek olurdu.
        Route::post('/auth/parola-dogrula', [AuthController::class, 'parolaDogrula'])
            ->middleware('throttle:login')
            ->name('api.auth.parola-dogrula');

        Route::get('/devices', [DeviceController::class, 'index'])->name('api.devices.index');
        Route::post('/devices', [DeviceController::class, 'store'])->name('api.devices.store');
        Route::get('/devices/{device}', [DeviceController::class, 'show'])->name('api.devices.show');

        // Senkron: tek yazma yüzeyi (push) + tek okuma yüzeyi (pull). İstemci başka bir yazma
        // endpoint'i görmez; müşteri/sipariş CRUD yerelde Drift + outbox, sunucuya buradan yansır.
        Route::post('/sync/push', [SyncController::class, 'push'])->name('api.sync.push');
        Route::get('/sync/pull', [SyncController::class, 'pull'])->name('api.sync.pull');

        // İki yönlü denetim (2026-12-01): telefon ile sunucu eksiklerini karşılaştırır. YALNIZ
        // OKUR; telefonda olup sunucuda olmayan satır yine `sync/push` ile gelir.
        Route::get('/sync/denetim', [SenkronDenetimController::class, 'ozet'])->name('api.sync.denetim');
        Route::get('/sync/denetim/kova', [SenkronDenetimController::class, 'kova'])->name('api.sync.denetim.kova');
        Route::post('/sync/denetim/satirlar', [SenkronDenetimController::class, 'satirlar'])
            ->name('api.sync.denetim.satirlar');

        // "Oto Sırala (rota)" — SIRA ÖNERİSİ döner ve sunucu-sahipli kontörü düşer; siparişlere
        // YAZMAZ. Yazma yine tek yüzeyden (sync push → sort_set) geçer, yukarıdaki kural bozulmaz.
        // Ek `throttle:rota` (inceleme bulgusu 2026-07-29): kontör ön-bakışı KİLİTSİZ ve paralı
        // Google çağrısı kilitten ÖNCE koşuyor — sınır olmasa 1 kontörlü bayinin 5 cihazı aynı
        // anda basıp 1 kontöre karşılık 5 ücretli çağrı yakabilirdi. Geocode ile aynı çare:
        // parayla ölçülen uç nokta kiracı başına ayrıca sınırlanır.
        Route::post('/orders/auto-route', [RouteController::class, 'autoRoute'])
            ->middleware('throttle:rota')
            ->name('api.orders.auto-route');

        // Haritadaki durakları GERÇEK YOLLARDAN bağlayan çizgi (2026-09-29). Kontör düşmez
        // (çizim, sıralama değil); maliyeti önbellek + kiracı başına dakikalık sınır tutar.
        // Koordinat değil sipariş kimliği alır — ham koordinat alan bir uç bedava bir Google
        // aracısı olurdu.
        Route::post('/rota/cizgi', [RotaCizgisiController::class, 'ciz'])
            ->middleware('throttle:rota-cizgi')
            ->name('api.rota.cizgi');

        // "Adresten Konum Al" — serbest adres metnini ADAY koordinatlara çevirir; hiçbir şey
        // YAZMAZ (seçilen koordinat yine sync push ile gider). Sağlayıcı anahtarı yalnız
        // sunucuda durur. Ek `throttle:geocode`: bu uç nokta parayla ölçülür, kiracı başına
        // dakikalık + günlük tavanı vardır (genel `throttle:api` yeterli değil).
        Route::post('/geocode', [GeocodeController::class, 'search'])
            ->middleware('throttle:geocode')
            ->name('api.geocode.search');

        // "Canlı kurye konumu". Kalp atışını HERKES gönderir (patron da sahadadır), listeyi
        // YALNIZ patron okur. Ek `throttle:konum`: bu uç nokta uygulama açık olduğu sürece
        // düzenli çağrılır — genel `throttle:api` (60/dk) bozuk bir istemci döngüsüne karşı
        // fazla cömerttir ve o döngü kullanıcının GERÇEK isteklerinin hakkını yerdi. Kullanıcı
        // başına 6/dk, meşru ~30 sn'lik aralığın üç katı pay bırakır (limit AppServiceProvider'da).
        Route::post('/locations/heartbeat', [LocationController::class, 'heartbeat'])
            ->middleware('throttle:konum')
            ->name('api.locations.heartbeat');

        // Ekip üyesinin GİRİŞ BİLGİLERİ (kullanıcı adı/parola). Senkron yolundan AYRI ve
        // bilinçli olarak ONLINE: kimlik yüzeyi offline kuyruğa açılmaz (ayrıntı controller'da).
        // `role:patron` şart — kurye kendi ya da arkadaşının parolasını değiştiremez.
        Route::patch('/team/{user}/credentials', [TeamController::class, 'credentials'])
            ->middleware('role:patron')
            ->name('api.team.credentials');

        // Yalnız patron: kuryenin diğer kuryeleri haritada görmesi için iş gerekçesi yok
        // (KVKK veri minimizasyonu — verilmeyen yetki sızdırılamaz). Aksi rolde 403.
        Route::get('/locations/live', [LocationController::class, 'live'])
            ->middleware('role:patron')
            ->name('api.locations.live');
    });

    // HARİTA KAROSU (2026-09-26) — CARTO anahtarı sunucuda kalır. AYRI GRUP ve bilerek: genel
    // `throttle:api` (60/dk) tek bir harita açılışını yarım bırakırdı (ekran başına 20-40 karo).
    // `tenant` + `auth:sanctum` yine şart: kimlik `users` üzerinden çözülür ve RLS kiracı
    // bağlamı olmadan kullanıcıyı göremez. Kiracı verisi TAŞIMAZ — izolasyon matrisinde karşılığı
    // "karo kiracıdan bağımsızdır, kotayı paylaşmaz" senaryosudur.
    Route::middleware(['throttle:harita', 'tenant', 'oturum', 'auth:sanctum'])->group(function () {
        Route::get('/harita/karo/{stil}/{z}/{x}/{dosya}', [HaritaController::class, 'karo'])
            ->whereNumber(['z', 'x'])
            ->name('api.harita.karo');
    });
});
