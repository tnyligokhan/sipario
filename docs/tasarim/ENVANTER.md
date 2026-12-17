# ENVANTER.md — Yeni arayüz geçişi: boşluk envanteri

> **Kaynak:** `docs/tasarim/sipario-v2.html` (onaylı prototip, 506.755 bayt, commit `54fe41e`). Envanter bu dosyanın
> kodundan çıkarıldı. Uygulama tarafı `apps/mobile/lib` (280 dosya), testler `apps/mobile/test` (168 dosya).
> Yollar `apps/mobile/lib/` altına göredir (`orders/…` = `lib/screens/orders/…`). Testler `apps/mobile/test/`.
>
> **Kural:** görünüm, metin ve akışta prototip kazanır; iş kuralı ve veri doğruluğunda kod kazanır.
> Çelişkilerin kararı **D** bölümünde, taşınmayanlar ve karar bekleyenler **E** bölümünde.
>
> **Durum değerleri:** `VAR – yeniden giydir` · `FARKLI – davranış değişir` · `YOK – yeni özellik`.
> Biten satırın ilk hücresinin başına `✅` konur. Dilim ilerlemesi aşağıdaki tabloda.
>
> **Kanca:** prototipte o yüzeyi açan adres. Hash yalnız açılışta okunur. Çekim için
> `node scripts/prototip-cek.mjs <dizin> ad=#kanca …` (430×900, çerçevesiz). "Senaryo" yazanlar yalnız
> prototipin sol panelinden açılır.

## İlerleme

