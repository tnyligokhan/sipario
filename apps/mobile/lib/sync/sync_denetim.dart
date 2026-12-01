// DENETİM TURU — telefon ile sunucu birbirinin eksiğini tamamlar (2026-12-01, API 1.33.0+).
//
// Senkron yalnız DEĞİŞİKLİK taşır; bir tarafta eksik kalan durumu (yedek kaybı, atlanan satır,
// başka cihazın sırası) hiç fark etmez. 13.11'de 9.000 müşteri sunucudan gitti, telefonlarda
// duruyordu; bant dört gün "gönderilemiyor" dedi ve kimse ne olduğunu bilmedi. Denetim bu
// soruyu sorar ve cevabını KENDİSİ uygular:
//
//   • Sunucuda olup telefonda olmayan (ya da sunucuda daha yeni) satır İNER.
//   • Telefonda olup sunucuda olmayan (ya da telefonda daha yeni) satır yeniden KUYRUĞA girer ve
//     olağan push ile gider. Bağlı kaydını bekleyen olay aynı partide arkasından geçer.
//   • Hiçbir yol SİLMEZ. Gönderilmemiş yerel düzenlemesi olan satıra dokunulmaz (o push kazanacak).
//
// İKİ TÜR TİP. LWW tiplerinde (müşteri, ürün, telefon, adres, muaf, arama) satır olduğu gibi
// yeniden gönderilir. Olay tiplerinde UYDURMA OLAY ÜRETİLMEZ: sipariş olayı ve defter kaydı
// telefonda özgün `client_event_id`leriyle durur ve AYNI kimlikle yeniden oynatılır. Sipariş ve
// satırı yalnız iner; sunucuya yolları olayların oynatılmasıdır (sipariş durumu, toplamı ve
// ataması olaylardan türer, ayrı bir "sipariş yaz" yolu iki gerçek doğururdu).
//
// Sözleşme (kova, damga, özet) sunucuda `SenkronDenetimi` başlığında; iki taraf aynı özeti bit bit
// üretmek ZORUNDA, yoksa her denetim "her şey farklı" der.
//
// NEDEN `part`: indirilen satır olağan pull ile AYNI yoldan yazılmalı (`_applyEntity` ve çakışma
// kuralı). İkinci bir yazım yolu, iki yolun bir gün ayrışması demekti.

part of 'sync_engine.dart';

/// Bir denetim turunun özeti.
class DenetimSonucu {
  const DenetimSonucu({this.indirilen = 0, this.gonderilecek = 0, this.atlanan = 0});

  /// Sunucudan inip uygulanan satır.
  final int indirilen;

  /// Sunucuda olmadığı için yeniden sıraya giren yerel kayıt (yeni yazılan ya da yeniden açılan).
  final int gonderilecek;

  /// İndi ama ayrıştırılamadı (sürüm çarpıklığı; bkz. `SyncEngine._guvenliUygula`).
  final int atlanan;

  bool get birSeyYapti => indirilen > 0 || gonderilecek > 0;
}

/// Yerel bir satırın sunucuya nasıl gideceği. [clientEventId] doluysa özgün olaydır ve AYNI
/// kimlikle oynatılır (sunucu `processed_events` ile tekrarı yutar); boşsa yeni kimlik verilir.
class _Gonderim {
  const _Gonderim({
    required this.entityType,
    required this.op,
    required this.entityId,
    required this.payload,
    required this.occurredAt,
    this.deviceId,
    this.clientEventId,
  });

  final String entityType;
  final String op;
  final String entityId;
  final Map<String, Object?> payload;
  final String occurredAt;
  final String? deviceId;
  final String? clientEventId;
}

/// Yerel bir satırın denetimdeki izi. [gonderim] null ise satır yalnız İNER (sipariş, satırı).
class _YerelSatir {
  _YerelSatir(this.id, {this.damga = 0, this.silindi = false, this.gonderim});

  /// Karşılaştırma anahtarı (sipariş olayında `client_event_id`).
  final String id;
  final int damga;
  final bool silindi;
  final _Gonderim? gonderim;
}

