// MÜŞTERİ İŞLEMLERİ MENÜSÜ — prototip `CustMenuSheet` (dilim 5).
//
// Prototipin satırları: Bilgileri düzenle · Özel fiyat tanımla · Konumu güncelle (konum varsa) ·
// ayraç · Kara listeye al/çıkar. Uygulamanın prototipte olmayan iki işi de buraya gelir (ENVANTER
// C): Bakiye düzeltme ve Müşteriyi sil. Borç yokken kartta "Tahsilat al" çizilmediği için
// peşin/avans tahsilat da buradan açılır.
//
// Her satır kendi yetkisiyle görünür; menü hiçbir şey YAZMAZ, seçimi döndürür. İşi ekran yapar
// (salt-okunur kapısı orada).

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'kara_liste.dart';

enum MusteriMenuSecimi { duzenle, ozelFiyat, konumGuncelle, tahsilat, bakiyeDuzeltme, karaListe, sil }

/// Menünün hangi satırları göstereceği — ekran yetkiden ve müşteriden doldurur.
class MusteriMenuSecenekleri {
  const MusteriMenuSecenekleri({
    required this.ad,
    required this.karaListede,
    required this.konumVar,
    this.duzenle = false,
    this.ozelFiyat = false,
    this.tahsilat = false,
    this.bakiyeDuzeltme = false,
    this.yonetim = false,
  });

  final String ad;
  final bool karaListede;
  final bool konumVar;
  final bool duzenle;
  final bool ozelFiyat;
  final bool tahsilat;
  final bool bakiyeDuzeltme;

  /// Kara liste ve silme — `musteriYonetimi`.
  final bool yonetim;
}

Future<MusteriMenuSecimi?> musteriMenuAc(BuildContext context, MusteriMenuSecenekleri s) =>
    sipSheet<MusteriMenuSecimi>(
      context,
      baslik: s.ad,
      govde: (ctx) => _MenuGovde(s: s),
    );

class _MenuGovde extends StatelessWidget {
  const _MenuGovde({required this.s});

  final MusteriMenuSecenekleri s;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    void sec(MusteriMenuSecimi m) => Navigator.of(context).pop(m);
    final ustSatirlar = <Widget>[
      if (s.duzenle)
        _MenuSatiri(
          ikon: 'Pencil',
          etiket: 'Bilgileri düzenle',
          zemin: t.ton2,
          onTap: () => sec(MusteriMenuSecimi.duzenle),
        ),
      if (s.ozelFiyat)
        _MenuSatiri(
          ikon: 'Tag',
          etiket: 'Özel fiyat tanımla',
          zemin: t.ton2,
          onTap: () => sec(MusteriMenuSecimi.ozelFiyat),
        ),
      if (s.konumVar)
        _MenuSatiri(
          ikon: 'MapPin',
          etiket: 'Konumu güncelle',
          zemin: t.ton,
          onTap: () => sec(MusteriMenuSecimi.konumGuncelle),
        ),
      if (s.tahsilat)
        _MenuSatiri(
          ikon: 'Wallet',
          etiket: 'Tahsilat al',
          zemin: t.ton,
          onTap: () => sec(MusteriMenuSecimi.tahsilat),
        ),
      if (s.bakiyeDuzeltme)
        _MenuSatiri(
          ikon: 'Undo2',
          etiket: 'Bakiye düzeltme',
          alt: 'Yanlış kayıt düzeltme kaydıyla kapatılır',
          zemin: t.ton2,
          onTap: () => sec(MusteriMenuSecimi.bakiyeDuzeltme),
        ),
    ];
    final tehlike = <Widget>[
      if (s.yonetim) ...[
        _MenuSatiri(
          ikon: 'UserX',
          etiket: s.karaListede ? karaListedenCikarEtiketi : karaListeyeEkleEtiketi,
          alt: s.karaListede ? 'Siparişlerdeki uyarı kalkar' : 'Sipariş açarken uyarı gösterilir',
          zemin: t.danger.withValues(alpha: .10),
          renk: t.danger,
          okYok: true,
          onTap: () => sec(MusteriMenuSecimi.karaListe),
        ),
        _MenuSatiri(
          ikon: 'Trash2',
          etiket: musteriyiSilEtiketi,
          alt: 'Geçmiş kayıtlar silinmez',
          zemin: t.danger.withValues(alpha: .10),
          renk: t.danger,
          okYok: true,
          onTap: () => sec(MusteriMenuSecimi.sil),
        ),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final w in ustSatirlar) Padding(padding: const EdgeInsets.only(bottom: 4), child: w),
        if (ustSatirlar.isNotEmpty && tehlike.isNotEmpty)
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            color: t.ink.withValues(alpha: .07),
          ),
        for (final w in tehlike) Padding(padding: const EdgeInsets.only(bottom: 4), child: w),
        if (ustSatirlar.isEmpty && tehlike.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Bu müşteride yapabileceğiniz bir işlem yok',
              textAlign: TextAlign.center,
              style: SipText.metin(13.5).copyWith(color: t.muted),
            ),
          ),
      ],
    );
  }
}

class _MenuSatiri extends StatelessWidget {
  const _MenuSatiri({
    required this.ikon,
    required this.etiket,
    required this.zemin,
    required this.onTap,
    this.alt,
    this.renk,
    this.okYok = false,
  });

  final String ikon;
  final String etiket;
  final String? alt;
  final Color zemin;
  final Color? renk;
  final bool okYok;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final yazi = renk ?? t.ink;
    return SipDokun(
      onTap: onTap,
      radius: SipRadius.br3,
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      child: Row(
        children: [
          SipIkonKutu(ikon: ikon, cap: 44, radius: 16, ikonBoyut: 19, zemin: zemin, renk: yazi),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(etiket, style: SipText.metin(15, w: 700).copyWith(color: yazi)),
                if (alt != null)
                  Text(alt!, style: SipText.metin(12).copyWith(color: t.muted)),
              ],
            ),
          ),
          if (!okYok) SipIcon('ChevronRight', boyut: 17, renk: t.faint),
        ],
      ),
    );
  }
}
