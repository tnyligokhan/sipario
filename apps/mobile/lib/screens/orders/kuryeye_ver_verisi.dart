// KURYEYE VER penceresinin verisi ve seçim durumu (`kuryeye_ver_sheet.dart`).
//
// Semt = müşterinin birincil adresindeki bölge (`customer_addresses.region`). Veri pencere açılırken
// bir kez okunur; hesaplar (aynı semt sayısı, öneri, kuryesiz diğerleri) saf metotlardır.

import 'package:flutter/foundation.dart';

import '../../data/app_database.dart';
import '../../repo/team.dart';
import 'order_queries.dart';

/// Pencerenin anlık verisi: sipariş, kişiler, açık siparişler, bölgeler, kalemler.
class AtamaVerisi {
  AtamaVerisi({
    required this.siparis,
    required this.kisiler,
    required this.acik,
    required this.adresler,
    required this.satirlar,
    required this.benId,
  });

  final OrderListItem siparis;

  /// Aktif personel (kuryeler önce). Oturumdaki kişi "Ben götürürüm" satırındadır.
  final List<User> kisiler;
  final List<OrderListItem> acik;
  final Map<String, AdresBilgi> adresler;
  final Map<String, List<OrderLine>> satirlar;
  final String? benId;

  static Future<AtamaVerisi> oku(AppDatabase db, OrderListItem siparis) async => AtamaVerisi(
    siparis: siparis,
    kisiler: await watchAtamaHedefleri(db).first,
    acik: await watchOrders(db, OrderFilter.acik).first,
    adresler: await watchBirincilAdresler(db).first,
    satirlar: await watchOrderLinesByOrder(db).first,
    benId: (await db.syncState()).userId,
  );

  String? bolge(OrderListItem o) {
    final id = o.order.customerId;
    final b = id == null ? null : adresler[id]?.bolge;
    return (b == null || b.trim().isEmpty) ? null : b.trim();
  }

  String kalemler(OrderListItem o) => (satirlar[o.order.id] ?? const <OrderLine>[])
      .map((l) => serbestMi(l) ? l.productName : '${l.qty} × ${l.productName}')
      .join(', ');

  bool ayniSemt(OrderListItem o) {
    final b = bolge(siparis);
    return b != null && bolge(o) == b;
  }

  /// Kişinin bu sipariş dışındaki açık siparişleri.
  List<OrderListItem> elindekiler(String kisiId) => [
    for (final o in acik)
      if (o.order.assignedUserId == kisiId && o.order.id != siparis.order.id) o,
  ];

  /// Satır olarak gösterilen kişiler (ben hariç), önce aynı semtte en çok işi olan, sonra en az
  /// işi olan.
  List<User> siraliKisiler() {
    final liste = [
      for (final k in kisiler)
        if (k.id != benId) k,
    ];
    int ayni(User k) => elindekiler(k.id).where(ayniSemt).length;
    liste.sort((a, b) {
      final s = ayni(b).compareTo(ayni(a));
      if (s != 0) return s;
      return elindekiler(a.id).length.compareTo(elindekiler(b.id).length);
    });
    return liste;
  }

  /// "Öneri": sıralamanın ilki ikinciden açıkça iyiyse.
  String? oneri() {
    final l = siraliKisiler();
    if (l.length < 2) return null;
    final a = l[0], b = l[1];
    final aAyni = elindekiler(a.id).where(ayniSemt).length;
    final bAyni = elindekiler(b.id).where(ayniSemt).length;
    return (aAyni > bAyni || elindekiler(a.id).length < elindekiler(b.id).length) ? a.id : null;
  }

  /// Kuryesi olmayan diğer açık siparişler — aynı semttekiler önce, sonra en eski.
  List<OrderListItem> kuryesizDigerleri() {
    final l = [
      for (final o in acik)
        if (o.order.assignedUserId == null && o.order.id != siparis.order.id) o,
    ];
    l.sort((a, b) {
      final s = (ayniSemt(b) ? 1 : 0).compareTo(ayniSemt(a) ? 1 : 0);
      return s != 0 ? s : a.order.occurredAt.compareTo(b.order.occurredAt);
    });
    return l;
  }
}

/// Seçim durumu — gövde ve alt düğme aynı nesneyi dinler.
class AtamaSecimi extends ChangeNotifier {
  AtamaSecimi({required this.kime, required Set<String> ekler}) : _ekler = ekler;

  String? kime;
  final Set<String> _ekler;

  Set<String> get ekler => _ekler;

  void sec(String id) {
    kime = id;
    notifyListeners();
  }

  void ekDegistir(String id) {
    _ekler.contains(id) ? _ekler.remove(id) : _ekler.add(id);
    notifyListeners();
  }
}
