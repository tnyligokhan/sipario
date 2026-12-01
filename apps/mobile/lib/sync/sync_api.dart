import 'dart:convert';

import 'package:http/http.dart' as http;

/// Senkron sunucu yüzeyi (tek yazma push, tek okuma pull). Arayüz enjekte edilir → sync motoru
/// gerçek ağ olmadan test edilebilir (sahte SyncApi).
abstract interface class SyncApi {
  /// POST /api/v1/sync/push
  Future<PushResponse> push(List<Map<String, Object?>> events);

  /// GET /api/v1/sync/pull?since=&limit=
  /// [snapshotImleci] verilirse sunucudan SAYFALI snapshot istenir (2026-09-12): tek parça
  /// snapshot 9.047 müşterili bir bayide 15,3 MB tutuyor ve 25 sn'lik zaman aşımına sığmıyor.
  /// null = yetenek bildirilmez, sunucu eski (tek parça) davranışı verir.
  Future<PullResponse> pull({required int since, int limit, String? snapshotImleci});
}

class EventResult {
  EventResult({
    required this.clientEventId,
    required this.status,
    this.entityId,
    this.serverSeq,
    this.reason,
    this.message,
    this.index,
    this.eksikTip,
    this.eksikKimlik,
  });

  /// `missing_parent` reddinde sunucuda olmayan bağlı kayıt (API 1.33.0+): tip ve kimlik. Bu red
  /// karantina değildir; motor kaydı sırada tutar ve denetimi tetikler (bkz. `SyncDenetim`).
  final String? eksikTip;
  final String? eksikKimlik;

  /// NULLABLE, bilerek: sunucunun red kodları arasında `missing_client_event_id` ve
  /// `invalid_client_event_id` var — yani sunucu bu alanı boş/bozuk yankılayabilir. `as String`
  /// yazmak o durumda TypeError atar ve TÜM senkron turunu düşürürdü. Boşsa eşleme [index] ile
  /// yapılır (bkz. SyncEngine).
  final String? clientEventId;

  /// applied|duplicate|stale|noop|rejected|locked — motor bunu BEYAZ LİSTEYLE yorumlar.
  ///
  /// OKUNAMAYAN DEĞER BOŞ DİZEYE düşer, `as String` DEĞİL (2026-08-05): boş dize beyaz listede
  /// yoktur → `_Karar.beklet` → satır `pending` kalır ve sonraki tur yeniden dener. `as String`
  /// yazmak, sunucu bu alanı bir gün boş/farklı tipte yollarsa TÜM push turunu TypeError ile
  /// düşürür ve partideki HİÇBİR satır işlenmezdi. Beyaz liste felsefesinin ("tanımadığın durumu
  /// bekletirsin") ayrıştırıcı tarafındaki karşılığıdır.
  final String status;
  final String? entityId;
  final int? serverSeq;

  /// Gönderdiğimiz olay dizisindeki KONUM (0'dan). Sonuçlar olaylarla birebir ve aynı sıradadır;
  /// [clientEventId] bozuk/eksik geldiğinde tek sağlam eşleme anahtarı budur. Eşleşmeyen satır
  /// sonsuza dek `pending` kalırdı.
  final int? index;

  /// Reddin MAKİNE KODU (`unknown_entity_type`, `subscription_locked`, …). Sunucu sözleşmesi:
  /// applied/stale/noop/duplicate → null; rejected/locked → dolu string.
  final String? reason;

  /// İnsan metni — KVKK-güvenli ve kullanıcıya gösterilebilir. Destek `outbox.last_error`da
  /// bunu okur; kod parantez içinde yanına yazılır.
  final String? message;

  /// YALNIZ dolu String kabul eder. Sunucu beklenmedik bir tip yollarsa (nesne/sayı) alan null
  /// sayılır — sebep bir KOLAYLIKTIR, senkron turunu düşürmeye yetkisi yoktur.
  static String? _metin(Object? v) => v is String && v.isNotEmpty ? v : null;

