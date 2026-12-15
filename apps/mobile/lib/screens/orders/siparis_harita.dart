// SİPARİŞ HARİTASI — açık siparişlerin durakları, rota sırasında numaralı pinlerle.
//
// NEDEN VAR: "Oto Sırala (rota)" bir SIRA üretiyordu ama kurye o sıranın yeryüzünde neye
// benzediğini göremiyordu. Liste "1, 2, 3" der; harita "önce şu mahalle, sonra dönüp bu sokak"
// der ve saçma bir rotayı kurye tek bakışta yakalar. Duraklar kesikli bir ROTA ÇİZGİSİYLE
// sırayla bağlanır (cihaz konumu biliniyorsa oradan başlar) — sıra okunmak zorunda kalmaz.
//
// ÜÇ KURAL:
//  • VERİ yalnız AÇIK siparişlerdir (teslim edileni haritada göstermek yapılacak işi şişirir).
//    Koordinatı olmayan açık sipariş haritaya GİRMEZ ama SAYISI üstte yazar — sessizce yutmak
//    kuryeye eksik rota koşturur.
//  • HARİTA MOTORU tek dikişten geçer ([haritaTuvaliUret]): üretimde Yandex MapKit (vektör, her
//    yakınlıkta keskin — 2026-09-28'e dek resim karolar yakınlaşınca pikselleşiyordu), testte
//    içeriği widget olarak çizen sahte. Widget testi ağa ve platform görünümüne ASLA uzanmaz.
//  • ZEMİN YÜKLENEMEZSE (çevrimdışı) PİNLER YİNE ÇİZİLİR: pinler motorun kendi nesneleridir,
//    zeminden bağımsızdır. MapKit daha önce bakılan bölgeyi kendi önbelleğinden gösterir.
//
// YENİ ARAYÜZ (prototip `MapPage`, dilim 3d, 2026-12-04): üstte geri + cam başlık + yuvarlak
// düğmeler (Oto sıralama, Kuryeleri göster/gizle, kuryede Sıradakine odakla), altında lejant ya
// da odaklanılan kişinin rota bandı; altta pinle eşzamanlı kayan sipariş kartları. Pine dokunmak
// kartı seçer (özet penceresi kalktı); karta dokunmak sipariş detayını açar.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../konum/cihaz_konumu.dart';
import '../../repo/tenant_settings_repository.dart' show watchDukkanKonumu;
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import 'harita_icerigi.dart';
import 'harita_isaretler.dart';
import 'harita_kart_rayi.dart';
import 'harita_kontrolleri.dart';
import 'harita_kurye_katmani.dart';
import 'harita_sorgulari.dart';
import 'harita_tuvali.dart';
import 'harita_yol_cizgisi.dart';
import 'order_detail_screen.dart';
import 'order_list_eylemler.dart';
import 'order_queries.dart';
import 'oto_siralama.dart';
import 'oto_siralama_penceresi.dart';
import 'siparis_gruplari.dart';
import 'siparis_harita_gorunumu.dart';
import 'siparis_karti.dart';
import 'siparis_liste_kaynagi.dart';
import 'teslim_akisi.dart';

// Konumsuz bandı 500 satır sınırı için ayrı dosyada; harita ekranının DIŞ YÜZEYİ değişmez —
// çağıranlar ve testler onu hâlâ bu dosyadan tanır (sözleşme).
export 'harita_isaretler.dart' show KonumsuzBant;
export 'siparis_harita_gorunumu.dart';

/// Açık siparişlerin haritası. Pin numaraları listedeki sırayı (oto sıralamadan sonra ROTA
/// sırasını) taşır ve "Oto Sırala" düğmesi de burada durur — sıra üretildiği ekranda görünür.
class SiparisHaritaEkrani extends StatefulWidget {
  const SiparisHaritaEkrani({
    super.key,
    required this.db,
    required this.writable,
    this.canAssign = false,
  });

  final AppDatabase db;

  /// Pine dokununca açılan detay sheet'ine geçirilir; ayrıca "Oto Sırala" KAPISIDIR — sıra
  /// `sort_set` olayı yazar, salt-okunur kipte düğme pasif çizilir ve gerekçesi yazar.
  final bool writable;
  final bool canAssign;

  @override
  State<SiparisHaritaEkrani> createState() => _SiparisHaritaEkraniState();
}

class _SiparisHaritaEkraniState extends State<SiparisHaritaEkrani> {
  late final Stream<HaritaVerisi> _veri = watchHaritaDuraklari(widget.db);
  late final Stream<({double lat, double lng})?> _dukkan = watchDukkanKonumu(widget.db);

