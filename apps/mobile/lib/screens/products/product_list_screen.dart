// Ürünler ekranı — prototip `ProductsPage` (dilim 8, 2026-12-15).
//
// Üstte arama (ad ya da barkod), kategori çipleri ve "Satışta değil"; altında kategoriye göre
// bölümlenmiş iki sütunlu kart ızgarası. Kart bugün teslim edilen adedi rozet olarak taşır.
// Katalog boşsa hızlı başlangıç çipleri ürünü adı ve kategorisi dolu açar, fiyatı bayi girer.
//
// Izgara tembel kurulur (`SliverGrid`); akışlar ekranda bir kez kurulur. Kart ve süzgeç
// `urun_karti.dart`, pencere `product_form_sheet.dart` içinde.

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../../data/urun_kategorileri.dart';
import '../../rehber/rehber_hedef.dart';
import '../../rehber/rehber_modeli.dart';
import '../../rehber/rehber_sahne.dart';
import '../../repo/product_repository.dart';
import '../../repo/tenant_settings_repository.dart';
import '../../sync/yenileme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../isletme/isletme_atomlari.dart';
import 'product_form_sheet.dart';
import 'urun_karti.dart';
import 'urun_sayilari.dart';

/// Salt-okunur kip uyarısı — DEĞİŞTİRME: sözleşme testleri bu metni birebir arıyor.
const String saltOkunurUyarisi = 'Aboneliğiniz sona erdiği için yeni kayıt eklenemiyor';

