# PLAN.md — Yol Haritası ve Devir Durumu

> **Nasıl kullanılır:** Her oturuma başlarken Claude'a bu dosyayı, `BRIEF.md`'yi ve
> `DECISIONS.md`'yi okut. Vardiyanı bitirirken Claude'a "PLAN.md'nin güncel durum
> bölümünü güncelle" de — sonraki kişi kaldığın yerden devam eder. Sohbet geçmişi
> paylaşılmaz; **bu üç dosya + git geçmişi projenin tek ortak hafızasıdır.**
>
> ## ▶ VARDİYAYA BAŞLIYORSAN
> Doğruca **`## Güncel durum` → `🔻 VARDİYA DEVİR NOTU`** bölümüne git (bu dosyada, aşağıda).
> Orada ne yapıldığı, ne yapılmadığı ve **sıradaki işler adım adım** yazılıdır. Aşağıdaki
> ilerleme panosu ve faz tabloları ARKA PLANDIR; günlük iş o bölümdedir.
> Eski devir notları ve eski kararlar `docs/arsiv/` altındadır (2026-12-13'te bölündü).

## İlerleme panosu (SABİT — her vardiya sonunda güncellenir)

> **Genel proje: ~%78** (2026-07-17 DÜZELTME tabanı: eski %79 yalnız sunucu+veri katmanını sayıyordu —
> UI eforu "4b · Saha UI" satırıyla panoya eklendi.)
> **Faz 4: ~%92** · **Faz 5: ~%93** · **Faz 6: ~%22** · **4b UI: ✅ KAPANDI (Dilim 1+2+3+4)**
> _(**2026-08-09 — ÜRÜN CANLIDA (2026-08-07'den beri) ama pano yüzdesi DEĞİŞMEDİ ve bu bilinçli.**
> Üretim altyapısı (TR VPS + Coolify + TLS + sabit adres) bu panoda hiçbir zaman ayrı bir faz olarak
> sayılmamıştı; Faz 5 ve Faz 7'nin altyapı önkoşuluydu ve pano zaten o fazların kalanını "DIŞSAL
> girdiler" diye işaretliyordu. Canlıya çıkmak **Faz 7'nin (Antalya pilotu) önündeki teknik engeli
> kaldırdı** — pilot artık tünel adresi ezberletmeden başlayabilir; ama pilotun kendisi (gerçek bayi,
> gerçek cihaz, saha) hâlâ yapılmadı, o yüzden Faz 7 ⬜ kalıyor. Yeni bir satır açıp yüzde eklemek
> paydayı şişirirdi: altyapı bir teslim edilebilir değil, teslimatın zeminidir. Ölçüm bu vardiyada
> bizzat koşuldu: mobil **1108/1108** · API **682/682** · phpstan **0** · pint temiz.)_
> _(2026-07-29: pano YÜZDESİ DEĞİŞMEDİ ve bu bilinçli — vardiya yeni faz açmadı, mevcut ürünü
> saha geri bildirimiyle düzeltti ve dört sessiz arızayı kapattı. Faz 4/5'in kalan yüzdeleri
> hâlâ DIŞSAL girdilerde (iyzico anahtarı, mağaza hesapları, gerçek cihaz ölçümü, hukuk).
> Bitmiş işi yeniden saymak paydayı şişirir; ürün olgunlaştı, faz sınırları oynamadı.)_
> _(2026-07-21/3: **UI Dilim 4 BİTTİ — 4b TAMAMEN KAPANDI: kurye listesi sunucudan team bloğuyla,
> Drift v7 users aynası, K2 rol-yetki matrisi, atama UI, kasa devri ekranı, tek-kişilik gizleme;
> mobil 159/159 · API 174/174 · inceleme YEŞİL · APK derlendi · guzzle güvenlik yükseltmesi (4
> Dependabot uyarısı kapandı)**. KODLA YAPILABİLİR İŞ BİTTİ — kalan her şey dışsal/insan:
> YAPILACAKLAR.md + PR #11 merge + gerçek cihaz + pilot.)_

| Faz | Ağırlık | Durum | Katkı |
|-----|---------|-------|-------|
| 0 · Arayan tanıma kanıtı | %7 | ✅ kapandı — **GO KESİN** (20/20 ölçüldü 2026-08-17) | 7 |
| 1 · Temel (API/Postgres+RLS/auth) | %10 | ✅ kapandı | 10 |
| 2 · Offline çekirdek (Drift/outbox/sync) | %13 | ✅ kapandı | 13 |
| 3 · Defter (veresiye/kasa/kupon/gün sonu) | %10 | ✅ kapandı | 10 |
| 4 · Kurye (atama/teslim/kasa devri/+iOS) | %11 | 🔄 ~%92 (API✅ inceleme✅ mobil test✅; iOS açık) | ~10 |
| **4b · Saha UI (bayi+kurye ekranları)** | **%15** | ✅ **KAPANDI** (D1 giriş+kabuk+müşteri · D2 sipariş+teslim+ürün · D3 defter+tahsilat+gün-sonu · D4 kurye+kasa devri) | 15 |
| 5 · Para (site/iyzico/abonelik/panel) | %17 | 🔄 ~%93 KOD TAM (dışsal: anahtar/hukuk) | ~16 |
| 6 · Mağaza + hukuk (Play/KVKK/mesafeli) | %10 | 🔄 ~%22 (demo hesap ✅ + metin paketi ✅ + hesap-silme ✅; kalan dışsal) | ~2 |
| 7 · Antalya pilotu (2–3 bayi) | %7 | ⬜ bekliyor (saha/insan) | 0 |
| **Toplam** | **%100** | | **~%78** |

> Ağırlıklar EFOR tahminidir (fazlar eşit büyüklükte değil); genel yüzde bu ağırlıklara göre hesaplanır.
> Bir faz kapandığında Katkı = tam Ağırlık olur ve genel yüzde artar. Mevcut faz yüzdesi kaba göstergedir:
> mimari/kod/test/inceleme dört kapısına göre biçilir. **2026-07-17 ağırlık düzeltmesi:** eski tablo
> UI eforunu hiç içermiyordu; her faz "UI sonraki iş" deyip devretmiş, iş sahipsiz kalmıştı. Eski
> satırlar ×0,85 küçültüldü, %15'lik "4b · Saha UI" eklendi — genel yüzdedeki düşüş (%79→%68) gerileme
> değil, ölçeğin dürüstleşmesidir.

## İnsan gerektiren işler (SENİN SIRAN — otonom modda bunlara takılmam, listeye yazıp devam ederim)

> Kullanıcı kararı (2026-07-15): "bana sormadan ajanlarla limit bitene kadar devam et." Dışsal/insan
> gerektiren şeyleri buraya biriktiriyorum; teknik her kararı kendim verip ilerliyorum.

> **🔴 GÜNCELLEME 2026-08-09 — BU LİSTENİN BEŞ MADDESİ ARTIK GEÇERSİZ.** Aşağıda ✅/❌ ile
> işaretlendiler. Ürün canlıya geçtiği için listenin dünyası değişti: "tünel + saha sunucusu"
> varsayımıyla yazılmış maddeler artık farklı anlam taşıyor. **Bugünün gerçek listesi
> yukarıdaki 2026-08-09 devir notunun "SIRADAKİ İŞLER" bölümüdür.**

- **[✅ KAPANDI — 2026-08-17]** ~~Coolify → Environment Variables denetimi.~~ `APP_KEY` 2026-08-09'da
  kapandı; `MAIL_*` 2026-08-15'te tanımlı ölçüldü ve **2026-08-17'de test sunucusunda gerçekten posta
  gittiği doğrulandı** (yani `log` değil `smtp`); `GEOCODING_DRIVER` + `ROTA_SURUCU=google` çalışır
  durumda. `IYZICO_*` **askıya alındı** (aşağıya bakınız) — denetlenecek bir şey kalmadı.
- **[✅ TAMAMEN KAPANDI — 2026-08-18, UÇTAN UCA ÖLÇÜLDÜ]** ~~Makine dışı yedek kararı.~~ S3
  ertelendi; her sabah 08:00'de indirme bağlantısı `YEDEK_EPOSTA` adresine postalanıyor.
  Kullanıcı değişkeni panelde tanımladı; **bu vardiyada gerçekten bağlandı ve postanın çıktığı
  görüldü:** `yedek:baglanti-gonder` → çıkış kodu **0**, `App\Mail\YedekHazir … DONE`,
  `failed_jobs` **0**. ⚠️ **Tanımlamak yetmedi:** koşan kap 3 günlüktü, `config('yedek.eposta')`
  boş dönüyordu — değişken ancak REDEPLOY'la indi. (Sınır aynen duruyor: yedeğin makine dışına
  çıkması insanın postayı açıp indirmesine bağlıdır, otomatik uzak kopyanın yerini tutmaz.)
- **[✅ KAPANDI]** ~~Mobil doğrulama partnerin Flutter'lı makinesinde~~ — **bu makinede Flutter VAR**
  (`C:\flutter`); 2026-08-09'da `flutter test` burada koşuldu: **1108/1108**.
- **[✅ KAPANDI]** ~~`dev→main` PR (#11) merge kararı~~ — birleştirme yapıldı (`86c418b`) ve canlı
  artık `main`'i izliyor. **AMA DİKKAT:** `main` şu an `dev`'den 2 commit geride; her vardiya sonunda
  birleştirme yeniden gerekiyor — bu artık rutin bir adım, tek seferlik karar değil.
- **[⏸️ ASKIYA ALINDI — 2026-08-17, kullanıcı kararı]** ~~iyzico **üretim** hesabı + API anahtarları~~
  ve ~~e-arşiv fatura sağlayıcı~~. **Gündeme alınmaz, sorulmaz** — yeniden açılması ancak yeni bir
  kullanıcı kararıyla olur. Kod tarafı hazır ve fail-closed duruyor; askı kalktığı gün geçerli olacak
  pazarlıksız şart burada saklı: `IyzicoPaymentGateway::verify()` iyzico'ya sunucu-sunucu geri-sorgu +
  IYZWSv2 imza doğrulaması yapmalı, sandbox'ta forged-body reddi ayrıca sınanmalı (smoke-test YETMEZ —
  gövde-güven = bedava abonelik açığı).
- **[Faz 5c ortam]** `sipario_panel` DB rolü küme düzeyinde ELLE kuruldu (mevcut container); **CI/yeni makinede rol SQL'i elle koşulmalı** (Faz 1 sipario_app deseni). `.env`/`.env.example`'a `DB_PANEL_USERNAME=sipario_panel` + `DB_PANEL_PASSWORD=...` eklenmeli (config default'u var, testler yeşil; araç `.env*`'i koruyor).
- **[GÜNCELLEME — TEK SEFERLİK ELLE KURULUM GEREKİYOR]** Güncelleme bandı bağlanmamıştı (2026-07-28 bulgusu, düzeltildi). Ama düzeltme KENDİNİ TAŞIYAMAZ: telefondaki mevcut uygulamada bant kodu ağaçta olmadığı için hiçbir release ona bant gösteremez. **Bir kez elle** yeni CI APK'sını (`saha` release'indeki `saha-arm64.apk`) kurmak gerekiyor; ondan sonrası kendiliğinden yürür. Not: imza uyuşmazlığı çıkarsa (cihazdaki uygulama elle/debug imzalı kurulduysa) tek seferlik sil + kur — veri sunucudan geri gelir.
- **[KONUM — SÜRÜCÜ `kademeli`: GOOGLE ÖNCE, YANDEX GEREKTİĞİNDE]** Kullanıcı kararı 2026-07-29/2 (ilk `coklu` tasarımını geri çevirdi: *"iki sonucu birleştirme; Google ve Yandex ayrı görünsün, doğrusunu ben seçeyim"* + kota gerçeği): her sorgu önce **Google**'a gider; **Yandex yalnız Google BİNA kesinliğinde aday veremezse** ve **günlük tavana kadar** sorulur (`YANDEX_DAILY_LIMIT=900`, global — 1000/gün limiti hesabın tamamına ait, yüz kullanıcı bir günde eritebilir). Sonuçlar **BİRLEŞTİRİLMEZ**: her aday "Google"/"Yandex" etiketiyle ayrı satır, seçim kullanıcıda. Tavan dolunca ya da bir sağlayıcı arızalanınca özellik düşmez; aynı adresin ikinci sorgusu 30 günlük önbellekten döner, kota yalnız ilk soruşta yanar. Bilinen bedel (konuşuldu): Google YANLIŞ binayı gösterirse kademe tetiklenmez, Yandex'in muhtemelen doğru adayı görünmez.
- **[✅ KAPANDI — 2026-08-17, kullanıcı doğruladı]** ~~GOOGLE ANAHTAR KISITLAMASI~~ — anahtarlar **IP ile
  kısıtlandı**, sohbete sızmış anahtarın serbest kullanımı kapandı. Geocoding API ve Routes API aynı
  projede (`142583979849`) etkin ve ölçülmüş (auto-route `engine:"google"` döndü). Kullanılan anahtar
  ikinci anahtar; ilk anahtar (proje `42963591866`) terk edildi. **Bu madde bir daha listeye alınmaz.**
- **[🟡 KARAR SENDE — 2026-08-18, ANAHTAR ÜÇÜNCÜ KEZ SOHBETE GİRDİ]** Google anahtarı (`AIzaSyBfF…`)
  bu oturumda düz metin olarak sohbete yapıştırıldı ve oturum dökümünde duruyor. **Depoya SIZMADI**
  — ölçüldü: `apps/api/.env` git tarafından hiç izlenmemiş, `.gitignore` 13-17. satırlar doğru
  kurulu (`.env` + `.env.*`, yalnız `.env.example` muaf). **Riski IP kısıtlaması sınırlıyor:**
  anahtar `187.124.191.134` dışından çalışmaz, yani serbest kullanım kapalı. Karar: ya döndürülür
  (Google Console → yeni anahtar → Coolify'da `GOOGLE_GEOCODER_KEY` + `GOOGLE_ROUTES_KEY` +
  redeploy) ya da SSH anahtarında olduğu gibi risk **bilinçli kabul** edilip bu satır kapatılır.
  ⚠️ Desen olarak not: bu bu depoda üçüncü sır sızıntısıdır (SSH özel anahtarı 2026-08-15, ilk
  Google anahtarı, şimdi bu) ve üçünde de taşıyıcı sohbetin kendisiydi — sırlar panele/`.env`e
  yazılır, konuşmaya değil.
- **[KONUM — KAPI NUMARASI BORCU KAPANDI ✅]** Ölçüldü: `"Şirinyalı Mah. 1497. Sk. No: 9"` → Google **`ROOFTOP`, `partial=false`** ile kapıyı BULDU (36.86004,30.73569); Yandex aynı sorguda hâlâ sokağa düşüyor (36.86318,30.73490). Yani `kapiNumarasiniAt` geri çekilmesini ortak koda taşımaya **gerek yok** — Google'ın kendi davranışı yeterli. Borç kapandı.
- **[KONUM — KVKK]** Adres metni sınır dışına çıkıyor ve artık **İKİ ülkeye birden**: Yandex (Rusya) + Google (ABD). Ad/telefon/müşteri kimliği ÇIKMIYOR (uç nokta kabul etmiyor, testle kilitli) ama **KVKK aydınlatma metnine "adres bilgisi coğrafi kodlama amacıyla yurt dışı sağlayıcılara aktarılır" satırı eklenmeli** — zaten bekleyen avukat işinin kapsamında. Metin sağlayıcı ADI vermemeli ya da ikisini de saymalı; sürücü bir env satırıyla değişiyor, tek isim yazmak metni bayatlatır.
- **[❌ GEÇERSİZ — YEREL VERİ ONARIMI]** Bu madde `111` kimliğine taşınmış bir yerel demo bayisini
  onarmayı tarif ediyordu. **Kimlik 2026-08-07'de `demo/demo/demo1234`'e geri döndüğü için tarif
  ettiği durum artık yok.** Yerel veritabanında `111` slug'lı bir kabuk kalmış olabilir; zararsızdır,
  canlıyı etkilemez. Tarihsel değeri olan ders korunuyor: **RLS altında `updateOrCreate` idempotent
  DEĞİLDİR** — "önce ara, yoksa ekle" deseni aramanın satırı görebildiğini varsayar.

- **[✅ KAPANDI]** ~~Demo kimliğinin geri alınması borcu~~ — `111/111/1111` → **`demo/demo/demo1234`**
  geri döndürüldü (2026-08-07, `DemoSeeder`). 2026-08-09'da `docs/magaza/inceleme-notlari.md` ve
  `scripts/saha-sunucu.ps1` de aynı değere hizalandı (üç gün boyunca bayat kalmışlardı).
  Not: bu hesabın parolası doğası gereği depoda açıktır — mağaza incelemecisi girebilsin diye.
  Riski parolanın gücü değil **kiracı izolasyonu** sınırlar: hesap yalnız kendi demo bayisini görür.
- **[⏸️ ASKIYA ALINDI — 2026-08-17, kullanıcı kararı]** ~~Apple geliştirici hesabı + D-U-N-S~~ ve
  ~~iOS~~. **Gündeme alınmaz, sorulmaz.**
- **[Faz 6 — AÇIK, zamanı var]** Google Play geliştirici hesabı + **release imza anahtarı (keystore)**
  + mağaza başvurusu; `USE_FULL_SCREEN_INTENT` "çekirdek işlev" beyanı; KVKK aydınlatma + mesafeli
  satış/ön bilgilendirme metinlerinin **hukukça onayı**. (Kullanıcı 2026-08-17: keystore için "henüz
  daha var" — acil değil, ama Play'e yükleme bu satır olmadan yapılamaz.)
- **[Faz 7]** Antalya'da 2–3 gerçek bayi + gerçek Android cihazlar (pilot).

## Fazlar

| Faz | Kapsam | Durum |
|-----|--------|-------|
| 0 | Arayan tanıma kanıtı (gerçek cihazlarda go/no-go) | ✅ **KAPANDI — GO KESİN** (şart 2026-08-17'de düştü: 20/20 ölçüm yapıldı) |
| 1 | Temel: Laravel API, Postgres+RLS, auth, izolasyon test matrisi | ✅ **KAPANDI** (güvenlik denetimi dahil, 2026-07-13) |
| 2 | Offline çekirdek: SQLite/Drift, outbox, senkron motoru, müşteri+sipariş | ✅ **ÇEKİRDEK KAPANDI — test + inceleme yeşil** (2026-07-13) |
| 3 | Defter: veresiye, kasa, ödeme tipleri, kupon, gün sonu | ✅ **KAPANDI — test + inceleme yeşil** (2026-07-14) |
| 4 | Kurye: atama, teslim kapatma, kasa devri (+iOS başlangıcı) | 🔄 **~%92** (API ✅ inceleme ✅ mobil test ✅ 2026-07-17; iOS/gerçek-cihaz açık) |
| 5 | Para: site, iyzico, abonelik kilidi, yönetim paneli | 🔄 **KOD TAM** (sunucu ✅ inceleme ✅ güvenlik ✅); ⏸️ **iyzico ASKIDA (2026-08-17 kullanıcı kararı)** — kalan dışsal: hukuk metinleri |
| 6 | Mağaza+hukuk: Play beyanları, demo hesap, KVKK/mesafeli satış | 🔄 Play ayağı açık (keystore, acil değil); ⏸️ **Apple/iOS ASKIDA (2026-08-17)** |
| 7 | Antalya pilotu: 2–3 gerçek bayi | bekliyor |

> **2026-07-29 (ikinci vardiya) — KONUM İKİ SAĞLAYICIYLA CANLI (`GEOCODING_DRIVER=kademeli`).**
> Nihai tasarım (kullanıcı iki turda şekillendirdi): her sorgu önce **Google**; **Yandex yalnız
> Google bina kesinliğinde aday veremezse** ve günlük tavana kadar (`YANDEX_DAILY_LIMIT=900`,
> global). Sonuçlar **birleştirilmez** — "Google"/"Yandex" etiketli ayrı satırlar, seçim
> kullanıcıda. (İlk `coklu` tasarımı — her sorguda ikisi + birleştirme + mutabakat rozeti —
> aynı gün geri çevrildi; alias duruyor.) Google faturalandırması bağlandı ve CANLI (ikinci
> anahtar, proje `142583979849`). Bulgular: **(kapandı)** Google kapı numarasını buluyor →
> `kapiNumarasiniAt`ı ortak koda taşımaya gerek yok. **(BULUNDU+DÜZELTİLDİ)** Google anlamsız
> sorguya `ZERO_RESULTS` değil `OK` + **"Türkiye"** dönüyordu (ülke merkezi, sınır kontrolünü
> geçiyordu) — ülke/il düzeyi adaylar artık eleniyor (testli, Yandex'e de aynı kural).
> **(AÇIK GÖZLEM)** Yandex olmayan kapı numarasını sessizce başkasına çevirip "bina" diyebiliyor.
> **Kademe canlı ölçüldü:** Google bina bulunca Yandex'e gidilmiyor (sayaç sabit); sokakta
> kalınca Yandex devrede (sayaç +1). **Testler:** API **259/259** · mobil **744/744** ·
> phpstan L6 **0** · pint temiz. **Kalan iş İNSANDA:** anahtarı "Geocoding API" + sunucu
> IP'siyle kısıtla.
>
> **OTO SIRALAMA v2 + HARİTA (2026-07-29, üçüncü iş — iki Ruflo ajanıyla paralel).** Kullanıcı
> istedi: konuma en yakından uzağa mantıklı durak sistemi + açık siparişlerin pinli haritası.
> Sunucu: `start` parametresi (zincir cihaz konumundan başlar; start yoksa eski davranış),
> `RotaMotoru` soyutlaması — **Google Routes API sürücüsü** (`computeRoutes` +
> `optimizeWaypointOrder`, gidiş-dönüş varsayımı, ≤25 ara durak, permütasyon KATI doğrulanır)
> + yakın-komşu yedeği: Google düşerse özellik ASLA 5xx vermez, kontör iki kez yanmaz. Kilit
> penceresinde HTTP yok. KVKK en dar yorum: Google'a yalnız KOORDİNAT gider (sipariş kimliği
> bile gitmez), log'a koordinat yazılmaz. `phpunit.xml`'e test sürücüsü sabitlendi — yoksa her
> test koşusu gerçek Routes'a çıkıp para yakardı. Mobil: `flutter_map 8.3.1` (SAF DART — native
> eklenti değil, bilinçli: platform kanallı paketler bu depoda widget testlerini iki kez kırdı),
> `siparis_harita.dart` ekranı (yalnız açık siparişler, `sort_index` sırasıyla NUMARALI pinler,
> cihaz işareti, "N sipariş konumsuz" bandı, karo sağlayıcı test dikişi — testler ağa çıkmaz,
> boş durumda FlutterMap hiç kurulmaz), sıralamada cihaz konumu `guvenilir` değilse `start`
> gönderilmez + toast "konum alınamadı, ilk duraktan" der. Birincil adres kuralı sıkı: ikincile
> düşülmez (liste/harita ayrışması olmasın). **Canlı ölçüm: auto-route `engine:"google"` döndü —
> Routes API konsol etkinleştirmesi çalışıyor, gerçek yol optimizasyonu devrede.**
> İnceleme turu (bağımsız ajan) sonrası: `throttle:rota` (kiracı başına 5/dk — eşzamanlı yarışın
> maliyet tavanı) · `order_ids distinct` · kapalı siparişler rotaya girmez + toast söyler ·
> permütasyon/ağ-arızası/KVKK-katılık/429 testleri eklendi.
> Ölçüm (son): API **273/273** (+14) · mobil **758/758** (+14) · analyze 0 · release APK derlendi.
>
> **AYRICA — GİRİŞ ARIZASI BULUNDU VE KAPATILDI.** Bayi doğru parolayla giriş yapamıyor, ham
> `SQLSTATE[23505] devices_pkey` görüyordu. Kök neden bir zincirdi: demo kimliği `demo`→`111`
> değişince `DemoSeeder` eski bayiyi göremedi (idempotenslik `slug`a bağlıydı — yani DEĞİŞEN
> alanın kendisine), ikinci bir bayi kurmaya başladı, global `users_email_unique` kısıtına
> çarpıp yarıda kaldı ve **kabuk bayi** bıraktı (tenant + patron var, başka hiçbir şey yok);
> `saha-sunucu.ps1` seeder hatasını `*> $null` ile yuttuğu için bu hiç görünmedi. Kullanıcı boş
> bayiye girdi ve telefonun KALICI `device_id`si eski bayinin satırında olduğu için
> `updateOrCreate` RLS altında satırı göremeyip INSERT'e düştü → birincil anahtar çakışması.
> **Üç düzeltme:** giriş artık cihaz çakışmasında DÜŞMÜYOR (log'a yazılır, 200 döner, başka
> bayinin satırına dokunulmaz) · `DemoSeeder` tek `DB::transaction` içinde koşuyor (kabuk bayi
> imkânsız) · script seeder hatasını ekrana basıyor. **Ders: RLS altında `updateOrCreate`
> idempotent DEĞİLDİR** — "önce ara, yoksa ekle" deseni aramanın satırı görebildiğini varsayar.
> ⚠️ **YEREL VERİ ONARIMI SENDE** — aşağıdaki "İnsan gerektiren işler" listesinde.

> **2026-07-29 (dördüncü iş) — DEMO VERİSİ BURSA OLDU, ADRESLER GERÇEK.** DemoSeeder 11 müşteriyi
> gerçek Bursa adresleriyle kuruyor (8 konumlu — koordinatlar canlı geocoder'dan, bina kesinliği;
> 3 bilinçli konumsuz). Eski veri silinmeden yedeklendi (~/sipario-yedekler/). Canlı doğrulama:
> giriş + Kükürtlü başlangıçlı auto-route → engine:google, 6 açık sipariş. **TELEFONDA ZORUNLU:**
> uygulama verisini temizle (ya da sil-kur) → 111/111/1111 — yoksa eski Antalya kayıtları zombi kalır.
>
> **2026-08-01 (on ikinci iş) — ROTA/HARİTA UX YENİDEN YERLEŞİMİ (rota-ux ajanı).** Başlıkta
> yalnız 'Sırala' kaldı; sekmelerin altına araç şeridi ('Harita' çipi + 'Kurye: Tümü/Ad' süzgeci);
> Oto Sırala HARİTAYA taşındı (alt ortada 'Oto Sırala · N hak', dört kilit gerekçesi tek yerde,
> istek yolda yukleniyor); oto sonrası elle kipi YOK — yeni 'Rota sırası' görünümü (sort_index,
> tutamaçsız), 'Bitti' de artık rota görünümüne döner (eski UX borcu kapandı). Bonus kusur:
> kümeden dışlanan siparişin bayat sort_index'i rota sırasını bozuyordu — küme artık tüm açık
> siparişler. Ölçüm: analyze 0 · mobil **885/885** (+5; lead bağımsız teyit etti).
>
> **2026-08-01 (on birinci iş) — SESLİ DİKTE KURALI TERSİNE + "KURYE ATA" ÇİPİ (iki saha
> düzeltmesi, lead doğrudan).** (a) Dikte: mikrofona basmak TEMİZ SAYFA açar — alandaki eski
> metin diktenin yerine geçer; oturum içindeki esler birikmeye devam eder (iki senaryoyla tarif
> edildi; eski "sonuna ekle" kuralı ve testi çevrildi). (b) Atanmamış AÇIK siparişte liste
> satırına ve detaya soluk "Kurye ata" çipi — eskiden çip yalnız doluyken çiziliyordu ve
> formun "sonra da atanabilir" vaadinin gideceği yüzey yoktu; tek-kişilik ilkesi
> `yetkiler().atama` kapısıyla korunuyor. Ölçüm: analyze 0 · mobil **880/880**.
>
> **2026-08-01 (onuncu iş) — SEKİZ SAHA İSTEĞİ, 5 AJANLI SWARM.** ① Adres alanı 3 satır (dikte
> sonu görünür) · ⑦ sesli dikte YENİDEN: kesinleşen cümleler birikir, alan silinmez, motor kendini
> kapatınca oturum tazelenir · ⑧ barkoda fener (mevcut torch API, paket yok) · ③ çağrı kartında
> açık siparişin yaşı "Hazırlanıyor · 23 dk önce" (Kotlin+Dart iki ayna) · ④ sipariş formuna
> opsiyonel kurye seçimi (mevcut atama yolu) · ⑤ "sıralanacak sipariş yok" kök nedeni: düğme
> yanlış sekmede/süzgeçte de etkindi — artık gerekçeli pasif; boş sekmeye taşınan bayat liste ve
> her build'de yeniden kurulan akış da düzeldi · ② müşteri silme (soft delete + telefon/adres
> cascade tombstone — silinen müşteri çağrı kartında dirilmez) + kara liste (rozet + 3 noktada
> sipariş engeli; ad düzenlemek damgayı ezmez) · ⑥ kapıda iskonto (defterde `discount` tipi;
> kasa 400 görür, gün sonunda "İskonto (kasaya girmedi)" ayrı satır; sunucu doğrulaması kasaya
> sızmayı kapatır). İki ajan oturum limitinde kesildi, SendMessage ile kaldıkları yerden devam.
> Ölçüm (lead, donmuş ağaç): analyze 0 · mobil **878/878** (+80) · API **298/298** (+11) ·
> phpstan 0 · pint temiz · `compileSahaReleaseKotlin` yeşil · release APK kapısı koşuldu.
> KALAN BORÇ: native çağrı kartında kara liste rozeti yok (Flutter tarafı engelliyor, kart geç
> söylüyor); order_queries 610 ve order_list/form 500 sınırı üstünde — bölme ayrı iş.
>
> **2026-07-30 (dokuzuncu iş) — AYARLAR'A "ARAYAN TANIMA" AÇ/KAPA ANAHTARI.** Tercih düz dosyada
> (`sipario_arayan.txt`, tema deseninin aynısı) çünkü kartı çizen Kotlin Flutter'sız okur; CİHAZ-YEREL,
> varsayılan AÇIK, okunamazsa AÇIK. Kapalıyken kart+bildirim+yeniden gösterim susar ama çağrı GÜNLÜĞÜ
> ve cevapsız düzeltmesi çalışır (`CallSessionWatcher kartGoster=false` ile yine başlar); Çağrı
> Simülasyonu anahtardan etkilenmez (kasıtlı deneme). Dart: `ArayanTanimaDeposu` + satır (bölümün ilk
> satırı, alt başlık seçili durumu yazar); Kotlin: `ArayanAyari.kt` + screening service kapısı.
> Ölçüm: analyze 0 · mobil **798/798** (+6) · `compileSahaReleaseKotlin` BUILD SUCCESSFUL · APK kapısı koşuldu.
>
> **2026-07-30 (sekizinci iş) — CANLI KURYE KONUMU (patron haritada herkesi görür).** Google'SIZ:
> Fleet Engine kurumsal/pahalı, Maps SDK gereksiz (CARTO var), Firebase gereksiz — kendi backend +
> mevcut geolocator; YENİ ANAHTAR YOK. Sunucu: `courier_locations` (PK=user_id, kullanıcı başına TEK
> satır — geçmiş tutulmaz, KVKK), RLS'li, `KonumDeposu` arayüzü + bind; `POST /locations/heartbeat`
> (herkes, throttle:konum 6/dk) + `GET /locations/live` (YALNIZ patron, 403 testli; taze ≤3 dk,
> >60 dk listeden düşer — karar sunucuda). Mobil: `KonumBildirici` 30 sn'de bir sessiz tur (dikiş:
> `sessizKonumOku`; hatalar sessiz, koordinat loglanmaz, arka plan izni YOK — ve artık kod da durduruyor:
> paused/hidden/detached'ta sayaç durur, resumed'da oturum varsa döner); patron haritasında kurye
> katmanı (bike ikonu, ad, bayat=soluk "X dk önce", 25 sn tazeleme; rol akıştan, patron değilse API'ye
> hiç çıkılmaz). Üç ajan: api-konumcu · mobil-konumcu · konum-denetci. Denetçi 2 kusuru kendisi düzeltti
> (±0 m sahte kesinlik; tek bozuk alanın listeyi düşürmesi), kapıları bağımsız koştu: API **287/287** ·
> mobil 792 · phpstan 0. Ortam dersi: paralel `artisan test` Postgres max_connections=100'ü doldurup
> PanelTest'i ORTAMSAL kırmızıya boyayabiliyor — önce bağlantı sayısına bak.
>
> **2026-07-30 (yedinci iş) — HARİTA PERFORMANSI + DARK MOD.** Saha: "çok kasıyor" + "dark modda
> renk değişmedi". Kasma: karo istekleri iptal edilemiyordu → `flutter_map_cancellable_tile_provider`
> (kadraj dışı karo isteği anında kesilir). Dark: karo şablonu temayı izler (light_all ↔ dark_all,
> ValueKey ile stil karışması yok, iki tema da testli). Ajan servisi arızalıydı (art arda 500),
> lead doğrudan yazdı. Testler: 771/771 · analyze 0 · APK kapısı koşuldu.
>
> **2026-07-29 (altıncı iş) — HARİTA STİLİ + KONTROLLER.** Karolar CARTO Positron (anahtarsız,
> gri-minimal — OSM'in kırmızı yol/POI gürültüsü bitti, mor pinler öne çıktı; atıf çipi zorunlu ve
> testli). Sağ altta: yakınlaş/uzaklaş · duraklara sığdır · konumum (taze okuma, hata sebebiyle
> konuşur). Testler: mobil 769/769 · analyze 0. APK CI'dan çıkınca telefonda görülecek.
>
> **2026-07-29 (beşinci iş) — ROTA YÖNÜ DÜZELTİLDİ + PİN ÖZET SAYFASI.** Saha raporu: "en uzak 1.
> sırada". Kök neden: destination=origin DÖNGÜSÜNÜN yönü belirsiz — Google ters yönü seçebiliyor.
> Düzeltme: hedef = başlangıca kuş uçuşu EN UZAK durak (ölçüm: 27,6 km → 20,0 km, yön sabit).
> CİHAZDA doğrulandı (adb: gerçek GPS Kestel ±53 m; ekran sırası 5,8→8,3→11,8→13,9→15,9 km,
> harita pinleri 1→5 aynı sıra, ekran görüntülü). Pin özeti: dokun → sheet (durak no + ad, adres,
> kod rozeti, tutar, not; Yol Tarifi birincil · Ara telefon varsa · Sipariş Detayı). Testler:
> API 273 · mobil 764. Kalan: order_queries harita bölümü ayrılıyor (ajanda), anahtar kısıtlaması sende.
>
## Güncel durum

