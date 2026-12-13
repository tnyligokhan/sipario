# Sipario Tasarım Sistemi (DESIGN.md)

Bu dosya Sipario saha uygulamasının arayüz kurallarıdır. Kaynak, "Sipario Yeni Arayüz" prototipidir. Prototip ile bu dosya çelişirse prototip doğrudur, bu dosya güncellenir.

- **Prototip:** https://claude.ai/artifact/2A4AfAs8L4sxHQyfzTKPXP (tek dosya, tarayıcıda çalışır). Depodaki kopyası `docs/tasarim/sipario-v2.html`. Prototip her yayınlandığında bu kopya da yenilenir, eski kopyaya bakarak iş yapılmaz.
- **Platform farkı:** Prototip web (React ve Tailwind), uygulama Flutter. Bu dosyadaki sınıf adları (`bg-ink`, `rounded-[26px]`, `soft`) prototipin dilidir. Uygulamada her birinin karşılığı `apps/mobile/lib/theme/` altındadır. Eşleme tablosu Bölüm 14'te.
- **Eski belge:** Eski `DESIGN_SYSTEM.md` (git geçmişinde: `git show 563bb5c:DESIGN_SYSTEM.md`) eski tasarım kaynağını (Claude Design projesi) anlatır. Arayüz kuralı olarak bu dosya onun yerine geçer. Oradan geçerli kalan tek kural şudur: ekranda ham renk, ölçü, yarıçap ya da yazı tipi yazılmaz, hepsi `lib/theme/`den gelir.

Bu dosyayı okuyan geliştirici ya da yapay zekâ için üç temel kural:

1. **Uydurma yok.** Burada olmayan renk, yazı boyutu, köşe yuvarlaklığı, gölge ya da bileşen eklenmez. Gerekiyorsa önce bu dosyaya eklenir, sonra kullanılır.
2. **Önce var olanı kullan.** Yeni bir alan, aşağıdaki bileşen ve kalıplardan kurulur. Benzer bir alan varsa onun kopyası olarak başlar.
3. **Bir bilgi tek yerde.** Aynı rakam ekranda iki ayrı bölümde gösterilmez. Ayrıntı gerekiyorsa satıra dokununca açılan bir pencereye konur.

---

## 1. Temel karakter

- **Hedef:** Telefonla sipariş alan küçük işletmeler (su, tüp bayileri). Kullanıcı aceleyle, tek elle, çoğu zaman telefon kulağındayken kullanıyor.
- **Ses:** Sakin, net, Türkçe, teknik terim yok. Her ekran "ne oldu, ne yapmalıyım" sorusuna cevap verir.
- **Görünüm:** Sıcak kâğıt beyazı zemin, mürekkep siyahı ana kartlar, tek vurgu rengi olarak tereyağı sarısı. Pastel ve soğuk renk yok.
- **Ekran boyutu:** Telefon, 390 px genişlik esas alınır. Her şey bu genişlikte kaydırmadan okunabilmeli. Yatay kaydırma yalnız şerit ve çip dizilerinde kullanılır.

---

## 2. Renkler

Renkler CSS değişkeni olarak tanımlıdır, Tailwind'de aynı adla kullanılır (`bg-ink`, `text-sub`, `bg-line/[.06]`). Değerler RGB üçlüsüdür, saydamlık `/` ile verilir.

| Ad | RGB | Hex | Kullanım |
|---|---|---|---|
| `stage` | 232 226 214 | #E8E2D6 | Uygulama dışı sahne (yalnız prototip çerçevesi) |
| `paper` | 246 243 237 | #F6F3ED | Ekran zemini, kart içindeki iç kutular |
| `card` | 255 255 255 | #FFFFFF | Kartlar, pencereler, alanlar |
| `ink` | 24 23 21 | #181715 | Ana metin, ana düğme, ana (hero) kart, seçili durum |
| `ink2` | 38 36 33 | #262421 | Yalnız `ink` düğmenin üzerine gelme durumu |
| `sub` | 118 112 102 | #767066 | İkincil metin, açıklama, etiket |
| `faint` | 168 162 151 | #A8A297 | Üçüncül metin, yer tutucu, pasif ikon |
| `line` | 40 32 20 | #282014 | **Yalnız saydamlıkla** çizgi, iz ve nötr dolgu |
| `butter` | 247 213 110 | #F7D56E | Tek vurgu rengi |
| `peach` | 250 222 216 | #FADED8 | Veresiye ve borç tonu, geciken sipariş kartı |
| `lilac` | 222 217 207 | #DED9CF | Kuryesi belli sipariş kartı, kurye ve çalışan avatarı (müşteride avatar yok) |
| `mint`, `sky` | 236 232 224 | #ECE8E0 | Nötr açık ton (adı mint ve sky ama sıcak gridir) |
| `coral` | 226 82 70 | #E25246 | Hata, borç tutarı, işlem bekleyen uyarı, kapatılmamış |
| `green` | 28 140 88 | #1C8C58 | Tamamlandı, teslim edildi, kapandı |

### Renk kuralları

- **Vurgu tektir.** Sarı (`butter`) yalnız şunlarda kullanılır:
  - koyu zemin üzerindeki ana düğme ("Günü kapat")
  - yüzen artı düğmesi
  - seçili kartın içindeki küçük vurgu yazısı
  - açık sipariş durumu
  - açma kapama düğmesinin açık topuzu
  - sıralamada birinci
- **Mavi, mor, turuncu, yeşil pastel yok.** `mint` ve `sky` adları eskidir, ikisi de sıcak gridir. Yeni ton eklenmez.
- **Kırmızı (`coral`) dikkat ister.** Hata, borç tutarı, gecikme, kapatılmamış gün, silme. Süs için kullanılmaz.
  - Yazı için `text-coral`.
  - Uyarı kutusu için `bg-coral/10` ve `text-coral`.
  - Güçlü etiket için `bg-coral` ve `text-white`.
- **Yeşil yalnız "bitti" demektir.** Kalıp her zaman `bg-green/12 text-green`. Düz yeşil zemin kullanılmaz.
- **Nötr dolgular `line` ile yapılır, gri renk yazılmaz:**

| Sınıf | Kullanım |
|---|---|
| `bg-line/[.04]` | Pasif bilgi satırı (ör. "Emre nakit taşımıyor") |
| `bg-line/[.05]` | Arama ve seçici zemini |
| `bg-line/[.06]` | Gölgesiz (ghost) düğme, ikon dairesi, çip sayacı, ilerleme izi |
| `border-line/[.06]`, `divide-line/[.07]` | Kart içi ayırıcı çizgi |
| `ring-line/[.1]`, `bg-line/[.1]` | Alan çerçevesi, boş ilerleme parçası |
| `bg-line/[.12]` | Kapalı açma kapama düğmesi |
| `bg-line/[.14]` | Pencere tutamacı, grafik çubuğu |

