// Müşteri detayı — prototip `CustomerDetail` (dilim 5).
//
// Sıra: başlık (ad · #no · telefon · kara liste) → Ara / WhatsApp / Yol tarifi (Konum ekle) →
// adres kartı → bakiye kartı → özel fiyatlar → favoriler ve tercihler → Hesap hareketleri /
// Siparişler sekmeleri. Altta "Sipariş oluştur" ve "Son siparişi tekrarla". Sağ üstteki "…"
// müşteri işlemleri menüsünü açar (düzenle, özel fiyat, konum, tahsilat, düzeltme, kara liste,
// sil). Blokların gövdesi ayrı dosyalardadır; bu dosya veriyi bağlar ve eylemleri yetki ile
// salt-okunur kapılarından geçirerek yürütür.

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../rehber/rehber_hedef.dart';

import '../../data/app_database.dart';
import '../../repo/customer_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../orders/musteri_eylemleri.dart';
import '../orders/musteri_numara_secici.dart';
import '../orders/order_musteri_sorgulari.dart' show AdresBilgi;
import '../orders/order_form_screen.dart';
import '../orders/siparis_tekrari.dart';
import '../../repo/team.dart';
import 'customer_detail_cards.dart';
import 'customer_form_screen.dart';
import 'customer_sheets.dart';
import 'kara_liste.dart';
import 'musteri_detay_sekmeleri.dart';
import 'tahsilat_duzelt_sheet.dart';
import 'musteri_favorileri.dart';
import 'musteri_iletisim_sheetleri.dart';
import 'musteri_konum_sheet.dart';
import 'musteri_menu_sheet.dart';
import 'musteri_ozel_fiyatlari.dart';
import 'musteri_urun_tercihleri.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({
    super.key,
    required this.db,
    required this.customerId,
    required this.writable,
    required this.yetki,
    this.arayanNumara,
  });

  final AppDatabase db;
  final String customerId;
  final bool writable;

  /// Rol bazlı yetki (K2). Defter düzeltme yönetici işidir; kurye tahsilat alır ama defteri
  /// düzeltemez.
  ///
  /// ⚠️ ZORUNLU VE NULLABLE DEĞİL — 2026-08-13'te bu alan `RolYetkileri?` idi ve okumalar
  /// `widget.yetki?.alan ?? true` deseniyle yazılmıştı. Bu ekranın altı girişinden biri (Ayarlar →
  /// Çağrı Geçmişi → arama satırı) yetkiyi geçmiyordu; o yoldan giren KURYE müşteri silme · kara
  /// liste · defter düzeltme · maskesiz telefon eylemlerinin hepsine erişiyordu. Zorunlu alan,
  /// unutmayı DERLEME HATASINA çevirir. Tam yetkili görünüm isteyen çağıran
  /// `yetkiler(rol: 'patron', atamaHedefiVar: true)` geçer.
  final RolYetkileri yetki;

  /// Kart bir çağrıdan açıldıysa o çağrının numarası (2026-11-05). Başlık ve Ara/WhatsApp bu
  /// numarayı kullanır; verilmezse birincil numara yazar, düğmeler numara sorar.
  final String? arayanNumara;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  static const String saltOkunurMesaji = 'Aboneliğiniz sona erdiği için yeni kayıt eklenemiyor';
  static const String yetkisizMesaji = 'Bu işlem için yetkiniz yok';

  late final Stream<Customer?> _musteri = (widget.db.select(widget.db.customers)
        ..where((t) => t.id.equals(widget.customerId)))
      .watchSingleOrNull();

  late final Stream<List<CustomerPhone>> _telefonlar = (widget.db.select(widget.db.customerPhones)
        ..where((t) => t.customerId.equals(widget.customerId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.isPrimary)]))
      .watch();

  late final Stream<List<CustomerAddressesData>> _adresler =
      (widget.db.select(widget.db.customerAddresses)
            ..where((t) => t.customerId.equals(widget.customerId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.isPrimary)]))
          .watch();

  late final Stream<Order?> _sonSiparis = watchSonSiparis(widget.db, widget.customerId);

  late final MusteriNumaraSecici _numaraSecici = MusteriNumaraSecici(
    db: widget.db,
    customerId: widget.customerId,
    arayanNumara: widget.arayanNumara,
  );

  RolYetkileri get _y => widget.yetki;

  @override
  void dispose() {
    SipToast.temizle();
    super.dispose();
  }

  /// Yazma kapısı: salt-okunur kip ve rol yetkisi. İzin yoksa toast basar, `false` döner.
  bool _yazabilir({bool izin = true}) {
    if (!widget.writable) {
      SipToast.goster(context, saltOkunurMesaji);
      return false;
    }
    if (!izin) {
      SipToast.goster(context, yetkisizMesaji);
      return false;
    }
    return true;
  }

  void _bildir(String? metin) {
    if (metin != null && mounted) SipToast.goster(context, metin);
  }

  // ── Para ────────────────────────────────────────────────────────────────────────────────

  Future<void> _tahsilat(Customer c) async {
    if (!_yazabilir(izin: _y.tahsilat)) return;
    final ok = await tahsilatSheet(context,
        db: widget.db, customerId: c.id, bakiyeKurus: c.balanceKurus, musteriAd: c.name);
    if (ok == true) _bildir('Tahsilat kaydedildi');
  }

  Future<void> _duzeltme(Customer c) async {
    if (!_yazabilir(izin: _y.defterDuzeltme)) return;
    final ok = await duzeltmeSheet(context,
        db: widget.db, customerId: c.id, bakiyeKurus: c.balanceKurus);
    if (ok == true) _bildir('Düzeltme deftere işlendi');
  }

  /// Tamamlanmış tahsilatı düzelt/iptal et (2026-12-23) — defter düzeltme yetkisi, yani patron.
  Future<void> _tahsilatDuzelt(LedgerEntry tahsilat) async {
    if (!_yazabilir(izin: _y.defterDuzeltme)) return;
    _bildir(await tahsilatDuzeltSheet(context, db: widget.db, tahsilat: tahsilat));
  }

  Future<void> _ozelFiyat(Customer c, [Product? urun]) async {
    if (!_yazabilir(izin: _y.urunYonetimi)) return;
    _bildir(await ozelFiyatSheetAc(context,
        db: widget.db, customerId: c.id, musteriAd: c.name, urun: urun));
  }

  // ── Sipariş ─────────────────────────────────────────────────────────────────────────────

  /// Kara liste kapısı: engel BURADA, forma girmeden durur. Kullanıcıyı ürün seçtirip son
  /// adımda reddetmek, yapılmış emeği çöpe atmaktır.
  bool _siparisAcilabilir(Customer c) {
    if (!_yazabilir()) return false;
    if (karaListede(c)) {
      SipToast.goster(context, karaListeSiparisMesaji(c.name));
      return false;
    }
    return true;
  }

  void _siparis(Customer c) {
    if (!_siparisAcilabilir(c)) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) =>
          OrderFormScreen(db: widget.db, initialCustomerId: c.id, writable: widget.writable),
    ));
  }

  /// Son siparişi tekrarla: taslak SİPARİŞ FORMUNDA açılır, doğrudan yazılmaz (siparis_tekrari).
  Future<void> _tekrarla(Customer c, Order son) async {
    if (!_siparisAcilabilir(c)) return;
    final taslak = await siparisTekrarTaslagi(widget.db, son);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => OrderFormScreen(
        db: widget.db,
        initialCustomerId: c.id,
        writable: widget.writable,
        baslangicSatirlari: taslak,
      ),
    ));
  }

  // ── Müşteri yönetimi ────────────────────────────────────────────────────────────────────

  /// Kara listeye al / çıkar. ONAY İSTEMEZ: tek dokunuşla geri alınabilir ve rozet sonucu
  /// anında gösterir.
  Future<void> _karaListe(Customer c) async {
    if (!_yazabilir(izin: _y.musteriYonetimi)) return;
    final ekle = !karaListede(c);
    await CustomerRepository(widget.db).karaListe(c.id, ekle: ekle);
    _bildir(ekle ? 'Müşteri kara listeye alındı' : 'Müşteri kara listeden çıkarıldı');
  }

  /// Müşteriyi sil (tombstone). Onay ŞART — ürün olarak geri alınamaz. Borçlu müşteride tutar
  /// diyalogda yazar: silmek borcu silmez (defter append-only) ama bayi o borcu bir daha
  /// listede görmez. Kaybolan para değil, TAKİPtir.
  Future<void> _sil(Customer c) async {
    if (!_yazabilir(izin: _y.musteriYonetimi)) return;
    final borc = c.balanceKurus;
    final onay = await sipOnay(
      context,
      baslik: '${c.name} silinsin mi?',
      mesaj: borc > 0
          ? '${sipPara(borc)} borcu var. Silerseniz listede takip edemezsiniz'
          : 'Müşteri listeden kaldırılacak. Geçmiş kayıtları silinmez',
      onayEtiketi: 'Sil',
      tehlike: true,
    );
    if (!onay || !mounted) return;
    await CustomerRepository(widget.db).archive(c.id);
    if (!mounted) return;
    SipToast.goster(context, 'Müşteri silindi');
    Navigator.of(context).maybePop();
  }

  Future<void> _duzenle(
      Customer c, List<CustomerPhone> telefonlar, CustomerAddressesData? adres) async {
    if (!_yazabilir(izin: _y.musteriDuzenleme)) return;
    final ok = await musteriDuzenleSheet(context,
        db: widget.db, musteri: c, telefonlar: telefonlar, adres: adres);
    if (ok == true) _bildir('Müşteri bilgileri güncellendi');
  }

  // ── Konum ve iletişim ───────────────────────────────────────────────────────────────────

  /// Konum penceresi. Kurye de açar: kapının önünde pini gerçeğe oturtmak onun işidir.
  Future<void> _konum(Customer c, CustomerAddressesData? adres) async {
    if (adres == null) {
      SipToast.goster(context, 'Önce müşteriye adres ekleyin');
      return;
    }
    if (!_yazabilir()) return;
    final ok = await musteriKonumSheetAc(context,
        db: widget.db, musteriAd: c.name, adres: adres, ilce: adres.region);
    if (ok == true) _bildir('Konum kaydedildi');
  }

  Future<void> _whatsapp(Customer c, bool konumVar, String alici, {String? ilk}) =>
      whatsappSheetAc(
        context,
        kaynak: MusteriWaSablonlari(
          db: widget.db,
          musteri: c,
          konumVar: konumVar,
          borcHatirlatma: _y.borcHatirlatma,
        ),
        alici: alici,
        numaraSecici: _numaraSecici,
        ilk: ilk,
      );

  Future<void> _menu(
    Customer c,
    List<CustomerPhone> telefonlar,
    CustomerAddressesData? adres,
    bool konumVar,
  ) async {
    final secim = await musteriMenuAc(
      context,
      MusteriMenuSecenekleri(
        ad: c.name,
        karaListede: karaListede(c),
        konumVar: konumVar,
        duzenle: _y.musteriDuzenleme,
        ozelFiyat: _y.urunYonetimi,
        tahsilat: _y.tahsilat && c.balanceKurus <= 0,
        bakiyeDuzeltme: _y.defterDuzeltme,
        yonetim: _y.musteriYonetimi,
      ),
    );
    if (!mounted || secim == null) return;
    switch (secim) {
      case MusteriMenuSecimi.duzenle:
        await _duzenle(c, telefonlar, adres);
      case MusteriMenuSecimi.ozelFiyat:
        await _ozelFiyat(c);
      case MusteriMenuSecimi.konumGuncelle:
        await _konum(c, adres);
      case MusteriMenuSecimi.tahsilat:
        await _tahsilat(c);
      case MusteriMenuSecimi.bakiyeDuzeltme:
        await _duzeltme(c);
      case MusteriMenuSecimi.karaListe:
        await _karaListe(c);
      case MusteriMenuSecimi.sil:
        await _sil(c);
    }
  }

  // ── Çizim ───────────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Customer?>(
      stream: _musteri,
      builder: (context, snap) {
        final c = snap.data;
        if (c == null) {
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  SipUst(baslik: '', onGeri: () => Navigator.of(context).pop()),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: SipSpace.govde),
                    child: SipIskelet(adet: 3),
                  ),
                ],
              ),
            ),
          );
        }
        return StreamBuilder<List<CustomerPhone>>(
          stream: _telefonlar,
          builder: (context, telSnap) => StreamBuilder<List<CustomerAddressesData>>(
            stream: _adresler,
            builder: (context, adrSnap) {
              final adresler = adrSnap.data ?? const <CustomerAddressesData>[];
              return _govde(c, telSnap.data ?? const <CustomerPhone>[], adresler.firstOrNull);
            },
          ),
        );
      },
    );
  }

  Widget _govde(Customer c, List<CustomerPhone> telefonlar, CustomerAddressesData? adres) {
    final gosterilen =
        musteriNumarasiBul(telefonlar, widget.arayanNumara) ?? telefonlar.firstOrNull;
    final tel = gosterilen == null ? '' : sipTelefon(gosterilen.phoneE164);
    final maskeli = _y.telefonMaskeleme;
    final telGoster = maskeli ? telefonMaskele(tel) : tel;
    final kopya = maskeli || gosterilen == null ? null : gosterilen.phoneE164;
    final konumVar = adres?.lat != null && adres?.lng != null;
    final kara = karaListede(c);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SipUst(
              baslik: '',
              onGeri: () => Navigator.of(context).pop(),
              sag: [
                SipIkonButon(
                  ikon: 'Ellipsis',
                  etiket: 'Müşteri işlemleri',
                  onTap: () => _menu(c, telefonlar, adres, konumVar),
                ),
              ],
            ),
            Expanded(
              child: SipGovde(
                altBosluk: 32,
                children: [
                  RehberHedef(
                    id: 'musteridetay.kart',
                    child: MusteriDetayBaslik(
                      ad: c.name,
                      no: c.code,
                      telefon: telGoster,
                      kopyalanacak: kopya,
                      karaListede: kara,
                    ),
                  ),
                  const SizedBox(height: 16),
                  RehberHedef(
                    id: 'musteridetay.eylemler',
                    child: MusteriIletisimSirasi(
                      onAra: () => aramaSheetAc(
                        context,
                        ad: c.name,
                        telefon: telGoster,
                        kopyalanacak: kopya,
                        numaraSecici: _numaraSecici,
                      ),
                      onWhatsapp: () => _whatsapp(c, konumVar, telGoster),
                      konumVar: konumVar,
                      onYolTarifi: () async => _bildir(await konumuHaritadaAc(
                        adres == null
                            ? null
                            : AdresBilgi(metin: adres.addressText, lat: adres.lat, lng: adres.lng),
                        etiket: c.name,
                      )),
                      onKonumEkle: () => _konum(c, adres),
                    ),
                  ),
                  const SizedBox(height: 16),
                  MusteriAdresKarti(
                    adres: adresGosterimiDetay(adres?.addressText),
                    ilce: adres?.region,
                    not: c.note,
                    karaListede: kara,
                    konumVar: konumVar,
                    onAdresEkle: () => _duzenle(c, telefonlar, adres),
                    onKonumEkle: () => _konum(c, adres),
                  ),
                  const SizedBox(height: 16),
                  RehberHedef(
                    id: 'musteridetay.bakiye',
                    child: MusteriBakiyeKarti(
                      kurus: c.balanceKurus,
                      onHatirlat: _y.borcHatirlatma
                          ? () => _whatsapp(c, konumVar, telGoster, ilk: WaSablon.borc)
                          : null,
                      onTahsilat: () => _tahsilat(c),
                    ),
                  ),
                  MusteriOzelFiyatlari(
                    db: widget.db,
                    customerId: c.id,
                    onAc: _y.urunYonetimi ? (u) => _ozelFiyat(c, u) : null,
                  ),
                  // FAVORİLER ve TERCİHLER — düzenlemesi müşteri düzenleme yetkisine bağlı,
                  // görüntülemesi herkese açık: "bu müşteri ne alır" sorusunu cevaplarlar.
                  MusteriFavorileri(
                    db: widget.db,
                    customerId: c.id,
                    yazabilir: () => _yazabilir(izin: _y.musteriDuzenleme),
                  ),
                  MusteriUrunTercihleri(
                    db: widget.db,
                    customerId: c.id,
                    yazabilir: () => _yazabilir(izin: _y.musteriDuzenleme),
                  ),
                  RehberHedef(
                    id: 'musteridetay.defter',
                    child: MusteriDetaySekmeleri(
                      db: widget.db,
                      customerId: c.id,
                      hesapAcik: _y.musteriGecmisDefteri,
                      siparisAcik: _y.gecmisTeslimatlariGorme,
                      writable: widget.writable,
                      onTahsilat: widget.writable && _y.defterDuzeltme ? _tahsilatDuzelt : null,
                    ),
                  ),
                ],
              ),
            ),
            MusteriDetayAlti(
              sonSiparis: _sonSiparis,
              onSiparis: () => _siparis(c),
              onTekrar: (son) => _tekrarla(c, son),
            ),
          ],
        ),
      ),
    );
  }
}
