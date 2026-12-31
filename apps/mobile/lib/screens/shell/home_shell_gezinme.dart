// KABUĞUN GEZİNME YÜZEYİ — sekme seçimi · ekran açma · çekmece girişleri · FAB menüsü · çıkış.
//
// NEDEN AYRI DOSYA: `home_shell.dart` 1022 satıra çıkmıştı (500 satır kuralı). Bu yüzeyin ortak
// paydası tek cümle: "bir yere GİDİLİYOR". Hepsi `_git`ten geçer, hepsi çekmeceyi kapatır ve
// hepsi gitmeden önce yetki kapısını sorar — bu yüzden bir arada dururlar.
//
// ⚠️ İKİ GİRİŞ, TEK KAPI: bir ekrana hem bento kutusundan hem çekmeceden gidiliyorsa ikisi de
// AYNI fonksiyonu çağırır (`_borclularAc` deseni). Ayrı yazmak, iki girişin zamanla farklı
// yetkiyle açılması demektir — bu depoda tam olarak öyle bir açık doğdu (`CustomerDetailScreen`).
//
// NEDEN `part` ve `setState` yerine `_durumDegisti`: gerekçe `home_shell_cagri.dart` başlığında.

part of 'home_shell.dart';

/// Kabuğun GEZİNME yüzeyi.
extension _GezinmeYuzeyi on _HomeShellState {
  /// Menü açılırken üstte sayfa yoksa (kabuk ekranı görünür) vurgulanacak sayfa da yoktur.
  void _cekmeceyiAc() => _durumDegisti(() {
        if (ModalRoute.of(context)?.isCurrent ?? true) _aktifGiris = null;
        _cekmece = true;
      });

  /// Çekmecenin içeriği — kabuğun her `build`inde yeniden kurulur, kök katmandaki girdi çizer.
  Widget _cekmeceKur(RolYetkileri yetki) {
    return SipCekmece(
      acik: _cekmece,
      onKapat: () => _durumDegisti(() => _cekmece = false),
      isletmeAdi: _isletmeAdi,
      kullaniciAdi: _userName,
      rol: _userRole,
      onGiris: _cekmeceGirisi,
      ozet: _cekmeceOzeti,
      aktif: _aktifGiris,
      uyari: _cekmeceUyarisi,
      abonelikMetni: _abonelikMetni,
      abonelikUyari: _abonelikUyari,
      otoSiralamaHakki: _otoHak,
      otoSiralamaAylik: _otoAylik,
      surum: yenilikDeposu.surum,
      yenilikVar: yenilikDeposu.yeniVar,
      // Destek hattı sunucu ayarıdır (ENVANTER F.2); tanımlanana kadar düğme çizilmez.
      onDestek: null,
      // "Tek kişilik işletme" AÇIK bir işletme ayarıdır (dilim 8): türetilmiş değer değil, kurye
      // eklememiş patron Kuryeler satırını kaybetmesin.
      tekKisilik: _tekKisilik,
      borclularGorunur: yetki.toplamBorclulariGorme,
      cagriGunluguGorunur: yetki.cagriGunlugu,
      urunlerGorunur: yetki.urunYonetimi,
      isletmeGorunur: _patronMu,
      muafGorunur: yetki.muafTelefonYonetimi,
      raporlarGorunur: yetki.gecmisHesapArsivi,
    );
  }

  /// Kalan gün (sunucu saatine göre). Bilinmiyorsa null.
  int? get _kalanGun {
    final bitis = _validUntil;
    if (bitis == null) return null;
    final simdi = _sunucuSimdi ?? DateTime.now().toUtc();
    return bitis.difference(simdi).inHours ~/ 24;
  }

  /// Çekmecedeki NÖTR abonelik rozeti. Fiyat, plan adı, "yenile" YOK (mağaza kuralı).
  String? get _abonelikMetni {
    if (_kilit) return 'Süre doldu';
    final gun = _kalanGun;
    if (gun == null) return null;
    final g = gun < 0 ? 0 : gun;
    return _abonelikDurumu == 'trial' ? 'Deneme · $g gün' : 'Abonelik · $g gün';
  }

  bool get _abonelikUyari => _kilit || (_kalanGun ?? 99) <= 3;