  factory EventResult.fromJson(Map<String, dynamic> j) => EventResult(
        clientEventId: _metin(j['client_event_id']),
        status: _metin(j['status']) ?? '',
        entityId: j['entity_id'] as String?,
        serverSeq: (j['server_seq'] as num?)?.toInt(),
        index: (j['index'] as num?)?.toInt(),
        reason: _metin(j['reason']),
        message: _metin(j['message']),
        eksikTip: j['missing'] is Map ? _metin((j['missing'] as Map)['type']) : null,
        eksikKimlik: j['missing'] is Map ? _metin((j['missing'] as Map)['id']) : null,
      );
}

/// İKİ YÖNLÜ DENETİMİN SUNUCU YÜZEYİ (API 1.33.0+). Sözleşme sunucuda `SenkronDenetimi`.
///
/// [SyncApi]'den AYRI arayüz, bilerek: push/pull'u taklit eden her test sahtesi bu üç ucu da
/// uydurmak zorunda kalmasın. Gerçek taşıma ([HttpSyncApi]) ikisini birden uygular; motor
/// denetimi yalnız taşıyıcı bu yeteneği taşıyorsa koşar.
abstract interface class DenetimApi {
  /// Tip → kova → (satır sayısı, özet). Olmayan kova "0 satır" demektir.
  Future<Map<String, Map<String, (int, String)>>> denetimOzeti();

  /// Bir kovanın (id, damga, silindi) listesi.
  Future<List<(String, int, bool)>> denetimKovasi(String tip, String kova);

  /// Satırların tam hâli (snapshot biçimi), en çok 500 kimlik.
  Future<List<Map<String, dynamic>>> denetimSatirlari(String tip, List<String> kimlikler);
}

/// Abonelik durumu yayını (FAZ 5a — DECISIONS: tek doğru kaynak sunucu). Push VE pull yanıtında gelir;
/// istemci sync_meta'ya önbellekler ve ileri-sadece saatle kilit/grace kararını verir.
class SubscriptionInfo {
  SubscriptionInfo({
    this.status,
    this.validUntil,
    this.lockedAt,
    this.serverTime,
    this.tenantCode,
    this.routeCredits,
    this.routeCreditsMonthly,
  });
  final String? status; // trial|active|locked|suspended
  final String? validUntil; // ISO8601
  final String? lockedAt; // ISO8601
  final String? serverTime; // ISO8601

  /// SUNUCU SAHİPLİ, istemcinin yazamayacağı alanlar (modules ile aynı kanal): tasarımdaki
  /// "Firma Kodu" (tenants.slug, değiştirilemez) ve "Oto Sırala · N hak" sayacı.
  final String? tenantCode;

  /// Kalan hak ve AYLIK KOTA — çekmecedeki ilerleme çubuğu bu ikisinin oranıdır.
  final int? routeCredits;
  final int? routeCreditsMonthly;

  factory SubscriptionInfo.fromJson(Map<String, dynamic> j) => SubscriptionInfo(
        status: j['status'] as String?,
        validUntil: j['valid_until'] as String?,
        lockedAt: j['locked_at'] as String?,
        serverTime: j['server_time'] as String?,
        tenantCode: j['tenant_code'] as String?,
        routeCredits: (j['route_credits'] as num?)?.toInt(),
        routeCreditsMonthly: (j['route_credits_monthly'] as num?)?.toInt(),
      );
}

/// Ekip listesi (FAZ 4b Dilim 4). NULLABLE: eski sunucu `team` göndermezse null → istemci yerel
/// önbelleği KORUR (silmez). Anahtar List DEĞİLSE null (savunmacı). Eleman: {id,name,role,status}.
///
/// Map OLMAYAN eleman ATLANIR, `as Map` DEĞİL (2026-08-05): tek bozuk eleman bu ayrıştırıcıda
/// TypeError atsaydı TÜM yanıt (push ya da pull) çözülemez, tur düşer ve senkron her yönde
/// kilitlenirdi. `[]` ile `null` ayrımı korunur — boş liste hâlâ "bu bayide kullanıcı yok"
/// demektir, yokluk ise "sunucu göndermedi".
List<Map<String, dynamic>>? _parseTeam(dynamic v) => v is List ? _mapListesi(v) : null;

