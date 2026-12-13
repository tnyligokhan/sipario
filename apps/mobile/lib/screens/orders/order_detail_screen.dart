// Sipariş detayı — prototip `OrderSheet` (docs/tasarim/sipario-v2.html, dilim 3b).
//
// Alttan açılan pencere: başlık "Sipariş #1046", altında "14:02 alındı, 30 dk oldu". Gövde:
// iptal talebi bandı · izleyici (Alındı → Mert'e verildi → Teslim) · müşteri kartı (Ara /
// WhatsApp / Yol tarifi) · ürünler ve toplam · bilgi kutusu (sipariş notu, götüren, ödeme) ·
// "Cihazda" uyarısı. Sabit alt bölüm: Teslim et · Kuryeye ver / Götüreni değiştir · İptal
// (`siparis_detay_altbolum.dart`).
//
// [OrderDetailScreen] aynı gövdeyi tam sayfa sarar (derin bağlantı ve testler için); alt bölümü
// gövdenin altına koyar. İki yüzey tek gövdeyi paylaşır, ayrışamaz.
//
// KORUNANLAR (prototipte yok, iş kuralı): bilgilendirme mesajı bölümü ve sipariş dışı borç
// tahsilatı düğmesi gövdenin sonunda durur (WhatsApp şablon penceresi ve müşteri sayfasının
// tahsilatı gelince taşınır, ENVANTER A.3 açıkları). Teslimat adresi düzenleme ve müşteri geçmişi
// detaydan kalktı: ikisi de müşteri kartına dokununca açılan müşteri sayfasındadır.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../rehber/rehber_modeli.dart';
import '../../rehber/rehber_sahne.dart';
import '../../repo/order_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../customers/customer_detail_screen.dart';
import '../../repo/team.dart';
import 'bilgilendirme_mesaji.dart';
import 'iptal_onayi.dart';
import 'musteri_eylemleri.dart' show musteriyiAra;
import 'order_detail_eylemler.dart';
import 'order_detail_parts.dart' show AdresBolumu;
import 'order_edit_sheet.dart';
import 'order_queries.dart';
import 'siparis_detay_altbolum.dart';
import 'siparis_detay_bolumleri.dart';
import 'siparis_detay_kartlari.dart';
import 'siparis_liste_sorgulari.dart';

export 'order_queries.dart'
    show odemeTipiEtiketi, odemeTipiSecilebilir, odemeTipleri, saatBicimi, teslimOdemeTipleri;

/// "Sipariş #1046" — kod sunucudan gelir; henüz yoksa yalnız "Sipariş" (ENVANTER D.21).
String siparisDetayBasligi(Order o) => o.code == null ? 'Sipariş' : 'Sipariş #${o.code}';

/// Başlığın altındaki satır: "14:02 alındı, 30 dk oldu" · "14:32 teslim edildi, nakit" ·
/// "İptal edildi, müşteri vazgeçti".
String siparisDetayAltBasligi(Order o, List<OrderEvent> olaylar, {DateTime? simdi}) {
  String? son(String tur) {
    for (final e in olaylar.reversed) {
      if (e.eventType == tur) return e.occurredAt;
    }
    return null;
  }

  switch (o.status) {
    case 'delivered':
      final z = son('delivered');
      final odeme = o.paymentType == null
          ? ''
          : ', ${odemeTipiEtiketi(o.paymentType!).toLowerCase()}';
      return '${z == null ? 'Teslim edildi' : '${saatBicimi(z, simdi: simdi)} teslim edildi'}$odeme';
    case 'cancelled':
      final neden = iptalNedeni(olaylar);
      return neden == null ? 'İptal edildi' : 'İptal edildi, ${neden.toLowerCase()}';
    default:
      final sure = gecenSure(o.occurredAt, simdi: simdi);
      final alindi = '${saatBicimi(o.occurredAt, simdi: simdi)} alındı';
      if (sure == 'yeni') return alindi;
      final t = DateTime.tryParse(o.occurredAt);
      final gecikti = t != null && (simdi ?? DateTime.now()).difference(t).inMinutes >= 45;
      return '$alindi, $sure ${gecikti ? 'gecikti' : 'oldu'}';
  }
}

