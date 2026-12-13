// Siparişler ekranı — prototip `OrdersScreen` (docs/tasarim/sipario-v2.html, dilim 3).
//
// Başlık: üstte "Bugün" (ya da seçilen geçmiş gün), "Siparişler", sağda takvim (gün seç),
// harita ve baş harfli menü. Altında arama ("Müşteri, telefon ya da sipariş no"), Açık / Teslim /
// İptal sekmeleri sayılarıyla, özet satırı ("6 açık · 1 gecikmede ... ₺2.900") ve liste.
//
// Açık sekmede, kuryesi olan bayide liste kuryeye göre gruplanır ("Kuryesi yok", "Sizde", her
// kurye). Her grubun sırası kendi sırala düğmesiyle elle düzenlenir ve toplu kaydedilir.
// Aramada bütün durumlar birlikte aranır, kart durum pilini de çizer.
//
// KALDIRILANLAR (prototip lehine, ENVANTER D.14): Borçlu ve Tümü sekmeleri (borçlu takibi
// Borçlular sayfasında), Sırala penceresi (saat / tutar / ad), kurye süzgeci (yerini gruplar
// aldı), teslim sekmesindeki oklu gün şeridi (yerini takvim düğmesi aldı).
//
// YETKİ: `tumSiparisleriGorme` kapalıysa liste oturum kullanıcısına kilitlenir ve üst satır bunu
// söyler ("Size atananlar"); `gecmisTeslimatlariGorme` kapalıysa takvim düğmesi çizilmez.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../rehber/rehber_hedef.dart';
import '../../rehber/rehber_modeli.dart';
import '../../rehber/rehber_sahne.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../../repo/team.dart';
import 'order_detail_screen.dart';
import 'order_list_eylemler.dart';
import 'order_list_parts.dart' show tutamacSagdaTercihi;
import 'order_queries.dart';
import 'siparis_gun_secimi.dart';
import 'siparis_karti.dart';
import 'siparis_liste_gruplari.dart';
import 'siparis_liste_kaynagi.dart';
import 'siparis_liste_parcalari.dart';
import 'siparis_liste_sorgulari.dart';
import 'teslim_akisi.dart';

// Sorgu/biçim yardımcıları bu ekranın YÜZEYİNDEN de erişilebilir olmalı: mevcut testler ve
// başka ekranlar `order_list_screen.dart` üzerinden çağırıyor (sözleşme — imzalar değişmez).
export 'order_queries.dart'
    show
        AdresBilgi,
        OrderFilter,
        OrderListItem,
        OrderSort,
        elleSiraYazimi,
        kAtanmamisKurye,
        gecenSure,
        musteriKodu,
        odemeTipiEtiketi,
        satirKodu,
        siparisKodu,
        saatBicimi,
        satirOzeti,
        serbestMi,
        siparisleriSirala,
        siralamaEtiketi,
        watchOrderItemsSummary,
        watchOrders;