/// Bir JSON dizisini Map listesine çevirir; List OLMAYAN girdi boş liste, Map OLMAYAN eleman
/// ATLANIR (2026-08-05).
///
/// NEDEN: `(e as Map)` yazan her ayrıştırıcıda tek bozuk eleman TypeError atar ve o hata ZARFI
/// çözülemez kılar — yani `results`/`changes`/`entities`/`team` içindeki bir satır yüzünden TÜM
/// tur düşer. Motor artık satır bazında izole ediyor ama izolasyon ancak zarf ÇÖZÜLEBİLİRSE
/// devreye girer; bu, o kapının ayrıştırıcı tarafındaki eşidir.
List<Map<String, dynamic>> _mapListesi(dynamic v) => v is List
    ? v.whereType<Map<dynamic, dynamic>>().map((e) => e.cast<String, dynamic>()).toList()
    : const [];

/// Sunucunun SÖZLEŞME SÜRÜMÜ (`api_version`, SemVer — `apps/api/config/app.php`).
///
/// NULLABLE ve savunmacı, bilerek: alan 2026-08-10'da eklendi ve sahadaki telefonlar günlerce
/// eski sunucu sürümüyle konuşabilir (offline-first; kanal ayrımından sonra `saha` yalnız
/// `main`'den beslenir). Yokluğu bir arıza DEĞİLDİR — "bu sunucu henüz söylemiyor" demektir ve
/// önceki değer korunur (bkz. SyncEngine).
///
/// TİP KONTROLÜ ZORUNLU: `as String` yazmak, sunucu bu alanı bir gün sayı/nesne olarak
/// yollarsa TÜM senkron turunu TypeError ile düşürürdü — bir GÖSTERİM alanının senkronu
/// durdurmaya yetkisi yoktur. Aynı disiplin `EventResult._metin`te yazılı.
String? _surum(Object? v) => v is String && v.isNotEmpty ? v : null;

/// Yanıttaki bayi kimliği (API 1.32.0+), KÜÇÜK HARFE indirilmiş: karşılaştırma ve dosya adı
/// tek biçimde olsun. Boş ya da metin olmayan değer null'dır; bilinmeyen bayi, yanlış bayiden iyidir.
String? _bayi(Object? v) => v is String && v.trim().isNotEmpty ? v.trim().toLowerCase() : null;

class PushResponse {
  PushResponse({
    required this.results,
    required this.currentSeq,
    this.serverTime,
    this.apiSurum,
    this.tenantId,
    this.syncEpoch,
    this.subscription,
    this.team,
  });
  final List<EventResult> results;
  final int currentSeq;
  final String? serverTime;

  /// Sunucunun sözleşme sürümü — bkz. [_surum].
  final String? apiSurum;

  /// Oturumdaki bayi — bkz. [_bayi]. Eski sunucu göndermez: null.
  final String? tenantId;

  /// Senkron dönemi (API 1.36.0+). Değişirse telefon tam denetim yapar. Eski sunucu: null.
  final String? syncEpoch;
  final SubscriptionInfo? subscription;
  final List<Map<String, dynamic>>? team;

  factory PushResponse.fromJson(Map<String, dynamic> j) => PushResponse(
        results: _mapListesi(j['results']).map(EventResult.fromJson).toList(),
        currentSeq: (j['current_seq'] as num?)?.toInt() ?? 0,
        serverTime: j['server_time'] as String?,
        apiSurum: _surum(j['api_version']),
        tenantId: _bayi(j['tenant_id']),
        syncEpoch: _surum(j['sync_epoch']),
        subscription: j['subscription'] is Map
            ? SubscriptionInfo.fromJson((j['subscription'] as Map).cast<String, dynamic>())
            : null,
        team: _parseTeam(j['team']),
      );
}

