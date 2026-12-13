// YENİ ARAYÜZ TASARIM SİSTEMİ (dilim 0) — ortak bileşenlerin DAVRANIŞ sözleşmeleri.
// Kaynak: docs/tasarim/sipario-v2.html. Görünüm golden ile (test_golden/) gözle denetlenir;
// burada kilitlenen şey davranıştır: eşikler, pasif hâller, temizle ve mikrofon.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/theme/components/atoms.dart';
import 'package:sipario/theme/components/overlays.dart';

import '../support/tasarim_sahnesi.dart';

void main() {
  group('Kaydırarak onay', () {
    testWidgets('yolun %80\'ini geçen kaydırma onaylar', (tester) async {
      final s = TasarimSahnesi(tester);
      var onay = 0;
      await s.kur(Padding(
        padding: const EdgeInsets.all(20),
        child: SipKaydirOnay(etiket: '₺900 nakit ile teslim et', onOnay: () => onay++),
      ));
      await tester.timedDrag(find.byKey(SipKaydirOnay.dugumAnahtari), const Offset(500, 0),
          const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 400));
      expect(onay, 1);
      await s.kapat();
    });

    testWidgets('eşiğin altında bırakılan düğüm geri döner, onay yok', (tester) async {
      final s = TasarimSahnesi(tester);
      var onay = 0;
      await s.kur(Padding(
        padding: const EdgeInsets.all(20),
        child: SipKaydirOnay(etiket: 'Günü kapat', onOnay: () => onay++),
      ));
      await tester.timedDrag(find.byKey(SipKaydirOnay.dugumAnahtari), const Offset(120, 0),
          const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(onay, 0);
      expect(tester.getTopLeft(find.byKey(SipKaydirOnay.dugumAnahtari)).dx, lessThan(40));
      await s.kapat();
    });

    testWidgets('pasifken eksik olanı söyler ve kaydırılamaz', (tester) async {
      final s = TasarimSahnesi(tester);
      var onay = 0;
      await s.kur(Padding(
        padding: const EdgeInsets.all(20),
        child: SipKaydirOnay(
          etiket: '₺900 nakit ile teslim et',
          ipucu: 'Önce ödeme tipini seçin',
          pasif: true,
          onOnay: () => onay++,
        ),
      ));
      expect(find.text('Önce ödeme tipini seçin'), findsOneWidget);
      expect(find.text('₺900 nakit ile teslim et'), findsNothing);
      await tester.timedDrag(find.byKey(SipKaydirOnay.dugumAnahtari), const Offset(500, 0),
          const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 400));
      expect(onay, 0);
      await s.kapat();
    });

    testWidgets('alt pencerenin alt bölümünde şerit tam genişliktir, düğüm solda başlar',
        (tester) async {
      // Saha hatası (2026-12-13): teslim penceresinde ödeme tipi seçilince şerit düğüm kadar
      // daralıp ortaya oturuyordu; alt bölüm gevşek genişlik verir. Önceki testler şeridi sıkı
      // genişlikli bir Padding içinde kurduğu için görmedi.
      final s = TasarimSahnesi(tester);
      var onay = 0;
      await s.kur(Builder(
        builder: (c) => Center(
          child: SipButon(
            etiket: 'Aç',
            genisle: false,
            onTap: () => sipSheet<void>(
              c,
              baslik: 'Teslim et',
              govde: (_) => const SizedBox(height: 120),
              altBolum: (_) => SipKaydirOnay(etiket: '₺900 al', onOnay: () => onay++),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();

      final ekran = tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final serit = tester.getSize(find.byType(SipKaydirOnay));
      expect(serit.width, greaterThan(ekran * 0.8), reason: 'şerit ortada daralmamalı');
      expect(tester.getTopLeft(find.byKey(SipKaydirOnay.dugumAnahtari)).dx, lessThan(ekran * 0.2),
          reason: 'düğüm solda başlamalı');

      final yol = serit.width - 64;
      await tester.timedDrag(find.byKey(SipKaydirOnay.dugumAnahtari), Offset(yol * 0.9, 0),
          const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 400));
      expect(onay, 1);
      await s.kapat();
    });
  });

  group('Alt pencere', () {
    Future<void> ac(TasarimSahnesi s, WidgetTester tester) async {
      await s.kur(Builder(
        builder: (c) => Center(
          child: SipButon(
            etiket: 'Aç',
            genisle: false,
            onTap: () => sipSheet<void>(
              c,
              baslik: 'Teslim et',
              alt: 'Kuzey Kafe, 6 × Damacana',
              govde: (_) => const SizedBox(height: 200, child: Text('İçerik')),
              altBolum: (_) => const Text('Alt düğme'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();
    }

    testWidgets('başlığın altında açıklama satırı ve sabit alt bölüm çizilir', (tester) async {
      final s = TasarimSahnesi(tester);
      await ac(s, tester);
      expect(find.text('Teslim et'), findsOneWidget);
      expect(find.text('Kuzey Kafe, 6 × Damacana'), findsOneWidget);
      expect(find.text('Alt düğme'), findsOneWidget);
      await s.kapat();
    });

    testWidgets('başlıktan 110 px\'ten fazla aşağı sürükleyince kapanır', (tester) async {
      final s = TasarimSahnesi(tester);
      await ac(s, tester);
      await tester.timedDrag(find.text('Teslim et'), const Offset(0, 140),
          const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(find.text('İçerik'), findsNothing);
      await s.kapat();
    });

    testWidgets('kısa sürükleme pencereyi kapatmaz, yerine döner', (tester) async {
      final s = TasarimSahnesi(tester);
      await ac(s, tester);
      await tester.timedDrag(find.text('Teslim et'), const Offset(0, 60),
          const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(find.text('İçerik'), findsOneWidget);
      await s.kapat();
    });
  });

  group('Yazı alanı', () {
    testWidgets('dolu alanda temizle düğmesi alanı boşaltır', (tester) async {
      final s = TasarimSahnesi(tester);
      final k = TextEditingController(text: 'Ayşe Kaya');
      var bildirilen = '-';
      await s.kur(Padding(
        padding: const EdgeInsets.all(20),
        child: SipInput(controller: k, ipucu: 'Ad soyad', onChanged: (v) => bildirilen = v),
      ));
      await tester.tap(find.bySemanticsLabel('Temizle'));
      await tester.pump();
      expect(k.text, isEmpty);
      expect(bildirilen, '');
      expect(find.bySemanticsLabel('Temizle'), findsNothing);
      await s.kapat();
    });

    testWidgets('mikrofon dikteyi alana yazar (temiz sayfa)', (tester) async {
      final s = TasarimSahnesi(tester);
      final dikte = s.dikteyiSahteyleDegistir();
      final k = TextEditingController(text: 'eski metin');
      await s.kur(Padding(
        padding: const EdgeInsets.all(20),
        child: SipInput(controller: k, ipucu: 'Adres'),
      ));
      await tester.tap(find.bySemanticsLabel('Sesle yaz'));
      await tester.pump();
      expect(dikte.dinlemeSayisi, 1);
      dikte.soyle('Fener Mahallesi 12');
      await tester.pump();
      expect(k.text, 'Fener Mahallesi 12');
      await tester.tap(find.bySemanticsLabel('Dinlemeyi durdur'));
      await tester.pump();
      expect(find.bySemanticsLabel('Sesle yaz'), findsOneWidget);
      await s.kapat();
    });

    testWidgets('parola ve sayısal alanda mikrofon yok', (tester) async {
      final s = TasarimSahnesi(tester);
      await s.kur(const Padding(
        padding: EdgeInsets.all(20),
        child: Column(children: [
          SipInput(ipucu: 'Parola', gizli: true),
          SizedBox(height: 10),
          SipInput(ipucu: 'Tutar', klavye: TextInputType.number),
        ]),
      ));
      expect(find.bySemanticsLabel('Sesle yaz'), findsNothing);
      await s.kapat();
    });

    testWidgets('alan 56 px yüksekliğindedir', (tester) async {
      final s = TasarimSahnesi(tester);
      await s.kur(const Padding(padding: EdgeInsets.all(20), child: SipInput(ipucu: 'Ad')));
      expect(tester.getSize(find.byType(TextField)).height, SipInputOlcu.yukseklik);
      await s.kapat();
    });
  });

  group('Atomlar', () {
    testWidgets('anahtar 52×32 ölçüsündedir', (tester) async {
      final s = TasarimSahnesi(tester);
      await s.kur(const Center(child: SipKnob(acik: true)));
      expect(tester.getSize(find.byType(SipKnob)), const Size(52, 32));
      await s.kapat();
    });

    testWidgets('teslim edilmiş siparişin pili "Teslim edildi" der', (tester) async {
      final s = TasarimSahnesi(tester);
      await s.kur(const Center(child: SipDurumPili(durum: 'delivered')));
      expect(find.text('Teslim edildi'), findsOneWidget);
      await s.kapat();
    });

    testWidgets('süzgeç çipi sayacını gösterir ve dokunuşu iletir', (tester) async {
      final s = TasarimSahnesi(tester);
      var dokunus = 0;
      await s.kur(Center(
        child: SipCip(etiket: 'Açık', secili: true, sayi: 6, onTap: () => dokunus++),
      ));
      expect(find.text('6'), findsOneWidget);
      await tester.tap(find.text('Açık'));
      expect(dokunus, 1);
      await s.kapat();
    });

    testWidgets('hızlı seçim boşken hiçbir şey çizmez, doluyken seçimi iletir', (tester) async {
      final s = TasarimSahnesi(tester);
      String? secilen;
      await s.kur(Column(children: [
        SipSecenekler(secenekler: const [], onSec: (_) {}),
        SipSecenekler(secenekler: const ['Muratpaşa', 'Konyaaltı'], onSec: (v) => secilen = v),
      ]));
      await tester.tap(find.text('Konyaaltı'));
      expect(secilen, 'Konyaaltı');
      await s.kapat();
    });

    testWidgets('gruplu form satırı hatayı etiketin yerine yazar', (tester) async {
      final s = TasarimSahnesi(tester);
      await s.kur(const Padding(
        padding: EdgeInsets.all(20),
        child: SipFormGrubu(baslik: 'Kişi', children: [
          SipFormSatiri(etiket: 'Telefon', hata: 'Bu numara kayıtlı', sesli: false),
        ]),
      ));
      expect(find.text('Bu numara kayıtlı'), findsOneWidget);
      expect(find.text('Telefon'), findsNothing);
      await s.kapat();
    });

    testWidgets('hata toast\'u metni gösterir ve 2,4 sn sonra kaybolur', (tester) async {
      final s = TasarimSahnesi(tester);
      await s.kur(Builder(
        builder: (c) => Center(
          child: SipButon(
            etiket: 'Dene',
            genisle: false,
            onTap: () => SipToast.goster(c, 'İnternet bağlantısı kurulamadı', hata: true),
          ),
        ),
      ));
      await tester.tap(find.text('Dene'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('İnternet bağlantısı kurulamadı'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2400));
      expect(find.text('İnternet bağlantısı kurulamadı'), findsNothing);
      await s.kapat();
    });
  });
}
