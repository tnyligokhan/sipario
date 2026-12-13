// Dilim 5 — Müşteriler. Prototip karşılıkları: `#tab=customers`, `#page=customer:k4`,
// `#page=customer:k10`, pencereler `#sheet=…`, `#page=debtors`.
//
// ⚠️ Son sipariş saatleri gerçek saatten gelir; ayrı dakikada koşunca küçük piksel farkı normaldir.
// Karşılaştırma gözle yapılır, takım CI'a girmez.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/tenant_settings_repository.dart';
import 'package:sipario/screens/customers/borclular_ekrani.dart';
import 'package:sipario/screens/customers/hatirlatma_izi.dart';
import 'package:sipario/screens/customers/customer_detail_screen.dart';
import 'package:sipario/screens/customers/customer_list_screen.dart';
import 'package:sipario/screens/shell/alt_nav.dart';
import 'package:sipario/screens/team.dart';
import 'package:sipario/theme/components/atoms.dart';

import 'support/golden_sahnesi.dart';

/// Prototipin müşteri defterine benzeyen örnek dükkân.
class MusteriDukkani {
  MusteriDukkani(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;
  final Map<String, String> kimlik = {};

  static final RolYetkileri patron = yetkiler(rol: 'patron', atamaHedefiVar: true);

  Future<void> tohumla() => tester.runAsync(() async {
        final musteri = CustomerRepository(db);
        final defter = LedgerRepository(db);
        final siparis = OrderRepository(db);
        Future<void> ekle(
          String ad,
          int kod,
          String tel,
          String adres,
          String ilce, {
          int borc = 0,
          bool konum = true,
          bool kara = false,
          bool siparisVar = false,
          String? not,
        }) async {
          final id = await musteri.create(
            name: ad,
            note: not,
            phones: [PhoneInput(phoneE164: tel, isPrimary: true)],
            addresses: [
              AddressInput(
                addressText: adres,
                region: ilce,
                isPrimary: true,
                lat: konum ? 36.88 : null,
                lng: konum ? 30.70 : null,
              ),
            ],
          );
          await (db.update(db.customers)..where((t) => t.id.equals(id)))
              .write(CustomersCompanion(code: Value(kod)));
          if (borc > 0) await defter.borcEkle(id, borc);
          if (kara) await musteri.karaListe(id, ekle: true);
          if (siparisVar) {
            await siparis.create(customerId: id, lines: [
              LineInput(productName: 'Damacana 19 L', unitPriceKurus: 12000, qty: 2),
            ]);
          }
          kimlik[ad] = id;
        }

        await ekle('Ayşe Kaya', 1001, '+905324182790', 'Fener Mah. 1964 Sk. No 12 D 4', 'Muratpaşa',
            borc: 48000, siparisVar: true);
        await ekle('Can Erdem', 1010, '+905382604793', 'Çağlayan Mah. 2052 Sk. No 8', 'Muratpaşa',
            borc: 145000, konum: false, kara: true);
        await ekle('Derya Öztürk', 1008, '+905461125867', 'Yeşilbahçe Mah. Portakal Çiçeği Blv. No 60',
            'Muratpaşa',
            borc: 24000, siparisVar: true);
        await ekle('Elif Şahin', 1006, '+905553189044', 'Güzeloba Mah. 2215 Sk. No 19 D 2', 'Muratpaşa',
            borc: 9000, siparisVar: true);
        await ekle('Hüseyin Çelik', 1005, '+905336407211', 'Karşıyaka Mah. 4 Sk. No 7', 'Kepez',
            konum: false, siparisVar: true);
        await ekle('Kuzey Kafe', 1004, '+902423241800', 'Işıklar Cd. No 41', 'Muratpaşa',
            borc: 98000, siparisVar: true, not: 'Arka kapıdan teslim');
        await defter.tahsilat(kimlik['Kuzey Kafe']!, 12000, 'nakit');
        await defter.borcEkle(kimlik['Kuzey Kafe']!, 34000);
        await ekle('Mehmet Demir', 1002, '+905301234567', 'Lara Cd. Gül Apt. No 8 D 9', 'Muratpaşa');
        await ekle('Selin Aksoy', 1007, '+905419876543', 'Sinan Mah. 1103 Sk. No 14', 'Muratpaşa',
            konum: false);
        await ekle('Zeynep Arslan', 1003, '+905439071532', 'Hurma Mah. 245 Sk. No 3', 'Konyaaltı',
            borc: 98000);
        await ekle('Ömer Yıldız', 1009, '+905051112233', 'Liman Mah. 25 Sk. No 2', 'Konyaaltı',
            konum: false);
      });

  Widget liste() => Scaffold(
        body: SipMeshZemin(
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomerListScreen(
                    db: db,
                    writable: true,
                    yetki: patron,
                    onMenu: () {},
                    basHarf: 'HY',
                  ),
                ),
                Positioned(left: 0, right: 0, bottom: 0, child: SipAltNav(aktif: SipSekme.musteri, onSec: (_) {}, onEkle: () {}, acikSiparis: 4)),
              ],
            ),
          ),
        ),
      );

  Widget borclular() => BorclularEkrani(
        db: db,
        writable: true,
        yetki: patron,
        iz: HatirlatmaIzi.bellek(),
      );

  Future<void> ibanTanimla() => tester.runAsync(() => TenantSettingsRepository(db).save(
        iban: const Value('TR330006100519786457841326'),
        ibanOwnerName: const Value('Hasan Yılmaz'),
        businessName: const Value('Yılmaz Su'),
      ));

  Widget detay(String ad) => CustomerDetailScreen(
        db: db,
        customerId: kimlik[ad]!,
        writable: true,
        yetki: patron,
      );

  Future<void> bekle({int tur = 6}) async {
    for (var i = 0; i < tur; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pump();
    }
  }
}