> **🗄️ YEDEK DÜZENİ (2026-12-02, DECISIONS 2026-12-02/3 ve /4) — HEPSİ CANLIDA, ÖLÇÜLDÜ.** Tek kova: R2 `coolify-backups`.
> | Ne | Ne zaman (TR) | Nerede | Saklama |
> |---|---|---|---|
> | Coolify kendi DB | 00:00 | `data/coolify/backups/coolify/coolify-db-…` | yerel 7, R2 30 gün |
> | Sipario Live / Dev DB | **01:00** | `shogo-0/sipario-{live,dev}/{daily,weekly,monthly}` | yerel 7/35/186, R2 30/120/400 gün |
> | Hacimler (Shogo Bot, Aspendos ×2, RustDesk) | 02:00 | `shogo-0/hacimler/<ad>/{gunluk,aylik}` | 30 gün, aylık 365 |
> | BoardBankr DB | 03:00 | `data/coolify/backups/databases/shogo-0/boardbankr-db-…` | yerel 7, R2 30 gün |
> Sipario: `backup` kabı (docker/backup), PR #38 + #39 ile `main`e YALNIZ yedek dosyaları taşındı — `dev`deki veri
> bütünlüğü programı canlıya ÇIKMADI. Hacim işi depo DIŞINDA: sunucuda `/opt/yedek/hacim-yedek.sh` +
> `/etc/cron.d/hacim-yedek`, kimlik `/opt/yedek/r2.env` (600), günlük `/var/log/hacim-yedek.log`.
> Aspendos Telegram botu kullanıcı kararıyla yedeklenmez. Coolify DB saklaması SQL ile ayarlandı (API erişmiyor).
> Doğrulama: `docker logs <backup kabı>` → "☁️ R2'ye yüklendi"; hacimler için log dosyası.
> **Açık:** KVKK aydınlatma tablosuna Cloudflare (yedek depolama) satırı eklenmeli; metin ayrıca hâlâ
> "Hostinger / Frankfurt" diyor, sunucu 17.11'de değişti. Dökümler istemci tarafında şifrelenmez.
> **Coolify adları düzenlendi (aynı gün):** Sipario Dev artık Sipario projesinin `dev` ortamında
> (Live `production`da). `mdb-postgres` → `BoardBankr DB`, `seans-app` → `Seans App`, `GiTRay` →
> `GiTRay Web`, `BoardBankr` → `BoardBankr App`, servisler `Aspendos Telegram Bot` / `RustDesk Server`.
> Kap adları UUID'den geldiği için çalışan hiçbir şey değişmedi.

