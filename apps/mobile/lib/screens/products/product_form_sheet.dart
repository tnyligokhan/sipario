// Ürün ekle / düzenle penceresi — prototip `ProductSheet` (dilim 8, 2026-12-15).
//
// Üstte gruplu form (ad, satış fiyatı, barkod, satışta anahtarı), altında kategori (3×2), birim,
// içindekiler (yalnız "hazırlanan ürün" yeteneği açıkken) ve görsel. Alt bölümdeki düğme formun
// durumunu söyler; silme onayı da aynı yerde, ayrı bir pencere açmadan sorulur.
//
// Durum ve kurallar `urun_taslagi.dart` içinde; bu dosya yalnız çizer.
//
// Pasifleme ("Satışta" kapalı) geri açılabilir rafa kaldırmadır; SİLME (2026-09-26'dan beri)
// kalıcıdır ve tombstone'dur. Geçmiş sipariş satırları ad/fiyatı kendi içinde taşıdığından
// ikisi de geçmişi bozmaz.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../../data/urun_kategorileri.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../barkod/barkod_kamera.dart';
import 'birimler.dart';
import 'urun_sayilari.dart';
import 'urun_secenek_alani.dart';
import 'urun_taslagi.dart';

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Barkod / görsel
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Ürünün barkodu. Kayıt YALNIZ RAKAM tutar — `ProductRepository.findByBarcode` de aramadan
/// önce rakama indirger; ikisi aynı anahtarda buluşsun diye biçimlendirme saklanmaz.
String? urunBarkodu(Product p) => p.barcode;

/// Ürün görseli: önce bu cihazda seçilen yerel dosya, yoksa sunucudan gelen işaretçi.
/// (`imageLocalPath` senkronlanmaz — cihaz-yerel; `imageUrl` sunucudan iner.)
String? urunGorseli(Product p) => p.imageLocalPath ?? p.imageUrl;

/// Cihaz galerisinden bir dosya YOLU döndüren seçici; kullanıcı vazgeçerse null.
typedef GorselSecici = Future<String?> Function();

/// Ürün görseli seçicisinin bağlantı noktası.
///
/// GERÇEK SEÇİCİ HENÜZ BAĞLI DEĞİL: galeri erişimi bir eklenti ister (`image_picker`) ve o
/// bağımlılık `pubspec.yaml`de YOK. Kanca burada duruyor ki paket geldiğinde uygulama kökünde
/// TEK satırla bağlanabilsin ve form kodu hiç değişmesin:
///
///   urunGorselSecici = () async =>
///       (await ImagePicker().pickImage(source: ImageSource.gallery))?.path;
///
/// Seçilen yol cihaz-yerel `products.imageLocalPath` kolonuna yazılır (senkronlanmaz).
GorselSecici? urunGorselSecici;

/// Pencereyi açar; kaydedildiyse `true` döner. [ad] ve [kategori] yeni ürünün başlangıç
/// değerleridir (boş katalogdaki hızlı başlangıç çipleri).
Future<bool> urunFormuAc(
  BuildContext context, {
  required AppDatabase db,
  Product? urun,
  String? ad,
  UrunKategorisi? kategori,
}) async {
  final hepsi = await (db.select(db.products)..where((t) => t.deletedAt.isNull())).get();
  final kullanim = urun == null ? null : await urunKullanimi(db, urun.id, trGunu(DateTime.now()));
  if (!context.mounted) return false;
  final taslak = UrunTaslagi(
    db: db,
    urun: urun,
    digerleri: [for (final u in hepsi) if (u.id != urun?.id) u],
    satilan: kullanim?.satilan ?? 0,
    acikSiparis: kullanim?.acikSiparis ?? 0,
    ad: ad,
    kategori: kategori,
  );
  // Taslak pencereyle birlikte ölür: gövde kapanış animasyonu bitince bırakır. Pencerenin
  // sonucu döner dönmez bırakmak, kapanırken yeniden çizilen alanları bırakılmış denetleyiciye
  // bağlardı.
  final sonuc = await sipSheet<bool>(
    context,
    baslik: urun?.name ?? 'Yeni ürün',
    alt: taslak.altBaslik,
    govde: (ctx) => _UrunGovde(taslak: taslak),
    klavyedeGizle: true,
    altBolum: (ctx) => _UrunAltBolum(taslak: taslak),
  );
  return sonuc ?? false;
}

