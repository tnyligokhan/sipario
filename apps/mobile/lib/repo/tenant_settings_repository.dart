import 'dart:convert';

import 'package:drift/drift.dart';

import '../data/app_database.dart';
import '../data/gider_kategorileri.dart';
import '../data/ids.dart';
import '../data/mesaj_sablonlari.dart';
import '../data/outbox.dart';
import '../data/urun_kategorileri.dart';
import 'team.dart' show KuryeIzinleri, kuryeIzinleriOku;

/// İşletme profili (tasarım: "İşletme Profili"). Cihazda TEK SATIR (id=1); sunucuda anahtar
/// tenant_id'dir ve payload'a id KONMAZ — iki cihazın çevrimdışı yazımı aynı satırda LWW ile
/// birleşir, çakışıp reddedilemez.
///
/// Firma kodu (`tenantCode`) ve rota hakkı (`routeCredits`) BURADAN YAZILAMAZ: sunucu sahiplidir,
/// senkron yanıtının subscription bloğuyla iner ve sync_meta'da önbelleklenir — `readOnly*` ile okunur.
class TenantSettingsRepository {
  TenantSettingsRepository(this.db);
  final AppDatabase db;

  Stream<TenantSetting?> watch() =>
      (db.select(db.tenantSettings)..where((t) => t.id.equals(1))).watchSingleOrNull();

  Future<TenantSetting?> get() =>
      (db.select(db.tenantSettings)..where((t) => t.id.equals(1))).getSingleOrNull();

  /// Sunucu sahipli, salt-okunur alanlar: (firma kodu, kalan rota hakkı).
  Future<({String? tenantCode, int routeCredits})> readOnlyServerFields() async {
    final meta = await db.syncState();
    return (tenantCode: meta.tenantCode, routeCredits: meta.routeCredits);
  }

