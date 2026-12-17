// DİLİM 10 ORTAMI — çağrı ekranı zengin bölümleri, ilk indirme, uygulama içi bildirim kartı ve
// bildirim kutusu testlerinin fikstürü.
//
// Bellek içi bayi: müşteri (telefonlu), ürün, teslim edilmiş ve açık sipariş, kurye, tahsilat,
// bugünkü çağrılar. Ekranlar tek bir tema sarmalayıcısıyla kurulur; geri çağrımlar burada sayılır.

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/bildirim/bildirim_sozlesmesi.dart';
import 'package:sipario/bildirim/uygulama_ici_kart.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/bildirim_kutusu.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/screens/cagri/cagri_ayrinti.dart';
import 'package:sipario/screens/cagri/cagri_cozumleyici.dart';
import 'package:sipario/screens/cagri/cagri_karti.dart';
import 'package:sipario/screens/cagri/cagri_model.dart';
import 'package:sipario/screens/giris/ilk_indirme_ekrani.dart';
import 'package:sipario/screens/shell/uygulama_ici_kart_katmani.dart';
import 'package:sipario/sync/indirme_ilerlemesi.dart';
import 'package:sipario/theme/app_theme.dart';

import 'ekran_yardimcilari.dart' show kuryeEkle;

class Dilim10Ortami {
  Dilim10Ortami() : db = AppDatabase(NativeDatabase.memory());

  final AppDatabase db;

  /// Arayan müşterinin numarası.
  static const String numara = '+905321112233';

  /// Oturumdaki kullanıcı ("Sizde" ayrımı için).
  static const String benimId = 'ben';

  int bittiSayisi = 0;
  int tekrarSayisi = 0;
  int kuryeAraSayisi = 0;
  int muafSayisi = 0;
  int siparisGorSayisi = 0;

  final IndirmeIlerlemesi ilerleme = IndirmeIlerlemesi();
  final UygulamaIciKart kartDenetleyici = UygulamaIciKart();

  OrderRepository get _siparis => OrderRepository(db);

  Future<void> kapat() => db.close();

  Future<String> musteri({String ad = 'Ayşe Kaya', String telefon = numara}) =>
      CustomerRepository(db).create(
        name: ad,
        phones: [PhoneInput(phoneE164: telefon, isPrimary: true)],
      );

  Future<String> urun(String ad, int kurus, {bool aktif = true}) =>
      ProductRepository(db).create(name: ad, unitPriceKurus: kurus, isActive: aktif);

  /// Müşteriye özel birim tutarlar (ürün kimliği → kuruş).
  Future<void> ozelFiyat(String musteriId, Map<String, int> fiyatlar) =>
      (db.update(db.customers)..where((t) => t.id.equals(musteriId)))
          .write(CustomersCompanion(productPricesJson: Value(jsonEncode(fiyatlar))));

  /// Müşterinin favori ürün listesini ham JSON olarak yazar (müşteri kartının sırasıyla).
  Future<void> favoriler(String musteriId, List<String> urunIdleri) =>
      (db.update(db.customers)..where((t) => t.id.equals(musteriId)))
          .write(CustomersCompanion(favoriteProductIds: Value(jsonEncode(urunIdleri))));

  Future<void> karaListe(String musteriId) =>
      CustomerRepository(db).karaListe(musteriId, ekle: true);

  /// Sipariş yazar; [teslim] ise nakit teslim edilir, [kurye] verilirse atanır.
  Future<String> siparis(
    String musteriId,
    List<(String? id, String ad, int kurus, int adet)> kalemler, {
    bool teslim = false,
    String? kurye,
  }) async {
    final oid = await _siparis.create(customerId: musteriId, lines: [
      for (final k in kalemler)
        LineInput(productId: k.$1, productName: k.$2, unitPriceKurus: k.$3, qty: k.$4),
    ]);
    if (kurye != null) await _siparis.assign(oid, kurye);
    if (teslim) await _siparis.deliver(oid, paymentType: 'nakit');
    return oid;
  }

  Future<void> kurye(String id, String ad, {String? telefon}) =>
      kuryeEkle(db, id: id, ad: ad, telefon: telefon);

  Future<void> tahsilat(String musteriId, int kurus) =>
      LedgerRepository(db).tahsilat(musteriId, kurus, 'nakit');

  /// Bugün [dkOnce] dakika önce bu numaradan gelen ya da giden çağrı.
  Future<void> cagri(String id, {String yon = 'incoming', int dkOnce = 5, String no = numara}) {
    final an = DateTime.now().toUtc().subtract(Duration(minutes: dkOnce)).toIso8601String();
    return db.into(db.callLogs).insert(CallLogsCompanion.insert(
          id: id,
          phoneE164: no,
          phoneLast10: sonOnHane(no),
          direction: yon,
          occurredAt: an,
          updatedOccurredAt: an,
        ));
  }

  Future<CagriKisi> kisi({String no = numara}) => cagriKisiCoz(db, no);

  Future<CagriAyrinti> ayrinti({
    String no = numara,
    bool siparisAcabilir = true,
  }) async {
    final k = await kisi(no: no);
    return cagriAyrintiCoz(
      db,
      numara: no,
      musteriId: k.musteriId,
      benimId: benimId,
      siparisAcabilir: siparisAcabilir,
    );
  }

  Future<void> snapshotBitti() => (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
      .write(const SyncMetaCompanion(snapshotDone: Value(true)));

  Future<void> kutuyaYaz(String kimlik, String baslik, {required DateTime an}) =>
      BildirimKutusu(db).yaz(
        BildirimTaslagi(
          kategori: BildirimKategori.siparisAtandi,
          baslik: baslik,
          govde: 'Gövde',
          kimlik: kimlik,
          yol: 'siparisler',
        ),
        occurredAtIso: an.toUtc().toIso8601String(),
      );

  // ── Ekranlar ──────────────────────────────────────────────────────────────────────────────

  Future<void> koy(WidgetTester tester, Widget ekran) async {
    // Test yazı tipi gerçeğinden ~1.8 kat geniş: genişlik cihaz değil, prova ölçüsüdür.
    tester.view.physicalSize = const Size(640, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: SipTheme.acik(), home: ekran));
    await tester.pump();
  }

  /// Çağrı kartı; eylemler sayılır. [muaf] ise "Kişisel numara" bağlantısı verilir.
  /// Kart ekranın ortasında durur (prototip CallScreen, 2026-12-17).
  Widget kart(CagriKisi k, CagriAyrinti a, {bool muaf = false}) => Scaffold(
        body: CagriKartiKatmani(child: CagriKarti(
          kisi: k,
          ayrinti: a,
          onTekrar: () => tekrarSayisi++,
          onKuryeAra: () => kuryeAraSayisi++,
          onSiparisGor: () => siparisGorSayisi++,
          onMuaf: muaf ? () => muafSayisi++ : null,
        )),
      );

  Widget ilkIndirme() =>
      IlkIndirmeEkrani(db: db, ilerleme: ilerleme, onBitti: () => bittiSayisi++);

  Widget kartKatmani() => Scaffold(
        body: Stack(children: [
          const SizedBox.expand(),
          UygulamaIciKartKatmani(db: db, denetleyici: kartDenetleyici),
        ]),
      );
}