  /// Tek satırlık kırmızı uyarı. Öncelik: çevrimdışı > bekleyen/gönderilemeyen > oturum > abonelik.
  CekmeceUyarisi? get _cekmeceUyarisi {
    final bant = _senkronBandi;
    final bekleyen = _sonSenkron?.beklemede ?? 0;
    void hesap() => _cekmeceGirisi(CekmeceGiris.hesap);
    void kapat() => _durumDegisti(() => _cekmece = false);
    return switch (bant) {
      SipBantTuru.cevrimdisi => CekmeceUyarisi(
          ikon: 'CloudOff',
          metin: bekleyen > 0
              ? 'Çevrimdışı · $bekleyen kayıt telefonda bekliyor'
              : 'Çevrimdışı, kayıtlar telefona yazılıyor',
          onTap: kapat),
      SipBantTuru.bekleyen => CekmeceUyarisi(
          ikon: 'CloudUpload', metin: '$bekleyen kayıt gönderilmeyi bekliyor', onTap: kapat),
      SipBantTuru.karantina => CekmeceUyarisi(
          ikon: 'CloudOff', metin: '$_karantina kayıt gönderilemedi', onTap: kapat),
      SipBantTuru.oturum =>
        CekmeceUyarisi(ikon: 'LogIn', metin: 'Oturumunuz kapandı, yeniden giriş yapın', onTap: hesap),
      SipBantTuru.sunucu || SipBantTuru.hata =>
        CekmeceUyarisi(ikon: 'CloudOff', metin: 'Şu an bağlantı kurulamıyor', onTap: kapat),
      null => _kilit
          ? CekmeceUyarisi(ikon: 'Lock', metin: 'Abonelik sona erdi', onTap: hesap)
          : null,
    };
  }

  void _sekmeSec(SipSekme s) {
    _durumDegisti(() {
      _sekme = s;
      _cekmece = false;
    });
  }

  Future<void> _git(Widget ekran, {RehberYuzey? rehber}) async {
    _durumDegisti(() => _cekmece = false);
    await Navigator.of(context).push(MaterialPageRoute(
      // REHBER TURU BURADA SARILIR, ekranların İÇİNDE değil: sekiz ekranın her birine
      // `RehberSahne` eklemek sekiz ayrı yerde unutulabilecek bir bağ demekti ve bu depoda
      // tam olarak öyle bir unutma yaşandı (`rol` geçilmeyen `KuryelerEkrani`). Tek kapıdan
      // geçen gezinmenin tek avantajı budur — turu da tek yerden takıyoruz.
      builder: (_) => rehber == null
          ? ekran
          : RehberSahne(yuzey: rehber, kuryeMi: _kuryeMi, child: ekran),
    ));
    // Dönüşte elle tazeleme YOK: sync_meta akışı, açılan ekranın yaptığı her yazımı zaten
    // yakalar (tema, profil, kontör…). İki yol tutmak ikisinin ayrışması demekti.
  }

  void _cekmeceGirisi(CekmeceGiris g) {
    // Çekmeceden gidiş YIĞINI SIFIRLAR (prototip `jump`): menüden sayfadan sayfaya geçmek geri
    // tuşunda bütün ara sayfaları gezdirmesin. Gidilen sayfa menüde vurgulanır.
    Navigator.of(context).popUntil((r) => r.isFirst);
    _durumDegisti(() => _aktifGiris = g);
    _girisAc(g);
  }