  /// Profili kaydet — KISMİ GÜNCELLEME. Yalnız VERİLEN alanlar değişir, verilmeyen her alan
  /// cihazdaki mevcut değerinden taşınır.
  ///
  /// ══ NEDEN `Value<>` SENTİNELİ, NEDEN DÜZ `String?` DEĞİL (2026-08-13) ═══════════════════
  /// Bu yazım bir LWW UPSERT'tir: sunucu satırı gelen payload'la DEĞİŞTİRİR. İmza düz `String?`
  /// olduğu sürece "alan verilmedi" ile "alan boşaltılsın" AYNI ŞEYE (null) benziyordu, yani
  /// her çağıran TÜM alanları göndermek zorundaydı. Bedeli koda yazılmıştı: `kuryeIzinleriKaydet`
  /// ve `siparisKoduTercihiKaydet` metotlarının her biri 14 alanı ELLE taşıyan birer kopyaydı
  /// ve doc'ta "aynı disiplin ileride eklenecek her form dışı ayar için de geçerlidir" yazıyordu
  /// — yani her yeni ayar ekranı ÜÇÜNCÜ, DÖRDÜNCÜ kopyayı doğuracaktı. Bir alanı listeye
  /// eklemeyi unutmanın cezası sessizdi: bayi sipariş kodunu değiştirince IBAN'ı silinirdi.
  ///
  /// `Value.absent()` bu iki hâli AYIRIR: `Value(null)` "boşalt" demektir ve çalışır,
  /// `Value.absent()` "dokunma" demektir. Böylece ayarların ekranlara bölünmesi güvenli hâle
  /// gelir — her ekran YALNIZ kendi alanlarını gönderir ve diğerlerini bilmesi GEREKMEZ.
  Future<void> save({
    Value<String?> businessName = const Value.absent(),
    Value<String?> ownerName = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> whatsapp = const Value.absent(),
    Value<String?> addressText = const Value.absent(),
    Value<String?> taxOffice = const Value.absent(),
    Value<String?> taxNumber = const Value.absent(),
    Value<String?> opensAt = const Value.absent(),
    Value<String?> closesAt = const Value.absent(),
    Value<String?> receiptNote = const Value.absent(),
    Value<String?> iban = const Value.absent(),
    Value<String?> ibanOwnerName = const Value.absent(),
    Value<String?> reminderTemplate = const Value.absent(),
    Value<String> orderCodeDisplay = const Value.absent(),
    Value<bool> preparedProducts = const Value.absent(),
    Value<bool> soloBusiness = const Value.absent(),
    Value<String?> workingDays = const Value.absent(),
    Value<double?> shopLat = const Value.absent(),
    Value<double?> shopLng = const Value.absent(),
    Value<String?> expenseCategoriesJson = const Value.absent(),
    Value<String?> messageTemplatesJson = const Value.absent(),
    Value<String?> productCategoriesJson = const Value.absent(),
    KuryeIzinleri? kuryeIzin,
  }) async {
    final meta = await db.syncState();
    final at = correctedNowIso(meta.serverTimeOffsetMs);
    final device = meta.deviceId;

    final mevcut = await get();

    /// Verilmeyen alan MEVCUT değerinden taşınır; `Value(null)` ise gerçekten boşaltılır.
    String? al(Value<String?> v, String? simdiki) => v.present ? v.value : simdiki;

    final ad = al(businessName, mevcut?.businessName);
    final sahip = al(ownerName, mevcut?.ownerName);
    final tel = al(phone, mevcut?.phone);
    final wa = al(whatsapp, mevcut?.whatsapp);
    final adres = al(addressText, mevcut?.addressText);
    final vDaire = al(taxOffice, mevcut?.taxOffice);
    final vNo = al(taxNumber, mevcut?.taxNumber);
    final acilis = al(opensAt, mevcut?.opensAt);
    final kapanis = al(closesAt, mevcut?.closesAt);
    final fisNotu = al(receiptNote, mevcut?.receiptNote);
    final ibanNo = al(iban, mevcut?.iban);
    final ibanAd = al(ibanOwnerName, mevcut?.ibanOwnerName);
    final sablon = al(reminderTemplate, mevcut?.reminderTemplate);
    // Yalnız kendi ekranı bilir; başka bir ayar yazımı listeyi varsayılana çekmemeli.
    final giderKategorileri = al(expenseCategoriesJson, mevcut?.expenseCategoriesJson);
    final mesajlar = al(messageTemplatesJson, mevcut?.messageTemplatesJson);
    final urunKategorileri = al(productCategoriesJson, mevcut?.productCategoriesJson);
    final kodTercihi = orderCodeDisplay.present
        ? orderCodeDisplay.value
        : (mevcut?.orderCodeDisplay ?? 'musteri');
    // HAZIRLANAN ÜRÜN YETENEĞİ (2026-08-18) de aynı kuralla taşınır: bu anahtarı yalnız kendi
    // ayar satırı bilir; başka bir ekranın kaydı onu sessizce VARSAYILANA (kapalı) çekerse
    // dönercinin malzeme listeleri bir gün ortadan kaybolmuş gibi görünürdü.
    final hazirlanan = preparedProducts.present
        ? preparedProducts.value
        : (mevcut?.preparedProducts ?? false);
    // TEK KİŞİLİK + ÇALIŞMA GÜNLERİ (dilim 8) aynı kuralla taşınır.
    final tekKisilik = soloBusiness.present
        ? soloBusiness.value
        : (mevcut?.soloBusiness ?? false);
    final gunler = al(workingDays, mevcut?.workingDays);
    // DÜKKÂN KONUMU (2026-12-16) aynı kuralla taşınır; ikisi birlikte yazılır.
    final dLat = shopLat.present ? shopLat.value : mevcut?.shopLat;
    final dLng = shopLng.present ? shopLng.value : mevcut?.shopLng;
    // Kurye yetkileri de aynı kuralla taşınır (2026-08-04): yetki ekranı dışındaki hiçbir
    // çağıran bu 13 anahtarı bilmez; eksik gönderilirse sunucu onları VARSAYILANA çeker ve
    // bayi adresini düzeltince kapattığı iskonto yetkisi sessizce geri açılırdı.
    final izin = kuryeIzin ?? kuryeIzinleriOku(mevcut);

    final payload = <String, Object?>{
      'business_name': ad,
      'owner_name': sahip,
      'phone': tel,
      'whatsapp': wa,
      'address_text': adres,
      'tax_office': vDaire,
      'tax_number': vNo,
      'opens_at': acilis,
      'closes_at': kapanis,
      'receipt_note': fisNotu,
      'iban': ibanNo,
      'iban_owner_name': ibanAd,
      'reminder_template': sablon,
      'courier_can_customers': izin.musteri,
      'courier_can_orders': izin.siparis,
      'courier_can_collect': izin.tahsilat,
      'courier_can_discount': izin.iskonto,
      'courier_can_day_end': izin.gunSonu,
      'courier_can_see_all_orders': izin.tumSiparisler,
      'courier_can_view_history': izin.gecmisTeslimatlar,
      'courier_can_expense': izin.sahaGideri,
      'courier_phone_mask': izin.telefonMaskeleme,
      'courier_can_customer_ledger': izin.musteriGecmisDefteri,
      'courier_can_debt_reminder': izin.borcHatirlatma,
      'courier_can_toggle_stock': izin.stokPasifleme,
      'courier_can_call_log': izin.cagriGunlugu,
      'courier_can_see_all_customers': izin.tumMusteriler,
      'order_code_display': kodTercihi,
      'prepared_products': hazirlanan,
      'solo_business': tekKisilik,
      'working_days': gunler,
      'shop_lat': dLat,
      'shop_lng': dLng,
      'expense_categories': giderKategorileri == null ? null : jsonDecode(giderKategorileri),
      'message_templates': mesajlar == null ? null : jsonDecode(mesajlar),
      'product_categories': urunKategorileri == null ? null : jsonDecode(urunKategorileri),
    };

    await db.transaction(() async {
      await db.into(db.tenantSettings).insertOnConflictUpdate(TenantSettingsCompanion(
            id: const Value(1),
            businessName: Value(ad),
            ownerName: Value(sahip),
            phone: Value(tel),
            whatsapp: Value(wa),
            addressText: Value(adres),
            taxOffice: Value(vDaire),
            taxNumber: Value(vNo),
            opensAt: Value(acilis),
            closesAt: Value(kapanis),
            receiptNote: Value(fisNotu),
            iban: Value(ibanNo),
            ibanOwnerName: Value(ibanAd),
            reminderTemplate: Value(sablon),
            courierCanCustomers: Value(izin.musteri),
            courierCanOrders: Value(izin.siparis),
            courierCanCollect: Value(izin.tahsilat),
            courierCanDiscount: Value(izin.iskonto),
            courierCanDayEnd: Value(izin.gunSonu),
            courierCanSeeAllOrders: Value(izin.tumSiparisler),
            courierCanViewHistory: Value(izin.gecmisTeslimatlar),
            courierCanExpense: Value(izin.sahaGideri),
            courierPhoneMask: Value(izin.telefonMaskeleme),
            courierCanCustomerLedger: Value(izin.musteriGecmisDefteri),
            courierCanDebtReminder: Value(izin.borcHatirlatma),
            courierCanToggleStock: Value(izin.stokPasifleme),
            courierCanCallLog: Value(izin.cagriGunlugu),
            courierCanSeeAllCustomers: Value(izin.tumMusteriler),
            orderCodeDisplay: Value(kodTercihi),
            preparedProducts: Value(hazirlanan),
            soloBusiness: Value(tekKisilik),
            workingDays: Value(gunler),
            shopLat: Value(dLat),
            shopLng: Value(dLng),
            expenseCategoriesJson: Value(giderKategorileri),
            messageTemplatesJson: Value(mesajlar),
            productCategoriesJson: Value(urunKategorileri),
            updatedOccurredAt: Value(at),
            updatedDeviceId: Value(device),
          ));
      await enqueueOutbox(db,
          entityType: 'tenant_settings',
          op: 'upsert',
          // entityId sabit 'settings': outbox çakışma kontrolü (_newerPending) bu varlık için
          // kararlı bir anahtar bekler; sunucudaki gerçek anahtar (tenant_id) istemcide bilinmez.
          entityId: 'settings',
          occurredAt: at,
          deviceId: device,
          payload: payload);
    });
  }

