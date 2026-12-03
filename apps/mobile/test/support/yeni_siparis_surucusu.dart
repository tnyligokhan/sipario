// YENİ SİPARİŞ SÜRÜCÜSÜ — prototip `Composer` akışını (dilim 4, 2026-12-03) testlerde tek yerden
// yürütür: müşteri seç, ürün ekle (katalog satırı), adet artır, sepete git, kurye seç, siparişi aç.
//
// NEDEN SINIF: aynı adımlar altı test dosyasında tekrar ediyor; ekran yerleşimi değişince tek yer
// düzelsin (fikstür sınıfı kuralı, CLAUDE.md 2026-08-17).

import 'package:flutter_test/flutter_test.dart';

class YeniSiparisSurucusu {
  YeniSiparisSurucusu(this.tester);

  final WidgetTester tester;

  Future<void> bekle({int ms = 150}) async {
    await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Adım 1'de listeden müşteri seçer (katalog adımına geçer).
  Future<void> musteriSec(String ad) async {
    await tester.tap(find.text(ad).first);
    await bekle();
    await bekle();
  }

  /// Katalogda ürün satırına dokunur (bir adet ekler). Aynı ad birden çok bölümde olabilir.
  Future<void> urunEkle(String ad) async {
    await tester.tap(find.bySemanticsLabel('$ad ekle').last);
    await bekle();
  }

  /// "Sepete git" → "Siparişi kontrol et" penceresi.
  Future<void> sepeteGit() async {
    await tester.tap(find.bySemanticsLabel('Sepete git'));
    await bekle();
    await bekle();
  }

  /// Kontrol penceresinde 2×2 kurye kutusu ("Sonra seçerim", kurye adı, "Ben götürürüm").
  Future<void> kuryeSec(String etiket) async {
    await tester.tap(find.bySemanticsLabel(etiket));
    await bekle();
  }

  /// "Siparişi aç".
  Future<void> siparisiAc() async {
    await tester.tap(find.bySemanticsLabel('Siparişi aç'));
    await bekle(ms: 300);
    await bekle();
  }

  bool get kontrolPenceresiAcik => find.text('Siparişi kontrol et').evaluate().isNotEmpty;
}