- **Koyu zemin üzerinde** (`bg-ink` kartlar) metin `text-white` olur. Etiketler `text-white/60` ya da `/50`, açıklama `text-white/70` ya da `/55`. İç kutular `bg-white/[.07]`. İkincil düğme `glass` (`bg-white/10`).
- **Çerçeve yok.** Kartların kenar çizgisi olmaz, ayrım gölge (`soft`) ve zemin farkıyla yapılır. Çerçeve yalnız giriş alanlarında ve uyarı durumunda kullanılır, o da `ring-inset`. Kenarlık kutunun dışına taşmaz, kaydırılan alanlarda kesilmez.

### Anlam renkleri (sabit)

| Konu | Görünüm |
|---|---|
| Sipariş: Açık | `bg-butter` |
| Sipariş: Teslim edildi | `bg-green/12 text-green` |
| Sipariş: İptal | `bg-line/[.07] text-sub` |
| Ödeme çubuğu: Nakit | `bg-ink` |
| Ödeme çubuğu: Kart | `bg-ink/45` |
| Ödeme çubuğu: Havale | `bg-ink/20` |
| Ödeme çubuğu: Veresiye | `bg-butter` |
| Borç tutarı | `text-coral` |
| Kapatılmamış gün | `bg-coral/10` ve `ring-2 ring-inset ring-coral/40`, üstünde `bg-coral` "Açık" etiketi |
| Çevrimdışı ya da gönderilmemiş | `CloudOff` ikonu, `text-coral` |
| Tamamlanan adım | `bg-green/12 text-green` daire ve `Check` ikonu |
| Bekleyen adım | `bg-butter` daire, içinde sıra numarası |

---

## 3. Yazı

- **Yazı tipi:** Plus Jakarta Sans (400, 500, 600, 700, 800). Prototipte Google Fonts'tan yüklenir. Uygulamada `assets/fonts` altına gömülüdür (`sipFontBody`), internetten yüklenmez.
- **Rakamlar:** Tutar, saat, adet ve sayı gösteren her yerde `tnum` (eşit genişlikte rakam) kullanılır. Uygulamada karşılığı `FontFeature.tabularFigures()`.
- **Büyük başlıklar:** `text-wrap: balance`.

### Yazı ölçeği

Yeni boyut eklenmez. Prototipte bazı ara değerler var (13.5, 14.5, 15.5). Yeni işte aşağıdaki rollerden biri seçilir.

| Rol | Boyut | Ağırlık ve harf aralığı | Örnek |
|---|---|---|---|
| Büyük tutar | 48 px | extrabold, `tracking-[-.05em]`, `leading-none` | Ana karttaki kasa tutarı |
| Büyük sayı | 36–44 px | extrabold, `tracking-[-.04em]` | Giderler toplamı, açık sipariş sayısı |
| Sayfa başlığı | 30 px | extrabold, `tracking-[-.035em]`, `leading-[1.1]` | "Kasa", "Siparişler" |
| Selamlama | 28 px | extrabold, `tracking-[-.035em]` | "Merhaba, Hasan" |
| Pencere başlığı | 20 px | extrabold, `tracking-[-.03em]` | "Günü kapat" |
| Bölüm başlığı | 19 px | extrabold, `tracking-[-.02em]` | "Para hareketleri" (`KHead`) |
| Özet başlığı | 17 px | bold, `tracking-[-.02em]` | "Bugünün özeti" (`SectionHead`), alt sayfa başlığı |
| Kart içi rakam | 17–22 px | extrabold, `tracking-[-.02em]` | Özet kutuları, kurye kartı |
| Satır başlığı | 14.5–15 px | bold | Müşteri adı, liste satırı |
| Gövde | 13.5–14 px | semibold ya da medium | Uyarı metni, açıklama paragrafı |
| Açıklama | 12.5 px | semibold ya da medium, `text-sub` | Satır altı bilgi, bölüm alt yazısı (en sık kullanılan) |
| Küçük açıklama | 12 px | semibold, `text-sub` | Liste alt satırı |
| Etiket | 11.5 px | semibold | Kutu etiketi ("Teslim", "Kuryede") |
| Üst etiket | 11 px | bold, `uppercase`, `tracking-[.1em]`, `text-faint` | "Giren", "Çıkan", menü grup başlığı |
| Mini | 10–10.5 px | bold | Rozet, grafik ekseni, gün şeridindeki tutar |

- **Satır yüksekliği:** Büyük rakam `leading-none`. Başlık `leading-tight`. Açıklama paragrafı `leading-relaxed`. Uyarı kutusu `leading-snug`.
- **Ağırlık:** Gövdede `semibold` esastır. `font-medium` yalnız uzun okunacak metin ve göz atma (eyebrow) satırı içindir. `font-normal` kullanılmaz.

---

## 4. Boşluk, ölçü, köşe, gölge

### Boşluklar (Tailwind 4 px birimi)

| Yer | Değer |
|---|---|
| Ekran yan boşluğu | `px-5` (20 px) |
| Pencere yan boşluğu | `px-6` (24 px) |
| Ekrandaki bölümler arası | `gap-8` (32 px) |
| Bölüm başlığı ile kartı arası | `gap-3` (12 px) |
| Aynı bölümdeki kartlar arası | `gap-3` |
| Kutu ızgarası | `gap-2` (8 px) |
| Liste kartı iç boşluğu | `p-2`, satırlar `px-3 py-3` |
| İçerik kartı iç boşluğu | `p-4` ya da `p-5` |
| Ana koyu kart iç boşluğu | `p-6`, içerik arası `gap-6` |
| Ekran alt boşluğu | `pb-36` (alttaki menü çubuğunun altında içerik kalmasın) |
| Başlık hizası | Başlık ve alt yazılar `px-1` içeri (kart kenarıyla göz hizası) |

### Yükseklikler

| Öğe | Yükseklik |
|---|---|
| Düğme (Pill) | sm 40, md 48, lg 56 px |
| Büyük eylem düğmesi | 60 px (solunda 44 px koyu daire içinde ikon) |
| Kaydırarak onay | 64 px |
| Çip | 40 px |
| Yuvarlak ikon düğmesi | 44 px. Pencere içinde 36, satır içinde 38–40 |
| Giriş alanı (`Input`) | 56 px |
| Form satırı (`FRow`) | en az 64 px |
| Liste satırı | yaklaşık 64 px |
| Açma kapama | 52 × 32 px |
| Alttaki menü çubuğu ve artı düğmesi | 66 px |
| Satır ikon dairesi | 40 px. Kapanış ve kurye kartlarında adım dairesi 36 px |
| Rozet | 28 px (`Badge`), 24 px (`KTag`), 20 px (ödeme etiketi) |

En küçük dokunma alanı 44 px'tir. 36 px yalnız pencere içinde ve yoğun satırlarda kullanılır.

