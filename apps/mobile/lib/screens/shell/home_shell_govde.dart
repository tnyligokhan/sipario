// KABUĞUN GÖVDESİ — aktif sekmenin ekranı + lütuf (grace) bandı.
//
// NEDEN AYRI DOSYA: `home_shell.dart` 1022 satıra çıkmıştı (500 satır kuralı). `_govde` bir
// KARAR TABLOSUDUR: hangi sekmede hangi ekran, hangi yetkiyle, hangi kapsamla kurulur. Kabuğun
// yaşam döngüsü kodunun arasında dururken okunması zordu; tek başına bakıldığında beş sekmenin
// sözleşmesi tek ekrana sığıyor.
//
// ⚠️ SALT-OKUNUR KİP EN ÜSTTE: abonelik kilitliyse gövde sekmeye BAKMADAN kilit ekranına düşer,
// ama çekmece ve navigasyon erişilebilir kalır (mevcut veri okunabilir olmalı).
//
// NEDEN `part` ve `setState` yerine `_durumDegisti`: gerekçe `home_shell_cagri.dart` başlığında.

part of 'home_shell.dart';

/// Kabuğun GÖVDE yüzeyi — aktif sekmenin ekranını kurar.
extension _GovdeYuzeyi on _HomeShellState {
  /// SEKMELER CANLI KALIR (2026-12-10, telefonda ölçüldü): eskiden sekme değişince eski ekran
  /// ağaçtan düşüyordu; geri dönüldüğünde bütün sorgular sıfırdan koşuyor, 10 bin müşterili
  /// bayide her dönüş saniyeler sürüyordu. Artık bir kez açılan sekme gizlenir (`Offstage`)
  /// ama ağaçta kalır: kaydırma konumu, arama metni ve hazır veri yerinde durur.
  ///
  /// Gizli sekme animasyon çalıştırmaz (`TickerMode`) ve turunu oynatmaz (`aktif`). Hiç
  /// açılmamış sekme KURULMAZ — açılışta dört ekranın sorgusunu birden koşturmak, kazanılan
  /// hızı ilk açılışta geri verirdi.
  Widget _govdeYigini(SipSekme sekme, RolYetkileri yetki) {
    if (_kilit) return _govde(sekme, yetki, gorunur: true);
    _acilanSekmeler.add(sekme);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final s in SipSekme.values)
          if (_acilanSekmeler.contains(s))
            Offstage(
              key: ValueKey(s),
              offstage: s != sekme,
              child: TickerMode(
                enabled: s == sekme,
                child: _govde(s, yetki, gorunur: s == sekme),
              ),
            ),
      ],
    );
  }

  Widget _govde(SipSekme sekme, RolYetkileri yetki, {required bool gorunur}) {
    if (_kilit) {
      return Column(
        children: [
          SipUst(baslik: 'Sipario', onMenu: () => _durumDegisti(() => _cekmece = true)),
          Expanded(child: SubscriptionLockedScreen(bitis: _validUntil)),
        ],
      );
    }
    // KURYE KABUĞU (dilim 9): Teslimatlar ve Kasam kuryenin kendi ekranlarıdır; Siparişler ve
    // Müşteriler aşağıdaki ortak gövdeden gelir (kurye menüsünden açılır).
    final kuryeGovdesi = _kuryeGovdesi(sekme, yetki, gorunur: gorunur);
    if (kuryeGovdesi != null) return kuryeGovdesi;
    // REHBER KATMAN B — her sekme kendi turunu taşır (`RehberSahne`). Sekme ilk açıldığında
    // `initState`ten geçer ve turu bir kez oynar; gizliyken (`gorunur: false`) oynatmaz.
    //
    // ⚠️ `aktif: !_kilit` DEĞİL, çünkü kilitli dal zaten yukarıda dönüyor — buraya gelen her
    // ekran kullanılabilir durumda. Kilitliyken tur anlatmak, kullanamayacağı bir şeyi tarif
    // etmek olurdu.
    //
    // ROL ASENKRON İNER (`sync_meta.user_role`): ilk karede `_userRole` null'dır ve o an
    // `_kuryeMi` false döner. Tur `rehberGecikmesi` kadar beklediği için pratikte rol yerine
    // oturmuş oluyor; oturmazsa gösterilen anlatı yöneticininkidir (bkz. `_kuryeMi` gerekçesi).
    return switch (sekme) {
      SipSekme.ana => RehberSahne(
        yuzey: RehberYuzey.ana,
        kuryeMi: _kuryeMi,
        aktif: gorunur,
        child: AnaEkran(
          db: widget.db,
          sahipAdi: _sahipAdi,
          onMenu: () => _durumDegisti(() => _cekmece = true),
          onSekme: _sekmeSec,
          // Ana ekranın birincil eylemi (2026-08-22): ÇAĞRI GEÇMİŞİ. Kapı `_cagriGecmisiAc`
          // içindedir (`yetkiler().cagriGunlugu`) — çekmecedeki satırla AYNI kapı, aynı
          // reddi aynı cümleyle söyler.
          onCagrilar: _cagriGecmisiAc,
          onArama: _aramaAc,
          onSiparisAc: _siparisAc,
          onBorclular: _borclularAc,
          onBildirimler: _bildirimleriAc,
          // "İlk adımlar" kartı — kapılar `_gorevAc` içinde, kartta değil.
          onGorev: _gorevAc,
          kuryeMi: _kuryeMi,
          kullaniciId: _userId,
          borclulariGoster: yetki.toplamBorclulariGorme,
          // Sipariş listesiyle AYNI kapsam: kurye kilitliyse bento de yalnız ona atananları sayar.
          acikSiparisKullanicisi: yetki.tumSiparisleriGorme ? null : _userId,
          sonSenkron: _sonSenkron,
          sonSenkronAt: _sonSenkronAt,
          onMusteriyleSiparis: _musteriyleSiparis,
          onYeniSiparis: _yeniSiparis,
          onYeniMusteriyleSiparis: _yeniMusteriyleSiparis,
          onTeslim: _bugunTeslim,
          onKuryeyeVer: _bugunKuryeyeVer,
          onKuryeler: () => _cekmeceGirisi(CekmeceGiris.kuryeler),
          onSenkron: _senkronPenceresi,
          basHarf: SipAvatar.basHarfler(_userName ?? _isletmeAdi),
          kasaGoster: yetki.gunSonu,
          atamaVar: yetki.atama,
        ),
      ),
      // onMenu HER sekmeye geçilir (s-uygulama.jsx: dört ana ekranın dördü de
      // `onMenu={() => setCekmece(true)}` alır). Geçilmezse `SipUst` hamburger yerine ya hiçbir şey
      // ya da geri oku çizer ve çekmece — Ürünler/Kuryeler/Muaf/Ayarlar/çıkış oradadır — yalnız Ana
      // sekmesinden açılabilir hâle gelir.
      SipSekme.musteri => RehberSahne(
        yuzey: RehberYuzey.musteriler,
        kuryeMi: _kuryeMi,
        aktif: gorunur,
        child: CustomerListScreen(
          db: widget.db,
          writable: _yazilabilir,
          yetki: yetki,
          // Kurye kapsamının kaynağı (2026-08-22): `tumMusterileriGorme` kapalıysa liste bu
          // kullanıcıya kilitlenir. Sipariş listesindeki `userId` deseninin birebir ikizi —
          // rol yorumu TEK yerde (kabukta) kalsın.
          userId: _userId,
          onMenu: _menuyuAc,
          basHarf: SipAvatar.basHarfler(_userName ?? _isletmeAdi),
        ),
      ),
      SipSekme.siparis => RehberSahne(
        yuzey: RehberYuzey.siparisler,
        kuryeMi: _kuryeMi,
        aktif: gorunur,
        child: OrderListScreen(
          db: widget.db,
          writable: _yazilabilir,
          userId: _userId,
          // Kurye kısıtlamalarının kaynağı (2026-08-09): `tumSiparisleriGorme` kapalıysa liste
          // oturum kullanıcısına kilitlenir, `gecmisTeslimatlariGorme` kapalıysa gün şeridi
          // çizilmez. İkisi de burada verilir ki rol yorumu TEK yerde kalsın.
          yetki: yetki,
          canAssign: yetki.atama,
          onMenu: _menuyuAc,
          basHarf: SipAvatar.basHarfler(_userName ?? _isletmeAdi),
        ),
      ),
      SipSekme.gunSonu => RehberSahne(
        yuzey: RehberYuzey.gunSonu,
        kuryeMi: _kuryeMi,
        aktif: gorunur,
        // `rol` ZORUNLU GİBİ davranılmalı: verilmezse ekran "yetki bilinmiyor" sayar ve HİÇ
        // kapatma sunmaz (`yetkiler(rol: null).gunSonu == false` — K2 sözleşmesi, permissive
        // değil). `kullaniciId` iki iş yapar: kurye ekranı KENDİ kapsamında açar, ve kapatma
        // yetkisinin sahibi odur. Çekmecenin kuryedeki "Kasa Devri" satırı buraya geliyor.
        child: DayEndScreen(
          db: widget.db,
          onMenu: () => _durumDegisti(() => _cekmece = true),
          rol: _userRole,
          kullaniciId: _userId,
          // Kurye izinleri de geçer (2026-08-09): ekran `gunuKapatma` ve `gecmisHesapArsivi`
          // kapılarını buradan türetiyor. Geçilmezse varsayılan izinlerle karar verir ve
          // bayinin kendi ayarı yok sayılırdı.
          kuryeIzin: _kuryeIzin,
          disGiderSayaci: _giderSayaci,
          // Oturum YALNIZ yönetici parolası doğrulaması için geçer (kapanışı geri alma).
          session: widget.session,
          // "Kapatmadan önce" listesindeki "Açık siparişleri gör" Siparişler sekmesine geçer.
          onSiparisler: () => _sekmeSec(SipSekme.siparis),
          // "Dökümler"deki "Açık veresiye" Borçlular ekranını açar.
          onBorclular: _borclularAc,
          basHarf: SipAvatar.basHarfler(_userName ?? _isletmeAdi),
        ),
      ),
    };
  }
}

/// Abonelik süresi dolmuş ama lütuf penceresi sürüyor — NÖTR bilgi şeridi
/// (mağaza kuralı: fiyat/abone-ol/link YOK).
class _GraceBandi extends StatelessWidget {
  const _GraceBandi();

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      width: double.infinity,
      color: t.warnSoft,
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.x2, vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SipIcon(SipIcons.info, boyut: 15, kalinlik: 2.2, renk: t.warn),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              'Abonelik süreniz doldu görünüyor; bağlantı kurulunca netleşecek',
              style: SipText.metin(11.5, w: 600).copyWith(color: t.warn),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
