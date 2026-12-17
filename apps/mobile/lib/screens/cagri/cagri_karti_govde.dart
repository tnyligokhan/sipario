// Çağrı kartının DÜĞMELERİ — prototip `CallScreen`.
//
// Kayıtlı müşteri:
//   - açık siparişi varsa: "Siparişi gör" (siyah) + "Müşteri kartı"
//   - her zamanki siparişi varsa: "Aynısını gönder ₺X" (56 px siyah), altında "Farklı sipariş"
//     + "Müşteri kartı"
//   - ikisi de yoksa: "Sipariş aç" (siyah) + "Müşteri kartı"
// Kayıtsız numara: "Sipariş aç ve kaydet" (56 px siyah), "Yalnız müşteri olarak kaydet",
// "Kişisel numara, bir daha gösterme" (yalnız patron).
//
// Bir eylemin geri çağrısı null ise o düğme çizilmez (yetki kabukta). Siyahın yokluğunda bir
// sonraki düğme siyaha geçer: kartta her zaman tek ana eylem görünür.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'cagri_model.dart';

class CagriEylemler extends StatelessWidget {
  const CagriEylemler({
    super.key,
    required this.kisi,
    this.acikSiparisVar = false,
    this.tekrarToplamKurus,
    this.onTekrar,
    this.onSiparis,
    this.onDefter,
    this.onSiparisGor,
    this.onYeniSiparis,
    this.onKaydet,
    this.onMuaf,
  });

  final CagriKisi kisi;
  final bool acikSiparisVar;

  /// Her zamanki siparişin tutarı; null ise "Aynısını gönder" çizilmez.
  final int? tekrarToplamKurus;
  final VoidCallback? onTekrar;
  final VoidCallback? onSiparis;

  /// "Müşteri kartı": müşterinin sayfası (eylem adı geçmişten `defter` kaldı).
  final VoidCallback? onDefter;
  final VoidCallback? onSiparisGor;

  /// Kayıtsız numara: "Sipariş aç ve kaydet".
  final VoidCallback? onYeniSiparis;
  final VoidCallback? onKaydet;
  final VoidCallback? onMuaf;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: kisi.kayitli ? _kayitli(context) : _kayitsiz(context),
    );
  }

  List<Widget> _kayitli(BuildContext context) {
    final musteri = onDefter == null
        ? null
        : SipButon(etiket: 'Müşteri kartı', ikon: 'IdCard', tur: SipButonTuru.ikincil, onTap: onDefter);

    if (acikSiparisVar && onSiparisGor != null) {
      return [_ikili(SipButon(etiket: 'Siparişi gör', ikon: 'ReceiptText', onTap: onSiparisGor), musteri)];
    }

    final tekrar = !acikSiparisVar && tekrarToplamKurus != null && onTekrar != null;
    final siparis = onSiparis == null
        ? null
        : SipButon(
            etiket: tekrar ? 'Farklı sipariş' : 'Sipariş aç',
            ikon: 'ClipboardPlus',
            tur: tekrar ? SipButonTuru.ikincil : SipButonTuru.birincil,
            onTap: onSiparis,
          );
    return [
      if (tekrar) ...[
        CagriAynisiniGonder(toplamKurus: tekrarToplamKurus!, onTap: onTekrar),
        const SizedBox(height: 8),
      ],
      _ikili(siparis, musteri),
    ];
  }

  /// Yan yana iki düğme; biri yoksa öteki satırı doldurur.
  Widget _ikili(Widget? sol, Widget? sag) => Row(
        children: [
          if (sol != null) Expanded(child: sol),
          if (sol != null && sag != null) const SizedBox(width: 8),
          if (sag != null) Expanded(child: sag),
        ],
      );

  List<Widget> _kayitsiz(BuildContext context) {
    final t = context.sip;
    return [
      if (onYeniSiparis != null) ...[
        SipButon(
          etiket: 'Sipariş aç ve kaydet',
          ikon: 'ClipboardPlus',
          yukseklik: SipButonBoy.buyuk,
          onTap: onYeniSiparis,
        ),
        const SizedBox(height: 8),
      ],
      if (onKaydet != null)
        SipButon(
          etiket: 'Yalnız müşteri olarak kaydet',
          ikon: 'UserPlus',
          tur: onYeniSiparis == null ? SipButonTuru.birincil : SipButonTuru.ikincil,
          onTap: onKaydet,
        ),
      if (onMuaf != null)
        SipDokun(
          onTap: onMuaf,
          radius: SipRadius.brHap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                'Kişisel numara, bir daha gösterme',
                style: SipText.metin(13, w: 600).copyWith(color: t.muted),
              ),
            ),
          ),
        ),
    ];
  }
}

/// "Aynısını gönder" — 56 px siyah hap; solda eylem, sağda tutar ve tereyağı daire içinde
/// tekrar ikonu (prototip `h-14 bg-ink pl-5 pr-2`, daire `w-10 bg-butter`).
class CagriAynisiniGonder extends StatelessWidget {
  const CagriAynisiniGonder({super.key, required this.toplamKurus, this.onTap});

  final int toplamKurus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      button: true,
      label: 'Aynısını gönder',
      excludeSemantics: true,
      child: SipDokun(
        onTap: onTap,
        zemin: t.accent,
        basiliZemin: t.hero2,
        radius: SipRadius.brHap,
        olcekle: true,
        basiliOlcek: SipHareket.basmaOlcek,
        child: SizedBox(
          height: SipButonBoy.buyuk,
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text('Aynısını gönder',
                      style: SipText.metin(15.5, w: 700).copyWith(color: t.accentInk)),
                ),
                Text(sipPara(toplamKurus),
                    style: SipText.tutar(14.5, w: 800).copyWith(color: t.accentInk)),
                const SizedBox(width: 12),
                Container(
                  width: 40,
                  height: 40,
                  // Koyu temada düğmenin kendisi tereyağıdır; daire o zaman mürekkebe döner.
                  decoration: BoxDecoration(
                    color: t.koyu ? t.butterInk : t.butter,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SipIcon('Repeat',
                        boyut: 18, kalinlik: 2.4, renk: t.koyu ? t.butter : t.butterInk),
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
