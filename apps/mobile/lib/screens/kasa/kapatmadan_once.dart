// KAPATMADAN ÖNCE ve KURYELER — prototip `KasaScreen` kontrol listesi ve "Kuryeler" bölümü
// (Kasa yeniden tasarımı, 2026-12-12).
//
// D.31: açık sipariş ve yarım kalmış kurye devri KAPATMAYI ENGELLER (kod kuralı kalır). Alt
// başlık bunu doğru söyler; hiçbir kurye devretmediyse kuryedeki nakit kapanışta ayrıca
// gösterilir (prototip cümlesi). D.34: "Hepsini aldım" kuryenin sayımlı devrini açar.

import 'package:flutter/material.dart';

import 'kasa_verisi.dart' show KuryeKasaDurumu;
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'kurye_karti.dart';

/// Bölüm başlığı (prototip `KHead`).
class KasaBolumBasligi extends StatelessWidget {
  const KasaBolumBasligi({super.key, required this.baslik, this.alt, this.sag});

  final String baslik;
  final String? alt;
  final Widget? sag;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: SipText.metin(19, w: 800).copyWith(letterSpacing: -.4)),
                if (alt != null) ...[
                  const SizedBox(height: 2),
                  Text(alt!, style: SipText.metin(12.5).copyWith(color: t.muted)),
                ],
              ],
            ),
          ),
          ?sag,
        ],
      ),
    );
  }
}

/// Kontrol listesi, ilerleme çubuğu ve kurye kartları.
class KapatmadanOnce extends StatelessWidget {
  const KapatmadanOnce({
    super.key,
    required this.acikSiparis,
    required this.kuryeler,
    this.kuryeEngeli = false,
    this.onAcikSiparisler,
    this.onBirKismi,
    this.onHepsi,
    this.onAyrinti,
  });

  final int acikSiparis;
  final List<KuryeKartVerisi> kuryeler;

  /// Bir kısım kurye devretmiş, diğerleri devretmemiş: gün kapanmaz (D.31).
  final bool kuryeEngeli;

  final VoidCallback? onAcikSiparisler;

  /// null → kurye kartında devir düğmeleri çizilmez (yetkisiz görünüm).
  final void Function(KuryeKasaDurumu)? onBirKismi;
  final void Function(KuryeKasaDurumu)? onHepsi;
  final void Function(KuryeKartVerisi)? onAyrinti;

  /// Listedeki madde sayısı ve tamamlananlar — kart düğmesindeki "N konu açık" da bundan.
  static (int tamam, int toplam) ilerleme(int acikSiparis, List<KuryeKartVerisi> kuryeler) {
    final maddeler = [acikSiparis == 0, for (final k in kuryeler) if (k.nakitVar) k.tamam];
    return (maddeler.where((m) => m).length, maddeler.length);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final (tamam, toplam) = ilerleme(acikSiparis, kuryeler);
    var no = 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        KasaBolumBasligi(
          baslik: 'Kapatmadan önce',
          alt: tamam == toplam
              ? 'Her şey hazır, gün temiz kapanır'
              : acikSiparis > 0
                  ? 'Açık siparişler kapanmadan gün kapanmaz'
                  : kuryeEngeli
                      ? 'Kuryelerin hesabı kapanmadan gün kapanmaz'
                      : 'Kuryedeki nakit kapanışta ayrıca gösterilir',
          sag: Text('$tamam/$toplam', style: SipText.tutar(13, w: 800)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            spacing: 6,
            children: [
              for (var i = 0; i < toplam; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < tamam ? t.ink : t.ink.withValues(alpha: .1),
                      borderRadius: SipRadius.brHap,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SipKart(
          radius: SipRadius.br24,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: acikSiparis == 0 ? t.ok.withValues(alpha: .12) : t.butter,
                      shape: BoxShape.circle,
                    ),
                    child: acikSiparis == 0
                        ? SipIcon('Check', boyut: 17, kalinlik: 2.8, renk: t.ok)
                        : Text('1', style: SipText.tutar(14, w: 800).copyWith(color: t.butterInk)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          acikSiparis > 0
                              ? '$acikSiparis sipariş hâlâ açık'
                              : 'Bütün siparişler kapandı',
                          style: SipText.metin(15, w: 700),
                        ),
                        Text(
                          acikSiparis > 0
                              ? 'Teslim edin ya da iptal edin, gün ancak sonra kapanır'
                              : 'Hepsi teslim edildi ya da iptal oldu',
                          style: SipText.metin(12.5).copyWith(color: t.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (acikSiparis > 0 && onAcikSiparisler != null)
                SipButon(
                  etiket: 'Açık siparişleri gör',
                  ikon: 'ClipboardList',
                  tur: SipButonTuru.ikincil,
                  yukseklik: SipButonBoy.orta,
                  onTap: onAcikSiparisler,
                ),
            ],
          ),
        ),
        for (final k in kuryeler)
          KuryeKarti(
            veri: k,
            canli: true,
            no: k.nakitVar ? ++no : null,
            onBirKismi: onBirKismi == null || k.durum == null ? null : () => onBirKismi!(k.durum!),
            onHepsi: onHepsi == null || k.durum == null ? null : () => onHepsi!(k.durum!),
            onAyrinti: onAyrinti == null ? null : () => onAyrinti!(k),
          ),
      ],
    );
  }
}

/// "Kuryeler" bölümü — geçmiş gün, kapanmış gün ve "Elemanlar" kapsamı.
class KuryelerBolumu extends StatelessWidget {
  const KuryelerBolumu({
    super.key,
    required this.kuryeler,
    required this.kapali,
    required this.canli,
    this.onBirKismi,
    this.onHepsi,
    this.onAyrinti,
  });

  final List<KuryeKartVerisi> kuryeler;
  final bool kapali;
  final bool canli;
  final void Function(KuryeKasaDurumu)? onBirKismi;
  final void Function(KuryeKasaDurumu)? onHepsi;
  final void Function(KuryeKartVerisi)? onAyrinti;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        KasaBolumBasligi(
          baslik: 'Kuryeler',
          alt: kapali ? 'Nakit sayılıp hesaplar kapatıldı' : 'Kuryelerin günü ve ellerindeki nakit',
        ),
        for (final k in kuryeler)
          KuryeKarti(
            veri: k,
            canli: canli,
            onBirKismi: onBirKismi == null || k.durum == null ? null : () => onBirKismi!(k.durum!),
            onHepsi: onHepsi == null || k.durum == null ? null : () => onHepsi!(k.durum!),
            onAyrinti: onAyrinti == null ? null : () => onAyrinti!(k),
          ),
      ],
    );
  }
}
