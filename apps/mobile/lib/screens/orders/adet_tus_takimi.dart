// ADET TUŞ TAKIMI — prototip `Keypad` (dilim 4, 2026-12-03).
//
// Ürün adı başlık; büyük sayı "24 adet"; 5 · 10 · 12 · 24 kısayolları; 3×4 tuş (1–9, C, 0, sil).
// Alt düğme "24 adet · ₺2.640", sıfırda kırmızı "Sepetten çıkar". En fazla 4 hane.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Tuş takımı durumu — gövde ve alt düğme aynı nesneyi dinler.
class AdetGirdisi extends ValueNotifier<String> {
  AdetGirdisi(int baslangic) : super(baslangic > 0 ? '$baslangic' : '');

  int get adet => int.tryParse(value) ?? 0;

  void bas(String rakam) {
    final yeni = (value + rakam).replaceFirst(RegExp('^0+'), '');
    value = yeni.length > 4 ? yeni.substring(0, 4) : yeni;
  }

  void sil() => value = value.isEmpty ? '' : value.substring(0, value.length - 1);
  void temizle() => value = '';
  void yaz(int n) => value = '$n';
}

/// Seçilen adet; kapatılırsa null. 0 = sepetten çıkar.
Future<int?> adetTusTakimiAc(
  BuildContext context, {
  required String ad,
  required int birimFiyatKurus,
  required int mevcut,
}) {
  final girdi = AdetGirdisi(mevcut);
  return sipSheet<int>(
    context,
    baslik: ad,
    govde: (ctx) => ValueListenableBuilder<String>(
      valueListenable: girdi,
      builder: (ctx, _, _) => _Govde(girdi: girdi),
    ),
    altBolum: (ctx) => ValueListenableBuilder<String>(
      valueListenable: girdi,
      builder: (ctx, _, _) {
        final n = girdi.adet;
        return SipButon(
          etiket: n > 0 ? '$n adet · ${sipPara(n * birimFiyatKurus)}' : 'Sepetten çıkar',
          tur: n > 0 ? SipButonTuru.birincil : SipButonTuru.mercan,
          yukseklik: SipButonBoy.buyuk,
          onTap: () => Navigator.of(ctx).pop(n),
        );
      },
    ),
  );
}

class _Govde extends StatelessWidget {
  const _Govde({required this.girdi});

  final AdetGirdisi girdi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    const tuslar = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'C', '0', 'sil'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: t.bg,
            borderRadius: const BorderRadius.all(Radius.circular(28)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                girdi.value.isEmpty ? '0' : girdi.value,
                style: SipText.tutar(56, w: 800).copyWith(color: t.ink, height: 1),
              ),
              const SizedBox(width: 8),
              Text('adet', style: SipText.metin(16, w: 700).copyWith(color: t.muted)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (i, n) in [5, 10, 12, 24].indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              SipCip(etiket: '$n', secili: girdi.adet == n, onTap: () => girdi.yaz(n)),
            ],
          ],
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.1,
          children: [
            for (final k in tuslar)
              Semantics(
                button: true,
                label: k == 'sil' ? 'Sil' : (k == 'C' ? 'Temizle' : k),
                excludeSemantics: true,
                child: SipDokun(
                  onTap: () =>
                      k == 'sil' ? girdi.sil() : (k == 'C' ? girdi.temizle() : girdi.bas(k)),
                  zemin: k == 'sil' || k == 'C' ? t.ink.withValues(alpha: 0.06) : t.bg,
                  radius: const BorderRadius.all(Radius.circular(22)),
                  olcekle: true,
                  child: Center(
                    child: k == 'sil'
                        ? SipIcon('Delete', boyut: 22, renk: t.muted)
                        : Text(
                            k,
                            style: SipText.tutar(
                              22,
                              w: 800,
                            ).copyWith(color: k == 'C' ? t.muted : t.ink),
                          ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