### 🔻 VARDİYA DEVİR NOTU — 2026-12-12 — **KASA PROTOTİPLE BİREBİR YENİDEN KURULDU** (yayınlanmamış; mobil 1.18.0'a girer, API değişmedi)

Kullanıcı Kasa'yı artifact'ta (095cc8b5…, sürüm 1797074040-5a06, satır ~2563–3132) yeniden tasarlattı ve "birebir uygulamaya
çek" dedi. Gerekçe DECISIONS 2026-12-12/1, bilinçli sapmalar ENVANTER "Dilim 6 açıkları".

**Yapıldı:**
- Düzen: başlık (Bugüne dön · Tüm günler takvimi · menü), 7 günlük şerit, kapsam çipleri (Tümü/Ben/Elemanlar/kişiler),
  kapatılmamış gün bandı (dokununca o güne), kasa kartı (kapsama göre başlık, üç kutu, "Kuryelerde" satırı, alt eylem),
  "Kapatmadan önce" + kurye kartları (ya da "Kuryeler"), "Para hareketleri" (giren/çıkan, sonuç çubuğu, kasaya girmez
  kutuları, iskonto satırı), "Bugünün özeti", "Dökümler" (teslimatlar sayfası, açık veresiye → Borçlular).
- Yeni dosyalar `kasa/`: `kasa_hareketleri.dart` (tek döküm satırı ve penceresi), `para_hareketleri.dart`,
  `kurye_karti.dart`, `kasa_teslimatlari.dart` (teslim listesi sayfası, arama + ödeme süzgeci), `banknot_sayaci.dart`.
  Kapatma penceresi ve kapanış ayrıntısı prototip `CloseSheet`/`ClosingSheet` dilinde.
- Silindi: `isletme/gun_tahsilat_detay.dart`, `gun_veresiye_detay.dart`, `GunKapsamSecici`, `GunGiderBolumu`, eski
  kart parçaları (`gun_sonu_kartlari.dart` yalnız `araTahsilatSaati` taşır), `FarkSeridi`, `KapaliSerit`.
- Testler yeni yüzeye taşındı, korudukları kararlar aynı: iptal üstü çizili, ara tahsilat fark dili, yetki kapıları,
  kapanış üçlüsü (gün kapanışı artık üç satırı hep yazar — prototip). Ekran görüntüleri `apps/mobile/test_golden/goldens/kasa_mevcut/`
  (17 adet, `test_golden/kasa_mevcut_test.dart --update-goldens` ile üretilir; `docs/`taki kopyası 2026-12-13'te silindi).
- Doğrulama: `dart analyze` temiz, mobil tam takım 2030 yeşil. `kYayinlanmamis`e 6 madde.

**Açık:** telefonda hız ölçümü yapılmadı (ADB portu değişiyor; test uygulamasının verisi de temizlenmeli — yük testi
bayisi yeniden kuruldu). `docs/tasarim/sipario-v2.html` 2026-12-13'te artifact'ın canlı sürümüyle (1797074040-5a06) tazelendi.
Arayüz kuralları artık `docs/tasarim/DESIGN.md`de (kök `DESIGN_SYSTEM.md` eski kaynağı anlatır).

**Sıradaki:** Dilim 7 Raporlar (ENVANTER A.7/B.7).

### 🔻 ÖNCEKİ DEVİR NOTU — 2026-12-11 (3) — **YENİ ARAYÜZ DİLİM 6 (KASA VE GİDER) KAPANDI** (yayınlanmamış; mobil 1.18.0'a, API 1.32.0'a girer)

Gerekçe DECISIONS 2026-12-11/3, açıklar ENVANTER "Dilim 6 açıkları".

**Yapıldı:**
- Kasa sekmesi prototip `KasaScreen` düzeninde: başlık (gün + Gün açık/Kapandı rozeti), son 14 günün şeridi (gün başına
  net nakit, kapatılmamış gün noktası, sonda takvim), kasa kartı (beklenen nakit + Teslim/Tahsilat/Gider, kuryelerde kalan,
  "Günü kapat · N konu açık"), "Kapatmadan önce" (açık siparişler, kurye satırı "Bir kısmını al"/"Hepsini aldım", gider
  satırı), "Bugünün özeti" (ciro/ortalama/bekleyen, durum çubuğu, ödeme türleri, saatlere göre, en çok satanlar),
  Giderler bölümü. Geçmiş gün: "Kasaya giren nakit", kurye devri (Alındı/Bekliyor), kapatılmamışsa uyarı + "Bu günü kapat".
- Kod: `lib/screens/kasa/` (veri `kasa_verisi.dart`, kart, liste, özet, şerit, Giderler sayfası, ortak tarih aralığı).
  `DayEndScreen` durumu ve eylemleri korundu; gövde `isletme/gun_ozeti_govdesi.dart` yeniden yazıldı. Silindi:
  `gun_ozeti_basligi.dart`, `gun_urun_bolumu.dart`, `orders/siparis_tarih_seridi.dart`, alt kapatma çubuğu.
- Kapatma penceresi kaydırarak onay (sayım ve fark korunur), ara tahsilat penceresi prototip dilinde ("Hepsini al").
- Gider kategorisi kayıt alanı: API göçü `2026_12_11_000101` + `ChangeApplier` (yalnız expense), Drift v37, outbox yükü,
  pull eşlemesi. Gider penceresi kategori çipi + satır içi "Yeni kategori" (bayinin listesine yazar), gider ayrıntısı
  ("cihazda/gönderildi"), Giderler sayfası (aralık, kategori kırılımı ve süzgeci, güne göre gruplar).
- D.10: `gunCirosu` tek fonksiyon; Bugün ekranı da onu çağırıyor.
- Doğrulama: mobil tam takım yeşil (2030+), API 1082 test + pint + phpstan yeşil, altın görüntüler `d6_*` prototiple
  yan yana bakıldı. `kYayinlanmamis` listesine 8 madde.

**Sıradaki:** Dilim 7 Raporlar (ENVANTER A.7/B.7). Tarih aralığı çubuğu hazır (`kasa/tarih_araligi.dart`), ciro
`gunCirosu`dan.

### 🔻 ÖNCEKİ DEVİR NOTU — 2026-12-11 (2) — **SÜRÜM KURALI DEĞİŞTİ: YAYIN GÜNÜ BİR KEZ ARTAR** (mobil 1.33.0 → **1.17.0'a geri çekildi**, API 1.36.0 → **1.31.2'ye geri çekildi**)

⚠️ **İKİ GELİŞTİRİCİ İÇİN ÖNCE BUNU OKU — kural değişti** (CLAUDE.md "Sürümleme", DECISIONS 2026-12-11/2):
- Kullanıcıya görünen iş artık `pubspec.yaml`ı ARTIRMAZ. Bayi dilindeki madde `lib/guncelleme/surum_notlari.dart` →
  **`kYayinlanmamis`** listesinin sonuna yazılır. API sözleşmesi değiştiyse `config/app.php` → "YAYINLANMAMIŞ" bölümünün
  sonuna paragraf yazılır, `'version'` değişmez.
- Sürüm yalnız **yayın günü** (kullanıcı "yayına al" dediğinde, dev → main) BİR KEZ artar: maddeler `kSurumNotlari`nın
  en üstüne taşınır, pubspec/API sürümü çekilir, etiket konur (`mobil-v1.18.0`, `api-v1.32.0`).
- **CANLIYA ŞU AN HİÇBİR ŞEY GİTMEZ** (kullanıcı kararı): tasarım geçişi (dilim 6–11) bitmeden main'e birleştirme YOK,
  Sipario Live'a deploy YOK. Eksik tasarımla müşteri büyük sorun yaşar.
- Sebep ölçüldü: saha 1.17.0 / API 1.31.2'deyken dev 1.33.0 / 1.36.0'a varmıştı; yayında 16 numara sıçrayacaktı.
  Dev'in numaraları canlıya geri çekildi; 1.18.0–1.33.0 arası 19 deneme numarasının 71 maddesi `kYayinlanmamis`te
  (her grubun başında eski numarası yorum olarak). **Bir sonraki yayın: mobil 1.18.0, API 1.32.0.**
- Deneme kanalı APK'ları artık aynı sürüm adını taşır; ayırt etmek için `mobil-apk.yml` deneme kanalında `surum.json`
  adını "1.17.0 (812)" yazar (bant + Hakkında aynı biçim). Saha kanalı değişmedi.
- Commit kancası `SURUM:` satırına yayınlanmamış madde sayısını yazar (uyarı metni kalktı).
- Coolify **Sipario Dev** `watch_paths` = `apps/api/** · docker/** · docker-compose.prod.yml · .dockerignore`
  (yalnız sunucu kodu değişince otomatik derlenir). Live'a dokunulmadı.

**Ölçülen, yapılmayan (gerekçeli):**
- "Sunucu yükü test ortamından" varsayımı YANLIŞTI: 9–10 Aralık işlemci tepeleri **GiTRay Web** deploy saatleriyle
  birebir örtüşüyor (22:10, 23:10, 23:40, 17:50, 19:25). Sipario Dev/Live 2 Aralık'tan beri hiç derlenmedi (o tarihten
  beri sunucu koduna dokunan commit yok). Bu yüzden derlemeyi GitHub'a taşıma ve test kabına kaynak sınırı YAPILMADI
  — gereksiz karmaşa olurdu. Sunucu 4 GB'ın 2,8'ini kullanıyor; ileride sıkışırsa yeniden ölçülür.