/// DAMGA: `updated_occurred_at`ın epoch milisaniyesi, aşağı yuvarlanmış. Sunucu aynı sayıyı
/// `floor(extract(epoch) * 1000)` ile üretir. Çözülemeyen metin 0'dır: özet tutmaz, sunucudaki
/// satır iner ve metni düzeltir. Olay tiplerinde damga her iki tarafta da 0'dır.
int denetimDamgasi(String metin) {
  final an = DateTime.tryParse(metin);
  return an == null ? 0 : an.microsecondsSinceEpoch ~/ 1000;
}

/// Kova: kimliğin SON hex karakteri. İlk karakter olamaz: UUIDv7 kimlikler hep `01…` ile başlar.
String denetimKovaAdi(String id) => id.isEmpty ? '' : id.substring(id.length - 1).toLowerCase();

/// Kovanın özeti: `md5("id:damga:silindi" kimlik sırasıyla, virgülle)` ve satır sayısı.
(int, String) denetimKovaOzeti(Iterable<({String id, int damga, bool silindi})> satirlar) {
  final sirali = satirlar.toList()..sort((a, b) => a.id.toLowerCase().compareTo(b.id.toLowerCase()));
  final metin = sirali.map((s) => '${s.id.toLowerCase()}:${s.damga}:${s.silindi ? 1 : 0}').join(',');
  return (sirali.length, md5.convert(utf8.encode(metin)).toString());
}

/// SIRA ÖNEMLİ — ebeveyn önce. Yeniden gönderilen kayıtlar bu sırayla kuyruğa girer: müşteri ve
/// ürün, sipariş olayları (sipariş müşteriye ve ürüne bağlı), sonra siparişe bağlanabilen arama
/// kaydı ve defter, en son kasa devri ve kapanış (kapanış devre bağlı). Sipariş ve satırı yalnız
/// iner; olaylardan önce gelmeleri, inen olayın siparişi yerelde bulmasını sağlar.
const List<String> kDenetimTipleri = [
  'customer',
  'product',
  'customer_phone',
  'customer_address',
  'exempt_number',
  'order',
  'order_line',
  'order_event',
  'call_log',
  'ledger_entry',
  'cash_handover',
  'day_closing',
];

/// Olağan denetim aralığı. Eksik bağlantı görüldüyse [kDenetimEnKisaAralik] yeter.
const Duration kDenetimAraligi = Duration(hours: 6);

/// Aynı nedenle üst üste denetim açılmasın: zamanlayıcı turu 2 dakikadır.
const Duration kDenetimEnKisaAralik = Duration(minutes: 2);

extension SyncDenetim on SyncEngine {
  /// Zamanı geldiyse denetler. Kurallar: motorun ilk turunda (açılış/giriş) bir kez; bir olay
  /// bağlı kaydı eksik diye beklediyse en kısa aralıkla; aksi hâlde [kDenetimAraligi] dolunca.
  ///
  /// HATA TURU DÜŞÜRMEZ, null döner: push ve pull başarılıyken denetimdeki bir ağ hatası bayiye
  /// "sorun var" dedirtmemeli. Damga yine yazılır, yani bozuk ya da eski bir sunucu her turda
  /// yeniden sorulmaz; sonraki fırsat kurala göre gelir.
  Future<DenetimSonucu?> gerekirseDenetle({required bool eksikBaglanti, DateTime? simdi}) async {
    // İlk indirme bitmeden denetim yok: yarım veriyle karşılaştırma binlerce satırı "eksik" sayar
    // ve indirmenin zaten getireceği satırları ikinci bir yoldan çeker. Damga YAZILMAZ, indirme
    // bitince ilk fırsatta koşar.
    if (!(await db.syncState()).snapshotDone) return null;
    final an = simdi ?? DateTime.now();
    final son = _sonDenetim;
    // Sunucu geri yüklendiyse (dönem değişti ya da sayaç geriledi) aralık beklenmez.
    final zamani = son == null ||
        _denetimZorunlu ||
        an.difference(son) >= kDenetimAraligi ||
        (eksikBaglanti && an.difference(son) >= kDenetimEnKisaAralik);
    if (!zamani) return null;
    _sonDenetim = an;
    _denetimZorunlu = false;
    try {
      return await denetle();
    } on BayiUyusmazligi {
      rethrow; // dosya başka bayinin: tur durmalı, bu yutulamaz
    } catch (_) {
      return null;
    }
  }

