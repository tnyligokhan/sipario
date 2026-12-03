// Sipariş detayının ALT BÖLÜMLERİ — not, teslimat adresi, geçmiş siparişler.
// CSS: `.srow-not`, `.sdx-adres`, `.sdx-konum`, `.gec-*`. Kaynak: s-siparisler.jsx `SiparisDetay`.
//
// Detay ekranından ayrı durur: her biri KENDİ akışına abone bağımsız bir bölüm, detayın iskeleti
// ise yalnız sipariş + satır akışını birleştirir. Ayrıca detay dosyası 500 satır sınırını aşıyordu.

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../konum/cihaz_konumu.dart';
import '../../sync/geocode_api.dart' show GeocodeException;
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../customers/customer_form_ops.dart' show konumKaydet;
import '../customers/customer_location_picker.dart'
    show AdresAdayi, adresAdaylariGetir, konumBulunamadiMesaji, konumSecSheet;
import 'order_parts.dart';
import 'order_queries.dart';

/// CSS `.sdx-adres` + `.sdx-konum` — adres metni, konum durumu ve konum düğmeleri.
///
/// İKİ AYRI İŞ, İKİ AYRI DÜĞME (kullanıcı şikâyeti 2026-09-26: "Aktif siparişte adres konumunu
/// bulmuyor, güncel konumu kaydediyor"):
///  • ADRESTEN KONUM BUL — adres metni sunucuda kodlanır, adaylar listelenir, doğrusunu
///    kullanıcı seçer (müşteri detayındaki akışın aynısı). Siparişi dükkânda giren patron için
///    tek doğru yol budur.
///  • BULUNDUĞUM YERİ KAYDET / KONUM GÜNCELLE — cihazın GPS ölçümü (kullanıcı isteği
///    2026-07-29). Kurye kapıyı ilk kez bulduğunda oradadır; o an kaydedilen pin bir daha
///    hiçbir kuryenin aynı kapıyı aramamasını sağlar.
///
/// ESKİDEN tek düğme vardı ve konumsuz adreste de GPS yazıyordu: dükkânda basan patron
/// müşterinin kapısına DÜKKÂNIN konumunu kaydediyordu. 2026-07-28 kararı (aday seçtirmek
/// kuryeyi karar ekranına sokar) kullanıcı tarafından tersine çevrildi. Konum kayıtlıysa
/// yalnız GPS düzeltmesi kalır — kayıtlı pini adres aramasıyla ezmek sokak kesinliğine geri
/// dönmek olurdu.
class AdresBolumu extends StatefulWidget {
  const AdresBolumu({
    super.key,
    required this.db,
    required this.musteriId,
    this.writable = true,
  });

  final AppDatabase db;
  final String musteriId;

  /// Salt-okunur kipte düğme çizilir ama yazmaz (sebebini söyler) — Dilim 3 kararı:
  /// ana eylemler gizlenmez, kilit sebebini söyler.
  final bool writable;

  @override
  State<AdresBolumu> createState() => _AdresBolumuState();
}

class _AdresBolumuState extends State<AdresBolumu> {
  bool _calisiyor = false;

  AppDatabase get db => widget.db;
  String get musteriId => widget.musteriId;

  /// Tek müşterinin adres akışı — bütün adres tablosu okunmaz (bkz. [watchBirincilAdresler]).
  late final Stream<Map<String, AdresBilgi>> _adresler =
      watchBirincilAdresler(db, musteriId: musteriId);

