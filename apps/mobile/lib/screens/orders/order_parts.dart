// Sipariş ekranlarının PAYLAŞILAN parçaları — yeni sipariş (`.ys-*`), sipariş detayı (`.sd-*`,
// `.sdx-*`) ve düzenleme sheet'i aynı kart/satır/toplam dilini kullanıyor; tek yerde duruyorlar.
// Kaynak: Sipario.html 259–331 + s-siparisler.jsx.

import 'package:flutter/material.dart';

import '../../data/satir_iskontosu.dart';
import '../../data/urun_secenekleri.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

// Detay/özet kartı ve serbest satır sheet'i ayrı dosyada (500 satır sınırı); çağıranlar tek
// `order_parts.dart` import'uyla ikisine de erişsin. Satır notu da öyle: rozet + normalleştirme
// + girme sheet'i `satir_notu.dart`ta birlikte durur.
//
// Sepet satırı (`.ys-satir`) ve alt toplam çubuğu (`.ys-alt`) de aynı gerekçeyle ayrıldı: bu dosya
// 582 satıra çıkmıştı. İkisi de kendi içinde kapalı parçalar — burada kalanlarla (taslak satır,
// adım göstergesi, ekleme düğmesi, boş durum) tek bir sembol paylaşmıyorlardı.
export 'order_sd_parts.dart';
export 'order_sepet_satiri.dart';
export 'satir_notu.dart';

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Taslak satır — henüz kaydedilmemiş sipariş kalemi
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Sipariş satırı taslağı. Kaydedildiğinde `LineInput`'a çevrilir.
/// SERBEST satır = katalog dışı tek seferlik iş → [productId] null, [qty] 1; kaydedilirken
/// `OrderLines.isCustom = true` yazılır (sözleşme — bayrak açık, çünkü silinmiş ürünün satırı da
/// null productId taşır ve o serbest satır DEĞİLDİR).
class LineDraft {
  LineDraft({
    this.productId,
    required this.name,
    required this.unitPriceKurus,
    this.qty = 1,
    this.unit,
    this.note,
    this.secim = const SecenekSecimi(),
    this.iskonto = SatirIskontosu.yok,
  });

  final String? productId;
  final String name;

  /// Taban fiyat. Değişebilir: sepet doluyken müşteri değiştirilirse özel fiyat yeniden uygulanır.
  int unitPriceKurus;

  /// Ürün birimi ("adet"/"koli"/"kg") — satırda saklanır (o anki gerçek). Serbest satırda null.
  final String? unit;

  int qty;

  /// SATIR NOTU — "buzlu olsun", "kapıya bırak" (kullanıcı isteği 2026-08-11).
  ///
  /// Sipariş notundan AYRIDIR ve onun yerine geçmez: sipariş notu teslimatın tamamına dairdir
  /// (kapı kodu, saat), satır notu tek KALEME dairdir. İkisini tek alanda toplamak, üç kalemli
  /// bir siparişte "buzlu olsun"un hangi kaleme ait olduğunu okuyana tahmin ettirirdi.
  ///
  /// BOŞ METİN null'a düşürülür (`notuNormalle`): "" ile null iki ayrı durum değildir ve
  /// sepette boş bir not rozeti çizdirirdi.
  String? note;

  /// SEÇENEK SEÇİMİ — "soğansız, ekstra peynirli" (kullanıcı isteği 2026-08-18).
  ///
  /// SATIRIN KİMLİĞİNİN PARÇASIDIR: aynı üründen "soğanlı" ve "soğansız" iki dürüm AYRI iki
  /// sepet satırıdır ve birleştirilemez (bkz. [ayniKalem]).
  SecenekSecimi secim;

  bool get notVar => (note ?? '').trim().isNotEmpty;

  bool get serbest => productId == null;

  /// Sepette ve toplamda kullanılan BİRİM fiyat: katalog fiyatı + eklenen ekstralar.
  /// `LineInput.birimFiyat` ile AYNI formül — sepetin gösterdiği tutar ile kaydedilen tutarın
  /// ayrışmaması için ikisi de aynı kuralı uygular.
  int get birimFiyat => unitPriceKurus + secim.ekTutarKurus;

  /// SATIR İSKONTOSU (saha, 2026-11-05). Yüzde olarak girildiyse adet değişince kendini günceller.
  SatirIskontosu iskonto;

  int get brutKurus => birimFiyat * qty;

  int get iskontoKurus => iskonto.kurus(brutKurus);

  /// Sepette ve özette yazılan satır tutarı; kaydedilen `LineInput.satirToplami` ile AYNI.
  int get netKurus => brutKurus - iskontoKurus;

  /// CSS `.ys-birim` / `.sd-birim` — sepet satırının alt yazısı.
  String get birimEtiketi => serbest ? 'tek seferlik' : (unit ?? 'adet');

  /// Sepette satırın altında görünen seçim özeti; seçim yoksa boş.
  String get secimOzeti => secim.ozet();

  /// Bu taslak, [urunId] + [digerSecim] ikilisiyle AYNI kalem mi?
  ///
  /// ⚠️ ADET BİRLEŞTİRME BUNA BAKAR. Yalnız `productId`ye bakan bir birleştirme, "1 soğanlı +
  /// 1 soğansız dürüm" isteğini "2 soğansız dürüm"e çevirirdi — müşterinin siparişini sessizce
  /// değiştirmek, hiç kaydetmemekten kötüdür.
  bool ayniKalem(String? urunId, SecenekSecimi digerSecim) =>
      productId == urunId &&
      secim.ozet() == digerSecim.ozet() &&
      secim.ekTutarKurus == digerSecim.ekTutarKurus;
}

/// Taslak satırların toplamı (int kuruş — kayan nokta YOK). Ekstralar birim fiyata dahildir.
int toplamKurus(List<LineDraft> lines) =>
    lines.fold<int>(0, (s, l) => s + l.netKurus);


// ═══════════════════════════════════════════════════════════════════════════════════════════
// Adım göstergesi — CSS `.ys-adimlar`
// ═══════════════════════════════════════════════════════════════════════════════════════════

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Kesik çizgili ekleme düğmesi + boş durum — CSS `.ys-ekle`, `.ys-bos`
// ═══════════════════════════════════════════════════════════════════════════════════════════

class YsEkleDugmesi extends StatelessWidget {
  const YsEkleDugmesi({super.key, required this.etiket, required this.onTap, this.ikon});

  final String etiket;
  final VoidCallback? onTap;
  final String? ikon;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.only(top: SipSpace.sm),
      child: SipDokun(
        onTap: onTap,
        basiliZemin: t.accentSoft,
        radius: SipRadius.br2,
        kenarlik: Border.all(color: t.line2, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (ikon != null) ...[
              SipIcon(ikon!, boyut: 20, kalinlik: 2.3, renk: t.accent),
              const SizedBox(width: SipSpace.md),
            ],
            Flexible(
              child: Text(etiket,
                  style: SipText.metin(13.5, w: 700).copyWith(color: t.accent),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
