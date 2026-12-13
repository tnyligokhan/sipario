// MÜŞTERİ KARTININ "ÖZEL FİYATLAR" BÖLÜMÜ ve FİYAT PENCERESİ — prototip `CustomerDetail`
// specials listesi + `PriceSheet` (dilim 5; ilk sürüm saha, 2026-11-05).
//
// Bayi bir üründe bu müşteriye listeden farklı birim fiyat tanımlar; sipariş girilirken o ürün
// kendiliğinden bu fiyatla sepete düşer. Yeni siparişlerde kullanılır, eski siparişler değişmez.
//
// YALNIZ ÜRÜN YÖNETİMİ YETKİSİNE AÇIK (`urunYonetimi`). Kapı çağıranda: menüde "Özel fiyat tanımla"
// yetkisizde çizilmez, bölümün satırları yetkisizde dokunulmaz.
//
// Bölüm yalnız tanımlı özel fiyat VARKEN çizilir (prototip); yeni fiyat menüden tanımlanır.

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_database.dart';
import '../../repo/customer_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../data/money.dart';
import '../orders/order_musteri_sorgulari.dart' show katalogSuz, watchKatalogUrunleri;
import 'customer_detail_cards.dart' show MusteriBolumBasligi;

/// Bir ürünün bu müşteriye fiyatı.
typedef OzelFiyat = ({Product urun, int kurus});

/// Müşterinin özel fiyatları, ürün adına göre. Fiyat `customers`ta, ürün `products`ta: iki
/// tablo birlikte izlenir. Silinmiş ürün elenir.
Stream<List<OzelFiyat>> watchOzelFiyatlar(AppDatabase db, String customerId) => db
    .customSelect('SELECT 1', readsFrom: {db.customers, db.products})
    .watch()
    .asyncMap((_) async {
      final fiyatlar = await CustomerRepository(db).musteriFiyatlariniOku(customerId);
      if (fiyatlar.bosMu) return const <OzelFiyat>[];
      final urunler = await (db.select(db.products)
            ..where((t) => t.id.isIn(fiyatlar.urunIdleri.toList()) & t.deletedAt.isNull()))
          .get();
      return [
        for (final u in urunler) (urun: u, kurus: fiyatlar.birimFiyat(u.id, u.unitPriceKurus)),
      ]..sort((a, b) => a.urun.name.compareTo(b.urun.name));
    });

/// Detaydaki "Özel fiyatlar" bölümü. [onAc] null ise satırlar dokunulmaz (yetkisiz).
class MusteriOzelFiyatlari extends StatefulWidget {
  const MusteriOzelFiyatlari({
    super.key,
    required this.db,
    required this.customerId,
    this.onAc,
  });

  final AppDatabase db;
  final String customerId;
  final void Function(Product urun)? onAc;

  @override
  State<MusteriOzelFiyatlari> createState() => _MusteriOzelFiyatlariState();
}

