// BORÇLULAR ekranının VERİSİ — kim borçlu, ne kadar, hangi siparişten.
//
// NEDEN AYRI DOSYA: `borclular_ekrani.dart` 533 satıra çıkmıştı (500 satır kuralı). Sınır kendini
// gösteriyordu: bu dosyadaki hiçbir şey widget kurmuyor — üç akış (borçlu müşteriler · onların
// teslim edilmiş siparişleri · sipariş tahsilatları) ve bunları tek listeye bağlayan SAF
// `borcluListesiKur`. Ekranın gösterdiği her sayının dayanağı burasıdır ve widget kurmadan,
// saf async testle sınanır. Çizim tarafı `borclu_karti.dart`ta, kabuk `borclular_ekrani.dart`ta.
//
// SÖZLEŞME: `borclular_ekrani.dart` bu dosyayı yeniden dışa aktarır — mevcut
// `import 'borclular_ekrani.dart'` yolları ve testler aynen çalışır, imzalar DEĞİŞMEZ.
//
// İKİ SAYI AYRI DURUR ve toplanmaz: müşterinin DEFTER bakiyesi (tek doğru kaynak, tahsilatın
// yapıldığı büyüklük) ile siparişlerden kalanların toplamı eşit olmak ZORUNDA DEĞİLDİR — elle
// düzeltme, sipariş dışı borç ve teslimden önce alınan avans ikisini ayırır. Fark varsa ekran
// bunu SÖYLER; sessizce bir tarafı seçmek bayiye "rakamlar tutmuyor" dedirtirdi.

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../orders/order_queries.dart' show siparisKalanBorcu, watchSiparisTahsilatlari;
import 'borc_hatirlatma.dart' show HatirlatmaHesapOzeti;

/// Bir borçlunun ödenmemiş siparişi.
class BorcluSiparis {
  const BorcluSiparis({required this.order, required this.kalanKurus});

  final Order order;

  /// Bu siparişten kalan borç (pozitif kuruş) — [siparisKalanBorcu].
  final int kalanKurus;
}

/// Defterden çıkan özet: borcun yaşı ve son ödeme (prototip `debtInfo`).
class BorcOzeti {
  const BorcOzeti({this.yasGun = 0, this.sonOdeme});

  static const BorcOzeti bos = BorcOzeti();

  /// Kapanmamış en eski borç kaydının yaşı (gün). 0 ise borç bugün doğmuş ya da defter yok.
  final int yasGun;

  /// İptal edilmemiş son tahsilat; hiç yoksa null.
  final LedgerEntry? sonOdeme;
}

/// Müşterinin defterinden borç yaşı ve son ödemeyi çıkarır. SAF — widget kurmadan sınanır.
///
/// YAŞ KURALI (prototip `debtInfo`): borcu azaltan her kayıt (tahsilat, alacak, eksi düzeltme)
/// EN ESKİ borçtan düşülür; tamamen kapanmayan ilk borç kaydının günü borcun yaşıdır. Gün sayımı
/// takvim günüdür (yerel saat): dün akşam yazılan borç bugün "1 gündür" olur.
BorcOzeti borcOzeti(List<LedgerEntry> girisler, DateTime bugun) {
  final sirali = [...girisler]..sort((a, b) {
      final z = a.occurredAt.compareTo(b.occurredAt);
      return z != 0 ? z : a.id.compareTo(b.id);
    });
  var odenen = sirali.fold<int>(0, (s, e) => e.amountKurus < 0 ? s - e.amountKurus : s);
  DateTime? enEski;
  for (final e in sirali.where((e) => e.amountKurus > 0)) {
    final dusen = odenen < e.amountKurus ? odenen : e.amountKurus;
    odenen -= dusen;
    if (e.amountKurus - dusen > 0) {
      enEski = DateTime.tryParse(e.occurredAt)?.toLocal();
      break;
    }
  }
  final iptalEdilen = {for (final e in sirali) ?e.reversesEntryId};
  final sonOdeme = sirali.reversed
      .where((e) =>
          e.entryType == 'payment' && e.reversesEntryId == null && !iptalEdilen.contains(e.id))
      .firstOrNull;
  return BorcOzeti(
    yasGun: enEski == null ? 0 : _gunFarki(enEski, bugun),
    sonOdeme: sonOdeme,
  );
}

int _gunFarki(DateTime once, DateTime sonra) {
  final a = DateTime(once.year, once.month, once.day);
  final b = DateTime(sonra.year, sonra.month, sonra.day);
  final fark = (b.difference(a).inHours / 24).round();
  return fark < 0 ? 0 : fark;
}

