// Müşteri detayının blokları — prototip `CustomerDetail` (dilim 5).
//
// Sıra: başlık (ad · #no · telefon kopyala · kara liste rozeti) → 3'lü iletişim düğmesi
// (Ara · WhatsApp · Yol tarifi / Konum ekle) → adres kartı (adres, ilçe, kurye notu, konum durumu)
// → bakiye kartı (Veresiye borcu / Fazla ödeme / Hesap). Veriyi ve eylemleri ekran bağlar; bu
// dosya yalnız çizer.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'kara_liste.dart';

/// Başlık: ad (28/800), "#no" çipi, telefon (dokununca kopyalanır), kara liste rozeti.
///
/// Telefon MASKELİYSE kopya düğmesi çizilmez: maskeyi koyan yetki, numaranın panoya alınmasını
/// da kapatır — yoksa maske yalnız göze kapanmış olur.
class MusteriDetayBaslik extends StatefulWidget {
  const MusteriDetayBaslik({
    super.key,
    required this.ad,
    required this.no,
    required this.telefon,
    required this.kopyalanacak,
    required this.karaListede,
  });

  final String ad;
  final int? no;

  /// Gösterilen numara (maskeli olabilir); boşsa satır çizilmez.
  final String telefon;

  /// Panoya alınacak ham numara; null ise kopya kapalı.
  final String? kopyalanacak;
  final bool karaListede;

  @override
  State<MusteriDetayBaslik> createState() => _MusteriDetayBaslikState();
}

class _MusteriDetayBaslikState extends State<MusteriDetayBaslik> {
  bool _kopyalandi = false;
  Timer? _sayac;

  @override
  void dispose() {
    _sayac?.cancel();
    super.dispose();
  }

  Future<void> _kopyala(String numara) async {
    await Clipboard.setData(ClipboardData(text: numara));
    if (!mounted) return;
    setState(() => _kopyalandi = true);
    _sayac?.cancel();
    _sayac = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _kopyalandi = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final kopya = widget.kopyalanacak;
    final telefonStili = SipText.tutar(15, w: 600).copyWith(color: t.muted);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.ad,
            style: SipText.metin(28, w: 800, h: 1.1).copyWith(color: t.ink, letterSpacing: -1),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (widget.no != null)
                Container(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: t.ink.withValues(alpha: .07),
                    borderRadius: SipRadius.brHap,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text('#${widget.no}',
                        style: SipText.tutar(12.5, w: 800).copyWith(color: t.ink)),
                  ),
                ),
              if (widget.telefon.isNotEmpty)
                if (kopya == null)
                  Text(widget.telefon, style: telefonStili)
                else
                  Semantics(
                    button: true,
                    label: 'Numarayı kopyala',
                    excludeSemantics: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _kopyala(kopya),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(widget.telefon, style: telefonStili),
                            const SizedBox(width: 6),
                            SipIcon(
                              _kopyalandi ? 'Check' : 'Copy',
                              boyut: 14,
                              renk: _kopyalandi ? t.ok : t.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              if (widget.karaListede)
                SipPil(
                  etiket: karaListeRozeti,
                  ikon: 'UserX',
                  renk: t.ink,
                  zemin: t.dangerSoft,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Üçlü iletişim sırası: Ara · WhatsApp · (konum varsa) Yol tarifi / (yoksa) Konum ekle.
class MusteriIletisimSirasi extends StatelessWidget {
  const MusteriIletisimSirasi({
    super.key,
    required this.onAra,
    required this.onWhatsapp,
    required this.konumVar,
    required this.onYolTarifi,
    required this.onKonumEkle,
  });

  final VoidCallback onAra;
  final VoidCallback onWhatsapp;
  final bool konumVar;
  final VoidCallback onYolTarifi;
  final VoidCallback onKonumEkle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _IletisimDugmesi(ikon: 'Phone', etiket: 'Ara', onTap: onAra)),
        const SizedBox(width: 8),
        Expanded(
          child: _IletisimDugmesi(ikon: 'MessageCircle', etiket: 'WhatsApp', onTap: onWhatsapp),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: konumVar
              ? _IletisimDugmesi(ikon: 'Navigation', etiket: 'Yol tarifi', onTap: onYolTarifi)
              : _IletisimDugmesi(ikon: 'MapPinPlus', etiket: 'Konum ekle', onTap: onKonumEkle),
        ),
      ],
    );
  }
}

class _IletisimDugmesi extends StatelessWidget {
  const _IletisimDugmesi({required this.ikon, required this.etiket, required this.onTap});

