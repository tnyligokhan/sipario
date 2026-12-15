// ÜRÜN KATEGORİLERİ — prototip `CATS` (dilim 8, ENVANTER B.8).
//
// Altı sabit kategori; kimlik (`su`, `tup`…) senkronda `products.category` olarak taşınır, ad ve
// ikon yalnız ekrandadır. Kategorisiz (eski) ürün UYDURULMAZ: prototip bilinmeyeni "Gıda"ya
// düşürür (`catOf`), burada bilinmeyen ya da boş kimlik [UrunKategorisi.coz]dan null döner ve
// ürün "Diğer" bölümünde görünür — bayinin gerçekten seçtiği kategoriyle karışmasın.

/// Ürün kategorisi.
enum UrunKategorisi {
  su('Su', 'Droplet'),
  tup('Tüp', 'Flame'),
  icecek('İçecek', 'CupSoda'),
  gida('Gıda', 'Wheat'),
  temizlik('Temizlik', 'BrushCleaning'),
  ekipman('Ekipman', 'Toolbox');

  const UrunKategorisi(this.etiket, this.ikon);

  final String etiket;
  final String ikon;

  /// Senkron kimliği.
  String get kimlik => name;

  /// Kimlikten kategori; bilinmeyen ya da boşsa null.
  static UrunKategorisi? coz(String? kimlik) {
    for (final k in values) {
      if (k.name == kimlik) return k;
    }
    return null;
  }

  /// Kategorisiz ürünün ikonu.
  static const digerIkon = 'Package';
}
