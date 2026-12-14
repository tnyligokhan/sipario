// Çekmece menü — prototip `Drawer` (docs/tasarim/sipario-v2.html).
//
// Açık (kâğıt) zemin, sağ köşeleri 36 yuvarlak, ekranın %86'sı. Üstte kimlik (baş harf, işletme,
// kişi · rol, sarı Ayarlar düğmesi), iki sade rozet (abonelik, oto sıralama hakkı) ve tek satırlık
// kırmızı uyarı; ortada gruplar (Günlük · Yönetim · Hesap) ve canlı alt bilgili satırlar; altta
// sürüm (→ Yenilikler) ve Destek. Açık sayfanın satırı vurgulanır. Sola sürükleyince kapanır.
//
// Çekmece SAYFALARIN DA ÜSTÜNDE açılır (kabuk onu kök katmana yerleştirir): her sayfa başlığında
// menü düğmesi var ve menü açık sayfanın üstünde açılmalı (prototip).
//
// ROL KAPISI (K2 — pazarlıksız): çekmece hiçbir yetki KARARI VERMEZ. Görünürlük ölçütlerini
// kabuk `RolYetkileri`nden hesaplar, burası yalnız çizer. Kuryede Yönetim grubu hiç çizilmez.
//
// Prototipte olup burada henüz olmayan: Raporlar grubu (Raporlar, Giderler) — o ekranlar dilim 6
// ve 7'de gelir; ölü satır çizilmez. Pil uyarısı — izin denetimi zaman uyumsuz, dilim 10'da.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'cekmece_ozeti.dart';

/// Çekmeceden açılan tam-sayfa hedefler.
enum CekmeceGiris {
  borclular,
  cagriGunlugu,
  harita,
  bildirimler,
  raporlar,
  giderler,
  isletme,
  mesajlar,
  urunler,
  kuryeler,
  muaf,
  giderKategorileri,
  hesap,
  ayarlar,
  yardim,
  yenilikler,
}

/// Tek satırlık kırmızı uyarı (öncelik sırasını kabuk belirler).
class CekmeceUyarisi {
  const CekmeceUyarisi({required this.ikon, required this.metin, required this.onTap});

  final String ikon;
  final String metin;
  final VoidCallback onTap;
}

class SipCekmece extends StatefulWidget {
  const SipCekmece({
    super.key,
    required this.acik,
    required this.onKapat,
    required this.isletmeAdi,
    required this.rol,
    required this.onGiris,
    this.kullaniciAdi,
    this.ozet = const CekmeceOzeti(),
    this.aktif,
    this.uyari,
    this.abonelikMetni,
    this.abonelikUyari = false,
    this.otoSiralamaHakki,
    this.otoSiralamaAylik,
    this.surum,
    this.onDestek,
    this.tekKisilik = false,
    this.borclularGorunur = true,
    this.cagriGunluguGorunur = true,
    this.urunlerGorunur = true,
    this.isletmeGorunur = false,
    this.muafGorunur = true,
    this.raporlarGorunur = false,
  });

  final bool acik;
  final VoidCallback onKapat;
  final String isletmeAdi;

  /// `patron` | `operator` | `kurye` | null.
  final String? rol;
  final ValueChanged<CekmeceGiris> onGiris;
  final String? kullaniciAdi;
  final CekmeceOzeti ozet;

  /// Açık sayfa — satırı vurgulanır.
  final CekmeceGiris? aktif;
  final CekmeceUyarisi? uyari;

  /// "Deneme · 12 gün" gibi nötr bilgi; null ise rozet çizilmez. Fiyat ve plan adı YOK (mağaza kuralı).
  final String? abonelikMetni;

  /// 3 gün ve altı / süre doldu → kırmızı.
  final bool abonelikUyari;
  final int? otoSiralamaHakki;
  final int? otoSiralamaAylik;
  final String? surum;

  /// null ise Destek düğmesi çizilmez (destek hattı sunucuda tanımlı değil).
  final VoidCallback? onDestek;
  final bool tekKisilik;
  final bool borclularGorunur;
  final bool cagriGunluguGorunur;
  final bool urunlerGorunur;
  final bool isletmeGorunur;
  final bool muafGorunur;

  /// Raporlar grubu (Raporlar · Giderler) — `gecmisHesapArsivi` (patron).
  final bool raporlarGorunur;