  void _girisAc(CekmeceGiris g) {
    switch (g) {
      case CekmeceGiris.bildirimler:
        // Zil ile AYNI yol: satıra dokununca dönen hedef açılır (eskiden `_git` dönüşü
        // yutuyordu ve çekmeceden açılan listede satıra dokunmak hiçbir yere gitmiyordu).
        _bildirimleriAc();
      case CekmeceGiris.yenilikler:
        _git(const SurumNotlariEkrani());
      case CekmeceGiris.raporlar:
        _raporlariAc();
      case CekmeceGiris.giderler:
        _giderleriAc();
      case CekmeceGiris.borclular:
        // Bento kutusuyla AYNI fonksiyon: iki giriş noktası, TEK yetki kapısı. Ayrı yazsaydık
        // ikisi zamanla ayrışırdı — bu depoda aynı ekranın iki girişinin farklı yetkiyle
        // açılması bir güvenlik açığına dönüştü (bkz. `CustomerDetailScreen.yetki`).
        _durumDegisti(() => _cekmece = false);
        _borclularAc();
      case CekmeceGiris.cagriGunlugu:
        _cagriGecmisiAc();
      case CekmeceGiris.harita:
        _git(SiparisHaritaEkrani(db: widget.db, writable: _yazilabilir),
            rehber: RehberYuzey.harita);
      case CekmeceGiris.hesap:
        _git(HesapEkrani(
            db: widget.db,
            session: widget.session,
            onCikis: _cikis,
            onEsitleme: _senkronPenceresi));
      case CekmeceGiris.isletme:
        if (!_patronMu) {
          SipToast.goster(context, 'İşletme ayarlarını yalnız patron düzenler');
          return;
        }
        _git(IsletmeProfiliEkrani(db: widget.db, writable: _yazilabilir));
      case CekmeceGiris.mesajlar:
        if (!_patronMu) {
          SipToast.goster(context, 'Mesajları yalnız patron düzenler');
          return;
        }
        _git(MesajSablonlariEkrani(db: widget.db, writable: _yazilabilir));
      case CekmeceGiris.urunler:
        if (!_yetki.urunYonetimi) {
          SipToast.goster(context, 'Ürünleri yalnız patron düzenler');
          return;
        }
        _git(ProductListScreen(db: widget.db, writable: _yazilabilir, rol: _userRole),
            rehber: RehberYuzey.urunler);
      case CekmeceGiris.kuryeler:
        // ⚠️ `rol` GEÇİLMEZSE PATRON DA GİREMEZ. Kapı (`YoneticiKapisi`) izin listesidir ve
        // bilinmeyen rolde KAPANIR (2026-08-17 kararı); geçilmeyen `rol` null demektir, null da
        // "kurye" ile aynı kovada. Bu satır bir vardiya boyunca rolsüz kaldı ve patron kendi
        // kuryelerini yönetemedi. Artık dört korunan ekranda da `rol` ZORUNLU alandır —
        // unutulursa derlenmez, sahada değil burada patlar.
        _git(
            KuryelerEkrani(
              db: widget.db,
              writable: _yazilabilir,
              rol: _userRole,
              yetki: _yetki,
              kullaniciId: _userId,
              onHarita: () => _girisAc(CekmeceGiris.harita),
            ),
            rehber: RehberYuzey.kuryeler);
      case CekmeceGiris.muaf:
        if (!_yetki.muafTelefonYonetimi) {
          SipToast.goster(context, 'Muaf numaraları yalnız patron düzenler');
          return;
        }
        // `rol` zorunlu — gerekçe yukarıda (kuryeler dalı). Bu satır da aynı açığı taşıyordu.
        _git(MuafEkrani(db: widget.db, writable: _yazilabilir, rol: _userRole));
      case CekmeceGiris.urunKategorileri:
        if (!_yetki.urunYonetimi) {
          SipToast.goster(context, 'Ürünleri yalnız patron düzenler');
          return;
        }
        _git(UrunKategorileriEkrani(db: widget.db, writable: _yazilabilir, rol: _userRole));
      case CekmeceGiris.giderKategorileri:
        _git(GiderKategorileriEkrani(db: widget.db, writable: _yazilabilir, rol: _userRole));
      case CekmeceGiris.ayarlar:
        _git(AyarlarEkrani(
          db: widget.db,
          rol: _userRole,
          yetki: _yetki,
          writable: _yazilabilir,
          // Ayarlardan açılan sayfalar çekmeceyle AYNI kapıdan geçer.
          onHedef: _ayarHedefi,
          onSihirbaz: _sihirbaziAc,
          koyuTema: _tema,
          onTema: _tema.ayarla,
          // Faz 0 gecikme ölçüm ekranı: TASARIMDA YOK ama arayan-tanımanın 1 sn bütçesini
          // (kırmızı çizgi) ölçen tek araç. Ayarlar satırı `kDebugMode` ile sarmalı, yani
          // üretimde esnafın menüsünde görünmez. Bu geri çağrım OLMADAN satır hiç çizilmez
          // ve `Phase0Screen` erişilemeyen dosyaya döner (çekmece ölü dalı dersi).
          onOlcumler: () => _git(Phase0Screen(db: widget.db)),
        ), rehber: RehberYuzey.ayarlar);
      case CekmeceGiris.yardim:
        // KAPI YOK ve olmayacak: yardım her role açıktır. Ekran zaten role göre süzülür
        // (kurye yapamayacağı işin tarifini görmez) — o karar `NasilYapilirEkrani`nin işi.
        _git(NasilYapilirEkrani(kuryeMi: _kuryeMi, onGoster: _yardimHedefi));
    }
  }

