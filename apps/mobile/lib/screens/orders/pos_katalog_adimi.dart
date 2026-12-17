// YENİ SİPARİŞ — ADIM 2 KATALOG (prototip `Composer` katalog adımı, dilim 4, 2026-12-03).
//
// Arama ("N ürün içinde ara") + barkod yuvarlağı, çipler (Tümü · Çok satan · kategoriler), "{ad} genelde
// bunları alıyor" (siyah "Son siparişi ekle" + favori kutuları), "Çok satanlar" ve ürünler
// kategori bölümleriyle. Ürün satırına dokunmak bir adet ekler; sepetteki üründe satır sarılaşır ve
// eksi / adet / artı çıkar, adede dokunmak tuş takımını açar.
//
// KATEGORİ ÇİPLERİ (dilim 8): yalnız ürünü olan kategori çip olur. Kategorisiz (eski) ürünler
// "Diğer"dedir; hiçbir ürünün kategorisi yoksa bölümleme yapılmaz, "Bütün ürünler" kalır.
//
// KORUNANLAR: seçenekli ürün (malzeme penceresi ve müşteri tercihi), özel fiyat (üstü çizili
// liste fiyatı), barkod (kamera → arama), katalogda olmayan iş (serbest satır).
//
// AYNI KÜTÜPHANE (`part of 'pos_catalog.dart'`): seçenekli ürün penceresi (`_adetSheetAc`) o
// kütüphanenin içindedir ve iki giriş tek kapıdan geçsin.

part of 'pos_catalog.dart';

/// Seçenekli ürünün malzeme penceresi — katalog ızgarası ve yeni katalog adımı AYNI yoldan geçer.
/// Seçim yapılırsa (adet, seçim) döner; müşteri "hatırla" dediyse tercih yazılır.
Future<(int, SecenekSecimi)?> secenekliUrunSec(
  BuildContext context, {
  required AppDatabase db,
  required Product urun,
  String? musteriId,
  String? musteriAdi,
  MusteriFiyatlari fiyatlar = MusteriFiyatlari.bos,
}) async {
  final secenekler = secenekleriCoz(urun.optionsJson);
  final tercih = musteriId == null || secenekler.isEmpty
      ? const SecenekSecimi()
      : await CustomerRepository(db).urunTercihi(musteriId, urun.id, secenekler: secenekler);
  if (!context.mounted) return null;
  final sonuc = await _adetSheetAc(
    context,
    urun,
    secenekler: secenekler,
    fiyatKurus: fiyatlar.birimFiyat(urun.id, urun.unitPriceKurus),
    baslangic: tercih,
    musteriAdi: musteriId == null ? null : musteriAdi,
    tercihUygulandi: !tercih.bos,
  );
  if (sonuc == null) return null;
  if (sonuc.hatirla && musteriId != null) {
    await CustomerRepository(db).urunTercihiKaydet(musteriId, urun.id, sonuc.secim);
  }
  return (sonuc.adet, sonuc.secim);
}

class UrunKatalogAdimi extends StatefulWidget {
  const UrunKatalogAdimi({
    super.key,
    required this.db,
    required this.musteriAdi,
    required this.adet,
    required this.onEkle,
    required this.onAdetYaz,
    required this.onSonSiparis,
    required this.onSerbestEkle,
    required this.onBildir,
    this.musteriId,
    this.fiyatlar = MusteriFiyatlari.bos,
  });

  final AppDatabase db;
  final String? musteriId;

  /// "Mehmet Demir" (başlık "Mehmet Demir genelde bunları alıyor"); tezgâhta ve yeni müşteride
  /// favori bölümü çizilmez.
  final String musteriAdi;

  /// Sepette bu üründen kaç adet var (bütün satırların toplamı).
  final int Function(String urunId) adet;

  /// Sepete ekle / çıkar. [delta] negatif olabilir; sıfıra inen satırı sepetin sahibi siler.
  final void Function(Product urun, int delta, SecenekSecimi secim) onEkle;

