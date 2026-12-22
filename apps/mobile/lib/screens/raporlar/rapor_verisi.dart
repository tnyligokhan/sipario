// RAPORLARIN VERİSİ — prototip `aggregate` + `dayData` (dilim 7, B.7).
//
// Bir tarih aralığının bütün rakamları BİRKAÇ TOPLU SORGUYLA okunur, gün gün döngüyle değil:
// 14 günlük aralık gün başına dört sorgu açsaydı 56 sorgu ederdi, özel aralık uzadıkça katlanırdı.
// Sorgular `occurred_at` metin aralığıyla daraltılır (`idx_orders_occurred`, `idx_ledger_occurred`)
// ve iki uçta birer gün pay bırakılır; GÜN ATAMASI Dart'ta TR saatiyle yapılır (`trGunu`) —
// damgalar farklı biçimlerde gelebilir ve sınırda bir kayıt yanlış güne düşmemeli.
//
// TANIMLAR YENİDEN YAZILMAZ, ekranlarla AYNI kurallar uygulanır:
//   • Ciro D.10'dur: teslim edilen siparişlerin tutarı eksi kapıda iskonto ([gunCirosu] ile aynı;
//     raporun bir günü Kasa'daki o günle aynı rakamı söyler — testle kilitli).
//   • Ödeme türleri Kasa'nın özet kartıyla aynı: teslim edilen siparişin `payment_type`ı.
//   • Veresiye SİPARİŞ BAZINDA NETTİR ([veresiyeGruplari], Kasa'nın "günün veresiyesi").
//   • Tahsilat ESKİ BORÇ ödemesidir ([tahsilatKaynagi]: günün siparişi ve düzeltme sayılmaz) —
//     aynı gün ödenen satış hiç alacak olmadığı için alacağı azaltmaz.
//   • Teslimin sahibi [siparisSahibi]dir (teslim eden, yoksa atanan).
//   • Gider [GiderRepository.aralikGiderleri]; iptal edilen toplama girmez.

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../../repo/day_end_repository.dart'
    show tahsilatKaynagi, TahsilatKaynagi;
import '../../repo/gider_repository.dart';
import '../../repo/gun_veresiye_repository.dart' show GunlukVeresiyeHesabi;
import '../../repo/islem_sahibi.dart';
import '../kasa/tarih_araligi.dart';

/// Raporun tek bir günü.
class RaporGunu {
  RaporGunu(this.gun);

  final DateTime gun;
  int ciro = 0;
  int teslim = 0;
  int iptal = 0;
  int veresiye = 0;
  int tahsilat = 0;
  final Map<String, int> odeme = {};
}

/// Bir ürünün aralıktaki satışı.
class UrunSatisi {
  UrunSatisi(this.ad);

  final String ad;
  int adet = 0;
  int kurus = 0;
}

/// Bir müşterinin aralıktaki alışı (tezgâh satışı müşterisizdir, girmez).
class MusteriAlisi {
  MusteriAlisi(this.id);

  final String id;
  String ad = 'Müşteri';
  int siparis = 0;
  int kurus = 0;
}

/// Bir kişinin aralıktaki teslimleri.
class KuryeTeslimi {
  KuryeTeslimi(this.id);

  final String id;
  String ad = 'Kurye';
  int teslim = 0;

  /// Nakit ödenen teslimlerin tutarı.
  int nakit = 0;
  final Set<DateTime> gunler = {};

  /// Teslim yaptığı gün başına ortalama teslim.
  int get gunlukOrtalama =>
      gunler.isEmpty ? 0 : (teslim / gunler.length).round();
}

/// Bir aralığın raporu.
class RaporOzeti {
  RaporOzeti({
    required this.aralik,
    required this.gunler,
    required this.gider,
    required this.urunler,
    required this.musteriler,
    required this.kuryeler,
    required this.yeniMusteri,
  });

  final TarihAraligi aralik;

  /// Aralığın her günü, ESKİDEN YENİYE (çubuklar soldan sağa böyle okunur).
  final List<RaporGunu> gunler;
  final int gider;

  /// Ciroya göre, en çok satan üstte.
  final List<UrunSatisi> urunler;

  /// Tutara göre, en çok alan üstte.
  final List<MusteriAlisi> musteriler;

