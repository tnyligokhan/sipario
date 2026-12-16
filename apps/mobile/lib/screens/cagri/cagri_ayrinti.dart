// ÇAĞRI KARTININ ZENGİN BÖLÜMLERİ — prototip CallScreen (dilim 10).
//
// Kartın temel modeli (`CagriKisi`) native kartla ortaktır ve 1 saniyelik bütçeyle kurulur.
// Buradaki ayrıntı ONA EK olarak, kart açılmadan önce ikinci bir adımda okunur ve yalnız Flutter
// kartında çizilir: açık sipariş ve kuryesi, her zamanki siparişi, son hesap hareketleri, bugün
// kaçıncı araması olduğu, kara liste. Native kartın bu bölümleri telefonda süre ölçümüne
// bağlıdır (ENVANTER F.5) ve henüz yoktur.
//
// YETKİ ÇÖZÜCÜDE: kişinin göremeyeceği veri hiç OKUNMAZ (defter yetkisi yoksa hareketler,
// sipariş açma yetkisi yoksa her zamanki sipariş). Kart yalnız dolu olanı çizer.
//
// KVKK: bu dosya log yazmaz.

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../../data/musteri_fiyatlari.dart';
import '../../data/tr_gun.dart';
import 'cagri_cozumleyici.dart' show cagriHareketEtiketi;
import 'cagri_model.dart';

/// Müşterinin şu an açık (teslim ya da iptal edilmemiş) siparişi.
class CagriAcikSiparis {
  const CagriAcikSiparis({
    required this.id,
    required this.ozet,
    required this.tutarKurus,
    required this.yas,
    this.kod,
    this.kuryeAdi,
    this.kuryeTelefonu,
    this.sizde = false,
  });

  final String id;
  final int? kod;
  final String ozet;
  final int tutarKurus;

  /// "23 dk önce" — siparişin ne zamandır beklediği.
  final String yas;

  /// Kuryeye verilmişse kuryenin adı; null = henüz kuryeye verilmedi.
  final String? kuryeAdi;
  final String? kuryeTelefonu;

  /// Sipariş bu telefonu kullanan kişide (kurye kendi siparişine bakıyor).
  final bool sizde;

  bool get kuryede => kuryeAdi != null || sizde;

  /// "Kuryeyi ara" düğmesi yalnız başka bir kuryede ve telefonu biliniyorsa çizilir.
  bool get kuryeAranabilir => !sizde && (kuryeTelefonu?.trim().isNotEmpty ?? false);
}

/// Her zamanki siparişin bir kalemi (güncel birim fiyatla).
class CagriKalem {
  const CagriKalem({
    required this.ad,
    required this.adet,
    required this.birimKurus,
    this.ozelFiyat = false,
  });

  final String ad;
  final int adet;
  final int birimKurus;

  /// Müşteriye özel tutar katalogdan farklı mı?
  final bool ozelFiyat;

  int get toplamKurus => birimKurus * adet;
}

/// Hesap hareketi satırı.
class CagriHareket {
  const CagriHareket({
    required this.tarih,
    required this.etiket,
    required this.tutarKurus,
    required this.borc,
    this.odemeTuru,
  });

  /// Prototip `day`: bugünse "Bugün", değilse "25 Kas".
  final String tarih;
  final String etiket;
  final int tutarKurus;

  /// Borç yazan hareket mi (tahsilat, alacak ve düzeltmenin tersi)?
  final bool borc;

  /// `ledger_entries.payment_type` (nakit · kart · havale · veresiye); yoksa null.
  final String? odemeTuru;

  /// Prototip `PAY[..].label`; türü yoksa "ödeme" ("23 Kas · Havale").
  String get odemeEtiketi => switch (odemeTuru) {
        'nakit' => 'Nakit',
        'kart' => 'Kart',
        'havale' => 'Havale',
        'veresiye' => 'Veresiye',
        _ => 'ödeme',
      };
}

const _aylar = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];

/// Prototip `day` biçimi: bugünse "Bugün", değilse "25 Kas". Okunamayan zaman boş.
String cagriGunMetni(DateTime? an, {DateTime? simdi}) {
  if (an == null) return '';
  final y = an.toLocal();
  final r = (simdi ?? DateTime.now()).toLocal();
  if (y.year == r.year && y.month == r.month && y.day == r.day) return 'Bugün';
  return '${y.day} ${_aylar[y.month - 1]}';
}