  bool get kurye => rol == 'kurye';

  static String rolAdi(String? rol, {bool tekKisilik = false}) => switch (rol) {
        'patron' => tekKisilik ? 'Tek kişilik' : 'Patron',
        'operator' => 'Tezgâh',
        'kurye' => 'Kurye',
        _ => 'Tek kişilik',
      };

  /// Prototip `BUSINESS.initials` — ilk iki sözcüğün baş harfleri.
  static String basHarfler(String ad) => SipAvatar.basHarfler(ad);

  @override
  State<SipCekmece> createState() => _SipCekmeceState();
}

class _SipCekmeceState extends State<SipCekmece> {
  double _dx = 0;
  bool _tanimlar = false;

  void _surukle(DragUpdateDetails d) {
    final yeni = (_dx + d.delta.dx).clamp(double.negativeInfinity, 0.0);
    setState(() => _dx = yeni);
  }

  void _birak(DragEndDetails d) {
    final kapat = _dx < -80 || (d.primaryVelocity ?? 0) < -700;
    setState(() => _dx = 0);
    if (kapat) widget.onKapat();
  }

  @override
  Widget build(BuildContext context) {
    final genislik = MediaQuery.sizeOf(context).width * 0.86;
    final sure = SipHareket.sure(context, SipHareket.cekmece);
    final acik = widget.acik;
    // Kapalıyken anlam ağacında da yok: ekran okuyucu görünmeyen menüyü okumasın.
    return ExcludeSemantics(
      excluding: !acik,
      child: IgnorePointer(
      ignoring: !acik,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onKapat,
              child: AnimatedOpacity(
                duration: sure,
                opacity: acik ? (1 + _dx / 300).clamp(0.0, 1.0) : 0,
                child: const ColoredBox(color: SipTokens.scrimCekmece),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: _dx == 0 ? sure : Duration.zero,
            curve: SipHareket.egri,
            left: acik ? _dx : -genislik - 24,
            top: 0,
            bottom: 0,
            width: genislik,
            child: GestureDetector(
              onHorizontalDragUpdate: _surukle,
              onHorizontalDragEnd: _birak,
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                label: 'Menü',
                explicitChildNodes: true,
                child: _Panel(c: widget, tanimlar: _tanimlar, onTanimlar: () {
                  setState(() => _tanimlar = !_tanimlar);
                }),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.c, required this.tanimlar, required this.onTanimlar});

  final SipCekmece c;
  final bool tanimlar;
  final VoidCallback onTanimlar;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final o = c.ozet;
    final yonetim = !c.kurye;
    final mq = MediaQuery.of(context);
    return Material(
      color: t.bg,
      borderRadius: SipRadius.cekmece,
      clipBehavior: Clip.antiAlias,
      elevation: 24,
      shadowColor: const Color(0x66281E0A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Baslik(c: c, ustBosluk: mq.padding.top),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
              children: [
                const _Grup('Günlük'),
                if (c.borclularGorunur)
                  _Satir(
                    ikon: 'NotebookPen',
                    etiket: 'Borçlular',
                    alt: o.borcluSayisi > 0
                        ? '${o.borcluSayisi} müşteri · ${sipPara(o.borcToplamKurus)}'
                        : 'Alacak yok',
                    aktif: c.aktif == CekmeceGiris.borclular,
                    onTap: () => c.onGiris(CekmeceGiris.borclular),
                  ),
                if (c.cagriGunluguGorunur)
                  _Satir(
                    ikon: 'PhoneLog',
                    etiket: 'Çağrı geçmişi',
                    alt: o.geriAranacak > 0
                        ? 'Geri aranmayı bekleyen var'
                        : 'Bugün ${o.bugunArama} arama',
                    rozet: o.geriAranacak,
                    aktif: c.aktif == CekmeceGiris.cagriGunlugu,
                    onTap: () => c.onGiris(CekmeceGiris.cagriGunlugu),
                  ),
                _Satir(
                  ikon: 'Map',
                  etiket: 'Sipariş haritası',
                  alt: o.acikSiparis > 0 ? '${o.acikSiparis} açık sipariş' : 'Açık sipariş yok',
                  aktif: c.aktif == CekmeceGiris.harita,
                  onTap: () => c.onGiris(CekmeceGiris.harita),
                ),
                _Satir(
                  ikon: 'Bell',
                  etiket: 'Bildirimler',
                  alt: o.okunmamis > 0 ? 'Okunmamış bildirim var' : 'Hepsi okundu',
                  rozet: o.okunmamis,
                  aktif: c.aktif == CekmeceGiris.bildirimler,
                  onTap: () => c.onGiris(CekmeceGiris.bildirimler),
                ),
                if (c.raporlarGorunur) ...[
                  const _Grup('Raporlar'),
                  _Satir(
                    ikon: 'ChartColumn',
                    etiket: 'Raporlar',
                    alt: 'Satış, ürün, kurye, müşteri, tahsilat',
                    aktif: c.aktif == CekmeceGiris.raporlar,
                    onTap: () => c.onGiris(CekmeceGiris.raporlar),
                  ),
                  _Satir(
                    ikon: 'ReceiptTurkishLira',
                    etiket: 'Giderler',
                    alt: o.bugunGiderKurus > 0
                        ? 'Bugün ${sipPara(o.bugunGiderKurus)}'
                        : 'Bugün gider yok',
                    aktif: c.aktif == CekmeceGiris.giderler,
                    onTap: () => c.onGiris(CekmeceGiris.giderler),
                  ),
                ],
                if (yonetim) ...[
                  const _Grup('Yönetim'),
                  if (c.urunlerGorunur)
                    _Satir(
                      ikon: 'Package',
                      etiket: 'Ürünler',
                      alt: '${o.urunSayisi} ürün',
                      aktif: c.aktif == CekmeceGiris.urunler,
                      onTap: () => c.onGiris(CekmeceGiris.urunler),
                    ),
                  if (!c.tekKisilik)
                    _Satir(
                      ikon: 'Moped',
                      etiket: 'Kuryeler',
                      alt: '${o.aktifKurye} aktif · ${o.sahadakiKurye} sahada',
                      aktif: c.aktif == CekmeceGiris.kuryeler,
                      onTap: () => c.onGiris(CekmeceGiris.kuryeler),
                    ),
                  if (c.isletmeGorunur) ...[
                    _Satir(
                      ikon: 'MessageSquareText',
                      etiket: 'Mesaj şablonları',
                      alt: 'WhatsApp hazır metinleri',
                      aktif: c.aktif == CekmeceGiris.mesajlar,
                      onTap: () => c.onGiris(CekmeceGiris.mesajlar),
                    ),
                    _Satir(
                      ikon: 'Store',
                      etiket: 'İşletme kimliği',
                      alt: 'Ad, iletişim, çalışma saatleri',
                      aktif: c.aktif == CekmeceGiris.isletme,
                      onTap: () => c.onGiris(CekmeceGiris.isletme),
                    ),
                  ],
                  _Satir(
                    ikon: 'LayoutList',
                    etiket: 'Tanımlamalar',
                    alt: 'Gider kategorileri, muaf numaralar',
                    acilir: true,
                    acik: tanimlar,
                    onTap: onTanimlar,
                  ),
                  if (tanimlar)
                    Container(
                      margin: const EdgeInsets.only(left: 26),
                      padding: const EdgeInsets.only(left: 12),
                      decoration: BoxDecoration(
                        border: Border(left: BorderSide(color: t.line, width: 2)),
                      ),
                      child: Column(
                        children: [
                          _AltSatir(
                            etiket: 'Gider kategorileri',
                            sayi: o.giderKategoriSayisi,
                            aktif: c.aktif == CekmeceGiris.giderKategorileri,
                            onTap: () => c.onGiris(CekmeceGiris.giderKategorileri),
                          ),
                          if (c.muafGorunur)
                            _AltSatir(
                              etiket: 'Muaf numaralar',
                              sayi: o.muafSayisi,
                              aktif: c.aktif == CekmeceGiris.muaf,
                              onTap: () => c.onGiris(CekmeceGiris.muaf),
                            ),
                        ],
                      ),
                    ),
                ],
                const _Grup('Hesap'),
                _Satir(
                  ikon: 'CircleUser',
                  etiket: 'Hesap ve cihazlar',
                  alt: 'Bu cihaz, parola, çıkış',
                  aktif: c.aktif == CekmeceGiris.hesap,
                  onTap: () => c.onGiris(CekmeceGiris.hesap),
                ),
                _Satir(
                  ikon: 'CircleHelp',
                  etiket: 'Yardım',
                  alt: 'Nasıl yapılır, destek',
                  aktif: c.aktif == CekmeceGiris.yardim,
                  onTap: () => c.onGiris(CekmeceGiris.yardim),
                ),
              ],
            ),
          ),
          _Ayak(c: c, altBosluk: mq.padding.bottom),
        ],
      ),
    );
  }
}

