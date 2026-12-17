// KABUĞUN ÇAĞRI YÜZEYİ — çağrı geçmişi · çağrı kartı · kart eylemleri · bildirim yolları.
//
// NEDEN AYRI DOSYA: `home_shell.dart` 1022 satıra çıkmıştı (500 satır kuralı). Sınır burada
// kendiliğinden duruyordu: bu yüzeyin tamamı TEK bir soruyu cevaplar — "telefon çaldı ya da
// bir bildirime dokunuldu, kabuk nereye gidecek?". Kararı kabuk verir çünkü ne çağrı katmanı
// müşteri ekranını tanır, ne bildirim katmanı sekmeleri.
//
// NEDEN `part` (ayrı kütüphane değil): eylemlerin hepsi kabuğun ÖZEL durumunu okur/yazar
// (`_sekme`, `_yazilabilir`, `_yetki`). Ayrı kütüphane yapmak bu alanları herkese açmayı ya da
// on parametreli fonksiyonlar yazmayı gerektirirdi; `part` mahremiyeti korur (aynı desen:
// `sync_engine.dart` → `sync_cekme.dart`).
//
// ⚠️ `setState` DOĞRUDAN ÇAĞRILMAZ: `@protected`tır ve extension sınıfın kendisi değildir
// (`invalid_use_of_protected_member`). Kabuk tek kapıyı açar: `_durumDegisti`.

part of 'home_shell.dart';

/// Kabuğun ÇAĞRI ve BİLDİRİM yüzeyi.
extension _CagriYuzeyi on _HomeShellState {
  /// Dükkânın çağrı geçmişi. GİRİŞİ ÇEKMECEDEDİR (2026-08-13) — eskiden Ayarlar → Arayan
  /// Tanıma bölümünün içindeydi ve orası yanlış yerdi: bu bir İŞ KAYDIDIR, bir tercih değil.
  /// Ayarların içinde üç dokunuş derinlikteydi; şimdi hangi sekmede olunursa olunsun iki.
  ///
  /// Kapı `cagriGunlugu`dur ve çekmece satırı da aynı ölçütle çizilir; burası ikinci kapı.
  void _cagriGecmisiAc() {
    if (!_yetki.cagriGunlugu) {
      SipToast.goster(context, 'Çağrı geçmişi size kapalı');
      return;
    }
    _git(
      CagriGunluguSayfasi(
        db: widget.db,
        onGeri: () => Navigator.of(context).maybePop(),
        onAc: _aramayiAc,
        onGeriAra: _geriAra,
        // ÇİFT KAPI: yetkisi olmayana düğme hiç çizilmez, eylem de yetkiyi yeniden sorar.
        onKaydet: _yazilabilir && _yetki.musteriDuzenleme ? _numarayiKaydet : null,
        onSiparis: _yazilabilir && _yetki.siparisAcma ? _cagridanSiparis : null,
      ),
      rehber: RehberYuzey.cagriGunlugu,
    );
  }

  /// "Geri ara": telefon uygulamasını numarayla açar. Giden arama kendiliğinden günlüğe düşer
  /// ve satır "geri arandı" olur; burada ayrıca bir kayıt yazılmaz.
  Future<void> _geriAra(AramaKaydi arama) async {
    final hata = await musteriyiAra(arama.numara);
    if (hata != null && mounted) SipToast.goster(context, hata);
  }

  /// "Kaydet": kayıtsız numaradan yeni müşteri, sonra müşterinin sayfası.
  Future<void> _numarayiKaydet(AramaKaydi arama) async {
    if (!_yazilabilir || !_yetki.musteriDuzenleme) {
      SipToast.goster(context, 'Müşteri ekleme yetkiniz yok');
      return;
    }
    final sonuc = await musteriEkleSheet(context, db: widget.db, onTel: arama.numara);
    if (sonuc == null || !mounted) return;
    await _musteriAc(sonuc.id);
  }

  /// "+": kayıtlı müşteri için sipariş formu, müşteri seçili açılır.
  Future<void> _cagridanSiparis(AramaKaydi arama) async {
    if (!_yazilabilir || !_yetki.siparisAcma) {
      SipToast.goster(context, 'Sipariş açma yetkiniz yok');
      return;
    }
    await _git(OrderFormScreen(
      db: widget.db,
      writable: _yazilabilir,
      initialCustomerId: arama.musteriId,
    ));
  }

