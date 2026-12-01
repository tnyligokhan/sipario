// DENETİM TURU — telefon ile sunucu birbirinin eksiğini tamamlar (2026-12-01, API 1.33.0).
//
// Senkron yalnız DEĞİŞİKLİK taşır; bir tarafta eksik kalan durumu (yedek kaybı, atlanan satır,
// başka cihazın sırası) hiç fark etmez. 13.11'de 9.000 müşteri sunucudan gitti, telefonlarda
// duruyordu; bant dört gün "gönderilemiyor" dedi ve kimse ne olduğunu bilmedi. Denetim bu
// soruyu sorar ve cevabını KENDİSİ uygular:
//
//   • Sunucuda olup telefonda olmayan (ya da sunucuda daha yeni) satır İNER.
//   • Telefonda olup sunucuda olmayan (ya da telefonda daha yeni) satır yeniden KUYRUĞA yazılır
//     ve olağan push ile gider. Kuyruğun BAŞINA yazılır: bağlı kaydı bekleyen olay arkasından geçer.
//   • Hiçbir yol SİLMEZ. Gönderilmemiş yerel düzenlemesi olan satıra dokunulmaz (o push kazanacak).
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

  /// Sunucuda olmadığı için yeniden kuyruğa yazılan yerel satır.
  final int gonderilecek;

  /// İndi ama ayrıştırılamadı (sürüm çarpıklığı; bkz. `SyncEngine._guvenliUygula`).
  final int atlanan;

  bool get birSeyYapti => indirilen > 0 || gonderilecek > 0;
}

/// Yerel bir satırın denetimdeki izi ve gerekirse sunucuya gidecek zarfı.
class _YerelSatir {
  _YerelSatir(this.id, this.damgaMetni, this.silindi, this.deviceId, this.payload)
      : damga = denetimDamgasi(damgaMetni);

  final String id;
  final String damgaMetni;
  final int damga;
  final bool silindi;
  final String? deviceId;
  final Map<String, Object?> payload;
}

/// DAMGA: `updated_occurred_at`ın epoch milisaniyesi, aşağı yuvarlanmış. Sunucu aynı sayıyı
/// `floor(extract(epoch) * 1000)` ile üretir. Çözülemeyen metin 0'dır: özet tutmaz, sunucudaki
/// satır iner ve metni düzeltir.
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

