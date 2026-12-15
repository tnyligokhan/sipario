// MÜŞTERİ KONUMU PENCERESİ — prototip `LocSheet` (dilim 5).
//
// Üç yol, tek iğne: (1) haritada kapının yerine dokunmak, (2) "Bulunduğum yeri kullan" (kurye
// kapıdaysa), (3) adresten bulunan adaylardan birini seçmek (ENVANTER C: konum adayları bu
// pencerenin içinde). Konum adresten OTOMATİK atanmaz; iğneyi kullanıcı koyar, "Konumu kaydet"
// yalnız koordinatı yazar (adres metni değişmez).
//
// Harita sahte MiniMap değil gerçek haritadır (Yandex) ve tek dikişten geçer
// ([haritaTuvaliUret]); widget testleri dikişe sahte tuval takar.

import 'package:drift/drift.dart' show BooleanExpressionOperators, OrderingTerm;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../konum/cihaz_konumu.dart';
import '../../sync/geocode_api.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../orders/harita_icerigi.dart';
import '../orders/harita_tuvali.dart';
import 'customer_form_ops.dart' show konumKaydet;
import 'customer_location_picker.dart';

/// İğnenin nereden geldiği — seçili satır işaretlensin diye.
enum KonumKaynagi { harita, telefon, adres }

/// Pencerenin durumu: iğne, kaynağı, adres adayları, çalışan iş. Gövde ile alt bölüm aynı
/// nesneyi dinler.
class KonumSecimi extends ChangeNotifier {
  KonumSecimi({required this.db, required this.adres})
      : _igne = adres.lat != null && adres.lng != null
            ? HaritaNoktasi(adres.lat!, adres.lng!)
            : null;

  final AppDatabase db;
  final CustomerAddressesData adres;

  HaritaNoktasi? _igne;
  KonumKaynagi? _kaynak;
  List<AdresAdayi>? _adaylar;
  bool _calisiyor = false;
  HaritaKamerasi? _kamera;

  HaritaNoktasi? get igne => _igne;
  KonumKaynagi? get kaynak => _kaynak;
  List<AdresAdayi>? get adaylar => _adaylar;
  bool get calisiyor => _calisiyor;

  /// İğne başta kayıtlı konumdaysa kaydetmek bir şey değiştirmez.
  bool get degisti =>
      _igne != null && (_igne!.lat != adres.lat || _igne!.lng != adres.lng);

  void kameraHazir(HaritaKamerasi kamera) {
    _kamera = kamera;
    final igne = _igne;
    if (igne != null) {
      kamera.odakla(igne, 17);
    } else {
      _baslangicaGit(kamera);
    }
  }

  /// İğne yokken haritanın başlangıcı: bu bayinin en son konumlanan müşterisi (aynı mahalle
  /// olması muhtemel); hiç yoksa Türkiye geneli.
  Future<void> _baslangicaGit(HaritaKamerasi kamera) async {
    final son = await (db.select(db.customerAddresses)
          ..where((t) => t.lat.isNotNull() & t.lng.isNotNull() & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedOccurredAt)])
          ..limit(1))
        .getSingleOrNull();
    if (son == null) {
      await kamera.odakla(const HaritaNoktasi(39.0, 35.0), 5);
    } else {
      await kamera.odakla(HaritaNoktasi(son.lat!, son.lng!), 14);
    }
  }

  void haritadan(HaritaNoktasi n) => _koy(n, KonumKaynagi.harita, odakla: false);

  void adaydan(AdresAdayi a) => _koy(HaritaNoktasi(a.lat, a.lng), KonumKaynagi.adres);

  void _koy(HaritaNoktasi n, KonumKaynagi k, {bool odakla = true}) {
    _igne = n;
    _kaynak = k;
    if (odakla) _kamera?.odakla(n, 17);
    notifyListeners();
  }

  /// Cihazın konumu. Başarısızlıkta gerekçe döner; doğruluk düşükse uyarı döner ama iğne konur.
  Future<String?> telefondan() async {
    if (_calisiyor) return null;
    _calisiyor = true;
    notifyListeners();
    try {
      final k = await cihazKonumuOku();
      _koy(HaritaNoktasi(k.lat, k.lng), KonumKaynagi.telefon);
      return k.guvenilir ? null : konumDogrulukUyarisi(k.dogrulukM);
    } on KonumHatasi catch (e) {
      return e.mesaj;
    } finally {
      _calisiyor = false;
      notifyListeners();
    }
  }

  /// Adresten aday arar. Bulunamadıysa ya da servis yanıt vermediyse gerekçe döner.
  Future<String?> adrestenBul() async {
    if (_calisiyor) return null;
    _calisiyor = true;
    notifyListeners();
    try {
      final liste = await adresAdaylariGetir(db, adres.addressText);
      _adaylar = liste;
      return liste.isEmpty ? konumBulunamadiMesaji : null;
    } on GeocodeException catch (e) {
      return e.message;
    } finally {
      _calisiyor = false;
      notifyListeners();
    }
  }

  Future<void> kaydet() => konumKaydet(db, adres, _igne!.lat, _igne!.lng);
}

