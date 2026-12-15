// SİPARİŞ DETAYININ SABİT ALT BÖLÜMÜ — prototip `OrderSheet` footer.
//
// Açık siparişte: "Teslim et"; altında "Kuryeye ver" (kurye varsa "Götüreni değiştir") ve "İptal".
// İptale basınca neden çipleri çıkar; neden seçilmeden onay pasiftir (ENVANTER D.22). İptal
// yetkisi olmayan (kurye) aynı çiplerle "İptal iste" der: sipariş açık kalır, karar patronundur.
//
// KURYE (dilim 9, prototip `CourierOrderSheet`): "Teslim et"in altında "Önce bunu" (kendi
// teslimatıysa siparişi sırasının başına alır) ve "Teslim edemedim" (iptal isteği). Bekleyen bir
// istek varken "Teslim edemedim" çizilmez; sipariş yine teslim edilebilir (ENVANTER D.23).
// Abonelik kapalıysa düğmeler yerine gerekçe yazar. Kapalı siparişte alt bölüm boştur.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/order_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../repo/team.dart';
import 'order_list_eylemler.dart' show siparisKuryesiniDegistir;
import 'order_form_screen.dart';
import 'order_queries.dart';
import '../kurye/kurye_verisi.dart' show onceBunu;
import 'siparis_detay_bolumleri.dart';
import 'siparis_tekrari.dart';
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
  late final Stream<IptalTalebi?> _talep = watchIptalTalebi(widget.db, widget.orderId);
  String? _kendiId;
  List<OrderLine> _sonSatirlar = const [];
  RolYetkileri? _yetki;
  bool _iptalKipi = false;

  @override
  void initState() {
    super.initState();
    oturumYetkileri(widget.db).then((y) {
      if (mounted) setState(() => _yetki = y);
    });
    widget.db.syncState().then((m) {
      if (mounted) setState(() => _kendiId = m.userId);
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
          baslik: _iptalEdebilir ? 'Neden iptal ediliyor' : 'Teslim edemedim',
          aciklama: _iptalEdebilir
              ? null
              : 'İsteğin patrona gider. Onaylarsa sipariş iptal olur, onaylanana kadar listende kalır',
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
          if (!_iptalEdebilir && !widget.canAssign)
            _kuryeSatiri(o)
          else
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

  /// Kuryenin alt satırı: "Önce bunu" ve "Teslim edemedim".
  Widget _kuryeSatiri(Order o) {
    final kendi = _kendiId != null && o.assignedUserId == _kendiId;
    return StreamBuilder<IptalTalebi?>(
      stream: _talep,
      builder: (context, snap) {
        final bekliyor = snap.data != null;
        if (!kendi && bekliyor) return const SizedBox.shrink();
        return Row(
          children: [
            if (kendi)
              Expanded(
                child: SipButon(
                  etiket: 'Önce bunu',
                  ikon: 'ListStart',
                  tur: SipButonTuru.ikincil,
                  onTap: () => _onceBunu(o),
                ),
              ),
            if (kendi && !bekliyor) const SizedBox(width: 10),
            if (!bekliyor) Expanded(child: _iptalDugmesi(genis: true)),
          ],
        );
      },
    );
  }

  Future<void> _onceBunu(Order o) async {
    final kendi = _kendiId;
    if (kendi == null) return;
    await onceBunu(widget.db, kendi, o.id);
    if (!mounted) return;
    final kod = o.code == null ? 'Sipariş' : '#${o.code}';
    SipToast.goster(context, '$kod sıranın başına alındı');
    Navigator.of(context).maybePop();
  }

  Widget _iptalDugmesi({required bool genis}) => SipButon(
    etiket: _iptalEdebilir ? 'İptal' : 'Teslim edemedim',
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
    final taslak = await siparisTekrarTaslagi(db, o);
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
