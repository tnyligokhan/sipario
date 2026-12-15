// KURYE KABUĞUNUN VERİSİ — Teslimatlar ve Kasam sekmeleri (prototip `CourierHome`,
// `CourierCash`; dilim 9, 2026-12-16).
//
// HİÇBİR PARA FORMÜLÜ BURADA YAZILMAZ: "Üstümdeki nakit" patronun Kasa ve Kuryeler sayfalarında
// gördüğü rakamın AYNISIDIR ve aynı yerden gelir ([kuryeKasaDurumlari], yani
// `CashHandoverRepository.onizle`). Kurye kendi telefonunda başka bir rakam görseydi devirde
// iki taraf iki ayrı tutarla karşılaşırdı.
//
// SIRA: açık teslimatlar `sort_index` sırasıyla gelir, sıralanmamışlar sonda ve en eskisi önde
// (kurye sayfası ve harita ile aynı kural). "Önce bunu" ve "Sırayı düzenle" bu sırayı
// `elleSirayiYaz` ile yazar; sipariş listesindeki elle sıralamayla tek yazma yolu.
//
// Sorgular kurye kapsamında kalır: açık siparişler atanan kolonuyla (`idx_orders_assigned`),
// müşteri/adres/telefon/kalem/olay okumaları o siparişlerin kimlikleriyle süzülür (her biri
// kendi dizininden). Kuryenin elinde onlarca sipariş olur, binlerce değil.

import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../../data/tablo_akisi.dart';
import '../../data/tr_gun.dart';
import '../../repo/gider_repository.dart';
import '../kasa/kasa_teslimatlari.dart' show TeslimSatiri, gunTeslimleri;
import '../kasa/kasa_verisi.dart' show kuryeKasaDurumlari;
import '../orders/order_list_eylemler.dart' show elleSirayiYaz;
import '../orders/order_queries.dart';

/// Kuryenin elindeki açık bir teslimat — Sıradaki kartı, Sonra listesi ve kurye sipariş
/// penceresinin ihtiyacı olan her şey tek okumada.
class KuryeTeslimati {
  const KuryeTeslimati({
    required this.siparis,
    required this.musteriAd,
    required this.kalemler,
    this.kod,
    this.adres,
    this.not,
    this.telefon,
    this.iptalIstendi = false,
  });

  final Order siparis;

  /// Müşteri adı; tezgâh satışında sabit metin.
  final String musteriAd;

  /// "2 × Damacana, 1 × Pet su" — kurye kartındaki kalem satırı.
  final String kalemler;

  /// Bayi ayarına göre müşteri ya da sipariş kodu; yoksa null ve rozet çizilmez.
  final String? kod;

  /// Müşterinin birincil adresi (liste ve haritayla aynı seçim).
  final AdresBilgi? adres;

  /// Sipariş notu, yoksa müşteri notu.
  final String? not;

  final String? telefon;

  /// Bekleyen iptal isteği var mı (`iptalTalebiCoz` kuralı).
  final bool iptalIstendi;

  String get id => siparis.id;
  int get tutarKurus => siparis.totalKurus;
  String get occurredAt => siparis.occurredAt;
}

/// Teslimatlar sekmesinin tek okuması.
class KuryeGunu {
  const KuryeGunu({
    this.acik = const [],
    this.teslimler = const [],
    this.nakitKurus = 0,
    this.devredildi = false,
  });

  /// Açık teslimatlar, teslim sırasıyla. İlki "Sıradaki"dir.
  final List<KuryeTeslimati> acik;

  /// Bugün teslim ettikleri (yeniden eskiye).
  final List<TeslimSatiri> teslimler;

  /// Kuryenin cebindeki nakit (eksiye düşmez).
  final int nakitKurus;

  /// Bugünkü kurye hesabı kapatıldı mı (patron devri aldı)?
  final bool devredildi;

  int get tahsilKurus => acik.fold(0, (a, t) => a + t.tutarKurus);
  int get teslimToplamKurus => teslimler.fold(0, (a, t) => a + t.kurus);
}

/// Kasam sekmesindeki ödeme dökümünün bir satırı.
class OdemeDokumu {
  const OdemeDokumu({required this.tur, required this.adet, required this.kurus});

  /// `nakit` | `kart` | `havale` | `veresiye`.
  final String tur;
  final int adet;
  final int kurus;
}

