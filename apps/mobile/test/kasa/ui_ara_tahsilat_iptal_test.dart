// ARA TAHSİLAT İPTALİ — EKRAN (kullanıcı kararı 2026-08-13).
//
// "Yönetici bir ara tahsilatı iptal edebilir. İptal GERÇEK SİLME DEĞİLDİR: orijinal satır listede
// KALIR, 'iptal edildi' işaretlenir, üstü çizili çizilir ve toplamlardan düşer."
//
// Burada çivilenen kararlar:
//  1. İPTAL YETKİSİ ARA TAHSİLAT ALMAKLA AYNI ANAHTARDADIR (`yetkiler().gunuKapatma`): kurye
//     görünümünde satır DOKUNULABİLİR DEĞİLDİR — pasif değil, dokunma yüzeyi HİÇ YOKTUR.
//  2. ONAY ADIMI ZORUNLUDUR: satır kaydırılan bir listenin ortasında duruyor ve iptalin iptali
//     yoktur (append-only). Vazgeçilirse HİÇBİR kayıt yazılmaz.
//  3. İptalli satır SOLGUN + ÜSTÜ ÇİZİLİ çizilir. Solgunluk tek başına yetmez: solgun bir para
//     rakamı "ikincil bilgi" diye de okunabilir ve bayi onu toplama katardı.
//  4. Sayaç ile toplam AYNI kümeyi sayar — "2 tahsilat" derken altında tek tahsilatın tutarını
//     göstermek, bayiye hangisinin doğru olduğunu soramayacağı iki rakam vermektir.
//  5. İptalli satır TEKRAR iptal edilemez (dokunma yüzeyi kalkar): ikinci iptal parayı ikinci kez
//     geri verirdi.
//
// KASA YENİDEN TASARIMI (2026-12-12): ara tahsilatlar artık kuryenin kapsamında "Para
// hareketleri" satırından açılan DÖKÜMDE listelenir; kararların beşi de orada geçerlidir.
//
// ⚠️ İŞARET CHEVRON DEĞİL `ban`: chevron "burada bir DÖKÜM var" der (ödeme türü satırları tam
// olarak öyle çalışıyor). Buradaki dokunuş bir DÜZELTME başlatıyor; chevron koymak bayiyi detay
// sanıp dokunduğu yerde "iptal edilsin mi?" diyaloğuyla karşılaştırırdı.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/cash_handover_repository.dart';
import 'package:sipario/screens/kasa/day_end_screen.dart';
import 'package:sipario/screens/kasa/kasa_hareketleri.dart' show KasaSatiri;
import 'package:sipario/theme/components/atoms.dart';

import '../support/ara_tahsilat_yardimcilari.dart';
import '../support/ekran_yardimcilari.dart';