class PullResponse {
  PullResponse({
    required this.mode,
    required this.cursor,
    required this.hasMore,
    required this.currentSeq,
    this.serverTime,
    this.apiSurum,
    this.tenantId,
    this.syncEpoch,
    this.subscription,
    this.team,
    this.changes = const [],
    this.entities = const {},
    this.snapshotImleci,
    this.snapshotToplam,
  });
  final String mode; // snapshot|delta
  final int cursor;
  final bool hasMore;
  final int currentSeq;
  final String? serverTime;

  /// Sunucunun sözleşme sürümü — bkz. [_surum].
  final String? apiSurum;

  /// Oturumdaki bayi — bkz. [_bayi]. Eski sunucu göndermez: null.
  final String? tenantId;

  /// Senkron dönemi (API 1.36.0+). Değişirse telefon tam denetim yapar. Eski sunucu: null.
  final String? syncEpoch;
  final SubscriptionInfo? subscription;
  final List<Map<String, dynamic>>? team;
  final List<Map<String, dynamic>> changes; // delta
  final Map<String, List<Map<String, dynamic>>> entities; // snapshot

  /// Sayfalı snapshot`ın DEVAM imleci (`tip:son-id` biçimi). null = bu sayfa sonuncusuydu.
  /// Sunucu yalnız `sayfali=1` ile sorulduğunda doldurur (bkz. [SyncApi.pull]).
  final String? snapshotImleci;

  /// Snapshot'ın TOPLAM satır sayısı — yalnız İLK sayfada gelir (2026-09-26, ilerleme çubuğu).
  /// Eski sunucu göndermez: null = toplam bilinmiyor.
  final int? snapshotToplam;

  factory PullResponse.fromJson(Map<String, dynamic> j) {
    final rawEntities = (j['entities'] as Map<String, dynamic>?) ?? const {};
    return PullResponse(
      // `mode` BİLEREK zorunlu: snapshot mı delta mı olduğunu bilmeden yükü uygulamak veriyi
      // BOZAR (snapshot'ı delta sanmak tam durumu kısmi sayar). Burada fırlatmak doğrudur —
      // ama bu yüzden `mode` sözleşmede "asla kaldırılamaz" alandır (bkz. SyncPayload docblock'u).
      mode: j['mode'] as String,
      cursor: (j['cursor'] as num?)?.toInt() ?? 0,
      hasMore: (j['has_more'] as bool?) ?? false,
      currentSeq: (j['current_seq'] as num?)?.toInt() ?? 0,
      serverTime: j['server_time'] as String?,
      apiSurum: _surum(j['api_version']),
      tenantId: _bayi(j['tenant_id']),
      syncEpoch: _surum(j['sync_epoch']),
      subscription: j['subscription'] is Map
          ? SubscriptionInfo.fromJson((j['subscription'] as Map).cast<String, dynamic>())
          : null,
      team: _parseTeam(j['team']),
      changes: _mapListesi(j['changes']),
      entities: rawEntities.map((k, v) => MapEntry(k, _mapListesi(v))),
      snapshotImleci: j['snapshot_cursor'] as String?,
      snapshotToplam: (j['snapshot_total'] as num?)?.toInt(),
    );
  }
}