/// Kasam sekmesinin tek okuması.
class KuryeKasasi {
  const KuryeKasasi({
    this.nakitKurus = 0,
    this.alinanKurus = 0,
    this.devredildi = false,
    this.dokum = const [],
    this.giderler = const [],
  });

  /// Üstümdeki nakit (eksiye düşmez).
  final int nakitKurus;

  /// Ara tahsilat ve devirle patrona geçen nakit.
  final int alinanKurus;

  final bool devredildi;

  /// Ödeme türlerine göre bugünkü teslimler; dört tür de her zaman listelenir.
  final List<OdemeDokumu> dokum;

  /// Kuryenin bugünkü saha giderleri (iptal edilenler hariç).
  final List<GiderSatiri> giderler;

  int get nakitTeslimSayisi => dokum.where((d) => d.tur == 'nakit').fold(0, (a, d) => a + d.adet);
}

/// Ödeme dökümünün sırası (prototip `PAY`).
const List<String> kOdemeTurleri = ['nakit', 'kart', 'havale', 'veresiye'];

/// Teslimatlar sekmesinin değişebileceği tablolar.
List<ResultSetImplementation<dynamic, dynamic>> _teslimTablolari(AppDatabase db) => [
      db.orders,
      db.orderLines,
      db.orderEvents,
      db.customers,
      db.customerAddresses,
      db.customerPhones,
      db.tenantSettings,
      db.users,
      db.ledgerEntries,
      db.cashHandovers,
      db.dayClosings,
    ];

/// Teslimatlar sekmesi akışı. Ekranda bir kez kurulur.
Stream<KuryeGunu> watchKuryeGunu(AppDatabase db, String kuryeId) =>
    TabloAkisi(db, _teslimTablolari(db), () => kuryeGunuOku(db, kuryeId)).akis;

/// Kasam sekmesi akışı. Ekranda bir kez kurulur.
Stream<KuryeKasasi> watchKuryeKasasi(AppDatabase db, String kuryeId) => TabloAkisi(
      db,
      [db.orders, db.users, db.ledgerEntries, db.cashHandovers, db.dayClosings],
      () => kuryeKasasiOku(db, kuryeId),
    ).akis;

/// Teslimatlar sekmesini bir kez okur.
Future<KuryeGunu> kuryeGunuOku(AppDatabase db, String kuryeId) async {
  final gun = await bugunTrDuzeltilmis(db);
  final kasa = (await kuryeKasaDurumlari(db, gun, kuryeId: kuryeId)).firstOrNull;
  return KuryeGunu(
    acik: await kuryeTeslimatlari(db, kuryeId),
    teslimler: await gunTeslimleri(db, gun, userId: kuryeId),
    nakitKurus: math.max(0, kasa?.kalan ?? 0),
    devredildi: kasa?.kapandi ?? false,
  );
}