  /// Cihazın konumu — alınabildiyse ayrı bir işaretle çizilir. Alınamazsa harita ENGELLENMEZ:
  /// kuryenin nerede olduğu bir kolaylıktır, durakların yeri ise asıl iştir.
  HaritaNoktasi? _cihaz;

  /// Kalan oto-sıralama hakkı (sunucu sahipli, senkronla iner). null = HENÜZ BİLİNMİYOR →
  /// düğme kontör YAZMADAN, PASİF çizilir. Uydurma bir sayı göstermek yasak: kullanıcı
  /// "34 hakkım var" deyip tıkladığında sunucu 409 dönerse güven kaybolur.
  int? _otoHak;
  StreamSubscription<SyncMetaData>? _metaAbone;

  /// İstek yolda mı — kontörlü eylemde ikinci dokunuş ikinci hak demektir.
  bool _otoKosuyor = false;

  /// Odaklanılan kişinin grubu (`SiparisGrubu.anahtar`); null = hepsi. Oto sıralama penceresinde
  /// "Sırala"ya basılınca o kişiye odaklanılır, rota bandının çarpısı odağı kaldırır.
  String? _seciliGrup;

  /// Kart rayında seçili sipariş (pini halkalı). Geçersizse görünen ilk durak.
  String? _secili;

  /// Kurye katmanı açık mı (üstteki motor düğmesi).
  bool _kuryelerAcik = true;

  HaritaKamerasi? _kamera;

  /// Kartların verisi: liste ekranının kaynağının aynısı (kalemler, kod, adres, kurye adı).
  late final SiparisListeKaynagi _kaynak = SiparisListeKaynagi(widget.db);
  Map<String, OrderListItem> _acik = const {};
  StreamSubscription<List<OrderListItem>>? _acikAbone;

  /// Bu ekranda EN AZ BİR kez sıra yazıldı mı. Geri dönerken listeye sinyal olarak verilir;
  /// liste bunu görünce "Rota sırası" kipine geçer. Sinyal Navigator sonucudur: iki ekran
  /// arasında paylaşılan bir bayrak tutmak, ekranlardan biri kapandığında bayat kalırdı.
  bool _otoYapildi = false;

  @override
  void initState() {
    super.initState();
    _cihazKonumunuDene();
    _acikAbone = watchOrders(widget.db, OrderFilter.acik).listen((l) {
      if (mounted) setState(() => _acik = {for (final o in l) o.order.id: o});
    });
    // AKIŞA abone olunur, tek atış okunmaz: kontör sunucu sahiplidir ve GİRİŞ YANITINDA
    // GELMEZ — ilk senkron yazar. Tek atış okuma girişten hemen sonra 0 görür ve ekran
    // sonsuza dek "0 hak" gösterir (cihazda bu hâliyle yakalandı).
    _metaAbone = widget.db.watchSyncState().listen((meta) {
      // Oturum yoksa (token null) çevrimiçi eylem hiç sunulmaz.
      final yeni = meta.authToken == null ? null : meta.routeCredits;
      if (!mounted || yeni == _otoHak) return;
      setState(() => _otoHak = yeni);
    });
  }

  @override
  void dispose() {
    _metaAbone?.cancel();
    _acikAbone?.cancel();
    _kaynak.dispose();
    super.dispose();
  }

  Future<void> _cihazKonumunuDene() async {
    try {
      final k = await cihazKonumuOku();
      if (!mounted) return;
      setState(() => _cihaz = HaritaNoktasi(k.lat, k.lng));
    } on Object {
      // İzin yok / GPS kapalı / eklenti yok: SESSİZ. Kullanıcı buraya duraklarını görmeye geldi,
      // konum uyarısı almaya değil (o uyarıyı "Konum Güncelle" akışı zaten veriyor).
    }
  }

  /// Üstteki rota düğmesi: oto sıralama penceresi (kişi başına "Sırala"). Akış
  /// `oto_siralama.dart`ta, burada yalnız kilit, bekleme ve toast var.
  Future<void> _otoSiralamaAc(HaritaVerisi veri) async {
    if (_otoKosuyor) return;
    final grup = await otoSiralamaPenceresiAc(
      context,
      kisiler: [for (final g in veri.gruplar) OtoSiralamaKisisi.gruptan(g)],
      hak: _otoHak,
      yazilabilir: widget.writable,
    );
    if (grup == null || !mounted) return;
    setState(() => _otoKosuyor = true);
    final sonuc = await otoSiralaKos(widget.db, grup: grup);
    if (!mounted) return;
    setState(() {
      _otoKosuyor = false;
      // Sıra yazıldıysa pinler AKIŞTAN kendiliğinden yeniden numaralanır; harita o kişinin
      // rotasına odaklanır ve listeye dönüşte verilecek sinyal işaretlenir.
      if (sonuc.basarili) {
        _otoYapildi = true;
        if (veri.gruplu) _seciliGrup = grup;
      }
    });
    SipToast.goster(context, sonuc.mesaj);
  }