class _UrunGovde extends StatefulWidget {
  const _UrunGovde({required this.taslak});

  final UrunTaslagi taslak;

  @override
  State<_UrunGovde> createState() => _UrunGovdeState();
}

class _UrunGovdeState extends State<_UrunGovde> {
  UrunTaslagi get taslak => widget.taslak;

  @override
  void dispose() {
    taslak.dispose();
    super.dispose();
  }

  Future<void> _barkodOkut(BuildContext context) async {
    // Barkod düğmesi → KAMERA. Okunan kod doğrudan alana yazılır (kullanıcı kararı, 2026-07-26).
    final kod = await barkodKameraAc(context);
    if (kod != null && mounted) taslak.barkod.text = kod;
  }

  Future<void> _gorselSec(BuildContext context) async {
    final secici = urunGorselSecici;
    if (secici == null) {
      SipToast.goster(context, 'Ürün görseli yakında eklenecek');
      return;
    }
    final yol = await secici();
    if (yol == null || yol.isEmpty || !mounted) return;
    taslak.degistir(() => taslak.gorsel = yol);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ListenableBuilder(
      listenable: taslak,
      builder: (context, _) {
        final u = taslak.urun;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SipFormGrubu(
              children: [
                SipFormSatiri(
                  etiket: 'Ürün adı',
                  ikon: 'Package',
                  controller: taslak.ad,
                  ipucu: 'Örn. Damacana 19 L',
                  otomatikOdak: taslak.yeni && taslak.ad.text.isEmpty,
                  hata: taslak.adHatasi,
                ),
                SipFormSatiri(
                  etiket: taslak.fiyatDegisti
                      ? 'Satış fiyatı, eskisi ${sipPara(u!.unitPriceKurus)}'
                      : 'Satış fiyatı',
                  ikon: 'Tag',
                  onek: '₺',
                  controller: taslak.fiyat,
                  ipucu: '0',
                  klavye: const TextInputType.numberWithOptions(decimal: true),
                  girdiFiltreleri: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,]'))],
                  sesli: false,
                ),
                SipFormSatiri(
                  etiket: 'Barkod',
                  ikon: 'ScanBarcode',
                  controller: taslak.barkod,
                  ipucu: 'Yok',
                  klavye: TextInputType.number,
                  girdiFiltreleri: [FilteringTextInputFormatter.digitsOnly],
                  sesli: false,
                  hata: taslak.barkodHatasi,
                  sondaki: Semantics(
                    button: true,
                    label: 'Barkod okut',
                    child: SipDokun(
                      onTap: () => _barkodOkut(context),
                      zemin: t.ton,
                      radius: SipRadius.brHap,
                      child: SizedBox.square(
                        dimension: 36,
                        child: Center(child: SipIcon('ScanLine', boyut: 16, renk: t.ink)),
                      ),
                    ),
                  ),
                ),
                SipToggle(
                  etiket: 'Satışta',
                  ikon: 'Store',
                  altEtiket: 'Kapalıyken siparişte görünmez',
                  acik: taslak.aktif,
                  grupta: true,
                  onDegis: (v) => taslak.degistir(() => taslak.aktif = v),
                ),
              ],
            ),
            if (taslak.fiyatDegisti)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                  'Yeni fiyat sonraki siparişlere uygulanır, eski siparişler kendi fiyatıyla kalır',
                  style: SipText.metin(12, w: 500, h: 1.35).copyWith(color: t.muted),
                ),
              ),
            const SizedBox(height: 20),
            _Baslik('Kategori'),
            StreamBuilder<UrunKategorileri>(
              stream: taslak.kategoriAkisi,
              initialData: UrunKategorileri.varsayilan,
              builder: (context, s) => _KategoriSecimi(
                kategoriler: (s.data ?? UrunKategorileri.varsayilan).liste,
                secili: taslak.kategori,
                onSec: (k) => taslak.degistir(() => taslak.kategori = k),
              ),
            ),
            const SizedBox(height: 20),
            _Baslik('Birim'),
            _BirimSecimi(taslak: taslak),
            // İÇİNDEKİLER — kapısı bileşenin İÇİNDE (yalnız "hazırlanan ürün" yeteneği açıkken).
            // Yetenek kapalıyken de mevcut liste KORUNUR: taslak onu kayıttan okur ve aynen yazar.
            UrunSecenekBolumu(
              db: taslak.db,
              secenekler: taslak.secenekler,
              onDegis: (l) => taslak.degistir(() => taslak.secenekler = l),
            ),
            const SizedBox(height: 20),
            _Baslik('Görsel'),
            _GorselAlani(
              gorsel: taslak.gorsel,
              ikon: taslak.kategori?.ikon ?? UrunKategorisi.digerIkon,
              onSec: () => _gorselSec(context),
              onKaldir: () => taslak.degistir(() => taslak.gorsel = null),
            ),
            if (u != null && !taslak.silmeOnayi) ...[
              const SizedBox(height: 16),
              Center(
                child: SipDokun(
                  onTap: taslak.calisiyor ? null : () => taslak.degistir(() => taslak.silmeOnayi = true),
                  radius: SipRadius.brHap,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SipIcon('Trash2', boyut: 15, renk: t.danger),
                      const SizedBox(width: 6),
                      Text('Ürünü sil',
                          style: SipText.metin(13.5, w: 700).copyWith(color: t.danger)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Alt bölüm: kaydet düğmesi ya da silme onayı.
class _UrunAltBolum extends StatelessWidget {
  const _UrunAltBolum({required this.taslak});

  final UrunTaslagi taslak;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: taslak,
      builder: (context, _) {
        final t = context.sip;
        final u = taslak.urun;
        if (u != null && taslak.silmeOnayi) {
          final acik = taslak.acikSiparis;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${u.name} silinsin mi? ',
                        style: SipText.metin(13.5, w: 800).copyWith(color: t.ink),
                      ),
                      TextSpan(
                        text: 'Yeni siparişte seçilemez. Geçmiş siparişler olduğu gibi kalır'
                            '${acik > 0 ? ', $acik açık sipariş de etkilenmez' : ''}',
                        style: SipText.metin(13.5, w: 500, h: 1.35).copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: SipButon(
                      etiket: 'Vazgeç',
                      tur: SipButonTuru.ikincil,
                      yukseklik: SipButonBoy.buyuk,
                      onTap: () => taslak.degistir(() => taslak.silmeOnayi = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SipButon(
                      etiket: 'Sil',
                      tur: SipButonTuru.tehlike,
                      yukseklik: SipButonBoy.buyuk,
                      yukleniyor: taslak.calisiyor,
                      onTap: () async {
                        await taslak.sil();
                        if (!context.mounted) return;
                        SipToast.goster(context, 'Ürün silindi');
                        // `false`: liste "Ürün kaydedildi" demesin; bildirimi silme kendi verdi.
                        Navigator.of(context).pop(false);
                      },
                    ),
                  ),
                ],
              ),
            ],
          );
        }
        return SipButon(
          etiket: taslak.dugmeEtiketi,
          yukseklik: SipButonBoy.buyuk,
          yukleniyor: taslak.calisiyor,
          onTap: taslak.hazir
              ? () async {
                  await taslak.kaydet();
                  if (context.mounted) Navigator.of(context).pop(true);
                }
              : null,
        );
      },
    );
  }
}