  /// Adede dokunuldu: tuş takımı.
  final ValueChanged<Product> onAdetYaz;

  /// "Son siparişi ekle".
  final ValueChanged<List<OrderLine>> onSonSiparis;
  final VoidCallback onSerbestEkle;
  final ValueChanged<String> onBildir;
  final MusteriFiyatlari fiyatlar;

  @override
  State<UrunKatalogAdimi> createState() => _UrunKatalogAdimiState();
}

class _UrunKatalogAdimiState extends State<UrunKatalogAdimi> {
  final _arama = TextEditingController();
  String _sorgu = '';
  bool _cokSatan = false;

  /// Seçili kategori çipi; null = Tümü / Çok satan.
  KategoriCipi? _kategori;

  late final Stream<List<Product>> _urunler = watchKatalogUrunleri(widget.db);
  late final Stream<List<String>> _cokSatanlar = watchCokSatanlar(widget.db);
  // Bayinin kategori listesi (2026-12-17): çipler ve bölüm bu listeden.
  late final Stream<UrunKategorileri> _kategoriListesi =
      TenantSettingsRepository(widget.db).watchUrunKategorileri();
  late final Stream<List<Product>> _favoriler = widget.musteriId == null
      ? Stream.value(const [])
      : watchFavoriUrunler(widget.db, widget.musteriId!);
  late final Future<List<OrderLine>> _sonSiparis = widget.musteriId == null
      ? Future.value(const [])
      : sonSiparisKalemleri(widget.db, widget.musteriId!);

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  Future<void> _ekle(Product u) async {
    if (secenekleriCoz(u.optionsJson).isEmpty) {
      widget.onEkle(u, 1, const SecenekSecimi());
      return;
    }
    final secim = await secenekliUrunSec(
      context,
      db: widget.db,
      urun: u,
      musteriId: widget.musteriId,
      musteriAdi: widget.musteriAdi,
      fiyatlar: widget.fiyatlar,
    );
    if (secim == null || !mounted) return;
    widget.onEkle(u, secim.$1, secim.$2);
    final ozet = secim.$2.ozet();
    widget.onBildir('${u.name} ×${secim.$1} sepete eklendi${ozet.isEmpty ? '' : ' ($ozet)'}');
  }

  Future<void> _barkod() async {
    final kod = await barkodKameraAc(context);
    if (kod == null || !mounted) return;
    setState(() {
      _arama.text = kod;
      _sorgu = kod;
    });
  }

