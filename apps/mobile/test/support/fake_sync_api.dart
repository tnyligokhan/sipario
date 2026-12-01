import 'package:sipario/sync/sync_api.dart';

/// Ağsız test için sahte SyncApi. Gönderilen partileri yakalar; push/pull yanıtları yapılandırılır.
class FakeSyncApi implements SyncApi {
  final List<List<Map<String, Object?>>> pushedBatches = [];
  final List<PullResponse> pullQueue = [];
  String? serverTime;

  /// Sunucunun bildirdiği sözleşme sürümü. null = "bu sunucu sürümünü söylemiyor" (eski sunucu).
  String? apiSurum;

  /// Oturumun bayisi (API 1.32.0+). null = "bu sunucu bayiyi söylemiyor" (eski sunucu).
  String? tenantId;

  /// Özel push yanıtı; null ise varsayılan olarak tüm olaylar 'applied' + artan seq.
  PushResponse Function(List<Map<String, Object?>> events)? pushHandler;

  @override
  Future<PushResponse> push(List<Map<String, Object?>> events) async {
    pushedBatches.add(events);
    if (pushHandler != null) return pushHandler!(events);

    var seq = 0;
    final results = events
        .map((e) => EventResult(
              clientEventId: e['client_event_id'] as String,
              status: 'applied',
              serverSeq: ++seq,
            ))
        .toList();
    return PushResponse(
        results: results,
        currentSeq: seq,
        serverTime: serverTime,
        apiSurum: apiSurum,
        tenantId: tenantId);
  }

  /// Motorun gönderdiği pull parametreleri — sayfalı snapshot testleri bunu okur.
  final List<({int since, String? snapshotImleci})> pullCagrilari = [];

  @override
  Future<PullResponse> pull({required int since, int limit = 500, String? snapshotImleci}) async {
    pullCagrilari.add((since: since, snapshotImleci: snapshotImleci));
    if (pullQueue.isEmpty) {
      return PullResponse(
          mode: 'delta',
          cursor: since,
          hasMore: false,
          currentSeq: since,
          apiSurum: apiSurum,
          tenantId: tenantId);
    }
    return pullQueue.removeAt(0);
  }
}
