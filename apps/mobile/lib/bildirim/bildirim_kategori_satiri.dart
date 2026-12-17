// BİLDİRİM TERCİHLERİNİN GRUPLARI ve satırı (dilim 8, prototip `NotifSettingsPage`).
//
// Kategoriler üç başlık altında durur: Siparişler · Kasa ve gün · Sistem. Satır ikonsuzdur,
// yalnız yöneticiye gelen kategoride "Yönetici" rozeti taşır (kurye o satırı hiç görmez).

import 'package:flutter/material.dart';

import '../theme/components/atoms.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'bildirim_sozlesmesi.dart';

/// Ekrandaki sıra. Her kategori TAM BİR KEZ geçer (`bildirim_gruplari_test` kilitler).
const List<(String, List<BildirimKategori>)> kBildirimGruplari = [
  (
    'Siparişler',
    [
      BildirimKategori.siparisTeslim,
      BildirimKategori.siparisIptalOnayi,
      BildirimKategori.siparisIptal,
      BildirimKategori.siparisAtandi,
    ]
  ),
  (
    'Kasa ve gün',
    [
      BildirimKategori.kasaDevri,
      BildirimKategori.giderOnayi,
      BildirimKategori.gunSonuOzeti,
      BildirimKategori.gunKapanisHatirlatma,
      BildirimKategori.kullanimHakki,
    ]
  ),
  (
    'Sistem',
    [
      BildirimKategori.sistem,
      BildirimKategori.guncellemeVar,
      BildirimKategori.yeniCihaz,
    ]
  ),
];

class BildirimKategoriSatiri extends StatelessWidget {
  const BildirimKategoriSatiri({
    super.key,
    required this.kategori,
    required this.acik,
    required this.altBaslik,
    required this.onTap,
  });

  final BildirimKategori kategori;
  final bool acik;
  final String altBaslik;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      radius: const BorderRadius.all(Radius.circular(20)),
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(kategori.ad, style: SipText.metin(15, w: 700).copyWith(color: t.ink)),
                if (kategori.yalnizYonetici)
                  Container(
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: t.surface2,
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text('Yönetici',
                          style: SipText.metin(10.5, w: 700).copyWith(color: t.muted)),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Text(altBaslik,
                  style: SipText.metin(12.5, w: 500, h: 1.35).copyWith(color: t.muted)),
            ),
          ]),
        ),
        const SizedBox(width: 12),
        SipKnob(acik: acik),
      ]),
    );
  }
}
