// DÜKKÂN KONUMU (kullanıcı isteği 2026-12-15): bayi dükkânının yerini haritadan seçer, adresle
// arayarak bulabilir; seçilen yer sipariş haritasında dükkân işareti olarak çizilir.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/customers/customer_location_picker.dart';
import 'package:sipario/screens/orders/harita_icerigi.dart';
import 'package:sipario/screens/orders/siparis_harita_gorunumu.dart';

import '../support/dukkan_konumu_ortami.dart';
import '../support/siparis_yardimci.dart';

void main() {
  Future<DukkanKonumuOrtami> ac(WidgetTester tester, {bool writable = true}) async {
    genisYuzey(tester);
    final o = DukkanKonumuOrtami();
    await tester.pumpWidget(sipKabuk(o.sayfa(writable: writable)));
    await akisiBekle(tester);
    await akisiBekle(tester);
    await tester.ensureVisible(find.text('Dükkân konumu'));
    await tester.pump();
    return o;
  }

  testWidgets('haritaya dokunup kaydedince konum yazılır, satır Güncelle der', (tester) async {
    final o = await ac(tester);
    expect(find.text('Seç'), findsOneWidget);

    await tester.tap(find.text('Seç'));
    await akisiBekle(tester);
    expect(find.text('Dükkânın yerine dokunun'), findsOneWidget);
    expect(find.text('Haritada bir nokta seçin'), findsOneWidget);

    o.harita.zemineDokun(const HaritaNoktasi(36.8841, 30.7056));
    await tester.pump();
    expect(o.harita.icerik.dukkan, const HaritaNoktasi(36.8841, 30.7056),
        reason: 'pencerenin haritası seçilen yeri dükkân işaretiyle çizer');

    await tester.tap(find.text('Konumu kaydet'));
    await akisiBekle(tester);
    await akisiBekle(tester);

    late ({double lat, double lng})? kayit;
    await tester.runAsync(() async => kayit = await o.konum());
    expect(kayit, (lat: 36.8841, lng: 30.7056));
    expect(find.text('Güncelle'), findsOneWidget);
    expect(find.text('Kayıtlı, siparişler haritasında görünür'), findsOneWidget);

    await ekraniKapat(tester);
  });

  testWidgets('adresle arayınca adaylar çıkar, seçilen aday kaydedilir', (tester) async {
    final o = await ac(tester);
    o.adaylar = const [
      AdresAdayi(metin: 'Sarampol Cad. No:10, Muratpaşa', lat: 36.89, lng: 30.71, kesinlik: 'bina'),
    ];

    await tester.tap(find.text('Seç'));
    await akisiBekle(tester);
    await tester.enterText(
        find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)),
        'Sarampol Cad. 10');
    await tester.tap(find.text('Ara'));
    await akisiBekle(tester);

    expect(o.aramalar, ['Sarampol Cad. 10']);
    await tester.tap(find.text('Sarampol Cad. No:10, Muratpaşa'));
    await tester.pump();
    await tester.tap(find.text('Konumu kaydet'));
    await akisiBekle(tester);

    late ({double lat, double lng})? kayit;
    await tester.runAsync(() async => kayit = await o.konum());
    expect(kayit, (lat: 36.89, lng: 30.71));

    await ekraniKapat(tester);
  });

  testWidgets('salt-okunur kipte pencere açılmaz, sebebini söyler', (tester) async {
    await ac(tester, writable: false);

    await tester.tap(find.text('Seç'));
    await akisiBekle(tester);

    expect(find.text('Dükkânın yerine dokunun'), findsNothing);
    expect(find.text('Aboneliğiniz sona erdiği için ayarlar değiştirilemiyor'), findsOneWidget);

    await ekraniKapat(tester);
  });

  testWidgets('sipariş haritası dükkân işaretini çizer', (tester) async {
    final harita = SahteHaritaTuvali.kur();
    await tester.pumpWidget(sipKabuk(SiparisHaritaGorunumu(
      duraklar: const [],
      onDurak: (_) {},
      dukkan: const HaritaNoktasi(36.88, 30.70),
    )));
    await tester.pump();

    expect(harita.icerik.dukkan, const HaritaNoktasi(36.88, 30.70));
    expect(harita.icerik.kadraj, isNull, reason: 'dükkân kadraja katılmaz');

    await ekraniKapat(tester);
  });
}