  /// İki yönlü denetim. Taşıyıcı denetimi bilmiyorsa (eski sunucu/test sahtesi) hiçbir şey yapmaz.
  Future<DenetimSonucu> denetle() async {
    final api = this.api;
    if (api is! DenetimApi) return const DenetimSonucu();
    final denetim = api as DenetimApi;

    final sunucu = await denetim.denetimOzeti();
    final bekleyen = await _gonderilmemisVarliklar();
    final gidecek = <_Gonderim>[];
    final olayiInenSiparisler = <String>{};
    var indirilen = 0;
    var atlanan = 0;

    for (final tip in kDenetimTipleri) {
      final yerelKovalar = <String, List<_YerelSatir>>{};
      for (final s in await _yerelSatirlar(tip)) {
        yerelKovalar.putIfAbsent(denetimKovaAdi(s.id), () => []).add(s);
      }
      final sunucuKovalari = sunucu[tip] ?? const <String, (int, String)>{};

      final indir = <String>[];
      final tipGidecek = <_Gonderim>[];
      for (final kova in {...yerelKovalar.keys, ...sunucuKovalari.keys}) {
        final yerel = yerelKovalar[kova] ?? const <_YerelSatir>[];
        final yerelOzet =
            denetimKovaOzeti(yerel.map((s) => (id: s.id, damga: s.damga, silindi: s.silindi)));
        if (yerelOzet == sunucuKovalari[kova]) continue;

        final sunucuda = {
          for (final (id, damga, silindi) in await denetim.denetimKovasi(tip, kova))
            id.toLowerCase(): (damga, silindi),
        };
        final yerelde = {for (final s in yerel) s.id.toLowerCase(): s};

        for (final MapEntry(key: id, value: (damga, silindi)) in sunucuda.entries) {
          final y = yerelde[id];
          // Eşit damgada silinme farkı varsa sunucu kazanır: silinme sunucuda kesinleşmiştir.
          if (y == null || damga > y.damga || (damga == y.damga && silindi != y.silindi)) {
            indir.add(id);
          }
        }
        for (final y in yerel) {
          final g = y.gonderim;
          if (g == null) continue; // yalnız inen tip
          final s = sunucuda[y.id.toLowerCase()];
          final eksikYaDaEski = s == null || y.damga > s.$1;
          // Özgün olay kendi kimliğiyle denetlenir (aşağıda); yeni kimlikli gönderimde ise
          // bekleyen bir düzenlemesi olan varlık atlanır, o düzenleme kendisi gidecek.
          if (eksikYaDaEski && (g.clientEventId != null || !bekleyen.contains('${g.entityType}:${g.entityId}'))) {
            tipGidecek.add(g);
          }
        }
      }

      // Olaylar oluşma sırasıyla oynatılır: "oluşturuldu" kendi satırlarını ve olaylarını taşır.
      if (tip == 'order_event') tipGidecek.sort(_olaySirasi);
      gidecek.addAll(tipGidecek);

      for (var i = 0; i < indir.length; i += 500) {
        final parca = indir.sublist(i, i + 500 > indir.length ? indir.length : i + 500);
        final satirlar = await denetim.denetimSatirlari(tip, parca);
        await db.transaction(() async {
          for (final m in satirlar) {
            final ok = await _guvenliUygula(() => _applyEntity(tip, m,
                checkConflict: true, changeOccurredAt: _sN(m['updated_occurred_at'])));
            ok ? indirilen++ : atlanan++;
            if (ok && tip == 'order_event') olayiInenSiparisler.add(_s(m['order_id']));
          }
        });
      }
    }

    // Olayı inen siparişin durumu, toplamı ve ataması olaylardan türer: yerel satır eski kalmasın
    // diye sunucudaki güncel hâli iner (sunucu aynı olaylardan türetmiştir).
    if (olayiInenSiparisler.isNotEmpty) {
      final siparisler = olayiInenSiparisler.toList();
      for (var i = 0; i < siparisler.length; i += 500) {
        final parca = siparisler.sublist(i, i + 500 > siparisler.length ? siparisler.length : i + 500);
        final satirlar = await denetim.denetimSatirlari('order', parca);
        await db.transaction(() async {
          for (final m in satirlar) {
            await _guvenliUygula(() => _applyEntity('order', m, checkConflict: true));
          }
        });
      }
    }

    final sirada = await _siraya(gidecek);
    return DenetimSonucu(indirilen: indirilen, gonderilecek: sirada, atlanan: atlanan);
  }

