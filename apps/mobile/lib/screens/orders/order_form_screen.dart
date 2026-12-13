// YENİ SİPARİŞ — prototip `Composer` (docs/tasarim/sipario-v2.html, dilim 4, 2026-12-03).
//
// İKİ ADIM + PENCERE: (1) "Kime gidiyor?" — müşteri seç, tezgâh satışı ya da yeni müşteri
// formu; (2) katalog — ürünler, "genelde bunları alıyor", çok satanlar, altta "Sepete git".
// Sepet "Siparişi kontrol et" penceresinde gözden geçirilir; "Siparişi aç" kaydeder.
//
// Ödeme tipi BURADA sorulmaz; teslimde sorulur (BRIEF: mal gidince para konuşulur). Tezgâh
// satışında teslim penceresi kayıttan hemen sonra açılır (dükkânda teslim).
//
// KURALLAR: kara liste müşteri SEÇİLİRKEN durdurulur; açık sipariş uyarısı KAYDEDERKEN sorulur
// (ENVANTER D.20). Kurye seçimi isteğe bağlıdır ("Sonra seçerim", D.18). Yeni müşteri kaydı
// siparişle aynı işlemde yazılır — vazgeçilen siparişte yarım müşteri kalmaz.
//
// Durum burada; çizim `musteri_secim_adimi.dart`, `yeni_musteri_formu.dart`, `pos_katalog_adimi.dart`,
// `siparis_kontrol_penceresi.dart`; akışlar `order_form_composer.dart`, sepet `order_form_sepet.dart`.

import 'dart:async';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/musteri_fiyatlari.dart';
import '../../data/urun_secenekleri.dart';
import '../../repo/customer_repository.dart';
import '../../repo/order_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../shell/alt_nav.dart' show SipSekme;
import '../shell/sekme_yonlendirme.dart';
import '../../repo/team.dart';
import 'adet_tus_takimi.dart';
import 'iskonto_sheet.dart';
import 'katalog_sorgulari.dart';
import 'musteri_secim_adimi.dart';
import 'order_parts.dart';
import 'order_queries.dart';
import 'pos_catalog.dart' show UrunKatalogAdimi;
import 'siparis_kapisi.dart';
import 'siparis_kontrol_penceresi.dart';
import 'teslim_akisi.dart';
import 'yeni_musteri_formu.dart';

export 'order_parts.dart' show LineDraft, toplamKurus;

part 'order_form_composer.dart';
part 'order_form_sepet.dart';

class OrderFormScreen extends StatefulWidget {
  const OrderFormScreen({
    super.key,
    required this.db,
    required this.writable,
    this.initialCustomerId,
    this.baslangicSatirlari,
    this.yeniMusteriAdi,
    this.yeniMusteriTelefonu,
  });

  final AppDatabase db;
  final String? initialCustomerId;

  /// Salt-okunur kip (abonelik süresi dolmuş): sipariş KAYDEDİLEMEZ, ekran okunur kalır.
  /// ZORUNLU — varsayılanı YOK (unutulan yetki bayrağı kapıyı sessizce açık bırakır).
  final bool writable;

  /// "Aynısını tekrar aç": sepet bu satırlarla dolu açılır.
  final List<LineDraft>? baslangicSatirlari;

  /// Bugün aramasında bulunamayan ad/numara: yeni müşteri formu dolu açılır.
  final String? yeniMusteriAdi;
  final String? yeniMusteriTelefonu;

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _arama = TextEditingController();
  final _not = TextEditingController();
  final List<LineDraft> _satirlar = [];
  final SepetDegisimi _sepetDegisimi = SepetDegisimi();

  int _adim = 1;
  String _sorgu = '';
  Customer? _musteri;
  String? _musteriAdresi;

  /// Adım 1'deki yeni müşteri formu (null = liste görünür).
  YeniMusteriTaslagi? _yeniMusteri;

  /// Müşterisiz satış ("Tezgâh satışı").
  bool _tezgah = false;
  bool _kaydediyor = false;

  /// Seçilen kurye (isteğe bağlı, ENVANTER D.18).
  String? _kuryeId;
  // ignore: unused_field
  String? _kuryeAdi;

  /// Atama hedefleri ve rol AKIŞTAN okunur (sunucu sahipli alan kuralı).
  List<User> _kuryeler = const [];
  String? _rol;
  bool _iskontoYetkisi = false;
  String? _benimId;
  StreamSubscription<SyncMetaData>? _metaAbone;
  StreamSubscription<List<User>>? _kuryeAbone;

  /// Kurye bölümü kime görünür (K2): yönetici VE atanabilecek BAŞKA biri var.
  bool get _atamaYetkisi => yetkiler(
    rol: _rol,
    atamaHedefiVar: _kuryeler.any((u) => u.id != _benimId),
  ).atama;

  bool get _musteriKilitli => widget.initialCustomerId != null;
  int get _toplam => toplamKurus(_satirlar);
  bool get _sepetBos => _satirlar.isEmpty;

