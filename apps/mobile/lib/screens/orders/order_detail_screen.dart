// Sipariş detayı + TESLİM KAPATMA — CSS `.sdx-*`, `.sd-*`, `.gec-*`.
// Kaynak: s-siparisler.jsx `SiparisDetay`.
//
// Tasarımda detay alttan açılan TAM SHEET'tir → [siparisDetaySheetAc]. [OrderDetailScreen] aynı
// gövdeyi tam sayfa olarak sarar (derin bağlantı ve testler için); ikisi de tek gövdeyi paylaşır,
// böylece iki yüzey ayrışamaz.
//
// Teslim, ödeme tipini sorar ve `OrderRepository.deliver` ile parayı deftere TEK
// transaction'da düşürür (FAZ 3/4). İnternetsiz saniyeler içinde biter — hiçbir ağ çağrısı
// beklenmez (BRIEF); kayıt outbox'a düşer, senkron sonra taşır.
//
// Üst şerit (`.sdx-head`: kod rozetleri · durum pili · kurye çipi) `order_detail_basligi.dart`ta,
// eylem düğmeleri `order_detail_eylemler.dart`ta — ikisi de 500 satır kuralı için ayrıldı.
// Bu dosya GÖVDEYİ kurar: kalemler · not · adres · geçmiş · teslim/iptal.

import 'package:flutter/material.dart';

import '../../rehber/rehber_modeli.dart';
import '../../rehber/rehber_sahne.dart';
import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../customers/customer_form_screen.dart' show musteriDuzenleSheet;
import 'bilgilendirme_mesaji.dart';
import 'iptal_onayi.dart';
import 'musteri_eylemleri.dart' show MusteriEylemSeridi;
import 'order_detail_basligi.dart';
import 'order_detail_eylemler.dart';
import 'order_detail_parts.dart';
import 'order_edit_sheet.dart';
import 'order_parts.dart';
import 'order_queries.dart';
import 'teslim_akisi.dart';

export 'order_queries.dart'
    show
        odemeTipiEtiketi,
        odemeTipiSecilebilir,
        odemeTipleri,
        saatBicimi,
        teslimOdemeTipleri;

/// Detayı tasarımdaki gibi alttan TAM SHEET olarak açar.
///
/// Sheet BAŞLIĞI müşteri adıdır (tasarım `<Sheet tam baslik={o.musteriAd}>`, s-siparisler.jsx:466).
/// Başlık geçmediği sürece `sipSheet` üst şeridi hiç çizmiyordu — tutamaç, başlık ve KAPAT (X)
/// düğmesi birlikte kayboluyor, kullanıcının sheet'i kapatacak görünür bir düğmesi kalmıyordu.
/// [baslik] verilmezse tek atış okunur; çağıranın elinde ad varsa (liste satırı) o geçirilir.
Future<void> siparisDetaySheetAc(
  BuildContext context, {
  required AppDatabase db,
  required String orderId,
  required bool writable,
  bool canAssign = false,
  String? baslik,
}) async {
  final ad = baslik ?? await siparisBasligi(db, orderId);
  if (!context.mounted) return;
  await sipSheet<void>(
    context,
    tam: true,
    baslik: ad,
    // REHBER TURU SHEET'İN GÖVDESİNE SARILIR, `OrderDetailScreen`e değil: sahada detay HER
    // ZAMAN sheet olarak açılıyor (tam sayfa sarmalayıcı yalnız test/derin bağlantı yolu).
    // Turu yalnız sınıfa bağlasaydık hiç oynamazdı — bu depoda güncelleme bandı tam olarak
    // böyle aylarca ağaca bağlanmadan durdu.
    //
    // Bu turun adımlarının hepsi BAĞSIZDIR (ekranın ortasında kart): sheet açılış animasyonu
    // sürerken alınan bir dikdörtgen yanlış yeri işaret ederdi.
    govde: (ctx) => RehberSahne(
      yuzey: RehberYuzey.siparisDetay,
      kuryeMi: rehberKuryeKipi,
      child: SiparisDetayGovde(
        db: db,
        orderId: orderId,
        writable: writable,
        canAssign: canAssign,
      ),
    ),
  );
}

