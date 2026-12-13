// Dilim 2 — Bugün ekranı. Prototip karşılığı: `#tab=home`.
//
// Veri gerçek depolardan yazılır (bellek içi veritabanı): rakamların ekrana nasıl düştüğü de
// görüntüye girsin. Prototipin sahnesine yakın: açık siparişler, kuryeler, cevapsız arama, borç.
//
// ⚠️ Tarih, "Son arama · SS:DD" ve bekleme süresi gerçek saatten gelir: ayrı dakikada koşunca
// küçük (~%0.03) piksel farkı normaldir. Karşılaştırma gözle yapılır, takım CI'a girmez.

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/call_log_repository.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/gider_repository.dart';
import 'package:sipario/repo/ledger_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/screens/ana_ekran/ana_ekran.dart';
import 'package:sipario/screens/shell/alt_nav.dart';
import 'package:sipario/theme/components/atoms.dart';

import 'support/golden_sahnesi.dart';

/// Bugün ekranının örnek dükkânı: tohumlar ve ekranı kabuk gibi çizer.
class _OrnekDukkan {
  _OrnekDukkan(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;

  Future<void> tohumla() async {
    await tester.runAsync(() async {
      // Kurulumu bitmiş dükkân: "İlk adımlar" kartı çizilmez (prototipin bu sahnesinde de yok).
      await (db.update(db.syncMeta)..where((t) => t.id.equals(1)))
          .write(const SyncMetaCompanion(setupCompletedAt: Value('2026-12-01T08:00:00Z')));
      await db.into(db.products).insert(ProductsCompanion.insert(
          id: 'p1', name: 'Damacana 19 L', unitPriceKurus: 9000,
          updatedOccurredAt: '2026-12-01T08:00:00Z'));
      final musteri = CustomerRepository(db);
      final siparis = OrderRepository(db);
      for (final (id, ad) in [('k1', 'Mert Kaya'), ('k2', 'Emre Aslan')]) {
        await db.into(db.users).insert(
            UsersCompanion.insert(id: id, name: ad, role: 'kurye', status: 'active'));
      }
      Future<String> yeni(String ad, {String? tel}) => musteriOlustur(musteri, ad, tel);
      final ayse = await yeni('Ayşe Yılmaz', tel: '+905321112233');
      final huseyin = await yeni('Hüseyin Çelik');
      final kafe = await yeni('Kuzey Kafe');
      final mehmet = await yeni('Mehmet Demir', tel: '+905324445566');

      Future<String> ac(String m, int fiyat, {int adet = 1}) => siparis.create(
            customerId: m,
            lines: [LineInput(productName: 'Damacana 19 L', unitPriceKurus: fiyat, qty: adet)],
          );
      final teslimler = [await ac(ayse, 9000, adet: 2), await ac(kafe, 45000)];
      for (final t in teslimler) {
        await siparis.deliver(t, paymentType: 'nakit');
      }
      await siparis.assign(await ac(huseyin, 9000, adet: 2), 'k1');
      await siparis.assign(await ac(ayse, 4500), 'k1');
      await siparis.assign(await ac(mehmet, 13500, adet: 3), 'k2');
      await ac(kafe, 22500, adet: 5);

      await LedgerRepository(db).borcEkle(huseyin, 120000);
      await LedgerRepository(db).borcEkle(kafe, 302000);
      await GiderRepository(db).ekle(kurus: 58000, aciklama: 'Yakıt');
      await CallLogRepository(db)
          .log(phoneE164: '+905559998877', direction: CallDirection.missed);
      await CallLogRepository(db)
          .log(phoneE164: '+905324445566', direction: CallDirection.incoming);
    });
  }

  static Future<String> musteriOlustur(CustomerRepository r, String ad, String? tel) => r.create(
        name: ad,
        phones: tel == null ? const [] : [PhoneInput(phoneE164: tel, isPrimary: true)],
      );

  Widget ekran() => Scaffold(
        body: SipMeshZemin(
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnaEkran(
                    db: db,
                    sahipAdi: 'Hasan Yıldız',
                    onMenu: () {},
                    onSekme: (_) {},
                    onCagrilar: () {},
                    onArama: (_) {},
                    onSiparisAc: (_) {},
                    onBorclular: () {},
                    onBildirimler: () {},
                    onGorev: (_) {},
                  ),
                ),
                Positioned(left: 0, right: 0, bottom: 0, child: SipAltNav(aktif: SipSekme.ana, onSec: (_) {}, onEkle: () {}, acikSiparis: 4)),
              ],
            ),
          ),
        ),
      );

  /// Okuma modeli birkaç ardışık sorgudur; gerçek zamanı birkaç tur ilerletir.
  Future<void> bekle() async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pump();
    }
  }
}

void main() {
  Future<void> ciz(WidgetTester tester, _OrnekDukkan d, String ad) async {
    final s = GoldenSahnesi(tester);
    await s.hazirla();
    await tester.pumpWidget(s.uygulama(d.ekran()));
    await d.bekle();
    await s.karsilastir(ad);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('Bugün — dolu gün', (tester) async {
    final d = _OrnekDukkan(tester);
    await d.tohumla();
    await ciz(tester, d, 'd2_bugun');
  });

  testWidgets('Bugün — boş dükkân, ilk adımlar', (tester) async {
    await ciz(tester, _OrnekDukkan(tester), 'd2_ilk_adimlar');
  });
}