  /// Kurye haritasında (ya da tek kişilik bayide) "Sıradakine odakla": ilk durak seçilir ve
  /// kamera ona yaklaşır.
  void _siradakineOdakla(HaritaVerisi veri) {
    final ilk =
        _gorunenGruplar(veri).expand((g) => g.ogeler).firstOrNull ??
        veri.duraklar.firstOrNull;
    if (ilk == null) return;
    setState(() => _secili = ilk.orderId);
    unawaited(
      _kamera?.durakaYaklas(
        HaritaNoktasi(ilk.lat, ilk.lng),
        ortulenOran: SiparisHaritaGorunumu.rayOrtusu,
      ),
    );
  }

  /// Başlık çipinin sağındaki yuvarlak düğmeler (prototip `MapPage`).
  List<Widget> _ustDugmeler(HaritaVerisi? veri) {
    if (veri == null || veri.duraklar.isEmpty) return const [];
    final ekip = !veri.kuryeKipi && veri.kisiSirasi.length > 1;
    return [
      SipIkonButon(
        ikon: 'Route',
        etiket: 'Oto sıralama',
        tur: _seciliGrup != null
            ? SipYuvarlakTur.murekkep
            : SipYuvarlakTur.beyaz,
        onTap: () => unawaited(_otoSiralamaAc(veri)),
      ),
      if (ekip)
        SipIkonButon(
          ikon: 'Moped',
          etiket: _kuryelerAcik ? 'Kuryeleri gizle' : 'Kuryeleri göster',
          tur: _kuryelerAcik ? SipYuvarlakTur.murekkep : SipYuvarlakTur.beyaz,
          onTap: () => setState(() => _kuryelerAcik = !_kuryelerAcik),
        )
      else
        SipIkonButon(
          ikon: 'LocateFixed',
          etiket: 'Sıradakine odakla',
          onTap: () => _siradakineOdakla(veri),
        ),
    ];
  }

