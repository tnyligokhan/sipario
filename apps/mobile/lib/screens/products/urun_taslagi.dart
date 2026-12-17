// ÜRÜN TASLAĞI — ürün penceresinin durumu ve kuralları (dilim 8, prototip ProductSheet).
//
// Pencerenin gövdesi (alanlar) ile alt bölümü (kaydet düğmesi / silme onayı) aynı taslağı
// dinler: düğmenin metni formun durumunu söyler ("Ürün adını girin", "Bu adla ürün var",
// "Değişiklik yok", "Ürünü ekle") ve hazır olmayan form kaydedilemez — prototipin dili budur,
// hatayı dokunduktan sonra değil yazarken gösterir.
//
// Fiyat kuruş kabul eder ("45,50"): prototip yalnız tam lira alır ama para kırmızı çizgisi
// sessiz yuvarlamayı yasaklar (eski formun kuralı korunur).

import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../../data/app_database.dart';
import '../../data/urun_kategorileri.dart';
import '../../data/urun_secenekleri.dart';
import '../../repo/product_repository.dart';
import '../../repo/tenant_settings_repository.dart';
import 'birimler.dart';

/// Türkçe duyarlı küçültme (aynı ad denetimi için).
String _katla(String s) =>
    s.trim().replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

/// Ürün penceresinin durumu.
class UrunTaslagi extends ChangeNotifier {
  UrunTaslagi({
    required this.db,
    required this.digerleri,
    this.urun,
    this.satilan = 0,
    this.acikSiparis = 0,
    String? ad,
    UrunKategorisi? kategori,
  })  : ad = TextEditingController(text: urun?.name ?? ad ?? ''),
        fiyat = TextEditingController(text: urun == null ? '' : fiyatMetni(urun.unitPriceKurus)),
        barkod = TextEditingController(text: urun?.barcode ?? ''),
        birim = urun?.unit ?? kVarsayilanBirim,
        kategori = urun == null ? (kategori ?? UrunKategorisi.su) : _kayittaki(urun.category),
        aktif = urun?.isActive ?? true,
        secenekler = secenekleriCoz(urun?.optionsJson),
        gorsel = urun?.imageLocalPath ?? urun?.imageUrl {
    for (final c in [this.ad, fiyat, barkod]) {
      c.addListener(notifyListeners);
    }
  }

  final AppDatabase db;

  /// Düzenlenen ürün; null ise yeni ürün.
  final Product? urun;

  /// Kopya ad/barkod denetimi için diğer (silinmemiş) ürünler.
  final List<Product> digerleri;

  /// Bugün teslim edilen adet ve ürünün geçtiği açık sipariş sayısı.
  final int satilan;
  final int acikSiparis;

  final TextEditingController ad;
  final TextEditingController fiyat;
  final TextEditingController barkod;
  String birim;
  UrunKategorisi? kategori;

  /// Bayinin kategori listesi (2026-12-17) — formun kategori ızgarası bunu çizer. Akış taslakta
  /// tutulur, formun build'inde yeniden kurulmaz.
  late final Stream<UrunKategorileri> kategoriAkisi =
      TenantSettingsRepository(db).watchUrunKategorileri();

  /// Kayıttaki kimliği KAYBETMEZ: bayinin kendi kategorisi yerleşik listede yoktur ve ona null
  /// demek, ürünü açıp kaydeden herkesin kategoriyi sessizce silmesi olurdu. Ad ekranda listeden
  /// çözülür; eşitlik kimliktedir.
  static UrunKategorisi? _kayittaki(String? kimlik) => kimlik == null || kimlik.isEmpty
      ? null
      : (UrunKategorisi.coz(kimlik) ?? UrunKategorisi(kimlik, kimlik));
  bool aktif;
  List<UrunSecenegi> secenekler;
  String? gorsel;

  /// Alt bölüm silme onayını gösteriyor.
  bool silmeOnayi = false;
  bool _calisiyor = false;
  bool get calisiyor => _calisiyor;

  bool get yeni => urun == null;

  void degistir(void Function() f) {
    f();
    notifyListeners();
  }

  /// "45" → 4500 · "45,5" → 4550. Geçersizse null (para: sessiz kabul YOK).
  static int? fiyatiCoz(String metin) {
    final s = metin.trim().replaceAll('.', '');
    if (s.isEmpty) return null;
    final parcalar = s.split(',');
    if (parcalar.length > 2) return null;
    final lira = int.tryParse(parcalar[0].isEmpty ? '0' : parcalar[0]);
    if (lira == null) return null;
    if (parcalar.length == 1 || parcalar[1].isEmpty) return lira * 100;
    if (parcalar[1].length > 2 || int.tryParse(parcalar[1]) == null) return null;
    return lira * 100 + int.parse(parcalar[1].padRight(2, '0'));
  }

