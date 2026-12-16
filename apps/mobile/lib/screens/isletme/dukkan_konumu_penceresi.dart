// DÜKKÂN KONUMU PENCERESİ (kullanıcı isteği 2026-12-15).
//
// Üç yol, tek iğne: (1) haritada dükkânın yerine dokunmak, (2) adresi yazıp aramak ve çıkan
// adaylardan birini seçmek, (3) "Bulunduğum yeri kullan" (bayi dükkândaysa). Müşteri konumu
// penceresiyle (`musteri_konum_sheet.dart`) aynı parçaları kullanır: harita dikişi, aday satırı,
// seçenek satırı. Seçilen nokta sipariş haritasında dükkân işareti olarak çizilir.
//
// Pencere KAYDETMEZ, seçilen noktayı döner: yazım çağıranın işidir (yetki ve salt-okunur kip
// onda), böylece pencere test edilirken veritabanı gerekmez.

import 'package:drift/drift.dart' show BooleanExpressionOperators, OrderingTerm;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../konum/cihaz_konumu.dart';
import '../../repo/tenant_settings_repository.dart';
import '../../sync/geocode_api.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../customers/customer_location_picker.dart';
import '../customers/musteri_konum_sheet.dart' show KonumSecenekSatiri;
import '../orders/harita_icerigi.dart';
import '../orders/harita_tuvali.dart';
import 'atomlar/kart_atomlari.dart' show AyarKarti, AyarSatiri;

/// Pencerenin durumu: iğne, adaylar, çalışan iş. Gövde ile alt bölüm aynı nesneyi dinler.
class DukkanKonumSecimi extends ChangeNotifier {
  DukkanKonumSecimi({required this.db, HaritaNoktasi? kayitli})
      : _kayitli = kayitli,
        _igne = kayitli;

  final AppDatabase db;
  final HaritaNoktasi? _kayitli;

  HaritaNoktasi? _igne;
  bool _telefondan = false;
  List<AdresAdayi>? _adaylar;
  bool _calisiyor = false;
  HaritaKamerasi? _kamera;

  HaritaNoktasi? get igne => _igne;
  bool get telefondanMi => _telefondan;
  List<AdresAdayi>? get adaylar => _adaylar;
  bool get calisiyor => _calisiyor;

  /// İğne kayıtlı yerdeyse kaydetmek bir şey değiştirmez.
  bool get degisti =>
      _igne != null && (_igne!.lat != _kayitli?.lat || _igne!.lng != _kayitli?.lng);

  void kameraHazir(HaritaKamerasi kamera) {
    _kamera = kamera;
    final igne = _igne;
    if (igne != null) {
      kamera.odakla(igne, 17);
    } else {
      _baslangicaGit(kamera);
    }
  }

  /// İğne yokken başlangıç: en son konumlanan müşteri (aynı semt olması muhtemel), yoksa
  /// Türkiye geneli.
  Future<void> _baslangicaGit(HaritaKamerasi kamera) async {
    final son = await (db.select(db.customerAddresses)
          ..where((t) => t.lat.isNotNull() & t.lng.isNotNull() & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedOccurredAt)])
          ..limit(1))
        .getSingleOrNull();
    await (son == null
        ? kamera.odakla(const HaritaNoktasi(39.0, 35.0), 5)
        : kamera.odakla(HaritaNoktasi(son.lat!, son.lng!), 14));
  }

  void haritadan(HaritaNoktasi n) => _koy(n, telefon: false, odakla: false);

  void adaydan(AdresAdayi a) => _koy(HaritaNoktasi(a.lat, a.lng), telefon: false);

  void _koy(HaritaNoktasi n, {required bool telefon, bool odakla = true}) {
    _igne = n;
    _telefondan = telefon;
    if (odakla) _kamera?.odakla(n, 17);
    notifyListeners();
  }

  /// Cihazın konumu. Başarısızlıkta gerekçe döner; doğruluk düşükse uyarı döner ama iğne konur.
  Future<String?> telefondan() => _is(() async {
        final k = await cihazKonumuOku();
        _koy(HaritaNoktasi(k.lat, k.lng), telefon: true);
        return k.guvenilir ? null : konumDogrulukUyarisi(k.dogrulukM);
      });

  /// Yazılan adresten aday arar. Bulunamadıysa ya da servis yanıt vermediyse gerekçe döner.
  Future<String?> ara(String metin) => _is(() async {
        final liste = await adresAdaylariGetir(db, metin);
        _adaylar = liste;
        return liste.isEmpty ? konumBulunamadiMesaji : null;
      });

  Future<String?> _is(Future<String?> Function() govde) async {
    if (_calisiyor) return null;
    _calisiyor = true;
    notifyListeners();
    try {
      return await govde();
    } on KonumHatasi catch (e) {
      return e.mesaj;
    } on GeocodeException catch (e) {
      return e.message;
    } finally {
      _calisiyor = false;
      notifyListeners();
    }
  }
}