/// Boş katalogdaki hızlı başlangıç: ad ve kategori dolu açılır, fiyatı bayi girer.
const _hizliBaslangic = [
  ('Damacana 19 L', UrunKategorisi.su),
  ('Tüp 12 kg', UrunKategorisi.tup),
  ('Pet su 5 L', UrunKategorisi.su),
  ('Maden suyu 6’lı', UrunKategorisi.icecek),
];

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.db,
    required this.writable,
    required this.rol,
  });

  final AppDatabase db;

  /// Abonelik salt-okunur kipinde false — mevcut veri okunur, yeni kayıt yazılmaz.
  final bool writable;

  /// Oturumdaki rol (`patron|operator|kurye`). Kurye bu ekranı göremez (K2).
  final String? rol;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late final Stream<List<Product>> _urunler = watchProducts(widget.db, activeOnly: false);
  late final Stream<Map<String, int>> _satilan =
      watchBugunSatilanlar(widget.db, trGunu(DateTime.now()));
  // Bayinin kategori listesi (2026-12-17): çipler ve bölümler bu sırayla.
  late final Stream<UrunKategorileri> _kategoriler =
      TenantSettingsRepository(widget.db).watchUrunKategorileri();
  final TextEditingController _arama = TextEditingController();
  UrunCipi _cip = const TumUrunler();

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  Future<void> _ac({Product? urun, String? ad, UrunKategorisi? kategori}) async {
    if (!widget.writable) {
      SipToast.goster(context, saltOkunurUyarisi);
      return;
    }
    final kaydedildi =
        await urunFormuAc(context, db: widget.db, urun: urun, ad: ad, kategori: kategori);
    if (kaydedildi && mounted) SipToast.goster(context, 'Ürün kaydedildi');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return YoneticiKapisi(
      rol: widget.rol,
      baslik: 'Ürünler',
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SipUst(
                baslik: 'Ürünler',
                onGeri: () => Navigator.of(context).maybePop(),
                sag: [
                  // Turu yeniden oynatır. Rol geçilmiyor — `rehberKuryeKipi` okunur.
                  const RehberYardimDugmesi(yuzey: RehberYuzey.urunler),
                  RehberHedef(
                    id: 'urun.ekle',
                    child: SipIkonButon(
                      ikon: 'Plus',
                      etiket: 'Ürün ekle',
                      tur: SipYuvarlakTur.murekkep,
                      onTap: () => _ac(),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: StreamBuilder<List<Product>>(
                  stream: _urunler,
                  builder: (context, snap) {
                    final urunler = snap.data;
                    if (urunler == null) {
                      return const SipGovde(children: [SipIskelet()]);
                    }
                    if (urunler.isEmpty) return _BosKatalog(onAc: _ac);
                    return StreamBuilder<Map<String, int>>(
                      stream: _satilan,
                      initialData: const {},
                      builder: (context, s) => StreamBuilder<UrunKategorileri>(
                        stream: _kategoriler,
                        initialData: UrunKategorileri.varsayilan,
                        builder: (context, k) => _izgara(urunler, s.data ?? const {},
                            k.data ?? UrunKategorileri.varsayilan),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _izgara(List<Product> urunler, Map<String, int> satilan, UrunKategorileri kategoriler) {
    final t = context.sip;
    final suzgec = UrunSuzgeci(urunler, kategoriler: kategoriler);
    final sayilar = suzgec.kategoriSayilari;
    final pasif = suzgec.satistaOlmayan;
    // Seçili çip artık boşaldıysa (son ürünü başka kategoriye taşındı) "Tümü"ne dön.
    final cip = switch (_cip) {
      KategoriCipi(:final kategori) when (sayilar[kategori] ?? 0) == 0 => const TumUrunler(),
      SatistaOlmayanlar() when pasif == 0 => const TumUrunler(),
      _ => _cip,
    };
    final bolumler = suzgec.bolumler(cip, _arama.text);
    final ids = {for (final p in urunler) p.id};
    final bugunToplam =
        satilan.entries.where((e) => ids.contains(e.key)).fold<int>(0, (s, e) => s + e.value);
    const yatay = SipSpace.govde;
    // Rehber turu ilk kartı gösterir.
    final ilkId = bolumler.isEmpty ? null : bolumler.first.urunler.first.id;

    return RefreshIndicator(
      // Aşağı çekerek yenile: liste sunucudan senkronla besleniyor (kullanıcı isteği 2026-07-29).
      onRefresh: yenile,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(yatay, 4, yatay, 0),
            sliver: SliverToBoxAdapter(
              child: SipArama(
                controller: _arama,
                ipucu: '${urunler.length} ürün içinde ara, barkod da olur',
                onChanged: (_) => setState(() {}),
                onTemizle: () => setState(_arama.clear),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(yatay, 16, yatay, 0),
              child: Row(
                spacing: 8,
                children: [
                  SipCip(
                    etiket: 'Tümü',
                    secili: cip is TumUrunler,
                    onTap: () => setState(() => _cip = const TumUrunler()),
                  ),
                  for (final k in [...kategoriler.liste, null])
                    if ((sayilar[k] ?? 0) > 0 && (k != null || sayilar.length > 1))
                      SipCip(
                        etiket: k?.etiket ?? 'Diğer',
                        sayi: sayilar[k],
                        secili: cip == KategoriCipi(k),
                        onTap: () => setState(() => _cip = KategoriCipi(k)),
                      ),
                  if (pasif > 0)
                    SipCip(
                      etiket: 'Satışta değil',
                      sayi: pasif,
                      secili: cip is SatistaOlmayanlar,
                      onTap: () => setState(() => _cip = const SatistaOlmayanlar()),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(yatay + 4, 16, yatay, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                '${urunler.length} ürün${bugunToplam > 0 ? ', bugün $bugunToplam adet satıldı' : ''}',
                style: SipText.metin(12.5, w: 500).copyWith(color: t.muted),
              ),
            ),
          ),
          if (bolumler.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(yatay, 12, yatay, 0),
              sliver: SliverToBoxAdapter(
                child: SipKart(
                  child: const SipBosDurum(
                    ikon: 'SearchX',
                    baslik: 'Ürün bulunamadı',
                    aciklama: 'Aramayı değiştirin ya da yeni ürün ekleyin',
                  ),
                ),
              ),
            ),
          for (final b in bolumler) ...[
            if (b.baslikli)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(yatay + 4, 20, yatay + 4, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          b.kategori?.etiket ?? 'Diğer',
                          style: SipText.metin(15, w: 800).copyWith(color: t.ink),
                        ),
                      ),
                      Text('${b.urunler.length}',
                          style: SipText.tutar(12, w: 600).copyWith(color: t.faint)),
                    ],
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(yatay, 10, yatay, 0),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  mainAxisExtent: 136,
                ),
                itemCount: b.urunler.length,
                itemBuilder: (context, i) {
                  final p = b.urunler[i];
                  final kart = UrunKarti(
                    urun: p,
                    satilan: satilan[p.id] ?? 0,
                    kategoriler: kategoriler,
                    onTap: () => _ac(urun: p),
                  );
                  return rehberSar(p.id == ilkId ? 'urun.satir' : null, kart);
                },
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 48)),
        ],
      ),
    );
  }
}

/// Boş katalog: açıklama kartı + hızlı başlangıç çipleri.
class _BosKatalog extends StatelessWidget {
  const _BosKatalog({required this.onAc});

  final Future<void> Function({Product? urun, String? ad, UrunKategorisi? kategori}) onAc;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipGovde(
      onYenile: yenile,
      children: [
        SipKart(
          radius: const BorderRadius.all(Radius.circular(30)),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: t.butter,
                  borderRadius: const BorderRadius.all(Radius.circular(22)),
                ),
                child: Center(child: SipIcon('PackageOpen', boyut: 28, renk: t.butterInk)),
              ),
              const SizedBox(height: 16),
              Text('Katalog boş', style: SipText.metin(19, w: 800).copyWith(color: t.ink)),
              const SizedBox(height: 8),
              Text(
                'Sattığınız ürünleri fiyatıyla ekleyin. Sipariş açarken buradan seçilir',
                textAlign: TextAlign.center,
                style: SipText.metin(14, w: 500, h: 1.45).copyWith(color: t.muted),
              ),
              const SizedBox(height: 20),
              SipButon(
                etiket: 'Ürün ekle',
                ikon: 'Plus',
                yukseklik: SipButonBoy.buyuk,
                onTap: () => onAc(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 20, 8, 10),
          child: Text('Hızlı başla, fiyatı siz girin',
              style: SipText.metin(12.5, w: 600).copyWith(color: t.muted)),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (ad, kat) in _hizliBaslangic)
              SipDokun(
                onTap: () => onAc(ad: ad, kategori: kat),
                zemin: t.surface,
                golge: t.koyu ? null : SipGolge.soft,
                radius: SipRadius.brHap,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SipIcon('Plus', boyut: 14, renk: t.ink),
                    const SizedBox(width: 6),
                    Text(ad, style: SipText.metin(13, w: 600).copyWith(color: t.ink)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Ürün sorgusu (ada göre sıralı, arşivsiz). Ekrandan bağımsız — saf async testle sınanır.
Stream<List<Product>> watchProducts(AppDatabase db, {bool activeOnly = true}) {
  final q = db.select(db.products)..where((t) => t.deletedAt.isNull());
  if (activeOnly) q.where((t) => t.isActive.equals(true));
  q.orderBy([(t) => OrderingTerm.asc(t.name)]);
  return q.watch();
}

/// GEÇİŞ KÖPRÜSÜ — sipariş formu hâlâ eski adı çağırıyor; yeni pencereye yönlendirir.
Future<void> showProductDialog(
  BuildContext context,
  ProductRepository repo, {
  Product? product,
}) async {
  await urunFormuAc(context, db: repo.db, urun: product);
}
