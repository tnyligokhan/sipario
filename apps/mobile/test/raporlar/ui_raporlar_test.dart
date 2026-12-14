// RAPORLAR EKRANLARI (dilim 7, prototip `ReportsPage` / `ReportPage`) — merkez kutuları, ortak
// aralık, beş rapor sayfası, paylaşım ve çekmecedeki Raporlar grubu.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/raporlar/rapor_pdf.dart';
import 'package:sipario/screens/raporlar/rapor_sayfasi.dart';
import 'package:sipario/screens/raporlar/raporlar_ekrani.dart';
import 'package:sipario/screens/shell/cekmece.dart';
import 'package:sipario/screens/shell/cekmece_ozeti.dart';
import 'package:sipario/theme/components/atoms.dart' show sipPara;

import '../support/ekran_yardimcilari.dart';
import '../support/rapor_ortami.dart';

/// Merkezi çizen ve geri çağrıları kaydeden sürücü.
class _RaporSurucusu {
  _RaporSurucusu(this.tester, this.o);

  final WidgetTester tester;
  final RaporOrtami o;
  final paylasilan = <RaporBelgesi>[];
  final acilanMusteri = <String>[];
  var giderlerAcildi = 0;
  var borclularAcildi = 0;

  Future<void> merkez({bool kuryeGoster = true}) => ekranaKoy(
    tester,
    RaporlarEkrani(
      db: o.db,
      bugun: o.bugun,
      kuryeGoster: kuryeGoster,
      onGiderler: () => giderlerAcildi++,
      onMusteri: acilanMusteri.add,
      onBorclular: () => borclularAcildi++,
      paylas: (_, b) async => paylasilan.add(b),
    ),
  );

  /// Üstteki sayfanın metnine dokunur. Alttaki sayfa (merkez) ağaçta kaldığı için aynı metin
  /// iki kez bulunabilir; üstteki sayfa ağaçta SONRA kurulur, bu yüzden `last`.
  Future<void> dokun(String metin) async {
    await tester.ensureVisible(find.text(metin).last);
    await tester.pump();
    await tester.tap(find.text(metin).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await akislariBekle(tester);
  }

  Future<void> geri() async {
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await akislariBekle(tester);
  }
}

void main() {
  late RaporOrtami o;

  setUp(() => o = RaporOrtami());

  testWidgets(
    'merkez: koyu satış kutusu ciroyu, kutular aralığın özetini gösterir',
    (tester) async {
      await tester.runAsync(() async {
        await o.kasa.kurye('k1', 'Emre');
        await o.kasa.teslim(
          urun: 'Damacana',
          adet: 2,
          birimKurus: 4500,
          kuryeId: 'k1',
        );
        await o.kasa.teslim(
          urun: 'Bardak',
          adet: 4,
          birimKurus: 500,
          odeme: 'veresiye',
        );
        await o.kasa.gider(1300);
      });
      final s = _RaporSurucusu(tester, o);
      await s.merkez();

      expect(find.text('Raporlar'), findsOneWidget);
      expect(find.textContaining('Satış · '), findsOneWidget);
      expect(find.text(sipPara(11000)), findsOneWidget, reason: 'ciro');
      expect(find.textContaining('2 teslim'), findsOneWidget);
      expect(find.text('Damacana'), findsOneWidget, reason: 'en çok satan');
      expect(find.text('En çok satan · 2 adet'), findsOneWidget);
      expect(find.text('1 teslim'), findsOneWidget, reason: 'kurye kutusu');
      expect(find.text('sipariş veren · 2 yeni'), findsOneWidget);
      expect(find.text('Alacak ${sipPara(2000)} arttı'), findsOneWidget);
      expect(find.text(sipPara(1300)), findsOneWidget, reason: 'gider');
      expect(find.text('Cironun %12\'si'), findsOneWidget);

      await s.dokun('Giderler');
      expect(s.giderlerAcildi, 1);
      await kapat(tester);
    },
  );

  testWidgets('tek kişilik işletmede Kuryeler kutusu çizilmez', (tester) async {
    final s = _RaporSurucusu(tester, o);
    await s.merkez(kuryeGoster: false);
    expect(find.text('Kuryeler'), findsNothing);
    expect(find.text('Giderler'), findsOneWidget);
    expect(find.text('Satış yok'), findsOneWidget);
    await kapat(tester);
  });

  testWidgets('rapor sayfası: aralık sayfada değişir ve merkeze geri döner', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await o.kasa.teslim(birimKurus: 4500);
      await o.geceyeTasi(await o.kasa.teslim(birimKurus: 7000), 1);
    });
    final s = _RaporSurucusu(tester, o);
    await s.merkez();
    expect(find.text(sipPara(11500)), findsOneWidget, reason: '7 gün');