class _Baslik extends StatelessWidget {
  const _Baslik({required this.c, required this.ustBosluk});

  final SipCekmece c;
  final double ustBosluk;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final ad = (c.kullaniciAdi ?? '').trim();
    final rol = SipCekmece.rolAdi(c.rol, tekKisilik: c.tekKisilik);
    final hak = c.otoSiralamaHakki;
    final aylik = c.otoSiralamaAylik;
    return Container(
      padding: EdgeInsets.fromLTRB(16, ustBosluk + 16, 16, 16),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.line))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.hero, shape: BoxShape.circle),
                // Prototip `BUSINESS.initials` kişinin baş harfleridir (Hasan Yıldız → HY).
                child: Text(SipCekmece.basHarfler((c.kullaniciAdi ?? '').trim().isEmpty ? c.isletmeAdi : c.kullaniciAdi!),
                    style: SipText.metin(15, w: 800).copyWith(color: t.butter)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.isletmeAdi,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.cekmeceIsletme.copyWith(color: t.ink)),
                    Text(ad.isEmpty ? rol : '$ad · $rol',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.cekmeceRol.copyWith(color: t.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SipIkonButon(
                ikon: 'Settings',
                etiket: 'Ayarlar',
                tur: c.aktif == CekmeceGiris.ayarlar ? SipYuvarlakTur.murekkep : SipYuvarlakTur.butter,
                renk: c.aktif == CekmeceGiris.ayarlar ? t.butter : null,
                onTap: () => c.onGiris(CekmeceGiris.ayarlar),
              ),
            ],
          ),
          if (!c.kurye && (c.abonelikMetni != null || (hak != null && aylik != null))) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (c.abonelikMetni != null)
                  _Rozet(
                    ikon: 'CalendarClock',
                    metin: c.abonelikMetni!,
                    uyari: c.abonelikUyari,
                    onTap: () => c.onGiris(CekmeceGiris.hesap),
                  ),
                if (hak != null && aylik != null)
                  _Rozet(
                    ikon: 'Route',
                    metin: 'Oto sıralama $hak/$aylik',
                    uyari: hak <= 3,
                    onTap: () => c.onGiris(CekmeceGiris.hesap),
                  ),
              ],
            ),
          ],
          if (c.uyari != null) ...[
            const SizedBox(height: 12),
            SipDokun(
              onTap: c.uyari!.onTap,
              zemin: t.danger.withValues(alpha: 0.10),
              basiliZemin: t.danger.withValues(alpha: 0.16),
              radius: SipRadius.br3,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  SipIcon(c.uyari!.ikon, boyut: 16, renk: t.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(c.uyari!.metin,
                        style: SipText.metin(12.5, w: 600).copyWith(color: t.ink)),
                  ),
                  SipIcon('ChevronRight', boyut: 14, renk: t.faint),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Rozet extends StatelessWidget {
  const _Rozet({required this.ikon, required this.metin, required this.uyari, required this.onTap});

  final String ikon;
  final String metin;
  final bool uyari;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final renk = uyari ? t.danger : t.ink;
    return SipDokun(
      onTap: onTap,
      zemin: uyari ? t.danger.withValues(alpha: 0.10) : t.surface2,
      basiliZemin: uyari ? t.danger.withValues(alpha: 0.16) : t.line,
      radius: SipRadius.brHap,
      olcekle: true,
      basiliOlcek: SipHareket.basmaOlcek,
      padding: const EdgeInsets.fromLTRB(8, 0, 10, 0),
      child: SizedBox(
        height: 28,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SipIcon(ikon, boyut: 13, renk: renk),
            const SizedBox(width: 6),
            Text(metin, style: SipText.tutar(11.5, w: 700).copyWith(color: renk)),
          ],
        ),
      ),
    );
  }
}