/// Kuryenin açık teslimatları, teslim sırasıyla.
Future<List<KuryeTeslimati>> kuryeTeslimatlari(AppDatabase db, String kuryeId) async {
  final siparisler = await (db.select(db.orders)
        ..where((o) =>
            o.assignedUserId.equals(kuryeId) &
            o.status.equals('open') &
            o.deletedAt.isNull()))
      .get();
  if (siparisler.isEmpty) return const [];
  siparisler.sort(_teslimSirasi);

  final siparisIdleri = [for (final o in siparisler) o.id];
  final musteriIdleri = {for (final o in siparisler) ?o.customerId}.toList();

  final musteriler = {
    for (final c in await (db.select(db.customers)..where((c) => c.id.isIn(musteriIdleri))).get())
      c.id: c,
  };
  final adresler = <String, CustomerAddressesData>{};
  for (final a in await (db.select(db.customerAddresses)
        ..where((a) => a.customerId.isIn(musteriIdleri) & a.deletedAt.isNull())
        ..orderBy([(a) => OrderingTerm.desc(a.isPrimary), (a) => OrderingTerm.asc(a.id)]))
      .get()) {
    adresler.putIfAbsent(a.customerId, () => a);
  }
  final telefonlar = <String, String>{};
  for (final p in await (db.select(db.customerPhones)
        ..where((p) => p.customerId.isIn(musteriIdleri) & p.deletedAt.isNull())
        ..orderBy([(p) => OrderingTerm.desc(p.isPrimary), (p) => OrderingTerm.asc(p.id)]))
      .get()) {
    telefonlar.putIfAbsent(p.customerId, () => p.phoneE164);
  }
  final kalemler = <String, List<String>>{};
  for (final l in await (db.select(db.orderLines)
        ..where((l) => l.orderId.isIn(siparisIdleri) & l.deletedAt.isNull())
        ..orderBy([(l) => OrderingTerm.asc(l.id)]))
      .get()) {
    kalemler.putIfAbsent(l.orderId, () => []).add(
          l.isCustom ? l.productName : '${l.qty} × ${l.productName}',
        );
  }
  final olaylar = <String, List<OrderEvent>>{};
  for (final e in await (db.select(db.orderEvents)
        ..where((e) =>
            e.orderId.isIn(siparisIdleri) &
            e.eventType.isIn(const ['cancel_requested', 'cancel_rejected', 'cancelled', 'delivered'])))
      .get()) {
    olaylar.putIfAbsent(e.orderId, () => []).add(e);
  }
  final ayar =
      await (db.select(db.tenantSettings)..where((t) => t.id.equals(1))).getSingleOrNull();
  final kodTercihi = ayar?.orderCodeDisplay ?? 'musteri';

  return [
    for (final o in siparisler)
      () {
        final c = musteriler[o.customerId];
        final a = adresler[o.customerId];
        final siparisNotu = o.note?.trim() ?? '';
        final musteriNotu = c?.note?.trim() ?? '';
        return KuryeTeslimati(
          siparis: o,
          musteriAd: c?.name ?? 'Tezgâh satışı',
          kalemler: (kalemler[o.id] ?? const []).join(', '),
          kod: satirKodu(tercih: kodTercihi, musteriCode: c?.code, siparisCode: o.code),
          adres: a == null
              ? null
              : AdresBilgi(metin: a.addressText, bolge: a.region, lat: a.lat, lng: a.lng),
          not: siparisNotu.isNotEmpty ? siparisNotu : (musteriNotu.isNotEmpty ? musteriNotu : null),
          telefon: telefonlar[o.customerId],
          iptalIstendi: iptalTalebiCoz(olaylar[o.id] ?? const []) != null,
        );
      }(),
  ];
}

/// Teslim sırası: elle sıralananlar önde, sonra en eskisi.
int _teslimSirasi(Order a, Order b) {
  final sa = a.sortIndex, sb = b.sortIndex;
  if (sa != null && sb != null && sa != sb) return sa.compareTo(sb);
  if (sa != null && sb == null) return -1;
  if (sa == null && sb != null) return 1;
  final z = a.occurredAt.compareTo(b.occurredAt);
  return z != 0 ? z : a.id.compareTo(b.id);
}

/// Kasam sekmesini bir kez okur.
Future<KuryeKasasi> kuryeKasasiOku(AppDatabase db, String kuryeId) async {
  final gun = await bugunTrDuzeltilmis(db);
  final kasa = (await kuryeKasaDurumlari(db, gun, kuryeId: kuryeId)).firstOrNull;
  final teslimler = await gunTeslimleri(db, gun, userId: kuryeId);
  final giderler = await GiderRepository(db).gunGiderleri(gun, userId: kuryeId);
  return KuryeKasasi(
    nakitKurus: math.max(0, kasa?.kalan ?? 0),
    alinanKurus: kasa?.alinan ?? 0,
    devredildi: kasa?.kapandi ?? false,
    dokum: [
      for (final tur in kOdemeTurleri)
        () {
          final xs = teslimler.where((t) => t.odemeTuru == tur);
          return OdemeDokumu(
            tur: tur,
            adet: xs.length,
            kurus: xs.fold(0, (a, t) => a + t.kurus),
          );
        }(),
    ],
    giderler: [for (final g in giderler) if (!g.iptalEdildi) g],
  );
}

/// "Önce bunu": siparişi kuryenin teslim sırasının başına alır. Yazım sipariş listesindeki
/// elle sıralamayla aynı yoldan geçer (olay → outbox).
Future<void> onceBunu(AppDatabase db, String kuryeId, String orderId) async {
  final acik = await kuryeTeslimatlari(db, kuryeId);
  final secilen = acik.where((t) => t.id == orderId).toList();
  if (secilen.isEmpty) return;
  await teslimSirasiniYaz(db, [...secilen, ...acik.where((t) => t.id != orderId)]);
}

/// "Sırayı düzenle"nin kalıcı yazımı. Yalnız değişen satırlar yazılır.
Future<void> teslimSirasiniYaz(AppDatabase db, List<KuryeTeslimati> sira) =>
    elleSirayiYaz(db, [for (final t in sira) OrderListItem(order: t.siparis)]);