    await s.dokun(sipPara(11500));
    expect(find.text('Satış raporu'), findsOneWidget);
    expect(find.text('Günlük ciro'), findsOneWidget);
    expect(find.text('Ödeme türleri'), findsOneWidget);
    expect(find.textContaining('7 gün'), findsWidgets);

    await s.dokun('Bugün');
    expect(
      find.text('Günlük ciro'),
      findsNothing,
      reason: 'tek günde çubuk yok',
    );
    expect(find.text(sipPara(4500)), findsWidgets);

    await s.geri();
    expect(
      find.textContaining('Satış · Bugün'),
      findsOneWidget,
      reason: 'aralık ortaktır',
    );
    await kapat(tester);
  });

  testWidgets('paylaş düğmesi raporun belgesini paylaşıcıya verir', (
    tester,
  ) async {
    await tester.runAsync(
      () => o.kasa.teslim(urun: 'Şişe su', birimKurus: 2500),
    );
    final s = _RaporSurucusu(tester, o);
    await s.merkez();
    await s.dokun('Şişe su');
    expect(find.text('Ürün raporu'), findsOneWidget);
    expect(find.text('1 adet'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Raporu paylaş'));
    await akislariBekle(tester);
    expect(s.paylasilan.single.tur, RaporTuru.urun);
    expect(s.paylasilan.single.bolumler.last.satirlar.single.$1, 'Şişe su');
    await kapat(tester);
  });

  testWidgets(
    'müşteri raporunda satır müşteriyi, tahsilatta alacak Borçlular\'ı açar',
    (tester) async {
      late String musteri;
      await tester.runAsync(() async {
        await o.kasa.teslim(birimKurus: 6000, odeme: 'veresiye');
        musteri = (await o.db.select(o.db.customers).getSingle()).id;
      });
      final s = _RaporSurucusu(tester, o);
      await s.merkez();

      await s.dokun('Müşteriler');
      expect(find.text('Müşteri raporu'), findsOneWidget);
      expect(find.text('En çok alanlar'), findsOneWidget);
      await s.dokun('1 sipariş');
      expect(s.acilanMusteri, [musteri]);
      await s.geri();

      await s.dokun('Tahsilat');
      expect(find.text('Tahsilat ve veresiye'), findsOneWidget);
      expect(
        find.text('Bu aralıkta alacak ${sipPara(6000)} arttı'),
        findsOneWidget,
      );
      await s.dokun('Bugünkü toplam alacak');
      expect(s.borclularAcildi, 1);
      await kapat(tester);
    },
  );

  testWidgets(
    'kurye raporu kişi başına teslim, nakit ve günlük ortalamayı gösterir',
    (tester) async {
      await tester.runAsync(() async {
        await o.kasa.kurye('k1', 'Emre');
        await o.kasa.teslim(kuryeId: 'k1', birimKurus: 4500);
      });
      final s = _RaporSurucusu(tester, o);
      await s.merkez();
      await s.dokun('Kuryeler');
      expect(find.text('Kurye raporu'), findsOneWidget);
      expect(find.text('Emre'), findsOneWidget);
      expect(find.text('teslimlerin %100'), findsOneWidget);
      expect(find.text('Günlük ort.'), findsOneWidget);
      await kapat(tester);
    },
  );

  group('Çekmece', () {
    Future<List<CekmeceGiris>> ciz(
      WidgetTester tester, {
      required bool gorunur,
      int gider = 0,
    }) async {
      final girisler = <CekmeceGiris>[];
      await ekranaKoy(
        tester,
        Scaffold(
          body: SipCekmece(
            acik: true,
            onKapat: () {},
            isletmeAdi: 'Deneme Su',
            rol: 'patron',
            onGiris: girisler.add,
            ozet: CekmeceOzeti(bugunGiderKurus: gider),
            raporlarGorunur: gorunur,
          ),
        ),
      );
      return girisler;
    }

    testWidgets('patronda Raporlar grubu iki satırla çizilir', (tester) async {
      final girisler = await ciz(tester, gorunur: true, gider: 58000);
      expect(
        find.text('Satış, ürün, kurye, müşteri, tahsilat'),
        findsOneWidget,
      );
      expect(find.text('Bugün ${sipPara(58000)}'), findsOneWidget);
      await tester.tap(find.text('Satış, ürün, kurye, müşteri, tahsilat'));
      await tester.tap(find.text('Bugün ${sipPara(58000)}'));
      expect(girisler, [CekmeceGiris.raporlar, CekmeceGiris.giderler]);
      await kapat(tester);
    });

    testWidgets('yetkisizde grup hiç çizilmez; gider yoksa öyle yazar', (
      tester,
    ) async {
      await ciz(tester, gorunur: false);
      expect(find.text('Satış, ürün, kurye, müşteri, tahsilat'), findsNothing);
      await kapat(tester);
      await ciz(tester, gorunur: true);
      expect(find.text('Bugün gider yok'), findsOneWidget);
      await kapat(tester);
    });
  });
}