/// HTTP taşıması. baseUrl ör. https://api.sipario.com.tr/api/v1 ; token sağlayıcı Sanctum bearer'ı.
///
/// ZAMAN AŞIMI ZORUNLUDUR (2026-07-27 saha arızası). `package:http`in varsayılanı SONSUZ bekler.
/// Mobilde yarı-açık TCP olağandır: wifi→mobil veri geçişi, otel/AVM captive portal'ı, operatör
/// NAT'ının bağlantıyı sessizce düşürmesi. Bu hâllerde soket ne kapanır ne veri gelir; istek
/// dakikalarca (pratikte sonsuza dek) asılı kalır. Asılı istek yalnız o turu değil, `SyncService`
/// meşgul bayrağını da kilitliyordu → senkron bir daha hiç ilerlemiyordu.
class HttpSyncApi implements SyncApi, DenetimApi {
  HttpSyncApi({
    required this.baseUrl,
    required this.tokenProvider,
    http.Client? client,
    this.zamanAsimi = const Duration(seconds: 25),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Future<String?> Function() tokenProvider;
  final http.Client _client;

  /// Tek isteğin üst sınırı. 25 sn: zayıf şebekede büyük snapshot sayfası inebilsin ama bayi
  /// "takıldı" hissetmeden önce tur bitsin (zamanlayıcı periyodu 2 dk, üst üste binmez).
  final Duration zamanAsimi;

  Future<Map<String, String>> _headers() async {
    final token = await tokenProvider();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<PushResponse> push(List<Map<String, Object?>> events) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/sync/push'),
          headers: await _headers(),
          body: jsonEncode({'events': events}),
        )
        .timeout(zamanAsimi);
    if (res.statusCode != 200) {
      throw SyncApiException('push', res.statusCode, res.body);
    }
    return PushResponse.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<PullResponse> pull({
    required int since,
    int limit = 500,
    String? snapshotImleci,
  }) async {
    // `sayfali=1` bir YETENEK BİLDİRİMİDİR; göndermeyen istemci tek parça snapshot alır.
    // İmleç ilk sayfada BOŞTUR — bu yüzden bayrak imlecin varlığından AYRIDIR (sunucu tarafında
    // boş metin `null`a çevrildiği için bildirim aksi hâlde sessizce kaybolurdu).
    final sayfaParam = snapshotImleci == null
        ? ''
        : '&sayfali=1&snapshot_cursor=${Uri.encodeQueryComponent(snapshotImleci)}';
    final res = await _client
        .get(
          Uri.parse('$baseUrl/sync/pull?since=$since&limit=$limit$sayfaParam'),
          headers: await _headers(),
        )
        .timeout(zamanAsimi);
    if (res.statusCode != 200) {
      throw SyncApiException('pull', res.statusCode, res.body);
    }
    return PullResponse.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<Map<String, Map<String, (int, String)>>> denetimOzeti() async {
    final govde = await _denetimIstegi('denetim', () async => _client.get(
          Uri.parse('$baseUrl/sync/denetim'),
          headers: await _headers(),
        ));
    // Sunucu her tip için `[kova, sayı, özet]` LİSTESİ yollar (sözlük değil; gerekçe sunucuda).
    final tipler = govde['tipler'];
    return {
      if (tipler is Map)
        for (final MapEntry(:key, :value) in tipler.entries)
          '$key': {
            if (value is List)
              for (final ucu in value)
                if (ucu is List && ucu.length == 3) '${ucu[0]}': ((ucu[1] as num).toInt(), '${ucu[2]}'),
          },
    };
  }

  @override
  Future<List<(String, int, bool)>> denetimKovasi(String tip, String kova) async {
    final q = 'tip=${Uri.encodeQueryComponent(tip)}&kova=${Uri.encodeQueryComponent(kova)}';
    final govde = await _denetimIstegi('denetim_kova', () async => _client.get(
          Uri.parse('$baseUrl/sync/denetim/kova?$q'),
          headers: await _headers(),
        ));
    return [
      for (final s in (govde['satirlar'] as List? ?? const []))
        if (s is List && s.length == 3) ('${s[0]}', (s[1] as num).toInt(), s[2] == true),
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> denetimSatirlari(String tip, List<String> kimlikler) async {
    final govde = await _denetimIstegi('denetim_satirlar', () async => _client.post(
          Uri.parse('$baseUrl/sync/denetim/satirlar'),
          headers: await _headers(),
          body: jsonEncode({'tip': tip, 'ids': kimlikler}),
        ));
    return _mapListesi(govde['satirlar']);
  }

  Future<Map<String, dynamic>> _denetimIstegi(String op, Future<http.Response> Function() istek) async {
    final res = await istek().timeout(zamanAsimi);
    if (res.statusCode != 200) throw SyncApiException(op, res.statusCode, res.body);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}

/// HTTP durumunun ÜÇ CİNSİ — hem bant metni hem karantina kararı buradan okunur. Tek yerde
/// tanımlıdır ki ikisi ayrışmasın: "bandın ağ dediğine motorun kalıcı red demesi" tam olarak
/// 2026-08-05'te teşhis edilen arızanın kılığıdır.
class SyncApiException implements Exception {
  SyncApiException(this.op, this.statusCode, this.body);
  final String op;
  final int statusCode;
  final String body;

  /// Sunucu bize ULAŞTI ve "seni tanımıyorum" dedi (401/403). Beklemek çözmez, yeniden giriş
  /// gerekir. Karantinaya ALINMAZ: kayıt bozuk değil, oturum bozuk.
  bool get oturumHatasi => statusCode == 401 || statusCode == 403;

  /// Yanıt gövdesindeki MAKİNE KODU (`code`) — sunucu 401'de neden reddettiğini bununla söyler
  /// (`oturum_baska_cihazda`, 2026-08-22 "tek hesap tek cihaz"). Yoksa null.
  ///
  /// Gövde ÇÖZÜLEMEZSE sessizce null döner ve bu bilinçli: burası zaten bir hata yolu, üstüne
  /// ikinci bir istisna atmak asıl hatayı (HTTP durumunu) gizlerdi. Bir sunucu HTML hata sayfası
  /// döndürebilir (proxy/504) ve o gövde JSON değildir.
  String? get kod {
    try {
      final govde = jsonDecode(body);
      return govde is Map<String, dynamic> && govde['code'] is String
          ? govde['code'] as String
          : null;
    } on Object {
      return null;
    }
  }

  /// GEÇİCİ: sunucu ayakta ama şu an veremiyor — 5xx (arıza), 408 (istek zaman aşımı),
  /// 425 (çok erken), 429 (çok fazla istek). Tekrar denemek DOĞRU davranıştır; bu yüzden
  /// karantinaya ALINMAZ ve motor bu hatayı yukarı fırlatır (tur düşer, sonraki tur dener).
  bool get gecici =>
      statusCode >= 500 ||
      statusCode == 408 ||
      statusCode == 425 ||
      statusCode == 429 ||
      _uygulamaDisi404;

  /// JSON OLMAYAN 404: yanıtı uygulama değil, önündeki vekil verdi (2026-11-06).
  ///
  /// API `Accept: application/json` isteğine her 404'ü JSON döner. Düz metin `404 page not found`
  /// ise dağıtım sırasında kap yönlendirmeden çıktığında vekilin cevabıdır: uygulama bu kaydı hiç
  /// görmemiştir. Kalıcı red sayıldığında, kesintinin içinde üç tur dönen masum kayıt karantinaya
  /// düşüyordu ve bayi her güncellemeden sonra "Bazı kayıtlar gönderilemedi" görüyordu.
  bool get _uygulamaDisi404 {
    if (statusCode != 404 || body.trim().isEmpty) return false;
    try {
      jsonDecode(body);
      return false;
    } on FormatException {
      return true;
    }
  }

  /// KALICI RED: sunucuya ulaşıldı ve isteğimiz "böyle olmaz" diye geri çevrildi
  /// (400/404/409/413/422…). Aynı partiyi sonsuza dek yollamak kuyruğu kilitler — karantina
  /// yolu YALNIZ bu cinste açılır.
  bool get kaliciRed => statusCode >= 400 && statusCode < 500 && !oturumHatasi && !gecici;

  @override
  String toString() => 'SyncApiException($op: HTTP $statusCode)';
}