/// Prototip `elapsed`: "30 dk" · "1 sa 5 dk". İleri tarih 0 sayılır.
String cagriGecenSure(DateTime? an, {DateTime? simdi}) {
  if (an == null) return '';
  final dk = (simdi ?? DateTime.now()).difference(an).inMinutes;
  final d = dk < 0 ? 0 : dk;
  return d < 60 ? '$d dk' : '${d ~/ 60} sa ${d % 60} dk';
}

/// Kartın zengin bölümlerinin tamamı. Boş ayrıntı hiçbir bölüm çizdirmez.
class CagriAyrinti {
  const CagriAyrinti({
    this.acikSiparis,
    this.herZamanki = const [],
    this.tekrarSiparisId,
    this.hareketler = const [],
    this.sonOdeme,
    this.bugunkuArama = 0,
    this.karaListede = false,
  });

  static const CagriAyrinti bos = CagriAyrinti();

  final CagriAcikSiparis? acikSiparis;

  /// Son teslim edilmiş siparişin satıştaki kalemleri. Boşsa bölüm ve "Aynısını tekrarla"
  /// çizilmez.
  final List<CagriKalem> herZamanki;

  /// "Aynısını tekrarla"nın taslağını kuracağı sipariş.
  final String? tekrarSiparisId;

  /// En yeni üç hareket.
  final List<CagriHareket> hareketler;
  final CagriHareket? sonOdeme;

  /// Bu numaranın bugün kayda geçmiş gelen araması (cevapsızlar dahil).
  final int bugunkuArama;
  final bool karaListede;

  int get herZamankiToplamKurus => herZamanki.fold(0, (s, k) => s + k.toplamKurus);
}


CagriHareket _hareket(LedgerEntry e, {DateTime? simdi}) {
  final an = DateTime.tryParse(e.occurredAt)?.toLocal();
  final not = e.note?.trim();
  return CagriHareket(
    tarih: cagriGunMetni(an, simdi: simdi),
    odemeTuru: e.paymentType,
    etiket: not != null && not.isNotEmpty ? not : cagriHareketEtiketi(e.entryType),
    tutarKurus: e.amountKurus.abs(),
    // Defter işaretlidir: artı borç yazar, eksi (tahsilat, alacak) borcu düşer.
    borc: e.amountKurus > 0,
  );
}

/// Kartın zengin bölümlerini okur. [musteriId] null ise (kayıtsız numara) yalnız bugünkü arama
/// sayısı okunur. [benimId] oturumdaki kullanıcı ("Sizde" ayrımı için).
Future<CagriAyrinti> cagriAyrintiCoz(
  AppDatabase db, {
  required String numara,
  String? musteriId,
  String? benimId,
  bool defterGorunur = true,
  bool siparisAcabilir = true,
  DateTime? simdi,
}) async {
  final bugunku = await _bugunkuArama(db, numara);
  if (musteriId == null) return CagriAyrinti(bugunkuArama: bugunku);

  final musteri = await (db.select(db.customers)..where((t) => t.id.equals(musteriId)))
      .getSingleOrNull();

  final acik = await _acikSiparis(db, musteriId, benimId: benimId, simdi: simdi);
  final (kalemler, tekrarId) = siparisAcabilir
      ? await _herZamanki(db, musteriId, musteri?.productPricesJson)
      : (const <CagriKalem>[], null);

  var hareketler = const <CagriHareket>[];
  CagriHareket? sonOdeme;
  if (defterGorunur) {
    final son = await (db.select(db.ledgerEntries)
          ..where((t) => t.customerId.equals(musteriId))
          ..orderBy([(t) => OrderingTerm.desc(t.occurredAt), (t) => OrderingTerm.desc(t.id)])
          ..limit(3))
        .get();
    hareketler = [for (final e in son) _hareket(e, simdi: simdi)];
    final odeme = await (db.select(db.ledgerEntries)
          ..where((t) => t.customerId.equals(musteriId) & t.entryType.equals('payment'))
          ..orderBy([(t) => OrderingTerm.desc(t.occurredAt), (t) => OrderingTerm.desc(t.id)])
          ..limit(1))
        .getSingleOrNull();
    if (odeme != null) sonOdeme = _hareket(odeme, simdi: simdi);
  }

  return CagriAyrinti(
    acikSiparis: acik,
    herZamanki: kalemler,
    tekrarSiparisId: tekrarId,
    hareketler: hareketler,
    sonOdeme: sonOdeme,
    bugunkuArama: bugunku,
    karaListede: musteri?.blacklistedAt != null,
  );
}

