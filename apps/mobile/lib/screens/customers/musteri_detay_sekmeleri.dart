// MÜŞTERİ DETAYININ SEKMELERİ — prototip "Hesap hareketleri" / "Siparişler (n)" (dilim 5).
//
// Siparişler sekmesi sipariş listesinin KARTINI kullanır (`SiparisKarti`): aynı sipariş iki
// yüzeyde iki farklı biçimde görünmesin. Liste müşterinin bütün geçmişidir (ENVANTER D.51) ve
// `gecmisTeslimatlariGorme` kapısının arkasındadır; kapalıysa sekme hiç çizilmez. Hesap
// hareketleri `musteriGecmisDefteri` kapalıysa kilit notu gösterir.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../orders/order_detail_screen.dart' show siparisDetaySheetAc;
import '../orders/order_queries.dart';
import '../orders/siparis_karti.dart';
import '../orders/siparis_liste_kaynagi.dart';
import '../orders/teslim_akisi.dart';
import 'customer_ledger.dart';

class MusteriDetaySekmeleri extends StatefulWidget {
  const MusteriDetaySekmeleri({
    super.key,
    required this.db,
    required this.customerId,
    required this.hesapAcik,
    required this.siparisAcik,
    required this.writable,
    this.canAssign = false,
    this.onTahsilat,
  });

  final AppDatabase db;
  final String customerId;

  /// `musteriGecmisDefteri`.
  final bool hesapAcik;

  /// `gecmisTeslimatlariGorme`.
  final bool siparisAcik;
  final bool writable;
  final bool canAssign;

  /// Tahsilat satırına dokunma (düzelt/iptal) — yalnız patron ve yazılabilir kipte verilir.
  final void Function(LedgerEntry tahsilat)? onTahsilat;

  @override
  State<MusteriDetaySekmeleri> createState() => _MusteriDetaySekmeleriState();
}

class _MusteriDetaySekmeleriState extends State<MusteriDetaySekmeleri> {
  bool _siparisSekmesi = false;

  // Akış ve kaynak bir kez kurulur: build içinde kurulsa her setState'te abonelik kopar ve
  // liste bir kare boşalır (bu depoda iki kez ödenmiş ders).
  late final Stream<List<OrderListItem>> _siparisler =
      watchOrders(widget.db, OrderFilter.tumu, musteriId: widget.customerId);
  late final SiparisListeKaynagi _kaynak = SiparisListeKaynagi(widget.db);

  @override
  void dispose() {
    _kaynak.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<OrderListItem>>(
      stream: widget.siparisAcik ? _siparisler : null,
      builder: (context, snap) {
        final siparisler = snap.data ?? const <OrderListItem>[];
        final siparisGoster = widget.siparisAcik && _siparisSekmesi;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 16),
              child: Row(
                children: [
                  SipCip(
                    etiket: 'Hesap hareketleri',
                    secili: !siparisGoster,
                    onTap: () => setState(() => _siparisSekmesi = false),
                  ),
                  if (widget.siparisAcik) ...[
                    const SizedBox(width: 8),
                    SipCip(
                      etiket: 'Siparişler',
                      sayi: siparisler.length,
                      secili: siparisGoster,
                      onTap: () => setState(() => _siparisSekmesi = true),
                    ),
                  ],
                ],
              ),
            ),
            if (siparisGoster)
              _siparisListesi(siparisler)
            else if (widget.hesapAcik)
              CustomerLedgerSection(
                db: widget.db,
                customerId: widget.customerId,
                onTahsilat: widget.onTahsilat,
              )
            else
              const SipNotKutusu(metin: 'Geçmiş hareketler size kapalı', ikon: SipIcons.lock),
          ],
        );
      },
    );
  }

  Widget _siparisListesi(List<OrderListItem> siparisler) {
    if (siparisler.isEmpty) {
      return SipKart(
        radius: SipRadius.br4,
        padding: EdgeInsets.zero,
        child: SipBosDurum(
          ikon: 'ClipboardList',
          baslik: 'Sipariş yok',
          aciklama: 'Bu müşterinin siparişleri burada listelenir',
          ton: context.sip.ton,
        ),
      );
    }
    return ListenableBuilder(
      listenable: _kaynak,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, o) in siparisler.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            SiparisKarti(
              key: ValueKey(o.order.id),
              veri: _kaynak.kart(o),
              durumGoster: true,
              onAc: () => siparisDetaySheetAc(
                context,
                db: widget.db,
                orderId: o.order.id,
                writable: widget.writable,
                canAssign: widget.canAssign,
                baslik: o.customerName,
              ),
              onTeslim: widget.writable && o.order.status == 'open'
                  ? () => TeslimAkisi(
                        db: widget.db,
                        siparisId: o.order.id,
                        toplamKurus: o.order.totalKurus,
                        musteriId: o.order.customerId,
                      ).calistir(context, onBildir: (m) => SipToast.goster(context, m))
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}
