// SİPARİŞ DETAYININ SABİT ALT BÖLÜMÜ — prototip `OrderSheet` footer.
//
// Açık siparişte: "Teslim et"; altında "Kuryeye ver" (kurye varsa "Götüreni değiştir") ve "İptal".
// İptale basınca neden çipleri çıkar; neden seçilmeden onay pasiftir (ENVANTER D.22). İptal
// yetkisi olmayan (kurye) aynı çiplerle "İptal iste" der: sipariş açık kalır, karar patronundur.
// Abonelik kapalıysa düğmeler yerine gerekçe yazar. Kapalı siparişte alt bölüm boştur.

import 'dart:async';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/musteri_fiyatlari.dart';
import '../../repo/order_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../team.dart';
import 'order_list_eylemler.dart' show siparisKuryesiniDegistir;
import 'order_form_screen.dart';
import 'order_queries.dart';
import 'siparis_detay_bolumleri.dart';
import 'teslim_akisi.dart';

class SiparisDetayAltBolumu extends StatefulWidget {
  const SiparisDetayAltBolumu({
    super.key,
    required this.db,
    required this.orderId,
    required this.writable,
    required this.canAssign,
  });

  final AppDatabase db;
  final String orderId;
  final bool writable;
  final bool canAssign;

  @override
  State<SiparisDetayAltBolumu> createState() => _SiparisDetayAltBolumuState();
}

class _SiparisDetayAltBolumuState extends State<SiparisDetayAltBolumu> {
  late final Stream<Order?> _siparis = (widget.db.select(
    widget.db.orders,
  )..where((t) => t.id.equals(widget.orderId))).watchSingleOrNull();
  late final Stream<List<OrderLine>> _satirlar = watchOrderLines(widget.db, widget.orderId);
  List<OrderLine> _sonSatirlar = const [];
  RolYetkileri? _yetki;
  bool _iptalKipi = false;

  @override
  void initState() {
    super.initState();
    oturumYetkileri(widget.db).then((y) {
      if (mounted) setState(() => _yetki = y);
    });
    _satirAbone = _satirlar.listen((s) => _sonSatirlar = s);
  }

  StreamSubscription<List<OrderLine>>? _satirAbone;

  @override
  void dispose() {
    _satirAbone?.cancel();
    super.dispose();
  }

  bool get _iptalEdebilir => _yetki?.siparisIptal ?? false;

  @override
  Widget build(BuildContext context) => StreamBuilder<Order?>(
    stream: _siparis,
    builder: (context, snap) {
      final o = snap.data;
      if (o == null) return const SizedBox.shrink();
      // Kapalı siparişte prototip "Aynısını tekrar aç" (ENVANTER B.3): sepeti dolu yeni
      // sipariş. Yeni sipariş yetkisi yoksa (kurye kısıtı) ve salt-okunur kipte çizilmez.
      if (o.status != 'open') {
        if (!widget.writable || !(_yetki?.siparisAcma ?? false)) {
          return const SizedBox.shrink();
        }
        return SipButon(
          etiket: 'Aynısını tekrar aç',
          ikon: 'Repeat',
          tur: SipButonTuru.ikincil,
          yukseklik: SipButonBoy.buyuk,
          onTap: () => _tekrarAc(o),
        );
      }
      if (!widget.writable) {
        return const SipNotKutusu(
          metin: 'Aboneliğiniz sona erdiği için teslim ve iptal yapılamıyor',
          ikon: SipIcons.lock,
          tur: SipNotTuru.hata,
        );
      }
      if (_iptalKipi) {
        return IptalNedeniSecimi(
          onayEtiketi: _iptalEdebilir ? 'Siparişi iptal et' : 'İptal iste',
          onVazgec: () => setState(() => _iptalKipi = false),
          onOnay: (neden) => _iptal(neden),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SipButon(
            etiket: 'Teslim et',
            ikon: 'Check',
            yukseklik: SipButonBoy.buyuk,
            onTap: () => _teslimEt(o),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (widget.canAssign) ...[
                Expanded(
                  child: SipButon(
                    etiket: o.assignedUserId == null ? 'Kuryeye ver' : 'Götüreni değiştir',
                    ikon: o.assignedUserId == null ? 'Moped' : 'ArrowLeftRight',
                    tur: SipButonTuru.butter,
                    onTap: () => siparisKuryesiniDegistir(
                      context,
                      db: widget.db,
                      item: OrderListItem(order: o),
                      writable: widget.writable,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              if (widget.canAssign)
                _iptalDugmesi(genis: false)
              else
                Expanded(child: _iptalDugmesi(genis: true)),
            ],
          ),
        ],
      );
    },
  );

  Widget _iptalDugmesi({required bool genis}) => SipButon(
    etiket: _iptalEdebilir ? 'İptal' : 'İptal iste',
    tur: SipButonTuru.mercan,
    genisle: genis,
    yatayPadding: 20,
    onTap: () => setState(() => _iptalKipi = true),
  );

  Future<void> _teslimEt(Order o) async {
    final yazildi = await TeslimAkisi.satirdan(
      db: widget.db,
      siparis: o,
      satirlar: _sonSatirlar,
    ).calistir(context);
    if (yazildi && mounted) Navigator.of(context).maybePop();
  }

  /// Siparişin kalemlerinden yeni sipariş: GÜNCEL fiyat (müşteriye özel fiyat dahil), satıştan
  /// kalkmış ürün atlanır, katalog dışı iş aynen kopyalanır.
  Future<void> _tekrarAc(Order o) async {
    final db = widget.db;
    final satirlar = await (db.select(
      db.orderLines,
    )..where((l) => l.orderId.equals(o.id) & l.deletedAt.isNull())).get();
    final idler = [for (final l in satirlar) ?l.productId];
    final urunler = await (db.select(
      db.products,
    )..where((p) => p.id.isIn(idler) & p.isActive.equals(true) & p.deletedAt.isNull())).get();
    final musteri = o.customerId == null ? null : await musteriOku(db, o.customerId!);
    final fiyatlar = MusteriFiyatlari.coz(musteri?.productPricesJson);
    final idden = {for (final u in urunler) u.id: u};
    final taslak = <LineDraft>[
      for (final l in satirlar)
        if (l.productId == null)
          LineDraft(name: l.productName, unitPriceKurus: l.unitPriceKurus, qty: l.qty)
        else if (idden[l.productId] case final u?)
          LineDraft(
            productId: u.id,
            name: u.name,
            unitPriceKurus: fiyatlar.birimFiyat(u.id, u.unitPriceKurus),
            unit: u.unit,
            qty: l.qty,
          ),
    ];
    if (!mounted) return;
    final gezgin = Navigator.of(context);
    await gezgin.maybePop();
    await gezgin.push(
      MaterialPageRoute<void>(
        builder: (_) => OrderFormScreen(
          db: db,
          writable: widget.writable,
          initialCustomerId: o.customerId,
          baslangicSatirlari: taslak,
        ),
      ),
    );
  }

  Future<void> _iptal(String neden) async {
    final repo = OrderRepository(widget.db);
    if (_iptalEdebilir) {
      await repo.cancel(widget.orderId, neden: neden);
    } else {
      await repo.iptalTalepEt(widget.orderId, gerekce: neden);
    }
    if (!mounted) return;
    SipToast.goster(context, _iptalEdebilir ? 'Sipariş iptal edildi' : 'İptal talebi gönderildi');
    Navigator.of(context).maybePop();
  }
}