void main() {
  /// Emre 90,00 ₺ topladı; patron 40,00 + 20,00 iki ara tahsilat aldı. Dönen id'ler sırayla
  /// birinci ve ikinci tahsilattır.
  ///
  /// İKİ TAHSİLAT, çünkü tek tahsilatlı kurulumda "iptal toplamdan düşer" iddiası 0'a karşı
  /// ölçülür ve 0 her hatayı yutar.
  Future<(String, String)> ikiTahsilat(WidgetTester tester, AppDatabase db) =>
      tester.runAsync(() async {
        await kuryeEkle(db, id: 'k1', ad: 'Emre');
        await nakitTeslim(db, kuryeId: 'k1', tutarKurus: 9000);
        final devirler = CashHandoverRepository(db);
        final birinci = await devirler.araTahsilat(fromUserId: 'k1', countedCashKurus: 4000);
        final ikinci = await devirler.araTahsilat(fromUserId: 'k1', countedCashKurus: 2000);
        return (birinci, ikinci);
      }).then((v) => v!);

  /// Onay diyaloğunun açılma/kapanma animasyonunu bitirir.
  ///
  /// `akislariBekle` tek başına YETMEZ: süresiz `pump()` sahte saati İLERLETMİYOR. Rota
  /// animasyonu 0'da kalırsa diyaloğun düğmeleri ağaçta olsalar bile dokunulamaz.
  Future<void> diyalogAnimasyonu(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await akislariBekle(tester);
  }

  /// Ekranı açar; [kurye] değilse patron Emre'nin kapsamına geçer (ara tahsilat orada listelenir).
  Future<void> ekraniAc(WidgetTester tester, AppDatabase db, {bool kurye = false}) async {
    await ekranaKoy(
      tester,
      kurye
          ? DayEndScreen(db: db, rol: 'kurye', kullaniciId: 'k1')
          : DayEndScreen(db: db, rol: 'patron', kullaniciId: 'p1'),
    );
    if (!kurye) await kapsamaGec(tester, 'Emre');
  }

  /// "Para hareketleri"ndeki "Ara tahsilatlar" satırından dökümü açar.
  Future<void> dokumAc(WidgetTester tester) async {
    await dokun(tester, find.text('Ara tahsilatlar').first);
    await sheetAnimasyonu(tester);
  }

  /// Dökümde [tutar] kuruşu gösteren ara tahsilat satırı.
  Finder satir(int tutar) => find.byWidgetPredicate(
        (w) => w is KasaSatiri && w.tutar == sipPara(tutar),
        description: 'ara tahsilat satırı ${sipPara(tutar)}',
      );

  Text tutarYazisi(WidgetTester tester, int tutar) => tester.widget<Text>(
        find.descendant(of: satir(tutar), matching: find.text(sipPara(tutar))),
      );

  group('İptalli satır ekranda', () {
    testWidgets('"iptal edildi" yazar, üstü çizili çizilir, toplam ve sayaç DÜŞER',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final (birinci, _) = await ikiTahsilat(tester, db);
      await tester.runAsync(
          () => CashHandoverRepository(db).araTahsilatIptal(handoverId: birinci));

      await ekraniAc(tester, db);
      // SAYAÇ İPTALLİYİ SAYMAZ.
      expect(find.text('1 kez kasaya verildi'), findsOneWidget);
      await dokumAc(tester);

      // Satır DURUYOR (silinmedi) ve iptalli olduğunu SÖYLÜYOR.
      expect(satir(4000), findsOneWidget, reason: 'kanıt görünür kalır');
      expect(find.text('iptal edildi'), findsOneWidget);

      // FARK METNİ YERİNİ "iptal edildi"ye BIRAKIR: geri alınmış bir tahsilatın yanında
      // "kuryede kalan" cümlesi yanlıştır — o paranın TAMAMI kuryeye geri döndü.
      expect(find.textContaining('Kuryede kalan ${sipPara(5000)}'), findsNothing);
      expect(find.textContaining('Kuryede kalan ${sipPara(3000)}'), findsOneWidget,
          reason: 'ayakta duran ikinci tahsilatın farkı yerinde kalır');

      // SOLGUNLUK TEK BAŞINA YETMEZ — üstü çizili tutar "bu rakam toplamın içinde değil" der.
      expect(tutarYazisi(tester, 4000).style?.decoration, TextDecoration.lineThrough);
      expect(tutarYazisi(tester, 2000).style?.decoration, isNot(TextDecoration.lineThrough),
          reason: 'iptalsiz satır normal çizilir');

      // SAYAÇ VE TOPLAM AYNI KÜMEYİ SAYAR.
      expect(find.text('1 kayıt, toplam ${sipPara(2000)}'), findsOneWidget,
          reason: 'iptal edilen 40 ₺ toplamdan düştü');

      await kapat(tester);
    });

    testWidgets('İPTALLİ satır TEKRAR iptal edilemez — dokunma yüzeyi kalkar', (tester) async {
      // İkinci bir iptal parayı ikinci kez geri verirdi.
      final db = AppDatabase(NativeDatabase.memory());
      final (birinci, _) = await ikiTahsilat(tester, db);
      await tester.runAsync(
          () => CashHandoverRepository(db).araTahsilatIptal(handoverId: birinci));

      await ekraniAc(tester, db);
      await dokumAc(tester);

      expect(tester.widget<KasaSatiri>(satir(4000)).onTap, isNull);
      expect(tester.widget<KasaSatiri>(satir(2000)).onTap, isNotNull,
          reason: 'duran tahsilat hâlâ iptal edilebilir');

      await kapat(tester);
    });
  });

  group('Yetki kapısı — iptali yalnız yönetici yapar', () {
    testWidgets('PATRON satırı dokunulabilir görür ve işaret `ban`dır', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await ikiTahsilat(tester, db);

      await ekraniAc(tester, db);
      await dokumAc(tester);

      final s = tester.widget<KasaSatiri>(satir(4000));
      expect(s.onTap, isNotNull);
      // İşaret ARKASINDAKİ DAVRANIŞIN karşılığı olmak zorunda: chevron "detay açılır" der.
      // `ban` bilinçli olarak `trash` DEĞİL — bu ekranda hiçbir şey silinmiyor.
      expect(s.sagIkon, 'Ban');

      await kapat(tester);
    });

    testWidgets('KURYE görünümünde satıra dokunmak İPTAL AÇMAZ', (tester) async {
      // Ara tahsilatı yalnız yönetici alır (2026-08-13); geri almak da aynı anahtardadır.
      // KAPI PASİF DÜĞME DEĞİL, YOKLUKTUR: `onTap == null` olunca satır `SipDokun`a hiç
      // sarılmıyor, yani dokunulacak bir yüzey kalmıyor.
      final db = AppDatabase(NativeDatabase.memory());
      await ikiTahsilat(tester, db);

      await ekraniAc(tester, db, kurye: true);
      expect(find.text('Emre elinde olması gereken nakit'), findsOneWidget,
          reason: 'ekranın geri kalanı kuryeye AÇIK kalır — kaldırılan yetki, kapatılan ekran değil');
      await dokumAc(tester);
      expect(tester.widget<KasaSatiri>(satir(4000)).onTap, isNull);

      await dokun(tester, satir(4000));
      await diyalogAnimasyonu(tester);

      expect(find.text('Ara tahsilat iptal edilsin mi?'), findsNothing);
      expect(find.text('İptal Et'), findsNothing);
      final satirlar = await tester.runAsync(() => db.select(db.cashHandovers).get());
      expect(satirlar, hasLength(2), reason: 'ters satır yazılmadı');

      await kapat(tester);
    });
  });

  group('Onay adımı', () {
    testWidgets('VAZGEÇİLİRSE hiçbir kayıt yazılmaz', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await ikiTahsilat(tester, db);

      await ekraniAc(tester, db);
      await dokumAc(tester);
      await dokun(tester, satir(4000));
      await diyalogAnimasyonu(tester);

      expect(find.text('Ara tahsilat iptal edilsin mi?'), findsOneWidget);
      // Metin ÜÇ ŞEYİ birden söyler (kurye · saat · tutar): aynı kuryeden gün içinde birden çok
      // tahsilat alınıyor ve "Bu tahsilat iptal edilsin mi?" hangisini sorduğunu söylemezdi.
      expect(find.textContaining('Emre kuryesinden'), findsOneWidget);
      expect(find.textContaining(sipTutar(4000)), findsWidgets);
      // Kullanıcı SİLİNMEDİĞİNİ onay anında öğrenir — sonradan "kaydım gitti mi?" diye sormasın.
      expect(find.textContaining('yine kuryede sayılacak'), findsOneWidget);
      expect(find.text('Vazgeç'), findsOneWidget);

      await dokun(tester, find.text('Vazgeç'));
      await diyalogAnimasyonu(tester);

      final satirlar = await tester.runAsync(() => db.select(db.cashHandovers).get());
      expect(satirlar, hasLength(2), reason: 'vazgeçmek bir para hareketi yazmaz');
      expect(find.text('2 kez kasaya verildi'), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('ONAY VERİLİNCE ters satır yazılır ve ekran kendini günceller', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final (birinci, _) = await ikiTahsilat(tester, db);

      await ekraniAc(tester, db);
      await dokumAc(tester);
      await dokun(tester, satir(4000));
      await diyalogAnimasyonu(tester);

      await dokun(tester, find.text('İptal Et'));
      await akislariBekle(tester, tur: 10);

      // DEFTER: ters satır yazıldı, orijinal SİLİNMEDİ.
      final satirlar = await tester.runAsync(() => db.select(db.cashHandovers).get());
      expect(satirlar, hasLength(3));
      final ters = satirlar!.firstWhere((r) => r.reversesHandoverId != null);
      expect(ters.reversesHandoverId, birinci);
      expect(ters.countedCashKurus, -4000);
      expect(ters.fromUserId, 'k1', reason: 'para kuryenin cebine geri döner');

      // EKRAN: sayaç düştü; döküm satırı yerinde ama artık iptalli.
      expect(find.text('1 kez kasaya verildi'), findsOneWidget);
      await dokumAc(tester);
      expect(tutarYazisi(tester, 4000).style?.decoration, TextDecoration.lineThrough);

      await kapat(tester);
    });
  });
}
