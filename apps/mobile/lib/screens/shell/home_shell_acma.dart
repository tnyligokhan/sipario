// KABUĞUN AÇMA YÜZEYİ — Raporlar, Giderler, Borçlular ve Ayarlar'dan açılan sayfalar.
//
// NEDEN AYRI DOSYA: `home_shell_gezinme.dart` 500 satırı aştı (dilim 8). Buradaki her fonksiyon
// bir sayfayı KAPISIYLA açar; çekmece, bento ve Ayarlar aynı fonksiyonu çağırır (iki giriş,
// tek kapı).

part of 'home_shell.dart';

extension _AcmaYuzeyi on _HomeShellState {
  /// Ayarlar sayfasından açılan sayfalar: ÇEKMECEYLE AYNI kapılar, ama yığın sıfırlanmaz
  /// (geri tuşu Ayarlar'a döner).
  void _ayarHedefi(AyarHedefi h) {
    switch (h) {
      case AyarHedefi.isletme:
        _girisAc(CekmeceGiris.isletme);
      case AyarHedefi.urunler:
        _girisAc(CekmeceGiris.urunler);
      case AyarHedefi.mesajlar:
        _girisAc(CekmeceGiris.mesajlar);
      case AyarHedefi.giderKategorileri:
        _girisAc(CekmeceGiris.giderKategorileri);
      case AyarHedefi.muaf:
        _girisAc(CekmeceGiris.muaf);
      case AyarHedefi.kuryeler:
        _girisAc(CekmeceGiris.kuryeler);
      case AyarHedefi.kuryeYetkileri:
        _git(KuryeYetkileriEkrani(db: widget.db, writable: _yazilabilir, rol: _userRole));
      case AyarHedefi.hesap:
        _girisAc(CekmeceGiris.hesap);
      case AyarHedefi.yardim:
        _girisAc(CekmeceGiris.yardim);
    }
  }

  /// Raporlar (dilim 7, B.7) — geçmiş hesabı gören (patron) açar. Müşteri ve Borçlular
  /// geçişleri kabuğun AYNI fonksiyonlarıdır; kendi kapılarını kendileri sorar.
  void _raporlariAc() {
    if (!_yetki.gecmisHesapArsivi) {
      SipToast.goster(context, 'Raporlar size kapalı');
      return;
    }
    _git(RaporlarEkrani(
      db: widget.db,
      bugun: bugunTr(),
      // Tek kişilik işletmede (aktif kurye yok) Kuryeler kutusu çizilmez (prototip `solo`).
      kuryeGoster: !_tekKisilik && _cekmeceOzeti.aktifKurye > 0,
      onGiderler: _giderleriAc,
      onMusteri: _musteriAc,
      onBorclular: _yetki.toplamBorclulariGorme ? _borclularAc : null,
    ));
  }

  /// Giderler sayfası (Kasa'daki "Giderler" ile aynı sayfa), işletmenin tamamı.
  void _giderleriAc() {
    if (!_yetki.gecmisHesapArsivi) {
      SipToast.goster(context, 'Giderler size kapalı');
      return;
    }
    _git(GiderlerSayfasi(
      db: widget.db,
      bugun: bugunTr(),
      iptalEdebilir: _yazilabilir && _yetki.sahaGideri,
      iptalEdenUserId: _userId,
      onEkle: _yazilabilir && _yetki.sahaGideri ? _giderEkle : null,
    ));
  }

  /// "Borçlular" bento kutusu — Genel Yetki Matrisinde kuryelere kısıtlıdır.
  void _borclularAc() {
    if (!_yetki.toplamBorclulariGorme) {
      SipToast.goster(context, 'Borçlular listesi size kapalı');
      return;
    }
    _git(
      BorclularEkrani(
        db: widget.db,
        writable: _yazilabilir,
        yetki: _yetki,
        canAssign: _yetki.atama,
      ),
      rehber: RehberYuzey.borclular,
    );
  }
}
