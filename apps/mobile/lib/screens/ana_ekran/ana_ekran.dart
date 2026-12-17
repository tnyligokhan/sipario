// Bugün ekranı — prototip `HomeScreen` (docs/tasarim/sipario-v2.html).
//
// Sıra: üst satır (tarih, bulut, zil, baş harfli menü) ve "Merhaba, {ad}" · ilk adımlar kartı ·
// "Kim arıyor?" araması · gün kapandı bandı · cevapsız arama satırı · bento (siyah "Açık sipariş"
// + Kasadaki nakit, Bugünkü ciro, Alacak) · bugünkü gider şeridi · kuryeler kartı · son arama
// kartı · aktif siparişler şeridi.
//
// Veri tek okuma modelinden gelir (`shell/bugun_ozeti.dart`). Ekran hiçbir yetki KARARI vermez:
// görünürlük ölçütleri kabuktan gelir, eylemler kabuğun geri çağrımlarıdır.
//
// KALDIRILANLAR (prototip lehine, ENVANTER D.9): "Ekip Çağrıları" düğmesi (çağrılar çekmecede
// "Çağrı geçmişi"), saate göre selam, "Son aktivite" listesi, "Sürüm güncel" çipi.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart' show ayniTrGunAn;
import '../../repo/gider_onayi.dart' show watchBekleyenGiderSayisi;
import '../../rehber/gorev_karti.dart';
import '../../rehber/rehber_hedef.dart';
import '../../rehber/rehber_modeli.dart';
import '../../repo/bildirim_kutusu.dart';
import '../../sync/sync_service.dart';
import '../../sync/yenileme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../cagri/cagri_gunlugu.dart' show sonAramaAkisi;
import '../cagri/cagri_model.dart';
import '../customers/customer_list_screen.dart' show watchCustomerRows, CustomerRow;
import '../orders/gecen_sure_pili.dart' show SureTikleyici;
import '../shell/alt_nav.dart';
import '../shell/bugun_ozeti.dart';
import '../shell/senkron_penceresi.dart';