  /// Çip seçimi aramayı temizler (prototip `pickCat`).
  void _cipSec({bool cokSatan = false, KategoriCipi? kategori}) => setState(() {
    _cokSatan = cokSatan;
    _kategori = kategori;
    _arama.clear();
    _sorgu = '';
  });

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Product>>(
    stream: _urunler,
    builder: (context, uSnap) => StreamBuilder<List<String>>(
      stream: _cokSatanlar,
      builder: (context, cSnap) => StreamBuilder<List<Product>>(
        stream: _favoriler,
        builder: (context, fSnap) => FutureBuilder<List<OrderLine>>(
          future: _sonSiparis,
          builder: (context, sSnap) => StreamBuilder<UrunKategorileri>(
            stream: _kategoriListesi,
            initialData: UrunKategorileri.varsayilan,
            builder: (context, kSnap) => _govde(
              uSnap.data ?? const [],
              cSnap.data ?? const [],
              fSnap.data ?? const [],
              sSnap.data ?? const [],
              kSnap.data ?? UrunKategorileri.varsayilan,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _govde(
    List<Product> tumu,
    List<String> cokIdler,
    List<Product> favoriler,
    List<OrderLine> son,
    UrunKategorileri kategoriListesi,
  ) {
    final t = context.sip;
    final idden = {for (final u in tumu) u.id: u};
    final cokSatanlar = [for (final id in cokIdler) ?idden[id]];
    final aranan = _sorgu.trim().isNotEmpty;
    final sonuc = katalogSuz(tumu, _sorgu);
    final favori = [
      for (final u in favoriler)
        if (idden.containsKey(u.id)) u,
    ].take(8).toList();
    final ad = widget.musteriAdi;
    UrunKategorisi? katOf(Product p) => kategoriListesi.bul(p.category);
    final sayilar = <UrunKategorisi?, int>{};
    for (final p in tumu) {
      sayilar[katOf(p)] = (sayilar[katOf(p)] ?? 0) + 1;
    }
    // Hiçbir ürünün kategorisi yoksa çip de bölüm de yok (güncellemeden sonraki ilk durum).
    final kategorili = sayilar.keys.any((k) => k != null);
    final gorunenKategoriler = [
      for (final k in [...kategoriListesi.liste, null])
        if ((sayilar[k] ?? 0) > 0) k,
    ];
    // Seçili kategorinin son ürünü gittiyse Tümü'ne dönülür.
    final kategori = _kategori != null && (sayilar[_kategori!.kategori] ?? 0) > 0 && kategorili
        ? _kategori
        : null;

    Widget bolum(String baslik, String ikon, List<Product> liste, {Widget? sag}) => _Bolum(
      baslik: baslik,
      ikon: ikon,
      sag:
          sag ??
          Text('${liste.length}', style: SipText.tutar(12.5, w: 600).copyWith(color: t.faint)),
      child: _UrunListesi(
        urunler: liste,
        fiyatlar: widget.fiyatlar,
        adet: widget.adet,
        onEkle: _ekle,
        onAzalt: (u) => widget.onEkle(u, -1, const SecenekSecimi()),
        onAdetYaz: widget.onAdetYaz,
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 0, SipSpace.govde, 120),
      children: [
        SipArama(
          controller: _arama,
          ipucu: '${tumu.length} ürün içinde ara',
          onChanged: (v) => setState(() => _sorgu = v),
          onTemizle: () => setState(() {
            _arama.clear();
            _sorgu = '';
          }),
          sondaki: SipIkonButon(
            ikon: SipIcons.barkod,
            cap: 40,
            tur: SipYuvarlakTur.murekkep,
            etiket: 'Barkod okut',
            onTap: _barkod,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: 8,
            children: [
              SipCip(
                etiket: 'Tümü',
                secili: !_cokSatan && kategori == null && !aranan,
                onTap: () => _cipSec(cokSatan: false),
              ),
              SipCip(
                etiket: 'Çok satan',
                ikon: 'Award',
                secili: _cokSatan && !aranan,
                onTap: () => _cipSec(cokSatan: true),
              ),
              if (kategorili)
                for (final k in gorunenKategoriler)
                  SipCip(
                    etiket: k?.etiket ?? 'Diğer',
                    sayi: sayilar[k],
                    secili: kategori == KategoriCipi(k) && !aranan,
                    onTap: () => _cipSec(kategori: KategoriCipi(k)),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (tumu.isEmpty)
          const SipKart(
            child: SipBosDurum(
              ikon: 'PackageOpen',
              baslik: 'Katalog boş',
              aciklama: 'Sipariş alabilmek için önce sattığınız ürünleri ekleyin',
            ),
          )
        else if (aranan)
          sonuc.isEmpty
              ? SipKart(
                  child: SipBosDurum(
                    ikon: SipIcons.search,
                    baslik: 'Ürün bulunamadı',
                    aciklama: '“${_sorgu.trim()}” katalogda yok. Yazımı kontrol edin',
                    aksiyon: 'Aramayı temizle',
                    onAksiyon: () => setState(() {
                      _arama.clear();
                      _sorgu = '';
                    }),
                  ),
                )
              : bolum(
                  '“${_sorgu.trim()}” için ${sonuc.length} sonuç',
                  'Search',
                  sonuc,
                  sag: const SizedBox.shrink(),
                )
        else if (_cokSatan)
          bolum('Çok satanlar', 'Award', cokSatanlar.isEmpty ? tumu : cokSatanlar)
        else if (kategori != null)
          bolum(
            kategori.kategori?.etiket ?? 'Diğer',
            kategori.kategori?.ikon ?? UrunKategorisi.digerIkon,
            [for (final p in tumu) if (katOf(p) == kategori.kategori) p],
          )
        else ...[
          if (widget.musteriId != null && (favori.isNotEmpty || son.isNotEmpty)) ...[
            _GeneldeAlir(
              baslik: '$ad genelde bunları alıyor',
              son: son,
              favoriler: favori,
              fiyatlar: widget.fiyatlar,
              adet: widget.adet,
              onSonSiparis: () => widget.onSonSiparis(son),
              onEkle: _ekle,
            ),
            const SizedBox(height: 28),
          ],
          if (cokSatanlar.isNotEmpty) ...[
            bolum(
              'Çok satanlar',
              'Award',
              cokSatanlar.take(5).toList(),
              sag: SipDokun(
                onTap: () => _cipSec(cokSatan: true),
                radius: SipRadius.brHap,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Tümü', style: SipText.metin(13, w: 600).copyWith(color: t.muted)),
                    SipIcon('ChevronRight', boyut: 15, renk: t.muted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
          if (!kategorili)
            bolum('Bütün ürünler', 'Package', tumu)
          else
            for (final (i, k) in gorunenKategoriler.indexed) ...[
              if (i > 0) const SizedBox(height: 28),
              bolum(
                k?.etiket ?? 'Diğer',
                k?.ikon ?? UrunKategorisi.digerIkon,
                [for (final p in tumu) if (katOf(p) == k) p],
              ),
            ],
        ],
        const SizedBox(height: 16),
        SipDokun(
          onTap: widget.onSerbestEkle,
          radius: SipRadius.brHap,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            'Katalogda olmayan iş ekle',
            textAlign: TextAlign.center,
            style: SipText.metin(13, w: 600).copyWith(color: t.muted),
          ),
        ),
      ],
    );
  }
}

class _Bolum extends StatelessWidget {
  const _Bolum({required this.baslik, required this.ikon, required this.sag, required this.child});

  final String baslik;
  final String ikon;
  final Widget sag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.butter, shape: BoxShape.circle),
                child: SipIcon(ikon, boyut: 15, renk: t.butterInk),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  baslik,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(16, w: 800).copyWith(color: t.ink),
                ),
              ),
              sag,
            ],
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _UrunListesi extends StatelessWidget {
  const _UrunListesi({
    required this.urunler,
    required this.fiyatlar,
    required this.adet,
    required this.onEkle,
    required this.onAzalt,
    required this.onAdetYaz,
  });

  final List<Product> urunler;
  final MusteriFiyatlari fiyatlar;
  final int Function(String) adet;
  final ValueChanged<Product> onEkle;
  final ValueChanged<Product> onAzalt;
  final ValueChanged<Product> onAdetYaz;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.all(Radius.circular(28)),
        boxShadow: t.koyu ? null : SipGolge.soft,
      ),
      child: Column(
        // Seçili satırların sarı zeminleri birbirine yapışmasın diye satırlar arası boşluk
        // (prototip `flex-col gap-0.5`; 2 px yuvarlak köşelerde ayrım vermedi, 4 px)
        spacing: 4,
        children: [
          for (final u in urunler)
            UrunSatiri(
              urun: u,
              fiyatKurus: fiyatlar.birimFiyat(u.id, u.unitPriceKurus),
              adet: adet(u.id),
              onEkle: () => onEkle(u),
              onAzalt: () => onAzalt(u),
              onAdetYaz: () => onAdetYaz(u),
            ),
        ],
      ),
    );
  }
}