/// Tam sayfa sarmalayıcı. Sheet ile AYNI gövdeyi çizer.
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({
    super.key,
    required this.db,
    required this.orderId,
    required this.writable,
    this.canAssign = false,
  });

  final AppDatabase db;
  final String orderId;
  final bool writable;

  /// Sipariş kuryeye atanabilir mi (K2: yönetici VE bayide aktif kurye var). Tek kişilikte false.
  final bool canAssign;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Scaffold(
      backgroundColor: t.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SipUst(baslik: 'Sipariş', onGeri: () => Navigator.of(context).maybePop()),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                    SipSpace.govde, 0, SipSpace.govde, SipSpace.x5),
                child: SiparisDetayGovde(
                  db: db,
                  orderId: orderId,
                  writable: writable,
                  canAssign: canAssign,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SiparisDetayGovde extends StatelessWidget {
  const SiparisDetayGovde({
    super.key,
    required this.db,
    required this.orderId,
    required this.writable,
    this.canAssign = false,
  });

  final AppDatabase db;
  final String orderId;
  final bool writable;
  final bool canAssign;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Order?>(
      stream: (db.select(db.orders)..where((t) => t.id.equals(orderId))).watchSingleOrNull(),
      builder: (context, snap) {
        final order = snap.data;
        if (order == null) return const SipIskelet(adet: 3);
        return StreamBuilder<List<OrderLine>>(
          stream: watchOrderLines(db, orderId),
          initialData: const [],
          builder: (context, lineSnap) => _Govde(
            db: db,
            order: order,
            satirlar: lineSnap.data ?? const [],
            writable: writable,
            canAssign: canAssign,
          ),
        );
      },
    );
  }
}

class _Govde extends StatelessWidget {
  const _Govde({
    required this.db,
    required this.order,
    required this.satirlar,
    required this.writable,
    required this.canAssign,
  });

  final AppDatabase db;
  final Order order;
  final List<OrderLine> satirlar;
  final bool writable;
  final bool canAssign;

  bool get _acik => order.status == 'open';
  bool get _duzenlenebilir => writable && _acik;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final musteriId = order.customerId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── .sdx-head ─────────────────────────────────────────────────────────────────────
        SiparisDetayBasligi(
          db: db,
          order: order,
          canAssign: canAssign,
          duzenlenebilir: _duzenlenebilir,
        ),

        // ── Bekleyen iptal talebi (2026-08-22) ────────────────────────────────────────────
        // BANT EN ÜSTTE: bildirime dokunup gelen patronun karar düğmesini araması gerekmez.
        IptalTalebiBandi(db: db, order: order, writable: writable),

        // ── Ara / WhatsApp / Konum (2026-12-03) ────────────────────────────────────────────
        // Prototipte bu üçlü sipariş detayının müşteri kartındadır; yeni sipariş kartında yok.
        if (musteriId != null) _MusteriEylemleri(db: db, musteriId: musteriId),

