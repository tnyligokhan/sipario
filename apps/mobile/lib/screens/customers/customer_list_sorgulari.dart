// MÜŞTERİ LİSTESİ SORGULARI — ekranın okuduğu her şey.
//
// NEDEN AYRI DOSYA: `customer_list_screen.dart` 553 satıra çıkmıştı (depo sınırı 500). Ayrım
// KONUYA göre ve zaten dosyanın içindeki "Sorgular" banner'ıyla çizilmişti: yukarısı EKRAN
// (widget ağacı, dokunuşlar, kapılar), burası VERİ (sıra kuralı, arama normalizasyonu, kurye
// kapsamı). İkisi ayrı sorulardır ve sorgular ekrandan bağımsız, saf async testle sınanır.
//
// NEDEN `part` (ayrı kütüphane değil): `watchCustomerRows` · `watchCustomers` · `watchDebtCount`
// mevcut testlerin ve başka ekranların `customer_list_screen.dart`tan import ettiği ADLARDIR.
// Ayrı kütüphane yapmak ya her çağrı yerini değiştirmeyi ya da bir `export` köprüsü kurmayı
// gerektirirdi; `part` ile hiçbir çağrı yeri DEĞİŞMEZ. Aynı desen: `tables.dart` →
// `tables_isletme.dart`, `pos_catalog.dart` → `pos_karosu.dart`.

part of 'customer_list_screen.dart';

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Sorgular
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Liste satırının verisi: müşteri + görüntü telefonu + birincil adres.
typedef CustomerRow = ({Customer customer, String? phone, CustomerAddressesData? adres});

/// LİSTENİN TEK SIRA KURALI: "en son kaydedilen en üstte" (kullanıcı isteği 2026-08-06).
///
/// ESKİDEN ADA GÖREYDİ ve kullanıcıya RASGELE görünüyordu: SQLite'ın varsayılan BINARY
/// collation'ı baytları karşılaştırır, Türkçe harfler (Ç Ğ İ Ö Ş Ü) çok baytlı UTF-8'dir ve
/// TÜM ASCII harflerden SONRA sıralanır — "Şükrü" listenin dibine, "Zeynep"in bile altına düşer.
/// Kullanıcı zaten alfabe aramıyor; az önce kaydettiğini arıyor.
///
/// Terimler:
///  1. `code IS NULL DESC` → kodu olmayan müşteri EN ÜSTTE. Kodu sunucu atar; kodsuz kayıt =
///     henüz senkronlanmamış = en yeni. (`NULLS FIRST` yerine bu ifade — sqlite sürümünden
///     bağımsız çalışır.)
///  2. `code DESC` → kod kiracı içinde artan sayaçtır (100, 101, …); büyük kod yeni müşteridir.
///  3. `rowid DESC` → kodsuz gruptaki ayırıcı: yerel INSERT sırası, yani tam olarak "kaydetme
///     sırası". Deterministiktir (aynı milisaniyede üretilen iki UUIDv7'nin sırası değildir).
///
/// `updated_occurred_at` BİLEREK KULLANILMADI: her düzenlemede (ad düzeltme, kara liste, adres)
/// tazeleniyor — tek başına "kayıt sırası" DEĞİLDİR; adı düzeltilen üç yıllık müşteri listenin
/// başına fırlardı. `rowid` UPDATE'te değişmez; senkron da satırları `insertOnConflictUpdate`
/// (yani `INSERT OR REPLACE` DEĞİL) ile yazdığından rowid korunur.
final List<OrderClauseGenerator<$CustomersTable>> _enYeniOnce = [
  (t) => OrderingTerm.desc(t.code.isNull()),
  (t) => OrderingTerm.desc(t.code),
  (t) => OrderingTerm.desc(t.rowId),
];

/// Kullanıcının seçebildiği SIRA (kullanıcı isteği 2026-09-12).
///
/// NEDEN ARTIK SEÇİLEBİLİR: tek sabit sıra ("en son kaydedilen en üstte") 16 müşterilik bir
/// bayide doğru cevaptı — az önce kaydettiğini arayan kullanıcı onu tepede bulur. 9.047
/// müşteri aktarıldığında o kural ANLAMINI YİTİRDİ: hepsi aynı anda yazıldığı için tepedeki
/// sıra bayiye rasgele görünüyor ve listede gezinerek müşteri bulmak imkânsızlaşıyor.
///
/// ALFABETİK SIRA 2026-08-06'DA KALDIRILMIŞTI ve gerekçesi hâlâ geçerliydi: SQLite'ın BINARY
/// collation'ında Türkçe harfler tüm ASCII'den sonra dizilir ("Şükrü" Zeynep'in de altına
/// düşer). Geri getirilebilmesinin TEK sebebi `customers.name_folded`dır — katlanmış ad saf
/// ASCII olduğu için BINARY karşılaştırma artık Türkçe'de de doğru dizer.
enum MusteriSirasi {
  /// Varsayılan — "en son kaydedilen en üstte" (2026-08-06 sözleşmesi korunur).
  eklenme,

  /// Ada göre A→Z. Türkçe doğru: `name_folded` üzerinden (bkz. enum açıklaması).
  ad,