  @override
  void initState() {
    super.initState();
    final baslangic = widget.baslangicSatirlari;
    if (baslangic != null) _satirlar.addAll(baslangic);
    if (_musteriKilitli) {
      _adim = 2;
      _musteriYukle(widget.initialCustomerId!);
    } else if (widget.yeniMusteriAdi != null ||
        widget.yeniMusteriTelefonu != null) {
      _yeniMusteri = YeniMusteriTaslagi(
        ad: widget.yeniMusteriAdi ?? '',
        telefon: widget.yeniMusteriTelefonu ?? '',
      );
    }
    _metaAbone = widget.db.watchSyncState().listen((meta) {
      if (!mounted || (meta.userRole == _rol && meta.userId == _benimId)) {
        return;
      }
      setState(() {
        _rol = meta.userRole;
        _benimId = meta.userId;
      });
      _iskontoYetkisiniOku();
    });
    _iskontoYetkisiniOku();
    _kuryeAbone = watchAtamaHedefleri(widget.db).listen((kuryeler) {
      if (!mounted) return;
      setState(() {
        _kuryeler = kuryeler;
        // Seçili görevli pasifleştiyse seçim DÜŞER (var olmayan birine atanmış sipariş olmaz).
        _kuryeAdi = kullaniciAdi(kuryeler, _kuryeId);
        if (_kuryeId != null && _kuryeAdi == null) _kuryeId = null;
      });
    });
  }

  @override
  void dispose() {
    _metaAbone?.cancel();
    _kuryeAbone?.cancel();
    _arama.dispose();
    _not.dispose();
    _yeniMusteri?.dispose();
    _sepetDegisimi.dispose();
    super.dispose();
  }

  /// Durum değişiminin tek kapısı — açık kontrol penceresi de yeniden çizilsin.
  void _durumDegisti(VoidCallback f) {
    setState(f);
    _sepetDegisimi.haberVer();
  }

  Future<String?> _adresOku(String musteriId) async =>
      (await watchBirincilAdresler(
        widget.db,
        musteriId: musteriId,
      ).first)[musteriId]?.tamMetin;

  /// Hazır müşteriyle açılan form (müşteri detayı, çağrı kartı, "Aynısını tekrar aç"). Kara liste
  /// burada da durdurur; açık sipariş uyarısı kaydederken sorulur.
  Future<void> _musteriYukle(String id) async {
    final c = await musteriOku(widget.db, id);
    if (!mounted || c == null) return;
    final devam = await siparisAcmadanOnceDogrula(
      context,
      db: widget.db,
      musteri: c,
      acikSiparisSor: false,
    );
    if (!mounted) return;
    if (!devam) {
      Navigator.of(context).maybePop();
      return;
    }
    final adres = await _adresOku(c.id);
    if (!mounted) return;
    setState(() {
      _musteri = c;
      _musteriAdresi = adres;
    });
    await _sepetFiyatlariniYenile();
  }

  /// Listeden müşteri seçildi (ya da yeni müşteri formunda "Onu seç").
  Future<void> _musteriSec(Customer c) async {
    final devam = await siparisAcmadanOnceDogrula(
      context,
      db: widget.db,
      musteri: c,
      acikSiparisSor: false,
    );
    if (!devam || !mounted) return;
    final adres = await _adresOku(c.id);
    if (!mounted) return;
    setState(() {
      _musteri = c;
      _musteriAdresi = adres;
      _tezgah = false;
      _yeniMusteri?.dispose();
      _yeniMusteri = null;
      _adim = 2;
    });
    await _sepetFiyatlariniYenile();
  }

  /// "Yeni müşteri" kartı: arama kutusundaki yazı forma taşınır (rakamsa telefona).
  void _yeniMusteriAc() {
    final q = _arama.text.trim();
    final rakam = RegExp(r'\d').hasMatch(q);
    setState(
      () => _yeniMusteri = YeniMusteriTaslagi(
        ad: rakam ? '' : q,
        telefon: rakam ? q : '',
      ),
    );
  }

  void _tezgahSatisi() => setState(() {
    _musteri = null;
    _musteriAdresi = null;
    _tezgah = true;
    _adim = 2;
  });