### Köşe yuvarlaklığı

| Değer | Kullanım |
|---|---|
| `rounded-full` | Düğme, çip, giriş satırı arama, rozet, ikon dairesi, ilerleme çubuğu |
| 34 px | Ana koyu kart |
| 32 px | Pencerenin üst köşeleri (`rounded-t-[32px]`) |
| 30, 28 px | Büyük içerik kartı (özet, giderler toplamı) |
| 26, 24 px | Liste kartı, adım kartı, sipariş kartı |
| 22 px | Gün kutusu, form grubu, iç panel, boş durum ikon kutusu |
| 20 px | Giriş alanı, uyarı kutusu, özet kutucuğu |
| 18 px | Liste satırının üzerine gelme zemini, gün şeridi kutusu |
| 16 px | Kart içindeki küçük döküm kutusu |
| 14, 12 px | Küçük ikon karesi (menü satırı) |

İç içe öğelerde içteki köşe dıştakinden küçüktür. Yaklaşık kural: içteki = dıştaki − iç boşluk.

### Gölgeler (iki tane, başka yok)

- **`soft`:** Zemindeki her kart, beyaz düğme, pasif çip.
  `0 1px 2px rgb(60 40 10/.04), 0 12px 32px -14px rgb(60 40 10/.16)`
- **`lift`:** Yüzen öğeler: artı düğmesi, bildirim (toast), açılır arama sonucu.
  `0 2px 4px rgb(60 40 10/.05), 0 22px 48px -18px rgb(60 40 10/.28)`
- **Pencere:** `shadow-[0_-20px_50px_-20px_rgb(40_30_10/.35)]`, yalnız alttan açılan pencerede.
- **Cam:** `glass` yalnız içeriğin üstünde yüzen ince kontrollerde kullanılır:
  - alttaki menü çubuğu (patron ve kurye)
  - yeni sipariş ekranında sepet boşken alttaki ipucu şeridi
  - haritanın üstündeki başlık kapsülü ve lejant çipleri

  Kart, pencere ya da düğmede kullanılmaz.

---

## 5. İkonlar

- **Kütüphane:** Lucide 1.73 (`https://unpkg.com/lucide@1.73.0/dist/umd/lucide.min.js`). Her ikon `Icon` bileşeninden geçer: `<Icon n="Moped" size={16} />`. Başka ikon kütüphanesi, emoji ya da elle çizilmiş SVG ikon kullanılmaz.
- **Uygulamada:** İkonlar `SipIcon` ile çizilir. Yollar `lib/theme/lucide.dart` (`SipLucide`) içinde, aynı Lucide 1.73 sürümünden üretilmiştir. Prototipteki ad aynen kullanılır: `SipLucide.hepsi['PhoneLog']`. Gereken ikon listede yoksa `scripts/lucide-ikonlari.mjs` ile üretilir, dosya elle düzenlenmez. lucide-react ya da başka bir ikon paketi eklenmez.
- **Çizgi kalınlığı:** Varsayılan 2. Küçük vurgulu ikonlarda (onay, saat rozeti, artı) 2.4–2.6. Başka değer kullanılmaz.

### İkon boyutları

| Bağlam | Boyut |
|---|---|
| 12–13 px metnin yanında | 13–15 |
| Düğme ve satır içinde | 16–17 |
| Varsayılan | 18 |
| Başlık düğmesi ve menü çubuğu | 19–21 |
| Boş durum | 26–28 |

### İkonlar anlamına göre seçilir

Aynı kavram her yerde aynı ikonla gösterilir. Bir ikon iki farklı kavram için kullanılmaz.

| Kavram | İkon |
|---|---|
| Sipariş | `ClipboardList` |
| Sipariş oluştur | `ClipboardPlus` |
| Sipariş alındı | `ClipboardCheck` |
| Ürün, katalog | `Package` |
| Teslim edildi | `PackageCheck` |
| Sepet | `ShoppingBag` |
| Kurye | `Moped` |
| Müşteri | `Users` |
| Kişi alanı | `UserRound` |
| Müşteri kartı | `IdCard` |
| Kara liste | `UserX` |
| Kasa | `Wallet` |
| Nakit | `Banknote` |
| Kart | `CreditCard` |
| Havale, IBAN | `Landmark` |
| Veresiye, borç | `NotebookPen` |
| Tahsilat | `HandCoins` |
| Borç tahsilatı | `ArrowDownLeft` |
| Gider | `ReceiptTurkishLira` |
| İptal | `CircleX` |
| Kapsam dışı ya da kapalı özellik | `Ban` |
| Çağrı geçmişi | `PhoneLog` |
| Gelen arama | `PhoneIncoming` |
| Cevapsız | `PhoneMissed` |
| Muaf numara | `PhoneOff` |
| Geçen süre | `Timer` |
| Gecikme | `ClockAlert` |
| Kuryesiz bekliyor | `Hourglass` |
| Konum | `MapPin` |
| Konum kayıtlı | `MapPinCheck` |
| Konum yok | `MapPinOff` |
| Konum ekle | `MapPinPlus` |
| Yol tarifi | `Navigation` |
| Gün kapanışı, kilit | `Lock` |
| Kapatılmamış gün | `CalendarX` |
| Takvim, gün seçimi | `CalendarDays` |
| Oto sıralama | `Route` |
| Önce bunu | `ListStart` |
| Mesaj şablonu | `MessageSquareText` |
| WhatsApp | `MessageCircle` |
| Kurye yetkileri | `ShieldUser` |
| Çevrimdışı | `CloudOff` |
| Menü | `Menu` |
| Geri | `ChevronLeft` |
| Kapat | `X` |

Yeni bir kavram geldiğinde önce bu tabloya bakılır. Yoksa Lucide'de anlamı en doğru karşılayan ikon seçilir ve tabloya eklenir.

---

## 6. Hareket

| Sınıf | Hareket | Kullanım |
|---|---|---|
| `press` | Basınca `scale(.95)` | Dokunulan her şey |
| `press-sm` | Basınca `scale(.985)` | Geniş satırlar |
| `a-sheet` | Alttan kayma, .38 sn | Pencere açılışı |
| `a-push` | Sağdan kayma, .32 sn | Alt sayfa |
| `a-fade` | .22 sn | Açılıp kapanan küçük parça |
| `a-rise` | Aşağıdan yükselme, .45 sn | Ekrana gelen kart |
| `a-grow` | Alttan büyüme | Grafik çubukları |
| `a-shake` | Sallanma | Hatalı form gönderimi |
| `a-pulse` | Nabız | Dinliyor durumu, canlı arama |