class _Baslik extends StatelessWidget {
  const _Baslik(this.metin);

  final String metin;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: Text(metin, style: SipText.metin(12.5, w: 700).copyWith(color: context.sip.muted)),
      );
}

/// Prototip kategori ızgarası — 3×2, seçili mürekkep dolgu.
class _KategoriSecimi extends StatelessWidget {
  const _KategoriSecimi({required this.kategoriler, required this.secili, required this.onSec});

  final List<UrunKategorisi> kategoriler;
  final UrunKategorisi? secili;
  final ValueChanged<UrunKategorisi> onSec;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    Widget hucre(UrunKategorisi k) {
      final on = k == secili;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          child: SipDokun(
            onTap: () => onSec(k),
            zemin: on ? t.ink : t.bg,
            kenarlik: on ? null : Border.all(color: t.line),
            radius: const BorderRadius.all(Radius.circular(16)),
            olcekle: true,
            child: SizedBox(
              height: 44,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SipIcon(k.ikon, boyut: 14, renk: on ? t.accentInk : t.ink),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      k.etiket,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(13, w: 600).copyWith(color: on ? t.accentInk : t.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var r = 0; r < kategoriler.length; r += 3) ...[
          if (r > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (var i = r; i < r + 3; i++) ...[
                if (i > r) const SizedBox(width: 8),
                // Bayinin listesi üçün katı olmayabilir: boş hücre satırı hizalı tutar.
                if (i < kategoriler.length) hucre(kategoriler[i]) else const Expanded(child: SizedBox()),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

/// Birim: menüden seçilir, "Diğer…" serbest metin açar (sahadaki "damacana" gibi değerler
/// kullanıcı başka bir şey seçmedikçe olduğu gibi geri yazılır).
class _BirimSecimi extends StatefulWidget {
  const _BirimSecimi({required this.taslak});

  final UrunTaslagi taslak;

  @override
  State<_BirimSecimi> createState() => _BirimSecimiState();
}

class _BirimSecimiState extends State<_BirimSecimi> {
  bool _serbest = false;
  late final TextEditingController _metin = TextEditingController(text: widget.taslak.birim);

  @override
  void dispose() {
    _metin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taslak = widget.taslak;
    if (!_serbest) {
      return BirimAlani(
        deger: taslak.birim,
        onSec: (v) => taslak.degistir(() => taslak.birim = v),
        onDiger: () => setState(() {
          _serbest = true;
          // Mevcut değerle DOLU açılır: "Diğer…"e basan bayi çoğu zaman var olanı düzeltmek ister.
          _metin.text = taslak.birim;
        }),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SipInput(
          controller: _metin,
          ipucu: 'Birimi yazın',
          otomatikOdak: true,
          onChanged: (v) => taslak.degistir(() => taslak.birim = v),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: SipMetinButon(
            etiket: 'Listeden seç',
            onTap: () => setState(() => _serbest = false),
          ),
        ),
      ],
    );
  }
}

/// Görsel önizleme + "Görsel ekle / Değiştir / Kaldır".
class _GorselAlani extends StatelessWidget {
  const _GorselAlani({
    required this.gorsel,
    required this.ikon,
    required this.onSec,
    required this.onKaldir,
  });

  final String? gorsel;
  final String ikon;
  final VoidCallback onSec;
  final VoidCallback onKaldir;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final yerTutucu = Center(child: SipIcon(ikon, boyut: 20, renk: t.ink));
    // Sunucudan inen `imageUrl` burada ÇİZİLMEZ: offline-first kurulumda pencere açılışında ağ
    // isteği yapılmaz. Yerel dosya silinmişse de yer tutucuya dönülür.
    final yerel = gorsel != null && !gorsel!.startsWith('http');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: SipRadius.br3,
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: t.ton,
              borderRadius: const BorderRadius.all(Radius.circular(16)),
            ),
            child: yerel
                ? Image.file(
                    File(gorsel!),
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => yerTutucu,
                  )
                : yerTutucu,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  gorsel == null ? 'Sipariş alırken ürün kartında görünür' : 'Görsel yüklendi',
                  style: SipText.metin(12.5, w: 500).copyWith(color: t.muted),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SipMetinButon(etiket: gorsel == null ? 'Görsel ekle' : 'Değiştir', onTap: onSec),
                    if (gorsel != null) ...[
                      const SizedBox(width: 8),
                      SipMetinButon(etiket: 'Kaldır', renk: t.danger, onTap: onKaldir),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