  /// Yardımdaki "Bana göster". Sekmeler doğrudan seçilir, sayfalar çekmeceyle AYNI kapıdan
  /// açılır: yetkisi olmayan kullanıcıya sayfa açılmaz, sebebi söylenir.
  void _yardimHedefi(NasilHedef h) => switch (h) {
        NasilHedef.siparisler => _sekmeSec(SipSekme.siparis),
        NasilHedef.musteriler => _sekmeSec(SipSekme.musteri),
        NasilHedef.kasa => _sekmeSec(SipSekme.gunSonu),
        NasilHedef.borclular => _girisAc(CekmeceGiris.borclular),
        NasilHedef.cagrilar => _girisAc(CekmeceGiris.cagriGunlugu),
        NasilHedef.urunler => _girisAc(CekmeceGiris.urunler),
        NasilHedef.kuryeler => _girisAc(CekmeceGiris.kuryeler),
        NasilHedef.mesajlar => _girisAc(CekmeceGiris.mesajlar),
        NasilHedef.muaf => _girisAc(CekmeceGiris.muaf),
        NasilHedef.ayarlar => _girisAc(CekmeceGiris.ayarlar),
      };

  /// İşletme ve Mesajlar yalnız patronundur. Doğrudan rol sorulur: bu yüzeyin tek ölçütü budur
  /// (bu yüzeyin tek ölçütü rol adıdır, matris alanı değil).
  bool get _patronMu => _userRole == 'patron';

  /// Kurye kipinde miyiz — rehberin (görev kartı + turlar) hangi anlatıyı kuracağını belirler.
  ///
  /// ⚠️ `RolYetkileri` DEĞİL ROL sorulur ve bu bilinçli: rehber bir YETKİ kapısı değil, bir
  /// ANLATI seçimidir. Yetkisi genişletilmiş bir kurye yine kuryedir ve gün sonunda kasa
  /// devreder; ona "günü kapat" anlatmak yanlış olurdu. Bilinmeyen rol yönetici sayılır —
  /// yetki kapılarının tersine, çünkü burada yanlış tarafın bedeli bir güvenlik açığı değil,
  /// bir yanlış cümledir ve yöneticinin anlatısı ikisini de kapsar.
  bool get _kuryeMi => _userRole == 'kurye';

  /// "İlk adımlar" kartındaki maddeye dokunulduğunda nereye gidilir.
  ///
  /// KAPILAR BURADA, KARTTA DEĞİL: kart yalnız niyeti devreder (`onArama`, `onBorclular`
  /// deseninin aynısı). Var olan girişler YENİDEN YAZILMAZ, aynı fonksiyonlar çağrılır —
  /// bu depoda aynı ekranın iki girişinin ayrı yazılması bir yetki açığına dönüşmüştü.
  Future<void> _gorevAc(RehberGorev g) async {
    switch (g) {
      case RehberGorev.arayanTanima:
        await _sihirbaziAc();
      case RehberGorev.urun:
        _cekmeceGirisi(CekmeceGiris.urunler);
      case RehberGorev.kurye:
        _cekmeceGirisi(CekmeceGiris.kuryeler);
      case RehberGorev.musteri:
        if (!_yazilabilir || !_yetki.musteriDuzenleme) {
          SipToast.goster(context, 'Müşteri ekleme yetkiniz yok');
          return;
        }
        await _musteriEkle();
      case RehberGorev.siparis:
        if (!_yazilabilir || !_yetki.siparisAcma) {
          SipToast.goster(context, 'Sipariş açma yetkiniz yok');
          return;
        }
        _yeniSiparis();
      // Kuryenin maddeleri bir KURULUM adımı değil bir İŞ adımıdır; açılacak bir form yok,
      // yalnız işin yapıldığı sekmeye götürülür.
      case RehberGorev.teslimat || RehberGorev.tahsilat:
        _sekmeSec(SipSekme.siparis);
      case RehberGorev.kasaDevri:
        _sekmeSec(SipSekme.gunSonu);
    }
  }

  Future<void> _musteriAc(String musteriId, {String? arayanNumara}) => _git(
        CustomerDetailScreen(
          db: widget.db,
          customerId: musteriId,
          writable: _yazilabilir,
          yetki: _yetki,
          arayanNumara: arayanNumara,
        ),
        rehber: RehberYuzey.musteriDetay,
      );