- **Eğri:** Hepsinde `cubic-bezier(.2,.85,.25,1)`.
- **Sayı animasyonu:** Önemli rakamlar değişince `Num` bileşeniyle eskiden yeniye sayar (.65 sn). İlk açılışta sayılmaz.
- **Azaltılmış hareket:** `prefers-reduced-motion` açıksa bütün animasyonlar kapanır. Bu kural korunur.
- **Sınır:** Süs için sürekli dönen ya da yanıp sönen hareket eklenmez. Sürekli hareket yalnız gerçek bir durumu anlatır: dinliyor, eşitleniyor, arama geliyor.

---

## 7. Bileşenler

Prototipteki bileşenler uygulamaya aynı adla ve aynı sınıflarla taşınır. Yeni alan bunlarla kurulur.

### Düğmeler

**`Pill`:** Yazılı düğme, her zaman `rounded-full`, `font-semibold`.

| Tür | Görünüm | Kullanım |
|---|---|---|
| `ink` | Siyah | Ana eylem. Bir alanda tek tane |
| `butter` | Sarı | Koyu zemin üzerinde ana eylem, öne çıkan ikinci eylem |
| `white` | Beyaz ve gölgeli | Başlıktaki ikincil eylem ("Bugüne dön") |
| `ghost` | Nötr dolgu | İkincil eylem |
| `glass` | Koyu kart üzerinde | İkincil eylem |
| `coral` | Açık kırmızı | Silme ve iptal onayı |

- **Boyutlar:** `sm` 40, `md` 48, `lg` 56. Pencere alt düğmesi her zaman `lg` ve `w-full`.
- **Pasif ana düğme:** Gri olur (`bg-line/[.08] text-sub`) ve yazısı eksik olanı söyler: "Tutar girin", "Önce sayılan nakdi yazın". Pasif düğmede "Kaydet" yazmaz.

**`Round`:** Yalnız ikonlu yuvarlak düğme. `label` zorunludur, ekran okuyucu ve ipucu için. Türleri `white`, `ink`, `butter`, `ghost`, `glass`. `badge` sağ üstte kırmızı sayı gösterir.

**Büyük eylem düğmesi:** Koyu kart içinde kullanılır. 60 px, `bg-butter`, solda 44 px `bg-ink text-butter` daire içinde ikon, ortada eylem, sağda soluk durum yazısı ("2 konu açık", "Hazır").

**`SlideConfirm`:** Kaydırarak onay. Yalnız geri dönüşü zor para işlemlerinde kullanılır: gün kapatma, hesap kapatma, nakit devretme. Pasifken `hint` yazar.

### Seçim

- **`Chip`:** 40 px, seçili `bg-ink text-white`, seçili değil `bg-card soft text-sub`. Süzgeç ve kapsam seçimi içindir. İsteğe bağlı sayaç alır. Yatay dizide `overflow-x-auto noscroll -mx-5 px-5`.
- **`Picks`:** 32 px küçük öneri çipleri. Önceki girişleri hızlı seçtirmek içindir.
- **`Toggle`:** Yalnız ayar açıp kapatmak içindir. İçerik göstermek ya da gizlemek için kullanılmaz. O iş satır ve pencereyle yapılır.

### Giriş alanları

- **`FGroup` ve `FRow`:** Formların varsayılanı. Alanlar tek bir yuvarlak kutuda satır satır durur, etiket satırın içindedir, her satırda temizle ve sesle yaz düğmesi bulunur. Zemin `bg-paper`, kart içinde kullanılacaksa `card`.
- **`Input`:** Tek başına duran alan (arama, giriş ekranı). 56 px, `rounded-[20px]`, `ring-1 ring-inset ring-line/[.1]`. Odaklanınca `ring-2 ring-ink`.
- **`Search`:** Arama ikonlu `Input`.
- **`Amount`:** Para girişi. Ortada 48 px rakam, solunda soluk ₺ simgesi.
- **Mikrofon:** Her yazı alanında varsayılan olarak açıktır. Parola, kod ve sayı gibi alanlarda kapatılır (`mic={false}`).
- **Hata:** Etiket kırmızıya döner ve hata metnini gösterir. Gönderimde form sallanır (`a-shake`).

### Kart ve liste

- **Liste kartı:** `bg-card rounded-[26px] soft p-2 flex flex-col`. İçindeki satırlar `KRow`.
- **`KRow`:** Liste satırı. Yapısı soldan sağa:
  - 40 px ikon dairesi (isteğe bağlı)
  - başlık (14.5 bold) ve altında açıklama (12 px `text-sub`, tek satır, taşarsa `truncate`)
  - sağda tutar (15 extrabold `tnum`)
  - dokunulabiliyorsa `ChevronRight`

  Dokunulabilir satırın üzerine gelince `hover:bg-paper` ve `rounded-[18px]`.
- **`KTag`:** Satır içi küçük etiket, ör. "Borç tahsilatı", "Elle borç".
- **`KFoot`:** Kart altı toplam satırı. Üstünde ince çizgi, solda "N kayıt, toplam", sağda tutar.
- **`KHead`:** Bölüm başlığı: 19 px başlık, altında 12.5 px açıklama, sağda isteğe bağlı "Tümü ›".
- **`SectionHead`:** Daha sade başlık (17 px), sağda eylem bağlantısı.
- **İçerik kartı:** `bg-card rounded-[30px] soft p-5 flex flex-col gap-6`. Özet ve grafik gibi içerikler içindir.
- **İç döküm kutusu:** `rounded-[16px] bg-paper px-3.5 py-2.5 text-[12.5px] tnum`. Satırlar `flex justify-between`, solda `text-sub`, sağda `font-bold`.

### Ana koyu kart (hero)

Ekranın en önemli rakamı burada durur. Her ekranda en fazla bir tane olur.

- **Kap:** `mx-5 bg-ink rounded-[34px] text-white p-6 flex flex-col gap-6`.
- **Etiket:** 13.5 px, `text-white/60`.
- **Tutar:** 48 px.
- **Kutular:** Altında üç kutu, `grid-cols-3 gap-2`, her biri `rounded-[20px] bg-white/[.07] px-3 py-2.5`. Etiket 11.5 px `text-white/50`, değer 14.5 bold. Kutular dokunulabilir olur ve ilgili dökümü açar.
- **Alt kısım:** Ana eylem düğmesi ya da durum satırı.

### Durum ve uyarılar

- **Uyarı kutusu:** `flex gap-3 px-4 py-3.5 rounded-[20px]`. Zemin `bg-butter/60` (dikkat) ya da `bg-coral/10` (hata). Solda 16–18 px ikon, metin 13–13.5 semibold `leading-snug`. Tıklanabilir uyarının sağında `ChevronRight` olur.
- **`Badge`:** Başlık ya da kart içinde durum rozeti, 28 px.
- **`Empty`:** Boş durum. 64 px renkli kare içinde ikon, 16 px başlık, 13.5 px açıklama, isteğe bağlı tek düğme. Açıklama "ne zaman dolacağını" söyler: "İlk teslimden sonra burada görünür".
- **Bildirim (toast):** Altta, menü çubuğunun üstünde çıkar. Pencere açıksa üstte çıkar.
  - Başarı: `bg-ink text-white`, solda sarı daire içinde ikon.
  - Hata: `bg-card`, `ring-1 ring-coral/30`, solda kırmızı daire.
  - 2,4 sn sonra kaybolur, tek cümledir.

