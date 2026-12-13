// KASA — MEVCUT HÂLİN EKRAN GÖRÜNTÜLERİ (2026-12-12). Yeniden tasarım için uygulamanın bugünkü
// Kasa sayfasını, bütün durumları ve pencereleriyle telefon ölçüsünde (430 nokta) çizer.
// Çıktı: `goldens/kasa_mevcut/*.png`. Üretim: `flutter test test_golden/kasa_mevcut_test.dart
// --update-goldens`.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/cash_handover_repository.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/day_closing_repository.dart';
import 'package:sipario/repo/gider_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/kasa/day_end_screen.dart';
import 'package:sipario/screens/isletme/gun_kapsami.dart' show KasaKapsamCipleri;
import 'package:sipario/screens/kasa/kasa_karti.dart';
import 'package:sipario/screens/shell/alt_nav.dart';
import 'package:sipario/theme/components/atoms.dart';

import 'support/golden_sahnesi.dart';

/// Bir su bayisinin öğleden sonrası: üç kurye, teslimler, açık siparişler, ara tahsilat,
/// kategorili giderler, veresiye ve eski borç ödemesi.
class KasaVitrini {
  KasaVitrini(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;

  static const telefon = Size(430, 900);

  Future<void> tohumla({
    bool acikSiparis = true,
    bool gunKapali = false,
  }) => tester.runAsync(() async {
    for (final (id, ad, rol) in [
      ('p1', 'Hasan Yıldız', 'patron'),
      ('a1', 'Ayşe Demir', 'operator'),
      ('k1', 'Murat Şahin', 'kurye'),
      ('k2', 'Emre Kılıç', 'kurye'),
      ('k3', 'Serkan Aydın', 'kurye'),
    ]) {
      await db
          .into(db.users)
          .insert(
            UsersCompanion.insert(
              id: id,
              name: ad,
              role: rol,
              status: 'active',
            ),
          );
    }
    final musteri = CustomerRepository(db);
    final siparis = OrderRepository(db);
    Future<String> yeni(String ad, String urun, int fiyat, int adet) async =>
        siparis.create(
          customerId: await musteri.create(name: ad),
          lines: [
            LineInput(productName: urun, unitPriceKurus: fiyat, qty: adet),
          ],
        );
    Future<void> teslim(
      String ad,
      String urun,
      int fiyat,
      int adet,
      String odeme,
      String? kurye,
    ) async {
      final oid = await yeni(ad, urun, fiyat, adet);
      if (kurye != null) await siparis.assign(oid, kurye);
      await siparis.deliver(
        oid,
        paymentType: odeme,
        collectedByUserId: kurye ?? 'p1',
        tahsilKurus: odeme == 'veresiye' ? 0 : fiyat * adet,
      );
    }

    await teslim('Ahmet Kara', 'Damacana 19 L', 16000, 2, 'nakit', 'k1');
    await teslim('Zeynep Çelik', 'Damacana 19 L', 16000, 1, 'nakit', 'k1');
    await teslim('Bereket Fırını', 'Damacana 19 L', 16000, 4, 'kart', 'k1');
    await teslim('Mehmet Doğan', 'Tüp 12 kg', 135000, 1, 'nakit', 'k1');
    await teslim('Elif Aydın', 'Pet Su 0,5 L (12li)', 9000, 2, 'nakit', 'k2');
    await teslim('Kemal Öztürk', 'Damacana 19 L', 16000, 3, 'havale', 'k2');
    await teslim('Selin Kaya', 'Damacana 19 L', 16000, 2, 'nakit', null);
    await teslim(
      'Güneş Eczanesi',
      'Maden Suyu (24lü)',
      21000,
      1,
      'veresiye',
      null,
    );
    await teslim('Burak Erdoğan', 'Damacana 10 L', 11000, 2, 'kart', null);
    await siparis.cancel(await yeni('Hülya Tekin', 'Tüp 12 kg', 135000, 1));
    if (acikSiparis) {
      final a = await yeni('Osman Polat', 'Damacana 19 L', 16000, 2);
      await siparis.assign(a, 'k2');
      await yeni('Merve Aslan', 'Damacana 19 L', 16000, 1);
      await yeni('Atlas Oto Servis', 'Pet Su 1,5 L (6lı)', 10500, 3);
    }
    // Eski borç ödemesi (dünden kalan veresiye bugün kapandı).
    final eski = await musteri.create(name: 'Hasan Tekin');
    await LedgerRepository(db).borcEkle(eski, 48000, note: 'Önceki ay');
    await LedgerRepository(db).tahsilat(eski, 32000, 'nakit');
    await CashHandoverRepository(
      db,
    ).araTahsilat(fromUserId: 'k1', countedCashKurus: 40000);
    await GiderRepository(db).ekle(
      kurus: 65000,
      aciklama: 'Benzin',
      kategori: 'Yakıt',
      harcayanId: 'k1',
    );
    await GiderRepository(db).ekle(
      kurus: 42000,
      aciklama: 'Öğle yemeği',
      kategori: 'Yemek',
      harcayanId: 'p1',
    );
    await GiderRepository(db).ekle(
      kurus: 18000,
      aciklama: 'Lastik tamiri',
      kategori: 'Bakım',
      harcayanId: 'k2',
    );
    if (gunKapali) {
      await DayClosingRepository(db).kapat(
        scope: ClosingScope.courier,
        userId: 'k1',
        countedCashKurus: 240000,
        alsoHandover: true,
      );
      await DayClosingRepository(db).kapat(
        scope: ClosingScope.courier,
        userId: 'k2',
        countedCashKurus: 0,
        alsoHandover: true,
      );
      await DayClosingRepository(
        db,
      ).kapat(scope: ClosingScope.day, countedCashKurus: 0);
    }
  });

  /// Tohumlama birkaç saniyede biter; her kayıt aynı dakikayı taşır ve "Saatlere göre" tek
  /// çubuk çizer. Bütün `*_at` damgaları sırası korunarak [gun]ün 08:30–18:30 (TR) aralığına
  /// doğrusal yayılır.
  Future<void> saatleriYay(DateTime gun) => tester.runAsync(() async {
    final hedefBas = DateTime.utc(
      gun.year,
      gun.month,
      gun.day,
      5,
      30,
    ); // 08:30 TR
    const hedefUzunluk = Duration(hours: 10);
    final kolonlar = <(String, String)>[];
    for (final t
        in await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
            )
            .get()) {
      final tablo = t.read<String>('name');
      for (final c
          in await db.customSelect('PRAGMA table_info("$tablo")').get()) {
        final ad = c.read<String>('name');
        if (ad.endsWith('_at') &&
            c.read<String>('type').toUpperCase() == 'TEXT') {
          kolonlar.add((tablo, ad));
        }
      }
    }
    final degerler = <(String, String, int, DateTime)>[];
    for (final (tablo, kolon) in kolonlar) {
      for (final r
          in await db
              .customSelect(
                'SELECT rowid AS r, "$kolon" AS v FROM "$tablo" WHERE "$kolon" IS NOT NULL',
              )
              .get()) {
        final v = DateTime.tryParse(r.read<String>('v'));
        if (v != null) degerler.add((tablo, kolon, r.read<int>('r'), v));
      }
    }
    if (degerler.isEmpty) return;
    final ilk = degerler
        .map((d) => d.$4.microsecondsSinceEpoch)
        .reduce((a, b) => a < b ? a : b);
    final son = degerler
        .map((d) => d.$4.microsecondsSinceEpoch)
        .reduce((a, b) => a > b ? a : b);
    if (son == ilk) return;
    for (final (tablo, kolon, rowid, v) in degerler) {
      final oran = (v.microsecondsSinceEpoch - ilk) / (son - ilk);
      final yeni = hedefBas.add(hedefUzunluk * oran);
      await db.customStatement(
        'UPDATE "$tablo" SET "$kolon" = ? WHERE rowid = ?',
        [(v.isUtc ? yeni : yeni.toLocal()).toIso8601String(), rowid],
      );
    }
  });

