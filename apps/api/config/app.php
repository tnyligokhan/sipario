<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Application Name
    |--------------------------------------------------------------------------
    |
    | This value is the name of your application, which will be used when the
    | framework needs to place the application's name in a notification or
    | other UI elements where an application name needs to be displayed.
    |
    */

    'name' => env('APP_NAME', 'Laravel'),

    /*
    |--------------------------------------------------------------------------
    | API Sürümü — SemVer (kural: CLAUDE.md → "Sürümleme")
    |--------------------------------------------------------------------------
    |
    | SUNUCU SÖZLEŞMESİNİN sürümü. Mobil uygulamanın sürümünden BAĞIMSIZDIR
    | (`apps/mobile/pubspec.yaml`) ve ona eşitlenmez — ikisini aynı numaraya
    | bağlamak, ikisinden birinin numarasını anlamsız kılar.
    |
    | KODDA sabittir, `env()` ile DEĞİL: sürüm çalışan koda aittir, ortama değil.
    | Ortamdan okunsaydı canlı ile test farklı sürüm bildirebilir ve numara
    | "hangi kod koşuyor" sorusunu cevaplamaz hâle gelirdi.
    |
    | ARTIRMA (bu projede sürüm = istemci-sunucu sözleşmesi, kod büyüklüğü değil):
    |   MAJOR → eski istemci ÇALIŞAMAZ (alan kaldırıldı/anlamı değişti/zorunlu
    |           alan eklendi). Telefonlar offline-first çalışıp günlerce eski
    |           sürümde kalabildiği için bu bir OLAYDIR; eski istemcinin ne
    |           yapacağı önceden yazılı olarak kararlaştırılır.
    |   MINOR → geriye dönük uyumlu yeni alan/uç nokta.
    |   PATCH → sözleşmeyi değiştirmeyen düzeltme.
    |
    | 1.0.0 başlangıcı bilinçli: bu sözleşme 2026-08-07'den beri ÜRETİMDE ve
    | gerçek bayilere hizmet veriyor. Mobil tarafın 0.x'te olması mağaza
    | çıkışına bağlı ayrı bir eşiktir, API'yi ilgilendirmez.
    |
    | 1.1.0 (2026-08-10): her JSON yanıta `api_version` alanı + kimliksiz
    | `GET /v1/version` uç noktası. İkisi de EKLEME — eski istemci her ikisini
    | de görmezden gelir, yani MINOR. Artış deploy'a ERTELENMEDİ, bilinçli:
    | sürüm çalışan koda aittir (env'e değil), o yüzden alanı ekleyen commit
    | ile numarayı artıran commit AYNI olmak zorundadır. Ayrı bırakılsaydı
    | "1.0.0" iki farklı sözleşmeyi anlatırdı ve numaranın tek işi olan
    | "hangi kod koşuyor" sorusunu cevaplayamazdı.
    |
    | 1.4.0 (2026-08-13): `cash_handover` yükünde OPSİYONEL `reverses_handover_id`
    | (ara tahsilat iptali — ters satır, silme yok). Saf EKLEME: alanı hiç
    | göndermeyen eski istemci aynen çalışır, pull'da bilmediği anahtarı yok
    | sayar. Zorunlu alan eklenmedi, hiçbir alanın anlamı değişmedi → MINOR.
    | Mobil sürümüyle EŞİTLENMEZ: iki hat bağımsızdır (CLAUDE.md "Sürümleme").
    |
    | 1.7.0 (2026-08-14): PUSH BİLDİRİMİ. Sunucu, uygulanan senkron olaylarından
    | üçünde (sipariş kuryeye atandı · teslim edildi · kasa devredildi) ilgili
    | cihazlara FCM üzerinden VERİ dürtüsü gönderir. Sözleşme açısından saf
    | EKLEME ve bu yüzden MINOR: hiçbir uç nokta, alan ya da anlam değişmedi;
    | `POST /devices` zaten var olan `push_token` alanını artık gerçekten
    | kullanıyor. Push'u tanımayan eski istemci hiçbir şey kaybetmez — dürtü
    | yalnız bir HIZLANDIRICIDIR, veri mevcut senkronla akmaya devam eder.
    |
    | DAVRANIŞ DÜZELTMESİ (aynı sürümde): `POST /devices` ve giriş yolundaki
    | cihaz bloğu, `push_token` GÖNDERİLMEDİĞİNDE artık alana `null` YAZMIYOR.
    | Eskisi "verilmedi"yi "boşalt" sayıyordu; FCM jetonu girişten sonra
    | asenkron geldiği için bu, her açılışta jetonu silerdi.
    |
    */

    /*
    | 1.8.0 (2026-08-14): İKİ YENİ PUSH OLAYI — `siparis_iptal` (sipariş iptal
    | edildi ya da kuryeden geri alındı → o ana kadar ATANMIŞ kuryeye) ve
    | `yeni_cihaz` (hesap yeni bir telefonda açıldı → yöneticilere). Saf EKLEME,
    | yani MINOR: uç nokta, alan ya da anlam değişmedi; olayları tanımayan eski
    | istemci dürtüyü yok sayar ve veri mevcut senkronla akmaya devam eder.
    */

    /*
    | 1.11.0 (2026-08-18): KAPANIŞI GERİ ALMA + YÖNETİCİ ONAYI. İki ekleme:
    |
    | (1) `day_closings.reverses_closing_id` — kapatılmış bir gün/kurye hesabı
    | artık geri alınabiliyor. Kayıt SİLİNMEZ: geri alma, tabloya yazılan TERS
    | BİR SATIRdır (`cash_handovers.reverses_handover_id` deseninin aynısı) ve
    | orijinal kapanış kanıt olarak yerinde kalır.
    |
    | (2) `POST /auth/parola-dogrula` — oturumdaki kullanıcının parolasını
    | doğrular ("bu ekrana dokunan gerçekten sen misin?"). Kullanıcı adı
    | GÖVDEDEN ALINMAZ; doğrulanan her zaman token'ın sahibidir.
    |
    | MINOR: uç nokta eklendi, alan eklendi, hiçbir mevcut anlam değişmedi.
    |
    | ⚠️ ESKİ İSTEMCİ İÇİN BİLİNÇLİ BEDEL: 0.28.0 ve öncesi bir telefon, geri
    | alma satırını "ikinci bir kapanış" olarak indirir ve o günü hâlâ KAPALI
    | görür — yani yeni yeteneği kullanamaz. Yanlış PARA göstermez (arşiv
    | satırları olduğu gibi durur). Alternatif (yeni bir entity_type) olayın
    | eski istemcide tamamen KAYBOLMASI demekti; görünür ama etkisiz olmak,
    | hiç olmamaktan iyidir.
    |
    | 1.10.0 (2026-08-17): LWW SANİYE-ALTI AYRIMI. Çakışma çözümü ("son yazan
    | kazanır") aynı saniyeye düşen iki yazımı ayıramıyor, karar `device_id`
    | karşılaştırmasına iniyordu — yani kazanan daha YENİ olan değil, kimliği
    | BÜYÜK olandı ve çevrimdışı bir cihazın eski yazımı yeniyi ezebiliyordu.
    |
    | İKİ KIRPICI VARDI, ikisi de kapatıldı: (1) karar veren 19 kolon
    | `timestamptz(0)` idi → `timestamptz(6)`; (2) Eloquent'in damga biçimi
    | `Y-m-d H:i:s` (mikrosaniyesiz) olduğu için model, gelen `.900000`ı
    | KAYDEDERKEN kendisi kırpıyordu → `MikrosaniyeliDamga` trait'i (14 model).
    | Yalnız birincisi düzeltilseydi hiçbir şey değişmezdi.
    |
    | MINOR ve ESKİ İSTEMCİ KIRILMAZ: uygulama damgayı en başından mikrosaniyeli
    | GÖNDERİYORDU; değişen tek şey sunucunun artık o hassasiyeti KAYBETMEMESİ.
    | Uç nokta, alan ve anlam aynı; yalnız var olan bir alanın değer aralığı
    | genişledi. Değer DEĞİŞMEDİĞİ için `sync_changes`e delta da düşmez.
    |
    | 1.9.0 (2026-08-15): GÜNLÜK YEDEK BİLDİRİMİ. `backup` sidecar'ının ürettiği
    | dosyalar bugüne kadar yalnız kendi volume'ünde duruyordu ve hiçbir yerden
    | görünmüyordu; artık `app`/`scheduler` onları SALT-OKUNUR görüyor, panelde
    | superadmin'e açık bir indirme route'u (`panel.yedek.indir`) ve her sabah
    | 08:00'de bağlantıyı postalayan bir zamanlanmış görev var.
    |
    | MINOR ve MOBİLE TAMAMEN NÖTR: hiçbir API uç noktası, alanı ya da anlamı
    | değişmedi — eklenen yüzey panel (web) tarafındadır. Sürümün artmasının
    | sebebi sunucu davranışının GENİŞLEMESİdir; telefonlar bu sürümü hiç fark
    | etmeden çalışmaya devam eder.
    |
    | 1.12.0 (2026-08-19): SİTE METİNLERİ, HUKUK PAKETİ, ÖLÇÜM VE SEO.
    |
    | Üç iş kolu birden web yüzeyinde bitti:
    |  · Hukuk metinleri BAŞTAN YAZILDI ve 5'ten 10 belgeye çıktı (kullanım
    |    koşulları, gizlilik politikası, açık rıza, veri işleyen eki, KVKK
    |    başvuru formu eklendi). `subscription.legal_docs` haritası büyüdü,
    |    `subscription.legal` sürümleri 2026-07-15'ten 2026-08-19'a çekildi ve
    |    yeni bir `terms_version` hattı açıldı.
    |  · Google Analytics 4 + Consent Mode v2 eklendi; çerez rıza bandı ve
    |    `config/analitik.php` yeni. Site CSP'si ölçüm kaynaklarına açıldı,
    |    `Referrer-Policy` yüzeye göre ayrıştı.
    |  · `sitemap.xml`, `llms.txt`, genişletilmiş `robots.txt`, OG/Twitter meta
    |    ve JSON-LD yapısal verisi eklendi.
    |
    | NEDEN MINOR VE NEDEN MOBİL ETKİLENMEZ: hiçbir API uç noktası, alanı ya da
    | anlamı değişmedi — değişen her şey tarayıcı yüzeyindedir. Telefonlar bu
    | sürümü fark etmeden çalışmaya devam eder.
    |
    | ⚠️ TEK GERÇEK SÖZLEŞME DEĞİŞİKLİĞİ, KABUL SÜRÜMLERİNİN İLERLEMESİDİR:
    | `subscription_payments.consent_version` artık "…:2026-08-19" yazacak.
    | Eski kayıtlar 2026-07-15 ile duruyor ve DURMALIDIR — o bayiler o günkü
    | metni kabul etti. Sürümleri geriye dönük eşitlemek, kabul kaydını bir
    | delil olmaktan çıkarırdı.
    |
    | 1.13.0 (2026-08-20): TESLİMİ KİM YAPTI + TEZGÂH HESABI.
    |
    | İki iş kolu, ikisi de GERİYE DÖNÜK UYUMLU:
    |  · `orders.delivered_by_user_id` eklendi (migration 004016). `delivered`
    |    order olayının payload'ı artık OPSİYONEL bir `delivered_by_user_id`
    |    taşıyabiliyor; sunucu onu `assigned_user_id` ile AYNI desende doğrular
    |    (RLS-kapsamlı `User::exists`) ve önbelleği en son olaydan türetir.
    |    Anahtarı GÖNDERMEYEN eski istemciler aynen çalışır — alan null kalır ve
    |    okuma katmanı atamaya düşer.
    |  · Bayi kendi web panelinden TEZGÂH hesabı açabiliyor
    |    (`Provisioning::createStaff`). Kota artık patron dışındaki her aktif
    |    hesabı sayar: tezgâh bedava kalsaydı "3 kurye hesabı" sözü karşılıksız
    |    kalırdı — tezgâh da atama hedefi olabiliyor, yani teslimat yapabiliyor.
    |
    | NEDEN MINOR: yeni alan OPSİYONELDİR ve hiçbir mevcut alanın anlamı
    | değişmedi. Sahadaki eski telefon yeni sunucuyla çalışmaya devam eder;
    | tek farkı, yaptığı teslimatın "kim yaptı" bilgisini taşımamasıdır.
    |
    | ⚠️ SESSİZ DAVRANIŞ DEĞİŞİKLİĞİ (kayda geçsin): `KuryeKotasi` sayımı
    | genişledi. Üretimde `operator` rollü hesap AÇAN bir yol yoktu (ölçüldü),
    | yani bugün kimsenin kotası daralmıyor; ama kural bundan sonra geçerlidir.
    |
    | 1.14.0 (2026-08-22): TEK HESAP = TEK CİHAZ.
    |
    | Bir kullanıcı yeni bir telefonda giriş yaptığında o hesabın DİĞER bütün
    | token'ları düşürülür; eski telefon bir sonraki isteğinde 401 alır ve
    | gövdede `code: "oturum_baska_cihazda"` görür. Düşen token'ın cihazındaki
    | push jetonu da boşaltılır — oturumu kapanan telefon o bayinin
    | bildirimlerini almaya devam edemez.
    |
    | KAPSAM KULLANICIDIR, BAYİ DEĞİL: patronun girişi kuryenin telefonunu
    | düşürmez (ayrı hesaplar). Aynı hesabı iki telefonda paylaşan bir bayi
    | bundan sonra sırayla birbirini düşürür — istenen davranış budur.
    |
    | NEDEN MINOR VE NEDEN MAJOR DEĞİL: hiçbir uç nokta, alan ya da anlam
    | kaldırılmadı; `code` alanı EKLEMEDİR. Eski istemci (sürüm < 0.42) yeni
    | sunucuyla çalışmaya devam eder — düşürüldüğünde giriş ekranına
    | kendiliğinden dönmez, senkron bandında "Oturum doğrulanmadı" yazar ve
    | kullanıcı elle çıkış yapıp girer. Yani davranış eksik, kırık değil.
    |
    | 1.15.0 (2026-08-22): KURYE MÜŞTERİ GÖRÜNÜRLÜĞÜ YETKİSİ.
    |
    | `courier_can_see_all_customers` eklendi (migration 004018) ve mevcut üç
    | durumlu modele girdi: `tenant_settings` üzerinde NOT NULL DEFAULT false
    | (bayi varsayılanı), `users` üzerinde NULLABLE (null = devral). Yeni yetki
    | `TenantSetting::KURYE_IZINLERI`'nden türeyen HER yerde kendiliğinden akar:
    | profil uygulayıcısı, `team` bloğu, panel formu.
    |
    | SUNUCU HİÇBİR ŞEYİ SÜZMEZ ve bu bilinçli: uygulama offline-first çalışır,
    | senkron snapshot'ı bayinin bütün müşterilerini telefona indirmeye devam
    | eder. Kısıtlama EKRANDA uygulanır (`courier_can_see_all_orders` deseninin
    | aynısı). Sunucuda süzmek, kuryeye ATANDIĞI anda müşterisi henüz inmemiş
    | bir sipariş göstermek olurdu — kapıda adressiz teslim, kırmızı çizgi #3.
    |
    | NEDEN MINOR: alan EKLEMEDİR; hiçbir uç nokta, alan ya da anlam kalkmadı.
    | Eski istemci bilmediği anahtarı yok sayar ve bugünkü gibi çalışır.
    |
    | 1.16.0 (2026-08-22): İPTAL ONAY AKIŞI.
    |
    | İki yeni sipariş olayı: `cancel_requested` (kurye iptal İSTER) ve
    | `cancel_rejected` (yönetici reddeder). İkisi de `EventValidator::OPS`
    | sözlüğüne girdi ve `orderStatusEvent` dalından uygulanıyor.
    |
    | ⚠️ İKİSİ DE SİPARİŞİN DURUMUNU DEĞİŞTİRMEZ. `recomputeOrder` status'ü hâlâ
    | yalnız `cancelled`/`delivered`tan türetir; talep açıkken sipariş `open`
    | kalır ve teslim edilebilir. Bu, özelliğin tamamıdır: talep siparişi
    | kapatsaydı "Reddet" düğmesi geri alınamaz bir işi düzeltmeye çalışırdı.
    |
    | ONAYIN AYRI BİR OLAYI YOKTUR: onaylanan talep siparişi gerçekten iptal
    | eder, yani `cancelled` doğar. İkinci bir "approved" olayı, durumu türeten
    | iki ayrı kural demekti.
    |
    | PUSH: `PushOlayi::SiparisIptalTalebi` (alıcı: yöneticiler) ve
    | `SiparisIptalReddedildi` (alıcı: talebi AÇAN kurye, olay geçmişinden
    | türetilir). İKİSİ DE `siparis_iptal_onayi` kategorisini taşır — bayi için
    | tek bir anahtar; metni ayıran şey yükteki `olay` alanıdır.
    |
    | NEDEN MINOR: yeni op'lar EKLEMEDİR. Eski istemci onları hiç göndermez ve
    | `order_events` içinde tanımadığı bir satır görürse yok sayar (durum
    | türetmesi yalnız bildiği olaylara bakar).
    |
    | ── 1.17.0 (2026-08-25) — SAHA GİDERİ ───────────────────────────────────
    | `ledger_entries.entry_type` kümesine 'expense' eklendi: kasadan ÇIKAN
    | nakit. `payment_type` ZORUNLU ve yalnız 'nakit' (kasa değişmezi:
    | "payment_type taşıyan kayıt kasaya dokundu"); `customer_id` NULL olmalı
    | (dolu olsaydı bakiye yeniden hesabı o müşterinin borcunu şişirirdi);
    | tutar POZİTİF, iptalinde `reverses_entry_id` ile NEGATİF ve orijinalin
    | tam tersi. Çift iptal kısmi unique indeksle kapalı.
    |
    | NEDEN MINOR: yeni bir op AÇILMADI (yük yine `ledger`/`entry`) ve
    | genişleyen tek şey KABUL EDİLEN DEĞER kümesidir. Eski istemci 'expense'
    | hiç göndermez; sunucudan çekerken de defter satırlarını tipine bakmadan
    | aynaladığı için yeni satır onu KIRMAZ.
    |
    | ⚠️ ESKİ İSTEMCİDE BİLİNEN KOZMETİK SAPMA (ölçüldü, kabul edildi): 0.49.0
    | ÖNCESİ bir telefon, başka bir cihazdan yazılmış gideri indirir ve gün
    | özetinde "Müşterisiz kayıt" adıyla bir VERESİYE satırı gösterir (o
    | sürümün gruplayıcısı müşterisiz + pozitif satırı alacak sanıyor). Kasa
    | rakamı yine doğrudur; yanlış olan yalnız o satırın adıdır. MAJOR
    | sayılmadı: eski istemci çalışmaya devam eder, hiçbir kayıt kaybolmaz ve
    | düzeltmesi uygulamanın güncellenmesidir.
    |
    | ── 1.18.0 (2026-08-27) — PANELDEN ELLE ÜYE AÇMA ────────────────────────
    | Yönetim panelinin Üyeler ekranına "Yeni Üye" geldi: işletme adı, firma
    | kodu, yetkili, e-posta, telefon ve patron parolası ile bayi + patron tek
    | transaction'da açılır (`TenantAdminService::createTenant`, owner
    | bağlantısı). BRIEF md. 3'ün ilk maddesiydi ve panelde karşılığı olmayan
    | TEK yetenekti — servis ve konsol komutu vardı, ama satıştaki kişi
    | sunucuya SSH ile giremez.
    |
    | Servisin imzası genişledi: firma kodu, yetkili adı ve telefon artık
    | geçiliyor. Öncesinde elle açılan bayi addan TÜRETİLMİŞ bir kodla,
    | `contact_name`i NULL ve telefonu boş doğuyordu; panelin "Firma, yetkili
    | veya il ara" araması `contact_name` okuduğu için o bayi kendi
    | yetkilisiyle ARANAMIYORDU.
    |
    | NEDEN MINOR (VE NEDEN API HATTI): istemci sözleşmesinde tek bir alan bile
    | değişmedi — bu bir PANEL yeteneği. Ama sürüm ayrımı hat bazındadır ve
    | panel API uygulamasının içinde yaşar; site tarafındaki hukuk paketi de
    | (1.12.0) aynı hattan numara almıştı. Mobil sürüm bu yüzden SABİT kalır.
    |
    | ── 1.20.0 (2026-08-31) — GİRİŞ ADI TÜRETİLİR VE GÖRÜNÜR ────────────────
    | Patronun mobil kullanıcı adı artık sabit 'patron' değil: kayıtta girilen
    | yetkili adından türetiliyor ("Hasan Aslan" → `hasan.aslan`), ad yetersizse
    | e-postanın yerel kısmından, o da olmazsa eski sabitten
    | (`App\Support\KullaniciAdiUretici`).
    |
    | ASIL ARIZA AD DEĞİL GÖRÜNÜRLÜKTÜ: bayi kendi giriş adını yalnız hoş
    | geldiniz postasında bir kez görüyordu ve o posta kayıt akışını DÜŞÜRMEDEN
    | başarısız olabiliyor (`BayiPostacisi::postala` istisnayı yutar). Postayı
    | almayan bayi için giriş adı öğrenilemez bir bilgiydi; cevabı yalnız destek
    | verebiliyordu. Üç yüzeye birden kondu: kayıt başarı ekranı, bayinin hesap
    | panelindeki Genel Bakış (en üstte, deneme/abone AYRIMI OLMADAN — bu bir
    | abonelik durumu değil kimliktir) ve yönetim panelinde üye detayının
    | "Firma Bilgileri" kartı (operatör kurulum bandı kapandıktan sonra da cevap
    | verebilmeli).
    |
    | ⚠️ GERİYE DÖNÜK DEĞİL: yaşayan bayilerin adı 'patron' olarak KALIR. Ad
    | mobil girişin kimliğidir; onu bir deploy'la değiştirmek sahadaki
    | telefonları kilitlemek olurdu.
    |
    | NEDEN MINOR: istemci sözleşmesinde tek bir alan değişmedi — `username`
    | zaten vardı ve giriş uç noktası her zaman serbest bir ad kabul ediyordu.
    | Değişen şey yeni açılan bayinin o alana yazılan DEĞERİdir. Mobil sürüm
    | SABİT kalır (uygulamada tek satır değişmedi).
    |
    | ── 1.21.0 (2026-09-01) — GENEL SİTE YENİDEN DÜZENLENDİ ────────────────────
    | Kullanıcının yedi maddelik geri bildirimi: üst menü ve başlık, tek plan
    | bölümünün yatay olması, Özellikler sayfasının baştan tasarlanması, verinin
    | Türkiye'de olmadığının kabulü, iade taahhüdünün kaldırılması, destek
    | sayfasının kanalsız kurulması, meta başlıkların sadeleştirilmesi.
    |
    | NEDEN MINOR VE NEDEN API HATTINDA: mobil istemci sözleşmesinde tek bir alan
    | değişmedi — mobil sürüm SABİT kalır (uygulamada tek satır değişmedi). Ama
    | bu vardiya KULLANICIYA GÖRÜNEN yüzeyleri değiştirdi ve o yüzeylerin bir
    | kısmı SÖZLEŞME METNİDİR: iptal/iade koşulları, aydınlatma metnindeki yurt
    | dışı aktarım tablosu, ön bilgilendirme formu. Bunlar sürümlenmeden giderse
    | "hangi bayi hangi metni onayladı" sorusu cevapsız kalır.
    |
    | ⚠️ Hukuk belgelerinin KENDİ sürüm anahtarları da ayrıca duruyor
    | (config/subscription.php · legal) — bu satır uygulamanın sürümüdür,
    | belgenin değil. İkisi karıştırılmaz.
    |
    | ── 1.22.0 (2026-09-01) — ÜRÜN YENİDEN KONUMLANDI ─────────────────────────
    | Sipario bir "su bayii uygulaması" değil, PAKET SERVİSİ YAPAN KÜÇÜK VE ORTA
    | İŞLETMELER için bir uygulamadır (kullanıcı kararı). Site metinlerinin
    | tamamı, ekran maketlerindeki temsili sepet ve hukuk belgelerindeki dil bu
    | tanıma göre yeniden yazıldı. Ayrıca: Özellikler ve Hakkımızda sayfaları
    | baştan tasarlandı, menü sırası ve başlık kalıbı değişti.
    |
    | NEDEN MINOR: mobil istemci sözleşmesinde alan değişmedi (mobil sürüm SABİT),
    | ama ürünün KİME satıldığı bir davranış değişikliğinden hafif değildir ve
    | hukuk metinlerindeki "alıcı" tanımı da bununla birlikte güncellendi.
    |
    | ── 1.25.0 (2026-09-26) — İLK SENKRON TOPLAMI + YENİ BAYİYE OTO-SIRALAMA HAKKI ──
    | MINOR: sayfalı snapshot'ın İLK sayfası `snapshot_total` taşır (istemcinin
    | ilerleme çubuğu). Yeni ve isteğe bağlı alan; eski istemci görmezden gelir.
    | Aynı turda düzeltme: yeni bayi `route_credits` = aylık kota ile açılır (0'da
    | kalıyordu); hiç kontör paketi almamış 0 haklı bayiler göçle onarıldı.
    |
    | ── 1.26.0 (2026-09-26) — OTO-SIRALAMA HAKKI HER AY YENİLENİR ─────────────
    | MINOR (davranış): ücretsiz hak her ayın 1'inde (İstanbul) aylık kotaya
    | yenilenir ve devretmez; satın alınan hak ayrı sayaçta korunur ve devreder;
    | harcamada önce ücretsiz hak düşer; deneme yenilenmez. Mobil sözleşmesi
    | değişmedi (`route_credits` yine kalan toplam).
    |
    | ── 1.27.0 (2026-09-26) — HARİTA KAROSU SUNUCUDAN ────────────────────────
    | MINOR: `GET /api/v1/harita/karo/{stil}/{z}/{x}/{dosya}` — CARTO anahtarı
    | (`CARTO_BASEMAPS_KEY`) yalnız sunucuda; karo 30 gün disk önbelleğinde,
    | filigran asla önbelleğe girmez. CARTO anahtarsız karo vermeyi kesmişti.
    |
    | ── 1.28.0 (2026-09-29) — YOL ÇİZGİSİ ───────────────────────────────────
    | MINOR: `POST /api/v1/rota/cizgi` — sıralı sipariş kimliklerinden gerçek yol
    | çizgisi (Google Routes, sıralama YAPMAZ). Kontör düşmez; 7 gün önbellek +
    | kiracı başına dakikalık sınır. Eski istemci etkilenmez (yeni uç).
    |
    | ── 1.31.2 (2026-11-17) — YEDEK YÜKLEME ONARIMI SONRASI KARANTİNA TETİĞİ ──
    | PATCH: kod davranışı değişmedi. Üretim veritabanı onarıldı (13.11 yedeğinin
    | iş tabloları yüklenmemişti); sürüm değişimi telefonların karantina anahtarını
    | (`<yapım>|<api_version>`) değiştirir ve reddedilmiş kayıtlar bir kez daha denenir.
    |
    | ══ YAYINLANMAMIŞ ══════════════════════════════════════════════════════════
    | SÜRÜM KURALI (2026-12-11): numara iş başına DEĞİL, yayın günü BİR KEZ artar.
    | Arada biten sözleşme değişikliği bu bölümün SONUNA başlıksız bir paragraf
    | olarak yazılır, `version` satırına dokunulmaz. Yayın günü bölüm tek bir
    | sürüm başlığına dönüşür (içinde MINOR varsa MINOR, yalnız düzeltme PATCH).
    |
    | GERİ ÇEKİLDİ (2026-12-11, kullanıcı kararı): canlı 1.31.2'de. Aşağıdaki
    | 1.31.3–1.36.0 numaraları eski kuralla dev'de verildi ve HİÇ yayınlanmadı;
    | `version` canlının numarasına döndü. Bir sonraki yayın 1.32.0 olur (içinde
    | MINOR değişiklikler var). Başlıklar tarihçe için olduğu gibi duruyor.
    |
    | ── (dev'de 1.31.3) (2026-12-01) — TEST SUNUCUSU ONARIMI SONRASI KARANTİNA TETİĞİ
    | PATCH: kod davranışı değişmedi. Test veritabanı aynı yedek hatasından
    | onarıldı; sürüm değişimi test telefonlarındaki 317 reddi bir kez daha dener.
    | Canlıya geçince orada da bir kez yeniden deneme olur, idempotent ve zararsız.
    |
    | ── (dev'de 1.32.0) (2026-12-01) — BAYİ DAMGASI ─────────────────────────────────────
    | MINOR: push olayı isteğe bağlı `tenant_id` taşır; oturumdaki bayiyle
    | uyuşmazsa olay uygulanmaz, `wrong_tenant` döner ve processed_events'e
    | yazılmaz. Pull ve push yanıtları `tenant_id` taşır. Damgasız olay bugünkü
    | yoldan geçer, eski istemci etkilenmez. Telefon başka bayiyle girişte önceki
    | bayinin kayıtlarını yeni bayiye yazıyordu (test sunucusunda ölçüldü).
    |
    | ── (dev'de 1.33.0) (2026-12-01) — KENDİNİ ONARAN SENKRON ───────────────────────────
    | MINOR: bağlı kaydı (müşteri/ürün/sipariş) eksik olay `reason=missing_parent`
    | ve `missing={type,id}` ile döner (status yine `rejected`, eski istemci bugünkü
    | gibi işler). Yeni salt-okur uçlar: GET /sync/denetim, GET /sync/denetim/kova,
    | POST /sync/denetim/satirlar. Telefon ile sunucu eksiklerini iki yönde tamamlar.
    |
    | ── (dev'de 1.34.0) (2026-12-01) — DENETİM: OLAY TİPLERİ ─────────────────────────────
    | MINOR: denetim özeti order, order_line, order_event (anahtar client_event_id),
    | ledger_entry, cash_handover, day_closing tiplerini de taşır (damga 0). Eski
    | istemci tanımadığı tipi yok sayar. İşlenmiş ama izi kaybolmuş olay artık
    | `duplicate` değil yeniden uygulanır (IslenmisIz); izi yerindeyse davranış aynı.
    |
    | ── (dev'de 1.35.0) (2026-12-01) — YENİDEN KURULAN KAYDIN NUMARASI ────────────────────
    | MINOR: sunucuda olmayan müşteri/sipariş yeniden kurulurken yükteki `code`,
    | sunucu o numarayı o kayda daha önce kendisi verdiyse (sync_changes kanıtı) ve
    | numara boştaysa geri verilir. Kanıtsız numara dayatılamaz (migration 801 kuralı
    | korunur), var olan satırın kodu değişmez. Ölçüm: sipariş 108 → 115 oluyordu.
    |
    | ── (dev'de 1.36.0) (2026-12-02) — SENKRON DÖNEMİ ────────────────────────────────────
    | MINOR: pull ve push yanıtı `sync_epoch` taşır (tenant_sync_state.epoch). Yedek
    | dönüşü/onarım sonrası `php artisan sipario:senkron-donemi-yenile --hepsi`
    | (ya da bayi kimliğiyle) koşulur, telefon o turda tam denetim yapar. Eski
    | istemci alanı yok sayar.
    |
    | GİDER KATEGORİSİ (2026-12-11, dilim 6) — MINOR: `ledger_entries.category`
    | (nullable, en çok 60 karakter, yalnız 'expense' satırında). Push yükündeki
    | `category` gider satırına yazılır, başka türde yok sayılır; pull/snapshot alanı
    | modelden taşır. Eski istemci göndermez (null), eski kayıtlar null kalır.
    |
    | ÜRÜN KATEGORİSİ (2026-12-15, dilim 8) — MINOR: `products.category` (nullable,
    | en çok 20 karakter, küçük harf ve alt çizgi). Push yükündeki `category` ürüne
    | yazılır, biçimsiz değer null olur; anahtar hiç yoksa mevcut değer korunur
    | (eski istemci kategoriyi silemez). Pull/snapshot alanı modelden taşır.
    |
    | TEK KİŞİLİK İŞLETME + ÇALIŞMA GÜNLERİ (2026-12-15, dilim 8) — MINOR:
    | `tenant_settings.solo_business` (bool, varsayılan false) ve `working_days`
    | (Pazartesiden yedi haneli 0/1, nullable). Anahtar hiç yoksa mevcut değer
    | korunur; biçimsiz gün dizisi null, "false" metni false yazılır.
    |
    | DÜKKÂN KONUMU (2026-12-16) — MINOR: `tenant_settings.shop_lat` ve `shop_lng`
    | (double, nullable). İkisi birlikte geçerliyse yazılır; tek başına ya da aralık
    | dışı koordinat ikisini null yapar. Anahtar hiç yoksa mevcut değer korunur.
    |
    | GİDER ONAYI (2026-12-17) — MINOR: yeni `entry_type = 'expense_approval'`
    | (tutar 0, payment_type ve customer_id null, reverses_entry_id iptal edilmemiş
    | orijinal gider). Yalnız patron/operatör yazabilir, gider başına tek onay.
    | Yeni push olayları `gider_onay_talebi` (kuryenin gideri, yöneticilere),
    | `gider_onaylandi` ve `gider_reddedildi` (harcayan kuryeye), kategori
    | `gider_onayi`. Red mevcut gider iptalidir. Eski istemci onay yazmaz; indirdiği
    | onay satırı kasaya dokunmaz. Sunucu istemciden önce yayınlanır.
    |
    | ÜRÜN KATEGORİLERİ (2026-12-17) — MINOR: `tenant_settings.product_categories`
    | (json, nullable): `[{id, ad}]`, id `^[a-z_]{1,20}<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Application Name
    |--------------------------------------------------------------------------
    |
    | This value is the name of your application, which will be used when the
    | framework needs to place the application's name in a notification or
    | other UI elements where an application name needs to be displayed.
    |
    */

    'name' => env('APP_NAME', 'Laravel'),

    /*
    |--------------------------------------------------------------------------
    | API Sürümü — SemVer (kural: CLAUDE.md → "Sürümleme")
    |--------------------------------------------------------------------------
    |
    | SUNUCU SÖZLEŞMESİNİN sürümü. Mobil uygulamanın sürümünden BAĞIMSIZDIR
    | (`apps/mobile/pubspec.yaml`) ve ona eşitlenmez — ikisini aynı numaraya
    | bağlamak, ikisinden birinin numarasını anlamsız kılar.
    |
    | KODDA sabittir, `env()` ile DEĞİL: sürüm çalışan koda aittir, ortama değil.
    | Ortamdan okunsaydı canlı ile test farklı sürüm bildirebilir ve numara
    | "hangi kod koşuyor" sorusunu cevaplamaz hâle gelirdi.
    |
    | ARTIRMA (bu projede sürüm = istemci-sunucu sözleşmesi, kod büyüklüğü değil):
    |   MAJOR → eski istemci ÇALIŞAMAZ (alan kaldırıldı/anlamı değişti/zorunlu
    |           alan eklendi). Telefonlar offline-first çalışıp günlerce eski
    |           sürümde kalabildiği için bu bir OLAYDIR; eski istemcinin ne
    |           yapacağı önceden yazılı olarak kararlaştırılır.
    |   MINOR → geriye dönük uyumlu yeni alan/uç nokta.
    |   PATCH → sözleşmeyi değiştirmeyen düzeltme.
    |
    | 1.0.0 başlangıcı bilinçli: bu sözleşme 2026-08-07'den beri ÜRETİMDE ve
    | gerçek bayilere hizmet veriyor. Mobil tarafın 0.x'te olması mağaza
    | çıkışına bağlı ayrı bir eşiktir, API'yi ilgilendirmez.
    |
    | 1.1.0 (2026-08-10): her JSON yanıta `api_version` alanı + kimliksiz
    | `GET /v1/version` uç noktası. İkisi de EKLEME — eski istemci her ikisini
    | de görmezden gelir, yani MINOR. Artış deploy'a ERTELENMEDİ, bilinçli:
    | sürüm çalışan koda aittir (env'e değil), o yüzden alanı ekleyen commit
    | ile numarayı artıran commit AYNI olmak zorundadır. Ayrı bırakılsaydı
    | "1.0.0" iki farklı sözleşmeyi anlatırdı ve numaranın tek işi olan
    | "hangi kod koşuyor" sorusunu cevaplayamazdı.
    |
    | 1.4.0 (2026-08-13): `cash_handover` yükünde OPSİYONEL `reverses_handover_id`
    | (ara tahsilat iptali — ters satır, silme yok). Saf EKLEME: alanı hiç
    | göndermeyen eski istemci aynen çalışır, pull'da bilmediği anahtarı yok
    | sayar. Zorunlu alan eklenmedi, hiçbir alanın anlamı değişmedi → MINOR.
    | Mobil sürümüyle EŞİTLENMEZ: iki hat bağımsızdır (CLAUDE.md "Sürümleme").
    |
    | 1.7.0 (2026-08-14): PUSH BİLDİRİMİ. Sunucu, uygulanan senkron olaylarından
    | üçünde (sipariş kuryeye atandı · teslim edildi · kasa devredildi) ilgili
    | cihazlara FCM üzerinden VERİ dürtüsü gönderir. Sözleşme açısından saf
    | EKLEME ve bu yüzden MINOR: hiçbir uç nokta, alan ya da anlam değişmedi;
    | `POST /devices` zaten var olan `push_token` alanını artık gerçekten
    | kullanıyor. Push'u tanımayan eski istemci hiçbir şey kaybetmez — dürtü
    | yalnız bir HIZLANDIRICIDIR, veri mevcut senkronla akmaya devam eder.
    |
    | DAVRANIŞ DÜZELTMESİ (aynı sürümde): `POST /devices` ve giriş yolundaki
    | cihaz bloğu, `push_token` GÖNDERİLMEDİĞİNDE artık alana `null` YAZMIYOR.
    | Eskisi "verilmedi"yi "boşalt" sayıyordu; FCM jetonu girişten sonra
    | asenkron geldiği için bu, her açılışta jetonu silerdi.
    |
    */

    /*
    | 1.8.0 (2026-08-14): İKİ YENİ PUSH OLAYI — `siparis_iptal` (sipariş iptal
    | edildi ya da kuryeden geri alındı → o ana kadar ATANMIŞ kuryeye) ve
    | `yeni_cihaz` (hesap yeni bir telefonda açıldı → yöneticilere). Saf EKLEME,
    | yani MINOR: uç nokta, alan ya da anlam değişmedi; olayları tanımayan eski
    | istemci dürtüyü yok sayar ve veri mevcut senkronla akmaya devam eder.
    */

    /*
    | 1.11.0 (2026-08-18): KAPANIŞI GERİ ALMA + YÖNETİCİ ONAYI. İki ekleme:
    |
    | (1) `day_closings.reverses_closing_id` — kapatılmış bir gün/kurye hesabı
    | artık geri alınabiliyor. Kayıt SİLİNMEZ: geri alma, tabloya yazılan TERS
    | BİR SATIRdır (`cash_handovers.reverses_handover_id` deseninin aynısı) ve
    | orijinal kapanış kanıt olarak yerinde kalır.
    |
    | (2) `POST /auth/parola-dogrula` — oturumdaki kullanıcının parolasını
    | doğrular ("bu ekrana dokunan gerçekten sen misin?"). Kullanıcı adı
    | GÖVDEDEN ALINMAZ; doğrulanan her zaman token'ın sahibidir.
    |
    | MINOR: uç nokta eklendi, alan eklendi, hiçbir mevcut anlam değişmedi.
    |
    | ⚠️ ESKİ İSTEMCİ İÇİN BİLİNÇLİ BEDEL: 0.28.0 ve öncesi bir telefon, geri
    | alma satırını "ikinci bir kapanış" olarak indirir ve o günü hâlâ KAPALI
    | görür — yani yeni yeteneği kullanamaz. Yanlış PARA göstermez (arşiv
    | satırları olduğu gibi durur). Alternatif (yeni bir entity_type) olayın
    | eski istemcide tamamen KAYBOLMASI demekti; görünür ama etkisiz olmak,
    | hiç olmamaktan iyidir.
    |
    | 1.10.0 (2026-08-17): LWW SANİYE-ALTI AYRIMI. Çakışma çözümü ("son yazan
    | kazanır") aynı saniyeye düşen iki yazımı ayıramıyor, karar `device_id`
    | karşılaştırmasına iniyordu — yani kazanan daha YENİ olan değil, kimliği
    | BÜYÜK olandı ve çevrimdışı bir cihazın eski yazımı yeniyi ezebiliyordu.
    |
    | İKİ KIRPICI VARDI, ikisi de kapatıldı: (1) karar veren 19 kolon
    | `timestamptz(0)` idi → `timestamptz(6)`; (2) Eloquent'in damga biçimi
    | `Y-m-d H:i:s` (mikrosaniyesiz) olduğu için model, gelen `.900000`ı
    | KAYDEDERKEN kendisi kırpıyordu → `MikrosaniyeliDamga` trait'i (14 model).
    | Yalnız birincisi düzeltilseydi hiçbir şey değişmezdi.
    |
    | MINOR ve ESKİ İSTEMCİ KIRILMAZ: uygulama damgayı en başından mikrosaniyeli
    | GÖNDERİYORDU; değişen tek şey sunucunun artık o hassasiyeti KAYBETMEMESİ.
    | Uç nokta, alan ve anlam aynı; yalnız var olan bir alanın değer aralığı
    | genişledi. Değer DEĞİŞMEDİĞİ için `sync_changes`e delta da düşmez.
    |
    | 1.9.0 (2026-08-15): GÜNLÜK YEDEK BİLDİRİMİ. `backup` sidecar'ının ürettiği
    | dosyalar bugüne kadar yalnız kendi volume'ünde duruyordu ve hiçbir yerden
    | görünmüyordu; artık `app`/`scheduler` onları SALT-OKUNUR görüyor, panelde
    | superadmin'e açık bir indirme route'u (`panel.yedek.indir`) ve her sabah
    | 08:00'de bağlantıyı postalayan bir zamanlanmış görev var.
    |
    | MINOR ve MOBİLE TAMAMEN NÖTR: hiçbir API uç noktası, alanı ya da anlamı
    | değişmedi — eklenen yüzey panel (web) tarafındadır. Sürümün artmasının
    | sebebi sunucu davranışının GENİŞLEMESİdir; telefonlar bu sürümü hiç fark
    | etmeden çalışmaya devam eder.
    |
    | 1.12.0 (2026-08-19): SİTE METİNLERİ, HUKUK PAKETİ, ÖLÇÜM VE SEO.
    |
    | Üç iş kolu birden web yüzeyinde bitti:
    |  · Hukuk metinleri BAŞTAN YAZILDI ve 5'ten 10 belgeye çıktı (kullanım
    |    koşulları, gizlilik politikası, açık rıza, veri işleyen eki, KVKK
    |    başvuru formu eklendi). `subscription.legal_docs` haritası büyüdü,
    |    `subscription.legal` sürümleri 2026-07-15'ten 2026-08-19'a çekildi ve
    |    yeni bir `terms_version` hattı açıldı.
    |  · Google Analytics 4 + Consent Mode v2 eklendi; çerez rıza bandı ve
    |    `config/analitik.php` yeni. Site CSP'si ölçüm kaynaklarına açıldı,
    |    `Referrer-Policy` yüzeye göre ayrıştı.
    |  · `sitemap.xml`, `llms.txt`, genişletilmiş `robots.txt`, OG/Twitter meta
    |    ve JSON-LD yapısal verisi eklendi.
    |
    | NEDEN MINOR VE NEDEN MOBİL ETKİLENMEZ: hiçbir API uç noktası, alanı ya da
    | anlamı değişmedi — değişen her şey tarayıcı yüzeyindedir. Telefonlar bu
    | sürümü fark etmeden çalışmaya devam eder.
    |
    | ⚠️ TEK GERÇEK SÖZLEŞME DEĞİŞİKLİĞİ, KABUL SÜRÜMLERİNİN İLERLEMESİDİR:
    | `subscription_payments.consent_version` artık "…:2026-08-19" yazacak.
    | Eski kayıtlar 2026-07-15 ile duruyor ve DURMALIDIR — o bayiler o günkü
    | metni kabul etti. Sürümleri geriye dönük eşitlemek, kabul kaydını bir
    | delil olmaktan çıkarırdı.
    |
    | 1.13.0 (2026-08-20): TESLİMİ KİM YAPTI + TEZGÂH HESABI.
    |
    | İki iş kolu, ikisi de GERİYE DÖNÜK UYUMLU:
    |  · `orders.delivered_by_user_id` eklendi (migration 004016). `delivered`
    |    order olayının payload'ı artık OPSİYONEL bir `delivered_by_user_id`
    |    taşıyabiliyor; sunucu onu `assigned_user_id` ile AYNI desende doğrular
    |    (RLS-kapsamlı `User::exists`) ve önbelleği en son olaydan türetir.
    |    Anahtarı GÖNDERMEYEN eski istemciler aynen çalışır — alan null kalır ve
    |    okuma katmanı atamaya düşer.
    |  · Bayi kendi web panelinden TEZGÂH hesabı açabiliyor
    |    (`Provisioning::createStaff`). Kota artık patron dışındaki her aktif
    |    hesabı sayar: tezgâh bedava kalsaydı "3 kurye hesabı" sözü karşılıksız
    |    kalırdı — tezgâh da atama hedefi olabiliyor, yani teslimat yapabiliyor.
    |
    | NEDEN MINOR: yeni alan OPSİYONELDİR ve hiçbir mevcut alanın anlamı
    | değişmedi. Sahadaki eski telefon yeni sunucuyla çalışmaya devam eder;
    | tek farkı, yaptığı teslimatın "kim yaptı" bilgisini taşımamasıdır.
    |
    | ⚠️ SESSİZ DAVRANIŞ DEĞİŞİKLİĞİ (kayda geçsin): `KuryeKotasi` sayımı
    | genişledi. Üretimde `operator` rollü hesap AÇAN bir yol yoktu (ölçüldü),
    | yani bugün kimsenin kotası daralmıyor; ama kural bundan sonra geçerlidir.
    |
    | 1.14.0 (2026-08-22): TEK HESAP = TEK CİHAZ.
    |
    | Bir kullanıcı yeni bir telefonda giriş yaptığında o hesabın DİĞER bütün
    | token'ları düşürülür; eski telefon bir sonraki isteğinde 401 alır ve
    | gövdede `code: "oturum_baska_cihazda"` görür. Düşen token'ın cihazındaki
    | push jetonu da boşaltılır — oturumu kapanan telefon o bayinin
    | bildirimlerini almaya devam edemez.
    |
    | KAPSAM KULLANICIDIR, BAYİ DEĞİL: patronun girişi kuryenin telefonunu
    | düşürmez (ayrı hesaplar). Aynı hesabı iki telefonda paylaşan bir bayi
    | bundan sonra sırayla birbirini düşürür — istenen davranış budur.
    |
    | NEDEN MINOR VE NEDEN MAJOR DEĞİL: hiçbir uç nokta, alan ya da anlam
    | kaldırılmadı; `code` alanı EKLEMEDİR. Eski istemci (sürüm < 0.42) yeni
    | sunucuyla çalışmaya devam eder — düşürüldüğünde giriş ekranına
    | kendiliğinden dönmez, senkron bandında "Oturum doğrulanmadı" yazar ve
    | kullanıcı elle çıkış yapıp girer. Yani davranış eksik, kırık değil.
    |
    | 1.15.0 (2026-08-22): KURYE MÜŞTERİ GÖRÜNÜRLÜĞÜ YETKİSİ.
    |
    | `courier_can_see_all_customers` eklendi (migration 004018) ve mevcut üç
    | durumlu modele girdi: `tenant_settings` üzerinde NOT NULL DEFAULT false
    | (bayi varsayılanı), `users` üzerinde NULLABLE (null = devral). Yeni yetki
    | `TenantSetting::KURYE_IZINLERI`'nden türeyen HER yerde kendiliğinden akar:
    | profil uygulayıcısı, `team` bloğu, panel formu.
    |
    | SUNUCU HİÇBİR ŞEYİ SÜZMEZ ve bu bilinçli: uygulama offline-first çalışır,
    | senkron snapshot'ı bayinin bütün müşterilerini telefona indirmeye devam
    | eder. Kısıtlama EKRANDA uygulanır (`courier_can_see_all_orders` deseninin
    | aynısı). Sunucuda süzmek, kuryeye ATANDIĞI anda müşterisi henüz inmemiş
    | bir sipariş göstermek olurdu — kapıda adressiz teslim, kırmızı çizgi #3.
    |
    | NEDEN MINOR: alan EKLEMEDİR; hiçbir uç nokta, alan ya da anlam kalkmadı.
    | Eski istemci bilmediği anahtarı yok sayar ve bugünkü gibi çalışır.
    |
    | 1.16.0 (2026-08-22): İPTAL ONAY AKIŞI.
    |
    | İki yeni sipariş olayı: `cancel_requested` (kurye iptal İSTER) ve
    | `cancel_rejected` (yönetici reddeder). İkisi de `EventValidator::OPS`
    | sözlüğüne girdi ve `orderStatusEvent` dalından uygulanıyor.
    |
    | ⚠️ İKİSİ DE SİPARİŞİN DURUMUNU DEĞİŞTİRMEZ. `recomputeOrder` status'ü hâlâ
    | yalnız `cancelled`/`delivered`tan türetir; talep açıkken sipariş `open`
    | kalır ve teslim edilebilir. Bu, özelliğin tamamıdır: talep siparişi
    | kapatsaydı "Reddet" düğmesi geri alınamaz bir işi düzeltmeye çalışırdı.
    |
    | ONAYIN AYRI BİR OLAYI YOKTUR: onaylanan talep siparişi gerçekten iptal
    | eder, yani `cancelled` doğar. İkinci bir "approved" olayı, durumu türeten
    | iki ayrı kural demekti.
    |
    | PUSH: `PushOlayi::SiparisIptalTalebi` (alıcı: yöneticiler) ve
    | `SiparisIptalReddedildi` (alıcı: talebi AÇAN kurye, olay geçmişinden
    | türetilir). İKİSİ DE `siparis_iptal_onayi` kategorisini taşır — bayi için
    | tek bir anahtar; metni ayıran şey yükteki `olay` alanıdır.
    |
    | NEDEN MINOR: yeni op'lar EKLEMEDİR. Eski istemci onları hiç göndermez ve
    | `order_events` içinde tanımadığı bir satır görürse yok sayar (durum
    | türetmesi yalnız bildiği olaylara bakar).
    |
    | ── 1.17.0 (2026-08-25) — SAHA GİDERİ ───────────────────────────────────
    | `ledger_entries.entry_type` kümesine 'expense' eklendi: kasadan ÇIKAN
    | nakit. `payment_type` ZORUNLU ve yalnız 'nakit' (kasa değişmezi:
    | "payment_type taşıyan kayıt kasaya dokundu"); `customer_id` NULL olmalı
    | (dolu olsaydı bakiye yeniden hesabı o müşterinin borcunu şişirirdi);
    | tutar POZİTİF, iptalinde `reverses_entry_id` ile NEGATİF ve orijinalin
    | tam tersi. Çift iptal kısmi unique indeksle kapalı.
    |
    | NEDEN MINOR: yeni bir op AÇILMADI (yük yine `ledger`/`entry`) ve
    | genişleyen tek şey KABUL EDİLEN DEĞER kümesidir. Eski istemci 'expense'
    | hiç göndermez; sunucudan çekerken de defter satırlarını tipine bakmadan
    | aynaladığı için yeni satır onu KIRMAZ.
    |
    | ⚠️ ESKİ İSTEMCİDE BİLİNEN KOZMETİK SAPMA (ölçüldü, kabul edildi): 0.49.0
    | ÖNCESİ bir telefon, başka bir cihazdan yazılmış gideri indirir ve gün
    | özetinde "Müşterisiz kayıt" adıyla bir VERESİYE satırı gösterir (o
    | sürümün gruplayıcısı müşterisiz + pozitif satırı alacak sanıyor). Kasa
    | rakamı yine doğrudur; yanlış olan yalnız o satırın adıdır. MAJOR
    | sayılmadı: eski istemci çalışmaya devam eder, hiçbir kayıt kaybolmaz ve
    | düzeltmesi uygulamanın güncellenmesidir.
    |
    | ── 1.18.0 (2026-08-27) — PANELDEN ELLE ÜYE AÇMA ────────────────────────
    | Yönetim panelinin Üyeler ekranına "Yeni Üye" geldi: işletme adı, firma
    | kodu, yetkili, e-posta, telefon ve patron parolası ile bayi + patron tek
    | transaction'da açılır (`TenantAdminService::createTenant`, owner
    | bağlantısı). BRIEF md. 3'ün ilk maddesiydi ve panelde karşılığı olmayan
    | TEK yetenekti — servis ve konsol komutu vardı, ama satıştaki kişi
    | sunucuya SSH ile giremez.
    |
    | Servisin imzası genişledi: firma kodu, yetkili adı ve telefon artık
    | geçiliyor. Öncesinde elle açılan bayi addan TÜRETİLMİŞ bir kodla,
    | `contact_name`i NULL ve telefonu boş doğuyordu; panelin "Firma, yetkili
    | veya il ara" araması `contact_name` okuduğu için o bayi kendi
    | yetkilisiyle ARANAMIYORDU.
    |
    | NEDEN MINOR (VE NEDEN API HATTI): istemci sözleşmesinde tek bir alan bile
    | değişmedi — bu bir PANEL yeteneği. Ama sürüm ayrımı hat bazındadır ve
    | panel API uygulamasının içinde yaşar; site tarafındaki hukuk paketi de
    | (1.12.0) aynı hattan numara almıştı. Mobil sürüm bu yüzden SABİT kalır.
    |
    | ── 1.20.0 (2026-08-31) — GİRİŞ ADI TÜRETİLİR VE GÖRÜNÜR ────────────────
    | Patronun mobil kullanıcı adı artık sabit 'patron' değil: kayıtta girilen
    | yetkili adından türetiliyor ("Hasan Aslan" → `hasan.aslan`), ad yetersizse
    | e-postanın yerel kısmından, o da olmazsa eski sabitten
    | (`App\Support\KullaniciAdiUretici`).
    |
    | ASIL ARIZA AD DEĞİL GÖRÜNÜRLÜKTÜ: bayi kendi giriş adını yalnız hoş
    | geldiniz postasında bir kez görüyordu ve o posta kayıt akışını DÜŞÜRMEDEN
    | başarısız olabiliyor (`BayiPostacisi::postala` istisnayı yutar). Postayı
    | almayan bayi için giriş adı öğrenilemez bir bilgiydi; cevabı yalnız destek
    | verebiliyordu. Üç yüzeye birden kondu: kayıt başarı ekranı, bayinin hesap
    | panelindeki Genel Bakış (en üstte, deneme/abone AYRIMI OLMADAN — bu bir
    | abonelik durumu değil kimliktir) ve yönetim panelinde üye detayının
    | "Firma Bilgileri" kartı (operatör kurulum bandı kapandıktan sonra da cevap
    | verebilmeli).
    |
    | ⚠️ GERİYE DÖNÜK DEĞİL: yaşayan bayilerin adı 'patron' olarak KALIR. Ad
    | mobil girişin kimliğidir; onu bir deploy'la değiştirmek sahadaki
    | telefonları kilitlemek olurdu.
    |
    | NEDEN MINOR: istemci sözleşmesinde tek bir alan değişmedi — `username`
    | zaten vardı ve giriş uç noktası her zaman serbest bir ad kabul ediyordu.
    | Değişen şey yeni açılan bayinin o alana yazılan DEĞERİdir. Mobil sürüm
    | SABİT kalır (uygulamada tek satır değişmedi).
    |
    | ── 1.21.0 (2026-09-01) — GENEL SİTE YENİDEN DÜZENLENDİ ────────────────────
    | Kullanıcının yedi maddelik geri bildirimi: üst menü ve başlık, tek plan
    | bölümünün yatay olması, Özellikler sayfasının baştan tasarlanması, verinin
    | Türkiye'de olmadığının kabulü, iade taahhüdünün kaldırılması, destek
    | sayfasının kanalsız kurulması, meta başlıkların sadeleştirilmesi.
    |
    | NEDEN MINOR VE NEDEN API HATTINDA: mobil istemci sözleşmesinde tek bir alan
    | değişmedi — mobil sürüm SABİT kalır (uygulamada tek satır değişmedi). Ama
    | bu vardiya KULLANICIYA GÖRÜNEN yüzeyleri değiştirdi ve o yüzeylerin bir
    | kısmı SÖZLEŞME METNİDİR: iptal/iade koşulları, aydınlatma metnindeki yurt
    | dışı aktarım tablosu, ön bilgilendirme formu. Bunlar sürümlenmeden giderse
    | "hangi bayi hangi metni onayladı" sorusu cevapsız kalır.
    |
    | ⚠️ Hukuk belgelerinin KENDİ sürüm anahtarları da ayrıca duruyor
    | (config/subscription.php · legal) — bu satır uygulamanın sürümüdür,
    | belgenin değil. İkisi karıştırılmaz.
    |
    | ── 1.22.0 (2026-09-01) — ÜRÜN YENİDEN KONUMLANDI ─────────────────────────
    | Sipario bir "su bayii uygulaması" değil, PAKET SERVİSİ YAPAN KÜÇÜK VE ORTA
    | İŞLETMELER için bir uygulamadır (kullanıcı kararı). Site metinlerinin
    | tamamı, ekran maketlerindeki temsili sepet ve hukuk belgelerindeki dil bu
    | tanıma göre yeniden yazıldı. Ayrıca: Özellikler ve Hakkımızda sayfaları
    | baştan tasarlandı, menü sırası ve başlık kalıbı değişti.
    |
    | NEDEN MINOR: mobil istemci sözleşmesinde alan değişmedi (mobil sürüm SABİT),
    | ama ürünün KİME satıldığı bir davranış değişikliğinden hafif değildir ve
    | hukuk metinlerindeki "alıcı" tanımı da bununla birlikte güncellendi.
    |
    | ── 1.25.0 (2026-09-26) — İLK SENKRON TOPLAMI + YENİ BAYİYE OTO-SIRALAMA HAKKI ──
    | MINOR: sayfalı snapshot'ın İLK sayfası `snapshot_total` taşır (istemcinin
    | ilerleme çubuğu). Yeni ve isteğe bağlı alan; eski istemci görmezden gelir.
    | Aynı turda düzeltme: yeni bayi `route_credits` = aylık kota ile açılır (0'da
    | kalıyordu); hiç kontör paketi almamış 0 haklı bayiler göçle onarıldı.
    |
    | ── 1.26.0 (2026-09-26) — OTO-SIRALAMA HAKKI HER AY YENİLENİR ─────────────
    | MINOR (davranış): ücretsiz hak her ayın 1'inde (İstanbul) aylık kotaya
    | yenilenir ve devretmez; satın alınan hak ayrı sayaçta korunur ve devreder;
    | harcamada önce ücretsiz hak düşer; deneme yenilenmez. Mobil sözleşmesi
    | değişmedi (`route_credits` yine kalan toplam).
    |
    | ── 1.27.0 (2026-09-26) — HARİTA KAROSU SUNUCUDAN ────────────────────────
    | MINOR: `GET /api/v1/harita/karo/{stil}/{z}/{x}/{dosya}` — CARTO anahtarı
    | (`CARTO_BASEMAPS_KEY`) yalnız sunucuda; karo 30 gün disk önbelleğinde,
    | filigran asla önbelleğe girmez. CARTO anahtarsız karo vermeyi kesmişti.
    |
    | ── 1.28.0 (2026-09-29) — YOL ÇİZGİSİ ───────────────────────────────────
    | MINOR: `POST /api/v1/rota/cizgi` — sıralı sipariş kimliklerinden gerçek yol
    | çizgisi (Google Routes, sıralama YAPMAZ). Kontör düşmez; 7 gün önbellek +
    | kiracı başına dakikalık sınır. Eski istemci etkilenmez (yeni uç).
    |
    | ── 1.31.2 (2026-11-17) — YEDEK YÜKLEME ONARIMI SONRASI KARANTİNA TETİĞİ ──
    | PATCH: kod davranışı değişmedi. Üretim veritabanı onarıldı (13.11 yedeğinin
    | iş tabloları yüklenmemişti); sürüm değişimi telefonların karantina anahtarını
    | (`<yapım>|<api_version>`) değiştirir ve reddedilmiş kayıtlar bir kez daha denenir.
    |
    | ══ YAYINLANMAMIŞ ══════════════════════════════════════════════════════════
    | SÜRÜM KURALI (2026-12-11): numara iş başına DEĞİL, yayın günü BİR KEZ artar.
    | Arada biten sözleşme değişikliği bu bölümün SONUNA başlıksız bir paragraf
    | olarak yazılır, `version` satırına dokunulmaz. Yayın günü bölüm tek bir
    | sürüm başlığına dönüşür (içinde MINOR varsa MINOR, yalnız düzeltme PATCH).
    |
    | GERİ ÇEKİLDİ (2026-12-11, kullanıcı kararı): canlı 1.31.2'de. Aşağıdaki
    | 1.31.3–1.36.0 numaraları eski kuralla dev'de verildi ve HİÇ yayınlanmadı;
    | `version` canlının numarasına döndü. Bir sonraki yayın 1.32.0 olur (içinde
    | MINOR değişiklikler var). Başlıklar tarihçe için olduğu gibi duruyor.
    |
    | ── (dev'de 1.31.3) (2026-12-01) — TEST SUNUCUSU ONARIMI SONRASI KARANTİNA TETİĞİ
    | PATCH: kod davranışı değişmedi. Test veritabanı aynı yedek hatasından
    | onarıldı; sürüm değişimi test telefonlarındaki 317 reddi bir kez daha dener.
    | Canlıya geçince orada da bir kez yeniden deneme olur, idempotent ve zararsız.
    |
    | ── (dev'de 1.32.0) (2026-12-01) — BAYİ DAMGASI ─────────────────────────────────────
    | MINOR: push olayı isteğe bağlı `tenant_id` taşır; oturumdaki bayiyle
    | uyuşmazsa olay uygulanmaz, `wrong_tenant` döner ve processed_events'e
    | yazılmaz. Pull ve push yanıtları `tenant_id` taşır. Damgasız olay bugünkü
    | yoldan geçer, eski istemci etkilenmez. Telefon başka bayiyle girişte önceki
    | bayinin kayıtlarını yeni bayiye yazıyordu (test sunucusunda ölçüldü).
    |
    | ── (dev'de 1.33.0) (2026-12-01) — KENDİNİ ONARAN SENKRON ───────────────────────────
    | MINOR: bağlı kaydı (müşteri/ürün/sipariş) eksik olay `reason=missing_parent`
    | ve `missing={type,id}` ile döner (status yine `rejected`, eski istemci bugünkü
    | gibi işler). Yeni salt-okur uçlar: GET /sync/denetim, GET /sync/denetim/kova,
    | POST /sync/denetim/satirlar. Telefon ile sunucu eksiklerini iki yönde tamamlar.
    |
    | ── (dev'de 1.34.0) (2026-12-01) — DENETİM: OLAY TİPLERİ ─────────────────────────────
    | MINOR: denetim özeti order, order_line, order_event (anahtar client_event_id),
    | ledger_entry, cash_handover, day_closing tiplerini de taşır (damga 0). Eski
    | istemci tanımadığı tipi yok sayar. İşlenmiş ama izi kaybolmuş olay artık
    | `duplicate` değil yeniden uygulanır (IslenmisIz); izi yerindeyse davranış aynı.
    |
    | ── (dev'de 1.35.0) (2026-12-01) — YENİDEN KURULAN KAYDIN NUMARASI ────────────────────
    | MINOR: sunucuda olmayan müşteri/sipariş yeniden kurulurken yükteki `code`,
    | sunucu o numarayı o kayda daha önce kendisi verdiyse (sync_changes kanıtı) ve
    | numara boştaysa geri verilir. Kanıtsız numara dayatılamaz (migration 801 kuralı
    | korunur), var olan satırın kodu değişmez. Ölçüm: sipariş 108 → 115 oluyordu.
    |
    | ── (dev'de 1.36.0) (2026-12-02) — SENKRON DÖNEMİ ────────────────────────────────────
    | MINOR: pull ve push yanıtı `sync_epoch` taşır (tenant_sync_state.epoch). Yedek
    | dönüşü/onarım sonrası `php artisan sipario:senkron-donemi-yenile --hepsi`
    | (ya da bayi kimliğiyle) koşulur, telefon o turda tam denetim yapar. Eski
    | istemci alanı yok sayar.
    |
    | GİDER KATEGORİSİ (2026-12-11, dilim 6) — MINOR: `ledger_entries.category`
    | (nullable, en çok 60 karakter, yalnız 'expense' satırında). Push yükündeki
    | `category` gider satırına yazılır, başka türde yok sayılır; pull/snapshot alanı
    | modelden taşır. Eski istemci göndermez (null), eski kayıtlar null kalır.
    |
    | ÜRÜN KATEGORİSİ (2026-12-15, dilim 8) — MINOR: `products.category` (nullable,
    | en çok 20 karakter, küçük harf ve alt çizgi). Push yükündeki `category` ürüne
    | yazılır, biçimsiz değer null olur; anahtar hiç yoksa mevcut değer korunur
    | (eski istemci kategoriyi silemez). Pull/snapshot alanı modelden taşır.
    |
    | TEK KİŞİLİK İŞLETME + ÇALIŞMA GÜNLERİ (2026-12-15, dilim 8) — MINOR:
    | `tenant_settings.solo_business` (bool, varsayılan false) ve `working_days`
    | (Pazartesiden yedi haneli 0/1, nullable). Anahtar hiç yoksa mevcut değer
    | korunur; biçimsiz gün dizisi null, "false" metni false yazılır.
    |
    | DÜKKÂN KONUMU (2026-12-16) — MINOR: `tenant_settings.shop_lat` ve `shop_lng`
    | (double, nullable). İkisi birlikte geçerliyse yazılır; tek başına ya da aralık
    | dışı koordinat ikisini null yapar. Anahtar hiç yoksa mevcut değer korunur.
    |
    | GİDER ONAYI (2026-12-17) — MINOR: yeni `entry_type = 'expense_approval'`
    | (tutar 0, payment_type ve customer_id null, reverses_entry_id iptal edilmemiş
    | orijinal gider). Yalnız patron/operatör yazabilir, gider başına tek onay.
    | Yeni push olayları `gider_onay_talebi` (kuryenin gideri, yöneticilere),
    | `gider_onaylandi` ve `gider_reddedildi` (harcayan kuryeye), kategori
    | `gider_onayi`. Red mevcut gider iptalidir. Eski istemci onay yazmaz; indirdiği
 (ürünün `category` alanı), ad en
    | çok 30 karakter, en çok 40 kategori, aynı id teklenir. null = istemcide yerleşik altı
    | kategori. Anahtar hiç yoksa mevcut değer korunur.
    |
    | ── (bundan sonraki yayınlanmamış değişiklikler buraya) ──────────────────
    */

    'version' => '1.31.2',

    /*
    |--------------------------------------------------------------------------
    | Application Environment
    |--------------------------------------------------------------------------
    |
    | This value determines the "environment" your application is currently
    | running in. This may determine how you prefer to configure various
    | services the application utilizes. Set this in your ".env" file.
    |
    */

    'env' => env('APP_ENV', 'production'),

    /*
    |--------------------------------------------------------------------------
    | Application Debug Mode
    |--------------------------------------------------------------------------
    |
    | When your application is in debug mode, detailed error messages with
    | stack traces will be shown on every error that occurs within your
    | application. If disabled, a simple generic error page is shown.
    |
    */

    'debug' => (bool) env('APP_DEBUG', false),

    /*
    |--------------------------------------------------------------------------
    | Application URL
    |--------------------------------------------------------------------------
    |
    | This URL is used by the console to properly generate URLs when using
    | the Artisan command line tool. You should set this to the root of
    | the application so that it's available within Artisan commands.
    |
    */

    'url' => env('APP_URL', 'http://localhost'),

    /*
    |--------------------------------------------------------------------------
    | Application Timezone
    |--------------------------------------------------------------------------
    |
    | Here you may specify the default timezone for your application, which
    | will be used by the PHP date and date-time functions. The timezone
    | is set to "UTC" by default as it is suitable for most use cases.
    |
    */

    'timezone' => 'UTC',

    /*
    |--------------------------------------------------------------------------
    | Application Locale Configuration
    |--------------------------------------------------------------------------
    |
    | The application locale determines the default locale that will be used
    | by Laravel's translation / localization methods. This option can be
    | set to any locale for which you plan to have translation strings.
    |
    */

    'locale' => env('APP_LOCALE', 'en'),

    'fallback_locale' => env('APP_FALLBACK_LOCALE', 'en'),

    'faker_locale' => env('APP_FAKER_LOCALE', 'en_US'),

    /*
    |--------------------------------------------------------------------------
    | Encryption Key
    |--------------------------------------------------------------------------
    |
    | This key is utilized by Laravel's encryption services and should be set
    | to a random, 32 character string to ensure that all encrypted values
    | are secure. You should do this prior to deploying the application.
    |
    */

    'cipher' => 'AES-256-CBC',

    'key' => env('APP_KEY'),

    'previous_keys' => [
        ...array_filter(
            explode(',', (string) env('APP_PREVIOUS_KEYS', ''))
        ),
    ],

    /*
    |--------------------------------------------------------------------------
    | Maintenance Mode Driver
    |--------------------------------------------------------------------------
    |
    | These configuration options determine the driver used to determine and
    | manage Laravel's "maintenance mode" status. The "cache" driver will
    | allow maintenance mode to be controlled across multiple machines.
    |
    | Supported drivers: "file", "cache"
    |
    */

    'maintenance' => [
        'driver' => env('APP_MAINTENANCE_DRIVER', 'file'),
        'store' => env('APP_MAINTENANCE_STORE', 'database'),
    ],

];
