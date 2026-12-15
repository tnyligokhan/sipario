// KURYENİN TESLİMATLAR SEKMESİ — prototip `CourierHome` (docs/tasarim/sipario-v2.html).
//
// Sıra: üst satır (tarih, bulut, harita, baş harfli menü) ve "Merhaba, {ad}" · iki kutu
// ("Teslim edilecek", tereyağı "Üstümdeki nakit") · siyah "Sıradaki" kartı · numaralı "Sonra"
// listesi · katlanır "Bugün teslim ettiklerin".
//
// Ekran hiçbir yetki ya da para KARARI vermez: rakamlar `kurye_verisi.dart`tan, gezinme
// kabuğun geri çağrımlarından gelir. Satıra dokununca açılan pencere sipariş detayının
// kendisidir (`siparisDetaySheetAc`); kuryede altında "Önce bunu" ve "Teslim edemedim" durur.
//
// Kurye bu ekranda prototipteki "Yeni" rozetini görmez: siparişin görülüp görülmediği hiçbir
// yerde tutulmuyor, olmayan bir bilgiyi rozetle göstermek yanlış olurdu.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../rehber/rehber_hedef.dart';
import '../../sync/yenileme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../ana_ekran/ana_ekran.dart' show AnaUst;
import '../kasa/kasa_teslimatlari.dart' show TeslimSatiri;
import '../orders/gecen_sure_pili.dart' show SureTikleyici;
import '../orders/musteri_eylemleri.dart' show konumuHaritadaAc, musteriyiAra;
import '../orders/order_bicim.dart' show gecenSure, odemeTipiEtiketi, saatBicimi;
import '../orders/order_detail_screen.dart' show siparisDetaySheetAc;
import '../orders/siparis_karti.dart' show siparisGecikti;
import '../orders/teslim_akisi.dart';
import '../shell/senkron_penceresi.dart' show SenkronGorunumu;
import 'kurye_sira_penceresi.dart';
import 'kurye_verisi.dart';

part 'kurye_ana_parcalari.dart';
part 'kurye_siradaki_karti.dart';

class KuryeAnaEkrani extends StatefulWidget {
  const KuryeAnaEkrani({
    super.key,
    required this.db,
    required this.kuryeId,
    required this.ad,
    required this.basHarf,
    required this.writable,
    required this.onMenu,
    required this.onHarita,
    required this.onKasam,
    this.senkron = SenkronGorunumu.gonderildi,
    this.onSenkron,
  });

  final AppDatabase db;

  /// Oturumdaki kurye. Oturum kimliği henüz inmediyse null ve ekran boş durumda bekler.
  final String? kuryeId;

  /// Kuryenin adı; selamda ilk sözcüğü yazılır.
  final String ad;
  final String basHarf;
  final bool writable;
  final VoidCallback onMenu;
  final VoidCallback onHarita;
  final VoidCallback onKasam;
  final SenkronGorunumu senkron;
  final VoidCallback? onSenkron;

  @override
  State<KuryeAnaEkrani> createState() => _KuryeAnaEkraniState();
}

class _KuryeAnaEkraniState extends State<KuryeAnaEkrani> {
  Stream<KuryeGunu>? _akis;
  String? _akisKurye;
  bool _teslimlerAcik = false;

  /// Akış yalnız kurye kimliği değişince yeniden kurulur (her karede değil).
  Stream<KuryeGunu>? _gun() {
    final id = widget.kuryeId;
    if (id == null) return null;
    if (_akis == null || _akisKurye != id) {
      _akisKurye = id;
      _akis = watchKuryeGunu(widget.db, id);
    }
    return _akis;
  }

  void _bildir(String m) => SipToast.goster(context, m);

  Future<void> _siparisAc(KuryeTeslimati s) => siparisDetaySheetAc(
        context,
        db: widget.db,
        orderId: s.id,
        writable: widget.writable,
      );

  Future<void> _teslimEt(KuryeTeslimati s) async {
    if (!widget.writable) {
      _bildir('Aboneliğiniz sona erdiği için teslim yazılamıyor');
      return;
    }
    await TeslimAkisi(
      db: widget.db,
      siparisId: s.id,
      toplamKurus: s.tutarKurus,
      musteriId: s.siparis.customerId,
    ).calistir(context, onBildir: _bildir);
  }

