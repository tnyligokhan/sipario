import 'package:drift/drift.dart';

// TABLOLAR İKİYE BÖLÜNDÜ (2026-08-17, 500 satır kuralı — 566 satırdı): işletme/altyapı
// tabloları ayrı parçada. `part` seçildi ki üretilmiş `.g.dart` hiç değişmesin.
part 'tables_isletme.dart';

/// Yerel Drift şeması — sunucu tablolarının istemci aynası. İstemci TEK KİRACIDIR (cihazda tek
/// bayi oturur), bu yüzden tablolarda tenant_id YOKtur; izolasyon sunucuda RLS ile, istemcide
/// oturumla sağlanır.
///
/// SÖZLEŞME (DECISIONS Faz 0 — native arayan-tanıma tarafı bu dosyayı SALT-OKUNUR açar):
///  - dosya adı: sipario.db
///  - tablo `customers` (id, name, note, balance_kurus) ve `customer_phones`
///    (id, customer_id, phone_e164, phone_last10, label, is_primary)
///  - `phone_last10` üzerinde indeks (1 sn arayan-tanıma bütçesinin dayanağı)
/// Bu üçü DEĞİŞTİRİLEMEZ; native taraf aynı kalır.
///
/// Para her yerde int kuruş. Zaman alanları ISO8601 metin (sunucudan düzeltilmiş occurred_at
/// olduğu gibi saklanır; LWW karşılaştırması metin/tarih üzerinden yapılır). Tombstone: deleted_at.