### Pencereler ve sayfalar

- **`Sheet`:** Alttan açılan pencere.
  - Görünüm: `rounded-t-[32px]`, üstte tutamaç, başlık (20 px) ve isteğe bağlı alt yazı (13 px). Sağ üstte 36 px kapat düğmesi.
  - Kapatma: Aşağı çekince, dışarı dokununca ya da geri tuşuna basınca kapanır (prototipte Esc).
  - Alt düğme: `footer` içindedir, içerik kayarken yerinde kalır.
  - Ne zaman: Tek bir işi yapmak ya da bir dökümü görmek için kullanılır.
- **Silme ve iptal:** Ayrı bir onay penceresi açılmaz. Aynı pencere onay görünümüne geçer: başlık "Gider iptal edilsin mi?", açıklama sonucu söyler, altta "Vazgeç" (`ghost`) ve "İptal et" (`coral`). Uygulamadaki ayrı onay kutusu (`sipOnay`) eski kalıptır. Yeni işte kullanılmaz, dokunulan ekranda bu kalıba çevrilir.
- **`Page`:** Sağdan gelen alt sayfa.
  - Üstte geri düğmesi, ortada 17 px başlık, sağda menü düğmesi.
  - Zemin `mesh-bg`.
  - İçerik `px-5 pb-12 flex flex-col gap-5`.
  - Ne zaman: Uzun listeler, arama ve süzme gerektiren dökümler, ayar sayfaları.
- **Pencere mi, sayfa mı:**
  - Pencere: 1–2 ekran boyunu geçmeyen kısa dökümler ve formlar.
  - Sayfa: Arama ya da süzme gereken, uzun ya da kendi başına gidilecek yerler.

### Gezinme

- **Alttaki menü çubuğu:** Dört sekme (Bugün, Sipariş, Müşteri, Kasa) ve sağda sarı artı düğmesi. Seçili sekme siyah hap içinde ikon ve yazıyla görünür, diğerleri yalnız ikon.
- **Başlık sağı:** Her ana ekranın başlığının sağında işletme baş harfleriyle menü düğmesi (`MenuBtn`) bulunur. Başka düğme gerekiyorsa onun soluna `Round` olarak eklenir. Durum rozeti konmaz.
- **Yatay şerit:** Gün şeridi, sipariş kartları ve çipler gibi diziler fareyle de sürüklenebilmelidir (`useDragScroll`). Şerit `snap-x` ile hizalanır.

---

## 8. Ekran kalıpları

### Ana ekran iskeleti

```
pb-36 flex flex-col gap-8
├─ Başlık bloğu (flex flex-col gap-4)
│   ├─ Title: göz atma satırı (13 px, tarih) + 30 px başlık + sağda düğmeler
│   ├─ isteğe bağlı şerit (gün, çip)
│   └─ isteğe bağlı uyarı kutusu
├─ Ana koyu kart (en fazla 1)
├─ İşlem bölümü (yapılacaklar, adım kartları)
├─ Bilgi bölümleri (KHead + kart)
└─ Dökümler (satır → sayfa)
```

### Bölüm kuralları

- Ekranda en fazla 5–6 bölüm olur. Daha fazlası gerekiyorsa bölümler birleştirilir ya da bir kısmı satıra dönüşüp ayrı sayfaya gider.
- Her bölümün başlığı `KHead` ile yazılır. Açıklama satırı bölümün ne gösterdiğini tek cümleyle söyler.
- **Yapılacaklar listesi** (ör. "Kapatmadan önce"):
  - Başlıkta `done/total` sayacı ve altında parçalı ilerleme çubuğu (`flex gap-1.5`, her parça `h-1.5 rounded-full`, bitti `bg-ink`, bitmedi `bg-line/[.1]`).
  - Her adım kendi kartıdır, solunda numaralı ya da onaylı daire.
- **Rakam dökümü:** Önce girenler, sonra çıkanlar, en altta sonuç koyu bir satırda. Kasaya ya da hesaba girmeyen kalemler en altta soluk durur ("Kasaya girmez").
- **Kişiye ya da kapsama göre süzme:** Ekranın üstünde çip dizisiyle yapılır. Seçilen kapsam ana karttan alttaki bütün bölümlere uygulanır.

### Salt okunur görünüm (geçmiş gün gibi)

- Aynı ekran, aynı bölümler, aynı bileşenler kullanılır. Ayrı ve kısa bir "arşiv" ekranı yapılmaz.
- Ekleme ve düzenleme düğmeleri gizlenir. Dokunulan kayıt için "Geçmiş günün kaydı yalnız görüntülenir" bildirimi çıkar.
- Başlıkta "Bugüne dön" (`Pill white sm`) görünür.

### Grafikler

- **Çubuk ve oranlar** HTML ile yapılır: `h-2.5` ya da `h-3.5 rounded-full`, parçalar arası `gap-[3px]`.
- **Saat grafiği:** Dikey çubuklar, en yüksek `bg-ink`, diğerleri `bg-line/[.14]`, boş saat `bg-line/[.05]`.
- **Renkler:** Grafik renkleri ödeme ve durum renklerinden gelir, yeni renk eklenmez.
- **Lejant:** 8–10 px yuvarlak nokta, yanında etiket ve `tnum` değer.

---

## 9. Metin ve biçim kuralları

- **Dil:** Türkçe. Cümle başı büyük harf, gerisi küçük ("Gider ekle", "Kasada olması gereken nakit"). TÜMÜ BÜYÜK HARF yalnız üst etiket sınıfında kullanılır.
- **Noktalama:**
  - Tek cümlelik arayüz metninin sonunda nokta olmaz. Birden çok cümle varsa cümleler arasında nokta olur, sonda yine olmaz.
  - Ünlem kullanılmaz.
- **Düğme yazısı:** Fiil ile başlar ve sonucu söyler: "Tahsilatı al", "Günü kapat", "₺515 aldım, hesabı kapat". "Tamam" ve "Gönder" gibi belirsiz yazılardan kaçınılır.
- **Açıklama satırı:** Sonucu anlatır, teknik terim kullanmaz: "Kasaya girmez", "Nakit kasadan düşülür", "Kayıt silinmez, iptal edildi olarak kalır".
- **Tutar:** `fmt()` ile yazılır: `₺1.250` (kuruş yok, binlik ayırıcı nokta). Eksi için `−` (uzun eksi) kullanılır, `-` kullanılmaz. Artı `+`. Tutar kırpılmaz, `whitespace-nowrap` uygulanır.
- **Saat ve süre:**
  - Saat `14:32` (`hm()`).
  - Süre `12 dk`, `1 sa 5 dk` (`elapsed()`).
  - Tarih "27 Kasım Cuma".