  final String ikon;
  final String etiket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: t.surface,
      radius: SipRadius.br18,
      golge: SipGolge.soft,
      olcekle: true,
      child: SizedBox(
        height: 52,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SipIcon(ikon, boyut: 18, kalinlik: 2.2, renk: t.ink),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                etiket,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SipText.metin(13.5, w: 700).copyWith(color: t.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Adres kartı: adres + ilçe (ya da "Adres girilmemiş" + "Adres ekle"), kurye notu (kara
/// listede değilse), alt çizgide konum durumu.
class MusteriAdresKarti extends StatelessWidget {
  const MusteriAdresKarti({
    super.key,
    required this.adres,
    required this.ilce,
    required this.not,
    required this.karaListede,
    required this.konumVar,
    required this.onAdresEkle,
    required this.onKonumEkle,
    this.konumCalisiyor = false,
  });

  final String? adres;
  final String? ilce;
  final String? not;
  final bool karaListede;
  final bool konumVar;
  final VoidCallback onAdresEkle;
  final VoidCallback onKonumEkle;

  /// Konum aranıyor/okunuyor: düğme bu sırada dokunuş kabul etmez.
  final bool konumCalisiyor;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final a = adres;
    final i = ilce?.trim() ?? '';
    final n = not?.trim() ?? '';
    return SipKart(
      radius: SipRadius.br24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: SipIcon('MapPin', boyut: 20, kalinlik: 2.2, renk: t.muted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: a != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a,
                              style: SipText.metin(16, w: 700, h: 1.35).copyWith(color: t.ink)),
                          const SizedBox(height: 2),
                          Text(i.isEmpty ? 'İlçe girilmemiş' : i,
                              style: SipText.metin(13.5).copyWith(color: t.muted)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Adres girilmemiş',
                              style: SipText.metin(16, w: 700).copyWith(color: t.ink)),
                          const SizedBox(height: 2),
                          GestureDetector(
                            onTap: onAdresEkle,
                            child: Text(
                              'Adres ekle',
                              style: SipText.metin(13, w: 700).copyWith(
                                color: t.muted,
                                decoration: TextDecoration.underline,
                                decorationColor: t.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
          if (!karaListede && n.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: t.butter.withValues(alpha: .45),
                borderRadius: SipRadius.br14,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: SipIcon('StickyNote', boyut: 15, renk: t.ink),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(n, style: SipText.metin(13, w: 600).copyWith(color: t.ink)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(height: 1, color: t.ink.withValues(alpha: .08)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    SipIcon(konumVar ? 'MapPinCheck' : 'MapPinOff',
                        boyut: 15, kalinlik: 2.4, renk: konumVar ? t.ok : t.danger),
                    const SizedBox(width: 6),
                    Text(
                      konumVar ? 'Konum kayıtlı' : 'Konum alınmadı',
                      style: SipText.metin(13, w: 700)
                          .copyWith(color: konumVar ? t.ok : t.danger),
                    ),
                  ],
                ),
              ),
              if (!konumVar)
                SipButon(
                  etiket: konumCalisiyor ? 'Konum alınıyor' : 'Konum ekle',
                  yukseklik: SipButonBoy.kucuk,
                  genisle: false,
                  yukleniyor: konumCalisiyor,
                  onTap: konumCalisiyor ? null : onKonumEkle,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bakiye kartı: "Veresiye borcu" (kırmızı) · "Fazla ödeme" (yeşil) · "Hesap / Borcu yok".
/// Borç varken sağda "Borcu hatırlat" ve "Tahsilat al" durur.
class MusteriBakiyeKarti extends StatelessWidget {
  const MusteriBakiyeKarti({
    super.key,
    required this.kurus,
    this.onHatirlat,
    this.onTahsilat,
  });

  final int kurus;
  final VoidCallback? onHatirlat;
  final VoidCallback? onTahsilat;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final baslik = kurus > 0 ? 'Veresiye borcu' : (kurus < 0 ? 'Fazla ödeme' : 'Hesap');
    final renk = kurus > 0 ? t.danger : (kurus < 0 ? t.ok : t.ink);
    return SipKart(
      radius: SipRadius.br24,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: SipText.metin(12.5, w: 600).copyWith(color: t.muted)),
                Text(
                  kurus == 0 ? 'Borcu yok' : sipPara(kurus.abs()),
                  style: SipText.tutar(19, w: 800)
                      .copyWith(color: renk, letterSpacing: -.4, height: 1.25),
                ),
              ],
            ),
          ),
          if (kurus > 0) ...[
            if (onHatirlat != null) ...[
              SipIkonButon(
                ikon: 'MessageCircle',
                etiket: 'Borcu hatırlat',
                tur: SipYuvarlakTur.hayalet,
                cap: 40,
                onTap: onHatirlat,
              ),
              const SizedBox(width: 8),
            ],
            if (onTahsilat != null)
              SipButon(
                etiket: 'Tahsilat al',
                yukseklik: SipButonBoy.kucuk,
                genisle: false,
                onTap: onTahsilat,
              ),
          ],
        ],
      ),
    );
  }
}

/// Bölüm başlığı (prototip `SectionHead`): 17/700, sola yaslı.
class MusteriBolumBasligi extends StatelessWidget {
  const MusteriBolumBasligi(this.metin, {super.key});

  final String metin;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          metin,
          style: SipText.metin(17, w: 700).copyWith(color: context.sip.ink, letterSpacing: -.34),
        ),
      );
}

/// Adres metninin gösterimi; boşsa null (kart "Adres girilmemiş" yazar).
String? adresGosterimiDetay(String? ham) {
  final a = ham?.trim() ?? '';
  return a.isEmpty ? null : a;
}

/// Alt sabit bölüm: "Sipariş oluştur" ve (tekrarlanacak sipariş varsa) "Son siparişi tekrarla".
class MusteriDetayAlti extends StatelessWidget {
  const MusteriDetayAlti({super.key, required this.sonSiparis, required this.onSiparis, required this.onTekrar});

  final Stream<Order?> sonSiparis;
  final VoidCallback onSiparis;
  final void Function(Order son) onTekrar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: StreamBuilder<Order?>(
        stream: sonSiparis,
        builder: (context, snap) {
          final son = snap.data;
          return Row(
            children: [
              Expanded(
                child: SipButon(
                  etiket: 'Sipariş oluştur',
                  ikon: 'Plus',
                  yukseklik: 62,
                  onTap: onSiparis,
                ),
              ),
              if (son != null) ...[
                const SizedBox(width: 10),
                SipIkonButon(
                  ikon: 'Repeat',
                  etiket: 'Son siparişi tekrarla',
                  tur: SipYuvarlakTur.butter,
                  cap: 62,
                  ikonBoyut: 22,
                  onTap: () => onTekrar(son),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
