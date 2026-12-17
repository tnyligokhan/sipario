// KASA EKRANININ VERİSİ — prototip `KasaScreen` (dilim 6, 2026-12-11).
//
// Para tanımları burada YENİDEN YAZILMAZ: kasada olması gereken nakit, kapanış beklentisi ve
// kuryedeki para repolardan gelir (`DayEndRepository`, `DayClosingRepository`,
// `CashHandoverRepository`). Burada yalnız prototipin yeni GÖSTERİM soruları cevaplanır:
// günün cirosu (D.10, Bugün ve Raporlarla ORTAK), siparişlerin durumu, ödeme türü kırılımı,
// saatlere göre dağılım, en çok satanlar, kurye başına kasa durumu ve gün şeridi.

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../../repo/cash_handover_repository.dart';
import '../../repo/day_closing_repository.dart';
import '../../repo/day_end_repository.dart';
import '../../repo/gider_repository.dart';
import '../../repo/gun_veresiye_repository.dart';

/// TR gününün UTC sınırı — `occurred_at` ile karşılaştırılabilir ISO metinleri.
({String bas, String son}) kasaGunSiniri(DateTime trGun) {
  final bas = trGunBasiUtc(trGun);
  return (
    bas: bas.toIso8601String(),
    son: bas.add(const Duration(days: 1)).toIso8601String(),
  );
}

/// Günün cirosu (D.10): seçilen günde teslim edilen siparişlerin tutarı EKSİ kapıda iskonto;
/// veresiye DAHİL, iptal HARİÇ. Tahsilattan ayrı bir metriktir.
class GunCirosu {
  const GunCirosu({required this.teslim, required this.kurus});

  final int teslim;
  final int kurus;

  static const bos = GunCirosu(teslim: 0, kurus: 0);
}

/// D.10'un TEK uygulaması: Bugün, Kasa ve (dilim 7) Raporlar bunu çağırır. İki yerde ayrı
/// yazılsaydı aynı günün cirosu iki ekranda iki ayrı rakam olurdu.
///
/// [kuryeId] verilirse yalnız o kişinin teslim ettikleri (atanmış ama başkası teslim ettiyse
/// teslim edenindir — `siparisSahibiEsit` ile aynı kural).
Future<GunCirosu> gunCirosu(
  AppDatabase db,
  ({String bas, String son}) s, {
  String? kuryeId,
}) async {
  final kapsam =
      kuryeId == null ? '' : ' AND COALESCE(o.delivered_by_user_id, o.assigned_user_id) = ?';
  final kv = [if (kuryeId != null) Variable<String>(kuryeId)];
  final r = await db.customSelect(
    '''
    SELECT
      (SELECT COUNT(*) FROM orders o
        WHERE o.deleted_at IS NULL AND o.status = 'delivered'
          AND datetime(COALESCE(o.delivered_at, o.occurred_at)) >= datetime(?) AND datetime(COALESCE(o.delivered_at, o.occurred_at)) < datetime(?)$kapsam) AS adet,
      (SELECT COALESCE(SUM(o.total_kurus), 0) FROM orders o
        WHERE o.deleted_at IS NULL AND o.status = 'delivered'
          AND datetime(COALESCE(o.delivered_at, o.occurred_at)) >= datetime(?) AND datetime(COALESCE(o.delivered_at, o.occurred_at)) < datetime(?)$kapsam) AS tutar,
      (SELECT COALESCE(SUM(e.amount_kurus), 0) FROM ledger_entries e
         JOIN orders o ON o.id = e.related_order_id
        WHERE e.entry_type = 'discount' AND o.deleted_at IS NULL AND o.status = 'delivered'
          AND datetime(COALESCE(o.delivered_at, o.occurred_at)) >= datetime(?) AND datetime(COALESCE(o.delivered_at, o.occurred_at)) < datetime(?)$kapsam) AS iskonto
    ''',
    variables: [
      for (var i = 0; i < 3; i++) ...[Variable<String>(s.bas), Variable<String>(s.son), ...kv],
    ],
  ).getSingle();
  // İskonto satırları eksi tutarlıdır (defter kuralı); ciro tutar + iskontodur.
  return GunCirosu(
    teslim: r.read<int>('adet'),
    kurus: r.read<int>('tutar') + r.read<int>('iskonto'),
  );
}