class _MusteriOzelFiyatlariState extends State<MusteriOzelFiyatlari> {
  late final Stream<List<OzelFiyat>> _akis = watchOzelFiyatlar(widget.db, widget.customerId);

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return StreamBuilder<List<OzelFiyat>>(
      stream: _akis,
      builder: (context, snap) {
        final liste = snap.data ?? const <OzelFiyat>[];
        if (liste.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const MusteriBolumBasligi('Özel fiyatlar'),
              const SizedBox(height: 12),
              SipKart(
                radius: SipRadius.br4,
                padding: const EdgeInsets.all(6),
                child: Column(
                  children: [
                    for (final f in liste)
                      SipDokun(
                        onTap: widget.onAc == null ? null : () => widget.onAc!(f.urun),
                        radius: SipRadius.br3,
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                f.urun.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SipText.metin(14.5, w: 700).copyWith(color: t.ink),
                              ),
                            ),
                            Text(
                              sipPara(f.urun.unitPriceKurus),
                              style: SipText.tutar(12.5, w: 600).copyWith(
                                color: t.faint,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: t.faint,
                              ),
                            ),
                            SizedBox(
                              width: 72,
                              child: Text(
                                sipPara(f.kurus),
                                textAlign: TextAlign.right,
                                style: SipText.tutar(15.5, w: 800).copyWith(color: t.ink),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Fiyat penceresi
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Pencerenin durumu: seçili ürün, arama, girilen fiyat. Gövde ile alt bölüm aynı nesneyi dinler.
class OzelFiyatTaslagi extends ChangeNotifier {
  OzelFiyatTaslagi({required this.db, required this.customerId, Product? urun})
      : _urun = urun,
        sabitUrun = urun != null;

  final AppDatabase db;
  final String customerId;

  /// Pencere bir ürünle açıldıysa ürün değiştirilemez.
  final bool sabitUrun;

  final TextEditingController arama = TextEditingController();
  final TextEditingController fiyat = TextEditingController();
  Product? _urun;
  int? _mevcut;

  Product? get urun => _urun;

  /// Bu üründe kayıtlı özel fiyat; yoksa null.
  int? get mevcut => _mevcut;

  /// Girilen fiyat (kuruş); boş ya da geçersizse null. Sıfır geçerlidir: bayi bedelsiz verebilir.
  int? get girilen {
    final m = fiyat.text.trim();
    return m.isEmpty ? null : parseKurus(m);
  }

  Future<void> urunSec(Product u) async {
    final fiyatlar = await CustomerRepository(db).musteriFiyatlariniOku(customerId);
    _urun = u;
    _mevcut = fiyatlar.urunIdleri.contains(u.id) ? fiyatlar.birimFiyat(u.id, u.unitPriceKurus) : null;
    fiyat.text = _mevcut == null ? '' : sipTutar(_mevcut!, simge: false);
    notifyListeners();
  }

  void urunuBirak() {
    if (sabitUrun) return;
    _urun = null;
    notifyListeners();
  }

  /// "%10 indirim" çipi: liste fiyatından yuvarlanmış tutar.
  void indirim(int yuzde) {
    final u = _urun;
    if (u == null) return;
    fiyat.text = sipTutar((u.unitPriceKurus * (100 - yuzde) / 100).round(), simge: false);
    notifyListeners();
  }

  void yazildi() => notifyListeners();

  Future<void> kaydet(int? kurus) =>
      CustomerRepository(db).musteriFiyatiKaydet(customerId, _urun!.id, kurus);

  @override
  void dispose() {
    arama.dispose();
    fiyat.dispose();
    super.dispose();
  }
}

/// Fiyat penceresini açar. [urun] verilirse o ürünün fiyatı açılır; verilmezse önce ürün sorulur.
/// Kaydedilince ya da kaldırılınca bildirim metni döner.
Future<String?> ozelFiyatSheetAc(
  BuildContext context, {
  required AppDatabase db,
  required String customerId,
  required String musteriAd,
  Product? urun,
}) async {
  final taslak = OzelFiyatTaslagi(db: db, customerId: customerId);
  if (urun != null) await taslak.urunSec(urun);
  if (!context.mounted) {
    taslak.dispose();
    return null;
  }
  try {
    return await sipSheet<String>(
      context,
      baslik: 'Özel fiyat',
      tam: urun == null,
      govde: (ctx) => _FiyatGovde(taslak: taslak, musteriAd: musteriAd, sabit: urun != null),
      altBolum: (ctx) => ListenableBuilder(
        listenable: taslak,
        builder: (ctx, _) {
          final u = taslak.urun;
          if (u == null) return const SizedBox.shrink();
          final n = taslak.girilen;
          final ayni = n == u.unitPriceKurus;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SipButon(
                etiket: n == null
                    ? 'Fiyat girin'
                    : (ayni ? 'Liste fiyatıyla aynı' : '${sipPara(n)} olarak kaydet'),
                yukseklik: SipButonBoy.buyuk,
                onTap: n == null || ayni
                    ? null
                    : () async {
                        await taslak.kaydet(n);
                        if (ctx.mounted) Navigator.of(ctx).pop('Özel fiyat kaydedildi');
                      },
              ),
              if (taslak.mevcut != null)
                SipDokun(
                  onTap: () async {
                    await taslak.kaydet(null);
                    if (ctx.mounted) Navigator.of(ctx).pop('Liste fiyatına dönüldü');
                  },
                  radius: SipRadius.brHap,
                  child: SizedBox(
                    height: 44,
                    child: Center(
                      child: Text('Liste fiyatına döndür',
                          style: SipText.metin(14, w: 700).copyWith(color: ctx.sip.danger)),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  } finally {
    taslak.dispose();
  }
}

class _FiyatGovde extends StatefulWidget {
  const _FiyatGovde({required this.taslak, required this.musteriAd, required this.sabit});

  final OzelFiyatTaslagi taslak;
  final String musteriAd;
  final bool sabit;

  @override
  State<_FiyatGovde> createState() => _FiyatGovdeState();
}

class _FiyatGovdeState extends State<_FiyatGovde> {
  late final Stream<List<Product>> _urunler = watchKatalogUrunleri(widget.taslak.db);
  late final Stream<List<OzelFiyat>> _ozel =
      watchOzelFiyatlar(widget.taslak.db, widget.taslak.customerId);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.taslak,
        builder: (context, _) {
          final u = widget.taslak.urun;
          return u == null ? _urunSecimi(context) : _fiyatGirisi(context, u);
        },
      );

  Widget _urunSecimi(BuildContext context) {
    final t = context.sip;
    final taslak = widget.taslak;
    return StreamBuilder<List<OzelFiyat>>(
      stream: _ozel,
      builder: (context, ozelSnap) {
        final ozel = {for (final f in ozelSnap.data ?? const <OzelFiyat>[]) f.urun.id: f.kurus};
        return StreamBuilder<List<Product>>(
          stream: _urunler,
          initialData: const [],
          builder: (context, snap) {
            final liste = katalogSuz(snap.data ?? const [], taslak.arama.text);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text('${widget.musteriAd} için hangi ürün',
                      style: SipText.metin(13.5).copyWith(color: t.muted)),
                ),
                const SizedBox(height: 16),
                SipArama(
                  controller: taslak.arama,
                  ipucu: 'Ürün ara',
                  onChanged: (_) => taslak.yazildi(),
                  onTemizle: () {
                    taslak.arama.clear();
                    taslak.yazildi();
                  },
                ),
                const SizedBox(height: 16),
                if (liste.isEmpty)
                  const SipBosDurum(
                    ikon: 'SearchX',
                    baslik: 'Ürün bulunamadı',
                    aciklama: 'Farklı bir arama deneyin',
                  )
                else
                  for (final p in liste)
                    SipDokun(
                      onTap: () => taslak.urunSec(p),
                      radius: SipRadius.br20,
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          SipIkonKutu(ikon: 'Package', cap: 44, radius: 16, zemin: t.ton),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: SipText.metin(14.5, w: 700).copyWith(color: t.ink)),
                                Text('Liste ${sipPara(p.unitPriceKurus)}',
                                    style: SipText.tutar(12, w: 600).copyWith(color: t.muted)),
                              ],
                            ),
                          ),
                          if (ozel[p.id] case final k?)
                            SipPil(etiket: sipPara(k), ikon: 'Tag', renk: t.ink, zemin: t.ton2)
                          else
                            SipIcon('ChevronRight', boyut: 17, renk: t.faint),
                        ],
                      ),
                    ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _fiyatGirisi(BuildContext context, Product u) {
    final t = context.sip;
    final taslak = widget.taslak;
    final n = taslak.girilen;
    final fark = n == null ? 0 : u.unitPriceKurus - n;
    final yuzde = u.unitPriceKurus == 0 || n == null ? 0 : ((fark / u.unitPriceKurus) * 100).round();
    final aciklama = n == null || n == u.unitPriceKurus
        ? 'Yeni siparişlerde bu fiyat kullanılır, eski siparişler değişmez'
        : (fark > 0
            ? 'Adet başına ${sipPara(fark)} indirim, %$yuzde'
            : 'Liste fiyatından ${sipPara(-fark)} fazla');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SipDokun(
          onTap: widget.sabit ? null : taslak.urunuBirak,
          zemin: t.bg,
          radius: SipRadius.br24,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SipIkonKutu(ikon: 'Package', cap: 48, radius: 17, ikonBoyut: 19, zemin: t.ton),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(15, w: 700).copyWith(color: t.ink)),
                    Text('Liste fiyatı ${sipPara(u.unitPriceKurus)} · ${widget.musteriAd}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.tutar(12.5, w: 600).copyWith(color: t.muted)),
                  ],
                ),
              ),
              if (!widget.sabit)
                Text('Değiştir', style: SipText.metin(12.5, w: 700).copyWith(color: t.muted)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SipTutarAlani(
          controller: taslak.fiyat,
          etiket: 'Bu müşteriye fiyat',
          ipucu: sipTutar(u.unitPriceKurus, simge: false),
          otomatikOdak: true,
          klavye: const TextInputType.numberWithOptions(decimal: true),
          girdiFiltreleri: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          onChanged: (_) => taslak.yazildi(),
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in const [5, 10, 15, 20])
              SipCip(
                etiket: '%$d indirim',
                secili: n == (u.unitPriceKurus * (100 - d) / 100).round(),
                ton: t.ton2,
                onTap: () => taslak.indirim(d),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(aciklama,
            textAlign: TextAlign.center,
            style: SipText.tutar(13, w: 600).copyWith(color: t.muted)),
      ],
    );
  }
}