  /// Bir arama satırına dokunulduğunda (s-uygulama.jsx:90 kuralı): kayıtlıysa müşteri defteri,
  /// kayıtsızsa çağrı kartı.
  ///
  /// AYARLAR EKRANINDAN BURAYA TAŞINDI ve taşınırken bir açık kapandı: oradaki kopya müşteri
  /// kartını `yetki` GEÇMEDEN açıyordu, yani `cagriGunlugu` açılmış bir kurye o yoldan yönetici
  /// eylemlerine ulaşıyordu. Kabuk yetkiyi zaten taşıyor; ekranın kabukta yaşaması bu sınıf
  /// hatayı yapısal olarak zorlaştırıyor.
  ///
  /// Kayıt durumu DOKUNMA ANINDA yeniden çözülür: geçmiş satırı çağrı ANINDAKİ eşleşmeyi taşır
  /// ve arayan o çağrıdan sonra müşteri olarak kaydedilmiş olabilir.
  Future<void> _aramayiAc(AramaKaydi arama) async {
    final kisi = await cagriKisiCoz(widget.db, arama.numara);
    if (!mounted) return;

    final musteriId = arama.musteriId ?? kisi.musteriId;
    // Satırın numarası kartta da geçerli kalır: müşterinin ikinci numarasından gelen çağrıda
    // başlık ve WhatsApp birincil numaraya dönmemeli (saha, 2026-11-05).
    if (musteriId != null) return _musteriAc(musteriId, arayanNumara: arama.numara);

    // Yön GEÇMİŞ SATIRINDAN gelir: kart yönü kendi başına bilemez, verilmezse "GELEN ÇAĞRI"
    // varsayar ve bayi kendi yaptığı aramanın kartında gelen çağrı görürdü.
    final ayrinti = await _cagriAyrintisi(kisi);
    if (!mounted) return;
    final eylem = await cagriKartiGoster(context,
        kisi: kisi, yon: arama.tip, ayrinti: ayrinti, muafEklenebilir: _muafEklenebilir);
    if ((eylem == CagriEylemi.muaf || eylem == CagriEylemi.yeniSiparis) && mounted) {
      return _cagriEylemiUygula(eylem!, kisi);
    }
    if (eylem != CagriEylemi.kaydet || !mounted) return;

    if (!_yazilabilir) {
      SipToast.goster(context, 'Aboneliğiniz sona erdiği için müşteri eklenemiyor');
      return;
    }
    final sonuc = await musteriEkleSheet(context, db: widget.db, onTel: arama.numara);
    if (sonuc == null || !mounted) return;
    await _musteriAc(sonuc.id);
  }

  /// Çağrı kartını HAM numaradan açar. Kartın modelini `cagriKisiCoz` kurar (defterden çözer);
  /// kabuk numarayı kendisi yorumlamaz. Çözücü null/hata döndürmez — kayıtsızda kart
  /// "Müşteri Olarak Kaydet" varyantına düşer.
  ///
  /// ESKİDEN doğrudan `CagriKisi.kayitsiz(no)` geçiliyordu: kart HER ZAMAN "Kayıtsız" çıkıyor,
  /// bakiye şeridi / müşteri kodu / adres / "Defteri Aç" dalları hiç çizilemiyordu.
  Future<void> _cagriKartiAc(String numara) async {
    final kisi = await cagriKisiCoz(widget.db, numara);
    final ayrinti = await _cagriAyrintisi(kisi);
    if (!mounted) return;
    final eylem = await cagriKartiGoster(context,
        kisi: kisi, ayrinti: ayrinti, muafEklenebilir: _muafEklenebilir);
    if (eylem == null || !mounted) return;
    await _cagriEylemiUygula(eylem, kisi, ayrinti: ayrinti);
  }

  /// Kartın zengin bölümleri (dilim 10). Yetki çözücüye geçer: kişinin göremeyeceği veri
  /// hiç okunmaz. Okuma patlarsa kart eskisi gibi, bölümsüz açılır.
  Future<CagriAyrinti> _cagriAyrintisi(CagriKisi kisi) async {
    try {
      return await cagriAyrintiCoz(
        widget.db,
        numara: kisi.numara,
        musteriId: kisi.musteriId,
        benimId: _userId,
        siparisAcabilir: _yazilabilir && _yetki.siparisAcma,
      );
    } on Object catch (e) {
      debugPrint('Çağrı ayrıntısı okunamadı: ${e.runtimeType}');
      return CagriAyrinti.bos;
    }
  }