/// "Bugünün özeti" kartının verisi.
class GunOzetKarti {
  const GunOzetKarti({
    required this.ciro,
    required this.acikAdet,
    required this.acikKurus,
    required this.iptalAdet,
    required this.odeme,
    required this.saatler,
    required this.enCokSatanlar,
  });

  final GunCirosu ciro;

  /// Günün açık (henüz teslim edilmemiş) siparişleri.
  final int acikAdet;
  final int acikKurus;
  final int iptalAdet;

  /// Teslim edilen siparişlerin ödeme türüne göre tutarı: nakit · kart · havale · veresiye.
  final Map<String, int> odeme;

  /// Saat → o saatte alınan sipariş sayısı (boş saatler dahil, artan sırada).
  final List<(int saat, int adet)> saatler;

  /// Teslim edilen kalemlerin adetle sıralaması (en çok satan üstte).
  final List<(String ad, int adet)> enCokSatanlar;

  int get tumAdet => ciro.teslim + acikAdet + iptalAdet;

  /// Sipariş başına ortalama ciro.
  int get ortalama => ciro.teslim == 0 ? 0 : (ciro.kurus / ciro.teslim).round();

  /// En yoğun saat (eşitlikte ilki).
  (int saat, int adet) get enYogun => saatler.fold(
      saatler.isEmpty ? (0, 0) : saatler.first, (a, b) => b.$2 > a.$2 ? b : a);

  static const odemeSirasi = ['nakit', 'kart', 'havale', 'veresiye'];
}

/// Günün özet kartını kurar. [kuryeId] verilirse kurye kapsamı.
Future<GunOzetKarti> gunOzetKarti(AppDatabase db, DateTime gun, {String? kuryeId}) async {
  final s = kasaGunSiniri(gun);
  final ciro = await gunCirosu(db, s, kuryeId: kuryeId);
  final kapsam =
      kuryeId == null ? '' : ' AND COALESCE(o.delivered_by_user_id, o.assigned_user_id) = ?';
  final kv = [if (kuryeId != null) Variable<String>(kuryeId)];

  // Açık/iptal ve saat dağılımı siparişin AÇILDIĞI güne, ödeme dağılımı TESLİM gününe aittir
  // (2026-12-17: dün açılıp bugün teslim edilen bugünün kasasına girer, gunCirosu ile aynı ölçüt).
  const acildi = 'datetime(o.occurred_at) >= datetime(?1) AND datetime(o.occurred_at) < datetime(?2)';
  const teslimEdildi = "o.status = 'delivered' AND datetime(COALESCE(o.delivered_at, o.occurred_at)) >= datetime(?1) "
      'AND datetime(COALESCE(o.delivered_at, o.occurred_at)) < datetime(?2)';
  final siparisler = await db.customSelect(
    '''
    SELECT o.status AS durum, o.total_kurus AS tutar, o.payment_type AS odeme,
           o.occurred_at AS zaman, ($acildi) AS acildi, ($teslimEdildi) AS teslim
      FROM orders o
     WHERE o.deleted_at IS NULL AND (($acildi) OR ($teslimEdildi))${kapsam.replaceFirst('?', '?3')}
    ''',
    variables: [Variable<String>(s.bas), Variable<String>(s.son), ...kv],
  ).get();

  var acikAdet = 0, acikKurus = 0, iptal = 0;
  final odeme = {for (final k in GunOzetKarti.odemeSirasi) k: 0};
  final saatSayaci = <int, int>{};
  for (final r in siparisler) {
    final durum = r.read<String>('durum');
    final tutar = r.read<int>('tutar');
    final acilisGunu = r.read<int>('acildi') == 1;
    if (durum == 'delivered') {
      if (r.read<int>('teslim') == 1) {
        final tur = r.readNullable<String>('odeme') ?? 'nakit';
        odeme[tur] = (odeme[tur] ?? 0) + tutar;
      }
    }
    if (!acilisGunu) continue;
    final an = DateTime.tryParse(r.read<String>('zaman'));
    if (an != null) {
      final saat = an.toUtc().add(kTrOffset).hour;
      saatSayaci[saat] = (saatSayaci[saat] ?? 0) + 1;
    }
    switch (durum) {
      case 'open':
        acikAdet++;
        acikKurus += tutar;
      case 'cancelled':
        iptal++;
    }
  }

  final saatler = <(int, int)>[];
  if (saatSayaci.isNotEmpty) {
    final ilk = [9, ...saatSayaci.keys].reduce((a, b) => a < b ? a : b);
    final son = [ilk + 5, ...saatSayaci.keys].reduce((a, b) => a > b ? a : b);
    for (var h = ilk; h <= son; h++) {
      saatler.add((h, saatSayaci[h] ?? 0));
    }
  }

  final satanlar = await db.customSelect(
    '''
    SELECT l.product_name AS ad, SUM(l.qty) AS adet
      FROM order_lines l
      JOIN orders o ON o.id = l.order_id
     WHERE l.deleted_at IS NULL AND o.deleted_at IS NULL AND o.status = 'delivered'
       AND datetime(COALESCE(o.delivered_at, o.occurred_at)) >= datetime(?) AND datetime(COALESCE(o.delivered_at, o.occurred_at)) < datetime(?)$kapsam
     GROUP BY l.product_name
     ORDER BY adet DESC, ad
    ''',
    variables: [Variable<String>(s.bas), Variable<String>(s.son), ...kv],
  ).get();

  return GunOzetKarti(
    ciro: ciro,
    acikAdet: acikAdet,
    acikKurus: acikKurus,
    iptalAdet: iptal,
    odeme: odeme,
    saatler: saatler,
    enCokSatanlar: [for (final r in satanlar) (r.read<String>('ad'), r.read<int>('adet'))],
  );
}

