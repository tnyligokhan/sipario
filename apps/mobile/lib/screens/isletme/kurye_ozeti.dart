// KURYE ÖZETİ — Kuryeler listesi ve kurye sayfasının okuduğu veri (prototip `CouriersPage`,
// `CourierPage`; dilim 8, 2026-12-15).
//
// HİÇBİR PARA FORMÜLÜ BURADA YAZILMAZ: kuryedeki nakit, devir ve gider rakamları Kasa'nın
// kullandığı [kuryeKasaDurumlari]ndan gelir (`CashHandoverRepository.onizle`). Teslim ve açık
// sipariş sayıları Bugün ekranıyla AYNI tanımdır (teslimi fiilen yapan, yoksa atanan kurye).
//
// Pasif kuryenin kasa durumu okunmaz: Kasa da onu listelemez ve pasif kuryeye sipariş atanamaz.

import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../auth/session.dart';
import '../../data/app_database.dart';
import '../../data/tablo_akisi.dart';
import '../../sync/konum_api.dart';
import '../../data/tr_gun.dart';
import '../kasa/kasa_teslimatlari.dart' show TeslimSatiri, gunTeslimleri;
import '../kasa/kasa_verisi.dart' show KuryeKasaDurumu, kuryeKasaDurumlari;
import '../shell/ana_ozet.dart' show trGunSiniri;

/// "Son görülme" okuma dikişi — testler sahtesini koyar. Kaynak canlı konum bildirimidir
/// (`/locations/live`, ENVANTER E.8: yeni API yok); dönen harita kullanıcı kimliğinden sunucu
/// damgasına (ISO) gider. Ağ yoksa ya da oturum yoksa BOŞ döner, hata göstermez: son görülme
/// bilgi satırıdır, sayfanın geri kalanı yerel veriyle çalışır.
Future<Map<String, String>> Function(AppDatabase db) kuryeSonGorulmeleri = _sunucudanSonGorulme;

Future<Map<String, String>> _sunucudanSonGorulme(AppDatabase db) async {
  try {
    final meta = await db.syncState();
    final token = meta.authToken;
    if (token == null) return const {};
    final konumlar =
        await KonumApi(baseUrl: Session.baseUrlOf(meta), token: token).canliKonumlar();
    return {
      for (final k in konumlar)
        if (k.bildirilenIso.isNotEmpty) k.userId: k.bildirilenIso,
    };
  } catch (_) {
    return const {};
  }
}

/// Kurye satırının değişebileceği tablolar.
List<ResultSetImplementation<dynamic, dynamic>> _tablolar(AppDatabase db) => [
      db.users,
      db.orders,
      db.orderLines,
      db.ledgerEntries,
      db.cashHandovers,
      db.dayClosings,
    ];

/// Bir kuryenin bugünkü özeti (liste kartı ve kurye sayfasının üst kısmı).
class KuryeOzeti {
  const KuryeOzeti({required this.kurye, required this.teslim, required this.acik, this.kasa});

  final User kurye;

  /// Bugün teslim ettiği sipariş sayısı.
  final int teslim;

  /// Elindeki açık sipariş sayısı.
  final int acik;

  /// Bugünkü kasa durumu; pasif kuryede null.
  final KuryeKasaDurumu? kasa;

  bool get aktif => kurye.status == 'active';

  /// Sahada sayılır mı: aktif ve elinde açık sipariş var.
  bool get sahada => aktif && acik > 0;

  /// Kuryede kalan nakit (eksiye düşmez).
  int get kalanKurus => math.max(0, kasa?.kalan ?? 0);

  /// Bugünkü hesabı kapatıldı mı (devir alındı)?
  bool get devredildi => kasa?.kapandi ?? false;

  /// Kısa ad: ilk sözcük.
  String get kisaAd {
    final ad = kurye.name.trim();
    return ad.isEmpty ? 'Kurye' : ad.split(RegExp(r'\s+')).first;
  }

  /// Durum çipinin metni.
  String get durum => !aktif ? 'Pasif' : acik > 0 ? 'Sahada, $acik açık' : 'Boşta';

  /// Devir kutusunun metni.
  String get devir => devredildi ? 'Alındı' : kalanKurus > 0 ? 'Bekliyor' : 'Yok';
}

