// KAPATMADAN ÖNCE — prototip `KasaScreen` kontrol listesi (dilim 6, B.6).
//
// D.31: açık sipariş ve yarım kalmış kurye devri KAPATMAYI ENGELLER (kod kuralı kalır). Liste
// bunları engel olarak gösterir; prototipin "açık kalanlar kapatmayı engellemez" cümlesi
// TAŞINMADI. D.34: "Hepsini aldım" bir aç/kapa anahtarı değildir, kuryenin sayımlı devrini
// (hesap kapanışı) açar; geri alma kapanış kaydından, yönetici parolasıyla yapılır.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'kasa_verisi.dart';

/// Kontrol listesi ve ilerleme çubuğu.
class KapatmadanOnce extends StatelessWidget {
  const KapatmadanOnce({
    super.key,
    required this.acikSiparis,
    required this.kuryeler,
    required this.giderAdet,
    required this.giderKurus,
    this.onAcikSiparisler,
    this.onBirKismi,
    this.onHepsi,
    this.onGiderEkle,
  });

  final int acikSiparis;
  final List<KuryeKasaDurumu> kuryeler;
  final int giderAdet;
  final int giderKurus;

  final VoidCallback? onAcikSiparisler;

  /// null → kurye satırında devir düğmeleri çizilmez (yetkisiz görünüm).
  final void Function(KuryeKasaDurumu)? onBirKismi;
  final void Function(KuryeKasaDurumu)? onHepsi;
  final VoidCallback? onGiderEkle;

  /// Listedeki madde sayısı ve tamamlananlar — kart düğmesindeki "N konu açık" da bundan.
  static (int tamam, int toplam) ilerleme(int acikSiparis, List<KuryeKasaDurumu> kuryeler) {
    final maddeler = [acikSiparis == 0, for (final k in kuryeler) if (k.nakitVar) k.tamam];
    return (maddeler.where((m) => m).length, maddeler.length);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final (tamam, toplam) = ilerleme(acikSiparis, kuryeler);
    var no = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kapatmadan önce',
                        style: SipText.metin(19, w: 800).copyWith(letterSpacing: -.4)),
                    const SizedBox(height: 2),
                    Text(
                      tamam == toplam
                          ? 'Her şey hazır, gün temiz kapanır'
                          : 'Bunlar tamamlanmadan gün kapanmaz',
                      style: SipText.metin(12.5).copyWith(color: t.muted),
                    ),
                  ],
                ),
              ),
              Text('$tamam/$toplam', style: SipText.tutar(13, w: 800)),
            ],
          ),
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
        _Madde(
          no: ++no,
          tamam: acikSiparis == 0,
          baslik: acikSiparis > 0 ? '$acikSiparis sipariş hâlâ açık' : 'Bütün siparişler kapandı',
          alt: acikSiparis > 0
              ? 'Teslim edin ya da iptal edin, gün ancak sonra kapanır'
              : 'Hepsi teslim edildi ya da iptal oldu',
          altEylem: acikSiparis > 0 && onAcikSiparisler != null
              ? SipButon(
                  etiket: 'Açık siparişleri gör',
                  ikon: 'ClipboardList',
                  tur: SipButonTuru.ikincil,
                  yukseklik: 48,
                  onTap: onAcikSiparisler,
                )
              : null,
        ),
        // Nakit taşıyan kuryeler (madde) önce, nakitsizler (bilgi satırı) sonra — prototip sırası.
        for (final k in kuryeler.where((k) => k.nakitVar))
          _KuryeMaddesi(
            no: ++no,
            kurye: k,
            onBirKismi: onBirKismi == null ? null : () => onBirKismi!(k),
            onHepsi: onHepsi == null ? null : () => onHepsi!(k),
          ),
        for (final k in kuryeler.where((k) => !k.nakitVar)) _NakitsizKurye(kurye: k),
        _GiderSatiri(adet: giderAdet, kurus: giderKurus, onEkle: onGiderEkle),
      ],
    );
  }
}

class _Rozet extends StatelessWidget {
  const _Rozet({required this.tamam, required this.no});

  final bool tamam;
  final int no;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tamam ? t.ok.withValues(alpha: .12) : t.butter,
        shape: BoxShape.circle,
      ),
      child: tamam
          ? SipIcon('Check', boyut: 17, kalinlik: 2.8, renk: t.ok)
          : Text('$no', style: SipText.tutar(14, w: 800).copyWith(color: t.butterInk)),
    );
  }
}

class _Madde extends StatelessWidget {
  const _Madde({
    required this.no,
    required this.tamam,
    required this.baslik,
    required this.alt,
    this.sag,
    this.ek,
    this.altEylem,
  });

  final int no;
  final bool tamam;
  final String baslik;
  final String alt;
  final Widget? sag;
  final Widget? ek;
  final Widget? altEylem;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipKart(
      radius: SipRadius.br24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              _Rozet(tamam: tamam, no: no),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(baslik, style: SipText.metin(15, w: 700)),
                    Text(alt, style: SipText.tutar(12.5).copyWith(color: t.muted)),
                  ],
                ),
              ),
              ?sag,
            ],
          ),
          ?ek,
          ?altEylem,
        ],
      ),
    );
  }
}