  /// Yalnız KURYE YETKİLERİNİ değiştirir; profilin geri kalanına DOKUNMAZ.
  ///
  /// ESKİDEN 14 ALANI ELLE TAŞIYAN BİR KOPYAYDI (kardeşi [siparisKoduTercihiKaydet] ile birlikte
  /// İKİ kopya). `save` kısmi güncellemeye geçince (2026-08-13) ikisi de tek satıra indi ve asıl
  /// kazanç satır sayısı DEĞİL: yeni bir ayar ekranı artık üçüncü bir kopya doğurmuyor, yani
  /// "listeye bir alan eklemeyi unutunca bayinin IBAN'ını silme" hatası yapısal olarak kalktı.
  Future<void> kuryeIzinleriKaydet(KuryeIzinleri izin) => save(kuryeIzin: izin);

  /// Yalnız sipariş kodu tercihini değiştirir; profilin geri kalanına DOKUNMAZ.
  Future<void> siparisKoduTercihiKaydet(String tercih) =>
      save(orderCodeDisplay: Value(tercih));

  /// Yalnız gider kategorilerini değiştirir; profilin geri kalanına DOKUNMAZ (2026-11-05).
  Future<void> giderKategorileriKaydet(GiderKategorileri k) =>
      save(expenseCategoriesJson: Value(k.yaz()));

  /// Bayinin gider kategorileri (tek atış).
  Future<GiderKategorileri> giderKategorileri() async =>
      GiderKategorileri.coz((await get())?.expenseCategoriesJson);

  /// Liste ekranı akışla okur: başka cihazın eklediği kategori senkronla düşünce görünsün.
  Stream<GiderKategorileri> watchGiderKategorileri() =>
      (db.select(db.tenantSettings)..where((t) => t.id.equals(1)))
          .watchSingleOrNull()
          .map((s) => GiderKategorileri.coz(s?.expenseCategoriesJson));