        // ── Kalemler ──────────────────────────────────────────────────────────────────────
        SdxSec(
          'Sipariş Kalemleri',
          sag: _duzenlenebilir
              ? SdxLink(
                  etiket: 'Düzenle',
                  onTap: () async {
                    final kaydedildi = await siparisDuzenleSheetAc(
                      context,
                      db: db,
                      orderId: order.id,
                      satirlar: satirlar,
                    );
                    if (kaydedildi == true && context.mounted) {
                      SipToast.goster(context, 'Sipariş güncellendi');
                    }
                  },
                )
              : null,
        ),
        SdKart(
          toplamKurus: satirlarToplami(satirlar),
          satirlar: [
            for (final l in satirlar)
              SdSatiri(
                ad: l.productName,
                // Tasarım `{r.adet} {r.birim} × {fmtTL(r.fiyat)}` (s-siparisler.jsx:478) —
                // BİRİM düşerse "3 × 120,00 ₺" koli mi kg mı adet mi belli olmaz.
                altMetin: '${serbestMi(l) ? 'tek seferlik' : '${l.qty} ${l.unit ?? 'adet'} × '
                    '${sipTutar(l.unitPriceKurus)}'}'
                    '${l.discountKurus > 0 ? ', iskonto ${sipTutar(l.discountKurus)}' : ''}',
                tutarKurus: l.lineTotalKurus,
                // SATIR NOTU burada görünmek ZORUNDA: siparişi hazırlayan/götüren kişi kalemleri
                // bu ekrandan okur. Not girilip okunmadığı bir yer, notun hiç girilmemesiyle
                // aynı kapıya çıkar.
                not: l.note,
              ),
          ],
        ),

        // ── Not ───────────────────────────────────────────────────────────────────────────
        NotBolumu(db: db, order: order, duzenlenebilir: _duzenlenebilir),

        // ── Adres + geçmiş (yalnız müşterili siparişte) ────────────────────────────────────
        if (musteriId != null) ...[
          SdxSec(
            'Teslimat Adresi',
            // Tasarım s-siparisler.jsx:506. Adres yanlışsa düzeltmenin yeri müşteri kaydıdır;
            // sipariş detayından çıkıp müşteriyi aramak zorunda kalmasın. Form sheet'i
            // `screens/customers/`de yaşıyor — buradan yalnız ÇAĞRILIR.
            sag: _duzenlenebilir
                ? SdxLink(
                    etiket: 'Müşteriyi Düzenle',
                    onTap: () => _musteriDuzenle(context, musteriId),
                  )
                : null,
          ),
          // `writable` (abonelik kilidi) geçilir, `_duzenlenebilir` DEĞİL: konum güncelleme
          // KAPALI siparişte de anlamlıdır — kurye teslim ettikten sonra da kapının önündedir
          // ve o pini bir sonraki teslimat için düzeltebilir.
          AdresBolumu(db: db, musteriId: musteriId, writable: writable),
          GecmisBolumu(db: db, musteriId: musteriId, orderId: order.id),
        ],

        // ── .sd-odendi ────────────────────────────────────────────────────────────────────
        if (order.paymentType != null) ...[
          const SizedBox(height: SipSpace.lg),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: SipSpace.x2, vertical: 11),
            decoration: BoxDecoration(color: t.okSoft, borderRadius: SipRadius.br2),
            child: Row(
              children: [
                SipIcon(SipIcons.check, boyut: 16, kalinlik: 2.4, renk: t.ok),
                const SizedBox(width: SipSpace.md),
                Expanded(
                  child: Text('${odemeTipiEtiketi(order.paymentType!)} ile ödendi',
                      style: SipText.metin(13, w: 700).copyWith(color: t.ok)),
                ),
              ],
            ),
          ),
        ],

        // Kalan borç — `.sd-odendi`nin karşılığı. Veresiye/kısmi teslimde ekranda borçtan tek
        // kelime yoktu (saha hatası 2026-07-29); kutu yalnız borç varken çizilir.
        SiparisBorcKutusu(db: db, order: order),

        // Müşteriye mesaj: eylem kümesinin başı. Mesaj, tahsilat ve teslim aynı anın işleridir.
        if (musteriId != null)
          BilgilendirmeMesajiBolumu(
            db: db,
            order: order,
            satirlar: satirlar,
            musteriId: musteriId,
          ),

        // Sipariş DIŞI borç tahsilatı — teslim edilmiş siparişte de görünür (asıl kullanım anı
        // odur: veresiye teslim, sonra tahsilat). Gerekçeler `SiparisTahsilatButonu` başlığında.
        if (musteriId != null)
          SiparisTahsilatButonu(db: db, customerId: musteriId, writable: writable),

        // ── .sdx-duzen-btns ───────────────────────────────────────────────────────────────
        if (_duzenlenebilir) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              // ETİKET VE DAVRANIŞ YETKİYE BAĞLI (2026-08-22): yönetici "İptal Et" görür ve
              // iptal eder, kurye "İptal İste" görür ve patronun onayına düşen bir talep
              // açar. Karar `iptal_onayi.dart`ta — bu ekran yalnız yerini verir.
              Expanded(
                child: IptalButonu(
                  db: db,
                  orderId: order.id,
                  onBitti: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(width: SipSpace.md),
              Expanded(
                flex: 2,
                child: SipButon(
                  etiket: 'Teslim Et',
                  yukseklik: 44,
                  onTap: () => _teslimEt(context),
                ),
              ),
            ],
          ),
        ] else if (!writable && _acik) ...[
          const SizedBox(height: 18),
          const SipNotKutusu(
            metin: 'Aboneliğiniz sona erdiği için teslim ve iptal yapılamıyor',
            ikon: SipIcons.lock,
            tur: SipNotTuru.hata,
          ),
        ],
      ],
    );
  }

  /// Teslim + KISMİ ÖDEME + İSKONTO: sheet ne kadar tahsil edildiğini VE ne kadar kırıldığını
  /// döner. `deliver` alınan parayı `payment`, kırılanı `discount` olarak yazar; ikisinden de
  /// artan fark ödenmemiş `debit` olarak borçta durur (kalan borç için ayrı kayıt YOK).
  ///
  /// AKIŞIN KENDİSİ ARTIK BURADA DEĞİL ([TeslimAkisi], 2026-08-18): aynı teslim liste
  /// kartındaki dördüncü eylem düğmesinden de başlatılıyor. İki giriş, TEK kapı — ayrı
  /// yazılsalardı bakiye okuma, iskonto yetkisi ve özet metni zamanla ayrışırdı.
  Future<void> _teslimEt(BuildContext context) async {
    final yazildi = await TeslimAkisi.satirdan(db: db, siparis: order, satirlar: satirlar)
        .calistir(context);
    if (!yazildi || !context.mounted) return;
    Navigator.of(context).maybePop();
  }

  /// "Müşteriyi Düzenle" — form `screens/customers/`de. Sheet kayıt + telefonlar + adresi HAZIR
  /// ister; üçü tek okumada toplanır (o dosya BAŞKA ajanın alanı, imzasına dokunulmaz).
  Future<void> _musteriDuzenle(BuildContext context, String musteriId) async {
    final veri = await musteriDuzenleVerisiOku(db, musteriId);
    if (!context.mounted) return;
    if (veri == null) {
      SipToast.goster(context, 'Müşteri kaydı bulunamadı');
      return;
    }
    final ok = await musteriDuzenleSheet(
      context,
      db: db,
      musteri: veri.musteri,
      telefonlar: veri.telefonlar,
      adres: veri.adres,
    );
    if (ok == true && context.mounted) {
      SipToast.goster(context, 'Müşteri bilgileri güncellendi');
    }
  }

  // `_iptalEt` BURADAN KALKTI (2026-08-22) → `iptal_onayi.dart` → [IptalButonu]. Yetki kapısı
  // artık DÜĞMENİN ETİKETİNDE de yaşıyor: yapamayacağı işi vaat eden bir düğmeye dokunup
  // reddi okumak, kuryeye "uygulama bozuk" dedirtiyordu.
}