  /// Lejant ya da (bir kişiye odaklanıldıysa) o kişinin rota bandı.
  Widget _lejantYaDaBant(HaritaVerisi veri) {
    final g = veri.gruplar.where((g) => g.anahtar == _seciliGrup).firstOrNull;
    if (g == null) return HaritaLejanti(kuryeKipi: veri.kuryeKipi);
    return HaritaRotaBandi(
      ad: g.ad.trim().split(RegExp(r'\s+')).first,
      durak: g.ogeler.length,
      onKapat: () => setState(() => _seciliGrup = null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    // Donanım geri tuşu da sonucu TAŞIMALI: `pop()` sonuçsuz dönseydi kullanıcı rotayı
    // sıralayıp geri tuşuna bastığında liste hâlâ saat sırasında kalırdı.
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_otoYapildi);
      },
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: StreamBuilder<HaritaVerisi>(
            stream: _veri,
            builder: (context, snap) {
              final veri = snap.data;
              // HATA YUTULMAZ (2026-08-09 saha arızası): eskiden yalnız `snap.data`ya bakılıyordu,
              // yani sorgu PATLADIĞINDA `veri` sonsuza dek null kalıyor ve ekran "Yükleniyor"
              // iskeletinde donuyordu. Kullanıcı bekliyor, hiçbir şey gelmiyor, sebep hiçbir yerde
              // görünmüyor. Bu deponun defalarca bedel ödediği SESSİZ ARIZA sınıfının aynısı.
              final hata = snap.hasError;
              // Yeni arayüz (2026-12-03, prototip `MapPage`): harita ekranın tamamını kaplar,
              // başlık üstünde yüzer — geri düğmesi + cam başlık çipi ("Sipariş haritası · 6
              // açık"). Konumsuz bandı ve kişi şeridi çipin altında, yine haritanın üstünde.
              final kurye = veri?.kuryeKipi ?? false;
              final alt = hata
                  ? 'Yüklenemedi'
                  : veri == null
                  ? 'Yükleniyor'
                  : '${veri.duraklar.length} ${kurye ? 'teslimat' : 'açık'}';
              return Stack(
                children: [
                  Positioned.fill(
                    child: hata ? _hataGovdesi(snap.error) : _govde(veri),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: HaritaBaslikCipi(
                            baslik: kurye
                                ? 'Teslimatlarım'
                                : 'Sipariş haritası',
                            alt: alt,
                            onGeri: () => Navigator.of(context).maybePop(),
                            sonda: hata ? const [] : _ustDugmeler(veri),
                          ),
                        ),
                        if (!hata && veri != null && veri.duraklar.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _lejantYaDaBant(veri),
                            ),
                          ),
                        if (!hata && veri != null && veri.konumsuz > 0)
                          KonumsuzBant(adet: veri.konumsuz),
                      ],
                    ),
                  ),
                  if (!hata && veri != null && veri.duraklar.isNotEmpty)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 24 + MediaQuery.paddingOf(context).bottom,
                      child: _kartRayi(veri),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Grup anahtarı → renk. "Siz" temanın vurgusu, kuryeler kişiye bağlı sabit renk.
  Map<String, Color> _grupRenkleri(HaritaVerisi veri) => {
    for (final g in veri.gruplar)
      g.anahtar: grupRengi(
        g,
        vurgu: context.sip.accent,
        kisiSirasi: veri.kisiSirasi,
      ),
  };

  /// Şeritte seçili olanlar; seçili grup artık yoksa (siparişleri bitti) hepsi.
  List<SiparisGrubu<HaritaDuragi>> _gorunenGruplar(HaritaVerisi veri) {
    final secili = [
      for (final g in veri.gruplar)
        if (g.anahtar == _seciliGrup) g,
    ];
    return secili.isEmpty ? veri.gruplar : secili;
  }

  /// Alttaki kart rayı: görünen durakların kartları, haritadaki sırayla.
  Widget _kartRayi(HaritaVerisi veri) {
    final ids = [
      for (final g in _gorunenGruplar(veri))
        for (final d in g.ogeler) d.orderId,
    ];
    if (ids.isEmpty) ids.addAll([for (final d in veri.duraklar) d.orderId]);
    return ListenableBuilder(
      listenable: _kaynak,
      builder: (context, _) => HaritaKartRayi(
        kimlikler: ids,
        secili: _seciliGecerli(ids),
        onSec: (id) => setState(() => _secili = id),
        kart: (context, id) => _kart(id, kuryeGoster: !veri.kuryeKipi),
      ),
    );
  }

  String? _seciliGecerli(List<String> ids) =>
      ids.contains(_secili) ? _secili : ids.firstOrNull;

  /// Listedeki kartın aynısı (Kuryeye ver, Teslim et, dokununca detay).
  Widget _kart(String id, {required bool kuryeGoster}) {
    final o = _acik[id];
    if (o == null) return const SizedBox.shrink();
    return SiparisKarti(
      key: ValueKey('harita-kart-$id'),
      veri: _kaynak.kart(
        o,
        kuryeGoster: kuryeGoster && _kaynak.aktifKuryeler.isNotEmpty,
      ),
      onAc: () => _detayAc(o),
      onKuryeyeVer: widget.canAssign && _kaynak.aktifKuryeler.isNotEmpty
          ? () => siparisKuryesiniDegistir(
              context,
              db: widget.db,
              item: o,
              writable: widget.writable,
            )
          : null,
      onTeslim: widget.writable
          ? () => TeslimAkisi(
              db: widget.db,
              siparisId: o.order.id,
              toplamKurus: o.order.totalKurus,
              musteriId: o.order.customerId,
            ).calistir(context, onBildir: (m) => SipToast.goster(context, m))
          : null,
    );
  }

  /// Sorgu patladığında gösterilir. Teknik mesaj EKRANA YAZILIR — çünkü bu ekranın arızası
  /// yalnız sahada görülüyor ve kullanıcının okuyup iletebileceği tek kanal burası. KVKK açısından
  /// güvenli: mesaj Drift/SQLite'ın kendi metnidir (tablo/kolon adları), müşteri verisi taşımaz.
  ///
  /// KAYDIRILABİLİR ve KIRPILMIŞ olması şart — ilk yazımda ikisi de yoktu ve widget testi
  /// **3864 piksellik taşma** ile kırmızı yandı. Yani "hatayı göster" düzeltmesinin kendisi
  /// ikinci bir arıza üretiyordu: uzun bir yığın izi ekranı taşırıp okunamaz hâle getiriyordu.
  /// Ham hata metni EKRANA YAZILMAZ (kullanıcı kararı 2026-09-29: teknik ayrıntı ve sunucu
  /// bilgisi hiçbir koşulda gösterilmez). Eskiden istisnanın ilk 400 karakteri "destekle
  /// paylaşın" diye basılıyordu; bayiye bir şey anlatmıyor, iç yapıyı ise açığa çıkarıyordu.
  /// Ayrıntı geliştirici günlüğüne gider.
  Widget _hataGovdesi(Object? hata) {
    debugPrint('Harita verisi okunamadı: $hata');
    return const SingleChildScrollView(
      child: SipBosDurum(
        ikon: SipIcons.pin,
        baslik: 'Harita yüklenemedi',
        aciklama:
            'Siparişler haritaya yerleştirilemedi. Ekrandan çıkıp yeniden açın, sorun '
            'sürerse uygulamayı güncelleyin.',
      ),
    );
  }

  Widget _govde(HaritaVerisi? veri) {
    if (veri == null) return const SipIskelet(adet: 3);
    if (veri.duraklar.isEmpty) {
      // Veri yokken haritayı bir yere sabitlemek (Antalya vb.) anlamsız: kullanıcı boş bir
      // şehir görüp "pinlerim nerede" diye arar. Boş durum ne olduğunu söyler.
      return SipBosDurum(
        ikon: SipIcons.pin,
        baslik: 'Haritada gösterilecek sipariş yok',
        aciklama: veri.konumsuz > 0
            ? 'Açık siparişlerin adreslerinde konum kayıtlı değil. Sipariş detayındaki '
                  '"Konumu Kaydet" ile ekleyebilirsiniz.'
            : 'Açık sipariş yok. Yeni sipariş girildiğinde durağı burada görünür.',
      );
    }
    // KİŞİ GRUPLARI: görünen gruplar (şeritte seçili olan ya da hepsi) çizilir. Her grubun
    // rotası GERÇEK YOLDAN istenir (`GrupYollariKatmani`, kişi başına bir istek).
    final gorunen = _gorunenGruplar(veri);
    final duraklar = [for (final g in gorunen) ...g.ogeler];
    final renkler = _grupRenkleri(veri);
    final tekGrup = gorunen.length <= 1;
    // Kuryeye odaklanıldıysa yalnız o kuryenin pini kalır.
    final odakKurye = tekGrup && gorunen.isNotEmpty && !gorunen.single.kendi
        ? gorunen.single.kullaniciId
        : null;
    // Kurye katmanı KOŞULSUZ sarılır: rol kapısı katmanın İÇİNDEDİR (`harita_kurye_katmani.dart`).
    // Burada `if (patron)` yazmak, rolü ikinci bir yerde daha yorumlamak ve özelliğin ağaca hiç
    // bağlanmadığı hâli testlerden gizlemek olurdu.
    // Yol çizgisi katmanı da KOŞULSUZ sarılır: oturum/servis kapısı katmanın içindedir.
    return KuryeKatmani(
      db: widget.db,
      builder: (context, kuryeler) => GrupYollariKatmani(
        db: widget.db,
        gruplar: gorunen.isEmpty
            ? {'': duraklar}
            : {for (final g in gorunen) g.anahtar: g.ogeler},
        builder: (context, yollar) => StreamBuilder(
          stream: _dukkan,
          builder: (context, dukkan) => SiparisHaritaGorunumu(
          dukkan: switch (dukkan.data) {
            (:final lat, :final lng) => HaritaNoktasi(lat, lng),
            null => null,
          },
          duraklar: duraklar,
          gruplar: veri.gruplar.isEmpty ? null : gorunen,
          grupRenkleri: renkler,
          kuryeRengi: (id) => kisiRengi(id, kisiSirasi: veri.kisiSirasi),
          cihaz: _cihaz,
          kuryeler: [
            if (_kuryelerAcik)
              for (final k in kuryeler)
                if (odakKurye == null || k.userId == odakKurye) k,
          ],
          yol: tekGrup && yollar.isNotEmpty ? yollar.values.single : null,
          grupYollari: yollar,
          onDurak: (d) => setState(() => _secili = d.orderId),
          onKurye: (k) => kuryeOzetSheetAc(context, konum: k),
          onKamera: (k) => _kamera = k,
          secili: _seciliGecerli([for (final d in duraklar) d.orderId]),
          siraGoster: veri.kuryeKipi || _seciliGrup != null,
          kuryeKipi: veri.kuryeKipi,
        ),
        ),
      ),
    );
  }

  Future<void> _detayAc(OrderListItem o) => siparisDetaySheetAc(
    context,
    db: widget.db,
    orderId: o.order.id,
    writable: widget.writable,
    canAssign: widget.canAssign,
    // Başlık elimizde — sheet açılmadan ikinci bir sorgu atılmasın (liste ekranıyla aynı).
    baslik: o.customerName ?? 'Tezgâh satışı',
  );
}
