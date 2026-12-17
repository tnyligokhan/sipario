import 'package:drift/drift.dart';

import 'app_database.dart' show Order;

/// Siparişin hangi GÜNE ait olduğunu söyleyen an: teslim edildiyse TESLİM anı, değilse açıldığı an.
/// Liste, sekme sayacı ve gün seçimi bunu kullanır; gün hesapları tek ölçütte buluşur.
extension SiparisGunAni on Order {
  String get gunAni => status == 'delivered' ? (deliveredAt ?? occurredAt) : occurredAt;
}

/// `orders.delivered_at` önbelleğini olay günlüğüyle eşitler (v41, 2026-12-17).
///
/// **Neden var:** teslimin günü uzun süre siparişin AÇILDIĞI andan (`occurred_at`) okunuyordu.
/// Dün açılıp bugün teslim edilen sipariş dünün teslimatına ve cirosuna yazılıyor, parası ise
/// bugünün kasasına giriyordu; iki gün de yanlış konuşuyordu (kullanıcı bildirdi). Doğru kaynak
/// `delivered` olayının zamanıdır, bu kolon onun önbelleğidir.
///
/// **Neden her açılışta ve her senkron sayfasından sonra:** sunucu kolonu göndermez. Sipariş satırı
/// ile `delivered` olayı farklı sayfalarda inebilir; sayfa sonunda koşan bu eşitleme ikisi de
/// yerine oturunca değeri yazar. Olayı henüz inmemiş teslimde açılış anına düşülür ki sipariş
/// hiçbir günde kaybolmasın; olay inince değer düzelir. Yalnız değişen satırlara yazılır.
///
/// Teslim olmayan siparişte değer null'a çekilir (iptal edilmiş teslim günlerde sayılmaz).
Future<void> teslimZamanlariniTazele(GeneratedDatabase db) async {
  // Açık akışlar (gün özeti, liste) değişikliği duysun diye tablo bildirilir.
  final orders = {db.allTables.firstWhere((t) => t.actualTableName == 'orders')};
  const enSonTeslim = '''
    COALESCE(
      (SELECT MAX(e.occurred_at) FROM order_events e
        WHERE e.order_id = orders.id AND e.event_type = 'delivered'),
      orders.occurred_at)''';
  await db.customUpdate(
    '''
    UPDATE orders SET delivered_at = $enSonTeslim
     WHERE status = 'delivered' AND delivered_at IS NOT $enSonTeslim
    ''',
    updates: orders,
  );
  await db.customUpdate(
    "UPDATE orders SET delivered_at = NULL WHERE status <> 'delivered' AND delivered_at IS NOT NULL",
    updates: orders,
  );
}