/// Pencereyi açar; "Konumu kaydet" denirse seçilen noktayı, vazgeçilirse null döner.
Future<HaritaNoktasi?> dukkanKonumuPenceresiAc(
  BuildContext context, {
  required AppDatabase db,
  HaritaNoktasi? kayitli,
  String? adres,
}) async {
  final secim = DukkanKonumSecimi(db: db, kayitli: kayitli);
  try {
    return await sipSheet<HaritaNoktasi>(
      context,
      baslik: kayitli == null ? 'Dükkân konumu' : 'Dükkân konumunu güncelle',
      govde: (_) => DukkanKonumGovdesi(secim: secim, adres: adres),
      altBolum: (ctx) => ListenableBuilder(
        listenable: secim,
        builder: (ctx, _) => SipButon(
          etiket: secim.igne == null ? 'Haritada bir nokta seçin' : 'Konumu kaydet',
          yukseklik: SipButonBoy.buyuk,
          onTap: secim.igne == null || !secim.degisti
              ? null
              : () => Navigator.of(ctx).pop(secim.igne),
        ),
      ),
    );
  } finally {
    secim.dispose();
  }
}

/// Pencerenin gövdesi: arama, harita, bulunduğum yer, adaylar.
class DukkanKonumGovdesi extends StatefulWidget {
  const DukkanKonumGovdesi({super.key, required this.secim, this.adres});

  final DukkanKonumSecimi secim;

  /// İşletme bilgilerindeki adres; arama kutusuna önceden yazılır.
  final String? adres;

  @override
  State<DukkanKonumGovdesi> createState() => _DukkanKonumGovdesiState();
}

class _DukkanKonumGovdesiState extends State<DukkanKonumGovdesi> {
  late final _arama = TextEditingController(text: widget.adres?.trim() ?? '');

  DukkanKonumSecimi get _secim => widget.secim;

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  Future<void> _bildir(Future<String?> is_) async {
    final gerekce = await is_;
    if (gerekce != null && mounted) SipToast.goster(context, gerekce);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ListenableBuilder(
      listenable: _secim,
      builder: (context, _) {
        final igne = _secim.igne;
        final adaylar = _secim.adaylar;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SipArama(
              controller: _arama,
              ipucu: 'Dükkânın adresini yazın',
              sesli: false,
              sondaki: SipMetinButon(
                etiket: 'Ara',
                onTap: _secim.calisiyor ? null : () => _bildir(_secim.ara(_arama.text)),
              ),
            ),
            if (adaylar != null && adaylar.isNotEmpty)
              for (final a in adaylar)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: AdaySatiri(aday: a, onSec: () => _secim.adaydan(a)),
                ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: SipRadius.br26,
              child: SizedBox(
                height: 230,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: haritaTuvaliUret(HaritaTuvaliAyari(
                        icerik: HaritaIcerigi(dukkan: igne),
                        koyu: t.koyu,
                        onDokunus: (_) {},
                        onHazir: _secim.kameraHazir,
                        onZeminDokunusu: _secim.haritadan,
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
                            child: Text('Dükkânın yerine dokunun',
                                style: SipText.metin(13, w: 700).copyWith(color: t.ink)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            KonumSecenekSatiri(
              ikon: 'LocateFixed',
              baslik: 'Bulunduğum yeri kullan',
              alt: 'Dükkândaysanız',
              secili: _secim.telefondanMi,
              onTap: _secim.calisiyor ? null : () => _bildir(_secim.telefondan()),
            ),
          ],
        );
      },
    );
  }
}

/// İşletme bilgilerindeki "Dükkân konumu" satırı: durumu yazar, dokununca pencereyi açar ve
/// seçilen noktayı kaydeder. Konum akışla okunur (başka cihazdan seçilen konum da görünür).
class DukkanKonumuSatiri extends StatefulWidget {
  const DukkanKonumuSatiri({
    super.key,
    required this.repo,
    required this.adres,
    this.writable = true,
    this.saltOkunurUyarisi = '',
  });

  final TenantSettingsRepository repo;

  /// Formdaki adres metni; arama kutusuna önceden yazılır.
  final String Function() adres;
  final bool writable;
  final String saltOkunurUyarisi;

  @override
  State<DukkanKonumuSatiri> createState() => _DukkanKonumuSatiriState();
}

class _DukkanKonumuSatiriState extends State<DukkanKonumuSatiri> {
  late final Stream<({double lat, double lng})?> _konum = watchDukkanKonumu(widget.repo.db);

  Future<void> _ac(({double lat, double lng})? kayitli) async {
    if (!widget.writable) {
      SipToast.goster(context, widget.saltOkunurUyarisi);
      return;
    }
    final secilen = await dukkanKonumuPenceresiAc(
      context,
      db: widget.repo.db,
      kayitli: kayitli == null ? null : HaritaNoktasi(kayitli.lat, kayitli.lng),
      adres: widget.adres(),
    );
    if (secilen == null) return;
    await widget.repo.dukkanKonumuKaydet((lat: secilen.lat, lng: secilen.lng));
    if (mounted) SipToast.goster(context, 'Dükkân konumu kaydedildi');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return StreamBuilder<({double lat, double lng})?>(
      stream: _konum,
      builder: (context, snap) {
        final k = snap.data;
        return AyarKarti(satirlar: [
          AyarSatiri(
            ikon: k == null ? 'MapPinPlus' : 'MapPinCheck',
            baslik: 'Dükkân konumu',
            altBaslik: k == null
                ? 'Haritadan seçin, siparişler haritasında görünür'
                : 'Kayıtlı, siparişler haritasında görünür',
            sag: SipMetinButon(
              etiket: k == null ? 'Seç' : 'Güncelle',
              // Prototip: "Güncelle" nötr hap (`bg-line/.06`, mürekkep).
              zemin: t.surface2,
              renk: t.ink,
              onTap: () => _ac(k),
            ),
            onTap: () => _ac(k),
          ),
        ]);
      },
    );
  }
}
