// KASA HAREKETLERİ — prototip `MOVE` / `moveRows` / `MoveSheet` (Kasa yeniden tasarımı,
// 2026-12-12).
//
// Kasanın her para kalemi (nakit teslimler, borç tahsilatları, giderler, kuryelerdeki nakit,
// ara tahsilatlar, kart, havale, veresiye) AYNI satır tipiyle dökülür ve hero kutuları, "Para
// hareketleri" satırları ve "Kasaya girmez" kutuları aynı dökümü açar.
//
// ══ YENİ SORGU YOK ══════════════════════════════════════════════════════════════════════════
// Satırlar ekranın zaten okuduğu veriden kurulur (`KasaEk` + `GunSonuGorunumu`): tahsilatlar
// kasa rakamlarıyla AYNI `tahsilatDetaylari` sorgusundan, giderler `gunGiderleri`nden. Döküm
// için ayrıca sorgu atılsaydı açılan listenin toplamı satırdaki rakamdan ayrışabilirdi.

import 'package:flutter/material.dart';

import '../../data/tr_gun.dart' show kTrOffset;
import '../../repo/cash_handover_repository.dart';
import '../../repo/day_end_repository.dart';
import '../../repo/gider_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../isletme/gun_gider_bolumu.dart' show giderIkonu;
import '../isletme/gun_sonu_ozet.dart';
import 'kasa_verisi.dart';

/// Kasanın para kalemleri (prototip `MOVE`).
enum KasaHareketTuru {
  teslim('Nakit teslimler', 'Banknote'),
  tahsilat('Borç tahsilatları', 'ArrowDownLeft'),
  gider('Giderler', 'ReceiptTurkishLira'),
  kurye('Kuryelerdeki nakit', 'Moped'),
  ara('Ara tahsilatlar', 'HandCoins'),
  kart('Kartla ödenenler', 'CreditCard'),
  havale('Havaleyle ödenenler', 'Landmark'),
  veresiye('Veresiyeye yazılanlar', 'NotebookPen');

  const KasaHareketTuru(this.baslik, this.ikon);

  final String baslik;
  final String ikon;
}

/// Bir ISO damganın TR saati ("14:05").
String kasaSaat(String iso) {
  final an = DateTime.tryParse(iso);
  if (an == null) return '';
  final tr = an.toUtc().add(kTrOffset);
  return '${tr.hour.toString().padLeft(2, '0')}:${tr.minute.toString().padLeft(2, '0')}';
}

/// Dökümün tek satırı (prototip `KRow` verisi).
class KasaHareketi {
  const KasaHareketi({
    required this.id,
    required this.baslik,
    required this.alt,
    required this.kurus,
    this.eksi = false,
    this.ikon,
    this.etiket,
    this.onTap,
    this.iptal = false,
    this.sagIkon,
  });

  final String id;
  final String baslik;
  final String alt;
  final int kurus;

  /// Kasadan çıkan kalem ("−₺X" yazılır).
  final bool eksi;
  final String? ikon;

  /// Satırın yanındaki küçük rozet ("Borç tahsilatı", "Elle borç").
  final String? etiket;

  /// Dokunulunca ne olacağı (gider ayrıntısı, ara tahsilat iptali); null = salt okunur.
  final VoidCallback? onTap;

  /// İptal edilmiş kalem: dökümde üstü çizili KALIR (kanıt), toplama ve sayıya girmez
  /// (kullanıcı kararı 2026-08-13 — iptal silme değildir).
  final bool iptal;

  /// Ok yerine çizilecek işaret: ara tahsilatta dokunuş döküm değil DÜZELTME açar (Ban).
  final String? sagIkon;
}

/// Seçili gün ve kapsamın bütün kalemleri. Ekran bir kez kurar; satırlar, toplamlar ve
/// sayılar aynı listeden çıkar.
class KasaHareketleri {
  KasaHareketleri({
    required this.ek,
    required this.gorunum,
    this.onGider,
    this.onAraTahsilat,
  });

  final KasaEk ek;
  final GunSonuGorunumu gorunum;

  /// Gider satırına dokunuş (ayrıntı penceresi); null = salt okunur.
  final void Function(GiderSatiri)? onGider;

  /// Ara tahsilat satırına dokunuş (iptal); null = salt okunur.
  final void Function(AraTahsilatKaydi)? onAraTahsilat;

  late final Map<KasaHareketTuru, List<KasaHareketi>> _satirlar = {
    for (final t in KasaHareketTuru.values) t: _kur(t),
  };

  List<KasaHareketi> satirlar(KasaHareketTuru tur) => _satirlar[tur]!;

  int adet(KasaHareketTuru tur) => satirlar(tur).where((s) => !s.iptal).length;

  int toplam(KasaHareketTuru tur) =>
      satirlar(tur).fold(0, (a, s) => s.iptal ? a : a + s.kurus);