  /// "Kişisel numara, bir daha gösterme" yalnız patrona (muaf listesi yönetici işidir).
  bool get _muafEklenebilir => _yazilabilir && _yetki.muafTelefonYonetimi;

  /// Kart KAPANDIKTAN sonra çalışan gezinme. Tasarım `s-uygulama.jsx:111-113`: her eylem
  /// önce `setCagri(null)` ile kartı kapatır, sonra hedefe gider — kart kendini pop ederek
  /// kapandığı için burada kapatacak bir şey kalmaz, yalnız hedefe gidilir.
  ///
  /// ESKİDEN dönen eylem ATILIYORDU (`await cagriKartiGoster(...)`, sonuç kullanılmadan):
  /// "Sipariş Oluştur", "Defteri Aç" ve "Müşteri Olarak Kaydet" yalnız kartı kapatıyor,
  /// hiçbiri bir yere gitmiyordu. Cihazda görüldü, 2026-07-26.
  Future<void> _cagriEylemiUygula(
    CagriEylemi eylem,
    CagriKisi kisi, {
    CagriAyrinti ayrinti = CagriAyrinti.bos,
  }) async {
    switch (eylem) {
      case CagriEylemi.kapat:
        return;

      // "Aynısını tekrarla": taslak formda açılır (DECISIONS 2026-12-10), kapı aynı.
      case CagriEylemi.tekrar:
        final siparisId = ayrinti.tekrarSiparisId;
        if (!_yazilabilir || !_yetki.siparisAcma || siparisId == null) {
          return _cagriEylemiUygula(CagriEylemi.siparis, kisi);
        }
        final taslak = await cagriTekrarTaslagi(widget.db, siparisId);
        if (!mounted) return;
        _durumDegisti(() => _sekme = SipSekme.siparis);
        await _git(OrderFormScreen(
          db: widget.db,
          writable: _yazilabilir,
          initialCustomerId: kisi.musteriId,
          baslangicSatirlari: taslak,
        ));

      // Açık siparişin penceresi ("Siparişini soruyor"). Sipariş kart açıldığından beri
      // kapanmış olabilir: pencere yine açılır, siparişin son hâlini gösterir.
      case CagriEylemi.siparisGor:
        final siparisId = ayrinti.acikSiparis?.id;
        if (siparisId == null) return _cagriEylemiUygula(CagriEylemi.defter, kisi);
        _durumDegisti(() => _sekme = SipSekme.siparis);
        await siparisDetaySheetAc(
          context,
          db: widget.db,
          orderId: siparisId,
          writable: _yazilabilir,
          canAssign: _yetki.atama,
        );

      case CagriEylemi.kuryeAra:
        final tel = ayrinti.acikSiparis?.kuryeTelefonu;
        if (tel == null) return;
        final hata = await musteriyiAra(tel);
        if (hata != null && mounted) SipToast.goster(context, hata);

      case CagriEylemi.muaf:
        if (!_muafEklenebilir) return;
        await cagriNumarasiniMuafYap(widget.db, kisi.numara);
        if (mounted) SipToast.goster(context, 'Numara muaf, bir daha kart çıkmaz');

      // Kayıtsız numara "Sipariş aç ve kaydet": form numarayı yeni müşteri olarak taşır,
      // müşteri siparişle birlikte kaydedilir (prototip `openComposer({ newCust })`).
      case CagriEylemi.yeniSiparis:
        if (kisi.kayitli) return _cagriEylemiUygula(CagriEylemi.siparis, kisi);
        if (!_yazilabilir || !_yetki.siparisAcma) {
          return _cagriEylemiUygula(CagriEylemi.siparis, kisi);
        }
        _durumDegisti(() => _sekme = SipSekme.siparis);
        await _git(OrderFormScreen(
          db: widget.db,
          writable: _yazilabilir,
          yeniMusteriTelefonu: kisi.numara,
        ));

      case CagriEylemi.siparis:
        if (!_yazilabilir) {
          SipToast.goster(context, 'Aboneliğiniz sona erdiği için sipariş oluşturulamıyor');
          return;
        }
        // Çağrı kartı native taraftan da gelebilir ve yetkiyi bilmez; kapı BURADA (2026-08-04).
        if (!_yetki.siparisAcma) {
          SipToast.goster(context, 'Sipariş açma yetkiniz yok');
          return;
        }
        _durumDegisti(() => _sekme = SipSekme.siparis);
        // Kayıtsız numarada `initialCustomerId` null kalır: form müşteri SEÇİMİ adımıyla
        // açılır. Düğme kayıtsız kartta zaten çizilmez ama native köprüsünden bayat bir
        // istek gelebilir (kart çizildikten sonra müşteri silinmiş olabilir).
        await _git(OrderFormScreen(
          db: widget.db,
          writable: _yazilabilir,
          initialCustomerId: kisi.musteriId,
        ));

      case CagriEylemi.defter:
        final musteriId = kisi.musteriId;
        // Numara artık deftere bağlı değilse defter açılamaz — sessiz kalmak yerine kartı
        // gösteriyoruz, bayi oradan "Müşteri Olarak Kaydet"e geçebilir.
        if (musteriId == null) return _cagriKartiAc(kisi.numara);
        _durumDegisti(() => _sekme = SipSekme.musteri);
        await _git(CustomerDetailScreen(
          db: widget.db,
          customerId: musteriId,
          writable: _yazilabilir,
          yetki: _yetki,
          arayanNumara: kisi.numara,
        ));

      case CagriEylemi.kaydet:
        if (!_yazilabilir) {
          SipToast.goster(context, 'Aboneliğiniz sona erdiği için müşteri eklenemiyor');
          return;
        }
        final sonuc =
            await musteriEkleSheet(context, db: widget.db, onTel: kisi.numara);
        if (sonuc == null || !mounted) return;
        // Tasarım `s-uygulama.jsx:116`: kayıttan sonra müşteri sekmesine geçilir ve YENİ
        // müşterinin defteri açılır (ya da "Kartı aç" ile numaranın kayıtlı olduğu müşterinin).
        final yeniId = sonuc.id;
        _durumDegisti(() => _sekme = SipSekme.musteri);
        await _git(CustomerDetailScreen(
          db: widget.db,
          customerId: yeniId,
          writable: _yazilabilir,
          yetki: _yetki,
        ));
    }
  }

