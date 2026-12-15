import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/repo/team.dart';
import 'package:sipario/theme/components/atoms.dart' show sipTutar;

import '../support/ekran_yardimcilari.dart';
import '../support/kurye_ortami.dart';

/// KURYELER, KURYE SAYFASI ve VARSAYILAN YETKİLER (dilim 8, prototip `CouriersPage`,
/// `CourierPage`, `PermsPage`).
///
/// Rakamların kendisi Kasa'nın kodundan gelir (`kuryeKasaDurumlari`); burada sınanan, o
/// rakamların doğru kurye kartına, doğru kutuya inmesi ve eylemlerin yetkiyle çizilmesidir.
void main() {
  /// Emre: bir açık sipariş elinde, bir nakit teslim (45 ₺). Ali: boşta. Veli: pasif.
  Future<KuryeOrtami> kur(WidgetTester tester) async {
    final o = KuryeOrtami();
    await tester.runAsync(() async {
      await o.kuryeYaz('k1', 'Emre Kaya', telefon: '05324152290');
      await o.kuryeYaz('k2', 'Ali Can');
      await o.kuryeYaz('k3', 'Veli Er', durum: 'disabled');
      await o.elinde('k1');
      await o.teslim(kuryeId: 'k1');
    });
    return o;
  }

  testWidgets('Kuryeler: üç özet, durum çipleri ve kart kutuları', (tester) async {
    final o = await kur(tester);
    await ekranaKoy(tester, o.liste());

    expect(find.text('3 kayıtlı, 2 aktif'), findsOneWidget);
    expect(find.text('1 sahada'), findsOneWidget, reason: 'elinde açık siparişi olan aktif kurye');
    expect(find.text('1 açık sipariş'), findsOneWidget);
    expect(find.text('Sahada, 1 açık'), findsOneWidget);
    expect(find.text('Boşta'), findsOneWidget);
    expect(find.text('Pasif'), findsOneWidget);
    expect(find.text(sipTutar(4500)), findsWidgets, reason: 'Emre\'de kalan nakit ve toplam');
    expect(find.text('Bekliyor'), findsOneWidget, reason: 'nakit var, devir alınmadı');
    expect(find.textContaining('web panelinden açılır'), findsOneWidget);

    await kapat(tester);
  });

  testWidgets('son görülme canlı konum bildiriminden okunur', (tester) async {
    final o = await kur(tester);
    o.sonGorulme({'k2': DateTime.now().toUtc().toIso8601String()}, addTearDown);
    await ekranaKoy(tester, o.liste());

    expect(find.textContaining('son görülme az önce'), findsOneWidget);

    await kapat(tester);
  });

  testWidgets('karta dokununca kurye sayfası: nakit, elindeki ve teslim ettikleri', (tester) async {
    final o = await kur(tester);
    await ekranaKoy(tester, o.liste());

    await dokun(tester, find.text('Emre Kaya'));
    await akislariBekle(tester);

    expect(find.text('Emre'), findsOneWidget, reason: 'başlık kısa ad');
    expect(find.text('Bugünkü nakit'), findsOneWidget);
    expect(find.text('Kuryede'), findsOneWidget);
    expect(find.text('Nakit teslimler'), findsOneWidget);
    expect(find.text('Elindeki siparişler'), findsOneWidget);
    expect(find.text('Bugün teslim ettikleri'), findsOneWidget);
    expect(find.text('Son 7 gün'), findsOneWidget);
    for (final e in ['Ara', 'Düzenle', 'Yetkiler', 'Bir kısmını al', 'Hepsini aldım']) {
      expect(find.text(e), findsOneWidget, reason: '$e çizilir');
    }
    expect(find.text('Kurye raporunu aç'), findsOneWidget);

    await kapat(tester);
  });

  testWidgets('tezgâh hesabında para eylemleri ve kurye raporu çizilmez', (tester) async {
    final o = await kur(tester);
    await ekranaKoy(
      tester,
      o.sayfa('k1', rol: 'operator', yetki: yetkiler(rol: 'operator', atamaHedefiVar: true)),
    );

    expect(find.text('Bugünkü nakit'), findsOneWidget, reason: 'rakam görünür');
    expect(find.text('Bir kısmını al'), findsNothing);
    expect(find.text('Hepsini aldım'), findsNothing);
    expect(find.text('Kurye raporunu aç'), findsNothing);

    await kapat(tester);
  });

  testWidgets('varsayılan yetkiler: dört şablon, etkin olan işaretli, şablon uygulanır',
      (tester) async {
    final o = KuryeOrtami();
    await tester.runAsync(o.ayarSatiri);
    await ekranaKoy(tester, o.varsayilanYetkiler());

    expect(find.text('5/14'), findsOneWidget, reason: 'önerilen varsayılanda beş yetki açık');
    expect(find.text('Çoğu bayi için, 5 yetki'), findsOneWidget);
    expect(find.text('Güvenilir, eski kurye, 13 yetki'), findsOneWidget);
    expect(find.text('Teslim ve tahsilat, 2 yetki'), findsOneWidget);
    expect(find.text('Para almaz, 1 yetki'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Önerilen'))),
      matchesSemantics(isSelected: true, isButton: true, hasSelectedState: true, hasTapAction: true),
    );

    await dokun(tester, find.text('Yalnız teslimat'));

    final satir = await tester.runAsync(o.ayar);
    expect(satir!.courierCanCollect, isFalse, reason: 'yalnız teslimat para almaz');
    expect(satir.courierPhoneMask, isTrue, reason: 'telefon maskesi açık kalır');
    expect(find.text('Yalnız teslimat şablonu uygulandı'), findsOneWidget);

    await kapat(tester);
  });
}