  /// Gönderilmemiş (bekleyen ya da karantinadaki) olayı olan varlıklar: `tip:id`. Yeni kimlikle
  /// gönderilecek bir satır bunlardan biriyse dokunulmaz; yerel düzenleme kendi olayıyla gidecek.
  Future<Set<String>> _gonderilmemisVarliklar() async {
    final satirlar = await (db.select(db.outbox)
          ..where((t) => t.status.isIn(['pending', 'rejected']) & t.entityId.isNotNull()))
        .get();
    return {for (final r in satirlar) '${r.entityType}:${r.entityId}'};
  }

  /// Gidecek kayıtları sıraya koyar; kaç kaydın sıraya girdiğini döner.
  ///
  /// HEPSİ kuyruğun BAŞINA, [gidecek] sırasıyla (ebeveyn önce, olaylar oluşma sırasıyla) yerleşir:
  /// bağlı kaydını bekleyen olay onların ARKASINDAN gider ve aynı partide geçer.
  ///
  ///  • Özgün olay kuyrukta zaten duruyorsa: onaylanmış ya da karantinadaysa YENİDEN AÇILIR ve
  ///    başa TAŞINIR (kimliği yeni konumuna güncellenir); bekliyorsa dokunulmaz. Kuyruk
  ///    `client_event_id`de tekildir; ikinci satır yazılamaz, yazılmamalı da. Yerinde bırakmak
  ///    sıralamayı bozardı (test yakaladı): başa yazılan "teslim", yerinde açılan "oluşturuldu"dan
  ///    ÖNCE giderdi. Yük de yenilenir: satır bozuk bir yükle reddedilmiş olabilir.
  ///  • Kuyrukta yoksa ya da yeni kimlikliyse yeni satır yazılır. Bayi damgası `enqueueOutbox` ile
  ///    aynı kaynaktan (dosyanın bayisi) gelir.
  Future<int> _siraya(List<_Gonderim> gidecek) async {
    if (gidecek.isEmpty) return 0;
    return db.transaction(() async {
      final bayi = (await db.syncState()).tenantId;
      final yerlesecek = <(_Gonderim, OutboxData?)>[];
      for (final g in gidecek) {
        final cid = g.clientEventId;
        final var_ = cid == null
            ? null
            : await (db.select(db.outbox)..where((t) => t.clientEventId.equals(cid))).getSingleOrNull();
        if (var_ != null && var_.status == 'pending') continue; // kendisi gidecek
        yerlesecek.add((g, var_));
      }
      if (yerlesecek.isEmpty) return 0;

      final enKucuk = await (db.selectOnly(db.outbox)..addColumns([db.outbox.id.min()]))
          .map((r) => r.read(db.outbox.id.min()))
          .getSingle();
      var sira = (enKucuk ?? 1) - yerlesecek.length - 1;
      final simdi = DateTime.now().toUtc().toIso8601String();
      for (final (g, var_) in yerlesecek) {
        if (var_ != null) {
          await (db.update(db.outbox)..where((t) => t.id.equals(var_.id))).write(OutboxCompanion(
            id: Value(sira++),
            status: const Value('pending'),
            attempts: const Value(0),
            payload: Value(jsonEncode(g.payload)),
          ));
          continue;
        }
        await db.into(db.outbox).insert(OutboxCompanion.insert(
              id: Value(sira++),
              clientEventId: g.clientEventId ?? newId(),
              entityType: g.entityType,
              op: g.op,
              entityId: Value(g.entityId),
              payload: jsonEncode(g.payload),
              // Olay zamanı kaydın kendi zamanıdır: sunucu LWW'yi buna göre verir ve yazdığı
              // damga yerel metinle aynı olur, sonraki denetim tutar.
              occurredAt: g.occurredAt,
              deviceId: Value(g.deviceId),
              createdAt: simdi,
              tenantId: Value(bayi),
            ));
      }
      return yerlesecek.length;
    });
  }