class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// ARAMA VE SIRALAMA ANAHTARI (v28, 2026-09-12) — `name`in Türkçe katlanmış ASCII karşılığı.
  ///
  /// NEDEN AYRI KOLON, sorgu anında `lower()` DEĞİL: SQLite'ın `lower()`ı da `LIKE`ı da yalnız
  /// ASCII'yi katlar; Türkçe harfler için hiçbir yerleşik çözüm YOKTUR. Katlamayı Dart'ta bir kez
  /// yapıp SAKLAMAK, her sorguda yapılamayacak olanı mümkün kılar (gerekçe ve saha ölçümü
  /// `ad_anahtari.dart`ta).
  ///
  /// NOT NULL DEFAULT '': yükseltmede kolon boş doğar, göç adımı Dart tarafında DOLDURUR.
  /// Nullable bırakmak "boş mu, henüz hesaplanmadı mı" ayrımını her sorguya taşırdı.
  TextColumn get nameFolded => text().withDefault(const Constant(''))();

  TextColumn get note => text().nullable()();

  /// MÜŞTERİ KODU (100, 101, 102…) — kiracı içinde sıralı, SUNUCU atar (v11, 2026-07-29).
  ///
  /// Nullable ve istemci tarafından ÜRETİLMEZ: sıra numarası tek bir dağıtıcı ister. İki cihaz
  /// çevrimdışıyken kendi numarasını üretseydi ikisi de aynı sayıyı alır, senkronda biri
  /// değiştirilmek zorunda kalırdı — bayinin kâğıda yazdığı numara ertesi gün başka bir müşteriye
  /// ait olurdu. Bu yüzden kod, senkron cevabıyla GELİR; henüz senkronlanmamış müşteride `null`
  /// durur ve arayüz yerine nötr bir işaret çizer (uydurma numara YAZILMAZ).
  IntColumn get code => integer().nullable()();

  /// OKUMA-MODELİ ÖNBELLEĞİ (DECISIONS: kaynak defterdir). Native arayan-tanıma bunu tek satır okur.
  IntColumn get balanceKurus => integer().withDefault(const Constant(0))();

  /// FAVORİ ÜRÜNLER — bu müşterinin "her zamanki" ürünleri (kullanıcı isteği 2026-08-11).
  /// İçerik JSON DİZİDİR: `["urun-1","urun-2"]`. null/boş = favori yok.
  ///
  /// NEDEN AYRI TABLO DEĞİL (karar verildi): müşteri satırı zaten LWW ile senkronlanıyor ve
  /// favori listesi tam olarak "bu müşterinin bir alanı"dır — iki cihaz farklı liste yazarsa
  /// çözüm LWW'nin kendisidir. Ayrı bir senkron varlığı (yeni entity_type, yeni tombstone,
  /// yeni çakışma kuralı, yeni pull dalı) bu bayi ölçeğinde taşınmayacak bir maliyettir.
  ///
  /// SIRA BAYİNİN TERCİHİDİR ve korunur (küme değil, DİZİ): bayi en çok sattığını başa alır.
  /// Çözümleme TEK yerdedir (`customer_repository.dart::favoriIdleriCoz`) ve bozuk/eski metinde
  /// çökmez, boş listeye düşer — sahadaki bir cihazda elle bozulmuş bir alan, müşteri ekranının
  /// tamamını açılmaz yapamaz.
  TextColumn get favoriteProductIds => text().nullable()();

  /// ÜRÜN TERCİHLERİ (kullanıcı isteği 2026-08-18) — JSON nesne: `{urunId: {cikarilan, eklenen}}`.
  ///
  /// "İşletmede her seferinde bunu sormak istemeyebilir": aynı müşteri her hafta "soğansız"
  /// diyor. Tercih burada durur ve o ürün o müşteriye eklenirken KENDİLİĞİNDEN uygulanır.
  ///
  /// [favoriteProductIds] ile AYNI gerekçeyle müşterinin bir ALANIDIR (ayrı senkron varlığı
  /// değil): tam olarak "bu müşterinin bir tercihi"dir ve iki cihaz farklı yazarsa çözüm LWW'nin
  /// kendisidir. Çözümleme TEK yerdedir (`data/urun_secenekleri.dart`) ve bozuk metinde çökmez.
  TextColumn get productOptionsJson => text().nullable()();

  /// MÜŞTERİYE ÖZEL BİRİM FİYAT (saha, 2026-11-05) — JSON nesne: `{urunId: kurus}`.
  ///
  /// [productOptionsJson] ile aynı gerekçeyle müşterinin bir ALANIDIR. Çözümleme TEK yerdedir
  /// (`data/musteri_fiyatlari.dart`). Fiyat sipariş anında satıra kopyalanır; bu alanın değişmesi
  /// eski siparişleri etkilemez.
  TextColumn get productPricesJson => text().nullable()();

  /// KARA LİSTE damgası (null = kara listede değil) — v12.
  ///
  /// `deletedAt` İLE KARIŞTIRILMAMALI, ikisi ayrı karardır: silinen müşteri listeden DÜŞER,
  /// kara listedeki müşteri listede KALIR ve rozetiyle görünür. Bayi ödemeyen müşteriyi gözden
  /// kaybetmek istemez — tam tersine görünsün ki borcunu takip etsin; kısıtlanan tek şey ona
  /// YENİ SİPARİŞ açmaktır.
  TextColumn get blacklistedAt => text().nullable()();

  // LWW meta + tombstone
  TextColumn get updatedOccurredAt => text()();
  TextColumn get updatedDeviceId => text().nullable()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_phones_last10', columns: {#phoneLast10})