  void _geri() {
    if (_adim == 1) {
      if (_yeniMusteri != null) {
        setState(() {
          _yeniMusteri!.dispose();
          _yeniMusteri = null;
        });
        return;
      }
      Navigator.of(context).maybePop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _kaydet() async {
    if (_sepetBos || _kaydediyor || !widget.writable) return;
    final musteri = _musteri;
    if (musteri != null) {
      final devam = await acikSiparisUyarisi(
        context,
        db: widget.db,
        musteriId: musteri.id,
      );
      if (!devam || !mounted) return;
    }
    setState(() => _kaydediyor = true);
    try {
      final repo = OrderRepository(widget.db);
      final toplam = _toplam;
      late String orderId;
      // Yeni müşteri ve sipariş TEK İŞLEMDE: biri yazılıp öteki düşerse yarım kayıt kalmasın.
      await widget.db.transaction(() async {
        var musteriId = musteri?.id;
        final yeni = _yeniMusteri;
        if (musteriId == null && !_tezgah && yeni != null && yeni.gecerli) {
          final adres = yeni.adres.text.trim();
          musteriId = await CustomerRepository(widget.db).create(
            name: yeni.ad.text.trim(),
            phones: [PhoneInput(phoneE164: yeni.e164!, isPrimary: true)],
            addresses: adres.isEmpty
                ? const []
                : [AddressInput(addressText: adres, isPrimary: true)],
          );
        }
        orderId = await repo.create(
          customerId: musteriId,
          note: _not.text.trim().isEmpty ? null : _not.text.trim(),
          lines: [
            for (final l in _satirlar)
              LineInput(
                productId: l.productId,
                productName: l.name,
                unitPriceKurus: l.unitPriceKurus,
                unit: l.unit,
                isCustom: l.serbest,
                qty: l.qty,
                note: l.note,
                secim: l.secim,
                iskontoKurus: l.iskontoKurus,
              ),
          ],
        );
      });
      // Atama ayrı olay (`assign`): sonradan değişebilen bir karardır, siparişin doğuşuna gömülmez.
      final kurye = _kuryeId;
      if (kurye != null && !_tezgah) await repo.assign(orderId, kurye);
      if (!mounted) return;
      SipToast.goster(context, 'Sipariş oluşturuldu');
      // Tezgâh satışı dükkânda teslim edilir: teslim penceresi hemen açılır (ENVANTER B.3).
      if (_tezgah) {
        await TeslimAkisi(
          db: widget.db,
          siparisId: orderId,
          toplamKurus: toplam,
          musteriId: null,
        ).calistir(context);
        if (!mounted) return;
      }
      if (!sekmeyeGit(SipSekme.siparis)) Navigator.of(context).maybePop(true);
    } finally {
      if (mounted) setState(() => _kaydediyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Scaffold(
      backgroundColor: t.bg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_adim == 1)
              YeniSiparisBasligi(onKapat: _geri)
            else
              KatalogBasligi(
                ad: _musteriAdi,
                alt: _tezgah
                    ? 'Dükkânda teslim'
                    : (_musteri != null
                          ? (_musteriAdresi ?? 'Adres yok')
                          : 'Yeni kayıt'),
                borcKurus: _musteri?.balanceKurus ?? 0,
                onKapat: _geri,
                onMusteri: _musteriKilitli
                    ? null
                    : () => setState(() => _adim = 1),
              ),
            // Salt-okunur uyarısı İLK adımdan itibaren durur (sepet doldurtup "kaydedemezsin"
            // demek olmasın).
            if (!widget.writable)
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  SipSpace.govde,
                  0,
                  SipSpace.govde,
                  12,
                ),
                child: SipNotKutusu(
                  metin: 'Aboneliğiniz sona erdiği için yeni kayıt eklenemiyor',
                  ikon: SipIcons.lock,
                  tur: SipNotTuru.hata,
                ),
              ),
            Expanded(child: _adim == 1 ? _adim1() : _adim2()),
          ],
        ),
      ),
    );
  }

  Widget _adim1() {
    final yeni = _yeniMusteri;
    if (yeni != null) {
      return YeniMusteriFormu(
        db: widget.db,
        taslak: yeni,
        onDevam: () => setState(() {
          _musteri = null;
          _tezgah = false;
          _adim = 2;
        }),
        onOnuSec: _musteriSec,
        onListedenSec: () => setState(() {
          yeni.dispose();
          _yeniMusteri = null;
        }),
      );
    }
    return MusteriSecimAdimi(
      db: widget.db,
      arama: _arama,
      sorgu: _sorgu,
      onSorgu: (v) => setState(() => _sorgu = v),
      onTemizle: () => setState(() {
        _arama.clear();
        _sorgu = '';
      }),
      onSec: _musteriSec,
      onYeniMusteri: widget.writable ? _yeniMusteriAc : null,
      onTezgah: _tezgahSatisi,
    );
  }

  Widget _adim2() => Stack(
    children: [
      Positioned.fill(
        child: UrunKatalogAdimi(
          key: ValueKey(
            'katalog-${_musteri?.id ?? (_tezgah ? 'tezgah' : 'yeni')}',
          ),
          db: widget.db,
          musteriId: _musteri?.id,
          musteriAdi: _musteriAdi,
          fiyatlar: _fiyatlar,
          adet: _urunAdedi,
          onEkle: _urunEkle,
          onAdetYaz: _urunAdediYaz,
          onSonSiparis: _sonSiparisiEkle,
          onSerbestEkle: _serbestEkle,
          onBildir: (m) => SipToast.goster(context, m),
        ),
      ),
      Positioned(
        left: 16,
        right: 16,
        bottom: 24,
        child: SepetHapi(
          adet: _satirlar.fold(0, (s, l) => s + l.qty),
          cesit: _satirlar.length,
          toplamKurus: _toplam,
          onTap: _kontrolAc,
        ),
      ),
    ],
  );
}
