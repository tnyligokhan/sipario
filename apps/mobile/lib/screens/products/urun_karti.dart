// ÜRÜN IZGARASI — prototip ProductsPage kartı ve süzgeci (dilim 8, 2026-12-15).
//
// [UrunSuzgeci] saf mantıktır (ekransız sınanır): arama (ad ya da barkod), kategori çipi,
// "Satışta değil" çipi ve kategoriye göre bölümleme. [UrunKarti] ızgaranın tek hücresidir.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/urun_kategorileri.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Türkçe duyarlı küçültme (arama için).
String urunAramaKatla(String s) =>
    s.trim().replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

/// Seçili çip: tümü, bir kategori, kategorisizler ya da satışta olmayanlar.
sealed class UrunCipi {
  const UrunCipi();
}

class TumUrunler extends UrunCipi {
  const TumUrunler();
}

class KategoriCipi extends UrunCipi {
  const KategoriCipi(this.kategori);

  /// null = kategorisiz ("Diğer").
  final UrunKategorisi? kategori;

  @override
  bool operator ==(Object other) => other is KategoriCipi && other.kategori == kategori;

  @override
  int get hashCode => kategori.hashCode;
}

class SatistaOlmayanlar extends UrunCipi {
  const SatistaOlmayanlar();
}

/// Izgaranın bir bölümü; [kategori] null ve [baslikli] true ise "Diğer".
typedef UrunBolumu = ({UrunKategorisi? kategori, bool baslikli, List<Product> urunler});

/// Ürün listesini çip ve aramaya göre süzer, bölümlere ayırır.
class UrunSuzgeci {
  UrunSuzgeci(this.hepsi, {this.kategoriler = UrunKategorileri.varsayilan});

  final List<Product> hepsi;

  /// Bayinin kategori listesi (2026-12-17); bölümler bu sırayla dizilir.
  final UrunKategorileri kategoriler;

  UrunKategorisi? _kat(Product p) => kategoriler.bul(p.category);

  /// Kategori → ürün sayısı (kategorisizler null anahtarında).
  Map<UrunKategorisi?, int> get kategoriSayilari {
    final m = <UrunKategorisi?, int>{};
    for (final p in hepsi) {
      m[_kat(p)] = (m[_kat(p)] ?? 0) + 1;
    }
    return m;
  }

  int get satistaOlmayan => hepsi.where((p) => !p.isActive).length;

  List<UrunBolumu> bolumler(UrunCipi cip, String arama) {
    var liste = switch (cip) {
      TumUrunler() => hepsi,
      KategoriCipi(:final kategori) => hepsi.where((p) => _kat(p) == kategori).toList(),
      SatistaOlmayanlar() => hepsi.where((p) => !p.isActive).toList(),
    };
    final q = urunAramaKatla(arama);
    if (q.isNotEmpty) {
      liste = liste
          .where((p) =>
              urunAramaKatla(p.name).contains(q) || (p.barcode ?? '').contains(arama.trim()))
          .toList();
    }
    if (liste.isEmpty) return const [];
    // Bölümleme yalnız "Tümü" + boş aramada (prototip); kategorisizler en sonda "Diğer".
    if (cip is! TumUrunler || q.isNotEmpty) {
      return [(kategori: null, baslikli: false, urunler: liste)];
    }
    final bolumler = <UrunBolumu>[
      for (final k in kategoriler.liste)
        if (liste.where((p) => _kat(p) == k).toList() case final ps when ps.isNotEmpty)
          (kategori: k, baslikli: true, urunler: ps),
    ];
    final digerleri = liste.where((p) => _kat(p) == null).toList();
    if (digerleri.isNotEmpty) {
      // Tek bölümse başlık gereksiz: güncellemeden sonra bütün eski ürünler kategorisizdir.
      bolumler.add((kategori: null, baslikli: bolumler.isNotEmpty, urunler: digerleri));
    }
    return bolumler;
  }
}

/// Kategorinin ikon dairesi rengi. Prototipte bütün kategoriler aynı tondadır (`CATS` hepsi
/// `sky`); kategoriyi renk değil ikon ayırır.
Color urunKategoriTonu(SipTokens t, UrunKategorisi? k) => k == null ? t.line : t.ton;

/// Izgara hücresi: ikon dairesi, rozet ("Satışta değil" / "N satıldı"), ad, fiyat, barkod işareti.
class UrunKarti extends StatelessWidget {
  const UrunKarti({
    super.key,
    required this.urun,
    required this.satilan,
    required this.onTap,
    this.kategoriler = UrunKategorileri.varsayilan,
  });

  final Product urun;
  final UrunKategorileri kategoriler;
  final int satilan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final aktif = urun.isActive;
    final kat = kategoriler.bul(urun.category);
    return Semantics(
      button: true,
      label: '${urun.name}, ${sipPara(urun.unitPriceKurus)}, düzenle',
      excludeSemantics: true,
      child: SipDokun(
        onTap: onTap,
        zemin: aktif ? t.surface : t.surface2,
        radius: const BorderRadius.all(Radius.circular(24)),
        golge: aktif && !t.koyu ? SipGolge.soft : null,
        kenarlik: aktif ? null : Border.all(color: t.line),
        olcekle: true,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: aktif ? urunKategoriTonu(t, kat) : t.line,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SipIcon(kat?.ikon ?? UrunKategorisi.digerIkon,
                        boyut: 16, renk: aktif ? t.ink : t.faint),
                  ),
                ),
                const Spacer(),
                if (!aktif)
                  _Rozet(metin: 'Satışta değil', zemin: t.surface, renk: t.muted)
                else if (satilan > 0)
                  _Rozet(
                    metin: '$satilan satıldı',
                    zemin: t.butter.withValues(alpha: .7),
                    renk: t.butterInk,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              urun.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SipText.metin(14, w: 700, h: 1.3).copyWith(color: aktif ? t.ink : t.muted),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      sipPara(urun.unitPriceKurus),
                      style: SipText.tutar(18, w: 800)
                          .copyWith(color: aktif ? t.ink : t.muted, letterSpacing: -.4),
                    ),
                  ),
                ),
                if ((urun.barcode ?? '').isNotEmpty)
                  SipIcon('ScanBarcode', boyut: 15, renk: t.faint),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Rozet extends StatelessWidget {
  const _Rozet({required this.metin, required this.zemin, required this.renk});

  final String metin;
  final Color zemin;
  final Color renk;

  @override
  Widget build(BuildContext context) => Container(
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: zemin, borderRadius: SipRadius.brHap),
        child: Text(metin, style: SipText.tutar(10.5, w: 700).copyWith(color: renk)),
      );
}