@TableIndex(name: 'idx_phones_customer', columns: {#customerId})
class CustomerPhones extends Table {
  TextColumn get id => text()();
  TextColumn get customerId => text()();
  TextColumn get phoneE164 => text()();
  TextColumn get phoneLast10 => text()();
  TextColumn get label => text().nullable()();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  TextColumn get updatedOccurredAt => text()();
  TextColumn get updatedDeviceId => text().nullable()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Sorgu dizinleri: bkz. `sorgu_dizinleri.dart` — her açılışta IF NOT EXISTS ile kurulur.
@TableIndex(name: 'idx_addresses_customer', columns: {#customerId})
class CustomerAddresses extends Table {
  TextColumn get id => text()();
  TextColumn get customerId => text()();
  TextColumn get label => text().nullable()();
  TextColumn get addressText => text()();

  /// Bölge/semt (tasarım: "Bölge" — Kepez/Muratpaşa/Lara). Adres satırının yanında gösterilir.
  TextColumn get region => text().nullable()();

  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  TextColumn get updatedOccurredAt => text()();
  TextColumn get updatedDeviceId => text().nullable()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_products_barcode', columns: {#barcode})
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get unitPriceKurus => integer()();
  TextColumn get unit => text().withDefault(const Constant('adet'))();

  /// Barkod (tasarım: POS'ta okutarak ekleme). TEKİL DEĞİL — çevrimdışı iki cihaz aynı barkodu
  /// girerse kayıt reddedilip kaybolurdu; UI uyarır, veri kabul edilir (sunucuda da aynı çizgi).
  TextColumn get barcode => text().nullable()();

  /// Sunucudan gelen görsel İŞARETÇİSİ (blob değil). Yükleme boru hattı (nesne deposu) AÇIK iş.
  TextColumn get imageUrl => text().nullable()();

  /// YALNIZ CİHAZ-YEREL: kullanıcının bu cihazda seçtiği görselin dosya yolu. Senkronlanmaz
  /// (sunucu payload'ında karşılığı yok) — imageUrl gelene kadar POS karosunu doldurur.
  TextColumn get imageLocalPath => text().nullable()();

  /// SEÇENEK LİSTESİ (kullanıcı isteği 2026-08-18) — JSON dizi: `[{ad, varsayilan, ekKurus}]`.
  ///
  /// Ürünün İÇİNDEKİLERİ + eklenebilir ekstralar. "Dürümde soğan var mı?" sorusunun cevabı
  /// burada durur ve sipariş alan kişi tek dokunuşla çıkarır. null = ürünün seçeneği yok — su
  /// bayisi gibi işletmelerde ürünlerin çoğu böyledir ve hiçbir ekranda ek gürültü doğurmaz.
  ///
  /// Gerekçe ve biçim `data/urun_secenekleri.dart` başlığında.
  TextColumn get optionsJson => text().nullable()();

  /// KATEGORİ (dilim 8, 2026-12-15): `su|tup|icecek|gida|temizlik|ekipman` — liste
  /// `data/urun_kategorileri.dart`. null = kategorisiz (eski ürün); uydurulmaz, "Gıda"ya sürülmez.
  TextColumn get category => text().nullable()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get updatedOccurredAt => text()();
  TextColumn get updatedDeviceId => text().nullable()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_orders_customer_occurred', columns: {#customerId, #occurredAt})
@TableIndex(name: 'idx_orders_status_occurred', columns: {#status, #occurredAt})
@TableIndex(name: 'idx_orders_occurred', columns: {#occurredAt})
@TableIndex(name: 'idx_orders_assigned', columns: {#assignedUserId})
class Orders extends Table {
  TextColumn get id => text()();
  TextColumn get customerId => text().nullable()();

  /// SİPARİŞ KODU (#248) — kiracı içinde sıralı, SUNUCU atar (v11, 2026-07-29).
  /// Gerekçe ve null davranışı `Customers.code` ile birebir aynıdır.
  IntColumn get code => integer().nullable()();

  /// ÖNBELLEK — kaynak assigned/unassigned order_events (FAZ 4). Hangi kuryeye atandığı; en son
  /// atama olayından türer. Tek kişilik bayide UI'da hiç görünmez (BRIEF), sunucu her zaman destekler.
  TextColumn get assignedUserId => text().nullable()();

  /// ÖNBELLEK — kaynak `delivered` order olayının payload'ı. TESLİMİ FİİLEN KİM YAPTI
  /// (2026-08-20 kullanıcı kararı: "uygulamada yapılan her işlem giriş yapılan hesaba bağlanır").
  ///
  /// [assignedUserId] İLE KARIŞTIRILMAZ ve ikisi de gereklidir: atama bir NİYETTİR ("bunu Ali
  /// götürecek"), bu alan bir OLGUDUR ("götüren patron oldu"). Gün özeti teslimat sayısını ve
  /// günün veresiyesini atamadan okuduğu sürece, patronun kendi yaptığı teslimat Ali'nin
  /// hesabına yazılıyordu — üstelik parası (`ledger_entries.collected_by_user_id`) patronda
  /// kalarak: aynı olayın iki yarısı iki ayrı kişiye gidiyordu.
  ///
  /// ESKİ SATIRLARDA NULL'dur ve okuma katmanı null'da atamaya düşer: o teslimlerin kim
  /// tarafından yapıldığı kayıtlı DEĞİLDİR ve uydurulmaz — geçmiş günler eskisi gibi görünür.
  TextColumn get deliveredByUserId => text().nullable()();

  /// ÖNBELLEK — yalnız bu cihazda; en son `delivered` olayının `occurred_at`ı (v41, 2026-12-17).
  /// TESLİMİN GÜNÜ buradan okunur, [occurredAt]dan DEĞİL: dün açılıp bugün teslim edilen
  /// sipariş dünün teslimatlarına ve cirosuna yazılıyordu (kullanıcı bildirdi). Sunucu bu alanı
  /// göndermez; `_recompute` ve `teslimZamanlariniTazele` olay günlüğünden türetir.
  TextColumn get deliveredAt => text().nullable()();

  /// ÖNBELLEK — kaynak order_events (DECISIONS). status: open|delivered|cancelled.
  TextColumn get status => text().withDefault(const Constant('open'))();
  IntColumn get totalKurus => integer().withDefault(const Constant(0))();
  TextColumn get paymentType => text().nullable()();
  TextColumn get note => text().nullable()();

  /// ÖNBELLEK — kaynak `sort_set` order_events. Elle sıralama (sürükle-bırak rota sırası);
  /// assigned_user_id ile birebir aynı türetme deseni, iki cihaz aynı sırayı bulur.
  IntColumn get sortIndex => integer().nullable()();

  TextColumn get occurredAt => text()();
  TextColumn get createdDeviceId => text().nullable()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_order_lines_order', columns: {#orderId})
class OrderLines extends Table {
  TextColumn get id => text()();
  TextColumn get orderId => text()();
  TextColumn get productId => text().nullable()();

  /// SATIRDA saklanır (DECISIONS: siparişin çekildiği andaki gerçek).
  TextColumn get productName => text()();
  IntColumn get unitPriceKurus => integer()();

  /// Birim de satırda saklanır (fiyat/ad ile aynı gerekçe: o anki gerçek).
  TextColumn get unit => text().nullable()();

  /// SATIR NOTU (kullanıcı isteği 2026-08-11) — "buzlu olsun", "kapıya bırak", "faturalı".
  ///
  /// `Orders.note` İLE KARIŞTIRILMAMALI: o siparişin tamamına ait tek nottur ("zili çalma"),
  /// bu ise TEK KALEME aittir. İkisini aynı alana yazmak, üç kalemlik bir siparişte hangi
  /// kalemin notlu olduğunu kaybettirirdi — kurye kapıda yanlış ürünü teslim eder.
  /// Satırda saklanır (ad/fiyat/birim ile aynı gerekçe: siparişin çekildiği andaki gerçek).
  TextColumn get note => text().nullable()();

  /// SEÇİLEN SEÇENEKLER (kullanıcı isteği 2026-08-18) — JSON: `{cikarilan:[…], eklenen:[…]}`.
  ///
  /// SATIRDA saklanır ve KENDİ KENDİNE YETER: çıkarılan malzemenin adı ve eklenenin FİYATI
  /// burada durur, ürüne bakılarak çözülmez ([unitPriceKurus]/[productName] ile aynı kural —
  /// "siparişin çekildiği andaki gerçek"). Menü yarın değişse bile dünkü sipariş "soğansız" der.
  ///
  /// ⚠️ [note] ALANI DA DOLDURULUR: seçimin insan okunur özeti oraya yazılır, çünkü sipariş
  /// detayı, kurye ekranı ve geçmiş o alanı ZATEN çiziyor. Yapılandırılmış veri makine için,
  /// not metni ekranlar için — ikisi aynı gerçeğin iki okuyucusuna bakar.
  TextColumn get optionsJson => text().nullable()();

  /// "Serbest satır" (katalogda olmayan tek seferlik iş). AÇIK bayrak: productId'nin null olması
  /// yeterli ayırt edici değildir (silinmiş ürünün satırı da null olabilir).
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  IntColumn get qty => integer()();

  /// SATIR İSKONTOSU (saha, 2026-11-05) — satırın tamamından düşülen kuruş.
  /// [lineTotalKurus] bundan SONRAKİ tutardır: `unitPriceKurus * qty - discountKurus`.
  IntColumn get discountKurus => integer().withDefault(const Constant(0))();

  IntColumn get lineTotalKurus => integer()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Sipariş olay aynası (APPEND). client_event_id ile tekil — sunucudan geri gelen kendi olayımızı
/// veya başka cihazın olayını "yoksa ekle" mantığıyla uygular (çift eklemez).
@TableIndex(name: 'idx_order_events_order', columns: {#orderId})
class OrderEvents extends Table {
  TextColumn get id => text()();
  TextColumn get orderId => text()();
  TextColumn get eventType => text()();
  TextColumn get payload => text().nullable()(); // json
  TextColumn get clientEventId => text()();
  TextColumn get occurredAt => text()();
  TextColumn get deviceId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {clientEventId},
      ];
}

/// Defter aynası (APPEND-ONLY — kırmızı çizgi #2). Bakiye buradan türer; istemci ezmez.
/// FAZ 3: entry_type debit(+borç)|credit|payment(−borç)|correction. amount_kurus İMZALI (çift-satır).
/// paymentType yalnız payment'ta (nakit|kart|havale) — kasa gruplaması. reversesEntryId ters kayıt.
@TableIndex(name: 'idx_ledger_customer_occurred', columns: {#customerId, #occurredAt})
@TableIndex(name: 'idx_ledger_related_order', columns: {#relatedOrderId})
@TableIndex(name: 'idx_ledger_occurred', columns: {#occurredAt})
@TableIndex(name: 'idx_ledger_reverses', columns: {#reversesEntryId})
class LedgerEntries extends Table {
  TextColumn get id => text()();
  TextColumn get customerId => text().nullable()();
  TextColumn get entryType => text()();
  IntColumn get amountKurus => integer()();
  TextColumn get paymentType => text().nullable()();

  /// FAZ 4: tahsilatı KİM aldı (kasa devri mutabakatının dayanağı). Nullable + geriye null; kasa
  /// özeti etkilenmez (hâlâ payment_type bazlı). Kuryenin beklenen nakiti bu alandan hesaplanır.
  TextColumn get collectedByUserId => text().nullable()();

  TextColumn get relatedOrderId => text().nullable()();
  TextColumn get reversesEntryId => text().nullable()();
  TextColumn get note => text().nullable()();

  /// Gider kategorisi (Yakıt, Yemek…; dilim 6, 2026-12-11). Yalnız 'expense' satırında dolu;
  /// eski kayıtlarda null kalır ve "Diğer"e sürülmez (sunucu kısıtı da aynı).
  TextColumn get category => text().nullable()();
  TextColumn get occurredAt => text()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get clientEventId => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Kasa devri (FAZ 4) — APPEND-ONLY kalıcı mutabakat aynası. Kurye gün sonu kasayı patrona devreder.
/// counted (sayılan) − expected (beklenen, anlık snapshot) = diff (kanıt olarak durur). Silme/güncelleme
/// YOK; düzeltme yeni devir kaydıyla. id ile tekil — sunucudan geri gelen kaydı "yoksa ekle" ile uygular.
class CashHandovers extends Table {
  TextColumn get id => text()();
  TextColumn get fromUserId => text()();          // kurye (kasayı devreden)
  TextColumn get toUserId => text().nullable()();  // patron (kasayı alan)
  IntColumn get countedCashKurus => integer()();
  IntColumn get expectedCashKurus => integer()();
  IntColumn get diffKurus => integer()();
  TextColumn get periodStart => text().nullable()();

  /// İPTAL KAYDI (kullanıcı kararı 2026-08-13): dolu ise bu satır bir devri GERİ ALIR ve iptal
  /// edilen devrin id'sini taşır. `ledger_entries.reversesEntryId` deseninin birebir aynısı.
  ///
  /// NEDEN KOLON, NEDEN SİLME DEĞİL: BRIEF kırmızı çizgi #2 — para kayıtları silinmez/ezilmez.
  /// Yanlış alınmış bir ara tahsilat gerçekten OLMUŞ bir olaydır (patron kuryeden para aldı,
  /// sonra iade etti); satırı yok etmek defterin "ne olduğunu" değil "ne olduğunu sandığımızı"
  /// anlatır hâle getirirdi. İptal, ters işaretli İKİNCİ bir satırdır: orijinal kanıt olarak
  /// yerinde durur, toplam kendiliğinden düzelir.
  ///
  /// NEDEN `day_closings.cash_handover_id` gibi İLİŞKİDEN türetilemedi: orada ilişkinin sahibi
  /// KARŞI TARAFTIR (kapanış deviri işaret eder) ve o yüzden kolon gereksizdi. Burada geri alan
  /// da alınan da aynı tablodadır; ilişkiyi taşıyacak başka bir yer yok.
  TextColumn get reversesHandoverId => text().nullable()();

  TextColumn get occurredAt => text()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

