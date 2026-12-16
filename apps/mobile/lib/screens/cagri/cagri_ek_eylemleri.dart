// Çağrı kartının dilim 10 eylemlerinin VERİ adımları. Gezinmeyi kabuk yapar
// (`home_shell_cagri.dart`); burada yalnız taslak kurulur ve muaf kaydı yazılır. Kabuk bu
// dosyayı tek satırla içe aktarır, ayrıntı çözücüsü de buradan dışa açılır.

import '../../data/app_database.dart';
import '../../repo/exempt_number_repository.dart';
import '../orders/musteri_eylemleri.dart' show telefonE164;
import '../orders/order_parts.dart' show LineDraft;
import '../orders/siparis_tekrari.dart';

export 'cagri_ayrinti.dart' show CagriAyrinti, cagriAyrintiCoz;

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