- **Ek ve kesme işareti:** Özel adlara ek, kesmeyle ve ünlü uyumuyla gelir: "Mert'e", "Emre'ye" (`dat()` yardımcısı). Saate gelen ek de kesmeyle yazılır ve sayının okunuşuna uyar: "18:23'te", "18:30'da", "09:05'te", "14:00'te". Ek elle yazılmaz, yardımcıdan gelir.
- **Sayılar:** "3 açık sipariş", "1 kayıt". Sayıdan sonra çoğul eki gelmez.
- **Boş ve sıfır durum:** "₺0" göstermek yerine durumu söyle: "Bugün gider girilmedi", "Henüz alınmadı".

---

## 10. Erişilebilirlik

- Yalnız ikonlu her düğmede `aria-label` bulunur (`Round` bunu zorunlu tutar).
- Açma kapama düğmesi `role="switch"` ve `aria-checked` taşır. Çip ve seçim düğmesi `aria-pressed` taşır.
- Odak çerçevesi `2.5px solid ink`, `outline-offset: 2px`. Giriş alanlarında bunun yerine çerçeve (ring) koyulaşır.
- Dokunma alanı en az 44 px.
- Renk tek başına anlam taşımaz. Kırmızı noktanın yanında "Açık" yazar, yeşil onayın yanında "Kapandı" yazar.
- Animasyonlar `prefers-reduced-motion` ile kapanır.

---

## 11. Yapılmayacaklar

Bu liste, uygulamaya aktarırken ve yeni alan eklerken yaşanan hatalardan çıkarıldı.

- Aynı bilgiyi ikinci bir bölümde tekrar göstermek. Ör. ödeme türlerini hem özette hem ayrı "Tahsilatlar" bölümünde göstermek.
- Her yeni özelliği ekranın sonuna yeni bir bölüm olarak eklemek. Önce var olan bir bölüme ya da satıra sığıp sığmadığına bakılır.
- İçerik açmak için açma kapama düğmesi kullanmak.
- Yeni renk, özellikle mavi, yeşil ya da mor pastel eklemek. Kartlara kenar çizgisi koymak.
- Tabloda olmayan yazı boyutu, köşe yuvarlaklığı ya da gölge yazmak.
- Başlığa ikinci bir durum rozeti koymak. Durum zaten ana kartta ve şeritte görünüyor.
- Emoji, başka ikon kütüphanesi ya da elle çizilmiş SVG ikon.
- Kart içinde ortalanmış uzun metin. Ortalama yalnız boş durumda ve tek satırlık etiketlerde kullanılır.
- Sığmayan şeyi küçülterek sığdırmak. Yazıyı 10 px'in altına indirmek yerine şerit kaydırılabilir yapılır ya da bilgi bir pencereye taşınır.
- Kaydırılabilir alanda dışa taşan çerçeve. Kesilir, `ring-inset` kullanılır.
- Onay penceresi üstüne onay penceresi açmak.
- "Hata oluştu" gibi sebepsiz mesaj. Mesaj ne olduğunu ve ne yapılacağını söyler.
- Müşteri için baş harf dairesi, avatar ya da fotoğraf. Müşteri satırı ad, adres ve telefonla tanınır. Prototipte ana ekran aramasının sonuç listesinde müşteri baş harf dairesi kalmıştır. Bu bir kalıntıdır, uygulamaya taşınmaz. Avatar yalnız kurye, çalışan ve işletme içindir.

---

## 12. Kullanıcı deneyimi ilkeleri

Bu bölüm prototipte karşılığı olmayan her şey için geçerlidir: yeni bir özellik, canlı uygulamada olup prototipte olmayan bir alan, yeni bir durum ya da kural. Amaç yalnız "tasarıma benzesin" değil, kullanıcının işini en kısa ve en az hatayla yapmasıdır. Görsel tutarlılık bu dosyanın ilk bölümlerinden gelir. Bu bölüm o tutarlılığın içinde en doğru deneyimin nasıl kurulacağını anlatır.

### 12.1 Önce iş, sonra ekran

Kod yazmadan önce şu dört soru cevaplanır:

- **Kim?** Patron, tezgâh görevlisi mi, kurye mi? Her rolün gördüğü ve yapabildiği farklıdır.
- **Ne zaman?** Telefon çalarken mi, kapıda teslim ederken mi, gün sonunda kasa sayarken mi? Kullanıcının o anki eli, dikkati ve süresi tasarımı belirler.
- **Neden?** Bu alan kullanıcıya hangi kararı verdiriyor ya da hangi işi bitirtiyor? Cevap yoksa alan eklenmez.
- **Şimdi nasıl yapıyor?** Aynı iş başka bir ekranda zaten yapılıyorsa yeni alan oradaki akışın parçası olur. Ayrı bir yol açılmaz.

### 12.2 Tasarım ilkeleri

1. **Bilgiyi kullanıldığı yere koy.** Bir bilgi hangi kararı destekliyorsa o kararın verildiği yerde görünür. Ör. kuryenin ara tahsilatları ayrı bölümde değil, kurye kartının içinde durur.
2. **Önce sonuç, sonra ayrıntı.** Ekranda önce özet rakam ya da durum görünür. Ayrıntı ona dokununca açılır. Her rakam "bu nereden geldi" sorusuna bir dokunuşla cevap vermelidir.
3. **En kısa yol.** Sık yapılan iş en fazla iki dokunuşta biter. Ana eylem ekranda görünür yerde, başparmağın ulaştığı alt yarıdadır.
4. **İyi varsayılanlar.** Bilinen bilgi tekrar sorulmaz. Son sipariş, müşterinin özel fiyatı, beklenen tutar ve kuryenin adı önceden doldurulur. Kullanıcı yalnız farkı yazar.
5. **Hatayı önle, sonra düzelt.** Yanlış girilebilecek yerde seçenek sunulur: çip, hazır tutar, "Hepsini al" düğmesi. Geri alınabilir işlemde onay sorulmaz, işlem yapılır ve sonucu bildirimle söylenir. Geri alınamaz para işleminde kaydırarak onay kullanılır.

   Bildirimin içinde "Geri al" düğmesi prototipte henüz yok. Bugün geri alma, işlemin kendi yerinden yapılır: "Hepsini aldım" yerine görünen "Geri al" bağlantısı, kapanan günün şeridindeki "Geri al" gibi. Bildirime düğme eklenecekse önce Bölüm 7'deki bildirim tanımına eklenir.