/// "Kapatmadan önce" listesindeki bir kuryenin kasa durumu.
///
/// Rakamlar `CashHandoverRepository.onizle`den gelir (kuryenin mutabakat penceresi): [kalan]
/// kuryenin cebinde kalması gereken nakittir ve "Hepsini aldım" ile açılan sayımlı devrin
/// beklenen tutarıyla AYNI kaynaktır.
class KuryeKasaDurumu {
  const KuryeKasaDurumu({
    required this.kurye,
    required this.teslim,
    required this.toplanan,
    required this.alinan,
    required this.harcanan,
    required this.kalan,
    required this.kapandi,
  });

  final User kurye;
  final int teslim;

  /// Penceredeki nakit teslimler.
  final int toplanan;

  /// Ara tahsilat ve devirlerle alınan.
  final int alinan;

  /// Saha gideri.
  final int harcanan;

  /// Kuryede kalan nakit.
  final int kalan;

  /// Bugünün kurye hesabı kapatıldı mı (devir tamam)?
  final bool kapandi;

  /// Listede madde sayılır mı: nakit taşımış ya da devretmiş kurye.
  bool get nakitVar => toplanan != 0 || alinan != 0 || kalan != 0;

  /// Madde tamam mı: cebinde para kalmadı ya da hesap kapandı.
  bool get tamam => kapandi || kalan <= 0;

  /// Kısa ad (prototip `r.short`): ilk sözcük.
  String get kisaAd => kurye.name.trim().split(RegExp(r'\s+')).first;
}

/// Aktif kuryelerin bugünkü kasa durumu (ada göre). [kuryeId] verilirse yalnız o kurye
/// (kurye sayfası, dilim 8); rakamlar listeyle AYNI koddan çıkar.
Future<List<KuryeKasaDurumu>> kuryeKasaDurumlari(AppDatabase db, DateTime gun,
    {String? kuryeId}) async {
  final kuryeler = await (db.select(db.users)
        ..where((u) =>
            u.role.equals('kurye') &
            u.status.equals('active') &
            (kuryeId == null ? const Constant(true) : u.id.equals(kuryeId)))
        ..orderBy([(u) => OrderingTerm.asc(u.name)]))
      .get();
  final devir = CashHandoverRepository(db);
  final gunSonu = DayEndRepository(db);
  final kapanis = DayClosingRepository(db);
  return [
    for (final k in kuryeler)
      await () async {
        final o = await devir.onizle(k.id, localDate: gun);
        return KuryeKasaDurumu(
          kurye: k,
          teslim: await gunSonu.teslimatSayisi(gun, userId: k.id),
          toplanan: o.toplananKurus,
          alinan: o.teslimEdilenKurus,
          harcanan: o.giderKurus,
          kalan: o.expectedKurus,
          kapandi: await kapanis.kapaliMi(ClosingScope.courier, userId: k.id, localDate: gun),
        );
      }(),
  ];
}