/// Detaydaki Ara / WhatsApp / Konum şeridi — müşterinin adı, birincil telefonu ve adresiyle.
class _MusteriEylemleri extends StatefulWidget {
  const _MusteriEylemleri({required this.db, required this.musteriId});

  final AppDatabase db;
  final String musteriId;

  @override
  State<_MusteriEylemleri> createState() => _MusteriEylemleriState();
}

class _MusteriEylemleriState extends State<_MusteriEylemleri> {
  late final Stream<Customer?> _musteri = (widget.db.select(widget.db.customers)
        ..where((t) => t.id.equals(widget.musteriId)))
      .watchSingleOrNull();
  late final Stream<Map<String, String>> _telefon =
      watchBirincilTelefonlar(widget.db, musteriId: widget.musteriId);
  late final Stream<Map<String, AdresBilgi>> _adres =
      watchBirincilAdresler(widget.db, musteriId: widget.musteriId);

  @override
  Widget build(BuildContext context) => StreamBuilder<Customer?>(
        stream: _musteri,
        builder: (context, m) => StreamBuilder<Map<String, String>>(
          stream: _telefon,
          builder: (context, tel) => StreamBuilder<Map<String, AdresBilgi>>(
            stream: _adres,
            builder: (context, adres) => Padding(
              padding: const EdgeInsets.only(top: SipSpace.lg),
              child: MusteriEylemSeridi(
                musteriAd: m.data?.name ?? '',
                telefon: tel.data?[widget.musteriId],
                adres: adres.data?[widget.musteriId],
                onBildir: (mesaj) => SipToast.goster(context, mesaj),
              ),
            ),
          ),
        ),
      );
}