class _Grup extends StatelessWidget {
  const _Grup(this.metin);

  final String metin;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
        child: Text(trBuyuk(metin),
            style: SipText.cekmeceBolum.copyWith(color: context.sip.faint)),
      );
}

/// Prototip `DrawerRow` — 54 px; ikon kutusu, etiket + canlı alt bilgi, sağda kırmızı sayaç ya da ok.
/// Açık sayfanın satırı beyaz kart + solda mürekkep çizgi.
class _Satir extends StatelessWidget {
  const _Satir({
    required this.ikon,
    required this.etiket,
    required this.onTap,
    this.alt,
    this.rozet = 0,
    this.aktif = false,
    this.acilir = false,
    this.acik = false,
  });

  final String ikon;
  final String etiket;
  final String? alt;
  final int rozet;
  final bool aktif;
  final bool acilir;
  final bool acik;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final sondaki = acilir
        ? AnimatedRotation(
            turns: acik ? 0.5 : 0,
            duration: SipHareket.sure(context, const Duration(milliseconds: 200)),
            child: SipIcon('ChevronDown', boyut: 15, renk: t.faint),
          )
        : (rozet > 0
            ? Container(
                constraints: const BoxConstraints(minWidth: 24),
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.danger, borderRadius: SipRadius.brHap),
                child: Text('$rozet',
                    style: SipText.tutar(11.5, w: 700).copyWith(color: t.durumInk)),
              )
            : SipIcon('ChevronRight', boyut: 15, renk: t.faint));
    return Padding(
      padding: const EdgeInsets.only(bottom: 2), // prototip `gap-0.5`
      child: Semantics(
      button: true,
      selected: aktif,
      expanded: acilir ? acik : null,
      label: etiket,
      child: SipDokun(
        onTap: onTap,
        zemin: aktif ? t.surface : null,
        basiliZemin: t.surface,
        radius: SipRadius.br18,
        olcekle: true,
        golge: aktif && !t.koyu ? SipGolge.soft : null,
        child: SizedBox(
          height: 54,
          child: Stack(
            children: [
              if (aktif)
                Positioned(
                  left: 0,
                  top: 12,
                  bottom: 12,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(color: t.ink, borderRadius: SipRadius.brHap),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 12),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: aktif ? t.hero : t.surface2,
                        borderRadius: SipRadius.br1,
                      ),
                      child: SipIcon(ikon, boyut: 17, renk: aktif ? t.butter : t.ink),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(etiket,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SipText.cekmeceSatir.copyWith(color: t.ink)),
                          if (alt != null)
                            Text(alt!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SipText.cekmeceAlt.copyWith(color: t.muted)),
                        ],
                      ),
                    ),
                    sondaki,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _AltSatir extends StatelessWidget {
  const _AltSatir({required this.etiket, required this.sayi, required this.aktif, required this.onTap});

  final String etiket;
  final int sayi;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      button: true,
      selected: aktif,
      label: etiket,
      child: SipDokun(
        onTap: onTap,
        zemin: aktif ? t.surface : null,
        basiliZemin: t.surface,
        radius: SipRadius.br14,
        golge: aktif && !t.koyu ? SipGolge.soft : null,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              Expanded(
                child: Text(etiket, style: SipText.metin(14, w: 600).copyWith(color: t.ink)),
              ),
              Text('$sayi', style: SipText.tutar(12, w: 700).copyWith(color: t.faint)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ayak extends StatelessWidget {
  const _Ayak({required this.c, required this.altBosluk});

  final SipCekmece c;
  final double altBosluk;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 8, 16, 24 + altBosluk),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: t.line))),
      child: Row(
        children: [
          if (c.surum != null)
            SipDokun(
              onTap: () => c.onGiris(CekmeceGiris.yenilikler),
              radius: SipRadius.brHap,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SipIcon('Sparkles', boyut: 14, renk: t.muted),
                  const SizedBox(width: 6),
                  Text('Sürüm ${c.surum}',
                      style: SipText.tutar(12, w: 600).copyWith(color: t.muted)),
                ],
              ),
            ),
          const Spacer(),
          if (c.onDestek != null)
            SipButon(
              etiket: 'Destek',
              ikon: 'Headset',
              tur: SipButonTuru.beyaz,
              genisle: false,
              yukseklik: SipButonBoy.kucuk,
              yatayPadding: 12,
              onTap: c.onDestek,
            ),
        ],
      ),
    );
  }
}
