// Müşteriler — prototip `CustomersScreen` (docs/tasarim/sipario-v2.html, dilim 5, 2026-12-10).
// Üstte "N müşteri" + başlık + Müşteri ekle + menü; arama (ad, telefon, adres, müşteri no);
// süzgeç çipleri (Tümü, Borçlu, Konumsuz, Bugün eklenen, Kara liste); borçluda Toplam alacak;
// "N sonuç" + sıra seçici (A–Z, Son sipariş, Borç); satırlar tek kartın içinde.
//
// Sorgu mantığı ekrandan bağımsız fonksiyonlardadır (watchCustomerRows/watchMusteriSayilari/
// watchDebtCount) — saf async testle sınanır.

import 'dart:async';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../rehber/rehber_modeli.dart';
import '../../rehber/rehber_sahne.dart';

import '../../rehber/rehber_hedef.dart';
import '../../data/musteri_aramasi.dart';
import '../../data/app_database.dart';
import '../../sync/yenileme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../repo/team.dart';
import 'customer_detail_screen.dart';
import 'customer_form_screen.dart';
import 'musteri_liste_satiri.dart';

// Liste SORGULARI buradan ayrıldı — 500 satır sınırı. AYNI KÜTÜPHANEDİR (`part`), yani
// `watchCustomerRows` gibi adları import eden hiçbir yer değişmedi; gerekçe o dosyanın başlığında.
part 'customer_list_sorgulari.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({
    super.key,
    required this.db,
    required this.writable,
    required this.yetki,
    this.onMenu,
    this.userId,
    this.basHarf,
  });

  final AppDatabase db;
  final bool writable;

  /// Rol bazlı yetki (K2); detaydaki tahsilat ve defter düzeltme kapıları buradan gelir.
  ///
  /// ⚠️ ZORUNLU (2026-08-13). Eskiden nullable'dı ve "null → tam yetki (giriş öncesi/test yolu)"
  /// diyordu. Bu ekran yetkiyi `CustomerDetailScreen`e AKTARIYOR, yani buradaki geçirgen
  /// varsayılan orada yönetici eylemlerine dönüşüyordu — kolaylık bir kapıda kalmıyor, zincir
  /// boyunca akıyor. Test/önizleme yolu kapanmadı: `yetkiler(rol: 'patron', atamaHedefiVar: true)`.
  final RolYetkileri yetki;

  /// Çekmeceyi açan geri çağrım (kabuk verir). null ise menü düğmesi yerine rehber düğmesi.
  final VoidCallback? onMenu;

  /// Menü düğmesindeki baş harfler (kabuk verir).
  final String? basHarf;

  /// Oturumdaki kullanıcı — `yetki.tumMusterileriGorme` KAPALIYSA liste bu kişinin kapsamına
  /// kilitlenir (kendi siparişlerinin müşterileri). `OrderListScreen.userId` deseninin ikizi.
  ///
  /// null verilirse kısıtlama UYGULANMAZ ve bu bilinçli: kimliği bilinmeyen bir oturumu boş
  /// listeye kilitlemek, yetkiyi uygulamak değil ekranı bozmaktır — o durumda kapı yönetici
  /// tarafında kalır (`OrderListScreen._kendiSiparisleriyleSinirli` ile aynı gerekçe).
  final String? userId;

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final _arama = TextEditingController();
  String _sorgu = '';
  MusteriSuzgeci _suzgec = MusteriSuzgeci.tumu;

  /// Seçili sıra. EKRAN DURUMUNDA tutulur, ayara yazılmaz (kullanıcı isteği 2026-09-12'nin
  /// kapsamı): sıra tercihi anlıktır. Varsayılan EN SON KAYDEDİLEN ÜSTTE (kullanıcı isteği
  /// 2026-12-23; D.27'deki A–Z varsayılanının yerini alır, A–Z seçilebilir kalır).
  MusteriSirasi _sira = MusteriSirasi.eklenme;

  static const _siralar = [
    MusteriSirasi.eklenme,
    MusteriSirasi.ad,
    MusteriSirasi.sonSiparis,
    MusteriSirasi.bakiye,
  ];

  /// Sorguya gidecek kapsam: kısıtlıysa oturum kullanıcısı, değilse null (bayinin tamamı).
  String? get _kapsamKullanicisi => widget.yetki.tumMusterileriGorme ? null : widget.userId;

  // Sayılar ve liste akışları bir kez kurulur; yalnız girdileri değişince yenilenir (tuş başına
  // yeniden abonelik titreme yapardı).
  late final Stream<MusteriSayilari> _sayilar = watchMusteriSayilari(
    widget.db,
    kullaniciId: _kapsamKullanicisi,
  );
  Stream<List<CustomerRow>>? _liste;
  String? _listeAnahtari;

  /// Borçlu süzgecinde sıra borçtur (prototip: "en yüksek üstte"), seçici gizlenir.
  MusteriSirasi get _etkinSira => _suzgec == MusteriSuzgeci.borclu ? MusteriSirasi.bakiye : _sira;

  /// SAYFALI YÜKLEME (2026-12-10, telefonda ölçüldü): 10 bin müşterili bayide liste bütün
  /// satırları tek sorguda okuyordu ve sekme 6,8 sn'de açılıyordu. Liste ilk [_sayfa] müşteriyle
  /// açılır, kullanıcı sona yaklaştıkça [_sayfa] kadar büyür ([_dahaYukle]). Arama/süzgeç/sıra
  /// değişince sınır başa döner.
  static const _sayfa = 100;
  int _sinir = _sayfa;
  Stream<int>? _adet;

  Stream<List<CustomerRow>> _listeAkisi() {
    final girdi = '$_sorgu|${_suzgec.name}|${_etkinSira.name}';
    if (_listeAnahtari != null && !_listeAnahtari!.startsWith('$girdi|')) {
      _sinir = _sayfa;
      _adet = null;
    }
    final anahtar = '$girdi|$_sinir';
    if (_liste == null || _listeAnahtari != anahtar) {
      _listeAnahtari = anahtar;
      _liste = watchCustomerRows(
        widget.db,
        _sorgu,
        kullaniciId: _kapsamKullanicisi,
        sira: _etkinSira,
        suzgec: _suzgec,
        adresteAra: true,
        limit: _sinir,
      );
    }
    return _liste!;
  }

  /// "N sonuç" — listeyle aynı koşulun sayımı (liste sayfalı olduğu için uzunluğundan okunamaz).
  Stream<int> _adetAkisi() => _adet ??= watchMusteriListeSayisi(
    widget.db,
    _sorgu,
    kullaniciId: _kapsamKullanicisi,
    suzgec: _suzgec,
    adresteAra: true,
  );

  /// Sona yaklaşan satır çizildiğinde bir sonraki sayfayı ister. Sınır zaten eldeki satırdan
  /// büyükse (istek yolda ya da liste bitti) bir şey yapmaz.
  void _dahaYukle(int eldeki) {
    if (_sinir > eldeki) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _sinir <= eldeki) setState(() => _sinir = eldeki + _sayfa);
    });
  }

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  Future<void> _yeniMusteri({String? ad, String? telefon}) async {
    if (!widget.writable) {
      SipToast.goster(context, 'Aboneliğiniz sona erdiği için yeni kayıt eklenemiyor');
      return;
    }
    // Kurye yetkisi (2026-08-04). Düğme GİZLENMEZ (listeye giriş yetkiden bağımsız) ama eylem
    // durur ve sebebini söyler — kabuğun FAB menüsünde satır zaten hiç çizilmiyor.
    if (!(widget.yetki.musteriDuzenleme)) {
      SipToast.goster(context, 'Müşteri ekleme yetkiniz yok');
      return;
    }
    final sonuc = await musteriEkleSheet(context, db: widget.db, onTel: telefon, onAd: ad);
    if (sonuc == null || !mounted) return;
    // Prototip: kayıttan sonra (ya da "Kartı aç" ile) müşterinin kartı açılır.
    if (sonuc.yeni) SipToast.goster(context, 'Müşteri kaydedildi');
    _acId(sonuc.id);
  }

  void _ac(Customer c) => _acId(c.id);

  void _acId(String id) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CustomerDetailScreen(
          db: widget.db,
          customerId: id,
          writable: widget.writable,
          yetki: widget.yetki,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<MusteriSayilari>(
          stream: _sayilar,
          builder: (context, sayiSnap) {
            final sayilar = sayiSnap.data;
            return StreamBuilder<List<CustomerRow>>(
              stream: _listeAkisi(),
              builder: (context, snap) => RefreshIndicator(
                onRefresh: yenile,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(child: _baslik(sayilar)),
                    ..._govde(sayilar, snap),
                    const SliverToBoxAdapter(child: SizedBox(height: 144)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _baslik(MusteriSayilari? s) => SipSekmeBaslik(
    // DARALTMA SESSİZ OLAMAZ (bu deponun yerleşik kuralı): kapsam kısıtlıysa üst satır bunu
    // SÖYLER. Söylemeseydi kurye eksik bir defter görüp "müşterim kaybolmuş" derdi.
    ust: _kapsamKullanicisi != null
        ? 'Yalnız sizin siparişlerinizin müşterileri'
        : (s == null ? null : (s.toplam == 0 ? 'Henüz kayıt yok' : '${s.toplam} müşteri')),
    baslik: 'Müşteriler',
    sag: [
      SipIkonButon(ikon: 'UserPlus', etiket: 'Müşteri ekle', onTap: _yeniMusteri),
      if (widget.onMenu != null)
        SipMenuDugmesi(basHarf: widget.basHarf ?? '', onTap: widget.onMenu)
      else
        const RehberYardimDugmesi(yuzey: RehberYuzey.musteriler),
    ],
  );

  List<Widget> _govde(MusteriSayilari? s, AsyncSnapshot<List<CustomerRow>> snap) {
    // Hiç müşterisi olmayan bayi: arama ve çipler yerine tek karşılama kartı (prototip).
    if (s != null && s.toplam == 0 && _kapsamKullanicisi == null && _sorgu.trim().isEmpty) {
      return [SliverToBoxAdapter(child: _ilkMusteri())];
    }
    final satirlar = snap.data;
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(SipSpace.govde, 16, SipSpace.govde, 16),
          child: RehberHedef(
            id: 'musteri.arama',
            child: SipArama(
              controller: _arama,
              ipucu: 'Ad, telefon, adres ya da müşteri no',
              onChanged: (v) => setState(() => _sorgu = v),
              onTemizle: () {
                _arama.clear();
                setState(() => _sorgu = '');
              },
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(child: _suzgecler(s ?? const MusteriSayilari())),
      if (_suzgec == MusteriSuzgeci.borclu && s != null)
        SliverToBoxAdapter(child: _toplamAlacak(s)),
      SliverToBoxAdapter(
        child: StreamBuilder<int>(
          stream: _adetAkisi(),
          builder: (context, adet) => _sonucSatiri(adet.data),
        ),
      ),
      if (snap.hasError)
        const SliverToBoxAdapter(child: SipHataEkran())
      else if (satirlar == null)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: SipSpace.govde),
            child: SipIskelet(),
          ),
        )
      else if (satirlar.isEmpty)
        SliverToBoxAdapter(child: _bosSonuc())
      else
        _kart(satirlar),
    ];
  }

  Widget _suzgecler(MusteriSayilari s) {
    final cipler = <(MusteriSuzgeci, String, int?)>[
      (MusteriSuzgeci.tumu, 'Tümü', null),
      (MusteriSuzgeci.borclu, 'Borçlu', s.borclu),
      (MusteriSuzgeci.konumsuz, 'Konumsuz', s.konumsuz),
      // Sayısı sıfır olan bu iki çip çizilmez (prototip); seçiliyken sayı düşse de kalır.
      if (s.bugunEklenen > 0 || _suzgec == MusteriSuzgeci.bugunEklenen)
        (MusteriSuzgeci.bugunEklenen, 'Bugün eklenen', s.bugunEklenen),
      if (s.karaListe > 0 || _suzgec == MusteriSuzgeci.karaListe)
        (MusteriSuzgeci.karaListe, 'Kara liste', s.karaListe),
    ];
    // Yatay kaydırma: büyük yazı tipinde beş çip satıra sığmaz (widget testi ~1.8x geniş font).
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(SipSpace.govde, 0, SipSpace.govde, 12),
        itemCount: cipler.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (deger, etiket, sayi) = cipler[i];
          return SipCip(
            etiket: etiket,
            sayi: sayi,
            secili: _suzgec == deger,
            onTap: () => setState(() => _suzgec = deger),
          );
        },
      ),
    );
  }

  Widget _toplamAlacak(MusteriSayilari s) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 4, SipSpace.govde, 16),
      child: SipKart(
        radius: SipRadius.br3,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Toplam alacak',
                    style: SipText.metin(12.5, w: 600).copyWith(color: t.muted),
                  ),
                  Text(
                    sipPara(s.toplamAlacakKurus),
                    style: SipText.tutar(20, w: 800).copyWith(color: t.danger, height: 1.25),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${s.borclu} müşteri · en yüksek üstte',
              style: SipText.tutar(12.5, w: 600).copyWith(color: t.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sonucSatiri(int? adet) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde + 4, 0, SipSpace.govde, 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              adet == null ? '' : '$adet sonuç',
              style: SipText.tutar(13, w: 600).copyWith(color: t.muted),
            ),
          ),
          if (_suzgec != MusteriSuzgeci.borclu)
            SipSiraSecici(
              secenekler: const ['Yeni', 'A–Z', 'Son sipariş', 'Borç'],
              secili: _siralar.indexOf(_sira),
              onSec: (i) => setState(() => _sira = _siralar[i]),
            ),
        ],
      ),
    );
  }

  Widget _kart(List<CustomerRow> satirlar) {
    final t = context.sip;
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
      sliver: DecoratedSliver(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: SipRadius.br24,
          boxShadow: t.koyu ? null : SipGolge.soft,
        ),
        sliver: SliverList.separated(
          itemCount: satirlar.length,
          separatorBuilder: (_, _) =>
              Divider(height: 1, thickness: 1, color: t.ink.withValues(alpha: .06)),
          // REHBER YALNIZ İLK SATIRI İŞARET EDER (`i == 0`): hedef adı tek olmalı.
          itemBuilder: (context, i) {
            if (i >= satirlar.length - 30) _dahaYukle(satirlar.length);
            return rehberSar(
              i == 0 ? 'musteri.satir' : null,
              MusteriListeSatiri(
                satir: satirlar[i],
                maskeli: widget.yetki.telefonMaskeleme,
                ilk: i == 0,
                son: i == satirlar.length - 1,
                onAc: () => _ac(satirlar[i].customer),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _bosSonuc() {
    final arama = _sorgu.trim();
    // BOŞ DURUM KAPSAMI BİLİR: kısıtlı kuryeye "müşteri yok" demek bayinin defterinin boş
    // olduğunu söylerdi — oysa yalnız ONA düşen bir iş yok.
    final kapsamli = _kapsamKullanicisi != null && arama.isEmpty && _suzgec == MusteriSuzgeci.tumu;
    final rakamli = RegExp(r'\d').hasMatch(arama);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
      child: SipKart(
        radius: SipRadius.br24,
        child: kapsamli
            ? const SipBosDurum(
                ikon: 'Users',
                baslik: 'Size düşen müşteri yok',
                aciklama: 'Size sipariş atandığında müşterisi burada görünür',
              )
            : SipBosDurum(
                ikon: 'Users',
                baslik: 'Müşteri bulunamadı',
                aciklama: 'Farklı bir arama deneyin ya da yeni müşteri ekleyin',
                aksiyon: 'Müşteri ekle',
                onAksiyon: () => _yeniMusteri(
                  ad: rakamli || arama.isEmpty ? null : arama,
                  telefon: rakamli ? arama : null,
                ),
              ),
      ),
    );
  }

  /// Hiç müşterisi olmayan bayinin karşılama kartı (prototip "İlk müşterinizi ekleyin").
  Widget _ilkMusteri() {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 0),
      child: SipKart(
        radius: SipRadius.br4,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.butter, borderRadius: SipRadius.br3),
              child: SipIcon('Users', boyut: 28, renk: t.butterInk),
            ),
            const SizedBox(height: 16),
            Text(
              'İlk müşterinizi ekleyin',
              textAlign: TextAlign.center,
              style: SipText.metin(19, w: 800).copyWith(color: t.ink, letterSpacing: -.4),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 270),
              child: Text(
                'Telefon çaldığında numara kendiliğinden gelir, sipariş açarken müşteri de kaydedilir',
                textAlign: TextAlign.center,
                style: SipText.metin(14, h: 1.6).copyWith(color: t.muted),
              ),
            ),
            const SizedBox(height: 20),
            SipButon(
              etiket: 'Müşteri ekle',
              ikon: 'UserPlus',
              yukseklik: SipButonBoy.buyuk,
              genisle: true,
              onTap: _yeniMusteri,
            ),
          ],
        ),
      ),
    );
  }
}
