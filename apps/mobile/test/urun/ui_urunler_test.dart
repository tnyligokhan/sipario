// ÜRÜNLER EKRANI ve PENCERESİ (dilim 8, 2026-12-15) — prototip ProductsPage / ProductSheet.
//
// Kilitlenen: kategori bölümleri ve çip süzgeci, "N satıldı" rozeti ve özet satırı, boş katalogda
// hızlı başlangıç, pencerede kategori seçimi, silme onayındaki açık sipariş notu ve sipariş
// kataloğundaki kategori çipleri.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/order_repository.dart';
import 'package:sipario/repo/product_repository.dart';
import 'package:sipario/screens/orders/order_form_screen.dart';
import 'package:sipario/screens/products/product_form_sheet.dart';
import 'package:sipario/screens/products/product_list_screen.dart';
import 'package:sipario/screens/products/urun_karti.dart';
import 'package:sipario/theme/components/atoms.dart' show SipCip;

import '../support/ekran_yardimcilari.dart';
import '../support/siparis_yardimci.dart';

/// Bellek içi dükkân: ürün, sipariş ve okuma yardımcıları (widget testinin sahte zamanında
/// her drift çağrısı `runAsync` içinde).
class _Dukkan {
  _Dukkan(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;

  Future<String> urun(String ad, {String? kategori, int kurus = 4500}) async =>
      (await tester.runAsync(() =>
          ProductRepository(db).create(name: ad, unitPriceKurus: kurus, kategori: kategori)))!;

  Future<void> siparis(String urunId, int adet, {bool teslim = false}) =>
      tester.runAsync(() async {
        final u = await oku(urunId);
        final id = await OrderRepository(db).create(lines: [
          LineInput(
              productId: u.id, productName: u.name, unitPriceKurus: u.unitPriceKurus, qty: adet),
        ]);
        if (teslim) await OrderRepository(db).deliver(id, paymentType: 'cash');
      });

  Future<Product> oku(String id) =>
      (db.select(db.products)..where((t) => t.id.equals(id))).getSingle();

  Future<Product> urunuOku(String id) async => (await tester.runAsync(() => oku(id)))!;

  Future<Product?> adla(String ad) => tester.runAsync<Product?>(
      () => (db.select(db.products)..where((t) => t.name.equals(ad))).getSingleOrNull());

  Future<void> listeyiAc() =>
      ekranaKoy(tester, ProductListScreen(db: db, writable: true, rol: 'patron'));

  Future<void> pencereyiAc(String id) async {
    final u = await urunuOku(id);
    await sheetAc(tester, (ctx) => urunFormuAc(ctx, db: db, urun: u));
  }
}

Finder _cip(String etiket) => find.widgetWithText(SipCip, etiket);

void main() {
  group('Ürünler ekranı', () {
    testWidgets('kategori bölümleri, kategorisizler "Diğer"de; çip süzer', (tester) async {
      final d = _Dukkan(tester);
      await d.urun('Damacana 19 L', kategori: 'su');
      await d.urun('Tüp 12 kg', kategori: 'tup');
      await d.urun('Bardak');
      await d.listeyiAc();

      expect(find.byType(UrunKarti), findsNWidgets(3));
      expect(_cip('Su'), findsOneWidget);
      expect(_cip('Diğer'), findsOneWidget, reason: 'kategorisiz ürün varken çipi çıkar');
      expect(find.text('Diğer'), findsNWidgets(2), reason: 'çip + bölüm başlığı');

      await dokun(tester, _cip('Tüp'));
      expect(find.byType(UrunKarti), findsOneWidget);
      expect(find.text('Tüp 12 kg'), findsOneWidget);

      await dokun(tester, _cip('Tümü'));
      expect(find.byType(UrunKarti), findsNWidgets(3));
      await kapat(tester);
    });

    testWidgets('hiçbir ürün kategorili değilse "Diğer" çipi ve başlığı yok', (tester) async {
      final d = _Dukkan(tester);
      await d.urun('Damacana 19 L');
      await d.urun('Bardak');
      await d.listeyiAc();

      expect(find.text('Diğer'), findsNothing, reason: 'güncelleme sonrası eski katalog düz kalır');
      expect(find.byType(UrunKarti), findsNWidgets(2));
      await kapat(tester);
    });

    testWidgets('bugün teslim edilen adet kartta rozet, özet satırında toplam', (tester) async {
      final d = _Dukkan(tester);
      final dam = await d.urun('Damacana 19 L', kategori: 'su');
      await d.urun('Tüp 12 kg', kategori: 'tup');
      await d.siparis(dam, 2, teslim: true);
      await d.siparis(dam, 4); // açık sipariş satış sayılmaz
      await d.listeyiAc();

      expect(find.text('2 satıldı'), findsOneWidget);
      expect(find.text('2 ürün, bugün 2 adet satıldı'), findsOneWidget);
      await kapat(tester);
    });

    testWidgets('arama barkodla bulur, sonuç yoksa "Ürün bulunamadı"', (tester) async {
      final d = _Dukkan(tester);
      final tup = await d.urun('Tüp 12 kg', kategori: 'tup');
      await d.urun('Damacana 19 L', kategori: 'su');
      await tester.runAsync(() => ProductRepository(d.db).update(tup,
          name: 'Tüp 12 kg', unitPriceKurus: 4500, barcode: '8690001112223', kategori: 'tup'));
      await d.listeyiAc();

      await tester.enterText(find.byType(TextField), '86900011');
      await akislariBekle(tester);
      expect(find.byType(UrunKarti), findsOneWidget);
      expect(find.text('Tüp 12 kg'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'kola');
      await akislariBekle(tester);
      expect(find.text('Ürün bulunamadı'), findsOneWidget);
      await kapat(tester);
    });

    testWidgets('boş katalogda hızlı başlangıç çipi adı ve kategoriyi doldurur', (tester) async {
      final d = _Dukkan(tester);
      await d.listeyiAc();

      await dokun(tester, find.text('Tüp 12 kg'));
      await sheetAnimasyonu(tester);
      expect(find.text('Yeni ürün'), findsOneWidget);
      expect(find.text('Fiyat girin'), findsOneWidget, reason: 'ad dolu, fiyatı bayi girer');

      await tester.enterText(find.byType(TextField).at(1), '900');
      await tester.pump();
      await dokun(tester, find.text('Ürünü ekle'));
      await sheetAnimasyonu(tester);

      final kayit = await d.adla('Tüp 12 kg');
      expect(kayit?.category, 'tup');
      expect(kayit?.unitPriceKurus, 90000);
      await kapat(tester);
    });
  });

  group('Ürün penceresi', () {
    testWidgets('kategorisiz ürüne kategori seçilip kaydedilir', (tester) async {
      final d = _Dukkan(tester);
      final id = await d.urun('Çamaşır suyu');
      await d.pencereyiAc(id);

      expect(find.text('Değişiklik yok'), findsOneWidget);
      await dokun(tester, find.text('Temizlik'));
      await dokun(tester, find.text('Kaydet'));

      expect((await d.urunuOku(id)).category, 'temizlik');
      await kapat(tester);
    });

    testWidgets('aynı ad yazılınca düğme kilitlenir ve satır hatayı söyler', (tester) async {
      final d = _Dukkan(tester);
      await d.urun('Damacana 19 L');
      await sheetAc(tester, (ctx) => urunFormuAc(ctx, db: d.db));

      await tester.enterText(find.byType(TextField).at(0), 'damacana 19 l');
      await tester.enterText(find.byType(TextField).at(1), '40');
      await tester.pump();
      expect(find.text('Bu adla ürün var'), findsNWidgets(2), reason: 'satır hatası + düğme');
      await kapat(tester);
    });

    testWidgets('silme onayı açık siparişi söyler; alt başlık sayıları taşır', (tester) async {
      final d = _Dukkan(tester);
      final id = await d.urun('Damacana 19 L');
      await d.siparis(id, 3, teslim: true);
      await d.siparis(id, 1);
      await d.pencereyiAc(id);

      expect(find.text('Bugün 3 adet satıldı, 1 açık siparişte'), findsOneWidget);
      await dokun(tester, find.text('Ürünü sil'));
      expect(find.textContaining('1 açık sipariş de etkilenmez', findRichText: true),
          findsOneWidget);
      await dokun(tester, find.text('Vazgeç'));
      expect(find.text('Ürünü sil'), findsOneWidget);
      expect((await d.urunuOku(id)).deletedAt, isNull);
      await kapat(tester);
    });
  });

  group('Sipariş kataloğu — kategori çipleri', () {
    Future<void> katalogaGir(WidgetTester tester, _Dukkan d) async {
      final musteri = (await tester.runAsync(() => CustomerRepository(d.db).create(
            name: 'Ayşe Yılmaz',
            phones: [PhoneInput(phoneE164: '+905321112233', isPrimary: true)],
          )))!;
      genisYuzey(tester);
      await tester.pumpWidget(
          sipKabuk(OrderFormScreen(db: d.db, writable: true, initialCustomerId: musteri)));
      await akisiBekle(tester);
      await akisiBekle(tester);
    }

    testWidgets('kategori çipi kataloğu o kategoriye daraltır', (tester) async {
      final d = _Dukkan(tester);
      await d.urun('Damacana 19 L', kategori: 'su');
      await d.urun('Tüp 12 kg', kategori: 'tup');
      await katalogaGir(tester, d);

      expect(_cip('Su'), findsOneWidget);
      expect(find.bySemanticsLabel('Damacana 19 L ekle'), findsWidgets);
      await tester.tap(_cip('Tüp'));
      await akisiBekle(tester);
      expect(find.bySemanticsLabel('Damacana 19 L ekle'), findsNothing);
      expect(find.bySemanticsLabel('Tüp 12 kg ekle'), findsWidgets);
      await kapat(tester);
    });

    testWidgets('kategorisiz katalogda kategori çipi yok, "Bütün ürünler" kalır', (tester) async {
      final d = _Dukkan(tester);
      await d.urun('Damacana 19 L');
      await katalogaGir(tester, d);

      expect(_cip('Diğer'), findsNothing);
      expect(find.text('Bütün ürünler'), findsOneWidget);
      await kapat(tester);
    });
  });
}