  Future<void> _yolTarifi(KuryeTeslimati s) async {
    final hata = await konumuHaritadaAc(s.adres, etiket: s.musteriAd);
    if (hata != null && mounted) _bildir(hata);
  }

  Future<void> _ara(KuryeTeslimati s) async {
    final hata = await musteriyiAra(s.telefon);
    if (hata != null && mounted) _bildir(hata);
  }

  Future<void> _siraDuzenle(List<KuryeTeslimati> acik) async {
    if (!widget.writable) {
      _bildir('Aboneliğiniz sona erdiği için sıra değiştirilemiyor');
      return;
    }
    await teslimSirasiPenceresiAc(context, db: widget.db, acik: acik);
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad.trim().split(RegExp(r'\s+')).first;
    final akis = _gun();
    return Material(
      type: MaterialType.transparency,
      child: RefreshIndicator(
        onRefresh: anaEkranYenile,
        child: StreamBuilder<KuryeGunu>(
          stream: akis,
          builder: (context, snap) {
            final g = snap.data ?? const KuryeGunu();
            final yukleniyor = akis != null && !snap.hasData;
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: AnaUst(
                    ad: ad.isEmpty ? 'Kurye' : ad,
                    basHarf: widget.basHarf,
                    senkron: widget.senkron,
                    onSenkron: widget.onSenkron,
                    onMenu: widget.onMenu,
                    ikinciDugme: SipIkonButon(
                      ikon: 'Map',
                      etiket: 'Teslimatlarım haritada',
                      onTap: widget.onHarita,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 0),
                  sliver: SliverToBoxAdapter(child: _Kutular(g: g, onKasam: widget.onKasam)),
                ),
                if (!yukleniyor && g.acik.isEmpty)
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 0),
                    sliver: SliverToBoxAdapter(child: _BosTeslimat()),
                  ),
                if (g.acik.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 0),
                    sliver: SliverToBoxAdapter(
                      child: _Siradaki(
                        s: g.acik.first,
                        onAc: () => _siparisAc(g.acik.first),
                        onHarita: widget.onHarita,
                        onYol: () => _yolTarifi(g.acik.first),
                        onAra: () => _ara(g.acik.first),
                        onTeslim: () => _teslimEt(g.acik.first),
                      ),
                    ),
                  ),
                if (g.acik.length > 1) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 8),
                    sliver: SliverToBoxAdapter(
                      child: _BolumBasi(
                        baslik: 'Sonra',
                        dugme: 'Sırayı düzenle',
                        ikon: 'ArrowUpDown',
                        onTap: () => _siraDuzenle(g.acik),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
                    sliver: SliverList.builder(
                      itemCount: g.acik.length - 1,
                      itemBuilder: (context, i) => _KartDilimi(
                        ilk: i == 0,
                        son: i == g.acik.length - 2,
                        child: _SonraSatiri(
                          sira: i + 2,
                          s: g.acik[i + 1],
                          onTap: () => _siparisAc(g.acik[i + 1]),
                        ),
                      ),
                    ),
                  ),
                ],
                if (g.teslimler.isNotEmpty) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 8),
                    sliver: SliverToBoxAdapter(
                      child: _TeslimlerBasi(
                        g: g,
                        acik: _teslimlerAcik,
                        onTap: () => setState(() => _teslimlerAcik = !_teslimlerAcik),
                      ),
                    ),
                  ),
                  if (_teslimlerAcik)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
                      sliver: SliverList.builder(
                        itemCount: g.teslimler.length,
                        itemBuilder: (context, i) => _KartDilimi(
                          ilk: i == 0,
                          son: i == g.teslimler.length - 1,
                          child: _TeslimSatiri(t: g.teslimler[i]),
                        ),
                      ),
                    ),
                ],
                // Alt menü içeriğin üstünde yüzer; son satır onun altında kalmasın (prototip pb-36).
                const SliverToBoxAdapter(child: SizedBox(height: 144)),
              ],
            );
          },
        ),
      ),
    );
  }
}
