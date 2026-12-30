// KABUĞUN KURYE YÜZEYİ — prototip `CourierShell` (dilim 9, 2026-12-16).
//
// Kurye ayrı bir kabuk alır (ENVANTER D.5): iki sekme (Teslimatlar, Kasam), alttan açılan menü
// ve yalnız sipariş açabilen kuryede artı düğmesi. 2026-07-26'daki "kurye aynı kabuk" kararı
// böylece değişti; çekmece kuryede açılmaz.
//
// SEKME ANAHTARLARI AYNI KALIR: Teslimatlar `SipSekme.ana`, Kasam `SipSekme.gunSonu`. Böylece
// geri tuşu, bildirim yönlendirmesi ve rehber hedefleri (`nav.ana`, `nav.gunSonu`) değişmeden
// çalışır. Menüden açılan Siparişler ve Müşteriler sayfaları kabuğun içindeki sekmelerdir; alt
// menüde karşılıkları olmadığı için o sırada hiçbir sekme seçili görünmez, geri tuşu
// Teslimatlar'a döner.
//
// NEDEN `part` ve `setState` yerine `_durumDegisti`: gerekçe `home_shell_cagri.dart` başlığında.

part of 'home_shell.dart';

/// Kabuğun KURYE yüzeyi.
extension _KuryeYuzeyi on _HomeShellState {
  /// Alt gezinme: kuryede iki sekme, diğer rollerde dört.
  Widget _altNav(SipSekme sekme, RolYetkileri yetki) {
    final kurye = _kuryeMi;
    return KlavyeyleGizlenir(
      child: SipAltNav(
      aktif: sekme,
      onSec: _sekmeSec,
      kurye: kurye,
      // Kuryede artı düğmesi yalnız sipariş açabilene çizilir (prototip `can('siparis')`).
      fabGorunur: !kurye || yetki.siparisAcma,
      // Kilit kipinde FAB çizilir ama pasif (tasarım kilit dalında da AltNav'ı tam
      // çizer); silinseydi hap navigasyon yeniden yerleşip atlıyordu.
      onEkle: _yazilabilir ? _ekleMenusu : null,
      acikSiparis: kurye ? _cekmeceOzeti.kuryeAcik : _cekmeceOzeti.acikSiparis,
      ),
    );
  }

  /// Kurye sekmelerinin gövdesi; Siparişler ve Müşteriler için null döner (onlar ortak gövdede).
  Widget? _kuryeGovdesi(SipSekme sekme, RolYetkileri yetki, {required bool gorunur}) {
    if (!_kuryeMi) return null;
    final basHarf = SipAvatar.basHarfler(_userName ?? _isletmeAdi);
    return switch (sekme) {
      SipSekme.ana => RehberSahne(
          yuzey: RehberYuzey.ana,
          kuryeMi: true,
          aktif: gorunur,
          child: KuryeAnaEkrani(
            db: widget.db,
            kuryeId: _userId,
            ad: _sahipAdi,
            basHarf: basHarf,
            writable: _yazilabilir,
            onMenu: _menuyuAc,
            onHarita: () => _girisAc(CekmeceGiris.harita),
            onKasam: () => _sekmeSec(SipSekme.gunSonu),
            senkron: _senkronGorunumu,
            onSenkron: _senkronPenceresi,
          ),
        ),
      SipSekme.gunSonu => KuryeKasasiEkrani(
          db: widget.db,
          kuryeId: _userId,
          basHarf: basHarf,
          onMenu: _menuyuAc,
          onGiderEkle: _yazilabilir && yetki.sahaGideri ? _giderEkle : null,
        ),
      SipSekme.siparis || SipSekme.musteri => null,
    };
  }

  /// Bulut düğmesinin durumu (Bugün ekranıyla aynı kural).
  SenkronGorunumu get _senkronGorunumu {
    final o = _sonSenkron;
    if (o != null && !o.ok) return SenkronGorunumu.cevrimdisi;
    if ((o?.beklemede ?? 0) > 0) return SenkronGorunumu.bekliyor;
    return SenkronGorunumu.gonderildi;
  }

  /// Sayfa başlıklarındaki menü düğmesi: kuryede alttan pencere, diğer rollerde çekmece.
  void _menuyuAc() {
    if (!_kuryeMi) {
      _cekmeceyiAc();
      return;
    }
    final yetki = _yetki;
    final o = _cekmeceOzeti;
    unawaited(kuryeMenusuAc(
      context,
      ad: (_userName ?? '').trim().isEmpty ? 'Kurye' : _userName!.trim(),
      isletme: _isletmeAdi,
      surum: yenilikDeposu.surum,
      yenilikVar: yenilikDeposu.yeniVar,
      onYenilikler: () => _girisAc(CekmeceGiris.yenilikler),
      satirlar: [
        KuryeMenuSatiri(
          ikon: 'ClipboardList',
          etiket: 'Siparişler',
          onTap: () => _sekmeSec(SipSekme.siparis),
        ),
        KuryeMenuSatiri(
          ikon: 'Users',
          etiket: 'Müşteriler',
          onTap: () => _sekmeSec(SipSekme.musteri),
        ),
        if (yetki.cagriGunlugu)
          KuryeMenuSatiri(
            ikon: 'PhoneLog',
            etiket: 'Çağrı geçmişi',
            rozet: o.geriAranacak,
            onTap: () => _girisAc(CekmeceGiris.cagriGunlugu),
          ),
        KuryeMenuSatiri(
          ikon: 'Bell',
          etiket: 'Bildirimler',
          rozet: o.okunmamis,
          onTap: () => _girisAc(CekmeceGiris.bildirimler),
        ),
        KuryeMenuSatiri(
          ikon: 'Settings',
          etiket: 'Ayarlar',
          onTap: () => _girisAc(CekmeceGiris.ayarlar),
        ),
        KuryeMenuSatiri(
          ikon: 'CircleUser',
          etiket: 'Hesap ve cihazlar',
          onTap: () => _girisAc(CekmeceGiris.hesap),
        ),
        KuryeMenuSatiri(
          ikon: 'CircleHelp',
          etiket: 'Yardım',
          onTap: () => _girisAc(CekmeceGiris.yardim),
        ),
        KuryeMenuSatiri(ikon: 'LogOut', etiket: 'Çıkış yap', onTap: _cikis),
      ],
    ));
  }
}