  /// Ara tahsilatın farkı. Ara tahsilat bir mutabakat DEĞİLDİR: arıza dili ("eksik") yok, fark
  /// sıfırsa hiçbir şey yazılmaz (farksız tahsilat çoğunluktur), fazla alındıysa yön değişir —
  /// ters yönlü kelime ters yönlü rakama yapıştırılmaz.
  static String? _araFarki(AraTahsilatKaydi a) {
    final fark = a.expectedCashKurus - a.countedCashKurus;
    if (fark > 0) return 'Kuryede kalan ${sipPara(fark)}';
    if (fark < 0) return 'Beklenenden fazla ${sipPara(-fark)}';
    return null;
  }

  static bool _teslimKaynagi(TahsilatKaynagi k) =>
      k == TahsilatKaynagi.gununSiparisi || k == TahsilatKaynagi.duzeltme;

  KasaHareketi _tahsilat(TahsilatSatiri s, int i, {String? ek}) => KasaHareketi(
        id: '${s.orderId ?? 't'}-$i',
        baslik: s.musteriAd,
        // Adres kalır (kullanıcı isteği 2026-08-11: döküm müşteri, adres ve tutarı söyler).
        alt: [kasaSaat(s.occurredAt), if ((s.adres ?? '').trim().isNotEmpty) s.adres!.trim(), ?ek]
            .join(' · '),
        kurus: s.kurus,
        etiket: s.kaynak.etiket,
      );

  List<KasaHareketi> _kur(KasaHareketTuru tur) {
    final ts = ek.tahsilatlar;
    switch (tur) {
      case KasaHareketTuru.teslim:
        return [
          for (final (i, s) in ts.indexed)
            if (s.odemeTuru == 'nakit' && _teslimKaynagi(s.kaynak)) _tahsilat(s, i),
        ];
      case KasaHareketTuru.tahsilat:
        return [
          for (final (i, s) in ts.indexed)
            if (s.odemeTuru == 'nakit' && !_teslimKaynagi(s.kaynak)) _tahsilat(s, i, ek: 'elden'),
        ];
      case KasaHareketTuru.kart:
      case KasaHareketTuru.havale:
        return [
          for (final (i, s) in ts.indexed)
            if (s.odemeTuru == tur.name) _tahsilat(s, i),
        ];
      case KasaHareketTuru.gider:
        return [
          for (final g in ek.giderler)
              KasaHareketi(
                id: g.id,
                iptal: g.iptalEdildi,
                ikon: giderIkonu(g.kategori ?? g.aciklama),
                baslik: g.aciklama ?? g.kategori ?? 'Gider',
                alt: [
                  if (g.aciklama != null && g.kategori != null) g.kategori!,
                  kasaSaat(g.occurredAt),
                  g.harcayanAd,
                  if (!g.gonderildi) 'cihazda',
                  if (g.onayBekliyor) 'onay bekliyor',
                  if (g.iptalEdildi) 'iptal edildi',
                ].join(' · '),
                kurus: g.kurus,
                eksi: true,
                onTap: onGider == null || g.iptalEdildi ? null : () => onGider!(g),
              ),
        ];
      case KasaHareketTuru.kurye:
        return [
          for (final k in ek.kuryeler)
            if (!k.kapandi && k.kalan > 0)
              KasaHareketi(
                id: k.kurye.id,
                ikon: 'Moped',
                baslik: k.kurye.name,
                alt: '${k.teslim} teslim'
                    '${k.alinan != 0 ? ' · ${sipPara(k.alinan)} ara tahsilat alındı' : ''}',
                kurus: k.kalan,
              ),
        ];
      case KasaHareketTuru.ara:
        return [
          for (final a in gorunum.araTahsilatlar)
              KasaHareketi(
                id: a.id,
                iptal: a.iptalEdildi,
                sagIkon: 'Ban',
                ikon: 'HandCoins',
                baslik: '${a.kuryeAdi.split(' ').first} · ${kasaSaat(a.occurredAt.toIso8601String())}',
                alt: [
                  if (a.iptalEdildi) 'iptal edildi' else ?_araFarki(a),
                  if (a.note != null && a.note!.isNotEmpty) a.note!,
                ].join(' · '),
                kurus: a.countedCashKurus,
                onTap: onAraTahsilat == null || a.iptalEdildi ? null : () => onAraTahsilat!(a),
              ),
        ];
      case KasaHareketTuru.veresiye:
        return [
          for (final (i, v) in ek.veresiyeler.indexed)
            KasaHareketi(
              id: '${v.orderId ?? 'v'}-$i',
              baslik: v.musteriAd,
              alt: kasaSaat(v.occurredAt),
              kurus: v.kurus,
              etiket: v.elle ? 'Elle borç' : null,
            ),
        ];
    }
  }
}