part 'ana_ekran_bento.dart';
part 'ana_ekran_parcalari.dart';
part 'ana_ekran_teslim.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({
    super.key,
    required this.db,
    required this.sahipAdi,
    required this.onMenu,
    required this.onSekme,
    required this.onCagrilar,
    required this.onArama,
    required this.onSiparisAc,
    required this.onBorclular,
    required this.onBildirimler,
    required this.onGorev,
    this.onMusteriyleSiparis,
    this.onYeniSiparis,
    this.onYeniMusteriyleSiparis,
    this.onTeslim,
    this.onKuryeyeVer,
    this.onKuryeler,
    this.onGiderOnayi,
    this.onSenkron,
    this.basHarf,
    this.borclulariGoster = true,
    this.kasaGoster = true,
    this.atamaVar = true,
    this.acikSiparisKullanicisi,
    this.kuryeMi = false,
    this.kullaniciId,
    this.sonSenkron,
    this.sonSenkronAt,
  });

  final AppDatabase db;
  final String sahipAdi;
  final VoidCallback onMenu;
  final ValueChanged<SipSekme> onSekme;
  final VoidCallback onCagrilar;
  final ValueChanged<AramaKaydi> onArama;
  final ValueChanged<String> onSiparisAc;
  final VoidCallback onBorclular;
  final VoidCallback onBildirimler;

  /// Onay bekleyen kurye giderleri satırı (2026-12-17) → Giderler. Yalnız yöneticide verilir;
  /// null ise satır hiç çizilmez ve sayım akışı kurulmaz.
  final VoidCallback? onGiderOnayi;
  final ValueChanged<RehberGorev> onGorev;

  /// Aramada ya da son arama kartında kayıtlı müşteriyle yeni sipariş.
  final ValueChanged<String>? onMusteriyleSiparis;

  /// Müşterisi seçilmemiş yeni sipariş.
  final VoidCallback? onYeniSiparis;

  /// Aramada bulunamayan ad/numara ya da kayıtsız son arama: yeni sipariş, yeni müşteri formu
  /// bu metinle dolu açılır (dilim 4). Verilmezse [onYeniSiparis].
  final ValueChanged<String>? onYeniMusteriyleSiparis;

  /// Aktif sipariş kartındaki teslim düğmesi.
  final ValueChanged<BugunSiparis>? onTeslim;

  /// Aktif sipariş kartındaki "Kuryeye ver".
  final ValueChanged<BugunSiparis>? onKuryeyeVer;
  final VoidCallback? onKuryeler;
  final VoidCallback? onSenkron;

  /// Menü düğmesindeki baş harfler; verilmezse [sahipAdi]ndan türetilir.
  final String? basHarf;
  final bool borclulariGoster;

  /// Kasadaki nakit kutusu (`gunSonu` yetkisi).
  final bool kasaGoster;

  /// Atama yapılabiliyor mu (kurye çubukları, "Kuryeye ver", "kuryesiz").
  final bool atamaVar;
  final String? acikSiparisKullanicisi;
  final bool kuryeMi;
  final String? kullaniciId;
  final SyncOutcome? sonSenkron;
  final DateTime? sonSenkronAt;

  static const List<String> _gunler = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];
  static const List<String> _aylar = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  /// "Cuma, 27 Kasım" (prototip üst satırı).
  static String tarih(DateTime g) => '${_gunler[g.weekday - 1]}, ${g.day} ${_aylar[g.month - 1]}';

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  Stream<BugunOzeti>? _ozetAkisi;
  String? _akisKullanici;
  late final Stream<int> _okunmamis = BildirimKutusu(widget.db).watchOkunmamisSayisi();
  late final Stream<AramaKaydi?> _sonArama = sonAramaAkisi(widget.db);
  late final Stream<int>? _bekleyenGider =
      widget.onGiderOnayi == null ? null : watchBekleyenGiderSayisi(widget.db);
  final TextEditingController _arama = TextEditingController();
  Stream<List<CustomerRow>>? _sonuclar;

  Stream<BugunOzeti> _ozet() {
    if (_ozetAkisi == null || _akisKullanici != widget.acikSiparisKullanicisi) {
      _akisKullanici = widget.acikSiparisKullanicisi;
      _ozetAkisi = watchBugunOzeti(widget.db, assignedTo: _akisKullanici);
    }
    return _ozetAkisi!;
  }

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  void _aramaDegisti(String q) {
    setState(() {
      _sonuclar = q.trim().length < 2
          ? null
          : watchCustomerRows(
              widget.db,
              q.trim(),
              kullaniciId: widget.kuryeMi ? widget.kullaniciId : null,
              limit: 4,
            );
    });
  }

  void _yeniMusteriyle(String metin) {
    final f = widget.onYeniMusteriyleSiparis;
    if (f != null && metin.trim().isNotEmpty) {
      f(metin.trim());
    } else {
      widget.onYeniSiparis?.call();
    }
  }

  void _aramayiTemizle() {
    _arama.clear();
    _aramaDegisti('');
  }

  SenkronGorunumu get _senkron {
    final o = widget.sonSenkron;
    if (o != null && !o.ok) return SenkronGorunumu.cevrimdisi;
    if ((o?.beklemede ?? 0) > 0) return SenkronGorunumu.bekliyor;
    return SenkronGorunumu.gonderildi;
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.sahipAdi.trim().split(RegExp(r'\s+')).first;
    // Saydam Material: ekran arama alanı taşır; tek başına (testte, önizlemede) çizildiğinde de
    // yazı alanı Material atası bulsun.
    return Material(
      type: MaterialType.transparency,
      child: RefreshIndicator(
        onRefresh: anaEkranYenile,
        child: StreamBuilder<BugunOzeti>(
          stream: _ozet(),
          builder: (context, snap) {
            final o = snap.data ?? const BugunOzeti();
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              // Alt menü içeriğin üstünde yüzer; son satır onun altında kalmasın (prototip pb-36).
              padding: const EdgeInsets.only(bottom: 144),
              children: [
                StreamBuilder<int>(
                  stream: _okunmamis,
                  builder: (context, b) => AnaUst(
                    ad: ad,
                    basHarf: widget.basHarf ?? SipAvatar.basHarfler(widget.sahipAdi),
                    okunmamis: b.data ?? 0,
                    senkron: _senkron,
                    onSenkron: widget.onSenkron,
                    onBildirimler: widget.onBildirimler,
                    onMenu: widget.onMenu,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
                  child: GorevKarti(
                    db: widget.db,
                    kuryeMi: widget.kuryeMi,
                    kullaniciId: widget.kullaniciId,
                    onGorev: widget.onGorev,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(SipSpace.govde, 28, SipSpace.govde, 0),
                  child: RehberHedef(
                    id: 'ana.arama',
                    child: SipArama(
                      controller: _arama,
                      ipucu: 'Kim arıyor? İsim ya da telefon',
                      onChanged: _aramaDegisti,
                      onTemizle: _aramayiTemizle,
                    ),
                  ),
                ),
                if (_sonuclar != null)
                  _AramaSonuclari(
                    akis: _sonuclar!,
                    sorgu: _arama.text.trim(),
                    onMusteri: (id) {
                      _aramayiTemizle();
                      widget.onMusteriyleSiparis?.call(id);
                    },
                    onYeni: () {
                      final q = _arama.text.trim();
                      _aramayiTemizle();
                      _yeniMusteriyle(q);
                    },
                  ),
                if (o.gunKapandi != null) _GunKapandi(saat: o.gunKapandi!),
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (o.geriAranacak > 0) ...[
                        _CevapsizSatiri(sayi: o.geriAranacak, onTap: widget.onCagrilar),
                        const SizedBox(height: 10),
                      ],
                      if (_bekleyenGider != null)
                        StreamBuilder<int>(
                          stream: _bekleyenGider,
                          builder: (context, s) => (s.data ?? 0) == 0
                              ? const SizedBox.shrink()
                              : Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _GiderOnaySatiri(
                                      sayi: s.data!, onTap: widget.onGiderOnayi!),
                                ),
                        ),
                      RehberHedef(
                        id: 'ana.bento',
                        child: _Bento(
                          o: o,
                          atamaVar: widget.atamaVar,
                          kasaGoster: widget.kasaGoster,
                          borclulariGoster: widget.borclulariGoster,
                          onSiparisler: () => widget.onSekme(SipSekme.siparis),
                          onKasa: () => widget.onSekme(SipSekme.gunSonu),
                          onBorclular: widget.onBorclular,
                        ),
                      ),
                      if (widget.kasaGoster) ...[
                        const SizedBox(height: 10),
                        _GiderSeridi(o: o, onTap: () => widget.onSekme(SipSekme.gunSonu)),
                      ],
                      if (widget.atamaVar && o.kuryeler.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _KuryelerKarti(kuryeler: o.kuryeler, onTap: widget.onKuryeler),
                      ],
                    ],
                  ),
                ),
                if (_sonuclar == null)
                  StreamBuilder<AramaKaydi?>(
                    stream: _sonArama,
                    builder: (context, s) => s.data == null
                        ? const SizedBox.shrink()
                        : RehberHedef(
                            id: 'ana.sonArama',
                            child: _SonAramaKarti(
                              arama: s.data!,
                              onTumu: widget.onCagrilar,
                              onTap: () {
                                final id = s.data!.musteriId;
                                if (id != null && widget.onMusteriyleSiparis != null) {
                                  widget.onMusteriyleSiparis!(id);
                                } else {
                                  _yeniMusteriyle(s.data!.numara);
                                }
                              },
                            ),
                          ),
                  ),
                const SizedBox(height: 28),
                RehberHedef(
                  id: 'ana.aktivite',
                  child: _AktifSiparisler(
                    o: o,
                    atamaVar: widget.atamaVar,
                    onTumu: () => widget.onSekme(SipSekme.siparis),
                    onSiparis: widget.onSiparisAc,
                    onTeslim: widget.onTeslim,
                    onKuryeyeVer: widget.onKuryeyeVer,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
