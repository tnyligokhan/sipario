// KURYENİN "SIRAYI DÜZENLE" PENCERESİ — prototip `ArrangeList`.
//
// Kurye kendi açık teslimatlarını sürükleyerek sıralar; "Sırayı kaydet" yeni sırayı sipariş
// listesindeki elle sıralamayla AYNI yoldan yazar (`teslimSirasiniYaz` → `sort_index` olayları).
// Yalnız değişen satırlar yazılır; hiçbir şey değişmediyse olay da doğmaz.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'kurye_verisi.dart';

/// Pencerenin durumu: elde tutulan sıra ve onu değiştiren tek işlem.
class TeslimSirasi extends ChangeNotifier {
  TeslimSirasi(List<KuryeTeslimati> ilk) : _sira = List.of(ilk);

  final List<KuryeTeslimati> _sira;

  List<KuryeTeslimati> get sira => List.unmodifiable(_sira);

  /// `ReorderableListView` sözleşmesi: [yeni], öğe çıkarılmadan önceki dizine göredir.
  void tasi(int eski, int yeni) {
    final hedef = yeni > eski ? yeni - 1 : yeni;
    if (hedef == eski) return;
    _sira.insert(hedef, _sira.removeAt(eski));
    notifyListeners();
  }
}

/// Pencereyi açar; kaydedilirse true döner.
Future<bool> teslimSirasiPenceresiAc(
  BuildContext context, {
  required AppDatabase db,
  required List<KuryeTeslimati> acik,
}) async {
  final durum = TeslimSirasi(acik);
  final sonuc = await sipSheet<bool>(
    context,
    baslik: 'Teslim sırası',
    alt: 'Basılı tutup sürükleyerek sırala',
    govde: (_) => _SiraListesi(durum: durum),
    altBolum: (ctx) => SipButon(
      etiket: 'Sırayı kaydet',
      ikon: 'Check',
      yukseklik: SipButonBoy.buyuk,
      onTap: () async {
        await teslimSirasiniYaz(db, durum.sira);
        if (ctx.mounted) Navigator.of(ctx).pop(true);
      },
    ),
  );
  durum.dispose();
  if (sonuc == true && context.mounted) SipToast.goster(context, 'Teslim sırası kaydedildi');
  return sonuc == true;
}

class _SiraListesi extends StatelessWidget {
  const _SiraListesi({required this.durum});

  final TeslimSirasi durum;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ListenableBuilder(
      listenable: durum,
      builder: (context, _) {
        final sira = durum.sira;
        return ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: sira.length,
          onReorder: durum.tasi,
          itemBuilder: (context, i) {
            final s = sira[i];
            return ReorderableDelayedDragStartListener(
              key: ValueKey(s.id),
              index: i,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: SipSpace.x3, vertical: 12),
                decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.br18),
                child: Row(
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text('${i + 1}', style: SipText.tutar(14, w: 800).copyWith(color: t.ink)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.musteriAd,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SipText.metin(15, w: 700).copyWith(color: t.ink),
                          ),
                          if (s.adres != null)
                            Text(
                              s.adres!.metin,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SipText.metin(12.5).copyWith(color: t.muted),
                            ),
                        ],
                      ),
                    ),
                    ReorderableDragStartListener(
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: SipIcon('GripVertical', boyut: 18, renk: t.muted),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