  /// Müşteri koduna göre artan — bayinin eski sisteminden taşınan numara (2–9852).
  kod,

  /// Bakiyeye göre azalan: en çok borçlu üstte. Veresiye takibi için.
  bakiye,

  /// En son sipariş veren üstte (yeni sipariş "Son sipariş verenler" listesi, 2026-12-03).
  /// Hiç siparişi olmayan sona düşer (SQLite'ta DESC sıralamada NULL en sondadır).
  sonSiparis,
}

/// Seçilen sıranın ORDER BY terimleri.
///
/// HER DALIN SONUNDA `rowId` VAR ve bu şart: eşit değerli satırlar (aynı ad, kodsuz müşteriler,
/// sıfır bakiye) arasında SQLite'ın döndürdüğü sıra garanti DEĞİLDİR. Deterministik bir kuyruk
/// terimi olmadan liste her tazelemede kendi içinde yer değiştirir ve kullanıcı "sıralama
/// bozuk" der — düzeltmeye çalıştığımız şikâyetin ta kendisi.
///
/// KODSUZ MÜŞTERİ `kod` SIRASINDA SONA ATILIR: kodu sunucu atar, yani kodsuz kayıt henüz
/// senkronlanmamıştır. Başa koymak, numara arayan bayiye önce numarasızları göstermek olurdu.
List<OrderClauseGenerator<$CustomersTable>> _siraTerimleri(MusteriSirasi sira) =>
    switch (sira) {
      MusteriSirasi.eklenme => _enYeniOnce,
      MusteriSirasi.ad => [
          (t) => OrderingTerm.asc(t.nameFolded),
          (t) => OrderingTerm.asc(t.rowId),
        ],
      MusteriSirasi.kod => [
          (t) => OrderingTerm.asc(t.code.isNull()),
          (t) => OrderingTerm.asc(t.code),
          (t) => OrderingTerm.asc(t.rowId),
        ],
      MusteriSirasi.bakiye => [
          (t) => OrderingTerm.desc(t.balanceKurus),
          (t) => OrderingTerm.asc(t.rowId),
        ],
      MusteriSirasi.sonSiparis => [
          (t) => OrderingTerm.desc(const CustomExpression<String>(
              '(SELECT MAX(o.occurred_at) FROM orders o '
              'WHERE o.customer_id = customers.id AND o.deleted_at IS NULL)')),
          (t) => OrderingTerm.desc(t.rowId),
        ],
    };

/// Aramanın sıra terimleri: kod aranıyorsa tam eşleşen müşteri EN ÜSTE, ardından seçili sıra.
List<OrderClauseGenerator<$CustomersTable>> _aramaSirasi(
  MusteriAramasi arama,
  MusteriSirasi sira,
) =>
    [
      if (arama.kod != null) (t) => arama.oncelik(t)!,
      ..._siraTerimleri(sira),
    ];

/// KURYE KAPSAMI (kullanıcı kararı 2026-08-22) — [kullaniciId] verilirse müşteri listesi
/// YALNIZ o kullanıcının işi olan müşterilerle sınırlanır.
///
/// "İŞİ OLAN" = o siparişe ATANMIŞ ya da onu TESLİM ETMİŞ olmak. İkisi birlikte sorulur ve bu
/// önemli: atama sonradan başkasına geçebilir (`unassigned` → yeniden `assigned`), ama malı
/// fiilen kapıya götüren kişinin o müşteriyi görmeye devam etmesi gerekir — dün teslim ettiği
/// adresi bugün bulamayan kurye, düzeltme yapamaz ve borcu konuşamaz.
///
/// İPTAL/SİLİNMİŞ SİPARİŞ DE SAYILIR: kurye iptal edilen bir siparişin müşterisine zaten
/// gitmiş olabilir. Kapsamı `status`a bağlamak, kuryenin ekranından o kaydı sipariş kapandığı
/// an kaçırırdı.
///
/// SORGUDA, EKRANDA DEĞİL (`watchOrders(assignedTo:)` ile aynı gerekçe): listeyi çekip Dart
/// tarafında elemek, arama sonucuyla birleştiğinde sessizce yanlış olurdu.
Expression<bool> _kuryeKapsami(AppDatabase db, String kullaniciId) {
  final iliski = db.selectOnly(db.orders)
    ..addColumns([db.orders.id])
    ..where(db.orders.customerId.equalsExp(db.customers.id) &
        (db.orders.assignedUserId.equals(kullaniciId) |
            db.orders.deliveredByUserId.equals(kullaniciId)));
  return existsQuery(iliski);
}