  /// Teslim sayısına göre.
  final List<KuryeTeslimi> kuryeler;

  /// Kaydı bu aralıkta açılan müşteri sayısı.
  final int yeniMusteri;

  int _topla(int Function(RaporGunu g) f) => gunler.fold(0, (s, g) => s + f(g));

  int get ciro => _topla((g) => g.ciro);
  int get teslim => _topla((g) => g.teslim);
  int get iptal => _topla((g) => g.iptal);
  int get veresiye => _topla((g) => g.veresiye);
  int get tahsilat => _topla((g) => g.tahsilat);

  /// Sipariş başına ortalama ciro.
  int get ortalama => teslim == 0 ? 0 : (ciro / teslim).round();

  /// Alacaktaki değişim: pozitifse arttı.
  int get alacakDegisimi => veresiye - tahsilat;

  /// En az iki kez alan müşteri sayısı.
  int get tekrarAlan => musteriler.where((m) => m.siparis > 1).length;

  /// Ödeme türlerinin aralık toplamı ([odemeSirasi] sırasıyla).
  Map<String, int> get odeme => {
    for (final tur in odemeSirasi) tur: _topla((g) => g.odeme[tur] ?? 0),
  };

  static const odemeSirasi = ['nakit', 'kart', 'havale', 'veresiye'];
}

/// Önceki dönemle yüzde değişim; önceki dönem sıfırsa karşılaştırma yoktur (null).
int? yuzdeDegisim(int simdi, int onceki) =>
    onceki == 0 ? null : ((simdi - onceki) * 100 / onceki).round();

/// [a]dan hemen önceki, aynı uzunlukta dönem.
TarihAraligi oncekiDonem(TarihAraligi a) => TarihAraligi(
  a.ilk.subtract(Duration(days: a.gunSayisi)),
  a.ilk.subtract(const Duration(days: 1)),
);

/// UUIDv7 kimliğinin ilk 48 biti oluşturulma anıdır (ms). Bu ana denk gelen en küçük kimlik
/// öneki: kimlikler zamana göre SÖZLÜK SIRASINDADIR, yani "bu aralıkta açılan müşteriler"
/// birincil anahtar dizininde tek bir aralık taramasıdır.
String uuid7Onek(DateTime an) {
  final hex = an
      .toUtc()
      .millisecondsSinceEpoch
      .toRadixString(16)
      .padLeft(12, '0');
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}';
}

/// Bütün müşterilerin bugünkü toplam alacağı (Borçlular sayfasıyla aynı tanım).
Future<int> toplamAlacak(AppDatabase db) async {
  final r = await db
      .customSelect(
        'SELECT COALESCE(SUM(balance_kurus), 0) AS t FROM customers '
        'WHERE deleted_at IS NULL AND balance_kurus > 0',
        readsFrom: {db.customers},
      )
      .getSingle();
  return r.read<int>('t');
}