/// Bugün (Türkiye günü, sunucu saatiyle düzeltilmiş) bu numaradan kayda geçen gelen arama.
Future<int> _bugunkuArama(AppDatabase db, String numara) async {
  final anahtar = sonOnHane(numara);
  if (anahtar.length < 10) return 0;
  final gun = await bugunTrDuzeltilmis(db);
  final say = db.callLogs.id.count();
  final q = db.selectOnly(db.callLogs)
    ..addColumns([say])
    ..where(db.callLogs.phoneLast10.equals(anahtar) &
        db.callLogs.deletedAt.isNull() &
        db.callLogs.direction.isNotIn(const ['giden', 'out', 'outgoing']) &
        db.callLogs.occurredAt.isBiggerOrEqualValue(trGunBasiUtc(gun).toIso8601String()));
  return (await q.getSingle()).read(say) ?? 0;
}

Future<CagriAcikSiparis?> _acikSiparis(
  AppDatabase db,
  String musteriId, {
  String? benimId,
  DateTime? simdi,
}) async {
  final s = await (db.select(db.orders)
        ..where((t) =>
            t.customerId.equals(musteriId) &
            t.deletedAt.isNull() &
            t.status.isNotIn(const ['delivered', 'cancelled']))
        ..orderBy([(t) => OrderingTerm.desc(t.occurredAt), (t) => OrderingTerm.desc(t.id)])
        ..limit(1))
      .getSingleOrNull();
  if (s == null) return null;

  final satirlar = await (db.select(db.orderLines)
        ..where((t) => t.orderId.equals(s.id) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.id)]))
      .get();
  final kurye = s.assignedUserId;
  final sizde = kurye != null && kurye == benimId;
  final kisi = kurye == null || sizde
      ? null
      : await (db.select(db.users)..where((u) => u.id.equals(kurye))).getSingleOrNull();

  return CagriAcikSiparis(
    id: s.id,
    kod: s.code,
    ozet: [
      for (final l in satirlar)
        (l.isCustom || l.productId == null) ? l.productName : '${l.qty} × ${l.productName}',
    ].join(', '),
    tutarKurus: s.totalKurus,
    yas: cagriGecenSure(DateTime.tryParse(s.occurredAt), simdi: simdi),
    // Kurye aynada yoksa (henüz inmemiş) yine "kuryede" sayılır; ad uydurulmaz.
    kuryeAdi: kurye == null || sizde ? null : (kisi?.name ?? 'Kurye'),
    kuryeTelefonu: kisi?.phone,
    sizde: sizde,
  );
}

/// Son TESLİM EDİLMİŞ siparişin SATIŞTAKİ kalemleri, güncel (müşteriye özel dahil) fiyatla.
/// Açık sipariş "her zamanki" sayılmaz, o kendi kutusunda durur. Kural `siparis_tekrari.dart`
/// ile aynı: pasif ya da silinmiş ürün atlanır.
Future<(List<CagriKalem>, String?)> _herZamanki(
  AppDatabase db,
  String musteriId,
  String? fiyatJson,
) async {
  final son = await (db.select(db.orders)
        ..where((t) =>
            t.customerId.equals(musteriId) &
            t.deletedAt.isNull() &
            t.status.equals('delivered'))
        ..orderBy([(t) => OrderingTerm.desc(t.occurredAt), (t) => OrderingTerm.desc(t.id)])
        ..limit(1))
      .getSingleOrNull();
  if (son == null) return (const <CagriKalem>[], null);

  final satirlar = await (db.select(db.orderLines)
        ..where((l) => l.orderId.equals(son.id) & l.deletedAt.isNull())
        ..orderBy([(l) => OrderingTerm.asc(l.id)]))
      .get();
  final idler = [for (final l in satirlar) ?l.productId];
  final urunler = await (db.select(db.products)
        ..where((p) => p.id.isIn(idler) & p.isActive.equals(true) & p.deletedAt.isNull()))
      .get();
  final idden = {for (final u in urunler) u.id: u};
  final fiyatlar = MusteriFiyatlari.coz(fiyatJson);

  final kalemler = <CagriKalem>[
    for (final l in satirlar)
      if (l.productId == null)
        CagriKalem(ad: l.productName, adet: l.qty, birimKurus: l.unitPriceKurus)
      else if (idden[l.productId] case final u?)
        CagriKalem(
          ad: u.name,
          adet: l.qty,
          birimKurus: fiyatlar.birimFiyat(u.id, u.unitPriceKurus),
          ozelFiyat: fiyatlar.birimFiyat(u.id, u.unitPriceKurus) != u.unitPriceKurus,
        ),
  ];
  return (kalemler, kalemler.isEmpty ? null : son.id);
}