6. **Her işlemin sonucu görünür.** Kaydedilen her şey için kısa bir bildirim çıkar. Rakam değişiyorsa sayarak değişir. Kullanıcı "oldu mu" diye merak etmez.
7. **Durumu söyle, suçlama.** Engel varsa sebebini ve çözümünü aynı cümlede söyle: "Önce açık siparişleri kapatın: 3 açık sipariş var". Pasif düğmede de eksik olanı yaz.
8. **Az ama tam.** Ekrana yalnız o an gereken bilgi konur. Seyrek gereken bilgi satıra, pencereye ya da alt sayfaya taşınır, ama silinmez.
9. **Aynı iş, aynı görünüm.** Aynı tür işlem uygulamanın her yerinde aynı kalıpla yapılır. Ör. tahsilat almak her yerde aynı pencere, kapatmak her yerde aynı onay.
10. **İnternetsiz de çalışır.** Her kayıt önce telefona yazılır. Gönderilmemiş kayıt `CloudOff` ile işaretlenir, kullanıcı işine devam eder. Akış hiçbir zaman "internet yok" diye durmaz.

### 12.3 Hangi ihtiyaç, hangi kalıp

| İhtiyaç | Kalıp |
|---|---|
| Tek bir önemli rakam ve onunla ilgili ana eylem | Ana koyu kart (ekranda bir tane) |
| Bir rakamın nereden geldiğini göstermek | Rakamı dokunulabilir yap, döküm penceresi aç |
| Sırayla bitirilecek işler | Yapılacaklar listesi: sayaç, ilerleme çubuğu, numaralı adım kartları |
| 2–6 seçenekten biri | Çip dizisi |
| Önceki girişlerden hızlı seçim | `Picks` |
| Bir ayarı açıp kapatmak | `Toggle`, yalnız ayar için |
| Kısa döküm ya da tek işlem formu | `Sheet` |
| 7'den uzun liste, arama ya da süzme gereken döküm | `Page`, üstte arama ve çipler |
| Para girişi | `Amount` ve hazır tutar düğmeleri |
| Geri alınamaz para işlemi (kapatma, devretme) | `SlideConfirm` |
| Geri alınabilir işlem | Doğrudan yap, bildirimde "Geri al" ver |
| Silme ya da iptal | Aynı pencerede onay görünümü, `coral` düğme |
| Kullanıcının bir şeyi kaçırmaması | Ekranın üstünde tıklanabilir uyarı kutusu |
| Arka planda olan bir şey (eşitleme, gönderim) | Küçük durum ikonu ve bildirim, akışı kesen pencere yok |
| Geçmiş kayda bakmak | Aynı ekranın salt okunur hâli |

### 12.4 Canlı uygulamadaki bir özelliği taşırken

Canlıda olup prototipte olmayan bir özellik birebir kopyalanmaz. Önce ne işe yaradığı anlaşılır, sonra bu tasarım diliyle yeniden kurulur.

1. **Ne iş görüyor?** Özelliğin kullanıcıya verdiği bilgiyi ya da yaptırdığı işi tek cümleyle yaz.
2. **Prototipte karşılığı var mı?** Aynı bilgi ya da iş prototipte başka bir yerde, başka bir biçimde zaten olabilir. Varsa o genişletilir.
3. **Doğru yer neresi?** 12.2'deki birinci ilkeye göre, bilginin kullanıldığı ekrana ve bölüme yerleştirilir.
4. **Doğru kalıp hangisi?** 12.3'teki tablodan seçilir. Canlıdaki görünüm (ör. içerik açmak için açma kapama düğmesi) bu tabloya uymuyorsa tablodaki kalıp kullanılır.
5. **Ne sadeleşir?** Yeni alan eklenince ekranda tekrar eden ya da gereksizleşen bir şey varsa kaldırılır.
6. **Davranış farkı var mı?** Canlıdaki kural prototipten farklıysa (ör. açık sipariş varken gün kapanmaması) bu fark sessizce uygulanmaz, açıkça belirtilir.

### 12.5 Önce öneri, sonra kod

Basit olmayan her eklemede (yeni bölüm, yeni pencere, yeni akış, ekran düzeninde değişiklik) kod yazılmadan önce kısa bir öneri sunulur.

Öneriler tek tek değil, aşama başında toplu sunulur. Aşama, `docs/tasarim/ENVANTER.md`deki bir dilimdir. Aşamanın planı ve içindeki öneriler bir kez onaylanır, sonra aşama bitene kadar yeniden sorulmaz. Bu, CLAUDE.md'deki "yalnız ilk plan onaya sunulur" kuralıyla aynı şeydir.

Aşama sırasında planda olmayan bir durum çıkarsa durulmaz. Bölüm 14'teki "eksik bilgi" kuralı uygulanır: en yakın kalıp seçilir, fark ENVANTER.md'ye not edilir, aşama sonunda raporda ayrıca gösterilir.

Öneride şunlar bulunur:

- Alanın amacı ve kimin için olduğu (12.1)
- Ekranda nereye konacağı ve neden orası
- Hangi kalıp ve bileşenlerle kurulacağı (12.3, Bölüm 7)
- Bu yüzden kaldırılacak ya da birleşecek şeyler
- Düşünülen ama seçilmeyen bir alternatif ve neden seçilmediği
- Boş, hata, çevrimdışı, salt okunur ve rol durumlarında nasıl görüneceği

Tek satırlık metin değişikliği ya da bu dosyadaki bir kalıbın birebir tekrarı için öneri gerekmez.

### 12.6 Bitince kendine sor

- Kullanıcı bu ekrana ilk kez bakınca ne yapması gerektiğini 3 saniyede anlıyor mu?
- Ana eylem tek ve belirgin mi?
- Her rakam dokununca açıklanıyor mu?
- Aynı bilgi ekranda iki kez geçiyor mu?
- Ekran öncekinden daha mı kalabalık oldu? Olduysa neyi sadeleştirebilirim?
- Prototipteki komşu ekranlarla yan yana koyunca aynı ürünün parçası gibi mi?

---

## 13. Yeni bir alan eklerken kontrol listesi

1. **Nereye ait?** Bu bilgi ekranda zaten bir yerde var mı? Varsa yeni bölüm açılmaz, var olan kart ya da satır genişletilir.
2. **Hangi kalıp?** Satır mı (`KRow`), kutu mu (özet kutucuğu), adım kartı mı, pencere mi, sayfa mı? Bölüm 7 ve 8'den seçilir.
3. **Hangi bileşenler?** Yalnız Bölüm 7'deki bileşenler kullanılır. Yeni bileşen gerekirse bu dosyaya eklenir.
4. **Renk ve ikon:** Anlam renkleri tablosu ve ikon tablosu dışına çıkılmaz.
5. **Ölçüler:** Yazı, boşluk, köşe ve yükseklik tablolardan alınır.
6. **Durumlar:** Boş, yükleniyor, hata, çevrimdışı, salt okunur ve rol (patron, tezgâh, kurye) durumlarının her biri düşünüldü mü?
7. **Metin:** Bölüm 9'a uyuyor mu? Düğme fiille başlıyor mu? Tutar `fmt()` ile mi yazıldı?
8. **Dokunma:** Tıklanan her şey `press` sınıfı taşıyor mu? 44 px'ten büyük mü? İkon düğmede `aria-label` var mı?
9. **Uzunluk:** Ekrandaki bölüm sayısı 6'yı geçti mi? Geçtiyse birleştir.
10. **Karşılaştırma:** Prototipteki benzer ekranın yanına koyunca aynı uygulamanın parçası gibi görünüyor mu?
11. **Deneyim:** Bölüm 12'deki ilkelere uyuyor mu? Basit olmayan bir eklemeyse önce öneri sunuldu mu (12.5)? Bitince 12.6'daki sorular soruldu mu?