  /// Sihirbazı push eder ve BİTİRİLDİYSE tasarımdaki toast'ı basar
  /// (`s-uygulama.jsx:61` `ping('Kurulum tamamlandı')`). Kapatılırsa (çarpı) toast yok.
  Future<void> _sihirbaziAc() async {
    _durumDegisti(() => _cekmece = false);
    var bitti = false;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (rotaCtx) => IzinSihirbazi(
        denemeNumarasi: () => cagriDenemeNumarasi(widget.db),
        onBitti: () {
          bitti = true;
          Navigator.of(rotaCtx).pop();
        },
      ),
    ));
    await kurulumuDamgala(widget.db);
    if (!mounted || !bitti) return;
    SipToast.goster(context, 'Kurulum tamamlandı');
  }

  Future<void> _cikis() async {
    _durumDegisti(() => _cekmece = false);
    // Tasarımda onay yalnız başlık + "Çıkış" düğmesidir (`s-uygulama.jsx:108`), mesaj YOK:
    // "kayıtlarınız cihazda kalır" cümlesi kullanıcının sormadığı bir soruyu cevaplıyordu.
    final ok = await sipOnay(
      context,
      baslik: 'Çıkış yapılsın mı?',
      onayEtiketi: 'Çıkış',
      tehlike: true,
    );
    if (!ok) return;
    await widget.session.logout();
    widget.onLoggedOut();
  }

  void _yeniSiparis() =>
      _git(OrderFormScreen(db: widget.db, writable: _yazilabilir));

  /// Bugün aramasında bulunamayan ad/numara: yeni müşteri formu dolu açılır (rakamsa telefon).
  void _yeniMusteriyleSiparis(String metin) {
    final rakam = RegExp(r'\d').hasMatch(metin);
    _git(OrderFormScreen(
      db: widget.db,
      writable: _yazilabilir,
      yeniMusteriAdi: rakam ? null : metin,
      yeniMusteriTelefonu: rakam ? metin : null,
    ));
  }

  /// Bugün ekranının aramasından / son arama kartından: kayıtlı müşteriyle yeni sipariş.
  void _musteriyleSiparis(String musteriId) {
    if (!_yetki.siparisAcma) {
      SipToast.goster(context, 'Sipariş açma yetkiniz yok');
      return;
    }
    _git(OrderFormScreen(db: widget.db, writable: _yazilabilir, initialCustomerId: musteriId));
  }

  /// Bugün ekranındaki aktif sipariş kartının teslim düğmesi — siparişler listesiyle AYNI akış.
  Future<void> _bugunTeslim(BugunSiparis s) async {
    if (!_yazilabilir) {
      SipToast.goster(context, 'Aboneliğiniz sona erdiği için teslim yazılamıyor');
      return;
    }
    await TeslimAkisi(
      db: widget.db,
      siparisId: s.id,
      toplamKurus: s.tutarKurus,
      musteriId: s.musteriId,
    ).calistir(context, onBildir: (m) => SipToast.goster(context, m));
  }

  /// Bugün ekranındaki "Kuryeye ver" — siparişler listesiyle AYNI atama akışı.
  Future<void> _bugunKuryeyeVer(BugunSiparis s) async {
    final siparis = await (widget.db.select(widget.db.orders)..where((o) => o.id.equals(s.id)))
        .getSingleOrNull();
    if (siparis == null || !mounted) return;
    await siparisKuryesiniDegistir(
      context,
      db: widget.db,
      item: OrderListItem(order: siparis),
      writable: _yazilabilir,
    );
  }

  void _senkronPenceresi() {
    final o = _sonSenkron;
    final durum = o != null && !o.ok
        ? SenkronGorunumu.cevrimdisi
        : ((o?.beklemede ?? 0) > 0 ? SenkronGorunumu.bekliyor : SenkronGorunumu.gonderildi);
    senkronPenceresiAc(
      context,
      durum: durum,
      bekleyen: o?.beklemede ?? 0,
      sonEsitleme: _sonSenkronAt,
      bekleyenAkisi: widget.db.watchBekleyenSayisi(),
    );
  }

  /// FAB menüsü: "Müşteri Ekle" · "Sipariş Ekle" (kullanıcı kararı 2026-07-29) · "Gider Ekle"
  /// (saha, 2026-11-05).
  ///
  /// Eskiden FAB doğrudan sipariş formunu açıyordu ve müşteri ekleme yalnız Müşteriler
  /// ekranının "Yeni"sinde yaşıyordu. Gider de yalnız Gün Özeti'ndeydi; para çekmeceden çıkarken
  /// yazılmalı ve bayi o an hangi sekmedeyse oradan yazabilmeli.
  ///
  /// Kapı `_yazilabilir` üzerinden ÇAĞIRANDA (FAB pasif çizilir); burada ikinci bir kontrol
  /// yapılmaz — iki yerde ayrı koşul, ayrışabilen iki kural demektir.
  Future<void> _ekleMenusu() async {
    // KURYE YETKİLERİ (2026-08-04): bayi kapattıysa satır HİÇ ÇİZİLMEZ — gizlemek burada
    // doğrudur çünkü yetki kalıcı olarak kapalıdır; her dokunuşta aynı reddi okutmak gürültü
    // olurdu (BRIEF'in "tek kişilik bayide o adım hiç görünmesin" ilkesinin aynısı). İkisi de
    // kapalıysa menü hiç açılmaz, tek bir cümleyle sebep söylenir.
    final yetki = _yetki;
    if (!yetki.musteriDuzenleme && !yetki.siparisAcma && !yetki.sahaGideri) {
      SipToast.goster(context, 'Kayıt ekleme yetkiniz yok');
      return;
    }

    final secim = await yeniKayitMenusu(
      context,
      gider: yetki.sahaGideri,
      musteri: yetki.musteriDuzenleme,
      siparis: yetki.siparisAcma,
    );
    if (secim == null || !mounted) return;
    if (secim == 'siparis') return _yeniSiparis();
    if (secim == 'gider') return _giderEkle();
    await _musteriEkle();
  }

  /// Yeni müşteri penceresi; kayıttan sonra (ya da "Kartı aç" ile) kart açılır (prototip).
  Future<void> _musteriEkle() async {
    final sonuc = await musteriEkleSheet(context, db: widget.db);
    if (sonuc == null || !mounted) return;
    if (sonuc.yeni) SipToast.goster(context, 'Müşteri kaydedildi');
    await _musteriAc(sonuc.id);
  }

  /// Alt menüden gider. Para oturumdaki kişinin kasasından düşer; başkası adına gider yazmak
  /// isteyen Gün Özeti'nde kapsamı o kişiye çevirir (2026-08-25 kuralı).
  Future<void> _giderEkle() async {
    final ad = (_userName ?? '').trim();
    final sonuc = await GiderAkisi(
      db: widget.db,
      kapsamAdi: _kuryeMi && ad.isNotEmpty ? ad : null,
      harcayanId: _userId,
    ).calistir(context);
    if (sonuc == GiderAkisiSonucu.kaydedildi && mounted) {
      // Gün Özeti açıksa döküm bu dokunuşla tazelenir; o ekran kendi sayacını bilmez.
      _durumDegisti(() => _giderSayaci++);
    }
  }

  /// Sistem geri tuşu kabuğa ulaştı (üstte açık ekran yok). Sıra: çekmece kapanır, ana sekmeye
  /// dönülür, ana sekmede çıkış sorulur (saha, 2026-11-05). Soru olmadan art arda geri basan bayi
  /// uygulamadan düşüyordu; arayan tanıma için uygulama arkada kalır, çıkış yalnız bu ekranı kapatır.
  Future<void> _geriTusu() async {
    if (_cekmece) {
      _durumDegisti(() => _cekmece = false);
      return;
    }
    if (_sekme != SipSekme.ana) {
      _sekmeSec(SipSekme.ana);
      return;
    }
    final ok = await sipOnay(
      context,
      baslik: 'Uygulamadan çıkılsın mı?',
      onayEtiketi: 'Çık',
    );
    if (ok) await SystemNavigator.pop();
  }


  /// "Son aktivite" satırı: sekmeyi siparişe alır VE detayı açar (`s-uygulama.jsx:89`).
  /// Detay sheet'i sipariş katmanının yüzeyidir — buradan yalnız çağrılır.
  Future<void> _siparisAc(String siparisId) async {
    _durumDegisti(() => _sekme = SipSekme.siparis);
    await siparisDetaySheetAc(
      context,
      db: widget.db,
      orderId: siparisId,
      writable: _yazilabilir,
      canAssign: _yetki.atama,
    );
  }

}