/// Bir kalemin dökümünü açar (prototip `MoveSheet`). Satıra dokunmak önce pencereyi kapatır,
/// sonra satırın eylemini çalıştırır — eylem kendi penceresini açar ve dönüşte ekran tazelenir.
Future<void> kasaHareketSheetAc(
  BuildContext context, {
  required KasaHareketTuru tur,
  required List<KasaHareketi> satirlar,
  required bool bugunMu,
  VoidCallback? onTumGiderler,
  VoidCallback? onGiderEkle,
}) {
  final gecerli = satirlar.where((s) => !s.iptal).toList();
  final toplam = gecerli.fold<int>(0, (a, s) => a + s.kurus);
  final eksi = tur == KasaHareketTuru.gider;
  final altBolum = tur == KasaHareketTuru.gider && bugunMu &&
          (onTumGiderler != null || onGiderEkle != null)
      ? (BuildContext ctx) => Row(
            spacing: 10,
            children: [
              if (onTumGiderler != null)
                Expanded(
                  child: SipButon(
                    etiket: 'Tüm giderler',
                    tur: SipButonTuru.ikincil,
                    yukseklik: SipButonBoy.buyuk,
                    onTap: () {
                      Navigator.of(ctx).pop();
                      onTumGiderler();
                    },
                  ),
                ),
              if (onGiderEkle != null)
                Expanded(
                  child: SipButon(
                    etiket: 'Gider ekle',
                    ikon: 'Plus',
                    yukseklik: SipButonBoy.buyuk,
                    onTap: () {
                      Navigator.of(ctx).pop();
                      onGiderEkle();
                    },
                  ),
                ),
            ],
          )
      : null;
  return sipSheet<void>(
    context,
    baslik: tur.baslik,
    alt: gecerli.isEmpty
        ? null
        : '${gecerli.length} kayıt, toplam ${eksi ? '−' : ''}${sipPara(toplam)}',
    altBolum: altBolum,
    govde: (ctx) => satirlar.isEmpty
        ? SipBosDurum(
            ikon: tur.ikon,
            baslik: 'Kayıt yok',
            aciklama: bugunMu ? 'Bugün bu kalemde hareket olmadı' : 'O gün bu kalemde hareket olmadı',
          )
        : Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: ctx.sip.surface2, borderRadius: SipRadius.br3),
            child: Column(
              children: [
                for (final s in satirlar)
                  KasaSatiri(
                    ikon: s.ikon,
                    ikonZemin: ctx.sip.surface,
                    baslik: s.baslik,
                    alt: s.alt,
                    tutar: '${s.eksi ? '−' : ''}${sipPara(s.kurus)}',
                    tutarRengi: tur == KasaHareketTuru.veresiye ? ctx.sip.danger : null,
                    etiket: s.etiket,
                    ustuCizili: s.iptal,
                    sagIkon: s.sagIkon,
                    onTap: s.onTap == null
                        ? null
                        : () {
                            Navigator.of(ctx).pop();
                            s.onTap!();
                          },
                  ),
              ],
            ),
          ),
  );
}

/// Prototip `KRow` — ikon, başlık (+rozet), alt satır, tutar ve isteğe bağlı ok.
class KasaSatiri extends StatelessWidget {
  const KasaSatiri({
    super.key,
    required this.baslik,
    this.alt,
    this.ikon,
    this.ikonZemin,
    this.ikonRengi,
    this.tutar,
    this.tutarRengi,
    this.etiket,
    this.onTap,
    this.ustuCizili = false,
    this.sagIkon,
  });

  final String baslik;
  final String? alt;
  final String? ikon;
  final Color? ikonZemin;
  final Color? ikonRengi;
  final String? tutar;
  final Color? tutarRengi;
  final String? etiket;

  /// null = salt okunur satır (ok çizilmez).
  final VoidCallback? onTap;

  /// İptal edilmiş kalem: solgun ve tutarı üstü çizili. Solgunluk tek başına yetmez — solgun
  /// rakam "ikincil bilgi" diye okunup toplama katılabilir.
  final bool ustuCizili;

  /// Ok yerine çizilecek işaret (dokunuş döküm değil düzeltme açıyorsa).
  final String? sagIkon;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final satir = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          if (ikon != null) ...[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: ikonZemin ?? t.ink.withValues(alpha: .06),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: SipIcon(ikon!, boyut: 17, renk: ikonRengi ?? t.ink),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(baslik,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SipText.metin(14.5, w: 700)),
                    ),
                    if (etiket != null) ...[const SizedBox(width: 8), KasaRozet(etiket!)],
                  ],
                ),
                if (alt != null && alt!.isNotEmpty)
                  Text(alt!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.tutar(12).copyWith(color: t.muted)),
              ],
            ),
          ),
          if (tutar != null) ...[
            const SizedBox(width: 12),
            Text(tutar!,
                style: SipText.tutar(15, w: 800).copyWith(
                  color: ustuCizili ? t.faint : (tutarRengi ?? t.ink),
                  decoration: ustuCizili ? TextDecoration.lineThrough : null,
                )),
          ],
          if (onTap != null) ...[
            const SizedBox(width: 4),
            SipIcon(sagIkon ?? 'ChevronRight', boyut: 16, renk: t.faint),
          ],
        ],
      ),
    );
    if (onTap == null) return satir;
    return SipDokun(onTap: onTap, radius: SipRadius.br18, child: satir);
  }
}

/// Prototip `KTag` — gri küçük rozet.
class KasaRozet extends StatelessWidget {
  const KasaRozet(this.metin, {super.key});

  final String metin;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: t.ink.withValues(alpha: .07), borderRadius: SipRadius.brHap),
      child: Text(metin, style: SipText.metin(11, w: 700).copyWith(color: t.muted)),
    );
  }
}