/// Ebeveyn önce: bağlı kayıtlar (telefon, adres, arama) ebeveynleri kuyruğa girdikten sonra gelsin.
const List<String> kDenetimTipleri = [
  'customer',
  'product',
  'customer_phone',
  'customer_address',
  'exempt_number',
  'call_log',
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
    final an = simdi ?? DateTime.now();
    final son = _sonDenetim;
    final zamani = son == null ||
        an.difference(son) >= kDenetimAraligi ||
        (eksikBaglanti && an.difference(son) >= kDenetimEnKisaAralik);
    if (!zamani) return null;
    _sonDenetim = an;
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
    final gidecek = <(String, _YerelSatir)>[];
    var indirilen = 0;
    var atlanan = 0;

    for (final tip in kDenetimTipleri) {
      final yerelKovalar = <String, List<_YerelSatir>>{};
      for (final s in await _yerelSatirlar(tip)) {
        yerelKovalar.putIfAbsent(denetimKovaAdi(s.id), () => []).add(s);
      }
      final sunucuKovalari = sunucu[tip] ?? const <String, (int, String)>{};

      final indir = <String>[];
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
          final s = sunucuda[y.id.toLowerCase()];
          if ((s == null || y.damga > s.$1) && !bekleyen.contains('$tip:${y.id}')) {
            gidecek.add((tip, y));
          }
        }
      }

      for (var i = 0; i < indir.length; i += 500) {
        final parca = indir.sublist(i, i + 500 > indir.length ? indir.length : i + 500);
        final satirlar = await denetim.denetimSatirlari(tip, parca);
        await db.transaction(() async {
          for (final m in satirlar) {
            final ok = await _guvenliUygula(() => _applyEntity(tip, m,
                checkConflict: true, changeOccurredAt: _sN(m['updated_occurred_at'])));
            ok ? indirilen++ : atlanan++;
          }
        });
      }
    }

    await _kuyrugunBasinaYaz(gidecek);
    return DenetimSonucu(indirilen: indirilen, gonderilecek: gidecek.length, atlanan: atlanan);
  }

  /// Gönderilmemiş (bekleyen ya da karantinadaki) olayı olan varlıklar: `tip:id`. Bunlara denetim
  /// dokunmaz; yerel düzenleme kendi olayıyla gidecek.
  Future<Set<String>> _gonderilmemisVarliklar() async {
    final satirlar = await (db.select(db.outbox)
          ..where((t) => t.status.isIn(['pending', 'rejected']) & t.entityId.isNotNull()))
        .get();
    return {for (final r in satirlar) '${r.entityType}:${r.entityId}'};
  }

  /// Yerelden giden satırlar kuyruğun BAŞINA yazılır (en küçük kimliğin altına): bağlı kaydını
  /// bekleyen olay onların ARKASINDAN gider ve aynı partide geçer. Bayi damgası `enqueueOutbox`
  /// ile aynı kaynaktan (dosyanın bayisi) gelir.
  Future<void> _kuyrugunBasinaYaz(List<(String, _YerelSatir)> gidecek) async {
    if (gidecek.isEmpty) return;
    await db.transaction(() async {
      final bayi = (await db.syncState()).tenantId;
      final enKucuk = await (db.selectOnly(db.outbox)..addColumns([db.outbox.id.min()]))
          .map((r) => r.read(db.outbox.id.min()))
          .getSingle();
      var sira = (enKucuk ?? 1) - gidecek.length - 1;
      final simdi = DateTime.now().toUtc().toIso8601String();
      for (final (tip, s) in gidecek) {
        await db.into(db.outbox).insert(OutboxCompanion.insert(
              id: Value(sira++),
              clientEventId: newId(),
              entityType: tip,
              op: s.silindi ? 'delete' : 'upsert',
              entityId: Value(s.id),
              payload: jsonEncode(s.payload),
              // Olay zamanı satırın kendi damgasıdır: sunucu LWW'yi buna göre verir ve yazdığı
              // `updated_occurred_at` yerel metinle aynı olur, sonraki denetim tutar.
              occurredAt: s.damgaMetni,
              deviceId: Value(s.deviceId),
              createdAt: simdi,
              tenantId: Value(bayi),
            ));
      }
    });
  }

  /// Bir tipin yerel satırları, sunucunun beklediği zarfla (`ChangeApplier` alan listesi).
  Future<List<_YerelSatir>> _yerelSatirlar(String tip) async => switch (tip) {
        'customer' => [
            for (final c in await db.select(db.customers).get())
              _YerelSatir(c.id, c.updatedOccurredAt, c.deletedAt != null, c.updatedDeviceId, {
                'id': c.id,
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
              _YerelSatir(p.id, p.updatedOccurredAt, p.deletedAt != null, p.updatedDeviceId, {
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
              _YerelSatir(ph.id, ph.updatedOccurredAt, ph.deletedAt != null, ph.updatedDeviceId, {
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
              _YerelSatir(a.id, a.updatedOccurredAt, a.deletedAt != null, a.updatedDeviceId, {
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
              _YerelSatir(e.id, e.updatedOccurredAt, e.deletedAt != null, e.updatedDeviceId, {
                'id': e.id,
                'phone_e164': e.phoneE164,
                'phone_last10': e.phoneLast10,
                'label': e.label,
              }),
          ],
        'call_log' => [
            for (final l in await db.select(db.callLogs).get())
              _YerelSatir(l.id, l.updatedOccurredAt, l.deletedAt != null, l.updatedDeviceId, {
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
        _ => const [],
      };
}

/// Yerelde JSON METİN saklanan alanı sunucuya nesne olarak verir; okunamıyorsa null (tercih yok).
Object? _jsonCoz(String? metin) {
  if (metin == null || metin.isEmpty) return null;
  try {
    return jsonDecode(metin);
  } on FormatException {
    return null;
  }
}
