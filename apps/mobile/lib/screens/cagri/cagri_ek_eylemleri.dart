// Çağrı kartının dilim 10 eylemlerinin VERİ adımları. Gezinmeyi kabuk yapar
// (`home_shell_cagri.dart`); burada yalnız taslak kurulur ve muaf kaydı yazılır. Kabuk bu
// dosyayı tek satırla içe aktarır, ayrıntı çözücüsü de buradan dışa açılır.

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../../repo/exempt_number_repository.dart';
import '../orders/musteri_eylemleri.dart' show telefonE164;
import '../orders/order_parts.dart' show LineDraft;
import '../orders/siparis_tekrari.dart';

export 'cagri_ayrinti.dart' show CagriAyrinti, cagriAyrintiCoz;
export 'kart_yetki_dosyasi.dart' show KartYetkisi, kartYetkiDosyasi;

/// "Aynısını tekrarla": siparişin güncel tutarlı taslağı. Sipariş bulunamazsa null.
Future<List<LineDraft>?> cagriTekrarTaslagi(AppDatabase db, String siparisId) async {
  final o = await (db.select(db.orders)..where((t) => t.id.equals(siparisId)))
      .getSingleOrNull();
  if (o == null) return null;
  final taslak = await siparisTekrarTaslagi(db, o);
  return taslak.isEmpty ? null : taslak;
}

/// "Kişisel numara, bir daha gösterme": numarayı muaf listesine yazar (zaten muafsa yazmaz).
Future<void> cagriNumarasiniMuafYap(AppDatabase db, String numara) async {
  final repo = ExemptNumberRepository(db);
  if (await repo.isExempt(numara)) return;
  await repo.add(phoneE164: telefonE164(numara) ?? numara, label: 'Çağrı kartından');
}

/// Kurulum sihirbazındaki "kartı dene" adımının numarası: işletmenin SON siparişindeki müşteri.
/// Bayi deneme kartında kendi müşterisini, açık siparişi ve her zamanki siparişiyle görür; boş
/// bir "kayıtsız numara" kartı neyin çalıştığını anlatmıyordu. Henüz sipariş yoksa null döner ve
/// deneme eskisi gibi kayıtsız kartla yapılır. Tek atış okumadır (dizin: `idx_orders_occurred`,
/// `idx_phones_customer`).
Future<String?> cagriDenemeNumarasi(AppDatabase db) async {
  final son = await (db.select(db.orders)
        ..where((o) => o.deletedAt.isNull() & o.customerId.isNotNull())
        ..orderBy([(o) => OrderingTerm.desc(o.occurredAt)])
        ..limit(1))
      .getSingleOrNull();
  final musteriId = son?.customerId;
  if (musteriId == null) return null;
  final tel = await (db.select(db.customerPhones)
        ..where((p) => p.customerId.equals(musteriId) & p.deletedAt.isNull())
        ..orderBy([(p) => OrderingTerm.desc(p.isPrimary)])
        ..limit(1))
      .getSingleOrNull();
  return tel?.phoneE164;
}