/// Detayı alttan pencere olarak açar.
Future<void> siparisDetaySheetAc(
  BuildContext context, {
  required AppDatabase db,
  required String orderId,
  required bool writable,
  bool canAssign = false,
  String? baslik,
}) async {
  final o = await (db.select(db.orders)..where((t) => t.id.equals(orderId))).getSingleOrNull();
  final olaylar = o == null ? const <OrderEvent>[] : await watchSiparisOlaylari(db, orderId).first;
  if (!context.mounted) return;
  await sipSheet<void>(
    context,
    tam: true,
    baslik: o == null ? (baslik ?? 'Sipariş') : siparisDetayBasligi(o),
    alt: o == null ? null : siparisDetayAltBasligi(o, olaylar),
    // Rehber turu pencerenin gövdesine sarılır: sahada detay her zaman pencere olarak açılır.
    govde: (ctx) => RehberSahne(
      yuzey: RehberYuzey.siparisDetay,
      kuryeMi: rehberKuryeKipi,
      child: SiparisDetayGovde(db: db, orderId: orderId, writable: writable, canAssign: canAssign),
    ),
    altBolum: (ctx) =>
        SiparisDetayAltBolumu(db: db, orderId: orderId, writable: writable, canAssign: canAssign),
  );
}

/// Tam sayfa sarmalayıcı. Pencereyle AYNI gövdeyi ve alt bölümü çizer.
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
                padding: const EdgeInsets.fromLTRB(SipSpace.govde, 0, SipSpace.govde, SipSpace.x5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SiparisDetayGovde(
                      db: db,
                      orderId: orderId,
                      writable: writable,
                      canAssign: canAssign,
                    ),
                    const SizedBox(height: 20),
                    SiparisDetayAltBolumu(
                      db: db,
                      orderId: orderId,
                      writable: writable,
                      canAssign: canAssign,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SiparisDetayGovde extends StatefulWidget {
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
  State<SiparisDetayGovde> createState() => _SiparisDetayGovdeState();
}

class _SiparisDetayGovdeState extends State<SiparisDetayGovde> {
  AppDatabase get db => widget.db;

  late final Stream<Order?> _siparis = (db.select(
    db.orders,
  )..where((t) => t.id.equals(widget.orderId))).watchSingleOrNull();
  late final Stream<List<OrderLine>> _satirlar = watchOrderLines(db, widget.orderId);
  late final Stream<List<OrderEvent>> _olaylar = watchSiparisOlaylari(db, widget.orderId);
  late final Stream<List<User>> _ekip = watchTeam(db);
  late final Stream<int> _tahsilat = watchSiparisTahsilati(db, widget.orderId);
  late final Stream<Set<String>> _gonderilmemis = watchGonderilmemisSiparisler(db);
  String? _benId;

  @override
  void initState() {
    super.initState();
    db.syncState().then((m) {
      if (mounted) setState(() => _benId = m.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Order?>(
      stream: _siparis,
      builder: (context, snap) {
        final order = snap.data;
        if (order == null) return const SipIskelet(adet: 3);
        return StreamBuilder<List<OrderLine>>(
          stream: _satirlar,
          initialData: const [],
          builder: (context, satirSnap) => StreamBuilder<List<OrderEvent>>(
            stream: _olaylar,
            initialData: const [],
            builder: (context, olaySnap) => StreamBuilder<List<User>>(
              stream: _ekip,
              initialData: const [],
              builder: (context, ekipSnap) => _govde(
                order,
                satirSnap.data ?? const [],
                olaySnap.data ?? const [],
                ekipSnap.data ?? const [],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _govde(Order order, List<OrderLine> satirlar, List<OrderEvent> olaylar, List<User> ekip) {
    final musteriId = order.customerId;
    final duzenlenebilir = widget.writable && order.status == 'open';
    final goturenId = order.status == 'delivered'
        ? (order.deliveredByUserId ?? order.assignedUserId)
        : order.assignedUserId;
    User? goturen;
    for (final u in ekip) {
      if (u.id == goturenId) goturen = u;
    }
    final ben = goturenId != null && goturenId == _benId;
    final tekKisilik = !ekip.any((u) => u.role == 'kurye' && u.status == 'active');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Bekleyen iptal talebi: karar düğmeleri en üstte.
        IptalTalebiBandi(db: db, order: order, writable: widget.writable),
        const SizedBox(height: 4),
        SiparisIzleyici(
          order: order,
          olaylar: olaylar,
          kuryeKisaAd: goturen?.name.trim().split(RegExp(r'\s+')).first,
          ben: ben,
          tekKisilik: tekKisilik,
        ),
        const SizedBox(height: 20),
        if (musteriId == null)
          const SiparisTezgahKarti()
        else
          _MusteriKartiAkisi(db: db, musteriId: musteriId, writable: widget.writable),
        const SizedBox(height: 20),
        SiparisUrunleri(
          satirlar: satirlar,
          onDuzenle: duzenlenebilir ? () => _duzenle(order, satirlar) : null,
        ),
        const SizedBox(height: 20),
        StreamBuilder<int>(
          stream: _tahsilat,
          builder: (context, t) => SiparisBilgiKutusu(
            satirlar: [
              if ((order.note ?? '').trim().isNotEmpty || duzenlenebilir)
                SiparisBilgiSatiri(
                  ikon: 'MessageSquareText',
                  etiket: 'Sipariş notu',
                  deger: (order.note ?? '').trim().isEmpty ? 'Not ekleyin' : order.note!.trim(),
                  onTap: duzenlenebilir ? () => _notDuzenle(order) : null,
                ),
              if (goturen != null)
                SiparisBilgiSatiri(
                  ikon: ben ? 'UserRound' : 'Moped',
                  etiket: order.status == 'open' ? 'Götüren' : 'Götürdü',
                  deger: ben ? 'Siz' : goturen.name,
                  sag: !ben && (goturen.phone ?? '').isNotEmpty
                      ? SipIkonButon(
                          ikon: 'Phone',
                          cap: 40,
                          ikonBoyut: 16,
                          etiket: '${goturen.name} kuryeyi ara',
                          onTap: () => _kuryeyiAra(goturen!.phone!),
                        )
                      : null,
                ),
              if (order.status == 'delivered' && order.paymentType != null)
                SiparisBilgiSatiri(
                  ikon: switch (order.paymentType) {
                    'kart' => 'CreditCard',
                    'havale' => 'Landmark',
                    'veresiye' => 'NotebookPen',
                    _ => 'Banknote',
                  },
                  etiket: 'Ödeme, ${odemeTipiEtiketi(order.paymentType!).toLowerCase()}',
                  deger: _odemeOzeti(order, t.data ?? 0),
                ),
            ],
          ),
        ),
        StreamBuilder<Set<String>>(
          stream: _gonderilmemis,
          builder: (context, g) => (g.data ?? const {}).contains(order.id)
              ? const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: SiparisGonderilmediUyarisi(),
                )
              : const SizedBox.shrink(),
        ),
        if (musteriId != null) ...[
          const SizedBox(height: 8),
          BilgilendirmeMesajiBolumu(db: db, order: order, satirlar: satirlar, musteriId: musteriId),
          SiparisTahsilatButonu(db: db, customerId: musteriId, writable: widget.writable),
        ],
      ],
    );
  }

  /// "₺900 alındı" · "₺500 alındı, ₺400 borca yazıldı" · "₺900 borca yazıldı".
  static String _odemeOzeti(Order o, int tahsilKurus) {
    final toplam = o.totalKurus;
    if (tahsilKurus <= 0) return '${sipPara(toplam)} borca yazıldı';
    if (tahsilKurus >= toplam) return '${sipPara(toplam)} alındı';
    return '${sipPara(tahsilKurus)} alındı, ${sipPara(toplam - tahsilKurus)} borca yazıldı';
  }

  Future<void> _duzenle(Order order, List<OrderLine> satirlar) async {
    final kaydedildi = await siparisDuzenleSheetAc(
      context,
      db: db,
      orderId: order.id,
      satirlar: satirlar,
    );
    if (kaydedildi == true && mounted) SipToast.goster(context, 'Sipariş güncellendi');
  }

  Future<void> _notDuzenle(Order order) async {
    final denetleyici = TextEditingController(text: order.note ?? '');
    final yeni = await sipSheet<String>(
      context,
      baslik: 'Sipariş notu',
      govde: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SipInput(controller: denetleyici, ipucu: 'Kapıdan teslim, zili çalmayın', satirlar: 3),
          const SizedBox(height: 16),
          SipButon(etiket: 'Kaydet', onTap: () => Navigator.of(ctx).pop(denetleyici.text.trim())),
        ],
      ),
    ).whenComplete(denetleyici.dispose);
    if (yeni == null || !mounted) return;
    await OrderRepository(db).setNote(order.id, yeni.isEmpty ? null : yeni);
  }

  Future<void> _kuryeyiAra(String telefon) async {
    final hata = await musteriyiAra(telefon);
    if (hata != null && mounted) SipToast.goster(context, hata, hata: true);
  }
}

/// Müşteri kartı — müşteri satırı, birincil telefon ve adres akışlarıyla.
class _MusteriKartiAkisi extends StatefulWidget {
  const _MusteriKartiAkisi({required this.db, required this.musteriId, required this.writable});

  final AppDatabase db;
  final String musteriId;
  final bool writable;

  @override
  State<_MusteriKartiAkisi> createState() => _MusteriKartiAkisiState();
}

class _MusteriKartiAkisiState extends State<_MusteriKartiAkisi> {
  late final Stream<Customer?> _musteri = (widget.db.select(
    widget.db.customers,
  )..where((t) => t.id.equals(widget.musteriId))).watchSingleOrNull();
  late final Stream<Map<String, String>> _telefon = watchBirincilTelefonlar(
    widget.db,
    musteriId: widget.musteriId,
  );
  late final Stream<Map<String, AdresBilgi>> _adres = watchBirincilAdresler(
    widget.db,
    musteriId: widget.musteriId,
  );

  Future<void> _musteriAc() async {
    final yetki = await oturumYetkileri(widget.db);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerDetailScreen(
          db: widget.db,
          customerId: widget.musteriId,
          writable: widget.writable,
          yetki: yetki,
        ),
      ),
    );
  }

  /// Konum penceresi — cihaz konumunu kaydet, konumu güncelle, adresten bul (`AdresBolumu`).
  Future<void> _konumAc() => sipSheet<void>(
    context,
    baslik: 'Teslimat adresi',
    govde: (_) =>
        AdresBolumu(db: widget.db, musteriId: widget.musteriId, writable: widget.writable),
  );

  @override
  Widget build(BuildContext context) => StreamBuilder<Customer?>(
    stream: _musteri,
    builder: (context, m) => StreamBuilder<Map<String, String>>(
      stream: _telefon,
      builder: (context, tel) => StreamBuilder<Map<String, AdresBilgi>>(
        stream: _adres,
        builder: (context, adres) {
          final musteri = m.data;
          if (musteri == null) return const SizedBox(height: 120);
          return SiparisMusteriKarti(
            musteri: musteri,
            telefon: tel.data?[widget.musteriId],
            adres: adres.data?[widget.musteriId],
            onMusteri: _musteriAc,
            onKonumEkle: _konumAc,
          );
        },
      ),
    ),
  );
}
