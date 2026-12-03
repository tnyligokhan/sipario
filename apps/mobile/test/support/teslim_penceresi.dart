// TESLİM PENCERESİ SÜRÜCÜSÜ — yeni teslim penceresinin (prototip `DeliverSheet`, 2026-12-03)
// adımlarını testlerde tek yerden yürütür: ödeme tipi seç, farklı tutar yaz, iskonto anahtarı,
// kaydırarak onay.
//
// NEDEN SINIF: aynı adımlar beş test dosyasında tekrar ediyor; pencerenin yerleşimi değişince
// bir yer düzeltilsin (fikstür sınıfı kuralı, CLAUDE.md 2026-08-17).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/theme/components/atoms.dart';

class TeslimPenceresi {
  TeslimPenceresi(this.tester);

  final WidgetTester tester;

  static const String iskontoEtiketi = 'Kalanı iskonto yap';

  Future<void> _bekle() async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// "Nakit" · "Kart" · "Havale" · "Veresiye".
  Future<void> odeme(String etiket) async {
    await tester.tap(find.text(etiket).last);
    await _bekle();
  }

  /// "Farklı tutar"a basıp alana [tutar] yazar ("400" ya da "400,50").
  Future<void> farkliTutar(String tutar) async {
    if (find.text('Farklı tutar').evaluate().isNotEmpty) {
      await tester.tap(find.text('Farklı tutar'));
      await _bekle();
    }
    await tester.enterText(find.byType(TextField).last, tutar);
    await _bekle();
  }

  bool get iskontoGorunur => find.text(iskontoEtiketi).evaluate().isNotEmpty;

  Future<void> iskontoAc() async {
    await tester.tap(find.text(iskontoEtiketi));
    await _bekle();
  }

  /// Kaydırma düğümünü sonuna kadar sürükler (onay). Ödeme seçilmemişse hiçbir şey olmaz.
  Future<void> onayla() async {
    await tester.timedDrag(
      find.byKey(SipKaydirOnay.dugumAnahtari),
      const Offset(800, 0),
      const Duration(milliseconds: 400),
    );
    await _bekle();
    await tester.pump(const Duration(milliseconds: 600));
  }

  /// Kaydırma şeridinin metni (ör. "₺400 al, ₺20 borca yaz").
  String? get onayMetni {
    final k = tester.widgetList<SipKaydirOnay>(find.byType(SipKaydirOnay));
    return k.isEmpty ? null : k.first.etiket;
  }
}