export 'order_list_parts.dart'
    show kTumKuryeler, kuryeSuzgeciGorunur, tutamacSagdaTercihi, watchKuryeSuzgecAdaylari;

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({
    super.key,
    required this.db,
    required this.writable,
    this.userId,
    this.yetki,
    this.canAssign = false,
    this.onMenu,
    this.basHarf,
  });

  final AppDatabase db;
  final bool writable;

  /// Oturumdaki kullanıcı: "Sizde" grubu ve (yetki kapalıysa) liste kilidi bundan okunur.
  final String? userId;

  /// Rol + kurye izinlerinden türeyen yetki kümesi. Verilmezse kısıtlama uygulanmaz (testler,
  /// ekranı doğrudan açan yollar) — kısıtlamayı kabuk bilerek verir.
  final RolYetkileri? yetki;

  /// Kuryeye verme / kurye değiştirme yetkisi.
  final bool canAssign;

  /// Kabuk çekmecesini açar. Verilmezse menü düğmesi çizilmez.
  final VoidCallback? onMenu;

  /// Menü düğmesindeki baş harfler.
  final String? basHarf;

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  static const _sekmeler = [OrderFilter.acik, OrderFilter.teslim, OrderFilter.iptal];
  static const _sekmeEtiketi = ['Açık', 'Teslim', 'İptal'];
  static const _sozcuk = ['açık', 'teslim', 'iptal'];

  late final SiparisListeKaynagi _kaynak = SiparisListeKaynagi(widget.db);
  final TextEditingController _arama = TextEditingController();
  final DateTime _bugun = bugunTr();

  OrderFilter _sekme = OrderFilter.acik;

  /// Elle sıralanan grubun kimliği (`'duz'` = gruplanmamış liste); null = sıralama kapalı.
  String? _siralanan;

  /// Seçilen geçmiş gün; null = bugün.
  DateTime? _gecmisGun;

  // Akışlar build içinde KURULMAZ (her setState'te abonelik kopar, liste bir kare boşalırdı);
  // kapsam değişince yeniden kurulur.
  final Map<String, Stream<List<OrderListItem>>> _akislar = {};
  Stream<SekmeSayilari>? _sayilar;
  String? _sayiKapsami;

  bool get _kilitli =>
      widget.yetki != null && !widget.yetki!.tumSiparisleriGorme && widget.userId != null;
  String? get _kapsam => _kilitli ? widget.userId : null;
  bool get _gecmiseGidebilir => widget.yetki?.gecmisTeslimatlariGorme ?? true;
  String get _sorgu => _arama.text.trim();

  Stream<List<OrderListItem>> _akis(OrderFilter f, {DateTime? gun}) {
    final anahtar = '${f.name}|${gun?.toIso8601String()}|$_kapsam';
    return _akislar[anahtar] ??= watchOrders(widget.db, f, assignedTo: _kapsam, gun: gun);
  }

  Stream<SekmeSayilari> _sayiAkisi() {
    if (_sayilar == null || _sayiKapsami != _kapsam) {
      _sayiKapsami = _kapsam;
      _sayilar = watchSekmeSayilari(widget.db, gun: _bugun, assignedTo: _kapsam);
    }
    return _sayilar!;
  }

  @override
  void dispose() {
    _kaynak.dispose();
    _arama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        // TEMBEL LİSTE (2026-12-10, telefonda ölçüldü): eskiden `ListView(children:)` idi ve
        // açık sekmede 500 kartın HEPSİ her tazelemede kuruluyordu. Artık yalnız ekrana giren
        // kartlar çizilir ([_liste] bir sliver döner).
        child: ListenableBuilder(
          listenable: _kaynak,
          builder: (context, _) => CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _baslik()),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              if (_gecmisGun != null)
                SliverToBoxAdapter(child: _gecmis(_gecmisGun!))
              else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
                    child: RehberHedef(
                      id: 'siparis.arama',
                      child: SipArama(
                        controller: _arama,
                        ipucu: 'Müşteri, telefon ya da sipariş no',
                        onChanged: (_) => setState(() => _siralanan = null),
                        onTemizle: _aramayiTemizle,
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
                    child: RehberHedef(id: 'siparis.filtre', child: _durumSekmeleri()),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                _liste(),
              ],
              // Alt menü içeriğin üstünde yüzer; son kart onun altında kalmasın (prototip pb-36).
              const SliverToBoxAdapter(child: SizedBox(height: 144)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _baslik() => SipSekmeBaslik(
    ust: _gecmisGun != null
        ? gunEtiketi(_gecmisGun!, _bugun)
        : (_kilitli ? 'Size atananlar' : 'Bugün'),
    baslik: 'Siparişler',
    sag: [
      if (_gecmiseGidebilir)
        SipIkonButon(
          ikon: 'CalendarDays',
          etiket: 'Gün seç',
          tur: _gecmisGun != null ? SipYuvarlakTur.murekkep : SipYuvarlakTur.beyaz,
          onTap: _gunSec,
        ),
      RehberHedef(
        id: 'siparis.arac',
        child: SipIkonButon(ikon: 'Map', etiket: 'Sipariş haritası', onTap: _haritaAc),
      ),
      if (widget.onMenu != null)
        SipMenuDugmesi(basHarf: widget.basHarf ?? '', onTap: widget.onMenu)
      else
        const RehberYardimDugmesi(yuzey: RehberYuzey.siparisler),
    ],
  );

  Widget _durumSekmeleri() => StreamBuilder<SekmeSayilari>(
    stream: _sayiAkisi(),
    builder: (context, snap) {
      final s = snap.data ?? const SekmeSayilari();
      return SiparisDurumSekmeleri(
        etiketler: _sekmeEtiketi,
        sayilar: [s.acik, s.teslim, s.iptal],
        secili: _sorgu.isNotEmpty ? -1 : _sekmeler.indexOf(_sekme),
        onSec: (i) => setState(() {
          _sekme = _sekmeler[i];
          _siralanan = null;
          _arama.clear();
        }),
      );
    },
  );

  Widget _liste() {
    final aranan = _sorgu.isNotEmpty;
    final akis = aranan
        ? _akis(OrderFilter.tumu)
        : _akis(_sekme, gun: _sekme == OrderFilter.acik ? null : _bugun);
    return StreamBuilder<List<OrderListItem>>(
      stream: akis,
      builder: (context, snap) {
        Widget tekParca(Widget w) => SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
          sliver: SliverToBoxAdapter(
            child: RehberHedef(id: 'siparis.liste', child: w),
          ),
        );
        if (snap.hasError) {
          return tekParca(SipHataEkran(onTekrar: () => setState(_akislar.clear)));
        }
        final ham = snap.data;
        if (ham == null) return tekParca(const SipIskelet(adet: 4));
        final liste = aranan
            ? [
                for (final o in ham)
                  if (_kaynak.eslesir(o, _sorgu)) o,
              ].take(50).toList()
            : (_sekme == OrderFilter.acik ? acikSirasi(ham) : ham);
        if (liste.isEmpty) {
          return tekParca(
            SiparisListesiBos(aranan: aranan, sekme: _sekme, onTemizle: _aramayiTemizle),
          );
        }
        final parcalar = _govde(liste, aranan: aranan);
        // Tur hedefi ('siparis.liste') ilk bloktur: özet satırı + ilk grup/kart. Bütün listeyi
        // tek kutuya sarmak tembelliği bozardı (hedef kutusu her kartı kurmayı gerektirir).
        final ilkBlok = parcalar.indexWhere((p) => p.kart) + 1;
        final bas = ilkBlok == 0 ? parcalar.length : ilkBlok;
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
          sliver: SliverList.builder(
            itemCount: 1 + parcalar.length - bas,
            itemBuilder: (context, i) => i == 0
                ? RehberHedef(
                    id: 'siparis.liste',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [for (final p in parcalar.take(bas)) p.kur()],
                    ),
                  )
                : parcalar[bas + i - 1].kur(),
          ),
        );
      },
    );
  }

  /// Listenin parçaları TARİF olarak döner ([ListeParcasi.kur] yalnız satır ekrana girince çağrılır).
  List<ListeParcasi> _govde(List<OrderListItem> liste, {required bool aranan}) {
    final acik = !aranan && _sekme == OrderFilter.acik;
    final kuryeler = _kaynak.aktifKuryeler;
    final gruplu = acik && !_kilitli && kuryeler.isNotEmpty;
    final simdi = DateTime.now();
    final gecikmede = liste
        .where((o) => o.order.status == 'open' && siparisGecikti(o.order.occurredAt, simdi))
        .length;
    final ozet = SiparisOzetSatiri(
      metin: aranan
          ? '${liste.length} sonuç'
          : '${liste.length} ${_sozcuk[_sekmeler.indexOf(_sekme)]}',
      gecikmede: gecikmede,
      toplamKurus: liste.fold(0, (s, o) => s + o.order.totalKurus),
      onSirala: widget.writable && acik && !gruplu && liste.length > 1 && _siralanan != 'duz'
          ? () => setState(() => _siralanan = 'duz')
          : null,
    );
    final govde = <ListeParcasi>[
      ListeParcasi.hazir(ozet),
      ListeParcasi.hazir(const SizedBox(height: 12)),
    ];
    if (gruplu) {
      final gruplar = kuryeGruplari(
        acik: liste,
        kuryeler: kuryeler,
        ekip: _kaynak.ekip,
        benId: widget.userId,
      );
      for (final (i, g) in gruplar.indexed) {
        if (i > 0) govde.add(ListeParcasi.hazir(const SizedBox(height: 20)));
        govde
          ..add(
            ListeParcasi.hazir(
              SiparisGrupBasligi(
                grup: g,
                onHepsiniVer:
                    widget.canAssign &&
                        widget.writable &&
                        g.tur == KuryeGrupTuru.kuryesiz &&
                        g.siparisler.length > 1
                    ? () => _kuryeyeVer(
                        g.siparisler.first,
                        onceden: {for (final o in g.siparisler) o.order.id},
                      )
                    : null,
                onSirala: widget.writable && g.siparisler.length > 1 && _siralanan != g.id
                    ? () => setState(() => _siralanan = g.id)
                    : null,
              ),
            ),
          )
          ..add(ListeParcasi.hazir(const SizedBox(height: 8)))
          ..addAll(_kartlar(g.siparisler, grupId: g.id, kuryeGoster: false));
      }
    } else {
      govde.addAll(
        _kartlar(liste, grupId: 'duz', kuryeGoster: kuryeler.isNotEmpty, durumGoster: aranan),
      );
    }
    return govde;
  }

  List<ListeParcasi> _kartlar(
    List<OrderListItem> liste, {
    required String grupId,
    required bool kuryeGoster,
    bool durumGoster = false,
  }) {
    if (liste.isEmpty) return const [];
    if (_siralanan == grupId) {
      return [
        ListeParcasi.hazir(
          ElleSiraListesi(
            key: ValueKey('sira-$grupId'),
            siparisler: liste,
            altSatir: _kaynak.siraAltSatiri,
            tutamacSagda: tutamacSagdaTercihi,
            onKaydet: _sirayiKaydet,
            onVazgec: () => setState(() => _siralanan = null),
          ),
          kart: true,
        ),
      ];
    }
    // Kart ile üstündeki boşluk TEK parçadır: tembel listede boşluk ayrı satır olsaydı kartın
    // kaydırma konumu iki satıra bölünürdü.
    return [
      for (final (i, o) in liste.indexed)
        ListeParcasi(
          () => Padding(
            key: ValueKey(o.order.id),
            padding: EdgeInsets.only(top: i > 0 ? 10 : 0),
            child: SiparisKarti(
              veri: _kaynak.kart(o, kuryeGoster: kuryeGoster),
              durumGoster: durumGoster,
              onAc: () => _detayAc(o),
              onKuryeyeVer: widget.canAssign && _kaynak.aktifKuryeler.isNotEmpty
                  ? () => _kuryeyeVer(o)
                  : null,
              onTeslim: widget.writable ? () => _teslimEt(o) : null,
            ),
          ),
          kart: true,
        ),
    ];
  }

  Widget _gecmis(DateTime gun) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
    child: StreamBuilder<List<OrderListItem>>(
      stream: _akis(OrderFilter.tumu, gun: gun),
      builder: (context, snap) {
        final liste = [
          for (final o in snap.data ?? const <OrderListItem>[])
            if (o.order.status != 'open') o,
        ];
        return GecmisGunListesi(
          etiket: gunEtiketi(gun, _bugun),
          siparisler: liste,
          kalemler: _kaynak.kalemler,
          kuryeAdi: (o) => _kaynak.kisaAd(o.order.deliveredByUserId ?? o.order.assignedUserId),
          onBugune: () => setState(() => _gecmisGun = null),
          onAc: _detayAc,
        );
      },
    ),
  );

  // ── Eylemler ────────────────────────────────────────────────────────────────────────────

  void _aramayiTemizle() => setState(() {
    _arama.clear();
    _siralanan = null;
  });

  Future<void> _gunSec() async {
    final secim = await gunSecimiAc(
      context,
      db: widget.db,
      bugun: _bugun,
      secili: _gecmisGun ?? _bugun,
      assignedTo: _kapsam,
    );
    if (secim == null || !mounted) return;
    setState(() {
      _gecmisGun = DateUtils.isSameDay(secim, _bugun) ? null : secim;
      _siralanan = null;
    });
  }

  Future<void> _detayAc(OrderListItem item) => siparisDetaySheetAc(
    context,
    db: widget.db,
    orderId: item.order.id,
    writable: widget.writable,
    canAssign: widget.canAssign,
    baslik: item.customerName ?? 'Tezgâh satışı',
  );

  Future<void> _haritaAc() async {
    await siparisHaritasiAc(
      context,
      db: widget.db,
      writable: widget.writable,
      canAssign: widget.canAssign,
    );
  }

  Future<void> _kuryeyeVer(OrderListItem item, {Set<String> onceden = const {}}) =>
      siparisKuryesiniDegistir(
        context,
        db: widget.db,
        item: item,
        writable: widget.writable,
        onceden: onceden,
      );

  /// Kartın onay düğmesi — detaydaki "Teslim et" ile AYNI akış ([TeslimAkisi]). Tutar siparişin
  /// kendi `totalKurus` alanından okunur (kalem akışı geç inse de sıfır tahsilat açılmasın).
  Future<void> _teslimEt(OrderListItem item) => TeslimAkisi(
    db: widget.db,
    siparisId: item.order.id,
    toplamKurus: item.order.totalKurus,
    musteriId: item.order.customerId,
  ).calistir(context, onBildir: (m) => SipToast.goster(context, m));

  Future<void> _sirayiKaydet(List<OrderListItem> yeniSira) async {
    setState(() => _siralanan = null);
    if (!widget.writable) {
      SipToast.goster(context, 'Aboneliğiniz sona erdiği için sıra kaydedilmedi');
      return;
    }
    await elleSirayiYaz(widget.db, yeniSira);
  }
}