  Widget ekran({
    String rol = 'patron',
    String kullanici = 'p1',
    DateTime? bugun,
  }) => Scaffold(
    body: SipMeshZemin(
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: DayEndScreen(
                db: db,
                rol: rol,
                kullaniciId: kullanici,
                onMenu: () {},
                basHarf: 'HY',
                onSiparisler: () {},
                bugun: bugun,
              ),
            ),
            Positioned(left: 0, right: 0, bottom: 0, child: SipAltNav(
              aktif: SipSekme.gunSonu,
              onSec: (_) {},
              onEkle: () {},
              acikSiparis: 3,
            )),
          ],
        ),
      ),
    ),
  );

  Future<void> bekle({int tur = 10}) async {
    for (var i = 0; i < tur; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump();
    }
  }

  /// Görünüme getirip dokunur, pencere animasyonunu bekler.
  Future<void> dokun(Finder f) async {
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.tap(f.first);
    await bekle();
    await tester.pump(const Duration(seconds: 1));
  }
}

void main() {
  Future<void> cek(
    WidgetTester tester,
    String ad, {
    Size boyut = KasaVitrini.telefon,
    bool acikSiparis = true,
    bool gunKapali = false,
    String rol = 'patron',
    String kullanici = 'p1',
    bool dune = false,
    Future<void> Function(KasaVitrini)? sonra,
  }) async {
    final v = KasaVitrini(tester);
    await v.tohumla(acikSiparis: acikSiparis, gunKapali: gunKapali);
    final bugun = bugunTr();
    await v.saatleriYay(
      dune ? DateTime(bugun.year, bugun.month, bugun.day - 1) : bugun,
    );
    final s = GoldenSahnesi(tester);
    await s.hazirla(boyut: boyut);
    await tester.pumpWidget(
      s.uygulama(v.ekran(rol: rol, kullanici: kullanici)),
    );
    await v.bekle();
    if (sonra != null) await sonra(v);
    await s.karsilastir('kasa_mevcut/$ad');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  // YALNIZ --update-goldens İLE KOŞAR: saatler ve tarih bugüne bağlı, karşılaştırma her gün
  // kırmızı verirdi. Bu dosya bir çekim aracıdır, gerileme bekçisi değil.
  group('kasa vitrini', () {
    const uzun = Size(430, 4400);

    testWidgets(
      '01 tüm sayfa — gün açık',
      (t) => cek(t, '01_tum_sayfa_gun_acik', boyut: uzun),
    );
    testWidgets('02 ilk ekran', (t) => cek(t, '02_ilk_ekran'));
    testWidgets(
      '03 açık sipariş varken Günü kapat',
      (t) => cek(
        t,
        '03_kapatma_engeli',
        sonra: (v) => v.dokun(find.byType(KasaKapatDugmesi)),
      ),
    );
    testWidgets(
      '04 Günü kapat penceresi',
      (t) => cek(
        t,
        '04_gunu_kapat_penceresi',
        acikSiparis: false,
        sonra: (v) => v.dokun(find.byType(KasaKapatDugmesi)),
      ),
    );
    testWidgets(
      '05 Bir kısmını al',
      (t) => cek(
        t,
        '05_bir_kismini_al',
        sonra: (v) => v.dokun(find.text('Bir kısmını al')),
      ),
    );
    testWidgets(
      '06 Hepsini aldım',
      (t) => cek(
        t,
        '06_hepsini_aldim',
        sonra: (v) => v.dokun(find.text('Hepsini aldım')),
      ),
    );
    testWidgets(
      '07 tüm sayfa — kurye kapsamı',
      (t) => cek(
        t,
        '07_tum_sayfa_kurye_kapsami',
        boyut: const Size(430, 3600),
        sonra: (v) async {
          // Çip sırası yatay kayar; telefonda Murat ekranın dışında kalır.
          final murat = find.widgetWithText(SipCip, 'Murat');
          await t.dragUntilVisible(murat, find.byType(KasaKapsamCipleri), const Offset(-160, 0));
          await v.dokun(murat);
        },
      ),
    );
    testWidgets(
      '08 tüm sayfa — kurye kendi ekranı',
      (t) => cek(
        t,
        '08_tum_sayfa_kurye_rolunde',
        boyut: const Size(430, 3200),
        rol: 'kurye',
        kullanici: 'k1',
      ),
    );
    testWidgets(
      '09 tüm sayfa — gün kapandı',
      (t) => cek(
        t,
        '09_tum_sayfa_gun_kapandi',
        boyut: uzun,
        acikSiparis: false,
        gunKapali: true,
      ),
    );
    testWidgets(
      '10 tüm sayfa — geçmiş gün',
      (t) => cek(
        t,
        '10_tum_sayfa_gecmis_gun',
        boyut: const Size(430, 3600),
        dune: true,
        acikSiparis: false,
        sonra: (v) async {
          final b = bugunTr().subtract(const Duration(days: 1));
          const aylar = [
            'Ocak',
            'Şubat',
            'Mart',
            'Nisan',
            'Mayıs',
            'Haziran',
            'Temmuz',
            'Ağustos',
            'Eylül',
            'Ekim',
            'Kasım',
            'Aralık',
          ];
          await v.dokun(
            find.bySemanticsLabel('${b.day} ${aylar[b.month - 1]}'),
          );
        },
      ),
    );
    testWidgets(
      '11 Gider ekle',
      (t) => cek(
        t,
        '11_gider_ekle',
        sonra: (v) => v.dokun(find.bySemanticsLabel('Gider ekle')),
      ),
    );
    testWidgets(
      '12 Giderler dökümü',
      (t) => cek(
        t,
        '12_giderler_dokumu',
        sonra: (v) => v.dokun(find.text('Giderler')),
      ),
    );
    testWidgets(
      '13 gider ayrıntısı',
      (t) => cek(
        t,
        '13_gider_ayrintisi',
        sonra: (v) async {
          await v.dokun(find.text('Giderler'));
          await v.dokun(find.text('Benzin'));
        },
      ),
    );
    testWidgets(
      '14 Giderler sayfası',
      (t) => cek(
        t,
        '14_giderler_sayfasi',
        boyut: const Size(430, 1300),
        sonra: (v) async {
          await v.dokun(find.text('Giderler'));
          await v.dokun(find.text('Tüm giderler'));
        },
      ),
    );
    testWidgets(
      '15 Nakit teslimler dökümü',
      (t) => cek(
        t,
        '15_nakit_teslimler_dokumu',
        sonra: (v) => v.dokun(find.text('Nakit teslimler')),
      ),
    );
    testWidgets(
      '16 Bugünün teslimatları sayfası',
      (t) => cek(
        t,
        '16_teslimatlar_sayfasi',
        boyut: const Size(430, 1600),
        sonra: (v) => v.dokun(find.text('Bugünün teslimatları')),
      ),
    );
    testWidgets(
      '17 Tüm günler',
      (t) => cek(
        t,
        '17_tum_gunler',
        sonra: (v) => v.dokun(find.bySemanticsLabel('Tüm günler')),
      ),
    );
  }, skip: !autoUpdateGoldenFiles);
}
