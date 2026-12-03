// YENİ SİPARİŞ — prototip `Composer` akışları (dilim 4, 2026-12-03): katalog başlığı, sepet hapı,
// tuş takımı, "Son siparişi ekle", "Siparişi kontrol et" penceresi ve kaydetme.
//
// NEDEN `part`: form ekranının durumunu (`_satirlar`, `_musteri`, kurye) doğrudan kullanır;
// `order_form_sepet.dart` ile aynı desen. Ekran 500 satır sınırını aşmasın diye ayrı dosya.

part of 'order_form_screen.dart';

extension _ComposerYuzeyi on _OrderFormScreenState {
  /// Sepette bu üründen kaç adet var.
  int _urunAdedi(String urunId) => _satirlar
      .where((l) => l.productId == urunId)
      .fold(0, (s, l) => s + l.qty);

  /// Ürün satırındaki adede dokunuldu: tuş takımı. Ürünün seçeneksiz satırı yazılır.
  Future<void> _urunAdediYaz(Product u) async {
    final i = _satirlar.indexWhere((l) => l.productId == u.id);
    final mevcut = i < 0 ? 0 : _satirlar[i].qty;
    final n = await adetTusTakimiAc(
      context,
      ad: u.name,
      birimFiyatKurus: _fiyatlar.birimFiyat(u.id, u.unitPriceKurus),
      mevcut: mevcut,
    );
    if (n == null || !mounted) return;
    if (i < 0) {
      if (n > 0) _urunEkle(u, n, const SecenekSecimi());
      return;
    }
    _adetDegis(i, n - mevcut);
  }

  /// Kontrol penceresindeki adet.
  Future<void> _satirAdediYaz(int i) async {
    final l = _satirlar[i];
    final n = await adetTusTakimiAc(
      context,
      ad: l.name,
      birimFiyatKurus: l.birimFiyat,
      mevcut: l.qty,
    );
    if (n == null ||
        !mounted ||
        i >= _satirlar.length ||
        !identical(_satirlar[i], l)) {
      return;
    }
    _adetDegis(i, n - l.qty);
  }

  /// "Son siparişi ekle": kalemler sepete GÜNCEL fiyatla eklenir; satıştan kalkmış ürün atlanır.
  Future<void> _sonSiparisiEkle(List<OrderLine> son) async {
    final idler = [for (final l in son) ?l.productId];
    final urunler =
        await (widget.db.select(widget.db.products)..where(
              (t) =>
                  t.id.isIn(idler) &
                  t.isActive.equals(true) &
                  t.deletedAt.isNull(),
            ))
            .get();
    if (!mounted) return;
    final idden = {for (final u in urunler) u.id: u};
    var eklenen = 0;
    for (final l in son) {
      final u = idden[l.productId];
      if (u == null) continue;
      _urunEkle(u, l.qty, const SecenekSecimi());
      eklenen++;
    }
    SipToast.goster(
      context,
      eklenen == son.length
          ? 'Son sipariş sepete eklendi'
          : 'Satıştaki ürünler sepete eklendi',
    );
  }

  String get _musteriAdi =>
      _musteri?.name ??
      (_tezgah
          ? 'Tezgâh satışı'
          : (_yeniMusteri?.ad.text.trim().isNotEmpty ?? false)
          ? _yeniMusteri!.ad.text.trim()
          : 'Yeni müşteri');

  /// "Siparişi kontrol et".
  Future<void> _kontrolAc() async {
    if (_sepetBos) {
      SipToast.goster(context, 'Sepet boş. Önce ürün ekleyin', hata: true);
      return;
    }
    final acikSayilari = await kisiBasinaAcikSiparis(widget.db);
    if (!mounted) return;
    final kuryeSecimi = _atamaYetkisi && !_tezgah
        ? KuryeSecimi(
            kuryeler: _kuryeler,
            acikSayilari: acikSayilari,
            benId: _benimId,
            secili: () => _kuryeId,
            sec: (id) => _durumDegisti(() {
              _kuryeId = id;
              _kuryeAdi = kullaniciAdi(_kuryeler, id);
            }),
          )
        : null;
    final adres = _musteri == null ? null : await _adresOku(_musteri!.id);
    if (!mounted) return;
    final nereye = _tezgah
        ? 'Tezgâh satışı, dükkânda teslim'
        : _musteri != null
        ? '${_musteri!.name}, ${adres ?? 'adres girilmemiş'}'
        : '$_musteriAdi, yeni müşteri';
    final ac = await siparisKontrolAc(
      context,
      SiparisKontrolu(
        degisim: _sepetDegisimi,
        satirlar: () => _satirlar,
        toplamKurus: () => _toplam,
        nereye: nereye,
        ilkAd: _musteriAdi.split(' ').first,
        not: _not,
        adetDegis: _adetDegis,
        adetYaz: _satirAdediYaz,
        sil: (i) => _durumDegisti(() => _satirlar.removeAt(i)),
        notYaz: _satirNotu,
        iskonto: _iskontoYetkisi ? _satirIskontosu : null,
        bosalt: () => _durumDegisti(_satirlar.clear),
        kuryeNotu: _musteri?.note,
        kuryeSecimi: kuryeSecimi,
      ),
    );
    if (ac && mounted) await _kaydet();
  }
}