  /// Native kartın (telefon çalarken çizilen Kotlin kartı) bekleyen eylemini alır ve
  /// Flutter kartıyla AYNI gezinmeyi uygular — iki kartın davranışı tek yerde tanımlı.
  Future<void> _nativeCagriEylemi() async {
    final istek = await bekleyenCagriEylemi();
    if (istek == null || !mounted) return;
    // Numara kart çizildiği andan beri değişmiş olabilir (o çağrıdan sonra kaydedilmiş
    // ya da silinmiş): karar ANLIK defterden verilir, native'in gördüğüne güvenilmez.
    final kisi = await cagriKisiCoz(widget.db, istek.numara);
    if (!mounted) return;
    // "Aynısını tekrarla" hangi siparişin kopyalanacağını, "Siparişi gör" hangi siparişin
    // açılacağını bilmek ister; yerli kart ikisini de köprüden geçirmez, ayrıntı burada aynı
    // kuralla (son teslim edilen / açık sipariş) yeniden okunur.
    final ayrinti = istek.eylem == CagriEylemi.tekrar || istek.eylem == CagriEylemi.siparisGor
        ? await _cagriAyrintisi(kisi)
        : CagriAyrinti.bos;
    if (!mounted) return;
    await _cagriEylemiUygula(istek.eylem, kisi, ayrinti: ayrinti);
  }

  /// "Son Arama" bento kutusuna dokunma (`s-uygulama.jsx:90` `onAramaAc`): numara KAYITLIYSA
  /// müşteri sekmesine geçilip detayı açılır, KAYITSIZSA çağrı kartı gösterilir. Kararı çağrı
  /// günlüğü değil kabuk verir — o katman ne müşteri ekranını ne çağrı kartını tanır.
  Future<void> _aramaAc(AramaKaydi arama) async {
    final musteriId = arama.musteriId;
    if (musteriId == null) {
      // Çağrı günlüğünde eşleşme yoktu ama numara O ARADAN SONRA kaydedilmiş olabilir —
      // çözücü defteri yeniden okur, o hâlde kart dolu varyanta düşer.
      await _cagriKartiAc(arama.numara);
      return;
    }
    _durumDegisti(() => _sekme = SipSekme.musteri);
    await _git(CustomerDetailScreen(
      db: widget.db,
      customerId: musteriId,
      writable: _yazilabilir,
      yetki: _yetki,
    ));
  }