- Telefonu bilgisayardan `flutter run` ile sürmek KURULMADI: yerel derleme `com.sipario.app.test` paket adını debug
  imzayla üretir, telefondaki CI imzalı deneme APK'sıyla çakışır; Android silip yeniden kurar ve gönderilmemiş test
  verisi gider. Çözüm ayrı paket adı (ör. `.test.gelistirme`) + Firebase'e o paketin eklenmesi (kullanıcı işi) ya da emülatör.
- API yerelde koşulamadı (Docker kapalıydı); değişiklik yalnız sürüm metni + yorum, api-ci push'ta doğrular.

### 🔻 ÖNCEKİ DEVİR NOTU — 2026-12-11 — **HIZ: DİZİNLER, TEMBEL LİSTE, CANLI SEKMELER + ZORUNLU DENETİM** (mobil 1.32.0 → **1.33.0**, API değişmedi)

Kullanıcı şikâyeti: "müşteri, sipariş ve birçok sayfa yavaş yükleniyor". Telefonda ölçüldü (Galaxy S24 FE,
deneme 1.32.0, Yük Testi Bayi: 10.001 müşteri, 2.000 sipariş): Müşteriler sekmesi **6,8 sn**, Siparişler 1–1,6 sn,
her sekme dönüşü sıfırdan. Kök: birleştirme kolonlarında dizin yok (sayım sorgusu tek başına 5,4 sn), 500 kart
tek seferde kuruluyor, 10 bin müşteri tek sorguda okunuyor, sekme değişince ekran ağaçtan düşüyor.

**Yapıldı:**
- 11 sorgu dizini (`@TableIndex`, şema v36), her açılışta `IF NOT EXISTS` + `PRAGMA optimize` ile kurulur:
  `lib/data/sorgu_dizinleri.dart` (göç kapısına bağlı değil, kendini onarır). Test: `migration_v36_test.dart`.
