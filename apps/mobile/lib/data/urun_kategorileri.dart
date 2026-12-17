// ÜRÜN KATEGORİLERİ — prototip `CATS` (dilim 8, ENVANTER B.8) + bayinin kendi listesi (2026-12-17).
//
// Kimlik (`su`, `tup`…) senkronda `products.category` olarak taşınır, ad ve ikon ekrandadır.
// Liste `tenant_settings.product_categories`te `[{id, ad}]` olarak durur ve bayinin bütün
// cihazlarına iner; hiç düzenlenmemiş bayi (kolon null) altı yerleşik kategoriyi görür
// ("Tanımlamalar → Ürün kategorileri", kullanıcı isteği 2026-12-17).
//
// Kategorisiz (eski) ürün UYDURULMAZ: bilinmeyen ya da listeden silinmiş kimlik [UrunKategorileri.bul]
// dan null döner ve ürün "Diğer" bölümünde görünür — bayinin gerçekten seçtiği kategoriyle karışmasın.

import 'dart:convert';

import '../theme/components/bicim.dart' show trKucuk;

/// Tek ürün kategorisi. Eşitlik kimliktedir (ad değişse de aynı kategoridir).
class UrunKategorisi {
  const UrunKategorisi(this.kimlik, this.etiket, [this.ikon = 'Tag']);

  static const su = UrunKategorisi('su', 'Su', 'Droplet');
  static const tup = UrunKategorisi('tup', 'Tüp', 'Flame');
  static const icecek = UrunKategorisi('icecek', 'İçecek', 'CupSoda');
  static const gida = UrunKategorisi('gida', 'Gıda', 'Wheat');
  static const temizlik = UrunKategorisi('temizlik', 'Temizlik', 'BrushCleaning');
  static const ekipman = UrunKategorisi('ekipman', 'Ekipman', 'Toolbox');

  /// Yerleşik altı kategori (prototip sırası).
  static const values = [su, tup, icecek, gida, temizlik, ekipman];

  /// Kategorisiz ürünün ikonu.
  static const digerIkon = 'Package';

  /// Senkron kimliği (`products.category`).
  final String kimlik;
  final String etiket;
  final String ikon;

  /// Yerleşik listede kimlikten kategori; bilinmeyen ya da boşsa null. Bayinin listesi için
  /// [UrunKategorileri.bul] kullanılır.
  static UrunKategorisi? coz(String? kimlik) => UrunKategorileri.varsayilan.bul(kimlik);

  @override
  bool operator ==(Object other) => other is UrunKategorisi && other.kimlik == kimlik;

  @override
  int get hashCode => kimlik.hashCode;
}

/// Bayinin ürün kategorisi listesi — değişmez değer nesnesi.
class UrunKategorileri {
  const UrunKategorileri._(this.liste);

  /// Sunucudaki `UrunKategorileri` sınırlarıyla AYNI.
  static const int azamiKategori = 40;
  static const int azamiHane = 30;

  static const UrunKategorileri varsayilan = UrunKategorileri._(UrunKategorisi.values);

  factory UrunKategorileri.coz(String? json) {
    if (json == null || json.trim().isEmpty) return varsayilan;
    final Object? cozulen;
    try {
      cozulen = jsonDecode(json);
    } catch (_) {
      return varsayilan;
    }
    if (cozulen is! List) return varsayilan;
    final liste = <UrunKategorisi>[];
    for (final e in cozulen) {
      if (e is! Map) continue;
      final id = e['id'], ad = e['ad'];
      if (id is! String || ad is! String || ad.trim().isEmpty) continue;
      if (liste.any((k) => k.kimlik == id)) continue;
      liste.add(UrunKategorisi(id, ad.trim(), _yerlesikIkon(id)));
    }
    return liste.isEmpty ? varsayilan : UrunKategorileri._(liste);
  }

  final List<UrunKategorisi> liste;

  /// Kimlikten kategori; listede yoksa ya da boşsa null ("Diğer").
  UrunKategorisi? bul(String? kimlik) {
    if (kimlik == null || kimlik.isEmpty) return null;
    for (final k in liste) {
      if (k.kimlik == kimlik) return k;
    }
    return null;
  }

  /// Son kategori silinemez: boş liste sunucuda null'a iner ve yerleşik liste geri gelirdi.
  bool get silinebilir => liste.length > 1;

  /// [ad] eklenemiyorsa kullanıcıya gösterilecek gerekçe, eklenebiliyorsa null.
  String? eklemeHatasi(String ad) {
    final temiz = ad.trim();
    if (temiz.isEmpty) return 'Kategori adı yazın';
    if (temiz.length > azamiHane) return 'Kategori adı en çok $azamiHane karakter olabilir';
    if (liste.length >= azamiKategori) return 'En çok $azamiKategori kategori eklenebilir';
    final anahtar = trKucuk(temiz);
    if (liste.any((k) => trKucuk(k.etiket) == anahtar)) return 'Bu kategori zaten var';
    return null;
  }

  UrunKategorileri ile(String ad) {
    final temiz = ad.trim();
    final kimlik = kimlikUret(temiz, {for (final k in liste) k.kimlik});
    return UrunKategorileri._([...liste, UrunKategorisi(kimlik, temiz, _yerlesikIkon(kimlik))]);
  }

  UrunKategorileri haric(String kimlik) =>
      UrunKategorileri._([for (final k in liste) if (k.kimlik != kimlik) k]);

  String yaz() => jsonEncode([for (final k in liste) {'id': k.kimlik, 'ad': k.etiket}]);

  /// Addan sunucu biçiminde (`^[a-z_]{1,20}$`) kimlik üretir; çakışırsa `_b`, `_c`… eklenir.
  static String kimlikUret(String ad, Set<String> mevcut) {
    const tr = {'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u', 'â': 'a', 'î': 'i', 'û': 'u'};
    final kucuk = trKucuk(ad);
    final b = StringBuffer();
    for (final r in kucuk.split('')) {
      final c = tr[r] ?? r;
      b.write(RegExp(r'^[a-z]$').hasMatch(c) ? c : '_');
    }
    var kok = b.toString().replaceAll(RegExp('_+'), '_').replaceAll(RegExp(r'^_|_$'), '');
    if (kok.isEmpty) kok = 'kategori';
    if (kok.length > 20) kok = kok.substring(0, 20);
    if (!mevcut.contains(kok)) return kok;
    for (var i = 1; i < 26; i++) {
      final ek = '_${String.fromCharCode(97 + i)}';
      final aday = (kok.length + ek.length > 20 ? kok.substring(0, 20 - ek.length) : kok) + ek;
      if (!mevcut.contains(aday)) return aday;
    }
    return kok;
  }

  static String _yerlesikIkon(String kimlik) {
    for (final k in UrunKategorisi.values) {
      if (k.kimlik == kimlik) return k.ikon;
    }
    return 'Tag';
  }
}
