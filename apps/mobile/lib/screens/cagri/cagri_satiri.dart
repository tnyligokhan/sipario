// ÇAĞRI GEÇMİŞİNİN SATIRI — prototip `CallsPage` içindeki `Row`.
//
// Sol: yön ikonu (40'lık yuvarlak). Orta: ad ya da numara, altında saat, yön ve sonuç.
// Sağ: tek eylem — geri aranmayı bekleyen cevapsızda "Geri ara", kayıtsız numarada "Kaydet",
// kayıtlı müşteride "Sipariş aç" (+). Eylem verilmemişse (yetki ya da salt-okunur kip) düğme
// hiç çizilmez; satırın kendisine dokunmak her zaman müşteriyi ya da çağrı kartını açar.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'cagri_model.dart';

String _ss(DateTime z) =>
    '${z.hour.toString().padLeft(2, '0')}:${z.minute.toString().padLeft(2, '0')}';

/// Tek arama satırı.
class AramaSatiri extends StatelessWidget {
  const AramaSatiri({
    super.key,
    required this.arama,
    this.onAc,
    this.onGeriAra,
    this.onKaydet,
    this.onSiparis,
    this.vurgulu = false,
  });

  final AramaKaydi arama;
  final ValueChanged<AramaKaydi>? onAc;
  final ValueChanged<AramaKaydi>? onGeriAra;
  final ValueChanged<AramaKaydi>? onKaydet;
  final ValueChanged<AramaKaydi>? onSiparis;

  /// "Geri aranmayı bekliyor" bölümündeki satır: hafif kırmızı zemin.
  final bool vurgulu;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final bekliyor = arama.geriAranmayiBekliyor;
    final kayitli = arama.kayitli;

    // Alt satır: kayıtlıysa "numara, sonuç", kayıtsızsa yalnız sonuç (numara üstte baskın).
    //
    // ATIF DA BU SATIRDA (kullanıcı isteği 2026-08-13): çağrıyı kim karşıladı. Alan eklenmeden
    // önceki kayıtlarda ad yoktur ve UYDURULMAZ; yanlış bir isim, bir kuryeyi yapmadığı
    // aramadan sorumlu tutar.
    final numara = sipTelefon(arama.numara);
    final sonuc = arama.sonuc ?? (arama.siparisVar ? 'Sipariş verdi' : null);
    final kim = arama.kullaniciAdi;
    final geri = arama.geriAramaZamani;
    // Geri arama bilgisi numaradan ÖNCE: satır kısaldığında kaybolmaması gereken odur.
    final alt = [
      if (geri != null) '${_ss(geri)} geri arandı',
      if (kayitli) numara,
      if (sonuc != null && sonuc.isNotEmpty) sonuc,
      if (kim != null && kim.trim().isNotEmpty) kim.trim(),
    ].join(', ');

    return SipDokun(
      onTap: onAc == null ? null : () => onAc!(arama),
      zemin: vurgulu ? t.dangerSoft : t.surface,
      radius: SipRadius.br2,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          // ÜÇ YÖN, ÜÇ FARKLI İKON (2026-08-13 saha bulgusu): ahizenin yanında yön oku var.
          // Renk de ayırır ama tek başına taşımaz; güneş altında ok her koşulda okunur.
          SipIkonKutu(
            ikon: switch (arama.tip) {
              AramaTipi.giden => SipIcons.phoneOut,
              AramaTipi.cevapsiz => SipIcons.phoneOff,
              AramaTipi.gelen => SipIcons.phoneIn,
            },
            cap: 40,
            ikonBoyut: 17,
            kalinlik: 2.2,
            zemin: switch (arama.tip) {
              AramaTipi.cevapsiz => bekliyor ? t.danger : t.dangerSoft,
              // Prototip (CallLog Row): yalnız bekleyen cevapsız renklenir, giden ve gelen aynı
              // nötr dairededir (`bg-line/.06`, mürekkep ikon); yönü ok ikonu söyler.
              AramaTipi.giden || AramaTipi.gelen => t.surface2,
            },
            renk: switch (arama.tip) {
              AramaTipi.cevapsiz => bekliyor ? SipTokens.onHero : t.danger,
              AramaTipi.giden || AramaTipi.gelen => t.ink,
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  kayitli ? (arama.ad ?? numara) : numara,
                  style: SipText.metin(15, w: 700).copyWith(color: kayitli ? t.ink : t.ink2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                // Saat ve yön sözcüğü ayrı metinlerdir, `alt`ın içine katılmaz: uzun sonuç
                // kısaldığında ilk kaybolacak şey yön olurdu.
                Row(
                  children: [
                    Text(arama.saat, style: SipText.yardimci.copyWith(color: t.muted)),
                    Text(', ', style: SipText.yardimci.copyWith(color: t.muted)),
                    Text(
                      aramaTipiSozcugu(arama.tip),
                      style: SipText.yardimci.copyWith(
                        color: bekliyor ? t.danger : t.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (alt.isNotEmpty) ...[
                      Text(', ', style: SipText.yardimci.copyWith(color: t.muted)),
                      Flexible(
                        child: Text(
                          alt,
                          style: SipText.yardimci.copyWith(color: t.muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          ..._eylem(t),
        ],
      ),
    );
  }

  List<Widget> _eylem(SipTokens t) {
    final Widget? dugme;
    if (arama.geriAranmayiBekliyor && onGeriAra != null) {
      dugme = SipButon(
        etiket: 'Geri ara',
        ikon: SipIcons.phone,
        yukseklik: SipButonBoy.kucuk,
        genisle: false,
        yatayPadding: 14,
        onTap: () => onGeriAra!(arama),
      );
    } else if (!arama.kayitli && onKaydet != null) {
      dugme = SipButon(
        etiket: 'Kaydet',
        ikon: SipIcons.userPlus,
        tur: SipButonTuru.ikincil,
        yukseklik: SipButonBoy.kucuk,
        genisle: false,
        yatayPadding: 14,
        onTap: () => onKaydet!(arama),
      );
    } else if (arama.kayitli && onSiparis != null) {
      dugme = SipIkonButon(
        ikon: SipIcons.plus,
        cap: 40,
        tur: SipYuvarlakTur.hayalet,
        etiket: '${arama.ad ?? 'Müşteri'} için sipariş aç',
        onTap: () => onSiparis!(arama),
      );
    } else {
      dugme = null;
    }
    if (dugme == null) return const [];
    return [const SizedBox(width: 10), dugme];
  }
}