  /// Bildirime dokunulduğunda gidilecek yer (Faz 1 sözlüğü: `gunsonu` · `musteri/<id>`).
  ///
  /// NEDEN BURADA: `yol` bildirim yükünde zaten taşınıyordu ama tüketen uç yoktu — bayi
  /// bildirime dokunuyor, uygulama ana ekranda açılıyor ve "ne vardı?" diye arıyordu.
  /// Taşınan bilgi kullanılmıyorsa taşınmıyor demektir.
  ///
  /// TANINMAYAN YOLDA SESSİZCE ANA EKRAN: sözlük ileride büyüyecek (bkz. çok-müşterili liste
  /// rotası, Faz 2) ve eski sürüm yeni bir yolu görebilir. Bilinmeyen yol bir hata değil,
  /// yalnız bilinmeyen bir hedeftir — patlamak yerine kullanıcıyı bulunduğu yerde bırakır.
  Future<void> _bildirimYoluAc(String yol) async {
    // Sözlüğün ÇÖZÜMÜ sözleşmede (`bildirimYoluCoz`): taslağı üreten kural ile onu tüketen
    // kabuk aynı tanıma bakmalı, iki ayrı ayrıştırma olmamalı.
    final hedef = bildirimYoluCoz(yol);
    if (hedef == null) return;
    if (hedef.tur == 'gunsonu') {
      _durumDegisti(() => _sekme = SipSekme.gunSonu);
      return;
    }
    // Push bildirimleri (sipariş atandı · iptal edildi · teslim edildi) buraya düşer.
    // Kimliksizdir; gerekçe `bildirimYoluCoz` içinde (sipariş detay ekranı yok, olmayan
    // hedefe kimlik taşınmaz).
    // Kuryede Teslimatlar sekmesi (dilim 9): atanan sipariş orada "Sıradaki" ya da "Sonra"dadır.
    if (hedef.tur == 'siparisler') {
      _durumDegisti(() => _sekme = _kuryeMi ? SipSekme.ana : SipSekme.siparis);
      return;
    }
    // TEK SİPARİŞ (2026-08-22) — iptal onayı bildiriminin hedefi. Bildirimin İÇİNDEKİ
    // "Onayla"/"Reddet" düğmesine basıldıysa karar önce UYGULANIR, sonra detay açılır:
    // patron sonucu görmeden bırakılmaz.
    if (hedef.tur == 'siparis' && hedef.id != null) {
      await _iptalKarariUygula(hedef.id!, hedef.eylem);
      if (!mounted) return;
      _durumDegisti(() => _sekme = SipSekme.siparis);
      await siparisDetaySheetAc(
        context,
        db: widget.db,
        orderId: hedef.id!,
        writable: _yazilabilir,
        canAssign: _yetki.atama,
      );
      return;
    }
    // "Yeni cihaz girişi" güvenlik bildiriminin hedefi. Uyarıyı görüp ne yapacağını
    // ARAMAK zorunda kalmasın: bağlı telefonların listesi tek dokunuş ötede olmalı.
    // Gider onayı bildirimi (2026-12-17): yönetici kararı Giderler sayfasında verir, kurye
    // sonucu kendi kasasında görür.
    if (hedef.tur == 'giderler') {
      if (_kuryeMi) {
        _durumDegisti(() => _sekme = SipSekme.gunSonu);
      } else {
        _giderleriAc();
      }
      return;
    }
    if (hedef.tur == 'cihazlar') {
      await _git(CihazlarEkrani(db: widget.db));
      return;
    }
    // SON DAL ARTIK AÇIKÇA `musteri` SORAR (2026-08-22). Eskiden "geriye kalan her şey
    // müşteridir" varsayıyor ve `hedef.id!` yazıyordu; sözlüğe kimliksiz bir tür eklendiği
    // gün o satır null kontrolüyle ÇÖKERDİ. Tanınmayan hedef bir hata değil, yalnız bilinmeyen
    // bir hedeftir — kullanıcı bulunduğu yerde kalır (bu dosyanın baştan beri yazdığı kural).
    final musteriId = hedef.tur == 'musteri' ? hedef.id : null;
    if (musteriId == null) return;

    _durumDegisti(() => _sekme = SipSekme.musteri);
    await _git(CustomerDetailScreen(
      db: widget.db,
      customerId: musteriId,
      writable: _yazilabilir,
      yetki: _yetki,
    ));
  }