const List<String> _aylar = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

/// "Bugün" · "Dün" · "24 Kasım" (başka yıl ise "24 Kasım 2025"). [iso] okunamazsa boş.
String gunEtiketi(String iso, {DateTime? simdi}) {
  final an = DateTime.tryParse(iso)?.toLocal();
  if (an == null) return '';
  final bugun = simdi ?? DateTime.now();
  final fark = _gunFarki(an, bugun);
  if (fark == 0) return 'Bugün';
  if (fark == 1) return 'Dün';
  final gun = '${an.day} ${_aylar[an.month - 1]}';
  return an.year == bugun.year ? gun : '$gun ${an.year}';
}

/// Hatırlatma izinin etiketi: "Bugün 14:05" · "Dün 09:30" · "24 Kasım".
String hatirlatmaZamani(String iso, {DateTime? simdi}) {
  final gun = gunEtiketi(iso, simdi: simdi);
  if (gun != 'Bugün' && gun != 'Dün') return gun;
  final an = DateTime.parse(iso).toLocal();
  String iki(int n) => n.toString().padLeft(2, '0');
  return '$gun ${iki(an.hour)}:${iki(an.minute)}';
}

/// Ekranın bir kartı: müşteri + defter bakiyesi + ödenmemiş siparişleri.
class BorcluMusteri {
  const BorcluMusteri({
    required this.musteri,
    required this.borcKurus,
    required this.siparisler,
    this.ozet = BorcOzeti.bos,
  });

  final Customer musteri;

  /// Borcun yaşı ve son ödeme (defterden).
  final BorcOzeti ozet;

  /// DEFTER bakiyesi (`customers.balance_kurus`) — tahsilat bu büyüklükten yapılır.
  final int borcKurus;

  final List<BorcluSiparis> siparisler;

  /// Siparişlerden kalanların toplamı. [borcKurus]tan KÜÇÜK olabilir (sipariş dışı borç,
  /// elle düzeltme) ya da BÜYÜK olabilir (müşteri önceden avans ödemiş, bakiye o kadar düşük).
  int get siparisToplami =>
      siparisler.fold<int>(0, (s, x) => s + x.kalanKurus);

  /// Siparişlere bağlanamayan borç farkı; 0 ise ekran bu satırı hiç yazmaz.
  int get farkKurus {
    final fark = borcKurus - siparisToplami;
    return fark > 0 ? fark : 0;
  }
}

/// Bakiyesi borçta olan müşteriler — borcu BÜYÜK olan üstte.
///
/// Ölçüt `balance_kurus > 0`: müşteri listesi ve ana ekran bento sayacı da aynı ölçütü kullanır
/// (`watchDebtCount`), üç yüzey aynı kümeyi konuşur.
Stream<List<Customer>> watchBorcluMusteriler(AppDatabase db) => (db.select(db.customers)
      ..where((t) => t.deletedAt.isNull() & t.balanceKurus.isBiggerThanValue(0))
      ..orderBy([(t) => OrderingTerm.desc(t.balanceKurus), (t) => OrderingTerm.asc(t.name)]))
    .watch();

/// Verilen müşterilerin TESLİM EDİLMİŞ siparişleri, en yeni önce.
///
/// Yalnız `delivered`: teslim edilmemiş mal borç değildir (2026-07-27 kararı — "Borçlu" sekmesi
/// bu yüzden düzeltilmişti). Sorgu müşteri kimlikleriyle DARALTILIR; borçlu olmayan müşterilerin
/// siparişleri hiç okunmaz, defter yıllara yayıldığında da liste kısa kalır.
Stream<List<Order>> watchBorcluSiparisleri(AppDatabase db, List<String> musteriIdler) {
  if (musteriIdler.isEmpty) return Stream.value(const []);
  return (db.select(db.orders)
        ..where((t) =>
            t.deletedAt.isNull() &
            t.status.equals('delivered') &
            t.customerId.isIn(musteriIdler))
        ..orderBy([(t) => OrderingTerm.desc(t.occurredAt), (t) => OrderingTerm.desc(t.id)]))
      .watch();
}

