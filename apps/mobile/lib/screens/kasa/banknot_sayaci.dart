// BANKNOT SAYACI — prototip `CloseSheet` içindeki "Banknot banknot say" (Kasa yeniden
// tasarımı, 2026-12-12). Her kupürün adedi artırılıp azaltılır, toplam sayılan nakit alanına
// yazılır. Sayaç yalnız bir giriş kolaylığıdır: kayda giden yine alandaki tutardır.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Kupür adetlerini tutar ve toplamı bildirir.
class BanknotSayaci extends StatefulWidget {
  const BanknotSayaci({super.key, required this.onToplam});

  /// Toplam (lira) her değişimde bildirilir.
  final ValueChanged<int> onToplam;

  /// Prototip `DENOMS`.
  static const kupurler = [200, 100, 50, 20, 10, 5, 1];

  @override
  State<BanknotSayaci> createState() => _BanknotSayaciState();
}

class _BanknotSayaciState extends State<BanknotSayaci> {
  final _adet = <int, int>{};

  void _degistir(int kupur, int yeni) {
    setState(() => _adet[kupur] = yeni < 0 ? 0 : yeni);
    widget.onToplam(
      BanknotSayaci.kupurler.fold(0, (a, k) => a + k * (_adet[k] ?? 0)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.br3),
      child: Column(
        children: [
          for (final k in BanknotSayaci.kupurler)
            SizedBox(
              height: 48,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  spacing: 8,
                  children: [
                    Container(
                      width: 64,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: k >= 5 ? t.surface : t.butter.withValues(alpha: .5),
                        borderRadius: const BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Text(k >= 5 ? '₺$k' : '₺1 bozuk',
                          style: SipText.tutar(13, w: 800)),
                    ),
                    Expanded(
                      child: Text(
                        (_adet[k] ?? 0) == 0 ? '' : sipPara((_adet[k] ?? 0) * k * 100),
                        textAlign: TextAlign.right,
                        style: SipText.tutar(12.5, w: 600).copyWith(color: t.muted),
                      ),
                    ),
                    SipIkonButon(
                      ikon: 'Minus',
                      etiket: '$k TL azalt',
                      cap: 36,
                      tur: SipYuvarlakTur.beyaz,
                      onTap: () => _degistir(k, (_adet[k] ?? 0) - 1),
                    ),
                    SizedBox(
                      width: 32,
                      child: Text('${_adet[k] ?? 0}',
                          textAlign: TextAlign.center, style: SipText.tutar(16, w: 800)),
                    ),
                    SipIkonButon(
                      ikon: 'Plus',
                      etiket: '$k TL artır',
                      cap: 36,
                      tur: SipYuvarlakTur.murekkep,
                      onTap: () => _degistir(k, (_adet[k] ?? 0) + 1),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