  /// BİLDİRİMİN İÇİNDEKİ "Onayla"/"Reddet" düğmesinin kararını uygular (2026-08-22).
  ///
  /// [eylem] yoksa (gövdeye dokunulduysa) hiçbir şey yapılmaz — yalnız detay açılır.
  ///
  /// ══ ÜÇ KAPI, ÜÇÜ DE GEREKLİ ═══════════════════════════════════════════════════════════
  /// 1. YETKİ — bildirim yanlış kişiye düşmüş olabilir (hesap paylaşımı, cihaz devri) ve
  ///    bildirim yükü bir yetki belgesi DEĞİLDİR. Kapı burada, istemcide, YİNE de vardır;
  ///    asıl kapı sunucudadır ama kullanıcıya sebebini burada söyleyebiliriz.
  /// 2. ABONELİK — kilitliyken yazma yok (kırmızı çizgi #5'in yazma yüzü).
  /// 3. TALEP HÂLÂ AÇIK MI — bildirim cepte beklerken patron başka bir telefondan karar
  ///    vermiş olabilir. Kontrolsüz uygulanan bir "Onayla", zaten reddedilmiş bir talebi
  ///    iptale çevirirdi ve bu geri alınamaz.
  Future<void> _iptalKarariUygula(String siparisId, String? eylem) async {
    if (eylem == null) return;
    if (eylem != BildirimEylemi.iptalOnay && eylem != BildirimEylemi.iptalRet) return;

    if (!_yetki.siparisIptal) {
      SipToast.goster(context, 'İptal kararı verme yetkiniz yok');
      return;
    }
    if (!_yazilabilir) {
      SipToast.goster(context, 'Aboneliğiniz sona erdiği için karar verilemiyor');
      return;
    }

    final talep = await watchIptalTalebi(widget.db, siparisId).first;
    if (!mounted) return;
    if (talep == null) {
      SipToast.goster(context, 'Bu talep zaten sonuçlanmış');
      return;
    }

    final depo = OrderRepository(widget.db);
    if (eylem == BildirimEylemi.iptalOnay) {
      await depo.cancel(siparisId);
      if (!mounted) return;
      SipToast.goster(context, 'İptal onaylandı');
    } else {
      await depo.iptalTalebiniReddet(siparisId);
      if (!mounted) return;
      SipToast.goster(context, 'İptal talebi reddedildi');
    }
  }

  /// UYGULAMA İÇİ BİLDİRİM KUTUSU (2026-08-21) — ana ekrandaki zil.
  ///
  /// Ekran, dokunulan satırın YOLUNU döndürür ve gezinmeyi kabuk yapar: sistem bildirimine
  /// dokunmakla listedeki satıra dokunmak AYNI yere gitmeli ([_bildirimYoluAc]). İki ayrı
  /// yönlendirme yazsaydık biri bir gün ötekinden farklı bir ekran açardı.
  Future<void> _bildirimleriAc() async {
    _durumDegisti(() => _cekmece = false);
    final yol = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => BildirimlerEkrani(db: widget.db)),
    );
    if (yol == null || yol.isEmpty || !mounted) return;
    // "Bildirim ayarları" (dilim 10): ayarlar sayfası çekmece girişiyle aynı yoldan açılır.
    if (yol == BildirimlerEkrani.ayarlarYolu) {
      _cekmeceGirisi(CekmeceGiris.ayarlar);
      return;
    }
    await _bildirimYoluAc(yol);
  }

  /// [YerelBildirimServisi.dokunulanYol] dinleyicisi. Değer tüketildikten sonra SIFIRLANIR:
  /// aksi hâlde aynı yol, sonraki her dinleyici kurulumunda yeniden açılırdı.
  void _bildirimDokunusu() {
    final yol = YerelBildirimServisi.dokunulanYol.value;
    if (yol == null || yol.isEmpty || !mounted) return;
    YerelBildirimServisi.dokunulanYol.value = null;
    unawaited(_bildirimYoluAc(yol));
  }
}