  /// Konumun yazılacağı BİRİNCİL adres; yazma kapısı kapalıysa ya da adres yoksa sebebini
  /// söyler ve null döner.
  Future<CustomerAddressesData?> _hedefAdres() async {
    if (!widget.writable) {
      SipToast.goster(context, 'Aboneliğiniz sona erdiği için konum kaydedilemiyor');
      return null;
    }
    // İki ayrı `where` AND ile birleşir; `&` operatörü drift'in tam import'unu gerektirir ve
    // bu dosya yalnız `OrderingTerm` alıyor (ekran katmanı sözleşmesi).
    final sorgu = db.select(db.customerAddresses)
      ..where((t) => t.customerId.equals(musteriId))
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.isPrimary), (t) => OrderingTerm.asc(t.id)]);
    final adresler = await sorgu.get();
    if (!mounted) return null;
    if (adresler.isEmpty) {
      SipToast.goster(context, 'Önce müşteriye adres ekleyin');
      return null;
    }
    return adresler.first;
  }

  /// Adres metninden aday bulur; doğrusunu KULLANICI seçer (otomatik atama yok).
  ///
  /// "Bulunamadı" ile "servis arızası" AYRI cümlelerdir: ilkinde adres metni düzeltilmeli,
  /// ikincisinde beklenmeli (müşteri detayıyla aynı kural).
  Future<void> _adrestenBul() async {
    if (_calisiyor) return;
    final adres = await _hedefAdres();
    if (adres == null) return;

    setState(() => _calisiyor = true);
    final List<AdresAdayi> adaylar;
    try {
      adaylar = await adresAdaylariGetir(db, adres.addressText);
    } on GeocodeException catch (e) {
      if (mounted) {
        setState(() => _calisiyor = false);
        SipToast.goster(context, e.message);
      }
      return;
    }
    if (!mounted) return;
    setState(() => _calisiyor = false);

    if (adaylar.isEmpty) {
      SipToast.goster(context, konumBulunamadiMesaji);
      return;
    }
    final secim = await konumSecSheet(context, adaylar);
    if (secim == null) return;
    await konumKaydet(db, adres, secim.lat, secim.lng);
    if (mounted) SipToast.goster(context, 'Konum kaydedildi');
  }

  /// Cihazın bulunduğu noktayı müşterinin BİRİNCİL adresine yazar.
  ///
  /// Adres metni/etiket DEĞİŞMEZ — bu akış yalnız koordinat ekler (`konumKaydet` sözleşmesi).
  /// Zayıf ölçüm sessizce kaydedilmez: kurye "konum kayıtlı" yazısına güveniyor.
  Future<void> _konumGuncelle() async {
    if (_calisiyor) return;
    final adres = await _hedefAdres();
    if (adres == null) return;

    setState(() => _calisiyor = true);
    try {
      final konum = await cihazKonumuOku();
      await konumKaydet(db, adres, konum.lat, konum.lng);
      if (!mounted) return;
      SipToast.goster(
        context,
        konum.guvenilir
            ? 'Konum güncellendi'
            : 'Konum güncellendi. ${konumDogrulukUyarisi(konum.dogrulukM)}',
      );
    } on KonumHatasi catch (e) {
      if (mounted) SipToast.goster(context, e.mesaj);
    } finally {
      if (mounted) setState(() => _calisiyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return StreamBuilder<Map<String, AdresBilgi>>(
      stream: _adresler,
      initialData: const {},
      builder: (context, snap) {
        final adres = (snap.data ?? const {})[musteriId];
        if (adres == null) {
          return const SdxBos('Adres kayıtlı değil. Müşteri detayından ekleyebilirsiniz.');
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: SipSpace.x2, vertical: SipSpace.xl),
          decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.br2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: SipIcon(SipIcons.pin,
                    boyut: 15, kalinlik: 2.1, renk: adres.konumVar ? t.ok : t.muted),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(adres.tamMetin,
                        style: SipText.metin(13, w: 600, h: 1.45).copyWith(color: t.ink)),
                    const SizedBox(height: 3),
                    Text(
                      adres.konumVar
                          ? 'Konum kayıtlı (${adres.konumMetni})'
                          : 'Konum alınmamış',
                      style: SipText.metin(11, w: 700)
                          .copyWith(color: adres.konumVar ? t.ok : t.warn),
                    ),
                    const SizedBox(height: SipSpace.md),
                    if (_calisiyor)
                      const _KonumButonu(etiket: 'Konum alınıyor', calisiyor: true)
                    else
                      Wrap(
                        spacing: SipSpace.md,
                        runSpacing: SipSpace.md,
                        children: [
                          if (!adres.konumVar)
                            _KonumButonu(
                              etiket: 'Adresten Konum Bul',
                              ikon: SipIcons.search,
                              onTap: _adrestenBul,
                            ),
                          _KonumButonu(
                            etiket:
                                adres.konumVar ? 'Konum Güncelle' : 'Bulunduğum Yeri Kaydet',
                            onTap: _konumGuncelle,
                          ),
                        ],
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

/// Adres bölümündeki hap düğme (adresten bul · bulunduğum yer · güncelle).
///
/// Çalışırken metin DEĞİŞİR ve dokunuş kabul edilmez: GPS okuması ve adres araması saniyeler
/// sürebilir ve tepki vermeyen bir düğme sahada "bozuk" sayılıp üst üste dokunulur (her dokunuş
/// yeni bir istek açardı).
class _KonumButonu extends StatelessWidget {
  const _KonumButonu({
    required this.etiket,
    this.onTap,
    this.ikon = SipIcons.pin,
    this.calisiyor = false,
  });

  final String etiket;
  final VoidCallback? onTap;
  final String ikon;
  final bool calisiyor;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: calisiyor ? null : onTap,
      zemin: t.surface,
      basiliZemin: t.line,
      radius: SipRadius.brHap,
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.lg, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SipIcon(calisiyor ? SipIcons.clock : ikon,
              boyut: 13, kalinlik: 2.2, renk: calisiyor ? t.muted : t.accent),
          const SizedBox(width: 6),
          Text(
            etiket,
            style: SipText.metin(12, w: 800).copyWith(color: calisiyor ? t.muted : t.accent),
          ),
        ],
      ),
    );
  }
}
