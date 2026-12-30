// KURYE KABUĞU (dilim 9, prototip `CourierShell`) — Teslimatlar, Kasam, alt menü, kurye
// sipariş penceresi ve menü.
//
// Sözleşmeler:
//  • Sıradaki kartı teslim sırasının ilkidir, "Sonra" 2'den başlayarak numaralanır.
//  • İptal istenen siparişte kart isteğin beklediğini yazar, teslim yine yapılabilir (D.23).
//  • Kurye kendi kasasını devredemez: Kasam'da kaydırmalı devir YOK, bilgi notu var (D.49).
//  • Alt menü kuryede iki sekmedir; artı düğmesi yalnız sipariş açabilen kuryede çizilir.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/kurye/kurye_menusu.dart';
import 'package:sipario/screens/kurye/kurye_verisi.dart';
import 'package:sipario/screens/orders/order_detail_screen.dart';
import 'package:sipario/screens/shell/alt_nav.dart';
import 'package:sipario/theme/components/atoms.dart';

import '../support/ekran_yardimcilari.dart';
import '../support/kurye_kabugu_ortami.dart';

void main() {
  late KuryeKabuguOrtami o;

  setUp(() => o = KuryeKabuguOrtami());

  Future<void> bitir(WidgetTester tester) async {
    await kapat(tester);
    await tester.runAsync(o.kapat);
  }

  group('Teslimatlar', () {
    testWidgets('Sıradaki ilk teslimattır, Sonra 2den başlayarak numaralanır', (tester) async {
      await tester.runAsync(() async {
        await o.kur();
        await o.teslimat('Ayşe Kaya', sira: 20);
        await o.teslimat('Ali Veli', sira: 10, not: 'Zili çalma');
        await o.teslimat('Can Er', sira: 30);
      });
      await ekranaKoy(tester, o.anaEkran());

      expect(find.text('Merhaba, Mert'), findsOneWidget);
      expect(find.text('Sıradaki'), findsOneWidget);
      // Sıradaki kartı siyah kartın içindedir; adı ve notu orada.
      expect(find.text('Ali Veli'), findsOneWidget);
      expect(find.text('Zili çalma'), findsOneWidget);
      expect(find.text('Sonra'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      // "3" iki yerde: Teslim edilecek kutusu (3 teslimat) ve Sonra listesinin ikinci satırı.
      expect(find.text('3'), findsNWidgets(2));
      final ayse = tester.getTopLeft(find.text('Ayşe Kaya')).dy;
      final can = tester.getTopLeft(find.text('Can Er')).dy;
      expect(ayse, lessThan(can), reason: 'Sonra listesi teslim sırasını izler');
      expect(find.text('Teslim edilecek'), findsOneWidget);
      expect(find.text('${sipPara(3 * 4500)} tutarında'), findsOneWidget);

      await bitir(tester);
    });

    testWidgets('elinde teslimat yoksa boş durum yazar', (tester) async {
      await tester.runAsync(o.kur);
      await ekranaKoy(tester, o.anaEkran());

      expect(find.text('Şu an teslimatın yok'), findsOneWidget);
      expect(find.text('Sana sipariş verildiğinde telefonun bildirim alır'), findsOneWidget);
      expect(find.text('Sıradaki'), findsNothing);

      await bitir(tester);
    });

    testWidgets('üstümdeki nakit patronun gördüğü kalan nakittir, dokununca Kasam açılır',
        (tester) async {
      await tester.runAsync(() async {
        await o.kur();
        await o.teslim(birimKurus: 6000, kuryeId: KuryeKabuguOrtami.kuryeId);
        await o.teslim(birimKurus: 2500, odeme: 'kart', kuryeId: KuryeKabuguOrtami.kuryeId);
      });
      await ekranaKoy(tester, o.anaEkran());

      expect(find.text('Üstümdeki nakit'), findsOneWidget);
      expect(find.text(sipPara(6000)), findsOneWidget, reason: 'kartla alınan nakde girmez');
      expect(find.text('Gün sonunda devret'), findsOneWidget);
      await tester.tap(find.text('Üstümdeki nakit'));
      await tester.pump();
      expect(o.kasamSayisi, 1);

      await bitir(tester);
    });

    testWidgets('iptal istenen sipariş: kart bekleyen isteği yazar, teslim düğmesi kalır',
        (tester) async {
      await tester.runAsync(() async {
        await o.kur();
        final ilk = await o.teslimat('Ali Veli', sira: 10);
        final ikinci = await o.teslimat('Ayşe Kaya', sira: 20);
        await o.iptalIste(ilk);
        await o.iptalIste(ikinci);
      });
      await ekranaKoy(tester, o.anaEkran());

      expect(find.text('İptal isteği gönderildi, patron onayı bekleniyor'), findsOneWidget);
      expect(find.text('Yol tarifi'), findsNothing);
      expect(find.text('Teslim et'), findsOneWidget, reason: 'ENVANTER D.23');
      expect(find.text('İptal istendi'), findsOneWidget, reason: 'Sonra satırındaki rozet');

      await bitir(tester);
    });

    testWidgets('bugün teslim ettiklerin katlanır, dokununca satırlar açılır', (tester) async {
      await tester.runAsync(() async {
        await o.kur();
        await o.teslim(birimKurus: 4000, kuryeId: KuryeKabuguOrtami.kuryeId);
        await o.teslim(birimKurus: 3000, odeme: 'havale', kuryeId: KuryeKabuguOrtami.kuryeId);
      });
      await ekranaKoy(tester, o.anaEkran());

      expect(find.text('Bugün teslim ettiklerin · 2'), findsOneWidget);
      expect(find.text('Havale'), findsNothing, reason: 'başta kapalı');
      await tester.tap(find.text('Bugün teslim ettiklerin · 2'));
      await akislariBekle(tester, tur: 1);
      expect(find.text('Havale'), findsOneWidget);
      expect(find.text('Nakit'), findsOneWidget);

      await bitir(tester);
    });

    testWidgets('Haritada gör ve harita düğmesi kabuğun haritasını açar', (tester) async {
      await tester.runAsync(() async {
        await o.kur();
        await o.teslimat('Ali Veli', sira: 10);
      });
      await ekranaKoy(tester, o.anaEkran());

      await tester.tap(find.text('Haritada gör'));
      await tester.tap(find.bySemanticsLabel('Teslimatlarım haritada'));
      await tester.pump();
      expect(o.haritaSayisi, 2);

      await bitir(tester);
    });
  });

  group('teslim sırası', () {
    test('Önce bunu siparişi sıranın başına alır, ötekilerin sırası korunur', () async {
      await o.kur();
      await o.teslimat('Ali Veli', sira: 10);
      await o.teslimat('Ayşe Kaya', sira: 20);
      final can = await o.teslimat('Can Er', sira: 30);
      addTearDown(o.kapat);

      await onceBunu(o.db, KuryeKabuguOrtami.kuryeId, can);

      expect(await o.sira(), ['Can Er', 'Ali Veli', 'Ayşe Kaya']);
    });

    test('başka kuryenin siparişi kurye listesine girmez', () async {
      await o.kur();
      await o.kurye('k2', 'Başka Kurye');
      await o.teslimat('Ali Veli', sira: 10);
      await o.teslimat('Zeynep', sira: 5, atanan: 'k2');
      addTearDown(o.kapat);

      expect(await o.sira(), ['Ali Veli']);
    });
  });

  group('Kasam', () {
    testWidgets('döküm dört ödeme türünü yazar, kaydırmalı devir yok (D.49)', (tester) async {
      await tester.runAsync(() async {
        await o.kur();
        await o.teslim(birimKurus: 6000, kuryeId: KuryeKabuguOrtami.kuryeId);
        await o.teslim(birimKurus: 2500, odeme: 'kart', kuryeId: KuryeKabuguOrtami.kuryeId);
      });
      await ekranaKoy(tester, o.kasam());

      expect(find.text('Kasam'), findsOneWidget);
      expect(find.text('1 nakit teslimden'), findsOneWidget);
      for (final (tur, adet) in [('Nakit', 1), ('Kart', 1), ('Havale', 0), ('Veresiye', 0)]) {
        expect(find.text('$tur · $adet teslim', findRichText: true), findsOneWidget,
            reason: '$tur satırı');
      }
      expect(find.byType(SipKaydirOnay), findsNothing, reason: 'kurye kendi kasasını devredemez');
      expect(find.textContaining('nakdi patrona devret'), findsOneWidget);
      expect(find.text('Gider ekle'), findsNothing, reason: 'saha gideri yetkisi yok');

      await bitir(tester);
    });

    testWidgets('gider yetkisi varsa Gider ekle çizilir ve giderler nakitten düşer',
        (tester) async {
      await tester.runAsync(() async {
        await o.kur();
        await o.teslim(birimKurus: 6000, kuryeId: KuryeKabuguOrtami.kuryeId);
        await o.gider(1000, harcayanId: KuryeKabuguOrtami.kuryeId, aciklama: 'Benzin');
      });
      await ekranaKoy(tester, o.kasam(giderYetkisi: true));

      expect(find.text('Benzin'), findsOneWidget);
      expect(find.text('−${sipPara(1000)}'), findsOneWidget);
      expect(find.text(sipPara(5000)), findsOneWidget, reason: 'nakit 60 − gider 10');
      await tester.tap(find.text('Gider ekle'));
      await tester.pump();
      expect(o.giderSayisi, 1);

      await bitir(tester);
    });

    testWidgets('nakit yoksa devredilecek nakit yok yazar', (tester) async {
      await tester.runAsync(o.kur);
      await ekranaKoy(tester, o.kasam());

      expect(find.text('Devredilecek nakit yok'), findsOneWidget);

      await bitir(tester);
    });
  });

  group('alt menü', () {
    Widget nav({required bool fab, int acik = 0, SipSekme aktif = SipSekme.ana}) => Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: SipAltNav(
              aktif: aktif,
              onSec: (_) {},
              onEkle: () {},
              kurye: true,
              fabGorunur: fab,
              acikSiparis: acik,
            ),
          ),
        );

    testWidgets('kuryede iki sekme: Teslimatlar rozetli, Kasam', (tester) async {
      await ekranaKoy(tester, nav(fab: true, acik: 3));

      expect(find.text('Teslimatlar'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.bySemanticsLabel('Kasam'), findsOneWidget);
      expect(find.bySemanticsLabel('Sipariş'), findsNothing);
      expect(find.bySemanticsLabel('Müşteri'), findsNothing);
      expect(find.bySemanticsLabel('Yeni kayıt ekle'), findsOneWidget);
    });

    testWidgets('sipariş açamayan kuryede artı düğmesi çizilmez', (tester) async {
      await ekranaKoy(tester, nav(fab: false, aktif: SipSekme.gunSonu));

      expect(find.text('Kasam'), findsOneWidget);
      expect(find.bySemanticsLabel('Yeni kayıt ekle'), findsNothing);
    });
  });

  group('kurye sipariş penceresi', () {
    testWidgets('kendi teslimatında Önce bunu ve Teslim edemedim durur', (tester) async {
      late String ayse;
      await tester.runAsync(() async {
        await o.kur();
        await o.teslimat('Ali Veli', sira: 10);
        ayse = await o.teslimat('Ayşe Kaya', sira: 20);
      });
      await ekranaKoy(tester, OrderDetailScreen(db: o.db, orderId: ayse, writable: true));

      expect(find.text('Teslim et'), findsOneWidget);
      expect(find.text('Teslim edemedim'), findsOneWidget);
      await tester.tap(find.text('Önce bunu'));
      await akislariBekle(tester);
      late List<String> sira;
      await tester.runAsync(() async => sira = await o.sira());
      expect(sira, ['Ayşe Kaya', 'Ali Veli']);
      expect(find.text('Sipariş sıranın başına alındı'), findsOneWidget);

      await bitir(tester);
    });

    testWidgets('bekleyen iptal isteği varken Teslim edemedim çizilmez', (tester) async {
      late String ali;
      await tester.runAsync(() async {
        await o.kur();
        ali = await o.teslimat('Ali Veli', sira: 10);
        await o.iptalIste(ali);
      });
      await ekranaKoy(tester, OrderDetailScreen(db: o.db, orderId: ali, writable: true));

      expect(find.text('Teslim et'), findsOneWidget);
      expect(find.text('Önce bunu'), findsOneWidget);
      expect(find.text('Teslim edemedim'), findsNothing);

      await bitir(tester);
    });
  });

  group('kurye menüsü', () {
    testWidgets('başlıkta ad ve işletme, satırlar ve sürüm', (tester) async {
      var cikis = 0;
      await sheetAc(
        tester,
        (ctx) => kuryeMenusuAc(
          ctx,
          ad: 'Mert Aydın',
          isletme: 'Demir Su',
          surum: '1.17.0',
          onYenilikler: () {},
          satirlar: [
            KuryeMenuSatiri(ikon: 'Bell', etiket: 'Bildirimler', rozet: 2, onTap: () {}),
            KuryeMenuSatiri(ikon: 'LogOut', etiket: 'Çıkış yap', onTap: () => cikis++),
          ],
        ),
      );

      expect(find.text('Mert Aydın'), findsOneWidget);
      expect(find.text('Kurye · Demir Su'), findsOneWidget);
      expect(find.text('Sürüm 1.17.0 · Yenilikler'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      await tester.tap(find.text('Çıkış yap'));
      await sheetAnimasyonu(tester);
      expect(cikis, 1, reason: 'pencere kapanır, sonra satırın işi yapılır');
    });
  });
}
