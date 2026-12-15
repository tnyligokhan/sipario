// HESAP SAYFASI (prototip `AccountPage`, dilim 8).
//
// KİLİTLENENLER: kimlik kartı sunucu alanlarından okunur ve uydurmaz; firma kodu kopyalanır;
// kullanım hakkı yalnız patrona ve aylık hak tanımlıysa görünür; mağaza kuralı (abonelik,
// satın alma, fiyat yok); parola yolu role göre söylenir; eşitleme bekleyen sayıyı yazar.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ekran_yardimcilari.dart';
import '../support/hesap_ortami.dart';

void main() {
  late HesapOrtami o;
  setUp(() => o = HesapOrtami());

  testWidgets('kimlik kartı ad, işletme, rol, kullanıcı adı ve firma kodunu yazar', (tester) async {
    await tester.runAsync(() => o.oturum());
    await ekranaKoy(tester, o.sayfa());

    expect(find.text('Hesap ve cihazlar'), findsOneWidget);
    expect(find.text('Hasan Demir'), findsOneWidget);
    expect(find.text('Demir Su'), findsOneWidget);
    expect(find.text('Patron'), findsOneWidget);
    expect(find.text('@hasan'), findsOneWidget);
    expect(find.text('demirsu'), findsOneWidget);
    await kapat(tester);
  });

  testWidgets('firma kodu dokununca panoya kopyalanır', (tester) async {
    String? pano;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform,
        (c) async {
      if (c.method == 'Clipboard.setData') pano = (c.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.runAsync(() => o.oturum());
    await ekranaKoy(tester, o.sayfa());

    await tester.tap(find.text('demirsu'));
    await tester.pump();
    expect(pano, 'demirsu');
    expect(find.text('Firma kodu kopyalandı'), findsOneWidget);
    await kapat(tester);
  });

  testWidgets('hatırlanan kullanıcı adı yoksa kutu çizilmez, kimlik uydurulmaz', (tester) async {
    await tester.runAsync(() => o.oturum(kullanici: null));
    await ekranaKoy(tester, o.sayfa());
    expect(find.text('Kullanıcı adı'), findsNothing);
    expect(find.text('Firma kodu'), findsOneWidget);
    await kapat(tester);
  });

  testWidgets('kullanım hakkı patronda görünür, azalınca uyarır', (tester) async {
    await tester.runAsync(() => o.oturum(kalan: 2, aylik: 50));
    await ekranaKoy(tester, o.sayfa());
    expect(find.text('Oto sıralama'), findsOneWidget);
    expect(find.text('Bu ay 48 kez kullanıldı, ay başında yenilenir'), findsOneWidget);
    expect(find.textContaining('Hakkınız azaldı'), findsOneWidget);
    await kapat(tester);
  });

  testWidgets('kullanım hakkı kuryede ve aylık hak yokken çizilmez', (tester) async {
    await tester.runAsync(() => o.oturum(rol: 'kurye'));
    await ekranaKoy(tester, o.sayfa());
    expect(find.text('Oto sıralama'), findsNothing);
    expect(find.text('Kurye'), findsOneWidget);
    await kapat(tester);

    final p = HesapOrtami();
    await tester.runAsync(() => p.oturum(aylik: 0));
    await ekranaKoy(tester, p.sayfa());
    expect(find.text('Oto sıralama'), findsNothing);
    await kapat(tester);
  });

  testWidgets('mağaza kuralı: abonelik, satın alma ve fiyat yok', (tester) async {
    await tester.runAsync(() => o.oturum());
    await ekranaKoy(tester, o.sayfa());
    for (final yasak in ['Abone', 'Satın al', 'Üye ol', 'Ödeme', 'Fiyat', '₺']) {
      expect(find.textContaining(yasak), findsNothing, reason: yasak);
    }
    await kapat(tester);
  });

  testWidgets('kurye parolayı işletme sahibinden ister', (tester) async {
    await tester.runAsync(() => o.oturum(rol: 'kurye'));
    await ekranaKoy(tester, o.sayfa());
    expect(find.text('Parolanızı işletme sahibi belirler'), findsOneWidget);
    await tester.tap(find.text('Parolayı değiştir'));
    await tester.pump();
    expect(find.text('Parola için işletme sahibine başvurun'), findsOneWidget);
    await kapat(tester);
  });

  testWidgets('patron parola penceresinde web yolunu görür', (tester) async {
    await tester.runAsync(() => o.oturum());
    await ekranaKoy(tester, o.sayfa());
    await tester.tap(find.text('Parolayı değiştir'));
    await sheetAnimasyonu(tester);
    expect(find.text('sipario.com.tr adresini aç'), findsOneWidget);
    await kapat(tester);
  });

  testWidgets('eşitleme bekleyen kaydı sayar, çıkış kabuğa gider', (tester) async {
    await tester.runAsync(() async {
      await o.oturum();
      await o.bekleyenKayit();
    });
    await ekranaKoy(tester, o.sayfa());
    expect(find.text('1 kayıt gönderilmeyi bekliyor'), findsOneWidget);

    await tester.tap(find.text('Eşitleme'));
    await tester.tap(find.text('Bu cihazdan çıkış yap'));
    await tester.pump();
    expect(o.esitlemeSayisi, 1);
    expect(o.cikisSayisi, 1);
    await kapat(tester);
  });
}
