// KURYE KARTI — prototip `CourierCard` (Kasa yeniden tasarımı, 2026-12-12).
//
// Kuryedeki nakit, gün içinde alınan ara tahsilatlar ve hesap kapanışı tek kartta. Bugün
// "Kapatmadan önce" listesinde, geçmiş günde ve "Elemanlar" kapsamında "Kuryeler" bölümünde
// aynı kart çizilir; veri iki ayrı kaynaktan (bugün `KuryeKasaDurumu`, geçmiş `KuryeGunDevri`)
// TEK modele çevrilir ki kart iki dalda ayrışmasın.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/cash_handover_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../isletme/gun_sonu_ozet.dart';
import 'kasa_hareketleri.dart' show kasaSaat;
import 'kasa_verisi.dart';

/// Kurye kartının verisi.
class KuryeKartVerisi {
  const KuryeKartVerisi({
    required this.kurye,
    required this.teslim,
    required this.toplanan,
    required this.kalan,
    required this.harcanan,
    required this.devredildi,
    this.aralar = const [],
    this.kapanis,
    this.durum,
  });

  final User kurye;
  final int teslim;

  /// Günün nakit teslimleri (prototip `r.cash`).
  final int toplanan;

  /// Kuryede kalan nakit (prototip `r.held`).
  final int kalan;

  /// Saha gideri.
  final int harcanan;

  /// Kuryenin hesabı kapatıldı mı (devir alındı)?
  final bool devredildi;

  /// Gün içinde kuryeden alınan ara tahsilatlar (iptaller hariç).
  final List<AraTahsilatKaydi> aralar;

  /// Geçerli kurye kapanışı; kayıt bu telefona inmediyse null olabilir.
  final DayClosing? kapanis;

  /// Bugünün canlı durumu — kart eylemleri (bir kısmını al · hepsini aldım) bunu ister.
  final KuryeKasaDurumu? durum;

  String get ad => kurye.name.trim().split(RegExp(r'\s+')).first;

  /// Kart mı, tek satırlık bilgi mi: nakit taşımamış kurye satırla geçer.
  bool get nakitVar => toplanan != 0 || kalan != 0 || aralar.isNotEmpty;

  /// Kontrol listesinde tamam sayılır mı?
  bool get tamam => devredildi || kalan <= 0;

  /// Ekranın elindeki veriden kartları kurar.
  static List<KuryeKartVerisi> kur(KasaEk ek, GunSonuGorunumu g) {
    DayClosing? kapanisi(String id) {
      for (final k in g.gunKapanislari) {
        if (k.reversesClosingId != null || g.geriAlinmisKapanislar.contains(k.id)) continue;
        if (k.userId == id) return k;
      }
      return null;
    }

    List<AraTahsilatKaydi> aralari(String id) =>
        [for (final a in g.araTahsilatlar) if (!a.iptalEdildi && a.fromUserId == id) a];

    if (g.bugunMu) {
      return [
        for (final k in ek.kuryeler)
          KuryeKartVerisi(
            kurye: k.kurye,
            teslim: k.teslim,
            toplanan: k.toplanan,
            kalan: k.kalan,
            harcanan: k.harcanan,
            devredildi: k.kapandi,
            aralar: aralari(k.kurye.id),
            kapanis: kapanisi(k.kurye.id),
            durum: k,
          ),
      ];
    }
    return [
      for (final d in ek.devirler)
        () {
          final aralar = aralari(d.kurye.id);
          final alinan = aralar.fold<int>(0, (a, x) => a + x.countedCashKurus);
          return KuryeKartVerisi(
            kurye: d.kurye,
            teslim: d.teslim,
            toplanan: d.nakitKurus,
            kalan: d.nakitKurus - alinan,
            harcanan: 0,
            devredildi: d.alindi,
            aralar: aralar,
            kapanis: kapanisi(d.kurye.id),
          );
        }(),
    ];
  }
}

/// Prototip `CourierCard`.
class KuryeKarti extends StatelessWidget {
  const KuryeKarti({
    super.key,
    required this.veri,
    required this.canli,
    this.no,
    this.onBirKismi,
    this.onHepsi,
    this.onAyrinti,
  });

  final KuryeKartVerisi veri;

  /// Bugün mü (eylem düğmeleri yalnız bugün çizilir)?
  final bool canli;

  /// Kontrol listesindeki sıra numarası; null ise kurye ikonu.
  final int? no;
  final VoidCallback? onBirKismi;
  final VoidCallback? onHepsi;