- Sipariş listesi tembel (`CustomScrollView` + `SliverList.builder`); tur hedefi `siparis.liste` artık ilk blok.
- Müşteri listesi sayfalı (100'er, sona yaklaşınca büyür); "N sonuç" ayrı sayım sorgusu (`watchMusteriListeSayisi`).
- Kabukta açılmış sekmeler canlı kalır (`Offstage` + `TickerMode`, `home_shell_govde.dart`); gizli sekme turu ertelenir.
- **ZORUNLU DENETİM** (CLAUDE.md "Hız ve veritabanı denetimi"): `test/sorgu_plani_test.dart` her `watch*` sorgusunu
  yük hacminde (`test/support/yuk_hacmi.dart`) plan + süre (400 ms) denetler; yeni `watch*` listeye eklenmeden
  KAPSAM testi kırmızı. Denetçinin kendisi de testli (dizin silinince kırmızı vermeli).
- Denetim bir ek açık buldu: `call_logs.phone_last10` dizinsizdi (Bugün özetindeki "geri arandı mı" alt sorgusu).
- **Telefonda ölçüldü (CI deneme 1.33.0, aynı cihaz ve bayi, `adb screencap` döngüsü, kare aralığı ~0,35 sn):**
  Müşteriler ilk açılış 6,8 sn → **ilk karede dolu (<0,75 sn)**; Siparişler 1–1,6 sn → **0,4 sn iskelet, 0,83 sn dolu**;
  sekmeye geri dönüş sıfırdan yükleme → **ilk karede dolu (<0,4 sn)**; soğuk açılış 257 ms. Liste 1500. satırın
  ötesine kesintisiz kaydı (sayfalama cihazda çalışıyor).

**Açık:** `test_golden/` görüntüleri saate bağlı metin taşıyor (Bugün başlığı, "Bugün 23:59", "N dk"); gün değişince
%0,01–1 farkla kırmızı veriyor. Yerleşim farkı YOK (gözle bakıldı). Sabit saat enjekte edilene kadar altın testlerinin
kırmızısı önce fark görüntüsüyle okunmalı.

### 🔻 ÖNCEKİ DEVİR NOTU — 2026-12-10 — **YENİ ARAYÜZ GEÇİŞİ: DİLİM 0–5 KAPANDI** (mobil 1.32.0, API 1.36.0 değişmedi)

Gerekçe DECISIONS.md 2026-12-03. Görev: onaylı prototipi uygulamaya birebir geçirmek ("prototipte ne görüyorsam uygulamada da aynısı").

**Yapıldı:**
- Prototip depoda: `docs/tasarim/sipario-v2.html` (claude.ai artifact 2A4AfAs8L4sxHQyfzTKPXP, commit `54fe41e`). Tek doğru kaynak bu dosya.
- Boşluk envanteri: `docs/tasarim/ENVANTER.md`. A: 133 yüzey (41 yeniden giydir, 72 davranış değişir, 20 yeni). B: dilim başına yeni davranışlar (veri, çevrimdışı, rol, test). C: prototipte olmayan 31 yüzey. D: 51 çelişki kararı. E: 7 taşınmayan, 5 karar bekleyen. 0. bölüm tasarım jetonlarının eşlemesi.
- Prototip çekimi: `node scripts/prototip-cek.mjs <dizin> ad=#kanca …` → 430×900 çerçevesiz PNG (başsız Chrome + CDP). Kancalar: `#tab=`, `#page=ad:id`, `#sheet=tip:id`, `#composer=1|<cid>`, `#drawer=1`, `#role=kurye`, `#scroll=N`; birleştirilebilir (`#tab=orders&sheet=deliver:o2`).

**Plan ONAYLANDI (2026-12-03, değişikliklerle — ENVANTER F).** Kullanıcı kararları: sunucu Türkiye'ye taşındı (Hakkında cümlesi taşınır), destek hattı uzaktan açılır (`SIPARIO_DESTEK_TELEFONU`, boşken gizli), yalnız işlevsel animasyon, "Bildirimi dene" ve ekip cihaz listesi yok, rapor PDF paylaşılır, yerli çağrı kartı zengin bölümleri ölçüme bağlı.

**✅ DİLİM 0 BİTTİ (mobil 1.22.0):** jetonlar (kâğıt/mürekkep/tereyağı, mor yok, koyu tema türetildi), Plus Jakarta Sans, Lucide üreticisi (`node scripts/lucide-ikonlari.mjs`), SipButon/SipIkonButon/SipInput/SipArama/sipSheet/SipToast/SipKnob/SipToggle/SipPil/SipAvatar/SipKart/SipBolumBaslik/SipUst/SipBosDurum yeniden giydirildi; yeni: SipFormGrubu, SipFormSatiri, SipSecenekler, SipCip (müşteri ekranından taşındı), SipSekmeBaslik, SipMeshZemin, SipBento, SipKapsul, SipKaydirOnay, SipTutarAlani. Dikte motoru `lib/theme/components/sesli_giris.dart`. Golden: `cd apps/mobile && flutter test test_golden --update-goldens` (varsayılan takım dışı), prototip tarafı `node scripts/prototip-cek.mjs`. Davranış testleri: `test/ui_tasarim_sistemi_test.dart` + fikstür `test/support/tasarim_sahnesi.dart`. Ekranlar henüz ESKİ YERLEŞİMDE ama yeni renk/yazı/bileşenle çiziliyor; ekran yerleşimleri dilim 1'den itibaren gelir.

**✅ DİLİM 1 BİTTİ (mobil 1.23.0):** yeni alt çubuk (Bugün · Sipariş · Müşteri · Kasa + sarı artı, cam zemin, açık sipariş noktası), yüzen artı menüsü (`shell/yeni_kayit_menusu.dart`), yeni çekmece (`shell/cekmece.dart` + canlı özet `shell/cekmece_ozeti.dart`), çekmece kök katmanda ve her sayfa başlığında menü (`SipGezinme.menuAc`). Açıkları ENVANTER A.1 altında. Prototip çekim betiğinde çekmeceyi gizleyen CSS hatası düzeltildi.

**✅ DİLİM 2 BİTTİ (mobil 1.24.0):** Bugün ekranı prototipteki gibi: üst satır (tarih, bulut → "Bağlantı" penceresi `shell/senkron_penceresi.dart`, zil, baş harfli menü), "Merhaba, {ad}", siyah İlk adımlar kartı, "Kim arıyor?" araması, cevapsız arama satırı, dört kutu (siyah Açık sipariş + Kasadaki nakit, Bugünkü ciro, Alacak), gider şeridi, kuryeler kartı, son arama kartı, yatay aktif sipariş kartları (dokun → sipariş, ✓ → teslim, Kuryeye ver). Tek okuma modeli `shell/bugun_ozeti.dart`. Rehber turunun ana adımları yeni hedeflere göre yeniden yazıldı. Golden `d2_bugun.png`, `d2_ilk_adimlar.png`. ⚠️ Arama kutusu ağaca Flutter'ın yaşam döngüsü dinleyicisini getirdi: testlerde "paused → resumed" gibi atlama assert'e düşer, `ui_kabuk_senkron_araligi_test` artık gerçek zinciri yürütür. Açıkları ENVANTER A.2/B.2 altında.

**🟡 DİLİM 3a BİTTİ (mobil 1.25.0):** sipariş listesi prototipteki gibi (arama, Açık/Teslim/İptal sayaçlı, kuryeye göre gruplar, grup başına elle sıralama ve "Sırayı kaydet", gecikti kırmızısı, takvimle geçmiş gün). Ara/WhatsApp/Konum detaya taşındı (geçici biçim). Açıkları ENVANTER A.3 altında.

**🟡 DİLİM 3b BİTTİ (mobil 1.26.0):** sipariş detayı prototipteki gibi (başlık "Sipariş #kod", izleyici, müşteri kartı + Ara/WhatsApp/Yol tarifi, ürünler, bilgi kutusu, sabit Teslim et / Kuryeye ver / İptal). İptal nedeni olay yükünde, API değişmedi. Açıkları ve silinecek ölü kod ENVANTER A.3 altında.

**🟡 DİLİM 3c BİTTİ (mobil 1.27.0):** Kuryeye ver (semt önerisi, Ben götürürüm, toplu verme, Hepsini ver, geri alma) ve Teslim et (seçimsiz ödeme, genelde, farklı tutar çipleri, iskonto anahtarı, sonuç kutusu, kaydırarak onay). Teslim konumu kaydı açık iş olarak ENVANTER'de.

**🟡 DİLİM 3d İLK KISIM (mobil 1.28.0):** harita tam ekran + yüzen cam başlık; dilim 3'ün ölü kodu silindi. Pinler/lejant/kart rayı açık (ENVANTER A.3 "Dilim 3d açıkları").

**🟡 1.29.0:** harita durum renkleri + lejant; dilim 4 adım 1 ("Kime gidiyor?", tezgâh satışı geri geldi).

**✅ DİLİM 4 BİTTİ (mobil 1.30.0):** katalog (müşteri çipi, "N ürün içinde ara", Tümü/Çok satan, "genelde bunları alıyor" + Son siparişi ekle + favori kutuları, Çok satanlar, Bütün ürünler, cam ipucu / Sepete git hapı), tuş takımı (`adet_tus_takimi.dart`), "Siparişi kontrol et" penceresi (`siparis_kontrol_penceresi.dart`; kurye 2×2 ve İSTEĞE BAĞLI, D.18), açık sipariş uyarısı kaydederken (D.20), yeni müşteri siparişle tek işlemde + "Onu seç", tezgâh satışında kayıttan sonra teslim penceresi, "Aynısını tekrar aç", Bugün aramasından dolu yeni müşteri formu. Testler `test/yeni_siparis_composer_test.dart` (sürücü `test/support/yeni_siparis_surucusu.dart`), golden `d4_katalog/d4_kontrol/d4_tus_takimi`. Kategori çipleri dilim 8'e (ürün kategorisi alanı + API MINOR).

**✅ DİLİM 3d BİTTİ (mobil 1.31.0, 2026-12-04):** kapsül pinler (`harita_durak_kapsulu.dart`; ikon + kod, rota kipinde sıra + #kod, seçili beyaz halka, büyüme yok), alt kart rayı (`harita_kart_rayi.dart`, listedeki kart; özet penceresi silindi), üstte Oto sıralama penceresi (`oto_siralama_penceresi.dart`, kişi başına Sırala + odak bandı), Kuryeleri göster/gizle, kuryede Sıradakine odakla, gecikme rengi dakikada bir. Kişi şeridi ve sağ alt kontrol sütunu kalktı. Cam gölgesi `SipCamKutu` ile yalnız dışarıda. Golden `d3_harita.png` (sahte zemin). Yandex zemini cihazda gözle kontrol edilmeli.

**✅ DİLİM 5 BİTTİ (mobil 1.32.0, 2026-12-10):** müşteri listesi (süzgeç çipleri, Toplam alacak, A–Z / Son sipariş / Borç, adreste arama), müşteri kartı (Ara/WhatsApp/Yol tarifi, adres + kurye notu, bakiye kartı, favoriler, Hesap hareketleri / Siparişler sekmeleri, Sipariş oluştur + Son siparişi tekrarla), ⋯ menüsü (düzenle, özel fiyat, konum, tahsilat, bakiye düzeltme, kara liste, sil), pencereler: ara (`musteri_iletisim_sheetleri.dart`), WhatsApp şablon çipli (borç/yolda/konum iste/özel, `MusteriWaSablonlari`), LocSheet gerçek harita + zemine dokunarak pin (`onZeminDokunusu`), özel fiyat, tahsilat (Tamamı/₺100/200/500, tam lirada kuruşsuz). Yeni müşteri/düzenle formu baştan (`musteri_form_taslagi.dart` `MusteriFormTaslagi`, ilçe + Kayıtlı ilçeler, canlı mükerrer + Kartı aç, kayıttan sonra kart açılır, formda konum YOK). Borçlular baştan (koyu özet, yaş kovaları defterden FIFO `borcOzeti`, arama, üç sıralama, "N gündür", son ödeme, hatırlatma izi `hatirlatma_izi.dart` cihaz-yerel) + Toplu hatırlatma (`toplu_hatirlatma.dart`, sırayla WhatsApp, dönüşü bekler; test dikişi `topluWhatsappAc`). Eski satır parçaları (`order_row.dart`, `SiparisListesi`, `musteri_siparisleri.dart`) silindi. Testler: `borclular_sayfasi_test.dart` (sayfa nesnesi `test/support/borclular_sayfasi.dart`), `musteri_detay_sorgulari_test.dart` (fikstür `musteri_detay_ortami.dart`). Golden `d5_*` (liste, detay, kara, menü, borçlular, toplu, form, edit, wa, collect, ara). Açıklar ENVANTER "Dilim 5 açıkları".

**Sıradaki:** Dilim 7 Raporlar (dilim 6 2026-12-11 kapandı, yukarıdaki devir notu). (Eski not: 3c Kuryeye ver (toplu atama, öneri, geri al) ve Teslim et (ödeme seçimsiz başlar, farklı tutar çipleri, kaydırarak onay), 3d harita görsel dili. Sonra sıra: dilim 0 (jetonlar, Plus Jakarta Sans, ortak bileşenler) → 1 kabuk → 2 Bugün → 3 siparişler → 4 composer → 5 müşteriler → 6 kasa → 7 raporlar → 8 yönetim → 9 kurye → 10 giriş/uyarılar → 11 C tablosu. Her dilim: analyze + test (+ paket/native varsa APK), `test_golden/` golden'ı ile prototip çekimini yan yana göz kontrolü, ENVANTER satırına ✅, `kYayinlanmamis`e bayi dilinde madde (2026-12-11'den beri sürüm ARTIRILMAZ, yayın günü artar); API sözleşmesi değişirse `config/app.php` YAYINLANMAMIŞ bölümüne paragraf (planlanan alanların hepsi ekleme, MAJOR yok).

### (ÖNCEKİ) VARDİYA DEVİR NOTU — 2026-12-01 (2) — **VERİ BÜTÜNLÜĞÜ PROGRAMI: 1. ADIM (BAYİ AYRIMI) YAZILDI** (mobil 1.17.0 → **1.18.0**, API 1.31.3 → **1.32.0**, şema **v33**)

Gerekçeler DECISIONS.md 2026-12-01/2. Kullanıcı kararı: "müşteriye verileri sıfırla diyemeyiz", iki yönlü senkron veri kaybı ve karışıklık olmadan çalışmalı. Beş parçalı plan onaylandı.

**🏁 PROGRAM TAMAM (2026-12-02), CANLIYA ÇIKMADI.** Kullanıcı kararı: canlıya program bitince, sonra çıkılacak. Hepsi `dev`'de ve test sunucusunda (API 1.36.0, test kanalı mobil 1.21.0). Canlıya çıkışta dikkat edilecekler:
- **Sıra: önce API, sonra mobil.** Yeni alanların hepsi ekleme. Eski telefon yeni sunucuyla çalışır, yeni telefon eski sunucuda denetim uçlarını bulamaz (404) ve sessizce geçer. Yine de API önce gitmeli.
- **Migration:** `2026_12_02_000101_add_epoch_to_tenant_sync_state` (ADD COLUMN, varsayılanlı, kilit kısa).
- ✅ **YÜK TESTİ (2026-12-02, test sunucusu, Samsung SM-S721B).** Canlının en büyük bayisinin yalnız SAYILARI okundu: 9.133 müşteri, 13.369 telefon, 8.953 adres, 188 sipariş, 2.169 arama. Test sunucusunda büyümeye pay bırakan SENTETİK bayi kuruldu (`Yuk Testi Bayi`, firma kodu `yuk-testi-bayi`, `01a233fb-cb7e-70df-8f22-6c727a348712`): 10.000 müşteri, 15.000 telefon, 10.000 adres, 2.000 sipariş, 2.200 kalem, 6.000 olay, 4.000 defter, 5.000 arama, toplam ~54.000 satır. Betik: `/root/onarim_test/yuk_testi_bayi.php`. Ölçümler:
  - Sunucu: denetim özeti (12 tip, tek istek) **0,27–0,35 sn, 6,3 KB**. Kova listesi 0,11 sn / 39 KB. 500 satır 0,23 sn / 203 KB. Canlıda yük kaygısı yok.
  - **Bulunan kusur:** ilk indirme (~110 sayfa) hiç bitmiyordu. Sayfa imleci bellekteydi, tur en çok 100 sayfa ve 90 sn, her tur baştan başlıyordu. **1.21.1'de düzeltildi**: imleç diskte (şema v35), kaldığı yerden sürüyor. İkinci gizli kusur da kapandı: bitişte imleç son sayfanın sayacına yazılıyor, aradaki değişiklikler hiç inmiyordu.
  - 1.21.1 ile ilk indirme: 111 sayfa, **~52 sn net**. Tur arada bir kez kesildi, kaldığı yerden sürdü. Ardından ilk denetim tek özet isteği, iki taraf 54.000 satırda birebir aynı.
  - **En kötü durum:** sunucudan 1.000 müşteri + 1.333 telefon + 1.000 adres (3.333 satır) silindi, uygulama yeniden başlatıldı. **3 dk 41 sn'de tamamı geri geldi**, 18 push, 0 red. Yazım tetiği kuyruk boşalana kadar turu kendiliğinden yeniden açıyor, 2 dk beklenmiyor. Not: bu müşteriler doğrudan DB'ye yazıldığı için sunucu onlara senkron yoluyla hiç kod vermemişti. Yeni kod aldılar, kural gereği.
  - Test artefaktı (ürün kusuru değil): veri DB'ye doğrudan yazıldığı için bayinin `last_seq`i 0'dı. İndirme bitince imleç 0'a yazılıyor ve sunucu `since=0`'ı yeniden tam indirme sayıyordu. Gerçek bayide sayaç her zaman >0, `last_seq=1` yapınca düzeldi.
  - Sentetik bayi test sunucusunda DURUYOR (sonraki yük testleri için). Samsung'daki test uygulaması şu an bu bayide.
- **Saha telefonları 1.17.0'da.** Bayi ayrımı, damga ve denetim ancak 1.21.0 kurulunca devreye girer. Hesap değiştirme kusuru o zamana kadar sahada açık.
- **Saha telefonları 1.17.0**, canlıya çıkışta 1.21.1 (yük testi düzeltmesi dahil) gönderilmeli.
- **CI altyapı kırmızıları** (kodla ilgisiz, yeniden koşunca yeşil): sqlite yerli kütüphane hash uyuşmazlığı ve Android NDK arşivinin bozuk inmesi. `scripts/ci-varlik-indirmesini-yeniden-dene.sh` ikisini de tanımıyor, eklenmeli.

**Program (sırasıyla):**
1. ✅ **Bayi damgası + bayi başına dosya.** Ayrıntı aşağıda. Gerçek cihazda doğrulandı (2026-12-01, Samsung SM-S721B, test kanalı 1.18.0 yapım 648): demo hesabında çevrimdışı "Bayi Testi" müşterisi yazıldı, çıkış, Test Bayi girişi (`since=0` tam indirme, yani yeni dosya; kayıt hiçbir bayiye gitmedi), çıkış, demo girişi (`since=184`, Merkez dosyası imleciyle geri geldi; kayıt Merkez'e gitti, kod 111). Red yok. v32 → v33 yükseltmesi cihazda sorunsuz.
2. ✅ **Kendini onaran senkron**: ilk yarı (tek satırlık LWW tipleri) mobil **1.19.0** / API **1.33.0**, ikinci yarı (olay tipleri) mobil **1.20.0** / API **1.34.0**, cihaz deneyinin bulduğu düzeltmeler mobil **1.20.1–1.20.2** / API **1.35.0**. Ayrıntı aşağıdaki "2. adım" başlıklarında. İki yarı da gerçek cihazda doğrulandı. 2026-12-01'de kullanıcı kararıyla değişti: "karantinayı sunucuya emanet" iptal, amaç reddin hiç oluşmaması. Kullanıcının cümlesi: "böyle bir şey olduğunda sistem online olduğunda senkron sorunsuz işlesin".
   - **"Bağlı kayıt yok" red değildir.** Sunucu `missing_parent` + eksik tip/kimlik (yalnız kimlik, KVKK) döner. Telefon kaydı karantinaya almaz, `pending` tutar (deneme sayacı artmaz) ve denetim turunu tetikler.
   - **İki yönlü denetim.** Tip başına, kimliğin SON hex karakterine göre 16 kova. Her kova için satır sayısı + `md5(sıralı id|damga)`. Yalnız uyuşmayan kovaların kimlik listesi istenir. Sunucuda olup telefonda olmayan satır sunucudan çekilip uygulanır (bekleyen yerel düzenleme korunur). Telefonda olup sunucuda olmayan satır yerelden yeniden kuyruğa yazılır. İkisinde farklıysa damgası yeni olan kazanır. Hiçbir yol silmez.
   - **Sıra:** önce tek satırlık LWW tipleri (customer, customer_phone, customer_address, product, exempt_number, call_log). Bugünkü redlerin tamamı bunlardı. Sonra sipariş (satırlarıyla), defter, olay, kasa devri, kapanış.
3. ✅ **Senkron dönemi (epoch)**: mobil **1.21.0**, API **1.36.0**, şema **v34**. Gerçek cihazda doğrulandı (2026-12-02, Samsung SM-S721B). (1) Açılışta denetim koştu, dönem kaydedildi. (2) Kontrol: arka plan → ön plan, dönem aynı: yalnız `pull`, denetim yok. (3) `sipario:senkron-donemi-yenile <Merkez>` sonrası arka plan → ön plan: son denetimden dakikalar sonra `GET /sync/denetim` koştu. Red 0. Sayaç gerilemesi sinyali cihazda DENENMEDİ: test sunucusunun sayacını geri almak sonraki push'ta seq çakışması üretir. Birim testi kilitliyor.
   - API: `tenant_sync_state.epoch` (uuid, `gen_random_uuid()`). Pull/push yanıtında `sync_epoch`. Komut: `php artisan sipario:senkron-donemi-yenile {bayi?} {--hepsi}`. Test: `SenkronDonemiTest` (4).
   - Mobil: `sync_meta.sync_epoch` (v34). `SyncEngine._donemiOgren` her yanıtta bayi kapısının ardından koşar. İki sinyalden biri bir sonraki denetimi ZORUNLU kılar, aralık beklenmez: (a) dönem değişti (ilk görülen dönem yalnız kaydedilir), (b) sunucu sayacı telefonun son çektiğinin gerisinde (geri dönüşü komut unutulsa da yakalar). Test: `senkron_denetimi_test.dart` (22).
   - 📌 **YEDEK DÖNÜŞÜ / ONARIM SONRASI TEK ADIM:** `docker exec <app> php artisan sipario:senkron-donemi-yenile --hepsi`. Elle onarım betiği yazmaya gerek kalmamalı. Telefonlar ilk turda sunucuda olmayanı yeniden gönderir, telefonda olmayanı indirir.
   - Bilinçli olarak YAPILMADI: yedeği yükleyen `artisan` komutu. Kalan elle adım dökümü BOŞ veritabanına doğru yüklemektir (küme dökümü asla doğrudan `psql`e verilmez, bkz. 2026-11-17 notu). Geri kalan her şey denetimin işidir. "İmleç ileride ise 7 gün" sunucu yolu duruyor: imleci hizalamak hâlâ gerekli, artık tek başına onarım değil.

**2. adım ilk yarı (kendini onaran senkron, LWW tipleri):**
- API: `EksikBaglanti` (müşteri/ürün/sipariş). Olay `rejected` + `reason=missing_parent` + `missing={type,id}` döner (yalnız kimlik). Kullanıcı kimlikleri ve ters kayıt hedefleri bu sınıfı kullanmaz, telefon onları onaramaz. `SenkronDenetimi` + `SenkronDenetimController`: `GET /sync/denetim` (tip → `[kova, sayı, md5]` LİSTESİ; sözlük olsaydı PHP sayısal anahtarları JSON listesine çevirirdi), `GET /sync/denetim/kova`, `POST /sync/denetim/satirlar` (≤500, silinmiş satır dahil). Kova = kimliğin SON hex karakteri (UUIDv7 hep `01…` ile başlar). Damga = `floor(epoch(updated_occurred_at)*1000)`. Test: `SenkronDenetimiTest` (6).
- Mobil: `missing_parent` karantina değil: `pending`, deneme sayacı artar, karantina eşiği 10 (`eksikBaglantiEsigi`). `PushOzeti.eksikBaglanti`. `lib/sync/sync_denetim.dart` (`part`): özet karşılaştır, uyuşmayan kovanın listesini iste. Sunucuda yeni/eksik olan iner (`_applyEntity`, çakışma kuralıyla). Telefonda yeni/eksik olan kuyruğun BAŞINA, satırın kendi damgasıyla ve bayi damgasıyla yazılır. Gönderilmemiş düzenlemesi olan varlığa dokunulmaz, hiçbir yol silmez. `SyncService._pushVePull`: push → pull → `gerekirseDenetle` (ilk tur, eksik bağlantıda en az 2 dk, aksi 6 sa) → bir şey yazdıysa ikinci push. Denetim hatası turu düşürmez. `crypto` doğrudan bağımlılık oldu (saf Dart). Test: `test/senkron_denetimi_test.dart` (15, md5 sabit vektörü node ile üretildi, uçtan uca tek tur testi), fikstür `test/support/denetim_ortami.dart`.
- ✅ Gerçek cihazda doğrulandı (2026-12-01, Samsung SM-S721B, test 1.19.0 yapım 655, API 1.33.0). (1) Uyumlu durumda ilk tur yalnız `GET /sync/denetim` attı, kova isteği yok: 6 tip × 16 kovanın hepsi bit bit tuttu. (2) Kayıp deneyi: "Bayi Testi" müşterisi ve telefonu test DB'den SİLİNDİ (önce `/root/onarim_test/kayip_deneyi_oncesi.sql`), uygulama yeniden başlatıldı. Tek turda yalnız iki kova soruldu (`customer/f`, `customer_phone/2`), telefon ikisini yeniden gönderdi, sunucuda geri geldiler, red yok.
- ~~olay tabanlı tipler denetimde yok~~ → ikinci yarıda eklendi (aşağıda).

**2. adım ikinci yarı (olay tipleri):**
- Kural: UYDURMA OLAY ÜRETİLMEZ. Sipariş olayı ve defter kaydı telefonda özgün `client_event_id`leriyle durur ve AYNI kimlikle yeniden oynatılır. "Oluşturuldu" olayı siparişi satırlarıyla kurar. Sipariş durumu, toplamı ve ataması sunucuda olaylardan türer. Sipariş ve sipariş satırı yalnız İNER. Kasa devri ve kapanış telefonun kendi zarfıyla gider (geri alma kaydı dar zarfla).
- API: `SenkronDenetimi::TIPLER` artık `[model, tablo, anahtar, damga, silindi]`. Olay tiplerinde damga `0`. Sipariş olayının anahtarı `client_event_id`'dir, çünkü telefonun yerel olay satırı farklı id taşır.
- API: **`IslenmisIz`.** İşlenmiş ama izi kaybolmuş olay (`processed_events` var, iş satırı yok) artık `duplicate` değil yeniden uygulanır. Olmasaydı kısmi kayıpta yeniden oynatılan özgün olay "zaten işledim" alır ve kayıp hiç kapanmazdı. `processed_events` INSERT `ON CONFLICT DO NOTHING` (uygulama rolü UPDATE/DELETE yapamaz). Push bayi kilidi altında sırayla koşar, çift uygulama yok. Test: `SenkronDenetimiTest` (9).
- Mobil: `_YerelSatir` + `_Gonderim`. Özgün olay kuyrukta varsa yeniden açılır (`acked`/`rejected` → `pending`, yerinde), yoksa başa yazılır. Sipariş olayları oluşma sırasıyla oynatılır. Olayı inen siparişin güncel satırı da iner. Tip sırası: müşteri/ürün/telefon/adres/muaf → sipariş, satır, olay → arama, defter → kasa devri, kapanış. Test: `test/senkron_denetimi_test.dart` (19).
- ✅ **Sipariş kaybı deneyi, gerçek cihazda** (2026-12-02, Samsung SM-S721B, test 1.20.2, API 1.35.0). Merkez'in teslim edilmiş 108 numaralı siparişi (180 TL, havale, kuryeli, 3 olay, 1 kalem, 2 defter) test DB'den silindi, 5 `processed_events` kaydı YERİNDE bırakıldı (kısmi kayıp). Yedek: `/root/onarim_test/siparis_kayip_deneyi_oncesi.sql`. Uygulama yeniden başlatıldı. Tek turda yalnız yedi kova soruldu, tek push gitti. Sipariş **108** numarasıyla, aynı kuryeyle, teslim / 180 TL / havale, 3 olay / 1 kalem / 2 defter, bakiye 0, red 0 döndü. Çift kayıt yok.
- Deneyin bulduğu üç kusur düzeltildi (1.20.1 / 1.20.2 / API 1.35.0). (1) Tohumlanmış "oluşturuldu" ve "atandı" olayları kişisiz/kalemsiz yük taşıyordu, artık telefondaki sipariş ve kalem satırından tamamlanıyor. (2) Aynı anlı olaylarda "oluşturuldu" önce gidiyor. Yeniden açılan özgün olay yerinde kalınca başa yazılan "teslim" ondan önce gidiyordu, artık hepsi denetimin sırasıyla başa taşınıyor. (3) Yeniden kurulan sipariş yeni numara alıyordu (108 → 115). `SiraKodu::bossaKoru` sunucunun bu kayda bu numarayı daha önce verdiğini `sync_changes`ten kanıtlarsa ve numara boşsa eskisini geri veriyor. Migration 801'in "istemci kodu dayatamaz" kuralı korunuyor, `SiraKoduTest` ve `PanelImportGenisSutunTest` bunu kilitliyor.
- ⚠️ AÇIK: ilk denetim canlıda bayi başına tam karşılaştırma yapar (9.300 müşterili bayide ~6 tip × 16 kova). Uyuşmazlık çıkan kovalar o anki gerçek farktır; ölçülmedi.

**1. adımda yapılanlar:**
- API: `EventValidator` isteğe bağlı `tenant_id` (uuid değilse `invalid_tenant_id`). `SyncService::push` damga oturumla uyuşmazsa `wrong_tenant`, uygulamaz, `processed_events`e yazmaz. Pull/push yanıtları `tenant_id` taşır. Test: `tests/Feature/Api/BayiDamgasiTest.php` (5).
- Mobil: `sync_meta.tenant_id` ve `outbox.tenant_id` (v33). `enqueueOutbox` damgalar. Push yalnız dosyanın bayisinin (ya da damgasız) satırlarını yollar, damgayı zarfa koyar. `SyncEngine._bayiyiOgren` her yanıtta ilk koşar: bilinmiyorsa öğrenir ve damgasız kuyruğu damgalar, uyuşmazsa `BayiUyusmazligi` ile hiçbir şey yazmadan durur.
- Mobil: `lib/data/bayi_dosyalari.dart` (`BayiKarari` saf karar, `DiskBayiDosyalari` taşıma ve geri alma). `Session.login` artık `GirisSonucu` döner: başka bayiye girişte dosyaya hiçbir şey yazmaz, `BayiDegisimi` döner. `lib/veri_koku.dart` veritabanının sahibidir: ağacı söker, dosyayı kapatır, taşır, yeni dosyayı açar, oturumu ona yazar, uygulamayı baştan kurar.
- Mobil: `lib/sync/yedek_kurtarma.dart` (1.17.0 penceresi) SİLİNDİ. Karantina yeniden denemesi yalnız `rejected` satırları sıraya alır.
- Test: `test/bayi_ayrimi_test.dart` (22), fikstür `test/support/bayi_ortami.dart`.

#### ⚠️ 1. ADIMDA AÇIK
- CI `mobil-apk` ilk denemede `libsqlite3.x64.android.so` hash uyuşmazlığıyla düştü (bozuk indirme, kodla ilgisiz), yeniden koşunca yeşil. `scripts/ci-varlik-indirmesini-yeniden-dene.sh` bu imzayı (`Hash of downloaded file`) tanımıyor, eklenmeli.
- Canlıya (`main`) geçiş yapılmadı. Saha telefonları 1.17.0 penceresini taşıyor. 1.18.0 sahaya çıkınca pencere biter.
- Bilinen boşluk: yerli arama kuyruğu dosyası (`sipario_cagri_kuyrugu.txt`) bayi ayrımı yapmaz. Önceki bayinin oturumunda yakalanıp değişimden sonra boşaltılan arama yeni bayiye yazılır. Küçük, ama 2. adımla birlikte kapatılmalı.
- Bilinen boşluk: v33 öncesi, güncellemeden sonra hiç senkron olmamış ve başka kullanıcının girdiği dosya `kullanici_<id>` adıyla kenara alınır. Aynı bayinin iki kullanıcısıysa yeni kullanıcı sunucudan tam indirir (kayıp yok, yalnız trafik).

### (ÖNCEKİ) VARDİYA DEVİR NOTU — 2026-12-01 — **TEST SUNUCUSU VERİTABANI DA ONARILDI** (API 1.31.2 → **1.31.3**, mobil 1.17.0 değişmedi)

Gerekçeler DECISIONS.md 2026-12-01. Bir önceki notun "test sunucusu da boş" açık işi kapandı.

**Ölçülen durum:** test DB'de 7 müşteri, 2 sipariş, 4 defter vardı, hepsi 17.11'de oluşmuştu. Yedekte (`/root/sipario_dev_yedek.sql.gz`, `sipario` bölümü satır 252–19483) 20 müşteri, 53 sipariş, 83 defter, 4.227 arama kaydı. 17.11'den bu yana 317 red (`domain_rejected`, çoğu `call_log`).

**Canlıda olmayan iki sorun çıktı, betik ona göre değişti (`/root/onarim_test/onarim_test.php`):**
- **Tenant kayması:** 17.11 15:13'te demo hesabıyla (Merkez Su Bayii) açık bir telefon Test Bayi'nin eski kayıtlarını yeniden gönderdi. Sunucu tenant'ı oturumdan aldığı için 4 müşteri, 2 sipariş, 2 satır, 4 defter, 1 ürün ve 5 arama kaydı Merkez'e yazılmıştı. Bu satırlar ve FK ile bağlı çocukları Merkez'den kaldırıldı, yedekteki doğru tenant'lı hâlleri Test Bayi'ye döndü. Merkez telefonlarına 14 `delete` yayıldı. Defter/olay telefonda append-only olduğu için demo telefonda 4 defter ve 4 olay artığı kalabilir (yalnız test verisi). Cihaz satırı ve Merkez'deki `processed_events` bilerek bırakıldı. Telefon aynı olayları tekrar gönderirse `duplicate` döner.
- **Yedeğin `sync_changes`'ı alınmadı:** seq 1–791 test DB'de doluydu. Canlı betiğin yolu yalnız 792–5508 kuyruğunu eklerdi. O zaman yeni kurulan telefon ilk seq'lerdeki kayıtları hiç almaz, eski telefon da yeniden gönderilmiş kaydın eski hâlini çekerdi (istemci çekileni doğrudan yazar). Bunun yerine telefona inen 13 tipin tüm satırı son hâliyle `max(canlı seq, yedek seq)+1`'den yayıldı. İmleci eski sunucuda kalmış telefon da kaçırmaz.

**Sonuç (bağımsız ölçüldü):** Merkez 11 müşteri / 15 sipariş / 14 defter, Test Bayi 9 / 38 / 69. Tenant uyuşmazlığı 0, bakiye sapması 0, kod çakışması 0, öksüz FK 0. `SyncService::pull` ölçümü: Test Bayi `since=795` → 5509..10832 (5.324 değişiklik), Merkez `since=28` → 29..184 (156 değişiklik, 14 silme dahil).

**Sunucudaki dosyalar (`/root/onarim_test/`):** `test_onarim_oncesi_20261201_181812.sql.gz` ve `test_uygulama_oncesi_20261201_182345.sql.gz` (onarım öncesi), `onarim_test.php`, `pull_olc.php`, `uygulama.log`, ara dosyalar. Test DB'de `yedek` şeması ve `sipario_kurtarma` veritabanı DURUYOR.

#### ⚠️ AÇIK İŞ
- ✅ (2026-12-02 ölçüldü, canlıda yalnız okuma) ~~Canlı onarımı yedeğin `sync_changes` kuyruğunu eklemişti.~~ Eklemiş: en büyük bayide 36.284 değişikliğin 35.474'ü yedekten. Ama **zarar yok**. (a) Yeni kurulan telefon ilk girişte veriyi tablolardan alır, geçmişten değil. (b) Her tipte (müşteri 9.349, telefon 13.652, adres 9.165, ürün 54, sipariş 991, defter 1.603, arama 4.511, muaf 1) her satır günlükte var ve günlükteki SON hâl tablodakiyle aynı (damga, kod, bakiye, sipariş durumu/tutarı/kodu): fark 0. Geçmişi sırayla uygulayan telefon son hâlde kalır. Not: Antigravity'nin "+100.000 seq kaydırma" migration'ı canlıda koşmuş (sayaçlar 100.790 ve 106.447), testte koşmamıştı.
- 🔴 **Başka bayiyle giriş, önceki bayinin verisini ve gönderim kuyruğunu yeni bayiye taşıyor (kodda doğrulandı).** `Session.logout()` yalnız oturum alanlarını siler (`apps/mobile/lib/auth/session.dart:115`). İş verisi, outbox ve imleç bilerek kalır. `login()` gelen `tenant` öncekiyle aynı mı diye bakmıyor. Kanıt: Samsung test telefonu (SM-S721B) 6 Kasım'da Test Bayi'deydi, sonra demo hesabına (Merkez) geçti. 17.11'de Test Bayi müşterilerini Merkez'e yazdı. Ardından 10 eski Test Bayi arama kaydı Merkez'e gönderilmeye çalışıldı ve kalıcı karantinaya düştü: 4 `domain_rejected`, 6 `invalid_data`. "317 red" bu 10 kaydın tekrarlarıydı. Bu bir bayiler arası veri sızıntısı. Bir bayinin müşteri adları başka bayinin telefonunda ve sunucusunda görünüyor. Düzeltme yönü: login yanıtındaki `tenant_id` yereldeki önceki bayiden farklıysa yerel veri silinmeden giriş reddedilmeli. Önceki bayinin kuyruğu boşsa yerel veri temizlenmeli. Çözülene kadar sahada telefonda hesap değiştirilmemeli. O telefonun test uygulaması verisi 2026-12-01'de `pm clear` ile temizlendi (kullanıcı onayıyla).
- ✅ (2026-12-02 ölçüldü) ~~Canlıda tenant kayması sorgusu~~ → **canlıda bayiler arası kayma yok.** (a) `yedek` şemasına göre 19 tabloda kayan satır 0. (b) Başka bayiye kayıtlı cihazdan gelen değişiklik araması: en büyük bayiye (`01a0911b`) iki cihazdan 422 değişiklik var, hepsi meşru iş. 24–25 Eylül'de başka bir bayinin (`01a0584f`) patron cihazıyla bu bayi kuruldu. Yazılan ürünler o bayinin ürün listesiyle eşleşmiyor (farklı ürün grubu). 422 aramanın 333'ü yazılan bayinin kendi müşteri numarası. Demo bayi cihazının tek kaydı, 11 Eylül aktarımındaki mevcut bir müşteriyi düzenlemek. Cihaz kaydı bayi değiştiremediği için (409) cihaz hâlâ ilk bayisinde görünüyor; bu kayma işareti değildir.


> 🗄️ **ESKİ DEVİR NOTLARI ARŞİVDE** (2026-12-13'te bölündü): 2026-11-17 ve öncesi devir notları, eski
> SIRADAKİ İŞLER listeleri ve faz kayıtları `docs/arsiv/PLAN-2026-07-11.md` dosyasında, metni değişmeden.
> Eski bir olayı ararken oraya bak (`grep`). Yeni devir notu her zaman bu dosyanın `## Güncel durum` bölümüne yazılır.

## 🔴 SIRADAKİ İŞLER — TEK LİSTE (vardiyaya başlayan BURADAN devam eder)

> 🟢 **2026-08-18 GÜNCELLEMESİ — ORTAM MADDELERİ BİTTİ, LİSTE NEREDEYSE BOŞ.**
> **10 · 11 · 16 · 17 kapandı** (SSH erişimi denenince açık çıktı — önceki vardiyanın
> "erişim yok" hükmü ölçülmemişti). Bu bölümde **açık kalan iş maddesi kalmadı**; geriye
> yalnız kullanıcı kararına bağlı olanlar duruyor: **0** (üretime geçiş) · **13** (dev→main
> merge, zamanı kullanıcı söyler).
> 🟡 **BİR MADDE GERİ AÇILDI, AYNI GÜN KULLANICI TARAFINDAN KAPATILDI: 19 (gerçek yol ağı).**
> "Kapandı" yazıyordu, ölçülünce kapalı çıktı. Kullanıcı `ROTA_SURUCU=google` yaptı → yine
> yakın komşu döndü; kök neden bulundu: **`GOOGLE_ROUTES_KEY` BOŞTU** ve motor anahtarsızken
> *sessizce, günlüğe bile yazmadan* yedeğe düşüyor. Kullanıcı anahtarı doldurup redeploy etti.
> **Son adım bağımsız ölçülmedi — sonraki vardiya `auto-route` çağırıp `engine`e baksın.**
>
> 🔴 **2026-08-17/2 GÜNCELLEMESİ — KOD BORÇLARI KAPANDI.** 7 · 8 · 9 · 14 · 15 kapandı (ayrıntı
> 2026-08-17/2 devir notunda). **Bu bölümden geriye yalnız ORTAM/İŞLETME maddeleri (10 · 11 · 16 ·
> 17) ve iki AÇIK KUYRUK kaldı:** LWW saniye-altı `incomplete`i ve 500 satır kuralının TEST tarafı
> (14 dosya). Ayrıca kayda geçen bir bulgu var, kararı kullanıcıda: `YoneticiKapisi` rol `null`
> iken açılıyor, `yetkiler(rol: null)` ise en dar kümeyi veriyor.
>
> 🔴 **2026-08-17 GÜNCELLEMESİ — LİSTE KISALDI.** Kapananlar: **2** (Telegram bildirimi) ·
> **3** (Google anahtarı IP kısıtlaması) · **4** (SMTP/e-posta gerçekten gidiyor) ·
> **12** (deneme APK'sı kuruldu) · **18** (Coolify deploy kilidi) · **19** (gerçek yol ağı açık).
> Ayrıca **arayan tanıma 20/20 ölçümü yapıldı → Faz 0'ın şartı düştü, GO kesin.**
> Kullanıcı kararıyla **ASKIYA ALINANLAR — bu listeye bir daha girmezler:** iyzico · Apple/D-U-N-S ·
> iOS · e-arşiv fatura. **Açık ama acelesi yok:** Android release keystore.
> **Kullanıcıda kalan tek küçük iş:** Coolify'da `YEDEK_EPOSTA` tanımı.
>
> **2026-08-10 GÜNCELLEMESİ:** 6. madde (API sürümü okunmuyor) **KAPANDI**. 9. madde (yükseltme
> yolu testi) ilk taksitini aldı (`migration_v16_test.dart`) ama KURAL olarak duruyor: şema
> değiştiren her vardiya kendi testini yazmalı. Listeye üç yeni madde eklendi (13-15).

**İNSAN/GÜVENLİK — önce bunlar:**

0. **[✅ KAPANDI — 2026-08-25 yayına geçildi, 2026-08-28'de ÖLÇÜLEREK doğrulandı]**
   Coolify'da **"Sipario Live"** uygulaması `main` dalından `sipario.com.tr` + `www` ile ayakta:
   `/up` → 200, `/api/v1/version` → `1.18.0`. Test ortamı ayrı ("Sipario Dev", `dev` dalı,
   `test.sipario.com.tr`). Aşağıdaki "beklemede" metni **BAYATTIR**, tarihsel olarak duruyor.
   ⚠️ Bir sonraki vardiya `api.sipario.com.tr` 503'ünü arıza sanmasın: o alan adı hiçbir
   uygulamaya bağlı değil, sahipsiz DNS kaydıdır — API `sipario.com.tr/api/v1` üzerindedir.
   🔴 **Yayın sonrası kalan tek gerçek borç: KÜNYE** — canlı hukuk belgelerinde 58 adet
   "DOLDURULACAK" işareti var (Coolify'da hiç `COMPANY_*` tanımlı değil). Ayrıntı ve iki gruplu
   iş listesi 2026-08-28 devir notunda.

0b. **⏸️ (BAYAT — özgün metin) ÜRETİM BEKLEMEDE — KULLANICI KARARI, ACELE EDİLMEZ (2026-08-15'te teyit edildi).**
   *"Sunucu tarafında sadece test ile devam ediyorum, her şey oturduğunda canlıya geçeceğim;
   geçileceği zaman haber ederim."* Yani aşağıdaki kurulum tarifi **hazır beklesin, kendi
   başına uygulanmasın** — geçiş komutunu kullanıcı verir. Tarif olduğu gibi geçerlidir:
   (dev ✅ kuruldu ve yeşil). Kullanıcı 2026-08-10/2 vardiyasında
   `Sipario App` ve `Sipario Dev`'i Coolify'dan sildi (bilerek); dev sıfırdan kuruldu, üretim
   bekliyor. Kurarken **iki tuzak** (dev'de ikisi de doğru yapıldı, üretimde tekrarlanmalı):
   (a) `SIPARIO_APP_PASSWORD` / `SIPARIO_PANEL_PASSWORD` değişkenlerini panele **ekleme** —
   compose artık kullanmıyor, durmaları yalnız bir sonraki teşhisi yanıltır (bu vardiyada
   saatlerce yanılttı). (b) `LOG_CHANNEL`'ı panelde **tanımlama** — compose'daki
   `${LOG_CHANNEL:-stderr}` varsayılanı, panelde `stack` tanımlı olduğu için aylardır ölüydü ve
   geceki çöküşün kanıtını yok eden şey buydu. Tanımlamazsan varsayılan ilk kez gerçekten işler.
   ⚠️ Üretim `main`'den deploy edilir; **önce 13. madde (merge) yapılmalı**, yoksa üretim
   düzeltmeyi taşımaz.
1. **[✅ KAPANDI — 2026-08-15, KULLANICI ONAYIYLA ES GEÇİLDİ]** ~~SSH anahtarını döndür.~~
   Claude'un erişim anahtarı tazelendi (`sipario_v2_ed25519`), yanmış olan sunucudan silindi ve
   reddedildiği ölçüldü. Coolify'ın KENDİ sunucu anahtarı eski kalıyor: **Coolify kullanımdaki
   anahtarı silmeye izin vermiyor**, döndürme teknik olarak engellendi ve kullanıcı riski
   bilerek kabul etti. **Bu madde bir daha SIRADAKİ İŞLER'e alınmaz** — yeniden açılması ancak
   yeni bir kullanıcı kararıyla olur.
1b. ~~**SSH ANAHTARINI DÖNDÜR.**~~ (özgün metin) Teşhis sırasında Coolify'ın sunucu SSH ÖZEL ANAHTARI sohbete düz
   metin yapıştırıldı (kullanıcı verdi, kullanıldı, geçici kopya silindi) — ama oturum dökümünde
   ve kabuk geçmişinde duruyor. Coolify → Keys & Tokens → yeni anahtar; sunucuda
   `authorized_keys`ten eskisini çıkar. **Bu listenin en acil maddesi.**
2. **[✅ KAPANDI — 2026-08-17, kullanıcı doğruladı]** ~~Bildirim kanalı kur~~ — Coolify →
   Notifications → **Telegram** kuruldu ve bildirimler kullanıcının telefonuna DÜŞÜYOR
   (kullanıcının kendi cümlesi). Artık bir çöküşü fark etmek ölçüme değil kanala bağlı.
   **Bu madde bir daha SIRADAKİ İŞLER'e alınmaz.**
3. **[✅ KAPANDI — 2026-08-17, kullanıcı doğruladı]** ~~Google anahtarını kısıtla~~ — anahtarlar
   **IP ile kısıtlandı**. Sohbete sızan anahtarın serbest kullanımı böylece kapandı.
   **Bu madde bir daha SIRADAKİ İŞLER'e alınmaz.**
4. **[✅ KAPANDI — 2026-08-17, kullanıcı doğruladı]** ~~SMTP bağla / bir postanın gittiğini gör~~ —
   **test sunucusunda e-postalar GİDİYOR.** Yani `MAIL_MAILER` gerçekten `smtp`, `log` değil; parola
   sıfırlama ve yedek postası da aynı yoldan çıkıyor. (Coolify değişkenleri 2026-08-15'te zaten
   tanımlıydı: `titan.hayalhost.com:465`.) **Bu madde bir daha SIRADAKİ İŞLER'e alınmaz.**
5. **[✅ KAPANDI — 2026-08-15, kullanıcı kararı]** ~~Makine dışı yedek kararı~~ — S3 ertelendi;
   yerine her sabah 08:00'de indirme bağlantısı `YEDEK_EPOSTA` adresine postalanıyor
   (`yedek:baglanti-gonder`). ⚠️ Sınırı yazılı: yedeğin makine dışına çıkması **insanın postayı
   açıp indirmesine** bağlıdır, otomatik uzak kopyanın yerini tutmaz. **Coolify'da `YEDEK_EPOSTA`
   tanımlanmadan bu görev her sabah HATA ile çıkar** (bilerek: sessizce başarılı dönmez).

**KOD BORÇLARI:**

6. **[✅ KAPANDI — 2026-08-10]** ~~API sürümü hiçbir yanıtta okunmuyor~~ — `AppendServerMeta` her
   JSON yanıta `api_version` koyuyor · kimliksiz `GET /api/v1/version` · telefon `sync_meta`ya
   önbellekliyor (şema v16) · Ayarlar → Hakkında'da "Sunucu" satırı · durum çubuğu canlı/ağaç
   farkını `API 1.0.0→1.0.1` biçiminde gösteriyor. **Kalan tek adım: canlıya deploy** (13. madde).
7. **[✅ KAPANDI — 2026-08-17]** ~~Yetki Matrisi'nin testi yok~~ — 26 satır × 5 senaryoluk veri
   tablosu (`test/support/yetki_matrisi_tablosu.dart`) + **32 test**. ⚠️ **LWW saniye-altı ayrımı
   AÇIK KALDI** (`SyncZamanNormalizasyonuTest.php:208`, kasıtlı `incomplete` — canlı sinyal olarak
   duruyor; kapatmak damga çözünürlüğü değişikliği ister).
8. **[✅ KAPANDI — 2026-08-17]** ~~500 satır kuralını 13 dosya çiğniyor~~ — **`apps/mobile/lib`
   altında 500'ü aşan dosya KALMADI** (önce/sonra tablosu 2026-08-17/2 devir notunda).
   ⚠️ **TEST TARAFI AÇIK: 14 test dosyası 500'ü aşıyor** (toplam 9.214 satır; `ara_tahsilat_test`
   1126 · `ui_siparis_harita_test` 925 · `ui_siparis_test` 862 …). Kural testlere de uygulanır.
9. **[✅ KAPANDI — 2026-08-17]** ~~Yükseltme yolu testi~~ — v1/v7/v8 **zincir** testleri +
   v19/v20/v21 + ortak iskele (`test/support/migration_yardimcilari.dart`). En değerli parça
   `semaTamOlmali`: yükseltilmiş şemayı taze şemayla karşılaştırır ve "ALTER yazmayı unutulmuş
   kolon" sınıfını tek başına yakalar. **Bu testler yazılır yazılmaz iki gerçek arıza buldu**
   (bkz. 2026-08-17/2 devir notu). Kural olarak duruyor: şema değiştiren her vardiya kendi
   testini yazar.

**ORTAM/İŞLETME:**

10. **[✅ İNCELENDİ VE KAPANDI — 2026-08-18, YENİDEN ÖLÇÜLDÜ]** ~~Deploy kesintisi 52,3 sn~~ —
    **48 sn** (0,5 sn aralıklı sonda: 1 bağlantı hatası + 60 ardışık 503, `02:24:53→02:25:40`).
    Ölçüm YENİDEN ÜRETİLEBİLİR: tek seferlik aksama değil, düzenin kendisi. Sebep compose'da
    zaten yazılı — `deploy:` bloğu Swarm dışında yok sayılır, `start-first` diye bir şey yoktur;
    Coolify eski kabı durdurup yenisini kurar ve `start_period: 40s` healthcheck'i beklenir.
    **Karar DEĞİŞMEDİ:** sıfırlamak iki replika + expand/contract migration disiplini ister;
    bugünkü tek kullanıcı test ortamıdır, 48 sn'nin bedeli sıfırdır. Madde "araştırılacak"
    olmaktan çıktı, **ölçülmüş ve bilinçle kabul edilmiş** hâle geçti. Üretime geçiş günü
    yeniden tartılır (0. madde), o güne kadar iş maddesi değildir.
11. **[✅ KAPANDI — 2026-08-18]** ~~Test ortamı boş~~ — **DemoSeeder koşuldu.** Maddenin metni de
    bayatmış: `test-bayi` zaten vardı (2 kullanıcı · 6 müşteri · 21 sipariş), eksik olan DEMO
    bayisiydi. Şimdi 5 kullanıcı · 11 müşteri · 10 ürün · 15 sipariş · 14 defter kaydı · 6 çağrı.
    Giriş **uygulamanın kendi yolundan** doğrulandı: `POST /api/v1/auth/login` → HTTP 200
    (`demo/demo/demo1234`). ⚠️ Uç nokta `/api/v1/login` değil **`/api/v1/auth/login`**tir.
    Canlıya bulaşma yok: seeder idempotent ve tek işlem, mevcut bayiye dokunmadı.
12. **[✅ KAPANDI — 2026-08-17, kullanıcı doğruladı]** ~~Deneme APK'sı bir kez ELLE kurulmalı~~ —
    **kuruldu ve testleri yapıldı.** Yeni paket kimliği (`com.sipario.app.test`) cihazda; bundan
    sonrası kendi kendini günceller. **Bu madde bir daha SIRADAKİ İŞLER'e alınmaz.**

**YENİ (2026-08-10):**

13. **[🔄 AKAN İŞ — 2026-08-28: PR #17 AÇIK VE YEŞİL, MERGE BEKLİYOR]** Kullanıcı *"main ile
    eşitle"* dedi; dev push edildi, PR #17 açıldı, **API CI'ın iki koşumu da yeşil**. Merge
    komutu (`gh pr merge 17 --merge`) **izin sınıflandırıcısı tarafından iki kez engellendi** —
    eksik olan kod ya da yeşil değil, yalnız yetki. Merge edildiğinde "Sipario Live" `main`'den
    otomatik deploy eder ve canlı API 1.18.0 → **1.19.0** olur (doğrulama tek satır:
    `curl -s https://sipario.com.tr/api/v1/version`). ⚠️ Deploy sırasında **~48 sn kesinti**
    beklenir (10. madde: ölçülmüş ve bilinçle kabul edilmiş).
    Aşağıdaki 2026-08-10/2026-08-15 metni tarihsel olarak duruyor: Aşağıdaki gerekçe
    teknik olarak hâlâ doğrudur ve geçiş günü okunacaktır; ama geçişin ZAMANINI kullanıcı
    söyler. Fark bu vardiyada ölçüldü: `main` 2026-08-10'da donmuş, `dev` **78 commit** önde.
    ⚠️ (Aşağıdaki "ACİL" değerlendirmesi 2026-08-10 tarihlidir, tarihsel olarak korunuyor:) `main` (`827767a`) rol parolası eşitleme düzeltmesini (`3ec0384`) TAŞIMIYOR. Üretim
    `main`'den deploy edildiği için, `main` merge edilmeden kurulan bir üretim ilk parola
    döndürmesinde birebir aynı arızayla düşer. Merge edilmesi gereken 4 commit var.
    Aşağıdaki `/api/v1/version` gerekçesi hâlâ geçerli ve aynı merge'le kapanır.
    `/api/v1/version` yalnız bu ağaçta var; deploy
    edilene kadar durum çubuğunun canlı sürüm ölçümü sessizce boş kalır ve API sürümü işinin
    yarısı kâğıt üstünde durur. Deploy sonrası tek satırlık doğrulama:
    `curl -s https://api.sipario.com.tr/api/v1/version` → `{"api_version":"1.1.0",...}`.
    **API sürümü 1.0.0 → 1.1.0 ZATEN ARTIRILDI** (aynı commit'te; MINOR = geriye dönük uyumlu
    yeni alan).
    ⚠️ **ÖLÇÜLDÜ — çubuktaki `→` oku BU deploy'da ÇIKMAZ:** canlıda `/version` uç noktası HENÜZ
    YOK, yani canlı sürüm `1.0.0` diye okunmuyor, HİÇ okunamıyor (istek 404 → `apiCanli` boş →
    sessizce ağaçtaki değere düşülür, tasarlanan davranış). Bu yüzden çubuk şu an tek numara
    gösteriyor: `API 1.1.0`. **Deploy'un indiğinin işareti okun kaybolması değil, canlı okumanın
    BAŞLAMASIDIR** — ok mekanizması ancak bir SONRAKİ sürüm artışından itibaren iş görür.
    Bu tur için doğrulama yukarıdaki `curl`dür.
14. **[✅ KAPANDI — 2026-08-17, ÖLÇÜLDÜ]** ~~Flutter SDK ↔ `pubspec.lock` sapması~~ — **sapma
    ölçülemedi:** tam takım koşuldu, `pubspec.lock` DEĞİŞMEDİ ve `dart analyze` **0 issue** verdi;
    bahsi geçen `onReorder` info'su artık ÇIKMIYOR (çağrı hâlâ yerinde,
    `order_list_parts.dart:282`). **Göç KÖR YAPILMADI** — indeks kaydırma semantiği siparişlerin
    sürükle-sırala davranışını sessizce bozabilirdi ve bunu gerektiren bir kanıt yok.
    "analyze 0" yeniden otomatik doğru.
15. **[✅ KAPANDI — 2026-08-17]** ~~Test içine SABİT YAZILMIŞ İŞ DEĞERLERİ~~ — tarandı, iki gerçek
    bulgu düzeltildi: `SubscriptionTest` dönem süresini `BillingPeriod::Yearly->uzat()`tan okuyor
    (eski `addDays(300)` eşiği "yıllık"ı değil yalnız "çok uzun"u kanıtlıyordu), `LiveLocationTest`
    sınırı `config('konum.kalp_atisi_limit')`ten okuyor. ⚠️ **Düzeltme testin varlık sebebini
    delmesin diye** konum testine ayrıca "sınır genel API sınırından DAR olmalı" iddiası eklendi —
    yoksa değeri kaynaktan okumak testi "her zaman geçer" hâline getirirdi.

**YENİ (2026-08-10/2):**

16. **[✅ KAPANDI — 2026-08-18, iki vardiyada bağımsız olarak aynı sayı]** ~~`${DEGISKEN:-varsayilan}`
    tuzağını tara~~ — compose'da **64** varsayılanlı satır, panelde **68** tanımlı anahtar →
    **yalnız 2 varsayılan fiilen yürürlükte:** `YEDEK_DIZIN:-/backups` ve `YEDEK_TAZELIK_SAAT:-30`.
    (Üçüncü eşleşme `${DEGISKEN:-varsayilan}`, yorum satırındaki örnektir.)
    🔴 **Maddenin metninden daha keskin olan asıl ders:** ölü varsayılanların çoğu panel değeriyle
    **birebir aynıdır** (`LOG_CHANNEL=stderr`, `CACHE_STORE=database`, `SESSION_DRIVER=database`,
    `QUEUE_CONNECTION=database`, `BCRYPT_ROUNDS=12`). Yani `docker inspect` çıktısındaki DEĞERE
    bakarak hangisinin yürürlükte olduğu **ayırt edilemez** — eşitlik, varsayılanın yaşadığının
    değil yalnızca çakıştığının kanıtıdır. Tek güvenilir ölçüt: *anahtar panelde tanımlı mı?*
    Yeni bir `:-` satırı eklendiğinde bu tarama tekrarlanır (iki komut: panel anahtar listesi ×
    `grep -oE '\$\{[A-Z_]+:-'`).
17. **[✅ KAPANDI — 2026-08-18, SİLİNDİ]** ~~Öksüz hacimleri karara bağla~~ — **10 hacim silindi
    (~377 MB).** Silmeden önce içerik okundu, çünkü maddenin asıl sorusu disk değil *"veri silindi
    mi?"* belirsizliğiydi: yedek hacimlerindeki `pg_dump` açıldı ve **tek bayi slug `demo` /
    "Merkez Su Bayii"**, yani `DemoSeeder`'ın SENTETİK verisi çıktı. **Gerçek bayi/müşteri verisi
    YOKTU** — silme hiçbir şey kaybettirmedi ve KVKK tarafında doğru olan da buydu.
    Silinenler: `h43pc3…`(3) · `pz3gsgc8…`(2) · `un35zcb3…`(2) · `xwdasjxc3…`(3).
    Dökümler (~700 KB) `/root/oksuz-hacim-arsiv/` altında `OKUBENI.txt` ile duruyor; o dizin
    serbestçe silinebilir (`rm -rf /root/oksuz-hacim-arsiv`). Silme sonrası beş kap sağlıklı,
    site HTTP 200. Kalan iki hacim (`l1o1xouu…`) KULLANIMDADIR.
    ⚠️ Coolify uygulamayı silerken hacmi silmemeye devam edecek — bu tarama yeni kuşaklar
    biriktikçe tekrarlanır; ölçüt "kullanımda mı" (`docker inspect` ile kap bağlarını tara).
18. **[✅ KAPANDI — 2026-08-17, kullanıcı doğruladı]** ~~Coolify `StopApplication` → `CleanupDocker`
    → `external` ağ silinir → deploy kilitlenir.~~ **Sorun çözüldü.** Kilit bir daha gündeme
    gelmeyecek; aşağıdaki satır TARİHSEL KURTARMA BİLGİSİ olarak duruyor, iş maddesi değildir:
    kilit yeniden doğarsa çıkış yolu tek satırdır —
    `docker network create --driver bridge --attachable <app-uuid>`.
19. **🟡 KULLANICI KAPATTI — DOĞRULAMA SONRAKİ VARDİYAYA KALDI.** Kullanıcı 2026-08-18'de
    `ROTA_SURUCU=google` yaptı, ardından **`GOOGLE_ROUTES_KEY`i doldurdu ve redeploy etti**
    (kullanıcının bildirimi; bu son adım BAĞIMSIZ OLARAK ÖLÇÜLMEDİ — kullanıcı kendi ölçtüğünü
    söyledi ve tekrar ölçülmesini istemedi).
    ⚠️ **SONRAKİ VARDİYA BUNU BİR KEZ ÖLÇSÜN — çünkü bu madde daha önce iki kez ölçülmeden
    "kapandı" yazıldı ve iki kez de tutmadı.** Doğrulama env okumak DEĞİLDİR:
    `POST /api/v1/orders/auto-route` çağrılır ve yanıttaki **`engine` alanı `"google"` olmalıdır**
    (demo bayisi + koordinatlı sipariş + `start` konumu ile; ayrıntılı tarif aşağıdaki teşhis
    zincirinde). `"yakin-komsu"` dönüyorsa anahtar hâlâ boş ya da IP kısıtlaması sunucuyu
    (`187.124.191.134`) dışarıda bırakıyordur.
    (Geocoding API ve Routes API aynı Google projesinde — `142583979849` — etkin.)

    **2026-08-18 TEŞHİS ZİNCİRİ (uçtan uca ölçüldü, tahmin yok):**
    1. İlk ölçümde `ROTA_SURUCU=yakin-komsu`'ydu → kullanıcı panelde `google` yaptı + redeploy.
    2. Redeploy sonrası kap doğru: `ROTA_SURUCU=google`, `config('rota.surucu')=google`. ✅
    3. **Ama gerçek çağrı hâlâ yakın komşu döndü:** `POST /api/v1/orders/auto-route` →
       `"engine":"yakin-komsu"` (HTTP 200, demo bayisi, 4 sipariş + `start` konumu).
    4. Günlükte **düşüş uyarısı YOK** → motor Google'a gidip DÜŞMEDİ, hiç Google OLMADI.
    5. Kök neden: `AppServiceProvider::rotaMotoruKur()` son satırı
       `return $google->hazirMi() ? $google : $yakinKomsu;` — anahtar yoksa **sessizce** yakın
       komşu döner. Ölçüldü: `config('rota.google.api_key')` **uzunluk 0**, `base_url` doğru,
       `GOOGLE_GEOCODER_KEY` ise dolu (`AIzaSy…`). Yani boş olan yalnız ROTA anahtarı.

    ⚠️ **BU MADDENİN ASIL DERSİ — SESSİZ DÜŞÜŞ İKİ KATMANLI:** `siralamayiKos()` içindeki
    `catch (RotaException)` düşüşü **log'a yazar**; ama `hazirMi()` düşüşü **hiçbir iz
    bırakmaz.** Yani "günlükte uyarı yok" ≠ "Google çalışıyor" — tam tersine, yapılandırma
    eksikse hiç uyarı olmaz. `engine` alanı bu yüzden tek güvenilir tanıktır ve
    **doğrulama `auto-route`u GERÇEKTEN ÇAĞIRIP `engine`e bakmaktır**; env okumak yetmez.
    (2026-08-17'de bu madde "kapandı, `engine:"google"` döndü" diye yazılmıştı — ölçüm
    tekrarlanınca tutmadı.)

    ⚠️ Yürürlükte kalan kota kuralı: test ve üretim aynı Google anahtarını PAYLAŞMAMALI
    (test döngüsü üretimin kotasını yakar); dev'de `GEOCODING_DAILY_LIMIT` düşük tutulur (şu an 300).
    Not: kontör motordan bağımsız düşer ("1 sıralama = 1 kontör"), yani yakın komşuya düşülen
    her çağrı da hak yakar — özelliği yarım açık bırakmanın görünmez bir bedeli var.
    (ÖZGÜN, YANLIŞ ÇIKAN METİN:) ~~**AÇIK.** `ROTA_SURUCU=google` ve Routes API çalışıyor; yakın-komşu artık yalnız
    yedek yol (anahtar/kota/ağ arızasında controller sessizce ona düşer, kullanıcı 5xx görmez).~~
    ⚠️ **Yürürlükte kalan tek kural (iş maddesi değil, dikkat notu):** test ve üretim aynı Google
    anahtarını paylaşmamalı — test döngüsü üretimin kotasını yakar; dev'de `GEOCODING_DAILY_LIMIT`
    düşük tutulur.

---

## Ortam gereksinimleri (yeni makine kurulumu)

- Flutter 3.38+, Android SDK (cmdline-tools + lisanslar), gerçek Android cihaz
- PHP 8.3 + Composer, Docker Desktop
- `apps/api/.env` git'te YOK (bilinçli) — `.env.example`'dan kopyala;
  gizli değerler git dışında, elden paylaşılır
- GitHub erişimi: `tnyligokhan/sipario`, çalışma dalı `dev` (main korumalı)

## Devir ritüeli (vardiya sonu)

1. Claude'a: "PLAN.md güncel durum bölümünü ve varsa yeni kararları DECISIONS.md'ye işle"
2. Ağacın temiz olduğunu doğrula (`git status`) — otomatik commit hook'u genelde halleder
3. `git push` gittiğinden emin ol (hook push'u başarısızsa söyler)
4. Yarım kalan iş varsa PLAN.md'ye "yarım kaldı: ..." satırı bırak

> **MAKİNE NOTU (2026-07-29):** Bu makinede varsayılan JDK **25**'tir (`Eclipse Adoptium jdk-25.0.3.9`, PATH'te)
> ve Gradle 8.14'ün gömülü Kotlin derleyicisi bu sürüm dizgisini ayrıştıramıyor
> (`java.lang.IllegalArgumentException: 25.0.3`). Doğrudan `gradlew` çağrıları bu yüzden düşer.
> Çözüm: `$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"` (JDK 21) ile koş.
> `flutter build apk` ETKİLENMEZ — Flutter zaten Android Studio'nun JBR'ını kullanıyor
> (`flutter doctor -v` bunu yazar). CI de etkilenmez (kendi JDK'sını kurar).