| Dilim | Kapsam | Durum | Mobil sürüm | API sürümü |
|---|---|---|---|---|
| 0 | Tasarım sistemi (jetonlar, yazı tipi, ortak bileşenler) | ✅ 2026-12-03 | 1.22.0 | değişmedi |
| 1 | Kabuk ve çekmece | ✅ 2026-12-03 (açıklar aşağıda) | 1.23.0 | değişmedi |
| 2 | Bugün | ✅ 2026-12-03 (açıklar aşağıda) | 1.24.0 | değişmedi |
| 3 | Siparişler, sipariş detayı, teslim, atama, harita | ✅ 3a–3d bitti (2026-12-04): harita kapsül pinleri, kart rayı, üst düğmeler, oto sıralama penceresi | 1.31.0 | değişmedi |
| 4 | Yeni sipariş (Composer) | ✅ 2026-12-03: adım 1, katalog, tuş takımı, kontrol penceresi, kaydederken uyarı, yeni müşteri, tezgâh, Aynısını tekrar aç (kategori çipleri dilim 8'de) | 1.30.0 | değişmedi |
| 5 | Müşteriler | ✅ 2026-12-10: liste, müşteri kartı, menü, ara/WhatsApp/konum/özel fiyat/tahsilat pencereleri, yeni müşteri ve düzenleme formu, Borçlular, toplu hatırlatma (açıklar aşağıda) | 1.32.0 | değişmedi |
| 6 | Kasa ve gider | ✅ 2026-12-11: kasa kartı, kapatmadan önce, günün özeti, gün şeridi, geçmiş gün ve kurye devri, kaydırarak kapatma, ara tahsilat, gider penceresi + kategori, gider ayrıntısı, Giderler sayfası (açıklar aşağıda) | yayınlanmamış (1.18.0'a girer) | yayınlanmamış: `ledger_entries.category` (MINOR) |
| 7 | Raporlar | ✅ 2026-12-14: rapor merkezi, aralık çubuğu, satış/ürün/kurye/müşteri/tahsilat raporları, önceki dönemle karşılaştırma, PDF paylaşımı, çekmecede Raporlar grubu (açıklar aşağıda) | yayınlanmamış (1.18.0'a girer) | değişmedi |
| 8 | Yönetim ve uygulama sayfaları | ✅ 2026-12-15: ürün ızgarası ve kategoriler, tek aranabilir Ayarlar, kategorili bildirimler, işletme kimliği ve çalışma günleri, şablonlar, muaf, gider kategorileri, kuryeler ve kurye detayı, yetki şablonları, çağrı geçmişi, yardım, oturum penceresi, hesap (açıklar aşağıda) | yayınlanmamış (1.18.0'a girer) | yayınlanmamış: `products.category`, tek kişilik işletme, çalışma günleri (MINOR) |
| 9 | Kurye görünümü | ✅ 2026-12-16: iki sekmeli kurye kabuğu, Teslimatlar (Sıradaki, Sonra, bugün teslim ettiklerin), Sırayı düzenle, Önce bunu, Teslim edemedim, Kasam, alttan kurye menüsü (açıklar aşağıda) | yayınlanmamış (1.18.0'a girer) | değişmedi |
| 10 | Giriş, abonelik, uyarılar, çağrı ekranı | ✅ 2026-12-16: giriş ve parola kurtarma, rol alan izin sihirbazı, ilk indirme ekranı, salt okunur abonelik görünümü, tek satır uyarı kapsülleri ve uyarı penceresi, güncelleme kapsülünde Sonra, uygulama içi bildirim kartı, gruplu Bildirimler, akordeon Yenilikler, zengin çağrı kartı (açıklar aşağıda) | yayınlanmamış (1.18.0'a girer) | değişmedi |
| 11 | C tablosu (prototipte olmayan yüzeyler) | ✅ 2026-12-16: 30 satır denetlendi, eski tonlar 13 dosyada prototip tonlarına çevrildi, rehber balonu mürekkep kart (açıklar C tablosunun altında) | yayınlanmamış (1.18.0'a girer) | değişmedi |

---

## 0. Tasarım sistemi

### 0.1 Jetonlar: prototip ve uygulama

| Prototip | Değer | Uygulama bugün (`theme/tokens.dart`, açık tema) | Karar |
|---|---|---|---|
| stage | #E8E2D6 | `canvas` #DDDCE4 | `canvas` = #E8E2D6 |
| paper | #F6F3ED | `bg` #F4F3F7 | `bg` = #F6F3ED |
| card | #FFFFFF | `surface` #FFFFFF | aynı |
| ink | #181715 | `ink`/`hero` #17141F | #181715 (mor tent kalkar) |
| ink2 | #262421 (ink düğmesinin basılı hâli) | `hero2` #241F31; `ink2` #47434F ikincil metin | `hero2` = #262421; ikincil metin `sub` olur |
| sub | #767066 | `muted` #8B8794 | `sub` #767066 |
| faint | #A8A297 | yok | yeni `faint` |
| line | #282014, alfa .06 / .07 / .08 / .1 / .12 / .14 | `line` #E6E4EC, `line2` #D2CFDB opak | `line` alfa tabanlı jeton ailesi |
| butter | #F7D56E | yok | yeni marka vurgusu (`accent` yerine) |
| mint, sky | #ECE8E0 | yok | yeni `ton` (ikon kutuları) |
| lilac | #DED9CF | yok | yeni `ton2` |
| peach | #FADED8 | yok (`dangerSoft` #FCE9EA) | `dangerSoft` = #FADED8 |
| coral | #E25246 | `danger` #DF3F45 | `danger` = #E25246 |
| green | #1C8C58 | `ok` #1E9E6A | `ok` = #1C8C58 |
| — | — | `accent` #5A45F0, `accentSoft`, `warn`, `warnSoft` | `accent` kalkar (butter/ink'e eşlenir); `warn` yalnız C yüzeylerinde gerekirse butter tonuna eşlenir |
| perde | sheet ink/40, çekmece ink/35 + 2 px bulanık, FAB menüsü ink/45 + 3 px | `scrim` %45, bulanıklık yok | prototip |
| koyu tema | prototipte gösterilmiyor ama Ayarlar'da "Koyu tema" satırı var | `SipTokens.koyuTema` | korunur; yeni jetonların koyu eşlemesi türetilir (ink zemin, butter vurgu), golden'ı gözle denetlenir |

Köşe: 12, 14, 16, 18, 20, 22, 24, 26, hap; sheet üst 32; çekmece 36 (uygulama: 12/16/22/30, sheet 22, çekmece 26).
Gölge: `soft` = 0 1 2 / 4% + 0 12 32 -14 / 16% (rgb 60 40 10); `lift` = 0 2 4 / 5% + 0 22 48 -18 / 28%; sheet = 0 -20 50 -20 / 35%.
Uygulamanın "yüzeyler düz, gölge yok" kuralı kalkar.
`glass`: beyaz %72→%52, 22 px bulanıklık, doygunluk 1.7, beyaz/.75 kenar. **Yalnız alt çubuk ve harita çiplerinde.**
`mesh-bg`: paper üstünde üç radyal gradyan (butter .30 sol üst, beyaz .85 sağ üst, #FADEC4 .35 orta üst), 520 px. Durağan.
Kenar boşluğu: ekran 20, sheet 24 (uygulama 18).
Hareket: basma ölçeği .95 / .985, 180 ms; çekmece 340 ms; sheet 380 ms; sayfa 320 ms (%30 kayma); toast 250 ms. Prototipteki
süs animasyonları taşınmaz; kalan işlevsel geçişlerin tam listesi F.3. Azaltılmış hareket ayarında hepsi kapanır.

### 0.2 Yazı tipi ve ölçek

Prototip tek aile: **Plus Jakarta Sans** 400–800. Uygulama: Sora (başlık) + HankenGrotesk (gövde).
Karar: Plus Jakarta Sans değişken font OFL lisansıyla `assets/fonts`'a gömülür (çevrimdışı kural CDN'e izin vermez), Sora ve
HankenGrotesk kalkar. ₺ (U+20BA) glifi fontta ölçülür; yoksa sistem yedeği çizer.

| Kullanım | Prototip | Uygulama bugün (`theme/typography.dart`) |
|---|---|---|
| Sekme başlığı (Title) | 30/800, -.035em | yok (`ustBaslik` 19/700) |
| Başlık üstü satır | 13/500 | `selam` 13/500 |
| SectionHead | 17/700 | `bolumBaslik` 14.5/700 |
| Page başlığı | 17/700 ortalı | `ustBaslik` 19/700 sola dayalı |
| Sheet başlığı / alt başlık | 20/800 / 13/500 | `sheetBaslik` 15.5/700 / yok |
| Pill | 13 / 14.5 / 15.5, 600 | `butonKucuk` 13/700, `buton` 14.5/700 |
| Chip / Badge | 13/600 / 12/600 | yok / `pil` 11/700 |
| Input / FRow etiketi / FRow değeri | 15/500 / 11.5/600 normal harf / 15.5/600 | `input` 15/400 / `formEtiket` 11/700 BÜYÜK HARF / yok |
| Amount | 48/800, -.05em | yok |
| Empty başlık / metin | 16/700 / 13.5 | `bosBaslik` 16.5/700 / `bosAciklama` 13 |
| Çekmece satırı / grup / işletme / rol | 14.5/700 + 12 / 11/700 .12em / 17/800 / 12.5/600 | 13.5/600 / 10/800 / 15.5/700 / 11.5/500 |
| Toast / sekme etiketi | 13.5/600 / 13.5/600 | 13/600 / 12.5/700 |

### 0.3 Ortak bileşenler: prototip atomu → uygulama sınıfı

Yeni kopya aile açılmaz; `theme/components/*` genişletilir.

| Prototip | Uygulama sınıfı (dosya) | Durum | Ne değişir | Etkilenen testler |
|---|---|---|---|---|
| ✅ Icon (Lucide 1.73) | `SipIcons`, `SipIcon` (`theme/icons.dart`, 54 elle kopyalanmış yol) | VAR – yeniden giydir | Eksik ikonlar Lucide 1.73 SVG yolundan eklenir (Moped, PhoneLog, ReceiptTurkishLira, ShieldUser, HandCoins, Route, CalendarClock, Headset, Store, CloudOff, Mic, ChevronsRight …) | icon_paint_test, guncelleme_banti_test, ui_temel_test |
| ✅ Pill | `SipButon` + `SipButonTuru` (`dokunma.dart`) | VAR – yeniden giydir | Hap; 40/48/56; ink, butter, white, ghost, glass, coral; pasif hâl açık zeminde | ui_ara_tahsilat_test, ui_isletme_test, ui_senkron_tazeligi_test, ui_temel_test |
| ✅ Round | `SipIkonButon` (`dokunma.dart`) | VAR – yeniden giydir | 44 px, soft gölge, rozet, türler | ui_dilim4_test |
| ✅ Chip | `SipCip` (`customers/customer_widgets.dart`), `SiparisAracCipi` | VAR – yeniden giydir | Tema katmanına taşınır; sayaç ve ton | — |
| ✅ Toggle | `SipKnob` (`form_kontroller.dart`) | VAR – yeniden giydir | 52×32; açık: ink ray, butter topuz | ui_arayan_ayari_test |
| ✅ FToggle | `SipToggle` (`form_kontroller.dart`) | VAR – yeniden giydir | 64 px satır, ikon, işlev anlatan alt başlık | — |
| ✅ Avatar | `SipAvatar` (`rozetler.dart`) | VAR – yeniden giydir | **Müşteride kullanılmaz** (tercih); yalnız işletme/kurye baş harfi | ui_cagri_test, ui_musteri_test, ui_temel_test |
| ✅ Badge / STATUS | `SipPil`, `SipDurumPili` (`rozetler.dart`) | VAR – yeniden giydir | 28 px, ikonlu; "Teslim edildi"; Açık = butter | ui_siparis_test, ui_temel_test |
| ✅ SectionHead | `SipBolumBaslik` (`yerlesim.dart`) | VAR – yeniden giydir | 17/700 + sağda "eylem ›" | — |
| ✅ Empty | `SipBosDurum` (`states.dart`) | VAR – yeniden giydir | 64 px tonlu ikon kutusu, r22 | ui_temel_test |
| ✅ Input / Field | `SipInput` (`form.dart`); sesli giriş `customers/sesli_giris.dart` | FARKLI – davranış değişir | 56 px r20, odakta ink halka; her alanda temizle + mikrofon (`speech_to_text`) | giris_hatirla_ve_parola_test, ui_dilim1_test, ui_isletme_tahsilat_mesaj_test, ui_olcu_test, ui_musteri_sesli_test |
| ✅ Search | `SipArama` (`form.dart`) | FARKLI – davranış değişir | 56 px r20 + mikrofon | ui_olcu_test |
| ✅ Amount | yok | YOK – yeni özellik | Büyük ₺ alanı (48/800); giriş kuralı kodda kalır (tam lira / kuruş ekrana göre) | ilgili sheet testleri |
| ✅ SlideConfirm | yok | YOK – yeni özellik | %80 eşik; Enter/Space ve erişilebilirlik eylemiyle de onay; pasifken eksik olanı söyler | — |
| ~~Num~~ | — | TAŞINMAZ (F.3) | Sayı kayması süs animasyonudur | — |
| ✅ Sheet | `sipSheet`, `_SheetUst` (`overlays.dart`) | FARKLI – davranış değişir | r32; alt başlık; sabit footer; tutamaç/başlıktan sürükleyip 110 px'te kapanma; kayınca üst ve alt ayraç; durum çubuğunun altına taşmaz | ui_sessiz_saatler_test, ui_siparis_test + bütün sheet testleri |
| ✅ FGroup | `SipKart` (`yerlesim.dart`) | VAR – yeniden giydir | r22, ayraçlı satırlar, başlık ve not | — |
| ✅ FRow | `SipFormEtiket` + `SipInput` | FARKLI – davranış değişir | Etiket satırın içinde; hata etiketin yerine geçer; önek; sondaki düğme | ui_temel_test |
| ✅ Picks | yok | YOK – yeni özellik | Önceki girişlerden küçük öneri çipleri | — |
| ✅ Title | `SipUst` (`states.dart`) | FARKLI – davranış değişir | 30/800 sekme başlığı + üst satır + sağ eylemler + menü düğmesi | ui_dilim3_test, ui_rol_kapisi_test, ui_temel_test |
| ✅ Page | `SipUst(onGeri)` + `home_shell_gezinme.dart` `_git` | FARKLI – davranış değişir | Ortalı 17/700 başlık, geri, sağ eylem, **her sayfada menü düğmesi**; mesh zemin | aynı |
| ✅ Toast | `SipToast.goster` (`overlays.dart`) | FARKLI – davranış değişir | İkon ve hata tonu; sheet açıkken üstte; 2400 ms | ui_dilim1_test, ui_dilim2_test, ui_dilim3_test, ui_kapanis_ucluk_test |
| ✅ Bento kutusu | `shell/ana_bento.dart` `_Kutu` | FARKLI – davranış değişir | Ortak `SipBento` bileşeni (siyah / beyaz kutu, ikon + etiket + değer + alt satır) | ui_kabuk_ana_test |
| ✅ Uyarı kapsülü (Bands) | `SipCevrimdisiBant`, `GuncellemeBanti` | FARKLI – davranış değişir | Tek ortak kapsül atomu | ui_temel_test, guncelleme_banti_test |

---

## A ve B. Yüzeyler ve yeni davranışlar (dilim sırasıyla)

A satırı prototip yüzeyinin uygulamadaki karşılığını, B satırı uygulamada olmayan yeni davranışın verisini, çevrimdışı hâlini, rolünü ve test planını yazar. Composer (dilim 4) satırları A.3 ve B.3 içindedir.

### A.1 Kabuk ve çekmece (dilim 1)

| Prototip bileşeni | Uygulamadaki dosya | Durum | Veri / API değişikliği | Etkilenen testler | Kanca |
|---|---|---|---|---|---|
| ✅ TabBar (4 sekme + ayrı FAB, glass, sipariş noktası) | `shell/alt_nav.dart` `SipAltNav`, `SipSekme`, `_Fab` | FARKLI – davranış değişir | Sıra Bugün · Sipariş · Müşteri · Kasa; FAB sağda 66 px butter; açık sipariş varken kırmızı nokta (`ana_ozet.dart`) | ui_kabuk_test, ui_kabuk_ana_test, ui_yenileme_test, ui_dilim3_test, ui_dilim4_test, ui_ara_tahsilat_test, ui_saha_listesi_test | `#tab=home` … `#tab=kasa` |
| ✅ FAB hızlı menüsü (Gider / Müşteri / Sipariş, yüzen haplar) | `home_shell_gezinme.dart` `_ekleMenusu` | FARKLI – davranış değişir | Yok; abonelik bitince toast | ui_kabuk_test, ui_temel_test, ui_gider_test, ui_saha_listesi_test | `+` düğmesi |
| ✅ MenuBtn (baş harfli menü düğmesi) | `ana_ekran_parcalari.dart`; `states.dart` `SipUst.onMenu` | FARKLI – davranış değişir | İşletme baş harfleri; 32 `SipUst` çağrısının hepsine menü | ui_kabuk_test, ui_dilim4_test | `#tab=orders` |
| ✅ SyncButton (bulut + renkli nokta) | `ana_ekran_parcalari.dart` `_SyncCipi` | FARKLI – davranış değişir | Bekleyen sayısı kabuğa taşınır | ui_kabuk_ana_test, ui_kabuk_test | `#tab=home` |
| ✅ Drawer kabuğu (açık zemin, %86, r36, sola sürükleyince kapanır) | `shell/cekmece.dart` `SipCekmece`, `_Panel` | FARKLI – davranış değişir | Yok | ui_kabuk_test, ui_dilim4_test, ui_saha_listesi_test, bilgilendirme_mesajlari_test | `#drawer=1` |
| ✅ Drawer başlığı (baş harf, işletme, kişi · rol, patronda sarı Ayarlar) | `cekmece.dart` `_Baslik` | FARKLI – davranış değişir | Çıkış yerine Ayarlar; tezgâhta düğme yok | ui_kabuk_test, ui_saha_listesi_test | `#drawer=1`, `#drawer=1&role=tezgah` |
| ✅ Drawer rozetleri ("Deneme · 12 gün", "Oto sıralama 4/50") | `shell/cekmece_istatistik.dart` `CekmeceIstatistikleri` | FARKLI – davranış değişir | `subscriptionStatus`, `validUntilIso`, `routeCredits`, `routeCreditsMonthly` (var); plan adı ve fiyat gösterilmez | ui_kabuk_test | `#drawer=1` |
| ✅ Drawer tek satır kırmızı uyarı | `shell/cekmece_parcalari.dart` `CekmeceDurumSeridi` | FARKLI – davranış değişir | Bekleyen sayısı, pil izni, `AccessLevel` | ui_kabuk_test | `#drawer=1` |
| ✅ DrawerGroup / DrawerRow (Günlük, Raporlar, Yönetim, Hesap; alt bilgi; aktif vurgu) | `shell/cekmece_satirlari.dart` `_Bolum`, `_Satir` | FARKLI – davranış değişir | Satır sayımları (bkz. B.1) | ui_kabuk_test, ui_dilim4_test, ui_saha_listesi_test, ui_isletme_ayarlar_test, ui_rol_kapisi_test, ui_rehber_test | `#drawer=1&page=debtors` |
| ✅ Tanımlamalar açılır grubu | `cekmece_satirlari.dart` `_KatlanirGrup` | VAR – yeniden giydir | Kategori ve muaf sayısı | ui_saha_listesi_test, ui_kabuk_test, ui_dilim4_test | `#drawer=1` |
| ✅ Drawer ayağı (sürüm → Yenilikler, Destek) | `cekmece_satirlari.dart` `_AltCubuk`; `cekmece_parcalari.dart` `CekmeceAnahtarlari` | FARKLI – davranış değişir | Koyu tema ve arayan tanıma anahtarları Ayarlar'a taşınır; destek satırı yalnız numara tanımlıysa görünür (F.2) | ui_kabuk_test | `#drawer=1` |
| ✅ Kök yönlendirme (sekme değişince yığın sıfırlanır, çekmeceden gidiş yığını sıfırlar) | `home_shell.dart`, `home_shell_gezinme.dart`, `shell/sekme_yonlendirme.dart` | FARKLI – davranış değişir | Yok; kapılar yetki matrisinden | ui_saha_listesi_test, ui_dilim4_test, ui_kabuk_ana_test, ui_isletme_ayarlar_test, ui_cagri_eylem_test, ui_cagri_yon_test, ui_kabuk_senkron_araligi_test | — |
| ✅ StatusBar | işletim sistemi çubuğu; `SipTheme.sistemCubuklari` | VAR – yeniden giydir | Yalnız ikon parlaklığı | — | — |

### B.1 Kabuk: yeni davranışlar

| Özellik | Prototip bileşeni | Veri kaynağı | Çevrimdışı davranış | Rol ve yetki | Test planı |
|---|---|---|---|---|---|
| ✅ Abonelik rozeti "Deneme · N gün" / "Abonelik" / "Süre doldu"; 3 gün ve altında kırmızı; dokununca Hesap | Drawer | `sync_meta.subscriptionStatus`, `validUntilIso` | Son bilinen değer | Patron (tezgâh ve kurye görmez) | 3/4. gün eşiği; tezgâh/kuryede yok. **Fiyat, plan adı, yenile düğmesi yok** |
| ✅ "Oto sıralama r/N" rozeti, 3 ve altında kırmızı | Drawer | `routeCredits`, `routeCreditsMonthly` | Son bilinen değer | Patron | Aylık 0 iken çizilmez |
| ✅ Tek satır kırmızı uyarı: çevrimdışı (+N) > bekleyen > pil > abonelik; dokununca ilgili yer | Drawer | SyncService, outbox, pil izni, `AccessLevel` | Bu kipte görünür | Hepsi | Her öncelik dalı için widget testi |
| ✅ Sola sürükleyerek kapatma (80 px) | Drawer | — | — | Hepsi | Eşik altı geri yaylanır, üstü kapanır |
| ✅ Satır alt bilgileri: borçlu sayısı/toplamı, cevapsız, açık sipariş, okunmamış bildirim, bugünkü gider, ürün sayısı, kurye, kategori, muaf | DrawerRow | Drift read-model'leri | Yerel | Kuryede borçlular yok | Read-model `watch` testleri |
| ✅ Aktif sayfa vurgusu | DrawerRow | kabuk yığınının tepesi | — | Hepsi | `selected` semantiği |
| ✅ Her sayfa başlığında menü düğmesi | Page, MenuBtn | — | — | Kuryede menü alt pencere | 32 çağrı yeri; çekmece gidişi yığını sıfırlar |
| Sheet sürükleyip kapatma + kayınca ayraç + sabit footer + alt başlık | Sheet | — | — | Hepsi | 110 px eşik; gövdeden sürükleme kaydırır |
| Pasif ana düğmenin eksik olanı söylemesi | Pill, SlideConfirm | form doğrulaması | — | Hepsi | Pasifken ipucu, aktifken etiket |
| Pencere açıkken toast'ın üstte çıkması | Toast | — | — | Hepsi | Sheet açıkken konum |
| ✅ Bildirimler satırı çekmecede + okunmamış rozeti | Drawer | `BildirimKutusu` | Yerel | Hepsi | Rozet sayısı |


**Dilim 1 açıkları (bilinçli, kendi dilimlerinde kapanır):**
- Alt çubuk içeriğin ÜSTÜNDE yüzmüyor, altında duruyor: dört sekme ekranı yüzen çubuk için alt boşluk bırakacak şekilde dilim 2, 3, 5, 6'da yeniden yazılınca yüzer hâle geçer.
- Sekme başlıklarındaki baş harfli menü düğmesi (MenuBtn) o ekranların dilimlerinde gelir; iç sayfaların başlığında menü düğmesi (SipGezinme) çalışıyor.
- ~~Çekmecede Raporlar grubu yok~~ — dilim 7'de geldi (yalnız `gecmisHesapArsivi`).
- Çekmece uyarısında pil maddesi yok (izin denetimi zaman uyumsuz, dilim 10).
- Destek düğmesi numara sunucuda tanımlanınca görünür (F.2, sunucu alanı dilim 8).
- Çekmece bir sayfanın üstünde açıkken Android geri tuşu çekmeceyi değil sayfayı kapatır.
- "Tek kişilik" etiketi ve Kuryeler satırının gizlenmesi açık ayara bağlı (B.8); ayar gelene kadar Kuryeler satırı görünür.

### A.2 Bugün (dilim 2)

| Prototip bileşeni | Uygulamadaki dosya | Durum | Veri / API değişikliği | Etkilenen testler | Kanca |
|---|---|---|---|---|---|
| ✅ HomeScreen iskeleti (tarih, bulut, zil, menü düğmesi, "Merhaba, {ad}", arama, bento, gider şeridi, kuryeler kartı, cevapsız satırı, son arama, aktif sipariş şeridi) | `screens/ana_ekran/ana_ekran.dart` `AnaEkran`; `ana_ekran_parcalari.dart` `_Hero`, `_ZilButonu`, `_SyncCipi`, `_SurumCipi`, `_Cta`; `shell/ana_bento.dart` `AnaBento`; `shell/ana_ozet.dart` `AnaOzet`, `watchAnaOzet`; `home_shell_govde.dart` | FARKLI – davranış değişir | `AnaOzet` genişler (bkz. B.2). "Ekip Çağrıları" düğmesi, saate göre selam, "Son aktivite", "Sürüm güncel" çipi kalkar | ui_kabuk_ana_test, ui_gun_siniri_test, ui_yenileme_test, kurye_sayac_test, ui_borclular_test, ui_dilim4_test, yetki_matrisi_test, ui_kabuk_test | `#tab=home` |
| ✅ DeliveryCard (aktif sipariş kartı) | `ana_ekran_parcalari.dart` `_TeslimKarti` (önceden yok) | YOK – yeni özellik | `watchOrders` yeterli | — | `#tab=home` (aşağı kaydır) |
| ✅ StartCard (İlk adımlar) | `rehber/gorev_karti.dart` `GorevKarti`; `rehber/gorev_ilerlemesi.dart`; `rehber/rehber_modeli.dart` `RehberGorev` | FARKLI – görünüm değişti | Siyah kart, halka sayaç, ikonlu satırlar, prototip metinleri ve sırası. **Madde kümesi kodda kaldı (iş kuralı):** prototipin "Arama kartını deneyin" maddesi deneme çağrısı ister, uygulamada deneme çağrısı yok; yerine gerçek kurulum adımı "Arayan tanımayı açın" durur. İsteğe bağlı "Kuryenizi ekleyin" korunur. Kapat düğmesi korunur (Ayarlar'daki "Rehberi baştan göster" kapatılabilirliği varsayar) | rehber_test, ui_rehber_test | Senaryo "İlk açılış" |
| ✅ SyncSheet (Bağlantı) + bulut düğmesi + "Çevrimdışı · N kayıt sırada" hapı | `shell/senkron_penceresi.dart` `senkronPenceresiAc`; bulut `ana_ekran_parcalari.dart` `_Ust` | YOK – yeni özellik | `watchBekleyenSayisi`, `SenkronTazeligi` var; yalnız arayüz | ui_kabuk_ana_test, ui_senkron_tazeligi_test | `#sheet=sync` |

### B.2 Bugün: yeni davranışlar

| Özellik | Prototip bileşeni | Veri kaynağı | Çevrimdışı davranış | Rol ve yetki | Test planı |
|---|---|---|---|---|---|
| ✅ "Kim arıyor?" araması + bulunamazsa yeni müşteriyle sipariş | HomeScreen | `customer_list_sorgulari.dart` `watchCustomerRows` | Yerel | Patron/tezgâh; kurye kendi kabuğunda | 2 karakter altında liste yok; ad, #no, telefon; sonuçsuzda yeni müşteriyle sipariş |
| ✅ Açık sipariş siyah kutusu: sayı, tutar, en uzun bekleyen, gecikmede, kuryesiz | HomeScreen | `AnaOzet.acikSiparis` var; tutar, en eski sipariş, kuryesiz (`assigned_user_id IS NULL`) `_watchGun`'e eklenir; gecikme 45 dk | Yerel | Patron/tezgâh; tek kişilik bayide kuryesiz gizli | 44/45 dk sınırı; kuryesiz sayımı; "Bekleyen yok" / "Hepsi yolunda" |
| ✅ Kasadaki nakit + "₺X kuryelerde" | HomeScreen | `DayEndRepository.kasaOzeti().netNakit` + `CashHandoverRepository.kuryelerinGunlukNetDegisimi`; canlı akışa sarılır | Yerel | `gunSonu` | Gider düşülmüş tutar, kuryedeki para, gün sınırı |
| ✅ Bugünkü ciro + "N teslim · dün ₺X" | HomeScreen | Yeni yerel sorgu: bugün teslim edilen siparişlerin tutarı; dün için aynı sorgu | Yerel | Patron/tezgâh | Ciro ≠ tahsilat; veresiye dahil; ilk gün "dün" yazılmaz |
| ✅ Alacak + "bugün ₺X alındı" | HomeScreen | `acikVeresiyeKurus`, `borcluMusteri`, `DayEndRepository.eskiBorcTahsilati` | Yerel | `toplamBorclulariGorme` | "bugün … alındı" / "N müşteride" / "Borçlu yok" |
| ✅ Bugünkü gider şeridi | HomeScreen | `GiderRepository.gunGiderleri` | Yerel | Görme patron/tezgâh; ekleme `sahaGideri` | İptal edilen gider düşer; kayıt yoksa "yok" |
| ✅ Kuryeler kartı (kurye başına çubuk: teslim + açık, "N sahada") | HomeScreen | Yeni yerel sorgu: `assigned_user_id`, `delivered_by_user_id`, `status` ⨝ `watchAktifKuryeler` | Yerel | Patron/tezgâh; tek kişilik bayide gizli | Çubuk oranları; pasif kurye yok |
| ✅ Cevapsız arama satırı ("N cevapsız arama geri aranmayı bekliyor") | HomeScreen | `call_logs`; "geri arandı" aynı numaraya sonraki arama/sipariş ile türetilir (yeni alan yok) | Yerel | `cagriGunlugu` | Geri aranan numara sayıdan düşer |
| ✅ Son arama kartı + "Sipariş aç" | HomeScreen | `cagri_gunlugu.dart` `sonAramaAkisi` | Yerel | Patron/tezgâh | Kayıtlıda müşteriyle, kayıtsızda numara dolu formla açılır |
| ✅ Aktif siparişler kayan şeridi (noktalı) + kartta "Kuryeye ver" / teslim | HomeScreen, DeliveryCard | `watchOrders` | Yerel | Görme patron/tezgâh; "Kuryeye ver" `atama` | Kaydırınca nokta değişir; gecikmiş kart; boş durum |
| ✅ "Gün HH:MM'de kapandı" bandı | HomeScreen | `DayClosingRepository.kapaliMi` (akışa sarılır) | Yerel | Hepsi | Kapanış geri alınınca kalkar |

Okuma modeli tek yerde: `shell/bugun_ozeti.dart` `watchBugunOzeti` (eski `ana_ozet.dart` yalnız gün sınırı yardımcısı ve kurye sayacı testi için duruyor). Golden: `test_golden/bugun_golden_test.dart` → `d2_bugun.png` (`#tab=home` ile), `d2_ilk_adimlar.png` (senaryo "İlk açılış" ile).

**Dilim 2 açıkları (bilinçli, kendi dilimlerinde kapanır):**
- ✅ 2026-12-03 (1.30.0): aramada bulunamayan isim/numara ve kayıtsız son arama yeni sipariş ekranını yeni müşteri formu DOLU açar.
- Arama sonuçları prototipteki gibi kutunun üstünde yüzen liste değil, kutunun altında açılan liste.
- Kasadaki nakit ve Bugünkü ciro kutuları Kasa sekmesine gider; prototipteki kasa ve rapor sayfaları dilim 6 ve 7'de.
- Bulut düğmesi bekleyen kayıt varken döner ok ikonu gösterir ama dönmez (süs animasyonu, F.3).
- Kart şeridinde "gecikmede" sınırı 45 dakika (prototip sabiti); işletme ayarı yok.
- Rehber turunun ana ekran adımları yeni ekrana göre yeniden yazıldı (hedefler: arama, dört kutu tek tek, son arama, aktif siparişler, bulut, zil, menü).


### A.3 Siparişler, sipariş detayı, teslim, atama, harita (dilim 3) ve Yeni sipariş (dilim 4)

| Prototip bileşeni | Uygulamadaki dosya | Durum | Veri / API değişikliği | Etkilenen testler | Kanca |
|---|---|---|---|---|---|
| ✅ OrdersScreen: başlık, arama, Açık/Teslim/İptal sekmeleri, kuryeye göre gruplu liste, özet satırı | `orders/order_list_screen.dart` `OrderListScreen`; `order_list_parts.dart` `SiparisListesiGovdesi`, `SiparisListesi`; `siparis_arac_seridi.dart` `SiparisAracSeridi` | FARKLI – davranış değişir | Sekmeler bugün `OrderFilter{acik,teslim,borclu,tumu}`; İptal sekmesi, arama, sekme sayaçları, kuryeye göre gruplama, gecikme eşiği yok. Hepsi yerel sorgu | ui_siparis_test, ui_siparis_saha_test, ui_kurye_kisitlari_test, ui_borclular_test, ui_siparis_teslim_test, ui_kodlar_test, ui_dilim2_test, ui_dilim3_test, ui_isletme_test, ui_temel_test, islem_atfi_test, ui_siparis_kurye_rota_test | `#tab=orders` |
| ✅ OrdersScreen gün seçimi: takvim düğmesi, PastDaySheet, PastDayList | `orders/siparis_tarih_seridi.dart` `SiparisTarihSeridi` (yalnız Teslim sekmesinde, oklu) | FARKLI – davranış değişir | 13 günlük sipariş sayısı için yerel sorgu; `watchOrders(gun:)` var | ui_gun_arsivi_test | `#tab=orders` → takvim |
| ✅ OrderCard | `orders/order_row.dart` `SiparisSatiri` (+`_KuryeCipi`, `_KuryeAtaCipi`, `GecenSurePili`, `MusteriEylemSeridi`, `TeslimSeridi`) | FARKLI – davranış değişir | Gecikme (`occurredAt`+45 dk), iptal nedeni (yeni alan), satır başına bekleyen kayıt (`outbox.entityId`, `pending`) | ui_siparis_test, ui_siparis_saha_test, ui_kodlar_test, ui_siparis_teslim_test | `#tab=orders` |
| ✅ ArrangeList (elle sıralama) | `order_list_parts.dart` `ElleBant`, `SiparisListesi` (ReorderableListView); `tutamac_deposu.dart` `TutamacDeposu` | FARKLI – davranış değişir | Prototip: grup başına sırala düğmesi, toplu "Sırayı kaydet / Vazgeç", tutamaç tarafı Ayarlar'da. Uygulama her sürüklemede `setSortIndex` yazar | ui_siparis_saha_test, ui_siparis_kurye_rota_test | `#tab=orders` → sırala |
| ✅ OrderSheet (sipariş detayı) | `orders/order_detail_screen.dart` `siparisDetaySheetAc`, `SiparisDetayGovde`; `order_detail_basligi.dart`; `order_detail_parts.dart` `NotBolumu`, `AdresBolumu`, `GecmisBolumu`; `order_detail_eylemler.dart`; `iptal_onayi.dart`; `bilgilendirme_mesaji.dart` | FARKLI – davranış değişir | Başlık "Sipariş #kod"; müşteri kartı (no, tel, borç, Ara/WhatsApp/Yol tarifi ya da Konum ekle), kurye notu, ödeme özeti, iptal nedeni, Aynısını tekrar aç | ui_siparis_teslim_test, ui_konum_siparis_test, iptal_onayi_test, bilgilendirme_mesajlari_test, ui_dilim4_test, ui_tahsilat_ekran_test, ui_siparis_test, ui_siparis_harita_ekran_test, bildirim_altyapi_test | `#sheet=order:o2` / `:o1` / `:o5` / `:o7` / `:o10` |
| ✅ Tracker (Alındı, verildi, Teslim) | yok (`GecmisBolumu` müşterinin geçmiş siparişleridir) | YOK – yeni özellik | Yerel `order_events` (`created`/`assigned`/`delivered`/`cancelled`) | — | `#sheet=order:o2` |
| OrderEditSheet | `orders/order_edit_sheet.dart` `siparisDuzenleSheetAc`, `DuzenSatiri`; `pos_catalog.dart` | VAR – yeniden giydir | Yok | doğrudan test yok | `#sheet=edit:o2` |
| ✅ GuardSheet (açık sipariş uyarısı) | `orders/siparis_kapisi.dart` `siparisAcmadanOnceDogrula` | FARKLI – davranış değişir | Uyarı kaydetme anına taşınır; kara liste sert engeli müşteri seçiminde kalır | ui_siparis_kapisi_test, ui_kara_liste_test | `#composer=k4` → ürün → Sepete git → Siparişi aç |
| ✅ AssignSheet (Kuryeye ver) | `orders/order_sheets.dart` `kuryeSecSheet`; `order_list_eylemler.dart`; `order_detail_basligi.dart`; `team.dart` `watchAtamaHedefleri` | FARKLI – davranış değişir | Kurye başına açık sipariş sayısı + semt (`assignedUserId` ⨝ birincil `customer_addresses.region`), "Öneri", toplu atama, "Kuryeden geri al" (`repo.unassign` var, arayüzde yok) | ui_dilim4_test, ui_siparis_kurye_rota_test, ui_kurye_kisitlari_test | `#sheet=assign:o1`, `#sheet=assign:o2` |
| ✅ DeliverSheet (Teslim et) | `orders/delivery_sheet.dart` `teslimSheetAc`; `delivery_rules.dart`; `teslim_akisi.dart` `TeslimAkisi` | FARKLI – davranış değişir | Ödeme tipi seçimsiz başlar, "genelde" (en sık ödeme tipi sorgusu), Farklı tutar + hızlı çipler, Sonuç kutusu, kaydırarak onay; teslim konumu payload'ı (bkz. B) | ui_iskonto_test, ui_kismi_odeme_test, ui_siparis_teslim_test, ui_tahsilat_ekran_test, ui_siparis_test | `#sheet=deliver:o2`, `#sheet=deliver:o1` |
| PickupSheet (Ara tahsilat) | `isletme/ara_tahsilat_sheet.dart` | VAR – yeniden giydir | Yok; iptal ters kayıtla kalır | ui_ara_tahsilat_test, ui_ara_tahsilat_iptal_test | `#tab=kasa` → Bir kısmını al |
| SoldProducts | `isletme/gun_urun_bolumu.dart` | VAR – yeniden giydir | Yok | ui_gun_arsivi_test | `#tab=kasa` |
| ✅ Composer adım 1: müşteri seçimi | `orders/order_form_screen.dart` `OrderFormScreen`; `order_form_parts.dart` `MusteriSecimAdimi`; `order_sd_parts.dart` `MusteriSecimSatiri` | FARKLI – davranış değişir | Son siparişe göre sıra, "N açık" işareti, adreste arama, Tezgâh satışı kartı, siparişle açılan yeni müşteri, "Onu seç" | ui_siparis_form_test, ui_saha_listesi_test, ui_kara_liste_test, ui_cagri_eylem_test, ui_dilim2_test, ui_musteri_form_test | `#composer=1` |
| ✅ Composer adım 2: katalog, ProductRow, Stepper | `orders/pos_katalog_adimi.dart` `UrunKatalogAdimi`; `pos_katalog_satirlari.dart`; `order_form_composer.dart` `KatalogBasligi`, `SepetHapi`; `katalog_sorgulari.dart`; `urun_secenek_secici.dart` | FARKLI – davranış değişir | Kategori çipleri (ürün kategorisi alanı yok: sunucu + göç), Çok satan (yerel `order_lines`), "Son siparişi ekle" | ui_pos_katalog_test, favori_ve_satir_notu_test, ui_siparis_form_test, ui_siparis_kurye_rota_test | `#composer=k1` |
| ✅ Keypad (adet tuş takımı) | `orders/adet_tus_takimi.dart` `adetTusTakimiAc` | FARKLI – davranış değişir | Yok; tuş takımı, 5/10/12/24 çipleri, "Sepetten çıkar" yeni | ui_pos_katalog_test | `#composer=k1` → adede dokun |
| ✅ Composer "Siparişi kontrol et" penceresi | `orders/siparis_kontrol_penceresi.dart` `siparisKontrolAc`; `siparis_kontrol_kurye.dart` `KuryeSecimi`; `satir_notu.dart` | FARKLI – davranış değişir | 3. adım alt pencereye döner; 2×2 kurye seçimi + açık sipariş sayısı; düğme "Siparişi aç" | ui_siparis_form_test, ui_siparis_kurye_rota_test, favori_ve_satir_notu_test | `#composer=k1` → ürün → Sepete git |
| ✅ MapPage (Sipariş haritası) | `orders/siparis_harita.dart` `SiparisHaritaEkrani`; `siparis_harita_gorunumu.dart`; `harita_yandex*.dart`; `harita_kontrolleri.dart`; `harita_gruplari.dart`; `harita_kurye_katmani.dart`; `siparis_harita_ozet.dart`; `oto_siralama.dart`; `harita_isaretler.dart` | FARKLI – davranış değişir | Cam başlık çipi, yuvarlak düğmeler, lejant çipleri, rota bandı, pinle eşzamanlı alt kart rayı, kurye başına "Sırala". Zemin Yandex kalır | ui_siparis_harita_ekran/kontrol/_/veri/yol_test, harita_kisi_gruplari_test, harita_ad_cipi_test, harita_icerigi_test, harita_yasami_test, ui_kurye_konumu_test, ui_siparis_kurye_rota_test | `#page=map`, `#page=map&role=kurye` |
| ✅ CityMap işaretçi, kontrol ve çip dili | `orders/harita_durak_kapsulu.dart` `DurakKapsulu`; `harita_ad_cipi.dart` `PinCipi`, `KuryeAdCipi`; `harita_yandex_cizici.dart` `YandexIkonlar` | FARKLI – davranış değişir | Kapsül pin (ikon + kod, durum rengi, seçilince beyaz halka); kurye işaretçisi sarı daire + ad çipi; dükkân pini için işletme konumu (doğrulanmadı) | harita_ad_cipi_test, harita_icerigi_test | `#page=map` |

**Dilim 3a (sipariş listesi) yapıldı — 2026-12-03, mobil 1.25.0.** Dosyalar: `orders/order_list_screen.dart` (durum),
`siparis_karti.dart` (OrderCard), `siparis_liste_gruplari.dart` (kuryeye göre gruplar + ArrangeList), `siparis_gun_secimi.dart`
(PastDaySheet + PastDayList), `siparis_liste_kaynagi.dart` (kartın yardımcı verisi), `siparis_liste_sorgulari.dart` (sekme sayıları,
kapanış saatleri, gönderilmemiş siparişler, gün sayıları). Golden `test_golden/siparisler_golden_test.dart` → `d3_siparisler.png`.
Kabuk gövdesi artık prototipin mesh zemininde (`home_shell.dart`); sekme başlıkları için `SipMenuDugmesi` (`theme/components/ekran.dart`).

**Dilim 3b (sipariş detayı) yapıldı — 2026-12-03, mobil 1.26.0.** `order_detail_screen.dart` (gövde, başlık "Sipariş #kod" + "14:02 alındı, 30 dk oldu"),
`siparis_detay_kartlari.dart` (Tracker, müşteri kartı, tezgâh kartı, iptal nedeni okuma), `siparis_detay_bolumleri.dart` (Ürünler, bilgi kutusu,
"Cihazda" uyarısı, iptal nedeni çipleri), `siparis_detay_altbolum.dart` (sabit alt bölüm). Golden `d3_siparis_detay.png`.
**İptal nedeni API değişikliği GEREKTİRMEDİ:** neden `cancelled` olayının yüküne `reason` olarak yazılır; sunucu yükü olduğu gibi saklar
(`OrderChangeApplier::appendOrderEvent`) ve olay öbür cihazlara iner (`sync_cekme.dart`). Eski istemci alanı yok sayar. API sürümü değişmedi.

**Dilim 3c (Kuryeye ver + Teslim et) yapıldı — 2026-12-03, mobil 1.27.0.** `orders/kuryeye_ver_sheet.dart` (`AtamaVerisi`: semt =
birincil adresin bölgesi, öneri, kuryesiz diğerleri; `AtamaSecimi`), `order_list_eylemler.dart` `siparisKuryesiniDegistir(onceden:)` ("Hepsini ver"),
`delivery_sheet.dart` (`TeslimFormu`; defter kuralları `delivery_rules.dart`ta değişmedi), `teslim_akisi.dart` (alt başlık + "genelde" sorgusu).
Testler: `test/kurye/kuryeye_ver_test.dart`, sürücü `test/support/teslim_penceresi.dart`. Golden `d3_kuryeye_ver.png`, `d3_teslim_et.png`.
Karar: ödeme tipi seçimsiz başlar (D.16, 2026-07-26 "nakit ön seçili" kararı prototip lehine değişti).

**Dilim 3d (harita, ilk kısım) — 2026-12-03, mobil 1.28.0.** Harita tam ekran, üstte yüzen geri düğmesi + cam başlık çipi
(`harita_kontrolleri.dart` `HaritaBaslikCipi`, "Sipariş haritası · N açık"); konumsuz bandı ve kişi şeridi çipin altında. Kadraj üst payı 140,
Yandex logosu (lisans gereği görünür) dikey 128 payla başlığın altına indi. Ölü kod silindi: `order_detail_basligi.dart`, `siparis_arac_seridi.dart`,
`IptalButonu`/`iptalGerekcesiSor`, `SiparisBorcKutusu`, `NotBolumu`, `GecmisBolumu`, `SiparisListesiGovdesi`, `ElleBant`, `kuryeSuzgeciSec`, `siralamaSec`.

**Dilim 4 adım 1 ("Kime gidiyor?") — 2026-12-03, mobil 1.29.0.** `orders/musteri_secim_adimi.dart` (`MusteriSecimAdimi`, `YeniSiparisBasligi`),
`MusteriSirasi.sonSiparis` (`customer_list_sorgulari.dart`), `watchAcikSiparisSayilari` (`siparis_liste_sorgulari.dart`). Tezgâh satışı kartı geri geldi
(D.19; kurye sorulmaz). Testler `test/siparis/yeni_siparis_adim1_test.dart`, golden `d4_kime_gidiyor.png`. Adım 2–3 (katalog, kategori çipleri, çok satan,
"Son siparişi ekle", tuş takımı, kontrol penceresi) 1.30.0'da bitti, aşağıdaki iş listesi.

**DİLİM 4 İŞ LİSTESİ (kullanıcı 2026-12-03: "aşamaları yarıda bırakma" — hepsi aynı aşamada biter, tek sürüm 1.30.0):**
1. [x] Katalog adımı (`order_form_kalemler.dart` yeniden): üstte X + müşteri çipi (ad, borç ya da adres, ChevronDown → adım 1), arama "N ürün içinde ara" + barkod yuvarlağı, çipler Tümü / Çok satan (ürün kategorisi alanı dilim 8'de gelir; gelene dek kategori çipi yok), "{ad} genelde bunları alıyor" + siyah "Son siparişi ekle" + favori kutuları, "Çok satanlar" (5 + Tümü), tüm ürünler; ProductRow (+ yuvarlak / Stepper), altta "Ürüne dokunun, sepete eklenir" ya da "Sepete git" hapı. Seçenekli ürün, serbest satır, barkod, özel fiyat KORUNUR.
2. [x] Keypad (`pos_adet_sheet.dart`): büyük sayı, 5/10/12/24 çipleri, 3×4 tuş, "N adet · ₺" / "Sepetten çıkar".
3. [x] "Siparişi kontrol et" penceresi (adım 3 yerine): kurye notu, ürünler + Stepper + "Ürün notu" çipi (+ iskonto yetkiliye), "Sepeti boşalt", 2×2 "Kim götürecek" (Sonra seçerim / kuryeler "N açık siparişi var" / Ben götürürüm; tezgâhta ve kuryede yok), "Sipariş notu", alt düğme "Siparişi aç".
4. [x] GuardSheet kaydetme anında (`siparis_kapisi.dart`): "Bu müşterinin açık siparişi var", en yenisi kartı, Vazgeç / Yine de oluştur. Kara liste sert engeli müşteri seçiminde kalır.
5. [x] Yeni müşteri adım 1 içinde (Kişi: ad, telefon; mükerrer numarada "X bu numarayla kayıtlı · Onu seç"; Teslimat adresi; "Ürünlere geç"); müşteri kaydı sipariş kaydıyla birlikte yazılır.
6. [x] Tezgâh satışı kaydedilince teslim penceresi açılır.
7. [x] "Aynısını tekrar aç" (teslim/iptal edilmiş sipariş detayının alt bölümü) — dolu sepetle Composer.
8. [x] Bugün aramasında bulunamayan ad/numara ve kayıtsız son arama → Composer yeni müşteri formu dolu açılır.
9. [x] Testler (fikstür sınıfı `YeniSiparisSurucusu`, `test/siparis/yeni_siparis_composer_test.dart`), golden'lar (`d4_katalog`, `d4_kontrol`, `d4_tus_takimi`) (`#composer=k2`, kontrol penceresi, keypad), analiz, tam takım, sürüm 1.30.0 + not, DECISIONS, PLAN.

**Dilim 3d (1.31.0'da kapandı):**
- ✅ 2026-12-03 (1.29.0): pin rengi DURUMDAN (kuryesiz sarı, kuryede siyah, gecikmede kırmızı; `SiparisHaritaGorunumu._durumRengi`), açık pinde numara koyu, kurye işaretçisi tereyağı, lejant çipleri (`HaritaLejanti`). Yol çizgileri kişi renginde kaldı (D.24). Test: `test/harita/harita_durum_rengi_test.dart`.
- ✅ 2026-12-04 (1.31.0): pin prototipin kapsülü (`harita_durak_kapsulu.dart`): ikon + kod, rota kipinde sıra + #kod, seçilince beyaz halka. Seçili ve seçisiz görsel AYNI ölçüde ve çapada (2026-09-30'daki "geç yüklenen seçili görsel kayıyor" dersi); prototipteki büyüme taşınmadı. Yakınlaşınca müşteri adı çipi kalktı (ad kart rayında). Gecikme rengi dakikada bir tazelenir.
- ✅ 2026-12-04: altta kart rayı (`harita_kart_rayi.dart`, listedeki `SiparisKarti`); kaydırınca pin seçilir, pine dokununca ray o karta kayar ve kamera pine yaklaşır, karta dokununca detay. Durak özet penceresi (`siparis_harita_ozet.dart`) silindi; Ara / Yol tarifi detaydaki müşteri kartında.
- ✅ 2026-12-04: üstte Oto sıralama (pencere: hak + kişi başına Sırala, `oto_siralama_penceresi.dart`), Kuryeleri göster/gizle, kuryede ve tek kişilik bayide Sıradakine odakla. Sırala o kişinin rotasına odaklar, lejantın yerine "X rotası · N durak" bandı çıkar. Kişi şeridi, sağ alttaki yakınlaş/uzaklaş/sığdır/konumum sütunu ve alttaki Oto Sırala düğmesi kalktı. Kurye kendi rotasını sıralamaya devam eder (iş kuralı 2026-09-29; prototipte kuryede rota düğmesi yok).
- Kart rayında kurye için prototipin ayrı kartı (sıra numarası, Yol tarifi düğmesi) yerine listedeki kart kullanıldı; Yol tarifi detaydadır.
- Cam yüzeylerin gölgesi kutunun içinden görünüyordu (gri şerit); `SipCamKutu` gölgeyi yalnız dışarıda çizer (alt çubuk, harita başlığı, lejant, boş sepet ipucu).
- Golden `d3_harita.png` sahte zeminle (düz renk) üretilir; üst katman, kart rayı ve kapsül pinler gerçek çizimdir. Yandex zemini cihazda kontrol edilmeli.

**Dilim 10 açıkları:**
- ✅ (telefon denetimi, 2026-12-16) Yerli kart (Kotlin) zengin bölümleri taşır (karar 5): açık sipariş + kurye + "Kuryeyi ara", her zamanki sipariş + özel fiyat, son 3 hareket + son tahsilat, "Bugün N. araması", kara liste, "Aynısını tekrarla" (Flutter'a `tekrar` eylemi). Veri `CallerAyrinti.kt` doğrudan SQLite'tan; yetki `sipario_kart_yetki.txt` (Dart `KartYetkiDosyasi`, dosya yoksa defter/sipariş bölümü çizilmez). Bölümler ekranın %34'üyle sınırlı kaydırılır, düğmeler hep görünür. Palet yeni tokenlara (mor kalktı), yazı tipi Plus Jakarta Sans'a (eski Sora/Hanken dosyası yoktu, kart sistem yazısına düşüyordu), para biçimi `sipPara`ya çekildi. ⚠️ Zil → kart süresi (1 sn bütçesi, 20 arama) hâlâ ölçülmedi; aşarsa zengin bölümler yerli karttan çıkar.
- Kurulumdaki "Deneme çağrısı yap" en son sipariş veren müşterinin numarasıyla kartı çizer (`cagriDenemeNumarasi`); ilk kurulumda veri yokken kayıtsız kart.
- ✅ (kullanıcı uyarısı, 2026-12-16) Çağrı ekranı prototip CallScreen düzeninde: koyu mürekkep zemin, 32 punto ad + "#no telefon", kara liste ve "Bugün N. araması" hapları, tereyağı açık sipariş kutusu, Adres kutusu (ilçe, not, konum durumu), Bakiye + Son sipariş/Son ödeme ikilisi, Her zamanki siparişi, Hesap hareketleri; altta "Aynısını gönder ₺X", "Farklı sipariş"/"Sipariş aç", "Müşteri kartı". Kayıtsız: büyük numara, "Sipariş aç ve kaydet" (form numarayı yeni müşteri olarak taşır, eylem `yeniSiparis`/`yeni_siparis`), "Yalnız müşteri olarak kaydet", "Kişisel numara, bir daha gösterme" (yerli kartta `muaf=1` yetkisiyle). Uygulama içinde ve yerli kartta TAM EKRAN (kullanıcı kararı 2026-12-16: yerli kart telefonun çağrı ekranını kaplar, yanıtlamak için önce kapatılır). Tarih "Bugün"/"25 Kas", açık sipariş süresi "30 dk", Son ödeme altında ödeme türü ("23 Kas · Havale"), kalemler "6 × Damacana", nokta prototipin 1.6 sn genişleyen halkası. Eski beyaz kutu kart, "GELEN ÇAĞRI", "Defteri Aç", bakiye şeridi kalktı.
- ✅ (kullanıcı kararı, 2026-12-17) Çağrı ekranı sadeleşti, yukarıdaki tam ekran düzenin YERİNE geçer: ekranın ORTASINDA beyaz kompakt kart (yanlarda 12 boşluk, arkada %30 karartma, dışına dokununca kapanır), üst şerit nokta + "Gelen arama · telefon" + X; ad 24 punto, "#no adres" tek satır, etiketler (kara liste, borç/alacak, Bugün N. araması, not). Açık sipariş varsa tereyağı kutu + "Kuryeyi ara" ve düğmeler "Siparişi gör" (yeni eylem `siparisGor`/`siparis_gor`, sipariş ayrıntısını açar) + "Müşteri kartı"; yoksa tek satır "Her zamanki siparişi" + "Aynısını gönder ₺X". Adres/bakiye/son sipariş/son ödeme kutuları ve HESAP HAREKETLERİ kalktı (uygulama içinde ve yerli kartta). Yerli kart: `CallerOverlay` ve kilit ekranı `CallerActivity` pencereyi ortalar (kart genişliği × içerik yüksekliği), arkadaki telefon çağrı ekranı dokunulabilir kalır. Müşteri kartında favori ürün varsa sipariş kutusunun altında "Favori ürünleri" kutusu (yıldız + adlar, bayinin sırası, en çok iki satır; Dart `favoriUrunleriOku`, yerli kartta `CallerAyrinti.favoriler` aynası) — kullanıcı isteği 2026-12-17.
- "Aynısını tekrarla" siparişi doğrudan yazmaz, sipariş formunu dolu açar (DECISIONS 2026-12-10). Her zamanki sipariş son TESLİM EDİLMİŞ siparişten gelir.
- "Bugün N kez aradı" kayda geçmiş gelen aramaları sayar; çalan arama kuyruktan inmeden sayılmaz, rozet 2 ve üstünde çıkar.
- Destek hattı tanımlı değil (F.2): uyarı penceresinde "Destek hattını ara" yok, abonelik ekranında "işletme yöneticinizle görüşün" yazar. Abonelik yenileme, ücret ve satın alma mobilde yok (E.1).
- Kapalı bildirim kategorisi uygulama içi karta da kutuya da düşmez (kutu kuralı korunur); prototipteki "tercih kapalıysa yalnız kutuya" uygulanmadı.
- Uygulama içi kart yalnız kabuk açıkken çıkar; giriş, sihirbaz, ilk indirme ve kilit ekranında sistem bildirimi gelir.
- Kurye sihirbazında konum izni yalnız ön plan iznidir; arka plan konumu istenmez.

**Dilim 9 açıkları:**
- Kurye kendi kasasını devretmez (D.49): Kasam'da kaydırma yerine "gün sonunda devret" bilgisi, devirden sonra yeşil onay. Devri patron Kasa ya da kurye sayfasından alır.
- Prototipteki "Yeni" rozeti yok: siparişin görülüp görülmediği tutulmuyor.
- Menüde prototipin üç satırına ek olarak Siparişler, Müşteriler, Çağrı geçmişi (yetkiliyse), Bildirimler, Ayarlar, Hesap ve Yardım var; kurye iki sekmeli kabukta bu sayfaları kaybetmesin. Siparişler ve Müşteriler kabuğun sekmesidir, açıkken alt menüde seçili sekme görünmez. "Yardım hattını ara" destek numarası tanımlanınca çıkar (F.2).
- Yol tarifi konumsuz adreste adresle arama yapmaz, "Konum kayıtlı değil" der (prototip adresle arıyor).
- Kurye ekranında "İlk adımlar" kartı yok (prototip); kuryenin görevleri Yardım'da anlatılıyor.
- İptal istenen siparişte teslim düğmesi kalır (D.23), prototip altbölümü gizliyor.
- Teslimatlar ekranının açılış hızı telefonda ölçülmedi (PC'de büyük bayi hacminde 400 ms altında).

**Dilim 8 açıkları:**
- "Teslimde konum al" anahtarı yerine sipariş kartında adresin yanında "Konum al" hapı var (kullanıcı kararı 2026-12-15); dükkân konumu 2026-12-16'da eklendi (haritadan ya da adres aramasıyla, sipariş haritasında işaret).
- Yardım'da destek kartı yok (F.2: destek hattı sunucuda tanımlı değil); çekmecedeki Destek düğmesi tanımlıysa çıkar.
- Kurye ekleme web panelinde kalır (E); mobil form yalnız düzenler. Kurye kartında uygulama sürümü yok (E.8).
- "Bildirimi dene" satırı 2026-12-16'da kaldırıldı (E.9).
- Hesap: parola değişimi yalnız web panelinden (patrona adres açılır, diğer rollere sahibine başvurun notu); ekip cihazları ve uzaktan oturum kapatma yok (E.8).
- Çağrı geçmişi ve kuryeler sayfasının açılış hızı telefonda ölçülmedi (PC'de büyük bayi hacminde 400 ms altında); Kasa ölçümüyle birlikte yapılacak.

**Dilim 7 açıkları:**
- Raporlar ve çekmecedeki Raporlar grubu yalnız geçmişi görene (patron) açık; prototip grubu her role çizer. Kurye gideri Kasa'dan açmaya devam eder.
- Kuryeler kutusu "tek kişilik" ayarı yerine aktif kurye sayısına bakar (ayar dilim 8'de gelir); kuryesiz işletmede gizlenir.
- PDF tek kalınlıkta yazılır: gömülü yazı tipi değişken, `pdf` paketi yalnız varsayılan kalınlığı (400) çizer. Sabit kalın dosya gelince başlıklar kalınlaşır.
- `image` paketi 4.11'in altına sabitlendi (pdf 3.12'nin çektiği 4.11.0 derlenmiyor; pdf 3.13 Dart 3.12 ister). Flutter yükseltilince kısıt kalkar.
- Rapor açılış hızı telefonda ölçülmedi (PC'de büyük bayi hacminde 14 günlük kıyas 400 ms altında); ölçüm Kasa ölçümüyle birlikte yapılacak.
- Prototipteki "PDF olarak hazırlandı" bildirimi yerine gerçek paylaşım penceresi açılır.

**Dilim 6 açıkları** (2026-12-12'de Kasa, kullanıcının güncellediği prototiple birebir yeniden kuruldu; eski açıkların çoğu kapandı):
- Kapsam seçici artık prototipin çip sırası; kurye yönetici değilse ve tek kapsamı kalırsa çizilmez. Yöneticide tek seçenek kalsa bile çizilir (D.37, prototip ">1" der).
- "Kapatmadan önce" D.31 gereği ENGEL olarak kalır: açık sipariş varken ya da kuryelerden bir kısmı devretmişken "Günü kapat" sebebini söyler, pencere açılmaz.
- Geçmiş gün kapanışı sayım almaz ("Bu gün sayım olmadan kapanır"); prototipte sayım alanı var.
- İptal edilen ara tahsilat ve gider dökümde üstü çizili kalır ve toplama girmez (kullanıcı kararı 2026-08-13); prototip iptalliyi hiç göstermez. Ara tahsilat satırında ok yerine yasak işareti (dokunuş iptal açar).
- Ara tahsilat farkı ("Kuryede kalan", "Beklenenden fazla") dökümün alt yazısındadır, fark yoksa yazılmaz; kurye kartındaki madde yalnız saat ve tutarı taşır.
- Ödeme dökümlerinde (kart, havale, nakit) satır alt yazısı adresi de taşır (kullanıcı isteği 2026-08-11).
- Ara tahsilat dökümüne yalnız kuryenin kapsamından ulaşılır (prototipteki gibi); "Tümü"de kurye kartının maddesi bilgi verir, iptal açmaz.
- Kapanış ayrıntısı geçmiş günde de açılır; geri alma yetkisi eskisi gibi (gün kısıtı yok).
- Dar ekranda (360) "Para hareketleri" tutarı 140 noktayı aşarsa küçülür.

**Dilim 5 açıkları:**
- Hatırlatma izi cihazda tutulur; aynı bayinin ikinci telefonu görmez.
- Yeni müşteri formunda konum yok, kayıttan sonra müşteri kartı açılır ve konum oradan eklenir. "Konum ilk teslimde kendiliğinden kaydedilir" notu taşınmadı (teslim konumu kaydedilmiyor, dilim 3c açığı).
- Telefon alanlarında mikrofon yok (yanlış numara riski, bileşen kuralı). "Telefon ekle (n/3)" prototipte yok; çoklu numara kodun iş kuralı olduğu için kaldı.
- Borçlular kartı tek tek siparişleri listelemez (prototip); siparişler müşteri kartının Siparişler sekmesinde. Yaş kovaları defterden (ödemeler en eski borçtan düşülür), ödenmemiş sipariş sayısı sipariş bazlı kalandan.
- Toplu hatırlatmada sıradaki kişiye uygulamaya dönülünce geçilir; WhatsApp 3 sn içinde öne gelmezse beklemeden geçilir.
- WhatsApp penceresinde mikrofon metin kutusunun ortasında (prototipte üst köşede).
- Sipariş detayındaki konum seçici ve bilgilendirme mesajı bölümü hâlâ eski biçimde (dilim 3b açığı sürüyor).

**Dilim 3c açıkları:**
- Teslim konumu kaydedilmiyor; prototipin "Konum teslimle kaydedilir" satırı bu yüzden taşınmadı. Gerçekleşmesi `delivered` yüküne konum ve sunucuda okuma ister (ayrı iş, API MINOR).
- "Farklı tutar" alanı kuruşlu yazımı ("120,50") kabul eder; prototipin alanı yalnız tam lira.

**Dilim 3b açıkları:**
- ✅ 2026-12-03 (1.30.0): "Aynısını tekrar aç" kapanmış siparişin alt bölümünde, kalemler GÜNCEL fiyatla Composer'a gelir.
- Bilgilendirme mesajı bölümü ve sipariş dışı borç tahsilatı düğmesi detayın sonunda eski biçimde duruyor; WhatsApp şablon penceresi (dilim 5 WaSheet) ve müşteri sayfasının tahsilatı gelince taşınır.
- "Konum ekle" ve adres satırı mevcut konum bölümünü pencerede açar (cihaz konumu, güncelle, adresten bul); prototipin haritalı LocSheet'i dilim 5'te.
- ✅ 2026-12-16: kuryenin iptal isteği "Teslim edemedim" başlığı ve açıklamasıyla açılır (dilim 9).

**Dilim 3a açıkları (3b–3e'de kapanır):**
- Grup başlığında "Rota sıralı" etiketi yok (sıranın oto sıralamadan mı elle mi geldiği ayrı tutulmuyor).
- ✅ 2026-12-10 (1.32.0): eski satır parçaları (`order_row.dart` `SiparisSatiri`, `order_list_parts.dart` `SiparisListesi`, `musteri_siparisleri.dart`) silindi. `siparis_arac_seridi.dart` ve `ElleBant` artık hiçbir ekranda yok, dilim 3 sonunda silinir.
- Arama bütün geçmişte en yeni 50 siparişe bakar (prototip yalnız bugünü arar).

### B.3 Siparişler ve Yeni sipariş: yeni davranışlar

Roller: prototipte "tezgâh" = kodda `operator`. Yetki alanları `repo/team_yetkileri.dart` `RolYetkileri`.

| Özellik | Prototip bileşeni | Veri kaynağı | Çevrimdışı davranış | Rol ve yetki | Test planı |
|---|---|---|---|---|---|
| ✅ Açık/Teslim/İptal sekmeleri + sayaçlar, arama (ad, tel, #kod), "Kuryesi yok / Sizde / kurye" grupları, "Hepsini ver", "N gecikmede" | OrdersScreen | Yerel Drift: `watchOrders`, `status='cancelled'`, `customers.nameFolded`, `customer_phones.phoneLast10`, `orders.code`, `assignedUserId` | Tamamen yerel | Gruplar ve "Hepsini ver" yalnız `atama` yetkisiyle; kurye kendi kapsamında; tek kişilik bayide gruplar gizli | Saf sorgu testi (sayaç, arama, gruplama) + widget testi (sekme sayaçları, boş durumlar) |
| ✅ Gecikme (45 dk): kartta "· gecikti", detayda kırmızı süre, haritada "Gecikmede" | OrderCard, OrderSheet, MapPage | `orders.occurredAt`, sabit 45 dk | Yerel, `SureTikleyici` ile tazelenir | Hepsi | Sahte saatle eşik testi |
| ✅ Tracker zaman çizelgesi | OrderSheet | Yerel `order_events` | Yerel | Hepsi; tek kişilik bayide 2 adım | Olay sırası ve saat testi |
| ✅ Detayda müşteri kartı (no, tel, adres, borç) + Ara / WhatsApp / Yol tarifi ya da Konum ekle | OrderSheet | `customer_phones`, `customer_addresses` lat/lng, `customers.balanceKurus`; eylemler `musteri_eylemleri.dart` | Ara/WA/Yol tarifi dış uygulama; adresten konum çevrimiçi, GPS yerel | Hepsi; kuryede telefon maskeleme korunur | Widget testi + `uriAcici` taklidi |
| ✅ Kurye notu (müşteri notu) ile sipariş notu ayrı etiket | OrderSheet, kontrol penceresi | `customers.note`, `orders.note` | Yerel | Hepsi | Widget testi |
| ✅ Götüren satırında kuryeyi arama | OrderSheet | `users.phone` | Dış uygulama | Patron/tezgâh | Widget testi |
| ✅ Teslim edilmiş siparişte ödeme özeti ("₺X alındı, ₺Y iskonto / borca yazıldı") | OrderSheet | Siparişe bağlı `ledger_entries` (payment, debit, discount) | Yerel | Hepsi | Kısmi / iskonto / veresiye için metin testi |
| ✅ Aynısını tekrar aç | OrderSheet | `order_lines` → Composer başlangıç sepeti | Yerel | `siparisAcma` | Composer dolu sepetle açılır, açık sipariş uyarısı yine çalışır |
| ✅ İptal nedeni çipleri (Müşteri vazgeçti / Adreste yok / Yanlış sipariş / Stok yok) | OrderSheet, OrderCard, Tracker | `cancelled` olay payload'ına `reason` + yerel önbellek kolonu: **API MINOR + şema göçü** | Outbox'a yazılır | `siparisIptal`; kurye "İptal iste" akışında kalır | Repo testi + iptal_onayi_test |
| ✅ Sipariş başına "Cihazda, internet gelince gönderilecek" ikonu | OrderCard, OrderSheet | Yerel `outbox` (`entityId`, `pending`) | Asıl hedef bu durum | Hepsi | Outbox kaydı varken görünür, ack sonrası kaybolur |
| ✅ Kuryeye ver: kurye başına "N açık sipariş · aynı semtte", "Öneri", "Ben götürürüm", toplu seçim, "Kuryeden geri al / Üzerimden al" | AssignSheet | Yerel: açık siparişler ⨝ birincil adres `region`; `repo.unassign` | Olaylar outbox'a; atama bildirimi senkronla | Yalnız `atama` | Öneri sıralaması saf fonksiyon testi; toplu atamada N `assigned` olayı; geri alma widget testi |
| ✅ Teslimde "genelde" işareti | DeliverSheet | Yerel: müşterinin teslim edilmiş siparişlerinde en sık `payment_type` | Yerel | Hepsi | Saf sorgu testi (eşitlik, hiç sipariş yok) |
| ✅ Teslimde "Farklı tutar" + Tam tutar / Borcu da kapat / Yuvarla çipleri + Sonuç kutusu ("₺A → ₺B") | DeliverSheet | `TeslimAkisi.oncekiBakiyeKurus`, `delivery_rules.dart` | Yerel | `tahsilat`; iskonto satırı yalnız `iskonto` yetkisiyle | Çip değerleri saf test; mevcut uyarı metin sözleşmeleri yeniden yazılır |
| ✅ Kaydırarak onay ("₺800 al, ₺100 borca yaz", "₺X veresiye yaz") | DeliverSheet (+ Kasa günü kapatma) | Yalnız arayüz: ortak `SipKaydirOnay` | Yerel | Hepsi | Ortak bileşen testi (sürükleme, Enter/erişilebilirlik eylemi) |
| Teslim konumu kaydı ("Konum teslimle kaydedilir, alınamazsa teslim yine geçer") | DeliverSheet | `delivered` payload'ına lat/lng: **API MINOR + göç** (doğrulanacak: payload bugün konum taşıyor mu) | Konum alınamazsa teslim yine yazılır | Hepsi | Repo testi + konum hatasında teslimin engellenmemesi |
| ✅ Composer müşteri listesi son siparişe göre + "N açık" | Composer 1 | Yerel: müşteri başına `MAX(orders.occurredAt)`, açık sayısı; 9 bin müşteride ölçülür | Yerel | `siparisAcma` | Sorgu testi + büyük veride süre ölçümü |
| ✅ Composer araması adreste de | Composer 1 | `customer_addresses.addressText` katlanmış arama | Yerel | Kurye kapsamı korunur | `MusteriAramasi` birim testi |
| ✅ Tezgâh satışı kartı (müşterisiz sipariş, kaydedince Teslim) | Composer 1 | `repo.create(customerId: null)` destekliyor | Yerel | `siparisAcma`; veresiye kilitli | Widget testi |
| ✅ Siparişle açılan yeni müşteri + "Onu seç" | Composer 1 | Müşteri kaydı sipariş kaydına ertelenir (tek işlem); `mukerrerTelefonSahibi` id döner | Yerel, tek transaction | `musteriDuzenleme` + `siparisAcma` | Mükerrer numarada "Onu seç" testi |
| ✅ "X genelde bunları alıyor" + "Son siparişi ekle" | Composer 2 | Son siparişin `order_lines`'ı + favori JSON | Yerel | `siparisAcma` | Sepete birleştirme testi |
| 🟡 Kategori çipleri ve "Çok satan" (Çok satan ✅ 1.30.0; kategori çipi dilim 8'de, ürün kategorisi alanıyla) | Composer 2 | Ürün kategorisi alanı (bkz. ProductSheet, **API MINOR + göç**); çok satan yerel `order_lines` | Yerel | — | Kategori süzgeci testi |
| ✅ Kontrol penceresinde 2×2 kurye seçimi + "N açık siparişi var" | Composer kontrol | Yerel açık sipariş sayımı | Yerel | `atama`; kurye rolünde gizli | ui_siparis_kurye_rota_test ile birlikte |
| Harita lejant çipleri, kuryeleri göster/gizle, pinle eşzamanlı kart rayı, rota bandı | MapPage | Yerel durum, atama, gecikme | Pinler motor nesnesi, zemin önbellekten | Patron/tezgâh: Kuryesiz / Kuryede / Gecikmede. Kurye: Sıradaki / Sonra / Gecikmede | `haritaTuvaliUret` dikişiyle sahte tuval testi |

Zaten VAR olduğu için B'ye yazılmayanlar: ürün yanında Düzenle (`SdxLink`), Kalanı iskonto (bugün "Kalanı borç yazma (iskonto)"), varsayılan tam tutar, kendine atama, avatarsız müşteri satırı, her zamanki ürünler, ürün notu, sipariş notu, teslimat adresi, barkod, harita çipi.

### A.5 Müşteriler (dilim 5)

Cihaz tüm sipariş ve defter geçmişini tutar (ilk eşitleme tarih sınırsız, istemcide budama yok). `orders.occurred_at` ve
`ledger_entries.occurred_at` indekssiz; aralık sorguları için indeks göçü gerekir (dilim 6–7).

| Prototip bileşeni | Uygulamadaki dosya | Durum | Veri / API değişikliği | Etkilenen testler | Kanca |
|---|---|---|---|---|---|
| CustomersScreen | `customers/customer_list_screen.dart` `CustomerListScreen`; `customer_list_sorgulari.dart` `watchCustomerRows`, `MusteriSirasi` | ✅ FARKLI – davranış değişir | Süzgeç çipleri (Borçlu, Konumsuz, Bugün eklenen, Kara liste), Toplam alacak kutusu, sıralar A–Z / Son sipariş / Borç, satırda son sipariş saati, adreste arama; "Bugün eklenen" UUIDv7 kimlikten | ui_musteri_test, ui_kara_liste_test, ui_kodlar_test, ui_kurye_kisitlari_test, ui_dilim1_test, ui_temel_test, musteri_siralama_test, musteri_turkce_arama_test, musteri_kod_arama_test, ui_kabuk_test | `#tab=customers` |
| CustomerDetail | `customers/customer_detail_screen.dart`; `customer_detail_cards.dart`; `customer_ledger.dart`; `musteri_siparisleri.dart`; `musteri_favorileri.dart`; `musteri_urun_tercihleri.dart` | ✅ FARKLI – davranış değişir | Hesap / Siparişler sekmeleri, satır satır bakiye (istemcide), ⋯ menüsü, alt çubukta "Sipariş oluştur" + "Son siparişi tekrarla" | ui_musteri_test, ui_dilim3_test, ui_musteri_detay_eylem_test, ui_musteri_yetki_kapisi_test, ui_kara_liste_test, ui_musteri_konum_test, ui_cagri_eylem_test, ui_saha_listesi_test | `#page=customer:k4` (k10 kara listede) |
| CustMenuSheet (⋯) | dağınık: düzenle ikonu, `MusteriOzelFiyatlari`, `_KonumCipi`, `MusteriTehlikeliEylemler` | ✅ FARKLI – davranış değişir | Eylemler menüde toplanır; "Müşteriyi sil" ve "Bakiye düzeltme" menüye girer (C) | ui_kara_liste_test, ui_musteri_yetki_kapisi_test | `#sheet=custMenu:k4` |
| LocSheet + MiniMap | `customers/customer_location_picker.dart` `konumSecSheet`; `konum/cihaz_konumu.dart` | ✅ FARKLI – davranış değişir | Haritaya iğne bırakma (Yandex), "Bulunduğum yeri kullan"; sahte MiniMap taşınmaz | ui_musteri_konum_test, ui_musteri_form_test | `#sheet=loc:k3`, `#sheet=loc:k1` |
| CallOutSheet | `orders/musteri_numara_secici.dart` `MusteriNumaraSecici.ara` | ✅ FARKLI – davranış değişir | Yok; 3 numaraya kadar seçim kodda kalır | ui_cagri_eylem_test, ui_musteri_detay_eylem_test | `#sheet=callout:k1` |
| WaSheet (şablon çipli WhatsApp) | `MusteriNumaraSecici.whatsapp`; `data/mesaj_sablonlari.dart`; `orders/bilgilendirme_mesaji.dart` | ✅ FARKLI – davranış değişir | Şablon seçici + düzenlenebilir metin müşteri detayında | bilgilendirme_mesajlari_test, ui_isletme_tahsilat_mesaj_test | `#sheet=wa:k1`, `#sheet=remind:k4` |
| CustomerEditSheet | `customers/customer_form_screen.dart` `musteriDuzenleSheet`; `customer_form_ops.dart` | ✅ FARKLI – davranış değişir | Gruplu düzen, İlçe + Kayıtlı ilçeler (`customer_addresses.region` kolonu duruyor), "Değişiklik yok", canlı mükerrer kontrolü | ui_musteri_form_test, ui_musteri_sesli_test | `#sheet=custEdit:k1` |
| CustomerFormSheet | `musteriEkleSheet`; `musteri_formu_eylemler.dart` | ✅ FARKLI – davranış değişir | Gruplu form, ilçe önerileri, mükerrerde "Kartı aç", kayıttan sonra detaya geçiş | ui_musteri_form_test, ui_musteri_konum_test, ui_musteri_sesli_test, ui_dilim1_test, ui_musteri_test, ui_cagri_eylem_test | `#sheet=custForm` |
| PriceSheet (Özel fiyat) | `customers/musteri_ozel_fiyatlari.dart`; `data/musteri_fiyatlari.dart` | ✅ VAR – yeniden giydir | %5/10/15/20 çipleri; "Liste fiyatına döndür" | saha_listesi_test | `#sheet=price:k4` |
| CollectSheet (Tahsilat) | `customers/customer_sheets.dart` `tahsilatSheet`, `borcTahsilatiAc` | ✅ VAR – yeniden giydir | Çipler Tamamı/100/200/500; fazla tahsilat uyarısı kalır | ui_tahsilat_ekran_test, ui_musteri_test, ui_borclular_test | `#sheet=collect:k4` |
| RemindSheet | `customers/borc_hatirlatma.dart` | ✅ VAR – yeniden giydir | Prototipte WaSheet'i borç şablonuyla açar | ui_isletme_tahsilat_mesaj_test, bilgilendirme_mesajlari_test | `#sheet=remind:k4` |
| DebtorsPage (Borçlular) | `customers/borclular_ekrani.dart`; `borclu_karti.dart`; `borclular_verisi.dart` | ✅ FARKLI – davranış değişir | Yaş kovaları (0–7 / 8–30 / 30+, sipariş bazlı kalandan), arama, üç sıralama, "N gündür", hatırlatma izi | ui_borclular_test, ui_kabuk_ana_test, yetki_matrisi_test | `#page=debtors` |
| BulkRemindSheet (Toplu hatırlatma) | yok | ✅ YOK – yeni özellik | IBAN ve şablon var; hatırlatma izi yeni | — | `#page=debtors&sheet=bulkRemind` |

### B.5 Müşteriler: yeni davranışlar

| Özellik | Prototip bileşeni | Veri kaynağı | Çevrimdışı davranış | Rol ve yetki | Test planı |
|---|---|---|---|---|---|
| Süzgeç çipleri, Toplam alacak, Son sipariş sırası, adreste arama | CustomersScreen | `balanceKurus`, `blacklistedAt`, `customer_addresses.lat`, `MAX(orders.occurredAt)`, UUIDv7 zaman damgası | Yerel | Hepsi; kurye kapsamı ve telefon maskeleme korunur | Süzgeç parametreli saf async testler; Türkçe katlamalı adres araması; büyük yazıda çip taşması |
| Son siparişi tekrarla | CustomerDetail | son siparişin `order_lines`'ı; pasif/silinmiş ürün atlanır, güncel fiyat (özel fiyat dahil) | Yerel | `siparisAcma` | Kopyalanan satırlar, atlanan ürün |
| Müşteri detayında WhatsApp şablon seçici | WaSheet | `mesaj_sablonlari.dart`, `tenant_settings.reminderTemplate` | Metin yerel, gönderimi WhatsApp | Borç şablonu `borcHatirlatma` | Şablon doldurma saf testi |
| Haritaya iğne bırakarak konum | LocSheet | `konumKaydet`, Yandex | Karolar internet ister; GPS seçeneği çevrimdışı | `musteriDuzenleme` | `haritaTuvaliUret` dikişi + koordinat testi |
| İlçe alanı + Kayıtlı ilçeler (Picks) | CustomerFormSheet, EditSheet | `customer_addresses.region` (kolon var) + farklı değerler sorgusu | Yerel | `musteriDuzenleme` | Form ve öneri sırası testi |
| Borç yaşı kovaları, arama, sıralama, "N gündür" | DebtorsPage | `borcluListesiKur` (sipariş bazlı kalan) | Yerel | `toplamBorclulariGorme` | Kova toplamı = defter toplamı |
| Hatırlatma izi ("Hatırlatma gönderildi", son hatırlatma) | DebtorsPage, BulkRemindSheet | ✅ Cihaz-yerel dosya (`hatirlatma_izi.dart`, 30 gün); müşteri yükü TAM SATIR olduğu için alan eklemek API değişikliği isterdi | Yerel, senkronlanmaz | `borcHatirlatma` | İz yazımı ve senkron gidiş-dönüş |
| Toplu hatırlatma (sırayla WhatsApp) | BulkRemindSheet | Borçlular, `iban`, `ibanOwnerName`, `reminderTemplate` | WhatsApp açılır | `borcHatirlatma` + sayfa kapısı | IBAN yoksa pasif; sahte url_launcher ile sıralı açılış |

### A.6 Kasa ve gider (dilim 6)

| Prototip bileşeni | Uygulamadaki dosya | Durum | Veri / API değişikliği | Etkilenen testler | Kanca |
|---|---|---|---|---|---|
| KasaScreen | `screens/kasa/day_end_screen.dart` `DayEndScreen`; `gun_sonu_eylemleri.dart`; `isletme/gun_ozeti_govdesi.dart`, `gun_ozeti_basligi.dart`, `gun_sonu_kartlari.dart`, `gun_kapsami.dart`, `kapanmamis_gun_banti.dart`, `gun_tahsilat_detay.dart`, `gun_veresiye_detay.dart`, `gun_urun_bolumu.dart`; repo `day_end_repository.dart`, `day_closing_repository.dart`, `cash_handover_repository.dart` | FARKLI – davranış değişir | Sekme adı "Kasa"; "Kapatmadan önce" listesi; kurye satırları + "Bir kısmını al" / "Hepsini aldım"; "Bugünün özeti" (ciro, ortalama, bekleyen, iptal, durum ve ödeme çubukları, saatlik dağılım, en çok satanlar) yeni yerel sorgular | ui_isletme_test, ui_kapanis_ucluk_test, ui_ara_tahsilat_test, ui_ara_tahsilat_iptal_test, ui_gider_test, ui_gun_arsivi_test, ui_gun_siniri_test, ui_gun_tahsilat_test, ui_iskonto_test, ui_dilim3_test, ui_dilim4_test, ui_senkron_tazeligi_test, ui_kabuk_test, ui_kabuk_ana_test | `#tab=kasa`, `#tab=kasa&role=tezgah` |
| DayStrip (gün şeridi, gün başına kasa) | `orders/siparis_tarih_seridi.dart`; `isletme/gun_takvimi.dart` `gunTakvimiAc` | FARKLI – davranış değişir | 14 günlük toplu aralık sorgusu (bugün her gün tüm defteri okuyor) + indeks göçü | ui_gun_arsivi_test, ui_ara_tahsilat_test, kapanmamis_gunler_test | `#tab=kasa` |
| ArchiveView (geçmiş gün) | `DayEndScreen` geçmiş gün kipi; `isletme/gun_arsiv_detay.dart` | FARKLI – davranış değişir | Kurye devri "Alındı/Bekliyor", ödeme çubukları | ui_gun_arsivi_test, gecmis_gun_kapatma_test, kapanmamis_gunler_test, ui_kapanis_ucluk_test | `#tab=kasa` → gün |
| PastDaySheet / PastDayList | `orders/siparis_tarih_seridi.dart` | VAR – yeniden giydir | — | ui_gun_siniri_test | Siparişler → takvim |
| CloseSheet (Günü kapat) | `isletme/gun_kapatma_sheet.dart`; `DayClosingRepository.kapat`; `isletme/kapanis_geri_alma.dart` | FARKLI – davranış değişir | Kaydırarak onay; sayım alanı ve engeller kodda kalır (bkz. D) | ui_isletme_test, ui_kapanis_ucluk_test, ui_senkron_tazeligi_test, kapanis_geri_alma_test, kapanis_butunlugu_test, gecmis_gun_kapatma_test | `#sheet=close` |
| ExpRow, KasaExpenses | `isletme/gun_gider_bolumu.dart` `GiderSatirKarti`, `GunGiderBolumu` | VAR – yeniden giydir | Kategori ikonu; "Tümü" ile Giderler sayfası | ui_gider_test | `#tab=kasa` |
| ExpDetailSheet | `isletme/gider_sheet.dart` `giderIptalOnayi` | FARKLI – davranış değişir | Ayrıntı penceresi; "Cihazda" durumu outbox'tan | ui_gider_test | `#sheet=expDetail:g1` |
| ExpensesPage (Giderler) | yok | YOK – yeni özellik | Bkz. B.6 | — | `#page=expenses` |
| ExpenseSheet (Gider ekle) | `isletme/gider_sheet.dart` `giderSheet`; `gider_akisi.dart`; `repo/gider_repository.dart` | FARKLI – davranış değişir | Kategori kayıt alanı olur (bkz. B.6), satır içi "Yeni kategori" | ui_gider_test, ui_saha_listesi_test, gider_test | `#sheet=expense` |
| PickupSheet (Ara tahsilat) | `isletme/ara_tahsilat_sheet.dart`; `repo/cash_handover_ara_tahsilat.dart` | VAR – yeniden giydir | — | ui_ara_tahsilat_test, ara_tahsilat_* | `#sheet=pickup:c1` |

### B.6 Kasa ve gider: yeni davranışlar

| Özellik | Prototip bileşeni | Veri kaynağı | Çevrimdışı davranış | Rol ve yetki | Test planı |
|---|---|---|---|---|---|
| "Kapatmadan önce" kontrol listesi ve ilerleme | KasaScreen | açık sipariş sayısı, `CashHandoverRepository.onizle`, devirler, gider sayısı | Yerel | Görme `gunSonu`; kapatma `gunuKapatma` | Görünüm modeli saf testi |
| Bugünün özeti (ciro, ortalama, bekleyen, iptal, durum/ödeme çubukları, saatlik dağılım, en çok satanlar) | KasaScreen | `orders`, `order_lines`, `ledger_entries`; ciro tanımı D'de | Yerel | `gunSonu` (kurye kendi kapsamında) | Saf toplam testleri; gün özetiyle aynı fonksiyondan |
| Kaydırarak günü kapatma | CloseSheet | `DayClosingRepository.kapat` | Outbox | Patron | Sürükleme + erişilebilirlik eylemi |
| Gün şeridinde gün başına kasa + kapanmamış noktası | DayStrip | Toplu aralık sorgusu + `kapaliGunAnahtarlari` | Yerel | `gecmisHesapArsivi` | Aralık sonucu = gün gün sonuç; süre ölçümü |
| Giderler sayfası (aralık, toplam, günlük ortalama, kategori kırılımı ve süzgeci, güne göre gruplama) | ExpensesPage, RangeBar | `ledger_entries` (`expense`, iptal eşleşmesi) | Yerel; "cihazda" outbox'tan | Bugün `sahaGideri`, geçmiş `gecmisHesapArsivi` | Aralık toplamı = gün özetleri toplamı; iptaller dışarıda |
| Gider kaydında kategori alanı + kategori sayacı | ExpenseSheet, ExpCatsPage | `ledger_entries` gider satırına kategori: **API MINOR + sunucu göçü + Drift göçü**, payload TAM SATIR; eski kayıtlar boş | Outbox | Ekleme `sahaGideri` | Göç testi; boş kategori "Diğer"e sürülmez |

### A.7 Raporlar (dilim 7)

Uygulamada rapor ekranı yok; tüm veriler cihazda. Grafik paketi yok, çubuklar elle çizilir.

| Prototip bileşeni | Uygulamadaki dosya | Durum | Veri / API değişikliği | Etkilenen testler | Kanca |
|---|---|---|---|---|---|
| ✅ ReportsPage (bento merkez) | `raporlar/raporlar_ekrani.dart` | YENİ | Bkz. B.7 | ui_raporlar_test, rapor_verisi_test | `#page=reports` |
| ✅ ReportPage satış | `raporlar/rapor_sayfasi.dart`, `rapor_govdeleri.dart` | YENİ | Bkz. B.7 | — | `#page=report:satis` |
| ✅ ReportPage ürün | `rapor_govdeleri.dart` (liste tembel kurulur) | YENİ | Bkz. B.7 | — | `#page=report:urun` |
| ✅ ReportPage kurye | `rapor_govdeleri.dart`, `rapor_satirlari.dart` | YENİ | Bkz. B.7 | — | `#page=report:kurye` |
| ✅ ReportPage müşteri | `rapor_govdeleri.dart`, `rapor_satirlari.dart` | YENİ | Bkz. B.7 | — | `#page=report:musteri` |
| ✅ ReportPage tahsilat ve veresiye | `rapor_govdeleri.dart` | YENİ | Bkz. B.7 | — | `#page=report:tahsilat` |
| ✅ RangeBar / RangeSheet | `kasa/tarih_araligi.dart` (Giderler ile ortak) | YENİ | Aralık durumu (varsayılan 7 gün) | — | `#page=reports` → Özel aralık |
| ✅ Delta / Kpi / Card / Bars | `raporlar/rapor_parcalari.dart` | YENİ | — | — | `#page=report:satis` |

### B.7 Raporlar: yeni davranışlar

Ortak: aralık sınırları TR günü (`data/tr_gun.dart`), önceki dönemle karşılaştırma (Δ%), `occurred_at` indeks göçü.
Rol: patron (`gecmisHesapArsivi` kapısı); tek kişilik bayide Kuryeler kutusu gizli. Tamamen yerel, çevrimdışı çalışır.

| Özellik | Prototip bileşeni | Veri kaynağı | Çevrimdışı davranış | Rol ve yetki | Test planı |
|---|---|---|---|---|---|
| Rapor merkezi + aralık seçici | ReportsPage, RangeBar, RangeSheet | Aralık toplamları + önceki dönem | Yerel | Patron | TR gün ↔ UTC sınırları; önceki dönem |
| Satış: Ciro, Teslim edilen, Ortalama sepet, İptal, Günlük ciro çubukları, Ödeme türleri, En iyi gün | report:satis | `orders` (delivered/cancelled, `totalKurus`, `paymentType`), iskonto satırları | Yerel | Patron | Ciro tanımı (D); kısmi ödemede veresiye kısmı `GunVeresiyeRepository` ile |
| Ürün: Satılan adet, Ürün çeşidi, ciroya göre liste | report:urun | `order_lines` ⨝ teslim edilmiş `orders` | Yerel | Patron | Aralık = gün gün `satilanUrunler` toplamı |
| Kurye: Toplam teslim, toplanan nakit, kurye başına teslim/nakit/günlük ort. | report:kurye | `deliveredByUserId`, nakit ödemelerin tahsil edeni, `users` | Yerel | Patron; tek kişilikte gizli | Atıf `siparisSahibiEsit` ile aynı |
| Müşteri: Sipariş veren, Yeni müşteri, Tekrar alan, En çok alanlar | report:musteri | teslim edilmiş `orders` müşteriye göre; yeni müşteri UUIDv7 zamanı | Yerel | Patron | Tezgâh satışı hariç; tekrar oranı |
| Tahsilat ve veresiye: Veresiyeye yazılan, Tahsil edilen, net alacak değişimi, çift çubuk, bugünkü toplam alacak | report:tahsilat | `GunVeresiyeRepository`, ödeme kayıtları, `borcDurumu` | Yerel | Patron | Sipariş bazlı net veresiye kuralı |
| Raporu paylaş | ReportPage | PDF (`pdf` + `share_plus`, F.4) | Yerel | Patron | Paylaşılan metnin içeriği |

### A.8 Yönetim ve uygulama sayfaları (dilim 8)

Kurye izni kodda **14** (`KuryeIzinleri`, `tenant_settings.courierCan*`); prototipin `PERM_KEYS`'i de 14, varsayılanlar aynı. Bayat "13" kodun kendi metinlerinde (`kurye_yetkileri_ekrani.dart:55`, `kuryeler_ekrani.dart:327`, `ui_kurye_kisisel_yetki_test.dart:77`).

| Prototip bileşeni | Uygulamadaki dosya | Durum | Veri / API değişikliği | Etkilenen testler | Kanca |
|---|---|---|---|---|---|
| ✅ BusinessPage (İşletme kimliği) | `isletme/isletme_profili_ekrani.dart` `IsletmeProfiliEkrani`, `FirmaKoduKarti` | VAR – yeniden giydir | Çalışma günleri ve dükkân konumu: `tenant_settings` alanı (JSON) + göç + **API MINOR** | ui_isletme_tahsilat_mesaj_test, isletme_kurallari_test, ui_dilim1_test | `#page=business` |
| ✅ TemplatesPage (Mesaj şablonları) | `isletme/ayarlar/mesaj_sablonlari_ekrani.dart` `MesajSablonlariEkrani`; `data/mesaj_sablonlari.dart` | VAR – yeniden giydir | "Konum isteme" türü yeni (bkz. B.8); sınırlar kodda kalır | ui_isletme_tahsilat_mesaj_test, bilgilendirme_mesajlari_test | `#page=templates` |
| ✅ TplEditSheet | `SablonDuzenleEkrani`; `isletme/hatirlatma_sablonu_alani.dart`; `isletme/whatsapp_bicim_cubugu.dart` | VAR – yeniden giydir | Tam sayfa → alt pencere; değişken sözdizimi kodda kalır | aynı | `#page=templates&sheet=tplEdit:borc` |
| ✅ ExemptPage (Muaf numaralar) | `isletme/muaf_ekrani.dart` `MuafEkrani` | VAR – yeniden giydir | Yok | ui_isletme_ayarlar_test | `#page=exempt` |
| ✅ ExpCatsPage (Gider kategorileri) | `isletme/gider_kategorileri_ekrani.dart` | VAR – yeniden giydir | "Bugün N gider" için yerel sayım | ui_isletme_ayarlar_test, ui_gider_test | `#page=expcats` |
| ✅ CallsPage (Çağrı geçmişi) | `cagri/cagri_gunlugu.dart` `CagriGunluguSayfasi`, `AramaSatiri` | FARKLI – davranış değişir | 3'lü özet, Tümü/Cevapsız/Kayıtsız, "Geri aranmayı bekliyor" (türetilir) | ui_cagri_gunlugu_test, ui_cagri_yon_test, ui_cagri_cozumleme_test | `#page=calls` |
| ✅ ProductsPage | `products/product_list_screen.dart` `ProductListScreen` | FARKLI – davranış değişir | 2 sütun kart, arama (ad/barkod), kategori çipleri, "Satışta değil", "N satıldı" (`satilanUrunler`) | ui_isletme_test, ui_dilim2_test, urun_silme_test, ui_rol_kapisi_test | `#page=products` |
| ✅ ProdPriceSheet | `products/product_form_sheet.dart` içinden fiyat | VAR – yeniden giydir | Yok (prototipte de yalnız kanca) | urun_birimi_test | `#sheet=prodPrice:p1` |
| ✅ ProductSheet | `products/product_form_sheet.dart` `urunFormuAc`; `barkod/barkod_kamera.dart` | FARKLI – davranış değişir | Kategori (6'lı, 3×2): `products.category` + göç + **API MINOR**; birim/görsel/seçenek korunur (C) | urun_silme_test, urun_birimi_test, urun_secenekleri_test, ui_dilim2_test | `#page=products&sheet=product:p1` |
| ✅ SetRow / SetToggle / SetGroup | `isletme/atomlar/kart_atomlari.dart` `AyarKarti`, `AyarSatiri`; `form_atomlari.dart` `AktifToggle`; `SipKnob` | VAR – yeniden giydir | Yok | ui_isletme_ayarlar_test | — |
| ✅ SettingsPage (tek aranabilir sayfa) (Teslimde konum al yerine sipariş kartında Konum al) | `isletme/ayarlar_ekrani.dart` `AyarlarEkrani` (4 satırlık hub) | FARKLI – davranış değişir | Arama, arayan tanıma kartı, "İlgilenmeniz gerekenler", 2×2 kısayol, 6 grup. "Tek kişilik işletme" ve "Teslimde konum al" (bkz. B.8) | ui_isletme_ayarlar_test, ui_arayan_ayari_test, ui_saha_listesi_test | `#page=settings` |
| ✅ NotifSettingsPage | `isletme/ayarlar/bildirim_ayarlari_ekrani.dart`; `bildirim/bildirim_ayar_bolumu.dart` | FARKLI – davranış değişir | 3 kategoriye gruplama (istemcide), "Yönetici" rozeti; sessiz saat aralığı düzenlenebilir kalır | ui_sessiz_saatler_test, push_test | `#page=notifset` |
| ✅ PaySettingsPage (Tahsilat) | `isletme/ayarlar/tahsilat_ayarlari_ekrani.dart`; `isletme/iban.dart` | VAR – yeniden giydir | Yok | ui_isletme_tahsilat_mesaj_test, isletme_kurallari_test | `#page=payset` |
| ✅ AboutPage (Hakkında) | `isletme/ayarlar/hakkinda_ekrani.dart` `HakkindaEkrani` | VAR – yeniden giydir | Yok; "Türkiye'deki sunucularda" cümlesi taşınır (E.2) | isletme_kurallari_test, api_surumu_test, surum_notlari_test | `#page=about` |
| ✅ CouriersPage (Kuryeler) | `isletme/kuryeler_ekrani.dart` `KuryelerEkrani`; `isletme/kurye_karti.dart` `KuryeKarti` | FARKLI – davranış değişir | 3'lü özet, durum (Sahada/Boşta/Pasif), nakit/devir; son görülme canlı konum bildiriminden; sürüm taşınmaz (E.8) | ui_isletme_ayarlar_test, ui_rol_kapisi_test, ui_kurye_kisisel_yetki_test | `#page=couriers` |
| ✅ CourierPage (kurye detayı) | yok (karta dokununca form açılıyor) | YOK – yeni özellik | Kurye kapsamlı nakit (`gun_kapsami`), elindeki siparişler, son 7 gün; "Bir kısmını al" (`araTahsilatSheet`), "Hepsini aldım" (mevcut yönetici devri) | — | `#page=courier:c1` |
| ✅ CourierFormSheet (ekleme web panelinde) | `isletme/kurye_formu.dart` `kuryeFormuAc` (yalnız düzenleme) | VAR – yeniden giydir | Mobilden kurye ekleme bekleyen karar (bkz. E) | isletme_kurallari_test, ui_saha_listesi_test | `#page=couriers&sheet=courierForm:c1` |
| ✅ PermGroup | `isletme/atomlar/yetki_atomlari.dart` `YetkiKategoriKarti` | VAR – yeniden giydir | Yok | ui_kurye_kisisel_yetki_test | — |
| ✅ PermsPage, tüm kuryeler | `isletme/kurye_yetkileri_ekrani.dart` `KuryeYetkileriEkrani`, `_HizliSablonlar` | FARKLI – davranış değişir | 4 şablon (Önerilen, Tam yetki, Kısıtlı saha, Yalnız teslimat), X/14 halkası, gruplar; yazma `kuryeIzinleriKaydet` | kurye_yetkileri_test, yetki_matrisi_test, ui_kurye_kisitlari_test, ui_rol_kapisi_test | `#page=perms` |
| ✅ PermsPage, kişi kipi | `isletme/kurye_kisisel_yetkiler.dart` `KisiselYetkiGovdesi`, `UcDurumSecim` | VAR – yeniden giydir | 3 durumlu seçici → anahtar + "Özel" rozeti + "varsayılana dön" | kurye_kisisel_yetki_test, ui_kurye_kisisel_yetki_test | `#page=perms:c1` |
| ✅ AccountPage (Hesap ve cihazlar) | `isletme/ayarlar/hesap_ekrani.dart` `HesapEkrani`; `ayarlar/cihazlar_ekrani.dart` | FARKLI – davranış değişir | Abonelik bölümü TAŞINMAZ; ekip cihazları ve uzaktan oturum kapatma yok (E.8) | cihazlar_test, ui_isletme_ayarlar_test, isletme_kurallari_test | `#page=account` |
| ✅ SessionSheet (Oturumunuzun süresi doldu) | `main.dart` `_oturumKapandi` (doğrudan giriş ekranı) | FARKLI – davranış değişir | Outbox sayısı var | sync_dayaniklilik_test, oturum_dusurme_test | `#sheet=session` |
| ✅ HelpPage (Yardım) (destek kartı yok) | `rehber/nasil_yapilir_ekrani.dart` `NasilYapilirEkrani`; `rehber/rehber_nasil.dart` | FARKLI – davranış değişir | Kategori alanı, kategori çipleri, destek kartı; "Bana göster" ilgili sayfayı açar | rehber_test, ui_rehber_test | `#page=help` |

### B.8 Yönetim: yeni davranışlar

| Özellik | Prototip bileşeni | Veri kaynağı | Çevrimdışı davranış | Rol ve yetki | Test planı |
|---|---|---|---|---|---|
| ✅ Ürün ızgarası: 2 sütun, arama (ad/barkod), kategori çipleri, "Satışta değil", "N satıldı", boş katalog hızlı çipleri | ProductsPage | `products` + `satilanUrunler` | Yerel | `urunYonetimi` | Süzgeç ve arama; silinmiş ürün gizli; sayaç |
| ✅ Ürün kategorisi (Su, Tüp, İçecek, Gıda, Temizlik, Ekipman) | ProductSheet, ProductsPage, Composer | `products.category` + göç + **API MINOR** + senkron TAM SATIR | Outbox | `urunYonetimi` | Göç testi; kategorisiz eski kayıt "Diğer/Gıda" değil boş görünür; seçim |
| ✅ Ürün formunda "Bugün N satıldı, M açık siparişte" + silmede açık sipariş notu | ProductSheet | `order_lines` | Yerel | `urunYonetimi` | Sayaçlar; silme geçmişi bozmaz (urun_silme_test) |
| ✅ Ayarlar tek sayfa: arama, arayan tanıma durumu, "İlgilenmeniz gerekenler", 2×2 kısayol | SettingsPage | Pil izni, `tenant_settings.iban` | Yerel | Gruplar role göre süzülür | Arama eşleşmesi; boş arama; dikkat maddeleri |
| ✅ "Tek kişilik işletme" anahtarı | SettingsPage | `tenant_settings` JSON alanı + **API MINOR** (bugün `atamaHedefiVar`dan türüyor; anahtar türetilen değeri ezer) | Outbox | Patron | Kurye adımları gizlenir |
| ✅ "Teslimde konum al" anahtarı (yerine sipariş kartında Konum al hapı) | SettingsPage | Cihaz-yerel tercih (`tutamac_deposu` deseni) | Yerel | Herkes | Kapalıyken teslim konumsuz yazılır |
| ✅ Kategorili bildirim tercihleri + "Yönetici" rozeti | NotifSettingsPage | `BildirimKategori` | Yerel | Kuryede `yalnizYonetici` gizli | Gruplama; kuryede gizleme |
| ✅ Çalışma günleri + dükkân konumu "Güncelle" | BusinessPage | `tenant_settings` JSON + **API MINOR** | Outbox | Patron | Doğrulama; haritada dükkân pini |
| ✅ 4. şablon "Yalnız teslimat", etkin şablon işareti, X/14 halkası | PermsPage | `tenant_settings` | Outbox (LWW) | Patron | Her şablonun 14 alanı; etkin şablon tespiti |
| ✅ Kuryeler özet şeridi + zengin kart | CouriersPage | users + orders + handovers; son görülme `courier_locations` (canlı konum) | Son görülme çevrimiçi, gerisi yerel | Patron (+tezgâh `YoneticiKapisi`) | Durum hesabı; son görülme |
| ✅ Kurye detay sayfası | CourierPage | `gun_kapsami`, `araTahsilatSheet`, `gunKapatmaSheet`, arşiv | Yerel; devir outbox'a | Patron (`gunuKapatma`) | Nakit dökümü; düğmelerin koşulu |
| ✅ "Konum isteme" mesaj türü | TemplatesPage | `kMesajTurleri` | Outbox | Patron | Yalnız konumsuz müşteride sunulur |
| ✅ Çağrı özeti (Gelen/Cevapsız/Siparişe dönen %), süzgeçler, "Geri aranmayı bekliyor", satır eylemleri | CallsPage | `call_logs` (`related_order_id`, `direction`) | Yerel | `cagriGunlugu` | Oran; geri arama eşleşmesi; muaf dışlanır |
| ✅ Yardım: kategori, akordeon, destek kartı, "Bana göster" (destek kartı yok) | HelpPage | `NasilYapilir` + kategori alanı | Yerel | Kurye kendi kitlesini görür | Süzgeç; arama sayısı |
| ✅ "Oturum süresi doldu" penceresi (bekleyen kayıt sayısıyla) | SessionSheet | outbox sayısı | Yerel | Herkes | 401'de pencere; veri silinmez |

### A.9 Kurye görünümü (dilim 9)

| Prototip bileşeni | Uygulamadaki dosya | Durum | Veri / API değişikliği | Etkilenen testler | Kanca |
|---|---|---|---|---|---|
| ✅ CourierShell (2 sekme: Teslimatlar rozetli / Kasam; FAB `siparisAcma` ile) | `screens/shell/home_shell.dart` `HomeShell`; `shell/alt_nav.dart` `SipAltNav` (kurye bugün 5 yuvalı kabukta) | FARKLI – davranış değişir | Yok; rol dalı kabukta | ui_kabuk_test, ui_kabuk_ana_test, kurye_sayac_test, ui_kurye_kisitlari_test, ui_rol_kapisi_test | `#role=kurye` |
| ✅ CourierHome (Teslim edilecek, Üstümdeki nakit, Sıradaki, Sonra, Bugün teslim ettiklerin) | `screens/ana_ekran/ana_ekran.dart` `AnaEkran(kuryeMi)`; `shell/ana_bento.dart`; `orders/order_list_screen.dart` | FARKLI – davranış değişir | "Üstümdeki nakit" = nakit − ara tahsilat − gider (`CashHandoverRepository` önizlemesi) | ui_kabuk_ana_test, kurye_sayac_test, ui_siparis_kurye_rota_test | `#role=kurye` |
| ✅ CourierOrderSheet | `orders/order_detail_screen.dart` `SiparisDetayGovde`; `orders/iptal_onayi.dart` | FARKLI – davranış değişir | "Önce bunu" = `sort_index` başa alma (kurye kendi kapsamında yazabiliyor mu doğrulanacak) | ui_siparis_teslim_test, ui_siparis_test, ui_dilim4_test, iptal_onayi_test | `#role=kurye&sheet=cOrder:o2` |
| ✅ CancelReqSheet (Teslim edemedim) | `orders/iptal_onayi.dart`; `repo/order_repository_iptal.dart` `iptalTalepEt` | FARKLI – davranış değişir | Olay şeması var (`cancel_requested`, `reason`); 4 çip zorunlu, istemcide | iptal_onayi_test | `#role=kurye&sheet=cancelReq:o2` |
| ✅ CourierCash (Kasam) | `screens/kasa/day_end_screen.dart` `DayEndScreen` (kurye kapsamı); `isletme/gun_ozeti_govdesi.dart` | FARKLI – davranış değişir | Kurye kendi devrini yazmaz (bkz. D); kaydırma yerine "Gün sonunda devret" bilgisi | ui_gun_tahsilat_test, ui_gider_test, ara_tahsilat_devir_test, ui_ara_tahsilat_test, ui_gun_siniri_test | `#role=kurye` → Kasam |
| ✅ CourierMenuSheet | `shell/cekmece.dart` `SipCekmece` | VAR – yeniden giydir | Kuryede çekmece yerine alt pencere | ui_kabuk_test | `#role=kurye&sheet=cMenu` |
| ✅ Kurye haritası (Teslimatlarım: Sıradaki/Sonra/Gecikmede) | `orders/siparis_harita.dart` (kurye kendi atamalarını görür, 2026-09-29/4) | VAR – yeniden giydir | Yok | ui_siparis_harita_*_test | `#page=map&role=kurye` |

### B.9 Kurye: yeni davranışlar

| Özellik | Prototip bileşeni | Veri kaynağı | Çevrimdışı davranış | Rol ve yetki | Test planı |
|---|---|---|---|---|---|
| ✅ Kurye 2 sekmeli kabuk | CourierShell | `watchAcikSiparisSayisi` (kurye kapsamı) | Yerel | Yalnız kurye; FAB `siparisAcma` | Kuryede 2 sekme + FAB kapısı; diğer rollerde 4 sekme |
| ✅ "Sıradaki" kartı + "Sonra" numaralı liste + katlanır "Bugün teslim ettiklerin" | CourierHome | Kurye kapsamlı `orders`, `sort_index` | Yerel; teslim outbox'a | Kurye | Sıra `sort_index`'e uyar; boş durum; gecikme |
| ✅ "Teslim edilecek" ve "Üstümdeki nakit" kutuları | CourierHome | açık siparişler; `CashHandoverRepository` önizlemesi | Yerel | Kurye (nakit `tahsilat`) | Devir sonrası 0 |
| ✅ "Önce bunu" ve "Sırayı düzenle" | CourierOrderSheet, CourierHome | `sort_index` | Outbox | Kurye kendi kapsamında | Başa alma olayı |
| ✅ İptal gerekçesi çipleri (zorunlu) + "İptal istendi" rozeti | CancelReqSheet, CourierHome | `iptalTalebiCoz` | Outbox | Kurye ister, patron/tezgâh onaylar | Çip seçilmeden pasif; rozet; ret sonrası dönüş |
| ✅ Kasam: nakit kartı, ödeme dökümü, saha giderleri | CourierCash | kurye kapsamlı gün özeti | Yerel | Kurye | Döküm = gün özeti kurye kapsamı |

### A.10 Giriş, ilk açılış, abonelik, uyarılar, çağrı ekranı (dilim 10)

| Prototip bileşeni | Uygulamadaki dosya | Durum | Veri / API değişikliği | Etkilenen testler | Kanca |
|---|---|---|---|---|---|
| ✅ BrandMark | `screens/giris/login_screen.dart` `_Marka`; `sihirbaz/sihirbaz_parcalari.dart` `SihirbazLogo` | VAR – yeniden giydir | Yok | ui_dilim1_test, giris_hatirla_ve_parola_test | Senaryo "İlk açılış" |
| ✅ LoginScreen | `screens/giris/login_screen.dart` `LoginScreen`, `girisHatalari` | VAR – yeniden giydir | Yok; sunucunun nötr hata metni korunur, tek hata kutusunda gösterilir | ui_dilim1_test, giris_hatirla_ve_parola_test, oturum_dusurme_test, ui_kabuk_test | Senaryo "İlk açılış" |
| ✅ ForgotSheet (Parolamı unuttum) | `screens/giris/parola_kurtarma_sheet.dart` `parolaKurtarmaAc` | FARKLI – davranış değişir | İstekten sonra iki yol kartı (herkese aynı, hesap varlığı sızmaz); pasif düğme 3+3 karakter; "Girişe dön" | ui_parola_kurtarma_test | Giriş → Parolamı unuttum |
| ✅ PermWizard (izin sihirbazı) | `sihirbaz/izin_sihirbazi.dart` `IzinSihirbazi`; `izin_adimlari.dart`; `sihirbaz_parcalari.dart`; `main.dart` | FARKLI – davranış değişir | Sihirbaz rolü alır: kurye 3 adım (Bildirim, Konum, Pil); konum adımı `konum/cihaz_konumu.dart`; zorunlu adım "Yine de devam et" ile geçilir; sahte sistem diyaloğu taşınmaz | ui_kabuk_test, ui_sihirbaz_pil_test, isletme_kurallari_test | Senaryo "İlk açılış" |
| ✅ LockedScreen (Yalnızca görüntüleme) | `subscription/subscription_locked_screen.dart` `SubscriptionLockedScreen`; `subscription_state.dart`; `home_shell_govde.dart` | FARKLI – davranış değişir | "Kayıtları görüntüle" ile salt okunur uygulama + sabit "Abonelik sona erdi" kapsülü (`onKayitlar` kabukta bağlanır). "Aboneliği yenile" TAŞINMAZ | subscription_state_test + "Aboneliğiniz sona erdi" geçen 9 test | Senaryo "Abonelik bitti" |
| SubscribeFlow, SubscribeSheet | yok, bilinçli | YOK – **TAŞINMAZ** (mağaza kuralı, bkz. D) | — | mağaza kelime taraması testleri | `#sheet=subscribe` |
| ✅ SyncingScreen (ilk indirme) | `sync/indirme_ilerlemesi.dart` `IndirmeIlerlemesi` (yalnız Ayarlar'da) | YOK – yeni özellik | Tür kırılımı (Müşteriler/Ürünler/Siparişler/Defter) için `sync/sync_cekme.dart` sayaçları | indirme_ilerlemesi_test, ilk_indirme_kaldigi_yerden_test | Giriş → sihirbaz → indirme |
| ✅ Bands: güncelleme kapsülü | `guncelleme/guncelleme_banti.dart` `GuncellemeBanti` | VAR – yeniden giydir | "Sonra" (X) kapatma | guncelleme_banti_test, push_test | Senaryo "Güncelleme" |
| ✅ Bands: uyarı kapsülü | `theme/components/states.dart` `SipCevrimdisiBant`; `home_shell_durum.dart`; `home_shell_govde.dart` `_GraceBandi`; `home_shell.dart` | FARKLI – davranış değişir | Tam genişlik bant yerine tek satır kapsül; dokununca AlertSheet | ui_temel_test, ui_bekleyen_bant_test, sync_karantina_test, sync_dayaniklilik_test | Senaryo "Uyarı" |
| ✅ AlertSheet (offline / karantina / abonelik) | yok (metinlerin çoğu `bildirim/kurallar/durum_kurallari.dart`'ta) | YOK – yeni özellik | Karantina kayıt ayrıntısı outbox'tan okunur; "Şimdi dene" `SyncService.syncNow` | bildirim_durum_kurallari_test, karantina_yeniden_deneme_test | `#sheet=alert:offline` / `:karantina` / `:abonelik` |
| ✅ PushBanner (uygulama içi bildirim kartı) | `bildirim/push/push_servisi.dart` `onPlandaMesaj` (bugün sistem bildirimi) | FARKLI – davranış değişir | Uygulama açıkken üstten kart, 6 sn, dokununca hedef; `BildirimKutusu` var | push_test, bildirim_kutusu_test | Senaryo "Bildirim" |
| ✅ InboxPage (Bildirimler) | `screens/bildirim/bildirimler_ekrani.dart` `BildirimlerEkrani`; `repo/bildirim_kutusu.dart` | VAR – yeniden giydir | Bugün/Dün grupları, "Okundu say", "Bildirim ayarları" | bildirim_kutusu_test | `#page=inbox` |
| ✅ NotesPage (Yenilikler) | `isletme/surum_notlari_ekrani.dart` `SurumNotlariEkrani`; `guncelleme/surum_notlari.dart` | VAR – yeniden giydir | Yok; veri uygulamanın `kSurumNotlari`'ndan | surum_notlari_test | `#page=notes` |
| ✅ CallScreen (gelen arama ekranı) | `cagri/cagri_karti.dart` `CagriKarti`; `cagri_karti_baslik.dart`; `cagri_karti_govde.dart`; `cagri_model.dart` `CagriKisi`; `home_shell_cagri.dart`; native `android/.../CallerCard.kt`, `CallerCardViews.kt`, `CallerOverlay.kt` | FARKLI – davranış değişir | `CagriKisi` genişler: açık sipariş + kurye + telefonu, son ödeme, her zamanki kalemler + özel fiyat, son 3 hareket, bugünkü arama sayısı, kara liste. Yerli kart görsel uyarlanır, zengin bölümler süre ölçümüne bağlı (F.5) | ui_cagri_test, ui_cagri_eylem_test, ui_cagri_yon_test, ui_cagri_kart_bosluk_test, ui_isletme_ayarlar_test + `:app:compileSahaReleaseKotlin` | Senaryo "Kayıtlı müşteri arıyor" / "Siparişini soruyor" / "Yeni numara arıyor" |

### B.10 Giriş, uyarılar, çağrı: yeni davranışlar

| Özellik | Prototip bileşeni | Veri kaynağı | Çevrimdışı davranış | Rol ve yetki | Test planı |
|---|---|---|---|---|---|
| ✅ SyncSheet + bulut düğmesi (yeşil/sarı/kırmızı nokta) | SyncSheet, SyncButton | `watchBekleyenSayisi`, `SenkronTazeligi` | Asıl çevrimdışı yüzeyi | Hepsi | Üç durumda ikon, nokta, metin; bekleyen sayısı canlı |
| ✅ AlertSheet + tek satır uyarı kapsülü | AlertSheet, Bands | Offline 2 gün eşiği `kSenkronUyariGunu`; karantina `watchKarantinaSayisi` + outbox ayrıntısı; abonelik `AccessLevel` | Offline sheet çevrimdışı açılır | Hepsi; abonelik metni nötr | Her tür için metin; "Şimdi dene" senkronu tetikler |
| ✅ Güncelleme kapsülünde "Sonra" | Bands | `GuncellemeServisi` içinde kapatma damgası (yapım numarası başına) | — | Hepsi (saha kanalı) | Kapatılan sürüm aynı yapımda geri gelmez, yeni yapımda gelir |
| ✅ Uygulama içi bildirim kartı | PushBanner | `BildirimKutusu` + ön plan mesajı | Yerel kurallar çevrimdışı da üretir | Türüne göre (`yalnizYonetici`) | 6 sn kapanır; dokununca hedef + okundu; tercih kapalıysa yalnız kutuya |
| ✅ Çağrı ekranında açık sipariş + "Kuryeyi ara" | CallScreen | sipariş, atama, `users.phone` | Yerel | Hepsi | Kuryesiz / kuryede / sizde |
| ✅ "Her zamanki siparişi" + "Aynısını gönder" (tek dokunuşla sipariş) | CallScreen | son siparişin kalemleri + özel fiyat (`customer_urun_tercihi.dart`) | Yerel yazım | `siparisAcma` | Özel fiyat taşınır; pasif/silinmiş ürün atlanır |
| ~~Çağrı ekranında son 3 hesap hareketi ve son ödeme~~ kaldırıldı (kullanıcı kararı 2026-12-17) | CallScreen | — | — | — | — |
| ✅ "Kişisel numara, bir daha gösterme" | CallScreen | `exempt_number_repository.dart` | Yerel | **Yalnız patron** (`muafTelefonYonetimi`) | Tezgâhta gizli; muaf numarada kart açılmaz |
| ✅ "Bugün N. araması", "Kara listede" rozeti | CallScreen | `call_logs`, `customers.blacklistedAt` | Yerel | Hepsi | TR gün sınırı |
| ✅ İlk indirme ekranı (tür kırılımlı) | SyncingScreen | `IndirmeIlerlemesi` + tür sayaçları | İnternet yoksa hata + yeniden dene | Hepsi | Toplam bilinmiyorsa belirsiz çubuk; yarıda kalınca kaldığı yerden |
| ✅ Kurye izin seti (Bildirim zorunlu, Konum, Pil) | PermWizard | `cihaz_konumu.dart` | — | Kurye | Kuryede test adımı yok; konum reddi geçilebilir |
| ✅ Kilitliyken "Kayıtları görüntüle" ile salt okunur gezinti | LockedScreen | `AccessLevel` | Yerel | Hepsi | Salt okunurda yazma düğmeleri kapalı, kapsül kapatılamaz |

---

## C. Uygulamada olup prototipte olmayan yüzeyler (dilim 11; yalnız görsel uyarlama)

Kaynak: `lib/screens`, `lib/rehber`, `lib/phase0` taraması + A tablolarında geçmeyen dosyalar. Görevdeki aday listesinden
prototipte karşılığı çıkanlar A'ya alındı: Sürüm notları → NotesPage (A.10), IBAN → PaySettingsPage (A.8), WhatsApp biçim
çubuğu → TplEditSheet (A.8), kuryeye özel yetkiler → PermsPage kişi kipi (A.8), iptal onayı → OrderSheet iptal kutusu (A.3),
karantina → AlertSheet (A.10), müşteri konum seçici → LocSheet (A.5), oto sıralama → MapPage (A.3).

| Uygulama yüzeyi | Dosya | Giydirileceği prototip dili | Etkilenen testler |
|---|---|---|---|
| ✅ Gün arşivi detayları: tahsilat, veresiye, ürün | `isletme/gun_tahsilat_detay.dart`, `gun_veresiye_detay.dart`, `gun_arsiv_detay.dart`, `gun_urun_bolumu.dart`, `gun_arsivi.dart` | Sheet + FGroup satırları + ExpRow dili | ui_gun_tahsilat_test, gun_tahsilat_detay_test, ui_gun_arsivi_test |
| ✅ Sipariş kodu ayarı (satırda müşteri kodu mu sipariş kodu mu) | `isletme/siparis_kodu_ayari.dart` `SiparisKoduSatiri` | SettingsPage "İşletme" grubu, SetRow + iki seçenekli Picks | ui_kodlar_test |
| ✅ Kasa kapsam seçici (Tümü / Kendi / Elemanlar / kişi) | `isletme/gun_kapsami.dart` `GunKapsamSecici` | Kasa başlığı altında Chip satırı | ui_gun_tahsilat_test, ui_ara_tahsilat_test |
| ✅ Kapanışta sayım alanı ve fark | `isletme/gun_kapatma_sheet.dart` | CloseSheet içinde Amount + Sonuç kutusu dili | ui_kapanis_ucluk_test, kapanis_butunlugu_test |
| ✅ Kapanışı geri alma (yönetici parolası) | `isletme/kapanis_geri_alma.dart` | Sheet + FRow parola + coral Pill | kapanis_geri_alma_test |
| ✅ Kapanmamış gün bandı + geçmiş günü kapatma | `isletme/kapanmamis_gun_banti.dart`, `repo/kapanmamis_gunler.dart` | Uyarı kapsülü + ArchiveView | kapanmamis_gunler_test, gecmis_gun_kapatma_test |
| ✅ Sunucuya son ulaşma şeridi (kurye kapanışı, ara tahsilat) | `isletme/senkron_seridi.dart` `SenkronTazeligiSeridi` | FGroup notu dili | ui_senkron_tazeligi_test |
| ✅ Abonelik lütuf bandı (7 gün) | `home_shell_govde.dart` `_GraceBandi` | Uyarı kapsülü (nötr metin) | ui_kabuk_test |
| ✅ Bekleyen / oturum / sunucuya ulaşılamıyor / kalıcı hata bantları | `theme/components/states.dart` `SipBantTuru` | Uyarı kapsülü + AlertSheet; metinler koddan | ui_temel_test, ui_bekleyen_bant_test, sync_dayaniklilik_test |
| ✅ Kara liste rozeti ve sert engel | `customers/kara_liste.dart`; `orders/siparis_kapisi.dart` | Badge "Kara listede" + GuardSheet dili | ui_kara_liste_test |
| ✅ Müşteriyi sil, Bakiye düzeltme (telafi kaydı) | `customers/customer_detail_cards.dart` `MusteriTehlikeliEylemler`; `customer_sheets.dart` | CustMenuSheet satırları + onay Sheet + Amount | ui_dilim3_test, ui_musteri_yetki_kapisi_test |
| ✅ Müşteri favorileri ve ürün tercihleri | `customers/musteri_favorileri.dart`, `musteri_urun_tercihleri.dart` | CustomerDetail içinde FGroup + Chip | favori_ve_satir_notu_test |
| ✅ Konum adayları (Google / Yandex etiketli) | `customers/customer_location_picker.dart` `AdaySatiri` | LocSheet içinde FGroup satırları | ui_musteri_konum_test |
| ✅ Sipariş detayında Bilgilendirme mesajı, Tahsilat al, Geçmiş siparişler, Müşteriyi düzenle | `orders/bilgilendirme_mesaji.dart`; `order_detail_eylemler.dart`; `order_detail_parts.dart` `GecmisBolumu` | WaSheet, CollectSheet, FGroup dili | bilgilendirme_mesajlari_test, ui_tahsilat_ekran_test |
| ✅ Sepet satırı iskontosu | `orders/iskonto_sheet.dart` | Sheet + Amount + Picks | ui_iskonto_test |
| ✅ Ürün seçenek seçici, serbest satır | `orders/urun_secenek_secici.dart`; `orders/order_parts.dart` | Sheet + Chip + Stepper | urun_secenekleri_test, ui_pos_katalog_test |
| ✅ Ürün formunda görsel, birim, seçenek/ek ücret alanları | `products/product_form_sheet.dart` `_GorselAlani`; `products/birimler.dart`; `products/urun_secenek_alani.dart` | ProductSheet FGroup/FRow + "İçindekiler" dili | urun_birimi_test, urun_secenekleri_test, ui_dilim2_test |
| ✅ Hazırlanan ürün ayarı ve kapatma onayı | `isletme/hazirlanan_urun_ayari.dart` | SetToggle + onay Sheet | ui_isletme_ayarlar_test |
| ✅ Barkod kamera (fener, elle giriş) | `barkod/barkod_kamera.dart` | Tam ekran kamera, glass çipler + Round düğmeler, elle giriş Sheet | ui_barkod_fener_test, ui_dilim2_test |
| ✅ Haritada canlı kurye katmanı, gerçek yol çizgisi, pin özet penceresi, konumsuz bandı | `orders/harita_kurye_katmani.dart`, `harita_yol_cizgisi.dart`, `siparis_harita_ozet.dart`, `harita_isaretler.dart` | MapPage kurye işaretçisi, rota bandı, alt kart rayı, kapsül | ui_kurye_konumu_test, ui_siparis_harita_yol_test, ui_siparis_harita_test |
| ✅ İşletme ayarları ara sayfası | `isletme/ayarlar/isletme_ayarlari_ekrani.dart` | SettingsPage "İşletme" grubuna katlanır | ui_isletme_ayarlar_test, ui_isletme_tahsilat_mesaj_test |
| ✅ Uygulama ayarları (görünüm, arayan tanıma, rehber, veriyi baştan indir) | `isletme/ayarlar/uygulama_ayarlari_ekrani.dart`; `cagri/arayan_tanima_ayari.dart` | SettingsPage "Uygulama" grubu + indirme Sheet'i | ui_isletme_ayarlar_test, ui_arayan_ayari_test |
| ✅ Bildirim izni satırı, anlık bildirim durumu, üstte gösterim ölçümü ("Bildirimi dene" kaldırılır, E.9) | `bildirim/bildirim_ayar_bolumu.dart` | NotifSettingsPage SetGroup + SetRow | ui_sessiz_saatler_test, push_test, heads_up_olcumu_test |
| ✅ Cihazlar sayfası, hesap kimlik satırları | `isletme/ayarlar/cihazlar_ekrani.dart`; `hesap_ekrani.dart` | AccountPage "Bu cihaz" kartı + koyu kimlik kartı (ekip listesi yok, E.8) | cihazlar_test, ui_isletme_ayarlar_test |
| ✅ Yetki matrisi kartı (Kuryeler sayfasında) | `isletme/kuryeler_ekrani.dart` `_YetkiMatrisiHeroKarti` | Kuryeler sayfasında SetRow "Kurye yetkileri" | ui_isletme_ayarlar_test, ui_kurye_kisisel_yetki_test |
| ✅ Rol kapısı kapalı ekranı | `isletme/atomlar/rol_kapisi.dart` `YoneticiKapisi` | Empty bileşeni | ui_rol_kapisi_test |
| ✅ Muaf ve gider kategorisi silme onayları | `isletme/muaf_ekrani.dart`, `gider_kategorileri_ekrani.dart` | TplEditSheet silme onayı dili | ui_isletme_ayarlar_test |
| ✅ Bildirim kutusunda Temizle ve kaydırarak silme | `screens/bildirim/bildirimler_ekrani.dart` | InboxPage satır dili | bildirim_kutusu_test |
| ✅ Rehber turları (spot + balon) | `rehber/rehber_sahne.dart`, `rehber_balon.dart`, `rehber_spot.dart`, `rehber_turlari*.dart` | Balon: ink kart + butter düğme (lift gölge); spot perde ink/40 | rehber_test, ui_rehber_test |
| ✅ Ortak form ve kart atomları | `isletme/atomlar/form_atomlari.dart`, `kart_atomlari.dart`, `isletme/isletme_atomlari.dart` | FRow / FToggle / SetRow / Pill (0.3'teki sınıflara indirgenir) | ui_isletme_*, ui_gider_test |
| ✅ Geliştirici ölçüm ekranları (yalnız geliştirme derlemesi) | `phase0/phase0_screen.dart`, `phase0_kartlar.dart`, `phase0_test_karti.dart`, `setup_wizard.dart` | Jeton değişimiyle kendiliğinden geçer; ayrıca giydirilmez | ui_olcu_test |

**Dilim 11 denetimi (2026-12-16):** her satırın dosyası eski kalıplara tarandı (Material varsayılan diyaloğu/listesi/düğmesi, elle renk ve stil, çıplak bottom sheet, prototip paletinde olmayan `accentSoft`/`warn`/`warnSoft`). Kalıp çıkan 13 dosya prototip tonlarına çevrildi: vurgu zemini `butter`, nötr düğme zemini `surface2` (`bg-line/.06`), uyarı yazısı `danger` (`text-coral`), nötr bilgi `muted` (`text-sub`); rehber balonu mürekkep kart + tereyağı düğme oldu, barkod feneri açıkken tereyağı, rol kapısı ortak `SipBosDurum`. Diğer satırlar zaten ortak bileşenlerle (sipSheet, FGroup/FRow, Amount, AyarSatiri, Empty, uyarı kapsülü) çiziliyor; tahsilat/veresiye/ürün ayrıntı dosyaları, işletme ayarları ara sayfası ve yetki matrisi kartı önceki dilimlerde kalktı. **Eski ton turu (2026-12-16):** A yüzeylerinde kalan `accentSoft`/`warn` kullanımları prototipteki karşılıklarıyla tek tek eşlendi: POS karosu (Ekle beyaz, adet şeridi `Stepper` gibi mürekkep + tereyağı artı, barkod `Round kind=ink`, görselsiz ürün `sky`), seçenek satırı ve müşteri çipi seçili `bg-ink`, çağrı satırında giden/gelen nötr daire, iptal talebi `bg-coral/10`, satır notu `bg-butter/60`, takvimde kapatılmamış gün mercan, ürün kategorileri tek ton (`CATS` hepsi `sky`), konum hapı ve süre hapı nötr, dükkân konumu ve şablon hapları prototip haplarıyla aynı, `SipNotTuru.uyari` ikonu mürekkep. Kalan: `app_theme` Material eşlemesi (`accentSoft` açık temada `butter/40` değeridir) ve `accent` (açık temada `ink` ile aynı).

---

## D. Çelişkiler ve kararlar

Kural: görünüm, metin, akış → prototip; iş kuralı, para ve veri doğruluğu, mağaza ve KVKK → kod ve BRIEF.
Uygulanan her karar dilim kapanışında DECISIONS.md'nin sonuna tek satır olarak yazılır.

**Kabuk ve tasarım dili**
1. Sekmeler Bugün · Sipariş · Müşteri · Kasa, FAB sağda. "Gün Özeti" adı (2026-08-06) "Kasa" olur; `gunSonu` enum anahtarı sözleşme olarak kalır. → prototip
2. Mor `accent` ve "gölge yok" kuralı kalkar; ink + butter, soft/lift gölge. Koyu tema korunur, yeni jetonlardan türetilir. → prototip
3. Çekmece açık zemin, aktif sayfa vurgusu geri gelir (2026-08-13'te kaldırılmıştı). Koyu tema ve arayan tanıma anahtarları Ayarlar'a taşınır; destek satırı yalnız numara tanımlıysa görünür (F.2), Çıkış Hesap'ta. → prototip
4. Tezgâh görünürlüğü: prototipin `BOSS_ONLY` listesi değil, koddaki `RolYetkileri` belirler (iş kuralı). Çekmece satırları yetki matrisinden süzülür. → kod
5. Kurye ayrı kabuk alır (Teslimatlar / Kasam, menü alt pencere); 2026-07-26 "kurye aynı kabuk" kararı değişir. → prototip
6. Para biçimi `₺1.234` (önekli); kuruş sıfır değilse `₺1.234,50`. Kuruş hiçbir yerde kaybolmaz. Tutar girişindeki tam lira/kuruş kuralları ekran ekran kodda kalır. → görünüm prototip, veri kod
7. Prototipin süs animasyonları taşınmaz; yalnız işlevsel geçişler (liste F.3). → kullanıcı kararı
8. Prototipteki "13 izin" bayat değil (prototip de 14); bayat "13" kodun kendi metinlerinde, 14'e düzeltilir. → kod

**Bugün**
9. "Ekip Çağrıları" düğmesi, saate göre selam, "Son aktivite", "Sürüm güncel" çipi kalkar; çağrılara çekmeceden "Çağrı geçmişi" ile gidilir. → prototip
10. Ciro tanımı: seçilen günde teslim edilen siparişlerin tutarı eksi kapıda iskonto; veresiye dahil, iptal hariç. Tahsilattan ayrı bir metriktir. Bugün, Kasa ve Raporlar aynı fonksiyonu kullanır. → yeni kural (kod)
11. Gecikme eşiği sabit 45 dk, ayar yok. → prototip
12. Hoş geldin metni cinsiyetsiz ("Hoş geldiniz, {ad}"); cinsiyet verisi yok. → kod
13. "Sunucu" sözcüğü kullanıcıya gösterilmez (2026-09-29): "Her şey sunucuda" → "Her şey gönderildi", "sunucu kabul etmedi" → "gönderilemedi". → kod

**Siparişler ve teslim**
14. Sekmeler Açık / Teslim / İptal. Borçlu ve Tümü sekmeleri kalkar; borçlu takibi Borçlular sayfasında (sipariş bazlı ödenmemiş satırları zaten orada). → prototip
15. Durumlar `open/delivered/cancelled`; Tracker'daki "verildi" adımı `assigned` olayından türer, yeni durum eklenmez. → kod
16. Teslimde ödeme tipi seçimsiz başlar, kaydırma "Önce ödeme tipini seçin" der (2026-07-26 nakit ön seçimi değişir). → prototip
17. Defter yazımı (debit + payment + discount, append-only) değişmez; prototipin "eksik borca, fazla tahsilata" sadeleştirmesi yalnız görseldir. → kod
18. Kurye seçimi isteğe bağlı olur ("Sonra seçerim"); kuryesiz siparişler listede "Kuryesi yok" grubunda ve Bugün'de "N kuryesiz" olarak görünür (2026-08-13 zorunluluğu değişir). → prototip
19. Tezgâh satışı kartı geri gelir; veresiye müşterisiz yazılamaz kuralı kalır. → akış prototip, kural kod
20. Açık sipariş uyarısı kaydetme anına taşınır; kara liste sert engeli müşteri seçiminde kalır. → akış prototip, kural kod
21. Sipariş kodunu sunucu verir; çevrimdışı bildirim metni kod içermez ("Sipariş cihaza kaydedildi"). Kod yokken detay başlığı "Sipariş". → kod
22. İptal nedeni zorunlu çiplerle seçilir ve `cancelled` olayına yazılır (API MINOR). Kurye iptal isteğinde de çip zorunlu. → prototip
23. Kurye iptal istediğinde sipariş teslim edilebilir kalır (kod 2026 kuralı); "İptal istendi" rozeti eklenir. → kod
24. Harita renkleri duruma göre (Kuryesiz / Kuryede / Gecikmede); kişi grupları ve kişi başına gerçek yol çizgisi korunur, rota bandında kişi adı yazar (2026-09-29/4 kişi rengi değişir). → görünüm prototip
25. Oto sıralama başlangıcı kodda kalır (cihaz konumu; dükkân konumu tanımlıysa ileride oradan). Metin davranışı söyler. → kod
26. "Kurye ata / Görevli" terimleri "Kuryeye ver / Götüren" olur. → prototip

**Müşteri, kasa, gider**
27. Müşteri varsayılan sırası A–Z (2026-08-06 "Eklenme" değişir). Avatar ve A–Z gruplaması yok. → prototip
28. İlçe alanı ve "Kayıtlı ilçeler" önerisi geri gelir (2026-07-28 "tamamen kaldır" kararı değişir); `customer_addresses.region` kolonu zaten duruyor. → prototip
29. Telefon sayısı 3'e kadar kalır; Ara ve WhatsApp pencereleri numara seçtirir. → kod
30. Borç yaşı sipariş bazlı kalandan hesaplanır, FIFO değil. → kod
31. Gün kapatma engelleri kalır: açık sipariş ve kapanmamış kurye hesabı kapatmayı engeller. "Kapatmadan önce" listesi bunları engel olarak gösterir; "Açık kalanlar kapatmayı engellemez" metni taşınmaz. → kod
32. Kapanışta sayım alanı ve fark kanıtı kalır; onay kaydırarak verilir. Geri alma yönetici parolası ve internet ister. → kod
33. Geçmiş gün kapatılabilir kalır (kapanmamış gün bandı); prototipin "yalnız görüntülenir" kipi kapalı günler için geçerli. → kod
34. "Hepsini aldım" mevcut sayımlı yönetici devrini açar; aç/kapa anahtarı değildir, geri alma ters kayıtla. → kod
35. Gider iptali ters kayıt, iptal edilen üstü çizili kalır. → kod
36. Gider varsayılan kategorileri bayinin verisidir, kodda kalır; kategori artık kayıt alanıdır (B.6). → kod
37. Kasa kapsam seçici korunur (C). → kod
38. Hatırlatma metni düzenlenebilir şablon olarak kalır; IBAN uyarısının yolu yeni menüye göre yazılır. → kod

**Yönetim, kurye, giriş**
39. Mesaj şablonu sınırları (20 özel, 40 karakter) ve değişken sözdizimi kodda kalır. → kod
40. Sessiz saat aralığı düzenlenebilir kalır; bildirim kategorileri 11 (kodda). → kod
41. Ayarlar tek aranabilir sayfa olur; dört satırlık ara sayfa kalkar. → prototip
42. Yetki şablonları dört olur; "Tam yetki" `tum_musteriler`'i de açar, "Yalnız teslimat" eklenir. → prototip
43. Yardımda "Bana göster" ilgili sayfayı açar (bugün bilerek eylemsiz). → prototip
44. 401'de "Oturumunuzun süresi doldu" penceresi bekleyen kayıt sayısıyla açılır, veri silinmez. → prototip
45. İzin sihirbazında zorunlu adım "Yine de devam et" ile geçilebilir; kurye 3 adımlı set. → prototip
46. Giriş hata metni sunucudan gelir (401/403/429 farkları); yalnız tek hata kutusunda gösterilir. → kod
47. Parola kurtarmada istekten sonra iki yol kartı (herkese aynı, hesap varlığı sızmaz). → prototip
48. Muaf numara düğmesi çağrı ekranında yalnız patrona. → kod
49. Kurye kendi kasasını devredemez; Kasam'da kaydırma yerine "Gün sonunda devret" bilgisi. → kod
50. Bildirim kutusunda Temizle ve kaydırarak silme korunur. → kod
51. Müşteri detayındaki sipariş listesi tüm geçmişi gösterir (`gecmisTeslimatlariGorme` kapısıyla). → kod
52. Telefon ve sayı alanlarında mikrofon yok (prototipte var): sesle rakam dikte etmek yanlış numara üretir ve arayan tanımayı kör eder (müşteri formunun bilinçli kuralı, testle kilitli). → kod

---

## E. Taşınmayanlar ve karar bekleyenler

**Taşınmaz (gerekçeli):**
1. **Abonelik satın alma ve fiyat** — SubscribeFlow, SubscribeSheet, "Aylık ₺599 ya da yıllık ₺5.988", "Aboneliği başlat / yenile",
   kapsüldeki "Yenile", "Paket: Saha · aylık", havale/IBAN ödeme akışı. Gerekçe: BRIEF mağaza kuralı (Apple 3.1.3(f), Google Play
   ödeme politikası); mobilde fiyat, buton ve ödeme sitesine bağlantı yasak. Yerine nötr bilgi: "Bitiş: {tarih}", "Erişiminizi
   sürdürmek için işletme yöneticinizle görüşün". Drawer'daki "Deneme · N gün" rozeti nötr bilgi olarak kalır.
2. ~~"Verileriniz Türkiye'deki sunucularda saklanır"~~ → **TAŞINIR** (kullanıcı 2026-12-03: sunucu Türkiye'ye taşındı).
   Not: yedeklerin R2 kopyası Cloudflare'dedir; KVKK aydınlatma metni bunu ayrıca söyler (açık iş: aydınlatma metnine Cloudflare satırı eklenmedi).
3. **Prototip araçları** — senaryo paneli, bildirim simülatörü, telefon çerçevesi, sahte durum çubuğu, `#…` kancaları, `?v=`,
   örnek veri, sabit "şimdi", "Bağlantıyı kes" anahtarı, "Prototipte dene" düğmeleri, sahte sistem izin diyaloğu.
4. **Sahte haritalar** (CityMap, MiniMap) — Yandex kalır; kontroller, işaretçiler, cam çipler, alt kartlar uyarlanır.
5. **Simüle işlevler** — mikrofon (`speech_to_text`), barkod (`mobile_scanner`), arama/WhatsApp/konum gerçek akışlarla.
6. **Kuryenin kendi kasa devri** — devir yönetici sayımıyla yapılır (para kuralı, D.49).
7. **Destek hattı yer tutucu numarası "0850 000 00 00"** — taşınmaz; destek hattının kendisi uzaktan açılır (F.2).
8. **Ekip cihaz listesi, uzaktan "Oturumu kapat", "Tüm cihazlardan çıkış"** (AccountPage) — kullanıcı 2026-12-03: gerek yok.
   Hesap sayfasında yalnız "Bu cihaz" kartı ve "Bu cihazdan çıkış" kalır. Kuryeler listesindeki uygulama sürümü ve "eski sürüm"
   uyarısı da ekip cihaz bilgisi istediği için taşınmaz; "son görülme" mevcut canlı konum bildiriminden okunur (yeni API yok).
9. **"Bildirimi dene" düğmesi** (Bildirim tercihleri, C tablosu) — kullanıcı 2026-12-03: gerek yok, kaldırılır.
10. **Süs animasyonları** — bkz. F.3.

**Karar bekleyen (dilimler bunlarsız ilerler):**
1. **Mobilden kurye ekleme** (CourierFormSheet "Kurye ekle") — sunucuda ekleme ucu yok, hesap açma bugün web'de ve kota oradadır.
   Düzenleme taşınır, ekleme yerine "Kuryeyi web panelinden ekleyin" bilgisi verilir.

---

## F. Kullanıcı kararları (2026-12-03, plan onayı)

1. Plan onaylandı. "Onaylarsanız değişecek eski kararlar" listesinin tamamı (D'deki prototip lehine kararlar) kabul edildi.
2. **Destek hattı uzaktan açılır, uygulama güncellemesi gerekmez.** Numara sunucu ayarıdır (`SIPARIO_DESTEK_TELEFONU`), senkron
   yanıtıyla telefona iner ve cihazda saklanır. Boşken destek satırları, "Yardım hattını ara" ve destek kartı hiç çizilmez; numara
   tanımlanıp sunucu yeniden başlatılınca bir sonraki senkronda kendiliğinden görünür. API MINOR (isteğe bağlı yeni alan).
3. **Animasyon: yalnız işlevsel geçişler.** Kalanlar: basma geri bildirimi (ölçek .95 / .985), alt pencerenin açılıp kapanması ve
   parmağı izlemesi, sayfa geçişi, çekmecenin açılıp kapanması ve parmağı izlemesi, toast'ın belirmesi, kaydırarak onay düğmesinin
   parmağı izlemesi ve bırakınca yerine dönmesi, gönderim sürerken bulut ikonunun dönmesi (yükleniyor göstergesi), uygulama içi
   bildirim kartının yukarıdan inmesi. **Kaldırılanlar:** sayı kayması (Num), kaydırma düğmesinin boşta ipucu hareketi, dokununca
   dürtme, mikrofonun nabzı, giriş hatasında sallanma, çubukların büyüyerek gelmesi, kart vurgusu (bump), nefes, dalga, akış,
   parıltı. Azaltılmış hareket ayarında kalanlar da kapanır.
4. **Rapor PDF olarak paylaşılır** (dilim 7): `pdf` + `share_plus`, Türkçe karakter için gömülü sabit ağırlıklı Plus Jakarta Sans;
   paket eklendiği için APK kapısı zorunlu.
5. **Telefondaki yerli çağrı kartı zengin bölümleri de gösterir, ölçüme bağlı** (dilim 10): her zamanki sipariş ve son hesap
   hareketleri yerli karta eklenir, gerçek cihazda zil → kart süresi ölçülür (Faz 0 yöntemi, 20 arama). 1 sn'yi aşarsa zengin
   bölümler yerli karttan çıkar, yalnız uygulama içi çağrı ekranında kalır.
