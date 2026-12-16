// KABUĞUN UYARI YÜZEYİ — üstteki tek satırlık kapsüller ve abonelik kilidi (dilim 10).
//
// Eskiden üstte tam genişlik bantlar vardı (`SipCevrimdisiBant`, `_GraceBandi`); artık
// prototipin `Bands` dili: tek satır kapsül, dokununca uyarı penceresi (`uyari_penceresi.dart`).
//
// KİLİT: abonelik salt okunura düşünce kabuk TAM EKRAN kilit sayfasını gösterir. "Kayıtları
// görüntüle" uygulamayı salt okunur açar; yazma düğmeleri zaten `_yazilabilir` ile kapalıdır ve
// üstte KAPATILAMAYAN "Abonelik sona erdi" kapsülü durur (ENVANTER B.10).
//
// NEDEN `part` ve `setState` yerine `_durumDegisti`: gerekçe `home_shell_cagri.dart` başlığında.

part of 'home_shell.dart';

extension _UyariYuzeyi on _HomeShellState {
  /// Üstte duracak kapsüller, sırasıyla. Abonelik kapsülü salt okunur gezintide hep durur;
  /// senkron uyarısı onun altına eklenir. Lütuf kapsülü yalnız senkron uyarısı yokken çıkar
  /// (ikisi aynı anda yer kaplamasın — senkron o an ne olduğunu anlatır).
  List<Uyari> get _uyarilar {
    final bant = _senkronBandi;
    return [
      if (_kilit) Uyari(UyariTuru.abonelik, bitis: _validUntil),
      if (bant != null)
        Uyari(
          uyariTuruBanttan(bant),
          sayi: bant == SipBantTuru.karantina ? _karantina : (_sonSenkron?.beklemede ?? 0),
          sonBasarili: _sonSunucuSaati,
        )
      else if (_access == AccessLevel.grace)
        Uyari(UyariTuru.lutuf, bitis: _validUntil),
    ];
  }

  Widget _ustKapsuller() {
    final uyarilar = _uyarilar;
    if (uyarilar.isEmpty) return const SizedBox.shrink();
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Column(
          children: [
            for (final (i, u) in uyarilar.indexed) ...[
              if (i > 0) const SizedBox(height: 6),
              UyariKapsulu(uyari: u, onTap: () => _uyariAc(u)),
            ],
          ],
        ),
      ),
    );
  }

  void _uyariAc(Uyari u) {
    uyariPenceresiAc(
      context,
      uyari: u,
      db: widget.db,
      onSimdiDene: () async => (await widget.sync.syncNow()).ok,
      onGiris: () => _cekmeceGirisi(CekmeceGiris.hesap),
    );
  }

  /// Abonelik kilitliyken ve kullanıcı henüz "Kayıtları görüntüle" demediyse tam ekran kilit.
  Widget? _kilitEkrani() {
    if (!_kilit || _kayitlarAcik) return null;
    return Scaffold(
      body: SubscriptionLockedScreen(
        bitis: _validUntil,
        onKayitlar: () => _durumDegisti(() => _kayitlarAcik = true),
      ),
    );
  }
}