  /// Kapanış ayrıntısı; null ise "Ayrıntı" çizilmez.
  final VoidCallback? onAyrinti;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final r = veri;
    if (!r.nakitVar) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: t.ink.withValues(alpha: .04), borderRadius: SipRadius.br20),
        child: Row(
          children: [
            SipIcon('Moped', boyut: 16, renk: t.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text('${r.ad} nakit taşımıyor',
                  style: SipText.metin(13.5, w: 600).copyWith(color: t.muted)),
            ),
            Text('${r.teslim} teslim', style: SipText.tutar(12.5).copyWith(color: t.faint)),
          ],
        ),
      );
    }
    final cl = r.kapanis;
    final sayilan = cl?.countedCashKurus ?? cl?.expectedCashKurus ?? 0;
    final fark = cl?.diffKurus ?? 0;
    final baslik = cl != null
        ? '${r.ad} hesabı kapandı'
        : r.devredildi
            ? '${r.ad} nakdi teslim etti'
            : r.kalan > 0
                ? '${r.ad} nakdi getirecek'
                : '${r.ad} nakdin hepsini verdi';
    final Widget? alt;
    if (cl != null) {
      final not = (cl.note ?? '').trim();
      alt = Row(
        children: [
          Expanded(
            child: Text(
              "${kasaSaat(cl.occurredAt)}'de kapandı · "
              '${fark == 0 ? 'fark yok' : '${fark > 0 ? '+' : '−'}${sipPara(fark.abs())} fark'}'
              '${not.isEmpty ? '' : ' · $not'}',
              style: SipText.tutar(12.5, w: 600).copyWith(color: fark < 0 ? t.danger : t.muted),
            ),
          ),
          if (canli && onAyrinti != null)
            SipDokun(
              onTap: onAyrinti,
              zemin: t.ink.withValues(alpha: .06),
              radius: SipRadius.brHap,
              child: SizedBox(
                height: 32,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Center(child: Text('Ayrıntı', style: SipText.metin(12, w: 700))),
                ),
              ),
            ),
        ],
      );
    } else if (canli && !r.devredildi && r.kalan > 0 && (onBirKismi != null || onHepsi != null)) {
      alt = Row(
        spacing: 8,
        children: [
          if (onBirKismi != null)
            Expanded(
              child: SipButon(
                etiket: 'Bir kısmını al',
                ikon: 'HandCoins',
                tur: SipButonTuru.ikincil,
                yukseklik: SipButonBoy.orta,
                onTap: onBirKismi,
              ),
            ),
          if (onHepsi != null)
            Expanded(
              child: SipButon(
                etiket: 'Hepsini aldım',
                ikon: 'Check',
                yukseklik: SipButonBoy.orta,
                onTap: onHepsi,
              ),
            ),
        ],
      );
    } else if (!canli && !r.devredildi) {
      alt = Text('Nakit sayılmadı, gün kapanınca alınmış sayılır',
          style: SipText.metin(12.5, w: 600).copyWith(color: t.danger));
    } else {
      alt = null;
    }

    return SipKart(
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
                  color: r.tamam ? t.ok.withValues(alpha: .12) : t.butter,
                  shape: BoxShape.circle,
                ),
                child: r.tamam
                    ? SipIcon('Check', boyut: 17, kalinlik: 2.8, renk: t.ok)
                    : no != null
                        ? Text('$no', style: SipText.tutar(14, w: 800).copyWith(color: t.butterInk))
                        : SipIcon('Moped', boyut: 17, renk: t.butterInk),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(baslik,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(15, w: 700)),
                    Text('${r.teslim} teslim · ${sipPara(r.toplanan)} nakit topladı',
                        style: SipText.tutar(12.5).copyWith(color: t.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(cl != null ? 'Sayılan' : r.devredildi ? 'Alınan' : 'Kuryede',
                      style: SipText.metin(11.5, w: 600).copyWith(color: t.muted)),
                  Text(sipPara(cl != null ? sayilan : r.kalan),
                      style: SipText.tutar(18, w: 800).copyWith(height: 1.25)),
                ],
              ),
            ],
          ),
          if (r.aralar.isNotEmpty || r.harcanan != 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.br14),
              child: Column(
                spacing: 6,
                children: [
                  for (final a in r.aralar)
                    _Madde(
                      renk: t.ink,
                      metin: '${kasaSaat(a.occurredAt.toIso8601String())} ara tahsilat'
                          '${(a.note ?? '').trim().isEmpty ? '' : ' · ${a.note!.trim()}'}',
                      tutar: '−${sipPara(a.countedCashKurus)}',
                    ),
                  if (r.harcanan != 0)
                    _Madde(
                      renk: t.ink.withValues(alpha: .25),
                      metin: 'Saha gideri',
                      tutar: '−${sipPara(r.harcanan)}',
                    ),
                ],
              ),
            ),
          ?alt,
        ],
      ),
    );
  }
}

class _Madde extends StatelessWidget {
  const _Madde({required this.renk, required this.metin, required this.tutar});

  final Color renk;
  final String metin;
  final String tutar;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: renk, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(metin, style: SipText.tutar(12.5).copyWith(color: t.muted)),
        ),
        Text(tutar, style: SipText.tutar(12.5, w: 700)),
      ],
    );
  }
}