/// Gün şeridinin bir günü: kasaya giren net nakit ve hesabın hâli.
class KasaGunu {
  const KasaGunu({
    required this.gun,
    required this.nakitKurus,
    required this.kapali,
    required this.kayitVar,
  });

  final DateTime gun;
  final int nakitKurus;
  final bool kapali;
  final bool kayitVar;
}

/// Gün şeridi — son [gunSayisi] günün kasası TEK sorguda (B.6: eskiden her gün tüm defteri
/// ayrı ayrı okuyordu). Toplam, [DayEndRepository.kasaOzeti]nin gün kapsamındaki `netNakit`ine
/// eşittir: `payment_type` taşıyan satırlar, nakit kovası (giriş) eksi gider.
///
/// `occurred_at` metin aralığıyla daraltılır (`idx_ledger_occurred`), gün ataması Dart'ta TR
/// saatiyle yapılır — damgalar farklı biçimlerde gelebilir ve sınırda bir gün kaymamalı.
Future<List<KasaGunu>> kasaGunleri(
  AppDatabase db,
  DateTime bugun, {
  int gunSayisi = 7,
}) async {
  final gunler = [for (var i = 0; i < gunSayisi; i++) bugun.subtract(Duration(days: i))];
  final bas = trGunBasiUtc(gunler.last).subtract(const Duration(days: 1)).toIso8601String();
  final satirlar = await db.customSelect(
    '''
    SELECT entry_type AS tur, payment_type AS odeme, amount_kurus AS tutar, occurred_at AS zaman
      FROM ledger_entries
     WHERE payment_type IS NOT NULL AND occurred_at >= ?
    ''',
    variables: [Variable<String>(bas)],
    readsFrom: {db.ledgerEntries},
  ).get();
  final nakit = <String, int>{};
  final kayit = <String>{};
  for (final r in satirlar) {
    final an = DateTime.tryParse(r.read<String>('zaman'));
    if (an == null) continue;
    final anahtar = trGunAnahtari(trGunu(an));
    kayit.add(anahtar);
    final tutar = r.read<int>('tutar');
    if (r.read<String>('tur') == 'expense') {
      nakit[anahtar] = (nakit[anahtar] ?? 0) - tutar;
    } else if (r.read<String>('odeme') == 'nakit') {
      nakit[anahtar] = (nakit[anahtar] ?? 0) - tutar;
    }
  }
  final siparisli = await db.customSelect(
    'SELECT occurred_at AS zaman FROM orders WHERE deleted_at IS NULL AND occurred_at >= ?',
    variables: [Variable<String>(bas)],
  ).get();
  for (final r in siparisli) {
    final an = DateTime.tryParse(r.read<String>('zaman'));
    if (an != null) kayit.add(trGunAnahtari(trGunu(an)));
  }
  final kapalilar = await DayClosingRepository(db).kapaliGunAnahtarlari();
  return [
    for (final g in gunler)
      KasaGunu(
        gun: g,
        nakitKurus: nakit[trGunAnahtari(g)] ?? 0,
        kapali: kapalilar.contains(trGunAnahtari(g)),
        kayitVar: kayit.contains(trGunAnahtari(g)),
      ),
  ];
}

/// Kasa ekranının repolardan gelen `GunSonuGorunumu` dışındaki verisi.
class KasaEk {
  const KasaEk({
    required this.ozet,
    required this.kuryeler,
    required this.gunler,
    required this.tahsilatNakit,
    required this.eskiBorcKartHavale,
    required this.giderAdet,
    this.devirler = const [],
    this.tahsilatlar = const [],
    this.giderler = const [],
    this.veresiyeler = const [],
  });

  final GunOzetKarti ozet;

  /// Yalnız GEÇMİŞ günde ve gün kapsamında dolu ("Kurye devri" bölümü).
  final List<KuryeGunDevri> devirler;

  /// Yalnız gün kapsamında ve bugün dolu ("Kapatmadan önce" listesi).
  final List<KuryeKasaDurumu> kuryeler;

  /// Gün şeridi; şerit çizilmeyecekse boş.
  final List<KasaGunu> gunler;

  /// Eski borçtan NAKİT tahsilat — kasa kartının "Tahsilat" kutusu.
  final int tahsilatNakit;

  /// Eski borçtan kart ve havale tahsilatı — özet kartının not kutusu.
  final int eskiBorcKartHavale;

