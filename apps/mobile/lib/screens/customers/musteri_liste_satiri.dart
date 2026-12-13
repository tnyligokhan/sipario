// MÜŞTERİ LİSTESİ SATIRI — prototip `CustomersScreen` içindeki `Row` (2026-12-10).
//
// Avatar yok (D.27). Solda ad (kara liste ve gönderilmemiş işaretleriyle), müşteri no + telefon,
// adres + ilçe; sağda borç (yalnız sıfırdan büyükse), son siparişin anı ve konumsuz işareti.
// Satırlar tek bir beyaz kartın içinde ince çizgiyle ayrılır; kartı liste ekranı çizer.

import 'package:flutter/material.dart';

import '../../data/tr_gun.dart' show trGunu;
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../isletme/gun_kapatma_sheet.dart' show gunSaatBicimi;

import '../../repo/team.dart' show telefonMaskele;
import 'customer_list_screen.dart' show CustomerRow;
import 'customer_widgets.dart' show adresGosterimi;
import 'kara_liste.dart';

/// Son sipariş anının kısa gösterimi: "Bugün 12:40", "Dün 09:05", daha eskisi "12.11".
String sonSiparisEtiketi(String iso, {DateTime? simdi}) {
  final bugun = trGunu(simdi ?? DateTime.now());
  final metin = gunSaatBicimi(iso, bugun: bugun);
  if (metin.startsWith('Bugün') || metin.startsWith('Dün')) return metin;
  final bosluk = metin.indexOf(' ');
  return bosluk < 0 ? metin : metin.substring(0, bosluk);
}

/// Adres satırı: "adres, ilçe"; adres yoksa null.
String? adresVeIlce(String? adres, String? ilce) {
  final a = adresGosterimi(adres);
  if (a == null) return null;
  final i = ilce?.trim() ?? '';
  return i.isEmpty ? a : '$a, $i';
}

class MusteriListeSatiri extends StatelessWidget {
  const MusteriListeSatiri({
    super.key,
    required this.satir,
    required this.onAc,
    this.maskeli = false,
    this.ilk = false,
    this.son = false,
  });

  final CustomerRow satir;
  final VoidCallback onAc;
  final bool maskeli;

  /// Kartın ilk/son satırı mı? Basılı zemin kartın köşesini taşmasın diye köşeyi alır.
  final bool ilk;
  final bool son;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final c = satir.customer;
    final adres = satir.adres;
    final konumVar = adres?.lat != null && adres?.lng != null;
    final adresMetni = adresVeIlce(adres?.addressText, adres?.region);
    final telefon = satir.phone == null
        ? null
        : (maskeli ? telefonMaskele(satir.phone!) : sipTelefon(satir.phone!));
    final sonSiparis = satir.sonSiparis;
    final kose = Radius.circular(SipRadius.r24);

    return SipDokun(
      onTap: onAc,
      zemin: Colors.transparent,
      basiliZemin: t.bg,
      radius: BorderRadius.vertical(
        top: ilk ? kose : Radius.zero,
        bottom: son ? kose : Radius.zero,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(15.5, w: 700).copyWith(color: t.ink),
                      ),
                    ),
                    if (karaListede(c)) ...[
                      const SizedBox(width: 6),
                      Semantics(
                        label: karaListeRozeti,
                        child: SipIcon('UserX', boyut: 14, renk: t.danger),
                      ),
                    ],
                    if (c.code == null) ...[
                      const SizedBox(width: 6),
                      Semantics(
                        label: 'Henüz gönderilmedi',
                        child: SipIcon('CloudOff', boyut: 14, renk: t.danger),
                      ),
                    ],
                  ],
                ),
                if (c.code != null || telefon != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (c.code != null) ...[
                        Text('#${c.code}', style: SipText.tutar(13, w: 700).copyWith(color: t.faint)),
                        const SizedBox(width: 8),
                      ],
                      if (telefon != null)
                        Flexible(
                          child: Text(
                            telefon,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SipText.tutar(13, w: 600).copyWith(color: t.ink),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  adresMetni ?? 'Adres girilmemiş',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(12.5).copyWith(color: t.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (c.balanceKurus > 0)
                Text(sipPara(c.balanceKurus),
                    style: SipText.tutar(14, w: 800).copyWith(color: t.danger)),
              if (sonSiparis != null) ...[
                if (c.balanceKurus > 0) const SizedBox(height: 4),
                Text(sonSiparisEtiketi(sonSiparis),
                    style: SipText.tutar(11.5, w: 600).copyWith(color: t.faint)),
              ],
              if (!konumVar) ...[
                if (c.balanceKurus > 0 || sonSiparis != null) const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SipIcon('MapPinOff', boyut: 12, renk: t.faint),
                    const SizedBox(width: 4),
                    Text('Konumsuz', style: SipText.metin(11.5, w: 600).copyWith(color: t.faint)),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