/// Liste akışı. Telefon ve adres LEFT JOIN'dir — ikisi de olmayan müşteri de listede kalır.
/// Eşleşme kuralı (kod · telefon · ad) [MusteriAramasi]'dadır.
///
/// [kullaniciId] verilirse liste o kullanıcının kapsamına kısılır ([_kuryeKapsami]); null =
/// bayinin tamamı. Kararı ekran değil YETKİ verir (`yetkiler().tumMusterileriGorme`).
///
/// [limit] verilirse en fazla o kadar MÜŞTERİ döner (seçim listeleri için — sipariş ekranı
/// 9.047 müşterinin hepsini çizmeye çalışırken donuyordu). null = sınırsız.
Stream<List<CustomerRow>> watchCustomerRows(AppDatabase db, String query,
    {String? kullaniciId, MusteriSirasi sira = MusteriSirasi.eklenme, int? limit}) {
  final arama = MusteriAramasi(query);
  final siraTerimleri = _aramaSirasi(arama, sira);
  final kapsam =
      kullaniciId == null ? const Constant(true) : _kuryeKapsami(db, kullaniciId);

  final sel = db.select(db.customers).join([
    leftOuterJoin(
      db.customerPhones,
      db.customerPhones.customerId.equalsExp(db.customers.id) &
          db.customerPhones.deletedAt.isNull(),
    ),
    leftOuterJoin(
      db.customerAddresses,
      db.customerAddresses.customerId.equalsExp(db.customers.id) &
          db.customerAddresses.deletedAt.isNull(),
    ),
  ]);

  // ⚠️ KAPSAM ARAMAYA DA UYGULANIR: yalnız boş sorguda süzmek, kuryenin numarayı yazarak
  // görmemesi gereken müşteriye ulaşması demekti — yetkiyi arama kutusuyla atlatmak.
  final kosul = db.customers.deletedAt.isNull() & arama.eslesme(db) & kapsam;
  if (limit == null) {
    sel.where(kosul);
  } else {
    // SINIR MÜŞTERİ SAYISINA uygulanır, JOIN satırına değil: üç numaralı bir müşteri üç satır
    // üretir ve düz `LIMIT` o yüzden eksik müşteri döndürürdü. Alt sorgu sıralı ilk N kimliği
    // seçer, dış sorgu yalnız onların telefon/adresini birleştirir.
    final ilkler = db.selectOnly(db.customers)
      ..addColumns([db.customers.id])
      ..where(kosul)
      ..orderBy(siraTerimleri.map((f) => f(db.customers)).toList())
      ..limit(limit);
    sel.where(db.customers.id.isInQuery(ilkler));
  }

  // isPrimary terimleri SİLİNEMEZ ve sıra kuralının ARDINDA kalmak zorundadır: aşağıdaki
  // tekilleştirme "ilk gelen satır kazanır" der, yani müşterinin hangi telefon/adresinin
  // görüneceğini bu iki terim seçer. Önlerine geçselerdi yanlış telefon çizilirdi.
  sel.orderBy([
    ...siraTerimleri.map((f) => f(db.customers)),
    OrderingTerm.desc(db.customerPhones.isPrimary),
    OrderingTerm.desc(db.customerAddresses.isPrimary),
  ]);

  return sel.watch().map((rows) {
    // JOIN çarpımını müşteri başına tek satıra indir: ilk gelen (sıralama gereği birincil) kazanır.
    final byId = <String, CustomerRow>{};
    for (final r in rows) {
      final c = r.readTable(db.customers);
      final p = r.readTableOrNull(db.customerPhones);
      final a = r.readTableOrNull(db.customerAddresses);
      final mevcut = byId[c.id];
      byId[c.id] = (
        customer: c,
        phone: mevcut?.phone ?? p?.phoneE164,
        adres: mevcut?.adres ?? a,
      );
    }
    return byId.values.toList();
  });
}

/// Başlıktaki "N borçlu müşteri" için canlı sayım (bakiyesi + olan müşteriler).
///
/// [kullaniciId] LİSTEYLE AYNI KAPSAMI alır ve bu şart: sayaç geniş, liste dar kalsaydı kurye
/// "12 borçlu müşteri" başlığının altında üç satır görür ve dokuzunun nereye gittiğini sorardı.
Stream<int> watchDebtCount(AppDatabase db, {String? kullaniciId}) {
  final count = db.customers.id.count();
  final kapsam =
      kullaniciId == null ? const Constant(true) : _kuryeKapsami(db, kullaniciId);
  final q = db.selectOnly(db.customers)
    ..addColumns([count])
    ..where(db.customers.deletedAt.isNull() &
        db.customers.balanceKurus.isBiggerThanValue(0) &
        kapsam);
  return q.watchSingle().map((r) => r.read(count) ?? 0);
}

/// Müşteri listesi sorgusu (arşivsizler, en son kaydedilen en üstte — bkz. [_enYeniOnce]).
/// Liste ekranı artık [watchCustomerRows]'u kullanır; bu fonksiyon KORUNDU çünkü
/// arama/normalizasyon sözleşmesi doğrudan onun üzerinden test ediliyor. Sıra kuralı ikisinde
/// AYNI olmalı — arama sonucu da aynı mantıkla dizilir.
Stream<List<Customer>> watchCustomers(AppDatabase db, String query,
    {MusteriSirasi sira = MusteriSirasi.eklenme}) {
  final arama = MusteriAramasi(query);
  return (db.select(db.customers)
        ..where((t) => t.deletedAt.isNull() & arama.eslesme(db))
        ..orderBy(_aramaSirasi(arama, sira)))
      .watch();
}