  /// İptal edilmemiş gider sayısı.
  final int giderAdet;

  /// Günün kapsamdaki tahsilat satırları — "Para hareketleri" kalemlerinin dökümü. Kasa
  /// rakamlarıyla AYNI sorgudan (`tahsilatDetaylari`) gelir; döküm ile kutu ayrışamaz.
  final List<TahsilatSatiri> tahsilatlar;

  /// Günün kapsamdaki giderleri (iptaller dahil, satır kendi durumunu taşır).
  final List<GiderSatiri> giderler;

  /// Günün kapsamdaki veresiyeleri ("Kasaya girmez" kutusunun dökümü).
  final List<VeresiyeSatiri> veresiyeler;
}

/// [KasaEk]i kurar. Kapsam ekranla aynıdır ([kuryeId] / [haric]).
Future<KasaEk> kasaEkVerisi(
  AppDatabase db,
  DateTime gun, {
  required DateTime bugun,
  String? kuryeId,
  String? haric,
  bool gunKapsami = true,
  bool seritVar = false,
  bool kuryeKapsami = false,
}) async {
  // Kurye kartları gün hesabında VE "Elemanlar" kapsamında çizilir (prototip `showCouriers`).
  final kuryeler = gunKapsami || kuryeKapsami;
  final repo = DayEndRepository(db);
  final tahsilatlar = await repo.tahsilatDetaylari(gun, userId: kuryeId, haric: haric);
  var nakit = 0, diger = 0;
  for (final s in tahsilatlar) {
    if (s.kaynak == TahsilatKaynagi.gununSiparisi || s.kaynak == TahsilatKaynagi.duzeltme) {
      continue;
    }
    if (s.odemeTuru == 'nakit') {
      nakit += s.kurus;
    } else {
      diger += s.kurus;
    }
  }
  final giderler = await GiderRepository(db).gunGiderleri(gun, userId: kuryeId, haric: haric);
  final veresiyeler = await GunVeresiyeRepository(db)
      .gununVeresiyeleri(gun, userId: kuryeId, haric: haric);
  return KasaEk(
    ozet: await gunOzetKarti(db, gun, kuryeId: kuryeId),
    kuryeler: kuryeler && gun == bugun ? await kuryeKasaDurumlari(db, gun) : const [],
    gunler: seritVar ? await kasaGunleri(db, bugun) : const [],
    tahsilatNakit: nakit,
    eskiBorcKartHavale: diger,
    giderAdet: giderler.where((g) => !g.iptalEdildi).length,
    devirler: kuryeler && gun != bugun ? await kuryeGunDevirleri(db, gun) : const [],
    tahsilatlar: tahsilatlar,
    giderler: giderler,
    veresiyeler: veresiyeler,
  );
}

/// Geçmiş günün kurye devri satırı (prototip `ArchiveView` "Kurye devri").
class KuryeGunDevri {
  const KuryeGunDevri({
    required this.kurye,
    required this.teslim,
    required this.nakitKurus,
    required this.alindi,
  });

  final User kurye;
  final int teslim;

  /// O gün kuryenin topladığı nakit (gider düşülmüş).
  final int nakitKurus;

  /// O günün kurye hesabı kapatıldı mı (devir alındı)?
  final bool alindi;
}

/// [gun]de iş yapmış kuryelerin devir durumu (teslimi ya da nakdi olmayan kurye listelenmez).
Future<List<KuryeGunDevri>> kuryeGunDevirleri(AppDatabase db, DateTime gun) async {
  final kuryeler = await (db.select(db.users)
        ..where((u) => u.role.equals('kurye'))
        ..orderBy([(u) => OrderingTerm.asc(u.name)]))
      .get();
  final gunSonu = DayEndRepository(db);
  final kapanis = DayClosingRepository(db);
  final sonuc = <KuryeGunDevri>[];
  for (final k in kuryeler) {
    final teslim = await gunSonu.teslimatSayisi(gun, userId: k.id);
    final nakit = (await gunSonu.kasaOzeti(gun, userId: k.id)).netNakit;
    if (teslim == 0 && nakit == 0) continue;
    sonuc.add(KuryeGunDevri(
      kurye: k,
      teslim: teslim,
      nakitKurus: nakit,
      alindi: await kapanis.kapaliMi(ClosingScope.courier, userId: k.id, localDate: gun),
    ));
  }
  return sonuc;
}