  /// Bir tipin yerel satırları ve sunucuya gidecekleri zarf (telefonun kendi yazım yollarıyla AYNI
  /// biçim: `ChangeApplier`, `ledger_ops.dart`, kasa devri ve kapanış depoları).
  Future<List<_YerelSatir>> _yerelSatirlar(String tip) async => switch (tip) {
        'customer' => [
            for (final c in await db.select(db.customers).get())
              _lww('customer', c.id, c.updatedOccurredAt, c.deletedAt, c.updatedDeviceId, {
                'id': c.id,
                // Sunucu kaybettiği müşteriyi yeniden kurarken eski numarasını geri verir, ama
                // yalnız o numarayı bu kayda kendisi vermişse (SiraKodu::bossaKoru). Var olan
                // satırda yok sayılır.
                'code': c.code,
                'name': c.name,
                'note': c.note,
                'blacklisted_at': c.blacklistedAt,
                'favorite_product_ids': _jsonCoz(c.favoriteProductIds),
                'product_options': _jsonCoz(c.productOptionsJson),
                'product_prices': _jsonCoz(c.productPricesJson),
              }),
          ],
        'product' => [
            for (final p in await db.select(db.products).get())
              _lww('product', p.id, p.updatedOccurredAt, p.deletedAt, p.updatedDeviceId, {
                'id': p.id,
                'name': p.name,
                'unit_price_kurus': p.unitPriceKurus,
                'unit': p.unit,
                'barcode': p.barcode,
                'image_url': p.imageUrl,
                'is_active': p.isActive,
                'options': _jsonCoz(p.optionsJson),
              }),
          ],
        'customer_phone' => [
            for (final ph in await db.select(db.customerPhones).get())
              _lww('customer_phone', ph.id, ph.updatedOccurredAt, ph.deletedAt, ph.updatedDeviceId, {
                'id': ph.id,
                'customer_id': ph.customerId,
                'phone_e164': ph.phoneE164,
                'phone_last10': ph.phoneLast10,
                'label': ph.label,
                'is_primary': ph.isPrimary,
              }),
          ],
        'customer_address' => [
            for (final a in await db.select(db.customerAddresses).get())
              _lww('customer_address', a.id, a.updatedOccurredAt, a.deletedAt, a.updatedDeviceId, {
                'id': a.id,
                'customer_id': a.customerId,
                'label': a.label,
                'address_text': a.addressText,
                'region': a.region,
                'lat': a.lat,
                'lng': a.lng,
                'is_primary': a.isPrimary,
              }),
          ],
        'exempt_number' => [
            for (final e in await db.select(db.exemptNumbers).get())
              _lww('exempt_number', e.id, e.updatedOccurredAt, e.deletedAt, e.updatedDeviceId, {
                'id': e.id,
                'phone_e164': e.phoneE164,
                'phone_last10': e.phoneLast10,
                'label': e.label,
              }),
          ],
        'call_log' => [
            for (final l in await db.select(db.callLogs).get())
              _lww('call_log', l.id, l.updatedOccurredAt, l.deletedAt, l.updatedDeviceId, {
                'id': l.id,
                'customer_id': l.customerId,
                'phone_e164': l.phoneE164,
                'phone_last10': l.phoneLast10,
                'direction': l.direction,
                'outcome': l.outcome,
                'related_order_id': l.relatedOrderId,
                'user_id': l.userId,
                'occurred_at': l.occurredAt,
              }),
          ],
        // Yalnız iner: sunucuya yolları sipariş olaylarının oynatılmasıdır.
        'order' => [
            for (final o in await db.select(db.orders).get())
              _YerelSatir(o.id, silindi: o.deletedAt != null),
          ],
        'order_line' => [
            for (final l in await db.select(db.orderLines).get())
              _YerelSatir(l.id, silindi: l.deletedAt != null),
          ],
        // Anahtar `client_event_id`: yerel olay satırının id'si sunucununkiyle aynı DEĞİLDİR.
        'order_event' => await _siparisOlaylari(),
        'ledger_entry' => [
            for (final l in await db.select(db.ledgerEntries).get())
              _YerelSatir(l.id,
                  gonderim: _Gonderim(
                    entityType: 'ledger',
                    op: 'entry',
                    entityId: l.id,
                    payload: {
                      'id': l.id,
                      'customer_id': l.customerId,
                      'entry_type': l.entryType,
                      'amount_kurus': l.amountKurus,
                      'payment_type': l.paymentType,
                      'collected_by_user_id': l.collectedByUserId,
                      'related_order_id': l.relatedOrderId,
                      'reverses_entry_id': l.reversesEntryId,
                      'note': l.note,
                    },
                    occurredAt: l.occurredAt,
                    deviceId: l.deviceId,
                    clientEventId: l.clientEventId,
                  )),
          ],
        'cash_handover' => [
            for (final h in await db.select(db.cashHandovers).get())
              _YerelSatir(h.id,
                  gonderim: _Gonderim(
                    entityType: 'cash_handover',
                    op: 'handover',
                    entityId: h.id,
                    payload: {
                      'id': h.id,
                      'from_user_id': h.fromUserId,
                      'to_user_id': h.toUserId,
                      'counted_cash_kurus': h.countedCashKurus,
                      'expected_cash_kurus': h.expectedCashKurus,
                      'diff_kurus': h.diffKurus,
                      if (h.reversesHandoverId == null) 'period_start': h.periodStart,
                      if (h.reversesHandoverId != null) 'reverses_handover_id': h.reversesHandoverId,
                      'note': h.note,
                    },
                    occurredAt: h.occurredAt,
                    deviceId: h.deviceId,
                  )),
          ],
        'day_closing' => [
            for (final d in await db.select(db.dayClosings).get())
              _YerelSatir(d.id,
                  gonderim: _Gonderim(
                    entityType: 'day_closing',
                    op: 'closing',
                    entityId: d.id,
                    // Geri alma kaydı dar zarfla gider (`day_closing_geri_alma.dart` ile aynı).
                    payload: d.reversesClosingId != null
                        ? {
                            'id': d.id,
                            'scope': d.scope,
                            'user_id': d.userId,
                            'reverses_closing_id': d.reversesClosingId,
                            'note': d.note,
                          }
                        : {
                            'id': d.id,
                            'scope': d.scope,
                            'user_id': d.userId,
                            'period_start': d.periodStart,
                            'delivery_count': d.deliveryCount,
                            'total_collected_kurus': d.totalCollectedKurus,
                            'cash_nakit_kurus': d.cashNakitKurus,
                            'cash_kart_kurus': d.cashKartKurus,
                            'cash_havale_kurus': d.cashHavaleKurus,
                            'open_credit_kurus': d.openCreditKurus,
                            'expected_cash_kurus': d.expectedCashKurus,
                            'counted_cash_kurus': d.countedCashKurus,
                            'diff_kurus': d.diffKurus,
                            'cash_handover_id': d.cashHandoverId,
                            'note': d.note,
                          },
                    occurredAt: d.occurredAt,
                    deviceId: d.deviceId,
                  )),
          ],
        _ => const [],
      };