/// [aralik]ın raporunu okur.
Future<RaporOzeti> raporOku(AppDatabase db, TarihAraligi aralik) async {
  final gunler = <DateTime, RaporGunu>{
    for (var i = 0; i < aralik.gunSayisi; i++)
      aralik.ilk.add(Duration(days: i)): RaporGunu(
        aralik.ilk.add(Duration(days: i)),
      ),
  };
  RaporGunu? gunu(String iso) {
    final an = DateTime.tryParse(iso);
    return an == null ? null : gunler[trGunu(an)];
  }

  final bas = trGunBasiUtc(aralik.ilk);
  final son = trGunBasiUtc(aralik.son).add(const Duration(days: 1));
  // Metin karşılaştırması için birer gün pay: biçim farkı sınırda kayıt düşürmesin.
  final alt = bas.subtract(const Duration(days: 1)).toIso8601String();
  final ust = son.add(const Duration(days: 1)).toIso8601String();

  // 1) SİPARİŞLER
  final siparisler = await db
      .customSelect(
        '''
    SELECT id, customer_id, status, total_kurus, payment_type,
           CASE WHEN status = 'delivered' THEN COALESCE(delivered_at, occurred_at)
                ELSE occurred_at END AS gun_ani,
           delivered_by_user_id, assigned_user_id
      FROM orders
     WHERE deleted_at IS NULL
       AND ((occurred_at >= ?1 AND occurred_at < ?2)
         OR (status = 'delivered' AND delivered_at >= ?1 AND delivered_at < ?2))
    ''',
        variables: [Variable<String>(alt), Variable<String>(ust)],
        readsFrom: {db.orders},
      )
      .get();

  final siparisGunu =
      <String, String>{}; // id → günün anı (tahsilat kaynağı için)
  final teslimGunu = <String, RaporGunu>{}; // teslim edilen sipariş → günü
  final gecersiz = <String>{}; // iptal edilen (veresiye üretmez)
  final musteriler = <String, MusteriAlisi>{};
  final kuryeler = <String, KuryeTeslimi>{};
  for (final r in siparisler) {
    final id = r.read<String>('id');
    // Teslim edilenin günü TESLİM günüdür, diğerlerinin açıldığı gün (2026-12-17).
    final zaman = r.read<String>('gun_ani');
    siparisGunu[id] = zaman;
    final durum = r.read<String>('status');
    if (durum == 'cancelled') gecersiz.add(id);
    final g = gunu(zaman);
    if (g == null) continue;
    if (durum == 'cancelled') {
      g.iptal++;
      continue;
    }
    if (durum != 'delivered') continue;
    final tutar = r.read<int>('total_kurus');
    final tur = r.readNullable<String>('payment_type') ?? 'nakit';
    teslimGunu[id] = g;
    g
      ..teslim += 1
      ..ciro += tutar
      ..odeme[tur] = (g.odeme[tur] ?? 0) + tutar;
    final musteri = r.readNullable<String>('customer_id');
    if (musteri != null) {
      musteriler.putIfAbsent(musteri, () => MusteriAlisi(musteri))
        ..siparis += 1
        ..kurus += tutar;
    }
    final sahip = siparisSahibi(
      deliveredByUserId: r.readNullable<String>('delivered_by_user_id'),
      assignedUserId: r.readNullable<String>('assigned_user_id'),
    );
    if (sahip != null) {
      final k = kuryeler.putIfAbsent(sahip, () => KuryeTeslimi(sahip))
        ..teslim += 1
        ..gunler.add(g.gun);
      if (tur == 'nakit') k.nakit += tutar;
    }
  }

  // 2) DEFTER — iskonto (ciroya), veresiye ve eski borç tahsilatı.
  final defter = await (db.select(
    db.ledgerEntries,
  )..where((t) => t.occurredAt.isBetweenValues(alt, ust))).get();
  // İskonto siparişin GÜNÜNE yazılır (D.10: [gunCirosu] siparişe bağlar, kaydın anına değil).
  for (final e in defter) {
    if (e.entryType != 'discount') continue;
    final g = teslimGunu[e.relatedOrderId];
    if (g != null) g.ciro += e.amountKurus; // iskonto satırı eksidir
  }
  // Aralık dışında açılmış siparişlere bağlı kayıtların siparişi ayrıca okunur.
  final eksik = {
    for (final e in defter)
      if (e.relatedOrderId != null &&
          !siparisGunu.containsKey(e.relatedOrderId))
        e.relatedOrderId!,
  };
  if (eksik.isNotEmpty) {
    final digerleri = await (db.select(
      db.orders,
    )..where((t) => t.id.isIn(eksik))).get();
    for (final o in digerleri) {
      siparisGunu[o.id] =
          o.status == 'delivered' ? (o.deliveredAt ?? o.occurredAt) : o.occurredAt;
      if (o.deletedAt != null || o.status == 'cancelled') gecersiz.add(o.id);
    }
  }
  final gununKayitlari = <RaporGunu, List<LedgerEntry>>{};
  for (final e in defter) {
    final g = gunu(e.occurredAt);
    if (g != null) (gununKayitlari[g] ??= []).add(e);
  }
  for (final MapEntry(key: g, value: kayitlar) in gununKayitlari.entries) {
    // Aynı gün mahsubu gün sonuyla AYNI hesaptan (2026-12-23): siparişsiz tahsilat o günün
    // veresiyesini kapatır, kapattığı kısım "eski borç tahsilatı" sayılmaz.
    final hesap = GunlukVeresiyeHesabi(kayitlar, gecersizSiparisler: gecersiz);
    for (final v in hesap.gruplar) {
      g.veresiye += v.net;
    }
    for (final e in kayitlar) {
      if (e.paymentType == null || e.entryType == 'expense') continue;
      final kaynak = tahsilatKaynagi(
        entryType: e.entryType,
        relatedOrderId: e.relatedOrderId,
        siparisGunu: e.relatedOrderId == null
            ? null
            : siparisGunu[e.relatedOrderId],
        localDate: g.gun,
      );
      if (kaynak == TahsilatKaynagi.gununSiparisi ||
          kaynak == TahsilatKaynagi.duzeltme) {
        continue;
      }
      g.tahsilat += -e.amountKurus - // tahsilat satırı eksidir, kasaya giren artıdır
          (kaynak == TahsilatKaynagi.borcTahsilati ? hesap.emilen(e.id) : 0);
    }
  }

  // 3) ÜRÜNLER — teslim edilen siparişlerin satırları.
  final urunler = <String, UrunSatisi>{};
  if (teslimGunu.isNotEmpty) {
    final satirlar = await db
        .customSelect(
          '''
      SELECT l.order_id AS sid, l.product_name AS ad, l.qty AS adet,
             l.line_total_kurus AS tutar
        FROM order_lines l
        JOIN orders o ON o.id = l.order_id
       WHERE l.deleted_at IS NULL AND o.deleted_at IS NULL AND o.status = 'delivered'
         AND COALESCE(o.delivered_at, o.occurred_at) >= ? AND COALESCE(o.delivered_at, o.occurred_at) < ?
      ''',
          variables: [Variable<String>(alt), Variable<String>(ust)],
          readsFrom: {db.orderLines, db.orders},
        )
        .get();
    for (final r in satirlar) {
      if (!teslimGunu.containsKey(r.read<String>('sid'))) continue;
      final ad = r.read<String>('ad');
      urunler.putIfAbsent(ad, () => UrunSatisi(ad))
        ..adet += r.read<int>('adet')
        ..kurus += r.read<int>('tutar');
    }
  }

  // 4) ADLAR
  if (musteriler.isNotEmpty) {
    final adlar = await (db.select(
      db.customers,
    )..where((t) => t.id.isIn(musteriler.keys))).get();
    for (final c in adlar) {
      musteriler[c.id]?.ad = c.name;
    }
  }
  if (kuryeler.isNotEmpty) {
    final adlar = await (db.select(
      db.users,
    )..where((t) => t.id.isIn(kuryeler.keys))).get();
    for (final u in adlar) {
      kuryeler[u.id]?.ad = u.name;
    }
  }

  // 5) YENİ MÜŞTERİ — kimliğin zaman damgası aralıkta.
  final yeni = await db
      .customSelect(
        'SELECT COUNT(*) AS n FROM customers WHERE deleted_at IS NULL AND id >= ? AND id < ?',
        variables: [
          Variable<String>(uuid7Onek(bas)),
          Variable<String>(uuid7Onek(son)),
        ],
        readsFrom: {db.customers},
      )
      .getSingle();

  // 6) GİDER
  final giderler = await GiderRepository(
    db,
  ).aralikGiderleri(aralik.ilk, aralik.son);
  final gider = giderler
      .where((g) => !g.iptalEdildi)
      .fold<int>(0, (s, g) => s + g.kurus);

  return RaporOzeti(
    aralik: aralik,
    gunler: gunler.values.toList(),
    gider: gider,
    urunler: urunler.values.toList()
      ..sort((a, b) => b.kurus.compareTo(a.kurus)),
    musteriler: musteriler.values.toList()
      ..sort((a, b) => b.kurus.compareTo(a.kurus)),
    kuryeler: kuryeler.values.toList()
      ..sort((a, b) => b.teslim.compareTo(a.teslim)),
    yeniMusteri: yeni.read<int>('n'),
  );
}

/// Bir rapor sayfasının ihtiyacı: seçili aralık + aynı uzunlukta önceki dönem.
class RaporKiyasi {
  const RaporKiyasi(this.simdi, this.onceki);

  final RaporOzeti simdi;
  final RaporOzeti onceki;

  static Future<RaporKiyasi> oku(AppDatabase db, TarihAraligi a) async =>
      RaporKiyasi(await raporOku(db, a), await raporOku(db, oncekiDonem(a)));
}