  /// Yalnız ürün kategorilerini değiştirir; profilin geri kalanına DOKUNMAZ (2026-12-17).
  Future<void> urunKategorileriKaydet(UrunKategorileri k) =>
      save(productCategoriesJson: Value(k.yaz()));

  /// Ürün ekranları akışla okur: başka cihazın eklediği kategori senkronla düşünce görünsün.
  Stream<UrunKategorileri> watchUrunKategorileri() =>
      (db.select(db.tenantSettings)..where((t) => t.id.equals(1)))
          .watchSingleOrNull()
          .map((s) => UrunKategorileri.coz(s?.productCategoriesJson));

  /// Bilgilendirme mesajlarını değiştirir; profilin geri kalanına DOKUNMAZ (2026-11-06).
  ///
  /// Dönüşüm EN GÜNCEL kayıt üzerinde koşar, ekranın elindeki kopya üzerinde değil: düzenleme
  /// sayfası açıkken senkronla inen bir mesaj, kaydetme anında ezilmemeli.
  Future<void> mesajSablonlariGuncelle(
    MesajSablonlari Function(MesajSablonlari mevcut) donusum,
  ) async {
    final mevcut = MesajSablonlari.coz((await get())?.messageTemplatesJson);
    await save(messageTemplatesJson: Value(donusum(mevcut).yaz()));
  }

  /// Yalnız "hazırlanan ürün" yeteneğini değiştirir (2026-08-18).
  Future<void> hazirlananUrunKaydet(bool acik) => save(preparedProducts: Value(acik));

  /// Yalnız "tek kişilik işletme" anahtarını değiştirir (dilim 8, 2026-12-15).
  Future<void> tekKisilikKaydet(bool acik) => save(soloBusiness: Value(acik));

  /// Açık günleri yazar: Pazartesiden yedi hane, 1 açık 0 kapalı.
  Future<void> calismaGunleriKaydet(List<bool> gunler) {
    if (gunler.length != 7) throw ArgumentError.value(gunler, 'gunler', 'yedi gün olmalı');
    return save(workingDays: Value(gunler.map((a) => a ? '1' : '0').join()));
  }

  /// Dükkân konumunu yazar; ikisi birlikte. null ikilisi konumu siler.
  Future<void> dukkanKonumuKaydet(({double lat, double lng})? konum) =>
      save(shopLat: Value(konum?.lat), shopLng: Value(konum?.lng));
}

/// Dükkân konumu (ikisi birlikte doluysa); sipariş haritası ve işletme ekranı okur.
Stream<({double lat, double lng})?> watchDukkanKonumu(AppDatabase db) => db
    .select(db.tenantSettings)
    .watchSingleOrNull()
    .map((s) => dukkanKonumuCoz(s))
    .distinct();

/// Satırdan dükkân konumu; biri eksikse yok sayılır (yarım konum yanlış yere işaret koyardı).
({double lat, double lng})? dukkanKonumuCoz(TenantSetting? s) {
  final lat = s?.shopLat, lng = s?.shopLng;
  return lat == null || lng == null ? null : (lat: lat, lng: lng);
}

/// Kayıtlı gün dizisini yedi elemanlı listeye çevirir; biçimsiz ya da yoksa her gün açık.
List<bool> calismaGunleriCoz(String? kayit) =>
    kayit != null && RegExp(r'^[01]{7}$').hasMatch(kayit)
        ? [for (final c in kayit.split('')) c == '1']
        : List.filled(7, true);

/// "Tek kişilik işletme" açık mı: kabuk kurye adımlarını buna göre gizler. Kayıt yoksa kapalı.
Stream<bool> watchTekKisilik(AppDatabase db) => db
    .select(db.tenantSettings)
    .watchSingleOrNull()
    .map((s) => s?.soloBusiness ?? false)
    .distinct();

/// "Bu işletmede hazırlanan ürün var mı?" — ekranların okuduğu AKIŞ.
///
/// Akış, tek atış DEĞİL: ayar başka bir cihazdan değiştirilebilir ve senkronla iner. Tek atış
/// okuyan bir ürün formu, patron ayarı telefonundan açtıktan sonra kuryenin ekranında hâlâ
/// kapalı görünürdü (`watchSiparisKoduTercihi` ile aynı gerekçe).
///
/// Kayıt hiç yoksa `false`: yetenek varsayılan olarak KAPALIDIR (gerekçe şemada).
Stream<bool> watchHazirlananUrun(AppDatabase db) => db
    .select(db.tenantSettings)
    .watchSingleOrNull()
    .map((s) => s?.preparedProducts ?? false);