  /// Kuruş → forma: tam liraysa "45", değilse "45,50".
  static String fiyatMetni(int kurus) {
    if (kurus % 100 == 0) return (kurus ~/ 100).toString();
    return '${kurus ~/ 100},${(kurus % 100).toString().padLeft(2, '0')}';
  }

  int? get kurus => fiyatiCoz(fiyat.text);

  Product? get ayniAdli {
    final a = _katla(ad.text);
    if (a.isEmpty) return null;
    for (final u in digerleri) {
      if (_katla(u.name) == a) return u;
    }
    return null;
  }

  Product? get ayniBarkodlu {
    final b = barkod.text.trim();
    if (b.isEmpty) return null;
    for (final u in digerleri) {
      if (u.barcode == b) return u;
    }
    return null;
  }

  String? get adHatasi => ayniAdli == null ? null : 'Bu adla ürün var';

  String? get barkodHatasi {
    final kopya = ayniBarkodlu;
    if (kopya != null) return 'Bu barkod ${kopya.name} ürününde';
    final b = barkod.text.trim();
    if (b.isNotEmpty && b.length < 8) return 'Barkod en az 8 hane olmalı';
    return null;
  }

  String get _secenekMetni => jsonEncode(secenekleriYaz(secenekler));

  bool get degisti {
    final u = urun;
    if (u == null) return true;
    return ad.text.trim() != u.name ||
        kurus != u.unitPriceKurus ||
        kategori?.kimlik != u.category ||
        barkod.text.trim() != (u.barcode ?? '') ||
        aktif != u.isActive ||
        birim.trim() != u.unit ||
        gorsel != (u.imageLocalPath ?? u.imageUrl) ||
        _secenekMetni != jsonEncode(secenekleriYaz(secenekleriCoz(u.optionsJson)));
  }

  /// Kaydet düğmesinin metni; formun durumunu söyler.
  String get dugmeEtiketi {
    if (ad.text.trim().length < 2) return 'Ürün adını girin';
    if (adHatasi != null) return adHatasi!;
    if (ayniBarkodlu != null) return 'Bu barkod başka üründe';
    if (barkodHatasi != null) return barkodHatasi!;
    final k = kurus;
    if (k == null || k <= 0) return 'Fiyat girin';
    if (!degisti) return 'Değişiklik yok';
    return yeni ? 'Ürünü ekle' : 'Kaydet';
  }

  bool get hazir =>
      !_calisiyor && (dugmeEtiketi == 'Kaydet' || dugmeEtiketi == 'Ürünü ekle');

  /// Fiyat değişti mi (eski fiyat notu için).
  bool get fiyatDegisti => urun != null && kurus != null && kurus! > 0 && kurus != urun!.unitPriceKurus;

  /// Pencere alt başlığı.
  String get altBaslik {
    if (yeni) return 'Sipariş ekranında hemen görünür';
    final s = satilan > 0 ? 'Bugün $satilan adet satıldı' : 'Bugün satış yok';
    return acikSiparis > 0 ? '$s, $acikSiparis açık siparişte' : s;
  }

  Future<void> kaydet() async {
    if (!hazir) return;
    degistir(() => _calisiyor = true);
    final repo = ProductRepository(db);
    final b = birim.trim().isEmpty ? kVarsayilanBirim : birim.trim();
    final kod = barkod.text.trim();
    final u = urun;
    // Sunucudan inen görsel işaretçisi (http) düzenlemede silinmesin: yerel yol ayrı tutulur.
    final yerel = gorsel != null && !gorsel!.startsWith('http') ? gorsel : null;
    if (u == null) {
      await repo.create(
        name: ad.text.trim(),
        unitPriceKurus: kurus!,
        unit: b,
        barcode: kod.isEmpty ? null : kod,
        imageLocalPath: yerel,
        secenekler: secenekler,
        kategori: kategori?.kimlik,
        isActive: aktif,
      );
    } else {
      await repo.update(
        u.id,
        name: ad.text.trim(),
        unitPriceKurus: kurus!,
        unit: b,
        isActive: aktif,
        barcode: kod.isEmpty ? null : kod,
        imageUrl: u.imageUrl,
        imageLocalPath: yerel,
        secenekler: secenekler,
        kategori: kategori?.kimlik,
      );
    }
    degistir(() => _calisiyor = false);
  }

  Future<void> sil() async {
    final u = urun;
    if (u == null || _calisiyor) return;
    degistir(() => _calisiyor = true);
    await ProductRepository(db).delete(u.id);
    degistir(() => _calisiyor = false);
  }

  @override
  void dispose() {
    ad.dispose();
    fiyat.dispose();
    barkod.dispose();
    super.dispose();
  }
}