/// Verilen müşterilerin defter kayıtları, müşteriye göre gruplu (borç yaşı ve son ödeme için).
/// Sorgu borçlu kümesiyle DARALTILIR.
Stream<Map<String, List<LedgerEntry>>> watchBorcluDefteri(
  AppDatabase db,
  List<String> musteriIdler,
) {
  if (musteriIdler.isEmpty) return Stream.value(const {});
  return (db.select(db.ledgerEntries)..where((t) => t.customerId.isIn(musteriIdler)))
      .watch()
      .map((satirlar) {
    final gruplu = <String, List<LedgerEntry>>{};
    for (final e in satirlar) {
      final id = e.customerId;
      if (id != null) gruplu.putIfAbsent(id, () => []).add(e);
    }
    return gruplu;
  });
}

/// Hatırlatma mesajının hesap özeti. Son ödeme yalnız müşterinin parasıdır: iptal satırı ve
/// tutarı iptal edilmiş bir tahsilat müşteriye "son ödemeniz" diye yazılmamalı.
Future<HatirlatmaHesapOzeti> hatirlatmaHesapOzeti(AppDatabase db, BorcluMusteri veri) async {
  final odemeler = await (db.select(db.ledgerEntries)
        ..where((t) => t.customerId.equals(veri.musteri.id) & t.entryType.equals('payment'))
        ..orderBy([(t) => OrderingTerm.desc(t.occurredAt), (t) => OrderingTerm.desc(t.id)]))
      .get();
  final iptalEdilen = {for (final o in odemeler) ?o.reversesEntryId};
  final sonOdeme = odemeler
      .where((o) => o.reversesEntryId == null && !iptalEdilen.contains(o.id))
      .firstOrNull;
  return HatirlatmaHesapOzeti(
    odenmemisSiparis: veri.siparisler.length,
    sonSiparisAt: veri.siparisler.firstOrNull?.order.occurredAt,
    sonOdemeAt: sonOdeme?.occurredAt,
    sonOdemeKurus: (sonOdeme?.amountKurus ?? 0).abs(),
  );
}

/// Tek müşterinin hesap özeti — sipariş ayrıntısındaki mesajlar için. Sayılar Borçlular ekranıyla
/// aynı kapıdan geçer, iki yüzey aynı müşteri için farklı rakam yazamaz.
Future<HatirlatmaHesapOzeti> musteriHesapOzeti(AppDatabase db, Customer musteri) async {
  final siparisler = await watchBorcluSiparisleri(db, [musteri.id]).first;
  final tahsilatlar = await watchSiparisTahsilatlari(db).first;
  return hatirlatmaHesapOzeti(db, borcluListesiKur([musteri], siparisler, tahsilatlar).first);
}

/// İşletme profili satırı (cihazda TEK SATIR, id=1) — hatırlatma metni buradan beslenir.
Stream<TenantSetting?> watchIsletmeProfili(AppDatabase db) =>
    (db.select(db.tenantSettings)..where((t) => t.id.equals(1))).watchSingleOrNull();

/// Üç kaynağı tek listeye bağlar. SAF fonksiyon — ekranın gösterdiği her sayının dayanağı budur
/// ve widget kurmadan test edilir.
///
/// Ödenmiş siparişler listeye GİRMEZ (kalan 0), müşteri kartı yine durur: borcu sipariş dışı bir
/// kayıttan geliyor olabilir ve o müşteriyi listeden düşürmek borcu görünmez yapardı.
///
/// [defter] verilirse her kartın borç yaşı ve son ödemesi [borcOzeti] ile hesaplanır.
List<BorcluMusteri> borcluListesiKur(
  List<Customer> musteriler,
  List<Order> siparisler,
  Map<String, int> tahsilatlar, {
  Map<String, List<LedgerEntry>> defter = const {},
  DateTime? bugun,
}) {
  final simdi = bugun ?? DateTime.now();
  final gruplu = <String, List<BorcluSiparis>>{};
  for (final o in siparisler) {
    final musteriId = o.customerId;
    if (musteriId == null) continue;
    final kalan = siparisKalanBorcu(
      durum: o.status,
      toplamKurus: o.totalKurus,
      tahsilKurus: tahsilatlar[o.id] ?? 0,
    );
    if (kalan <= 0) continue;
    gruplu.putIfAbsent(musteriId, () => []).add(BorcluSiparis(order: o, kalanKurus: kalan));
  }
  return [
    for (final c in musteriler)
      BorcluMusteri(
        musteri: c,
        borcKurus: c.balanceKurus,
        siparisler: gruplu[c.id] ?? const [],
        ozet: defter.containsKey(c.id) ? borcOzeti(defter[c.id]!, simdi) : BorcOzeti.bos,
      ),
  ];
}