  /// Sipariş olayları, özgün yükleriyle.
  ///
  /// YÜKÜ EKSİK "OLUŞTURULDU" (2026-12-01, test sunucusunda ölçüldü): demo verisini yazan tohumlama
  /// olayı yalnız `{"order_id": …}` ile yazmıştı ve yeniden oynatılınca sunucu "payload.order
  /// gerekli" diye reddetti. Sipariş satırı ve kalemleri telefonda durduğu için yük oradan
  /// tamamlanır. Silinmiş kalem de girer: sonraki `line_removed` olayı onu yine siler. Yükü tam
  /// olan olaya dokunulmaz, özgün yük gider.
  Future<List<_YerelSatir>> _siparisOlaylari() async {
    final siparisler = {for (final o in await db.select(db.orders).get()) o.id: o};
    final kalemler = <String, List<OrderLine>>{};
    for (final l in await db.select(db.orderLines).get()) {
      kalemler.putIfAbsent(l.orderId, () => []).add(l);
    }
    Map<String, Object?> yuk(OrderEvent e) {
      final p = _sozluk(e.payload);
      final o = siparisler[e.orderId];
      if (o == null) return p;
      // Atama olayı atanan kişiyi taşımıyorsa (tohumlanmış veri) sipariş satırındaki atamadan.
      if (e.eventType == 'assigned' && p['assigned_user_id'] == null && o.assignedUserId != null) {
        return {...p, 'assigned_user_id': o.assignedUserId};
      }
      if (e.eventType != 'created') return p;
      // Siparişin numarası her "oluşturuldu"ya eklenir: sunucu siparişi yeniden kurarsa eski
      // numarayı geri verir (yalnız kendisi vermişse, bkz. SiraKodu::bossaKoru).
      if (p['order'] case final Map<String, Object?> siparis) {
        return {
          ...p,
          'order': {...siparis, 'code': o.code},
        };
      }
      return {
        ...p,
        'order': {
          'id': o.id,
          'customer_id': o.customerId,
          'payment_type': o.paymentType,
          'note': o.note,
          'code': o.code,
        },
        'lines': [
          for (final l in kalemler[o.id] ?? const <OrderLine>[])
            {
              'id': l.id,
              'product_id': l.productId,
              'product_name': l.productName,
              'unit_price_kurus': l.unitPriceKurus,
              'note': l.note,
              'is_custom': l.isCustom,
              'qty': l.qty,
              'discount_kurus': l.discountKurus,
              'options': _jsonCoz(l.optionsJson),
            },
        ],
      };
    }

    return [
      for (final e in await db.select(db.orderEvents).get())
        _YerelSatir(e.clientEventId,
            gonderim: _Gonderim(
              entityType: 'order',
              op: e.eventType,
              entityId: e.orderId,
              payload: yuk(e),
              occurredAt: e.occurredAt,
              deviceId: e.deviceId,
              clientEventId: e.clientEventId,
            )),
    ];
  }
}

