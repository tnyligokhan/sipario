// Hesap sayfası testlerinin fikstürü: oturumu açık bir bellek içi cihaz ve sayfanın kurulumu.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:sipario/auth/session.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/data/outbox.dart';
import 'package:sipario/screens/isletme/ayarlar/hesap_ekrani.dart';

class HesapOrtami {
  HesapOrtami() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;
  int cikisSayisi = 0;
  int esitlemeSayisi = 0;

  /// Oturumdaki kimlik. [aylik] sıfırsa kullanım hakkı kartı çizilmez.
  Future<void> oturum({
    String rol = 'patron',
    String? kullanici = 'hasan',
    int kalan = 12,
    int aylik = 50,
  }) =>
      (db.update(db.syncMeta)..where((t) => t.id.equals(1))).write(SyncMetaCompanion(
        authToken: const Value('t'),
        userName: const Value('Hasan Demir'),
        userRole: Value(rol),
        tenantName: const Value('Demir Su'),
        tenantCode: const Value('demirsu'),
        savedUsername: Value(kullanici),
        routeCredits: Value(kalan),
        routeCreditsMonthly: Value(aylik),
      ));

  Future<void> bekleyenKayit() => enqueueOutbox(db,
      entityType: 'customer',
      op: 'upsert',
      entityId: 'm1',
      payload: const {'id': 'm1'},
      occurredAt: '2026-12-15T10:00:00.000Z');

  Widget sayfa() => HesapEkrani(
        db: db,
        session: Session(db),
        onCikis: () => cikisSayisi++,
        onEsitleme: () => esitlemeSayisi++,
      );
}