class _KuryeMaddesi extends StatelessWidget {
  const _KuryeMaddesi({
    required this.no,
    required this.kurye,
    this.onBirKismi,
    this.onHepsi,
  });

  final int no;
  final KuryeKasaDurumu kurye;
  final VoidCallback? onBirKismi;
  final VoidCallback? onHepsi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final k = kurye;
    final ad = k.kisaAd;
    final baslik = k.kapandi
        ? '$ad nakdi teslim etti'
        : k.kalan > 0
            ? '$ad nakdi getirecek'
            : '$ad nakdin hepsini verdi';
    Widget satir(String etiket, String deger) => Row(
          children: [
            Expanded(child: Text(etiket, style: TextStyle(color: t.muted))),
            Text(deger, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        );
    return _Madde(
      no: no,
      tamam: k.tamam,
      baslik: baslik,
      alt: '${k.teslim} teslim',
      sag: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(k.kapandi ? 'Alınan' : 'Kuryede',
              style: SipText.metin(11.5, w: 600).copyWith(color: t.muted)),
          Text(sipPara(k.kapandi ? k.alinan : k.kalan),
              style: SipText.tutar(18, w: 800).copyWith(height: 1.25)),
        ],
      ),
      ek: k.alinan != 0 || k.harcanan != 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.br14),
              child: DefaultTextStyle.merge(
                style: SipText.tutar(12.5),
                child: Column(
                  spacing: 4,
                  children: [
                    satir('Nakit teslimler', sipPara(k.toplanan)),
                    if (k.alinan != 0) satir('Ara tahsilatla alınan', '−${sipPara(k.alinan)}'),
                    if (k.harcanan != 0) satir('Saha gideri', '−${sipPara(k.harcanan)}'),
                  ],
                ),
              ),
            )
          : null,
      altEylem: !k.kapandi && k.kalan > 0 && (onBirKismi != null || onHepsi != null)
          ? Row(
              spacing: 8,
              children: [
                if (onBirKismi != null)
                  Expanded(
                    child: SipButon(
                      etiket: 'Bir kısmını al',
                      ikon: 'HandCoins',
                      tur: SipButonTuru.ikincil,
                      yukseklik: 48,
                      onTap: onBirKismi,
                    ),
                  ),
                if (onHepsi != null)
                  Expanded(
                    child: SipButon(
                      etiket: 'Hepsini aldım',
                      ikon: 'Check',
                      yukseklik: 48,
                      onTap: onHepsi,
                    ),
                  ),
              ],
            )
          : null,
    );
  }
}

class _NakitsizKurye extends StatelessWidget {
  const _NakitsizKurye({required this.kurye});

  final KuryeKasaDurumu kurye;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: t.ink.withValues(alpha: .04),
        borderRadius: SipRadius.br20,
      ),
      child: Row(
        children: [
          SipIcon('Moped', boyut: 16, renk: t.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text('${kurye.kisaAd} nakit taşımıyor',
                style: SipText.metin(13.5, w: 600).copyWith(color: t.muted)),
          ),
          Text('${kurye.teslim} teslim', style: SipText.tutar(12.5).copyWith(color: t.faint)),
        ],
      ),
    );
  }
}

class _GiderSatiri extends StatelessWidget {
  const _GiderSatiri({required this.adet, required this.kurus, this.onEkle});

  final int adet;
  final int kurus;
  final VoidCallback? onEkle;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onEkle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: t.ink.withValues(alpha: .04),
          borderRadius: SipRadius.br20,
        ),
        child: Row(
          children: [
            SipIcon('ReceiptTurkishLira', boyut: 16, renk: t.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                adet > 0 ? '$adet gider girildi · ${sipPara(kurus)}' : 'Bugün gider girilmedi',
                style: SipText.tutar(13.5, w: 600).copyWith(color: t.muted),
              ),
            ),
            if (onEkle != null) ...[
              const SipIcon('Plus', boyut: 14),
              const SizedBox(width: 4),
              Text('Gider ekle', style: SipText.metin(12.5, w: 700)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Geçmiş günün "Kurye devri" listesi (prototip `ArchiveView`): teslim sayısı, nakit, durum.
class KuryeDevriListesi extends StatelessWidget {
  const KuryeDevriListesi({super.key, required this.devirler});

  final List<KuryeGunDevri> devirler;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipKart(
      radius: const BorderRadius.all(Radius.circular(30)),
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          for (final d in devirler)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.kurye.name, style: SipText.metin(14.5, w: 700)),
                        Text('${d.teslim} teslim',
                            style: SipText.tutar(12.5).copyWith(color: t.muted)),
                      ],
                    ),
                  ),
                  Text(sipPara(d.nakitKurus), style: SipText.tutar(15, w: 800)),
                  const SizedBox(width: 12),
                  d.alindi
                      ? SipPil(
                          etiket: 'Alındı',
                          ikon: 'Check',
                          renk: t.ok,
                          zemin: t.ok.withValues(alpha: .12),
                        )
                      : SipPil(
                          etiket: 'Bekliyor',
                          renk: t.danger,
                          zemin: t.danger.withValues(alpha: .1),
                        ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