---

## 14. Prototipten uygulamaya aktarma

Uygulama Flutter'dır, prototipin web sınıfları kopyalanmaz. Her değerin ve bileşenin uygulamada tek bir karşılığı vardır. Ekran kodu yalnız bunları kullanır. Ekranda ham `Color(...)`, sayı olarak yarıçap ya da boşluk, `BoxShadow` ya da `TextStyle` yazılmaz.

### Değerler

| Prototip | Uygulama (`apps/mobile/lib/theme/`) |
|---|---|
| Renk değişkenleri (`--ink`, `--butter`…) ve saydamlık (`bg-line/[.06]`) | `SipTokens` (`tokens.dart`). Saydamlık aynı oranla `withValues(alpha:)` |
| Köşe yuvarlaklığı tablosu | `SipRadius` |
| Boşluklar (`px-5`, `gap-3`…) | `SipSpace` |
| `soft`, `lift`, pencere gölgesi | `SipGolge` |
| `glass` | `SipCam` ve `SipCamKutu` |
| `mesh-bg` | `SipMeshZemin` |
| Yazı ölçeği (Bölüm 3) | `SipText` (`typography.dart`), font `sipFontBody` |
| `a-*` süreleri ve eğri | `SipHareket` |
| `press`, `press-sm` | `SipDokun` (`olcekle`) |
| `tnum` | `FontFeature.tabularFigures()`, `SipText` içinde hazır |
| İkonlar | `SipIcon` ve `SipLucide` |

### Bileşenler

| Prototip | Uygulama |
|---|---|
| `Pill` | `SipButon` (boyut `SipButonBoy`) |
| `Round` | `SipIkonButon` |
| `MenuBtn` | `SipMenuDugmesi` |
| `Chip` | `SipCip` |
| `Picks` | `SipSecenekler` |
| `Toggle` | `SipToggle` (topuz `SipKnob`) |
| `Input`, `Search` | `SipInput`, `SipArama` |
| `FGroup`, `FRow` | `SipFormGrubu`, `SipFormSatiri` |
| `Amount` | `SipTutarAlani` |
| `SlideConfirm` | `SipKaydirOnay` |
| `Sheet` | `sipSheet` (`overlays.dart`) |
| Toast | `SipToast` |
| `Empty` | `SipBosDurum` |
| `Badge`, durum etiketi | `SipPil`, `SipDurumPili` |
| Uyarı kutusu | `SipNotKutusu` |
| `SectionHead` | `SipBolumBaslik` |
| Bento kutusu | `SipBento` |
| `Avatar` | `SipAvatar` (müşteride kullanılmaz) |
| `KHead`, `KRow`, `KTag`, `KFoot` | Henüz ortak bileşen değil. İlk kullanıldığı işte `lib/theme/components/` altına eklenir ve bu tabloya yazılır |

Tabloda karşılığı olmayan bir prototip bileşeni gerekirse ekran içinde yazılmaz. Önce `lib/theme/components/` altına ortak bileşen olarak eklenir, sonra bu tabloya satırı yazılır.

### Diğer kurallar

- **Yardımcılar:** `fmt` için `sipTutar` ve `sipPara` kullanılır (`bicim.dart`, kuruş girdisiyle). Sayı için `sipSayi`, telefon için `sipTelefon`. `hm`, `elapsed`, `dat` ve `norm` için karşılık yoksa aynı davranışla `bicim.dart`a eklenir.
- **Metinler:** Prototipteki metin birebir alınır. Uygulamada ekran metni widget testlerinin sözleşmesidir. Metin değişince ilgili test bilerek güncellenir.
- **Doğruluk kontrolü:** Aktarılan ekranın golden PNG görüntüsü alınır. Prototipteki aynı ekranın 430×900 görüntüsüyle yan yana karşılaştırılır. Her bölüm, sıra, yazı ve boşluk aynı olmalıdır. Fark varsa prototip esastır, fark kapanmadan ekran bitmiş sayılmaz.
- **Hız:** Liste, sekme ya da ana sorguya dokunan aktarım CLAUDE.md'deki hız denetimine uyar: büyük liste tembel kurulur, sorgu denetim listesine eklenir.
- **Eksik bilgi:** Prototipte karşılığı olmayan bir durum çıkarsa tahmin edilmez. Bu dosyadaki kalıplardan en yakını uygulanır, fark `docs/tasarim/ENVANTER.md`ye not edilir.

### Claude Code için kalıcı talimat (CLAUDE.md'ye eklenecek)

```
Arayüzle ilgili her işte önce DESIGN.md dosyasını oku ve ona uy.
- Yalnız DESIGN.md'deki renk, yazı boyutu, boşluk, köşe, gölge ve bileşenleri kullan. Uygulamada bunların karşılığı DESIGN.md Bölüm 14'teki tablodadır (lib/theme). Ekranda ham değer yazma. Yeni bir değer ya da bileşen gerekiyorsa aşama önerisinde belirt.
- Prototipte olmayan bir şey eklerken (yeni özellik ya da canlı uygulamadan taşınan bir alan) DESIGN.md Bölüm 12'deki kullanıcı deneyimi ilkelerine göre tasarla. Canlıdaki görünümü birebir kopyalama, işlevini anla ve en mantıklı yere, en uygun kalıpla yeniden kur.
- Basit olmayan eklemeleri Bölüm 12.5'teki gibi aşama başında toplu öneri olarak sun. Aşama onaylandıktan sonra bitene kadar yeniden sorma. Planda olmayan durumda en yakın kalıbı uygula ve ENVANTER.md'ye not et.
- Yeni alan eklerken DESIGN.md Bölüm 13'teki kontrol listesini uygula ve sonunda hangi maddeleri nasıl karşıladığını yaz.
- Prototipten ekran aktarırken bölüm sırasını, metinleri, ikonları ve ölçüleri birebir koru. Prototipte olmayan bir şey eklemen gerekirse ayrıca belirt.
- Aynı bilgiyi iki yerde gösterme. İçerik açmak için açma kapama düğmesi kullanma.
```