/// Olay oynatma sırası: oluşma anı, eşitlikte "oluşturuldu" önce. Tohumlanmış ve çok hızlı yazılmış
/// olaylar aynı anı taşıyabilir; "oluşturuldu" sonra giderse ötekiler bir tur bağlı kayıt bekler.
int _olaySirasi(_Gonderim a, _Gonderim b) {
  final an = a.occurredAt.compareTo(b.occurredAt);
  if (an != 0) return an;
  return (a.op == 'created' ? 0 : 1).compareTo(b.op == 'created' ? 0 : 1);
}

/// LWW satırı: damga `updated_occurred_at`tan, gönderim yeni kimlikli upsert/delete.
_YerelSatir _lww(String tip, String id, String damgaMetni, String? silindi, String? deviceId,
        Map<String, Object?> payload) =>
    _YerelSatir(id,
        damga: denetimDamgasi(damgaMetni),
        silindi: silindi != null,
        gonderim: _Gonderim(
          entityType: tip,
          op: silindi != null ? 'delete' : 'upsert',
          entityId: id,
          payload: payload,
          occurredAt: damgaMetni,
          deviceId: deviceId,
        ));

/// Yerelde JSON METİN saklanan alanı sunucuya nesne olarak verir; okunamıyorsa null (tercih yok).
Object? _jsonCoz(String? metin) {
  if (metin == null || metin.isEmpty) return null;
  try {
    return jsonDecode(metin);
  } on FormatException {
    return null;
  }
}

/// Olay yükü (JSON metin) sözlüğe; okunamıyorsa boş sözlük.
Map<String, Object?> _sozluk(String? metin) {
  final c = _jsonCoz(metin);
  return c is Map ? c.cast<String, Object?>() : <String, Object?>{};
}