/// Konum penceresini açar; kaydedildiyse true döner.
Future<bool?> musteriKonumSheetAc(
  BuildContext context, {
  required AppDatabase db,
  required String musteriAd,
  required CustomerAddressesData adres,
  String? ilce,
}) async {
  final secim = KonumSecimi(db: db, adres: adres);
  final kayitli = adres.lat != null && adres.lng != null;
  try {
    return await sipSheet<bool>(
      context,
      baslik: kayitli ? 'Konumu güncelle' : 'Konum ekle',
      govde: (ctx) => _KonumGovde(secim: secim, musteriAd: musteriAd, ilce: ilce),
      altBolum: (ctx) => ListenableBuilder(
        listenable: secim,
        builder: (ctx, _) => SipButon(
          etiket: secim.igne == null ? 'Haritada bir nokta seçin' : 'Konumu kaydet',
          yukseklik: SipButonBoy.buyuk,
          onTap: secim.igne == null || !secim.degisti
              ? null
              : () async {
                  await secim.kaydet();
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                },
        ),
      ),
    );
  } finally {
    secim.dispose();
  }
}

class _KonumGovde extends StatelessWidget {
  const _KonumGovde({required this.secim, required this.musteriAd, this.ilce});

  final KonumSecimi secim;
  final String musteriAd;
  final String? ilce;

  Future<void> _bildir(BuildContext context, Future<String?> is_) async {
    final gerekce = await is_;
    if (gerekce != null && context.mounted) SipToast.goster(context, gerekce);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final metin = secim.adres.addressText.trim();
    final i = ilce?.trim() ?? '';
    return ListenableBuilder(
      listenable: secim,
      builder: (context, _) {
        final igne = secim.igne;
        final adaylar = secim.adaylar;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                metin.isEmpty ? 'Adres girilmemiş' : (i.isEmpty ? metin : '$metin, $i'),
                style: SipText.metin(13.5).copyWith(color: t.muted),
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: SipRadius.br26,
              child: SizedBox(
                height: 230,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: haritaTuvaliUret(HaritaTuvaliAyari(
                        icerik: HaritaIcerigi(
                          duraklar: [
                            if (igne != null)
                              DurakIsareti(
                                id: 'durak:konum',
                                no: 1,
                                nokta: igne,
                                ad: musteriAd,
                                secili: true,
                              ),
                          ],
                        ),
                        koyu: t.koyu,
                        onDokunus: (_) {},
                        onHazir: secim.kameraHazir,
                        onZeminDokunusu: secim.haritadan,
                      )),
                    ),
                    if (igne == null)
                      Positioned(
                        left: 24,
                        right: 24,
                        top: 95,
                        child: IgnorePointer(
                          child: Container(
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: t.surface.withValues(alpha: .9),
                              borderRadius: SipRadius.brHap,
                            ),
                            child: Text('Kapının yerine dokunun',
                                style: SipText.metin(13, w: 700).copyWith(color: t.ink)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            KonumSecenekSatiri(
              ikon: 'LocateFixed',
              baslik: 'Bulunduğum yeri kullan',
              alt: 'Müşterinin kapısındaysanız',
              secili: secim.kaynak == KonumKaynagi.telefon,
              onTap: secim.calisiyor ? null : () => _bildir(context, secim.telefondan()),
            ),
            if (metin.isNotEmpty) ...[
              const SizedBox(height: 8),
              KonumSecenekSatiri(
                ikon: 'Search',
                baslik: 'Adresten bul',
                alt: 'Doğru adresi siz seçersiniz',
                secili: secim.kaynak == KonumKaynagi.adres,
                onTap: secim.calisiyor ? null : () => _bildir(context, secim.adrestenBul()),
              ),
            ],
            if (adaylar != null && adaylar.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final a in adaylar)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: AdaySatiri(aday: a, onSec: () => secim.adaydan(a)),
                ),
            ],
          ],
        );
      },
    );
  }
}

/// Prototip seçenek hapı: yuvarlak ikon + başlık/alt yazı; seçiliyken ton zemin ve onay işareti.
/// Dükkân konumu penceresi de kullanır.
class KonumSecenekSatiri extends StatelessWidget {
  const KonumSecenekSatiri({
    super.key,
    required this.ikon,
    required this.baslik,
    required this.alt,
    required this.secili,
    required this.onTap,
  });

  final String ikon;
  final String baslik;
  final String alt;
  final bool secili;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: secili ? t.ton : t.bg,
      radius: SipRadius.brHap,
      olcekle: true,
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          SipIkonKutu(ikon: ikon, cap: 40, ikonBoyut: 18, zemin: t.surface),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: SipText.metin(14, w: 700).copyWith(color: t.ink)),
                Text(alt, style: SipText.metin(12).copyWith(color: t.muted)),
              ],
            ),
          ),
          if (secili) SipIcon('Check', boyut: 18, kalinlik: 2.6, renk: t.ink),
        ],
      ),
    );
  }
}
