// KASA EKRANI (dilim 6, prototip `KasaScreen`) — yeni gösterim verileri ve kontrol listesi.
//
// Para tanımları burada sınanmaz (repo testleri sınar); burada sınanan: D.10 cirosu, özet
// kartının kırılımları, kurye durumu, gün şeridi ve "Kapatmadan önce" listesinin davranışı.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/kasa/day_end_screen.dart' show bugunTr;
import 'package:sipario/repo/day_closing_repository.dart';
import 'package:sipario/repo/day_end_repository.dart';
import 'package:sipario/repo/gider_repository.dart';
import 'package:sipario/screens/kasa/giderler_sayfasi.dart';
import 'package:sipario/theme/components/atoms.dart';
import 'package:sipario/screens/kasa/kapatmadan_once.dart';
import 'package:sipario/screens/kasa/kasa_verisi.dart';
import 'package:sipario/screens/kasa/kurye_karti.dart';
import 'package:sipario/theme/app_theme.dart';

import '../support/ara_tahsilat_yardimcilari.dart' show nakitTeslim;
import '../support/ekran_yardimcilari.dart';
import '../support/kasa_ortami.dart';

void main() {
  late KasaOrtami o;
  final bugun = bugunTr();

  setUp(() => o = KasaOrtami());
  tearDown(() => o.kapat());

  group('D.10 ciro ve özet kartı', () {
    test('ciro teslim edilenlerin tutarı eksi iskontodur; veresiye dahil, iptal hariç', () async {
      await o.teslim(birimKurus: 4500);
      await o.teslim(birimKurus: 6000, odeme: 'veresiye');
      await o.teslim(birimKurus: 10000, iskonto: 1000);
      await o.iptal();
      await o.acik();

      final ciro = await gunCirosu(o.db, kasaGunSiniri(bugun));
      expect(ciro.teslim, 3);
      expect(ciro.kurus, 4500 + 6000 + 10000 - 1000);
    });

    test('özet kartı durumları, ödeme türlerini ve en çok satanları ayırır', () async {
      await o.teslim(urun: 'Damacana', adet: 3, birimKurus: 4500);
      await o.teslim(urun: 'Bardak', adet: 5, birimKurus: 500, odeme: 'kart');
      await o.teslim(urun: 'Damacana', adet: 1, birimKurus: 4500, odeme: 'veresiye');
      await o.acik(birimKurus: 7000);
      await o.iptal();

      final v = await gunOzetKarti(o.db, bugun);
      expect(v.ciro.teslim, 3);
      expect(v.acikAdet, 1);
      expect(v.acikKurus, 7000);
      expect(v.iptalAdet, 1);
      expect(v.tumAdet, 5);
      expect(v.odeme['nakit'], 13500);
      expect(v.odeme['kart'], 2500);
      expect(v.odeme['veresiye'], 4500);
      expect(v.enCokSatanlar.first, ('Bardak', 5), reason: 'adetle sıralanır');
      expect(v.enCokSatanlar[1], ('Damacana', 4), reason: 'aynı ad birleşir');
      expect(v.saatler.length, greaterThanOrEqualTo(6), reason: 'en az altı saatlik pencere');
      expect(v.saatler.fold<int>(0, (s, h) => s + h.$2), 5, reason: 'her sipariş bir saate düşer');
    });

    test('kurye kapsamında yalnız o kişinin teslim ettikleri sayılır', () async {
      await o.kurye('k1', 'Emre');
      await o.teslim(kuryeId: 'k1');
      await o.teslim();

      expect((await gunCirosu(o.db, kasaGunSiniri(bugun), kuryeId: 'k1')).teslim, 1);
      expect((await gunCirosu(o.db, kasaGunSiniri(bugun))).teslim, 2);
    });
  });

  group('Kurye durumu ve gün şeridi', () {
    test('kuryede kalan nakit devir önizlemesinden gelir; kapanınca madde tamamlanır', () async {
      await o.kurye('k1', 'Emre Koç');
      await nakitTeslim(o.db, kuryeId: 'k1', tutarKurus: 9000);

      var k = (await kuryeKasaDurumlari(o.db, bugun)).single;
      expect(k.kisaAd, 'Emre');
      expect(k.teslim, 1);
      expect(k.kalan, 9000);
      expect(k.tamam, isFalse);

      await DayClosingRepository(o.db)
          .kapat(scope: ClosingScope.courier, userId: 'k1', countedCashKurus: 9000);
      k = (await kuryeKasaDurumlari(o.db, bugun)).single;
      expect(k.kapandi, isTrue);
      expect(k.tamam, isTrue);
    });

    test('şeridin bugünkü nakdi kasa özetinin net nakdine eşittir', () async {
      await o.teslim(birimKurus: 9000);
      await o.teslim(birimKurus: 3000, odeme: 'kart');
      await o.gider(2000);

      final gunler = await kasaGunleri(o.db, bugun);
      final kasa = await DayEndRepository(o.db).kasaOzeti(bugun);
      expect(gunler, hasLength(7), reason: 'şerit bir haftayı gösterir');
      expect(gunler.first.gun, bugun);
      expect(gunler.first.nakitKurus, kasa.netNakit, reason: 'iki hesap ayrışmamalı');
      expect(gunler.first.nakitKurus, 7000);
      expect(gunler.first.kayitVar, isTrue);
      expect(gunler[1].kayitVar, isFalse);
    });

    test('kurye devri: iş yapan kurye listelenir, kapanınca "alındı" olur', () async {
      await o.kurye('k1', 'Emre');
      await o.kurye('k2', 'Ali');
      await nakitTeslim(o.db, kuryeId: 'k1', tutarKurus: 9000);

      var devir = await kuryeGunDevirleri(o.db, bugun);
      expect(devir.map((d) => d.kurye.name), ['Emre'], reason: 'işi olmayan kurye listelenmez');
      expect(devir.single.teslim, 1);
      expect(devir.single.nakitKurus, 9000);
      expect(devir.single.alindi, isFalse);

      await DayClosingRepository(o.db)
          .kapat(scope: ClosingScope.courier, userId: 'k1', countedCashKurus: 9000);
      devir = await kuryeGunDevirleri(o.db, bugun);
      expect(devir.single.alindi, isTrue);
    });

    test('kontrol listesinin ilerlemesi: açık sipariş ve nakit taşıyan kuryeler', () async {
      await o.kurye('k1', 'Emre');
      await o.kurye('k2', 'Ali');
      await nakitTeslim(o.db, kuryeId: 'k1', tutarKurus: 9000);
      final kuryeler = [
        for (final k in await kuryeKasaDurumlari(o.db, bugun))
          KuryeKartVerisi(
            kurye: k.kurye,
            teslim: k.teslim,
            toplanan: k.toplanan,
            kalan: k.kalan,
            harcanan: k.harcanan,
            devredildi: k.kapandi,
            durum: k,
          ),
      ];

      expect(KapatmadanOnce.ilerleme(0, kuryeler), (1, 2), reason: 'Ali nakit taşımıyor');
      expect(KapatmadanOnce.ilerleme(2, kuryeler), (0, 2));
    });
  });

  group('Gider kategorisi ve Giderler sayfası', () {
    test('aralık listesi gün listesiyle aynı yoldan gelir; kategori ve iptal taşınır', () async {
      final yakit = await o.gider(4500, kategori: 'Yakıt');
      await o.gider(1300, aciklama: 'Öğle', kategori: 'Yemek');
      await o.gider(700, aciklama: 'Kalem');
      await o.giderIptal(yakit);

      final aralik = await GiderRepository(o.db).aralikGiderleri(bugun, bugun);
      final gun = await GiderRepository(o.db).gunGiderleri(bugun);
      expect(aralik.map((g) => g.id), gun.map((g) => g.id));
      expect(aralik.map((g) => g.kategori).toSet(), {'Yakıt', 'Yemek', null});
      expect(aralik.firstWhere((g) => g.id == yakit).iptalEdildi, isTrue);
      expect(aralik.where((g) => !g.iptalEdildi).fold<int>(0, (s, g) => s + g.kurus), 2000);
    });

    testWidgets('sayfa toplamı iptali dışarıda bırakır, kategori çipi süzer', (tester) async {
      await tester.runAsync(() async {
        final yakit = await o.gider(4500, kategori: 'Yakıt');
        await o.gider(1300, aciklama: 'Öğle', kategori: 'Yemek');
        await o.gider(2000, aciklama: 'Benzin', kategori: 'Yakıt');
        await o.giderIptal(yakit);
      });
      await ekranaKoy(tester, GiderlerSayfasi(db: o.db, bugun: bugun));
      await akislariBekle(tester, tur: 6);

      expect(find.text('Toplam gider'), findsOneWidget);
      expect(find.text(sipPara(3300)), findsOneWidget, reason: 'iptal edilen 45 ₺ toplama girmez');
      expect(find.text('Yakıt ${sipPara(2000)}'), findsOneWidget, reason: 'kategori kırılımı');

      await tester.tap(find.widgetWithText(SipCip, 'Yemek'));
      await akislariBekle(tester);
      expect(find.text('Yemek gideri'), findsOneWidget);
      expect(find.text(sipPara(1300)), findsOneWidget);
      expect(find.text('Benzin'), findsNothing, reason: 'süzgeç listeyi daraltır');

      await kapat(tester);
    });

    testWidgets('gider penceresinde kategori seçilir ve kayda yazılır', (tester) async {
      await ekranaKoy(tester, o.patronEkrani());
      await akislariBekle(tester, tur: 6);

      await tester.tap(find.bySemanticsLabel('Gider ekle'));
      await sheetAnimasyonu(tester);
      await tester.enterText(find.byType(TextField).first, '35');
      await akislariBekle(tester);
      expect(find.text('Ne gideri olduğunu yazın'), findsOneWidget,
          reason: 'tutar tek başına yetmez: kategori ya da açıklama gerekir');
      await tester.tap(find.widgetWithText(SipCip, 'Yemek'));
      await akislariBekle(tester);
      await tester.tap(find.text('${sipPara(3500)} kaydet'));
      await sheetAnimasyonu(tester);
      await akislariBekle(tester, tur: 6);

      final satir = await tester.runAsync(() => (o.db.select(o.db.ledgerEntries)
            ..where((t) => t.entryType.equals('expense')))
          .getSingle());
      expect(satir!.category, 'Yemek');
      expect(satir.amountKurus, 3500);

      await kapat(tester);
    });
  });

  group('Kapatmadan önce (ekran)', () {
    testWidgets('kurye satırı devir düğmelerini taşır; "Hepsini aldım" sayımlı devri açar',
        (tester) async {
      await tester.runAsync(() async {
        await o.kurye('k1', 'Emre');
        await nakitTeslim(o.db, kuryeId: 'k1', tutarKurus: 9000);
      });

      await ekranaKoy(tester, o.patronEkrani());
      await akislariBekle(tester, tur: 6);

      expect(find.text('Kapatmadan önce'), findsOneWidget);
      expect(find.text('Bütün siparişler kapandı'), findsOneWidget);
      expect(find.text('Emre nakdi getirecek'), findsOneWidget);
      expect(find.text('1 konu açık'), findsOneWidget, reason: 'kart düğmesi listeyle aynı sayar');

      await tester.tap(find.text('Hepsini aldım'));
      await sheetAnimasyonu(tester);
      await akislariBekle(tester);

      // D.34: aç/kapa anahtarı değil, kuryenin SAYIMLI kapanışı.
      expect(find.byType(SipKaydirOnay), findsOneWidget);
      // Başlık kuryenin adını taşır; gün kapsamındaki ekrandan açılsa da "Gün hesabı hesabı" değil.
      expect(find.text('Emre hesabı'), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('kurye listede yoksa ve sipariş kapalıysa düğme "Hazır" der', (tester) async {
      await ekranaKoy(tester, o.patronEkrani());
      await akislariBekle(tester, tur: 6);

      expect(find.text('Hazır'), findsOneWidget);
      expect(find.text('Her şey hazır, gün temiz kapanır'), findsOneWidget);
      expect(find.text('Girilmedi'), findsOneWidget, reason: 'gider satırı boş günü söyler');

      await kapat(tester);
    });

    testWidgets('dar ekranda kasa kartı ve özet taşmaz', (tester) async {
      await tester.runAsync(() async {
        await o.kurye('k1', 'Emre');
        await nakitTeslim(o.db, kuryeId: 'k1', tutarKurus: 12345678);
        await o.teslim(birimKurus: 4500, odeme: 'havale');
        await o.acik();
      });
      tester.view.physicalSize = const Size(360, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(theme: SipTheme.acik(), home: o.patronEkrani()));
      await akislariBekle(tester, tur: 8);

      expect(tester.takeException(), isNull);
      expect(find.text('Kasada olması gereken nakit'), findsOneWidget);

      await kapat(tester);
    });
  });
}
