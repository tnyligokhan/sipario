// Çağrı geçmişi veri testlerinin fikstürü: bellek içi veritabanı, çağrı, müşteri ve muaf
// numara yazımı. Saatler "şimdi"ye göre dakika farkıyla verilir; bugün özeti gün sınırını
// sunucu saatiyle düzeltilmiş Türkiye gününden hesaplar.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:sipario/data/app_database.dart';

class CagriOrtami {
  CagriOrtami() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;
  final DateTime _simdi = DateTime.now().toUtc();

  Future<void> kapat() => db.close();

  /// [dkOnce] dakika önce yazılmış bir çağrı. [yon]: incoming | missed | outgoing.
  Future<void> cagri(
    String id, {
    required String numara,
    required String yon,
    required int dkOnce,
    String? musteriId,
    String? siparisId,
    bool silinmis = false,
  }) async {
    final an = _simdi.subtract(Duration(minutes: dkOnce)).toIso8601String();
    await db.into(db.callLogs).insert(CallLogsCompanion.insert(
          id: id,
          customerId: Value(musteriId),
          phoneE164: numara,
          phoneLast10: numara.substring(numara.length - 10),
          direction: yon,
          relatedOrderId: Value(siparisId),
          occurredAt: an,
          updatedOccurredAt: an,
          deletedAt: Value(silinmis ? an : null),
        ));
  }

  Future<void> musteri(String id, String ad) => db.into(db.customers).insert(
      CustomersCompanion.insert(id: id, name: ad, updatedOccurredAt: _simdi.toIso8601String()));

  Future<void> muaf(String numara, {bool silinmis = false}) =>
      db.into(db.exemptNumbers).insert(ExemptNumbersCompanion.insert(
            id: 'muaf-$numara',
            phoneE164: numara,
            phoneLast10: numara.substring(numara.length - 10),
            updatedOccurredAt: _simdi.toIso8601String(),
            deletedAt: Value(silinmis ? _simdi.toIso8601String() : null),
          ));
}
