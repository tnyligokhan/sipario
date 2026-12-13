// AŞAĞI ÇEKEREK YENİLE (kullanıcı isteği 2026-07-29).
//
// Yenilemenin ASIL sınavı "gösterge döndü mü" değil, "gerçekten iş yapıldı mı"dır: bir
// `RefreshIndicator` göstergeyi hiçbir şey yapmadan da çevirebilir ve kullanıcıya yapıldı
// yalanını söyler. Bu yüzden testler jestin SONUCUNU sınar (senkron çağrıldı mı, güncelleme
// kontrolü koştu mu), görünümü değil.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/shell/alt_nav.dart';
import 'package:sipario/theme/components/states.dart';

import '../support/kabuk_yardimcilari.dart';

void main() {
  // "Selam", "Sürüm güncel" çipi ve ortalı bento grupları yeni arayüzle (2026-12-03, ENVANTER
  // D.9) kalktı: Bugün ekranı "Merhaba, {ad}" der, sürüm çekmecenin altındadır, kutular prototip
  // gibi sola dayalıdır. Bugün ekranının sözleşmesi `ui_kabuk_ana_test.dart`tadır.

  group('SipGovde — aşağı çekerek yenile', () {
    testWidgets('onYenile verilmezse gösterge HİÇ kurulmaz', (tester) async {
      // Yenilenecek bir şeyi olmayan ekranda dönen gösterge, iş yapıldığı yalanını söyler.
      await ekranaKoy(tester, const SipGovde(children: [Text('içerik')]));
      expect(find.byType(RefreshIndicator), findsNothing);
      await kapat(tester);
    });

    /// RefreshIndicator jesti: çek, sonra göstergenin kendi animasyonunu ilerlet.
    /// `pumpAndSettle` KULLANILMAZ — gösterge kapanırken sonsuz dönen bir animasyon bırakabilir
    /// ve test asılır (bu depoda iskelet parıltısıyla bir kez ödenen ders).
    /// ÇEKME MESAFESİ VİEWPORT'A ORANTILIDIR: `RefreshIndicator` tetiklenmek için görünür
    /// alanın ~%25'i kadar aşırı-kaydırma ister. Test yüzeyi 2400 piksel yüksek olduğu için
    /// 300 piksellik bir çekiş HİÇBİR ŞEY yapmıyordu (ilk denemede tam da bu oldu) — gerçek
    /// telefonda (~800 px) aynı jest yeterlidir.
    Future<void> asagiCek(WidgetTester tester) async {
      await tester.fling(find.byType(ListView), const Offset(0, 1200), 2000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('onYenile verilirse jest ÇAĞIRIR', (tester) async {
      var cagri = 0;
      await ekranaKoy(
        tester,
        SipGovde(
          onYenile: () async => cagri++,
          children: const [SizedBox(height: 400, child: Text('içerik'))],
        ),
      );

      await asagiCek(tester);

      expect(cagri, 1, reason: 'aşağı çekme gerçekten yenileme koşmalı');
      await kapat(tester);
    });

    testWidgets('kısa içerikte de çalışır — jest AlwaysScrollable ile açık', (tester) async {
      // Yenileme en çok BOŞ ekranda gerekiyor (yeni kurulum, senkron gelmemiş cihaz) ve
      // varsayılan fizik orada kaydırmayı tamamen kapatıyor.
      var cagri = 0;
      await ekranaKoy(
        tester,
        SipGovde(onYenile: () async => cagri++, children: const [Text('tek satır')]),
      );

      await asagiCek(tester);

      expect(cagri, 1);
      await kapat(tester);
    });
  });

  group('Sekme sözleşmesi', () {
    test('alt navigasyon dört sekme taşır (yenileme hiçbirini kaldırmadı)', () {
      expect(SipSekme.values, hasLength(4));
    });
  });
}