/// Kuryeler sayfasının tamamı: kartlar ve üstteki üç özet.
class KuryeListesi {
  const KuryeListesi(this.kuryeler);

  final List<KuryeOzeti> kuryeler;

  int get aktifSayi => kuryeler.where((k) => k.aktif).length;
  int get sahadaSayi => kuryeler.where((k) => k.sahada).length;
  int get teslimToplam => kuryeler.fold(0, (a, k) => a + k.teslim);
  int get acikToplam => kuryeler.fold(0, (a, k) => a + k.acik);
  int get kuryelerdeKurus => kuryeler.fold(0, (a, k) => a + k.kalanKurus);
}

/// Kuryeler listesi akışı. Ekranda bir kez kurulur.
Stream<KuryeListesi> watchKuryeListesi(AppDatabase db) =>
    TabloAkisi(db, _tablolar(db), () => kuryeListesiOku(db)).akis;

/// Kuryeler listesini bir kez okur.
Future<KuryeListesi> kuryeListesiOku(AppDatabase db, {String? kuryeId}) async {
  final gun = await bugunTrDuzeltilmis(db);
  final b = trGunSiniri(gun);
  final kosul = kuryeId == null ? '' : 'AND u.id = ?';
  // Sayım tanımı Bugün ekranıyla aynı (`bugun_ozeti.dart`): teslimi fiilen yapan, yoksa atanan.
  final satirlar = await db.customSelect(
    '''
    SELECT u.id AS id,
      (SELECT COUNT(*) FROM orders o WHERE o.deleted_at IS NULL AND o.status = 'delivered'
          AND COALESCE(o.delivered_by_user_id, o.assigned_user_id) = u.id
          AND datetime(COALESCE(o.delivered_at, o.occurred_at)) >= datetime(?) AND datetime(COALESCE(o.delivered_at, o.occurred_at)) < datetime(?)) AS teslim,
      (SELECT COUNT(*) FROM orders o WHERE o.deleted_at IS NULL AND o.status = 'open'
          AND o.assigned_user_id = u.id) AS acik
      FROM users u
     WHERE u.role = 'kurye' $kosul
    ''',
    variables: [
      Variable<String>(b.bas),
      Variable<String>(b.son),
      if (kuryeId != null) Variable<String>(kuryeId),
    ],
    readsFrom: {db.users, db.orders},
  ).get();
  final sayim = {
    for (final r in satirlar) r.read<String>('id'): (r.read<int>('teslim'), r.read<int>('acik')),
  };

  final kuryeler = await (db.select(db.users)
        ..where((u) =>
            u.role.equals('kurye') &
            (kuryeId == null ? const Constant(true) : u.id.equals(kuryeId)))
        ..orderBy([(u) => OrderingTerm.asc(u.name)]))
      .get();
  final kasalar = {
    for (final k in await kuryeKasaDurumlari(db, gun, kuryeId: kuryeId)) k.kurye.id: k,
  };

  final ozetler = [
    for (final k in kuryeler)
      KuryeOzeti(
        kurye: k,
        teslim: sayim[k.id]?.$1 ?? 0,
        acik: sayim[k.id]?.$2 ?? 0,
        kasa: kasalar[k.id],
      ),
  ];
  // Aktifler önde, pasifler sonda (ada göre sıra korunur).
  ozetler.sort((a, b) => (a.aktif == b.aktif) ? 0 : (a.aktif ? -1 : 1));
  return KuryeListesi(ozetler);
}

/// Kuryenin elindeki açık bir sipariş.
class ElindekiSiparis {
  const ElindekiSiparis({
    required this.id,
    required this.musteriAd,
    required this.kalemler,
    required this.tutarKurus,
    required this.occurredAt,
  });

  final String id;
  final String musteriAd;
  final String kalemler;
  final int tutarKurus;
  final DateTime occurredAt;
}

/// Son günlerden bir gün: o gün teslim edilen sipariş sayısı.
class KuryeGunu {
  const KuryeGunu({required this.gun, required this.adet, required this.bugun});

  final DateTime gun;
  final int adet;
  final bool bugun;
}

/// Kurye sayfasının verisi.
class KuryeDetayi {
  const KuryeDetayi({
    required this.ozet,
    required this.elinde,
    required this.teslimler,
    required this.hafta,
  });

