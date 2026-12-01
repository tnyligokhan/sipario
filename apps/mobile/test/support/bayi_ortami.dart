// BAYİ AYRIMI TESTLERİNİN FİKSTÜRÜ (2026-12-01).
//
// Bir telefon dosyası, onun senkron motoru ve istenen bayiyle "giriş yapan" sahte sunucu tek
// nesnede durur. Testler dosyanın sahibini, kuyruğu ve girişi bu dar yüzeyden kurar ve okur.

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:sipario/auth/auth_api.dart';
import 'package:sipario/auth/session.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/sync/sync_engine.dart';

import 'fake_sync_api.dart';

class BayiOrtami {
  BayiOrtami() : db = AppDatabase(NativeDatabase.memory()) {
    motor = SyncEngine(db, api);
  }

  final AppDatabase db;
  final FakeSyncApi api = FakeSyncApi();
  late final SyncEngine motor;
  final SahteGirisApi giris = SahteGirisApi();

  late final Session oturum = Session(db, apiFactory: (_) => giris);

  Future<void> kapat() => db.close();

  /// Dosyanın sahibini ve son kullanıcısını doğrudan yazar (önceki bir girişin izi).
  Future<void> dosyaSahibi({String? bayi, String? kullanici, int imlec = 0}) =>
      (db.update(db.syncMeta)..where((t) => t.id.equals(1))).write(SyncMetaCompanion(
        tenantId: Value(bayi),
        userId: Value(kullanici),
        lastPulledSeq: Value(imlec),
      ));

  /// Kuyruğa doğrudan bir satır koyar; [bayi] verilmezse damgasız (v33 öncesi satır gibi).
  Future<void> kuyrukSatiri(String olay, {String? bayi, String durum = 'pending'}) =>
      db.into(db.outbox).insert(OutboxCompanion.insert(
            clientEventId: olay,
            entityType: 'customer',
            op: 'upsert',
            entityId: Value('m-$olay'),
            payload: jsonEncode({'id': 'm-$olay', 'name': 'Müşteri $olay'}),
            occurredAt: '2026-12-01T10:00:00Z',
            createdAt: '2026-12-01T10:00:00Z',
            status: Value(durum),
            tenantId: Value(bayi),
          ));

  Future<OutboxData> satir(String olay) =>
      (db.select(db.outbox)..where((t) => t.clientEventId.equals(olay))).getSingle();

  Future<SyncMetaData> meta() => db.syncState();

  /// Son push partisinde sunucuya giden olayların kimlikleri.
  List<String> gidenOlaylar() =>
      [for (final e in api.pushedBatches.expand((p) => p)) e['client_event_id'] as String];

  /// Son push partisinde [olay]ın taşıdığı damga; anahtar hiç yoksa `'<yok>'`.
  Object? gidenDamga(String olay) {
    final e = api.pushedBatches
        .expand((p) => p)
        .firstWhere((e) => e['client_event_id'] == olay);
    return e.containsKey('tenant_id') ? e['tenant_id'] : '<yok>';
  }

  Future<GirisSonucu> girisYap() =>
      oturum.login(tenantCode: 'bayi', username: 'patron', password: 'sifre');
}

/// Girişte istenen bayi ve kullanıcıyla dönen sahte kimlik sunucusu.
class SahteGirisApi implements AuthApi {
  String? bayi = 'bayi-a';
  String kullanici = 'kullanici-1';

  @override
  String get baseUrl => kDefaultApiBaseUrl;

  @override
  Future<LoginResult> login({
    required String tenantCode,
    required String username,
    required String password,
    required String deviceId,
  }) async =>
      LoginResult(
        token: 'jeton-$kullanici',
        userId: kullanici,
        userName: 'Kullanıcı',
        userRole: 'patron',
        tenantName: 'Bayi',
        tenantId: bayi,
      );

  @override
  Future<void> logout(String token) async {}

  @override
  Future<bool> parolaDogrula({required String token, required String password}) async => true;

  @override
  Future<String> parolaSifirla({required String tenantCode, required String username}) async =>
      'ok';
}