/// Katalog adımının üst satırı: kapat + müşteri çipi (ad; borç ya da adres) — çipe dokununca
/// müşteri adımına dönülür.
class KatalogBasligi extends StatelessWidget {
  const KatalogBasligi({
    super.key,
    required this.ad,
    required this.alt,
    required this.onKapat,
    this.borcKurus = 0,
    this.onMusteri,
  });

  final String ad;
  final String alt;
  final int borcKurus;
  final VoidCallback onKapat;

  /// null = müşteri kilitli (dışarıdan verildi), çip dokunulmaz.
  final VoidCallback? onMusteri;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          SipIkonButon(ikon: SipIcons.x, etiket: 'Vazgeç', onTap: onKapat),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              button: onMusteri != null,
              label: 'Müşteri: $ad',
              excludeSemantics: true,
              child: SipDokun(
                onTap: onMusteri,
                zemin: t.surface,
                radius: SipRadius.brHap,
                golge: t.koyu ? null : SipGolge.soft,
                padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: t.ink.withValues(alpha: 0.06),
                        shape: BoxShape.circle,
                      ),
                      child: SipIcon('UserRound', boyut: 17, renk: t.ink),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            ad,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SipText.metin(
                              13.5,
                              w: 700,
                            ).copyWith(color: t.ink),
                          ),
                          Text(
                            borcKurus > 0 ? 'Borç ${sipPara(borcKurus)}' : alt,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                SipText.metin(
                                  11,
                                  w: borcKurus > 0 ? 700 : 600,
                                ).copyWith(
                                  color: borcKurus > 0 ? t.danger : t.muted,
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (onMusteri != null)
                      SipIcon('ChevronDown', boyut: 16, renk: t.muted),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Katalog adımının altı: sepet boşken "Ürüne dokunun, sepete eklenir", doluyken siyah
/// "Sepete git" hapı (adet, çeşit, tutar).
class SepetHapi extends StatelessWidget {
  const SepetHapi({
    super.key,
    required this.adet,
    required this.cesit,
    required this.toplamKurus,
    required this.onTap,
  });

  final int adet;
  final int cesit;
  final int toplamKurus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    if (adet == 0) {
      // Prototip `.glass`: arkadaki liste bulanıklaşır, yazı üstünde okunur.
      return SipCamKutu(
        yukseklik: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SipIcon('ShoppingBag', boyut: 18, renk: t.muted),
            const SizedBox(width: 8),
            Text(
              'Ürüne dokunun, sepete eklenir',
              style: SipText.metin(13.5, w: 600).copyWith(color: t.muted),
            ),
          ],
        ),
      );
    }
    return Semantics(
      button: true,
      label: 'Sepete git',
      excludeSemantics: true,
      child: SipDokun(
        onTap: onTap,
        zemin: t.hero,
        radius: SipRadius.brHap,
        golge: SipGolge.lift,
        padding: const EdgeInsets.fromLTRB(8, 8, 24, 8),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.butter,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$adet',
                style: SipText.tutar(18, w: 800).copyWith(color: t.butterInk),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sepete git',
                    style: SipText.metin(
                      15.5,
                      w: 800,
                    ).copyWith(color: Colors.white),
                  ),
                  Text(
                    '$cesit çeşit ürün',
                    style: SipText.tutar(
                      12,
                      w: 500,
                    ).copyWith(color: Colors.white.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
            Text(
              sipPara(toplamKurus),
              style: SipText.tutar(19, w: 800).copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