  final KuryeOzeti ozet;

  /// Elindeki açık siparişler: elle sıralanmışlar önce, sonra en eskisi.
  final List<ElindekiSiparis> elinde;

  /// Bugün teslim ettikleri (yeniden eskiye).
  final List<TeslimSatiri> teslimler;

  /// Son yedi gün, eskiden yeniye; son öğe bugündür.
  final List<KuryeGunu> hafta;

  int get teslimToplamKurus => teslimler.fold(0, (a, t) => a + t.kurus);

  /// Son yedi günün teslim toplamı. Ortalama yazılmaz: seyrek çalışan kuryede
  /// yuvarlanmış ortalama "0" çıkıp yanıltıyordu.
  int get haftaToplam => hafta.fold(0, (a, g) => a + g.adet);
}

/// Kurye sayfası akışı. Kurye silinmiş ya da henüz inmemişse null verir.
Stream<KuryeDetayi?> watchKuryeDetayi(AppDatabase db, String kuryeId) =>
    TabloAkisi(db, _tablolar(db), () => kuryeDetayiOku(db, kuryeId)).akis;

/// Kurye sayfasını bir kez okur.
Future<KuryeDetayi?> kuryeDetayiOku(AppDatabase db, String kuryeId) async {
  final liste = await kuryeListesiOku(db, kuryeId: kuryeId);
  if (liste.kuryeler.isEmpty) return null;
  final gun = await bugunTrDuzeltilmis(db);

  final acik = await db.customSelect(
    '''
    SELECT o.id AS id, o.total_kurus AS tutar, o.occurred_at AS zaman, c.name AS musteri,
           (SELECT group_concat(
                     CASE WHEN l.is_custom = 1 THEN l.product_name
                          ELSE l.qty || ' × ' || l.product_name END, ', ')
              FROM order_lines l
             WHERE l.order_id = o.id AND l.deleted_at IS NULL) AS kalemler
      FROM orders o
      LEFT JOIN customers c ON c.id = o.customer_id
     WHERE o.deleted_at IS NULL AND o.status = 'open' AND o.assigned_user_id = ?
     ORDER BY o.sort_index IS NULL, o.sort_index, o.occurred_at
    ''',
    variables: [Variable<String>(kuryeId)],
    readsFrom: {db.orders, db.customers, db.orderLines},
  ).get();

  // Son yedi gün: metin aralığı dizinle daraltılır (`idx_orders_status_occurred`), gün ataması
  // Dart'ta TR saatiyle yapılır (Kasa gün şeridiyle aynı yöntem).
  final gunler = [for (var i = 6; i >= 0; i--) gun.subtract(Duration(days: i))];
  final bas = trGunBasiUtc(gunler.first).subtract(const Duration(days: 1)).toIso8601String();
  final teslimZamanlari = await db.customSelect(
    '''
    SELECT COALESCE(delivered_at, occurred_at) AS zaman FROM orders
     WHERE status = 'delivered' AND deleted_at IS NULL AND COALESCE(delivered_at, occurred_at) >= ?
       AND COALESCE(delivered_by_user_id, assigned_user_id) = ?
    ''',
    variables: [Variable<String>(bas), Variable<String>(kuryeId)],
    readsFrom: {db.orders},
  ).get();
  final adet = <String, int>{};
  for (final r in teslimZamanlari) {
    final an = DateTime.tryParse(r.read<String>('zaman'));
    if (an == null) continue;
    final k = trGunAnahtari(trGunu(an));
    adet[k] = (adet[k] ?? 0) + 1;
  }

  return KuryeDetayi(
    ozet: liste.kuryeler.single,
    elinde: [
      for (final r in acik)
        ElindekiSiparis(
          id: r.read<String>('id'),
          musteriAd: r.readNullable<String>('musteri') ?? 'Tezgâh satışı',
          kalemler: r.readNullable<String>('kalemler') ?? '',
          tutarKurus: r.read<int>('tutar'),
          occurredAt: DateTime.parse(r.read<String>('zaman')),
        ),
    ],
    teslimler: await gunTeslimleri(db, gun, userId: kuryeId),
    hafta: [
      for (final g in gunler)
        KuryeGunu(gun: g, adet: adet[trGunAnahtari(g)] ?? 0, bugun: g == gun),
    ],
  );
}