void main() {
  Future<void> cek(WidgetTester tester, String ad, Widget Function(MusteriDukkani) ekran,
      {Future<void> Function(MusteriDukkani)? sonra}) async {
    final d = MusteriDukkani(tester);
    await d.tohumla();
    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(ekran(d)));
    await d.bekle();
    if (sonra != null) {
      await sonra(d);
      await d.bekle();
      await tester.pump(const Duration(seconds: 1));
    }
    await s.karsilastir(ad);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('Müşteriler — liste', (tester) async {
    await cek(tester, 'd5_liste', (d) => d.liste());
  });

  testWidgets('Müşteri detayı', (tester) async {
    await cek(tester, 'd5_detay', (d) => d.detay('Kuzey Kafe'));
  });

  testWidgets('Müşteri detayı — kara liste, konumsuz', (tester) async {
    await cek(tester, 'd5_detay_kara', (d) => d.detay('Can Erdem'));
  });

  testWidgets('Müşteri işlemleri menüsü', (tester) async {
    await cek(tester, 'd5_menu', (d) => d.detay('Kuzey Kafe'), sonra: (d) async {
      await tester.tap(find.bySemanticsLabel('Müşteri işlemleri'));
    });
  });

  testWidgets('Borçlular', (tester) async {
    await cek(tester, 'd5_borclular', (d) => d.borclular());
  });

  testWidgets('Toplu hatırlatma', (tester) async {
    await cek(tester, 'd5_toplu', (d) => d.borclular(), sonra: (d) async {
      await d.ibanTanimla();
      await d.bekle();
      await tester.tap(find.text('Toplu hatırlat'));
    });
  });

  testWidgets('Yeni müşteri formu', (tester) async {
    await cek(tester, 'd5_form', (d) => d.liste(), sonra: (d) async {
      await tester.tap(find.bySemanticsLabel('Müşteri ekle').first);
    });
  });

  testWidgets('Bilgileri düzenle', (tester) async {
    await cek(tester, 'd5_edit', (d) => d.detay('Kuzey Kafe'), sonra: (d) async {
      await tester.tap(find.bySemanticsLabel('Müşteri işlemleri'));
      await d.bekle();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Bilgileri düzenle'));
    });
  });

  testWidgets('WhatsApp penceresi', (tester) async {
    await cek(tester, 'd5_wa', (d) => d.detay('Kuzey Kafe'), sonra: (d) async {
      await d.ibanTanimla();
      await tester.tap(find.text('WhatsApp'));
      await d.bekle(tur: 20);
    });
  });

  testWidgets('Tahsilat penceresi', (tester) async {
    await cek(tester, 'd5_collect', (d) => d.detay('Kuzey Kafe'), sonra: (d) async {
      await tester.tap(find.text('Tahsilat al'));
    });
  });

  testWidgets('Arama penceresi', (tester) async {
    await cek(tester, 'd5_ara', (d) => d.detay('Kuzey Kafe'), sonra: (d) async {
      await tester.tap(find.text('Ara'));
    });
  });

  testWidgets('Müşteriler — borçlu süzgeci', (tester) async {
    await cek(tester, 'd5_liste_borclu', (d) => d.liste(), sonra: (d) async {
      await tester.tap(find.text('Borçlu'));
    });
  });
}
