// KASA ekranının GÖVDESİ — prototip `KasaScreen` / `ArchiveView` (dilim 6, 2026-12-11).
//
// Sıra: kasa kartı · kapatmadan önce · günün özeti · giderler; altında prototipte olmayan ama
// korunan ayrıntılar (C tablosu): ara tahsilatlar, günün veresiyesi, açık veresiye, teslimat
// dökümü ve kapanış kayıtları.
//
// ══ GÖVDE HİÇBİR KARAR VERMEZ ═══════════════════════════════════════════════════════════════
// Gövde `GunSonuGorunumu` ve `KasaEk`i OLDUĞU GİBİ alır, para formülü yazmaz, yetki sormaz.
// Yetki/eylem kapıları EKRANDADIR; buraya null gelen bir geri arama "o yol kapalı" demektir.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/cash_handover_repository.dart';
import '../../repo/gider_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/typography.dart';
import '../kasa/bugunun_ozeti.dart';
import '../kasa/kapatmadan_once.dart';
import '../kasa/kasa_karti.dart';
import '../kasa/kasa_verisi.dart';
import '../team.dart';
import 'gun_kapatma_sheet.dart';
import 'gun_gider_bolumu.dart';
import 'gun_sonu_kartlari.dart';
import 'gun_sonu_ozet.dart';
import 'gun_tahsilat_detay.dart';
import 'gun_veresiye_detay.dart';
import 'isletme_atomlari.dart';

/// Kasa gövdesi.
class GunOzetiGovdesi extends StatelessWidget {
  const GunOzetiGovdesi({
    super.key,
    required this.db,
    required this.gorunum,
    required this.ek,
    required this.gun,
    required this.bugun,
    required this.kapsamAdi,
    required this.gunKapsami,
    required this.ekip,
    this.kuryeId,
    this.haric,
    this.kasaAlt,
    this.onAcikSiparisler,
    this.onBirKismi,
    this.onHepsi,
    this.onAraTahsilatIptal,
    this.onKapanisGeriAl,
    this.onGiderEkle,
    this.onGiderIptal,
    this.onGiderlerTumu,
    this.giderTazeleme = 0,
    this.geriAlinmisKapanislar = const {},
  });

  final AppDatabase db;
  final GunSonuGorunumu gorunum;
  final KasaEk ek;
  final DateTime gun;
  final DateTime bugun;
  final String kapsamAdi;
  final bool gunKapsami;
  final List<User> ekip;

  /// Seçili kapsamın kişi kimliği; null = gün hesabı ya da "Elemanlar".
  final String? kuryeId;

  /// "Elemanlar" kapsamı — bu kişi HARİÇ herkes.
  final String? haric;

  /// Kasa kartının alt satırı (kapat düğmesi / kapandı satırı / uyarı) — ekran kurar.
  final Widget? kasaAlt;

  final VoidCallback? onAcikSiparisler;
  final void Function(KuryeKasaDurumu)? onBirKismi;
  final void Function(KuryeKasaDurumu)? onHepsi;
  final VoidCallback Function(AraTahsilatKaydi)? onAraTahsilatIptal;
  final Future<void> Function(DayClosing)? onKapanisGeriAl;
  final VoidCallback? onGiderEkle;
  final VoidCallback Function(GiderSatiri)? onGiderIptal;

  /// Giderler sayfası ("Tümü"); null ise bağlantı yok.
  final VoidCallback? onGiderlerTumu;
  final int giderTazeleme;
  final Set<String> geriAlinmisKapanislar;

  String _kapanisAdi(DayClosing k) =>
      k.userId == null ? 'Gün hesabı' : (kullaniciAdi(ekip, k.userId) ?? 'Kurye');

  /// Ödeme türü dökümü — kapsam ekranınkiyle AYNI, toplamı kartın rakamına EŞİT.
  void _turDetayi(BuildContext context, String tur) => tahsilatTuruSheetAc(
    context,
    db: db,
    gun: gun,
    odemeTuru: tur,
    kuryeId: kuryeId,
    haric: haric,
    kapsamAdi: gunKapsami ? null : kapsamAdi,
    bugunMu: gorunum.bugunMu,
  );

  /// Seçili kapsamda hiç hareket var mı? Üç kaynağa birden bakılır — yalnız tahsilata bakmak,
  /// parası ertesi gün alınan bir teslimat gününü "boş" gösterirdi.
  bool get _kapsamBos =>
      gorunum.kapsam.kasa.toplam == 0 &&
      gorunum.kapsam.kasa.gider == 0 &&
      gorunum.kapsam.teslimat == 0 &&
      gorunum.gunKapanislari.isEmpty &&
      gorunum.araTahsilatlar.isEmpty;

  @override
  Widget build(BuildContext context) {
    final g = gorunum;
    final kasa = g.kapsam.kasa;
    final bugunMu = g.bugunMu;

    // İKİ AYRI BOŞLUK, İKİ AYRI CÜMLE: "o gün hiç çalışılmadı" ile "o gün bu kişi çalışmadı"
    // aynı şey değil; geçmiş bir günde sıfırlarla dolu kasa kartı kasayı eksik sandırırdı.
    // ⚠️ BUGÜN BU KAPIDAN GEÇMEZ: gün devam ediyor, bugünün sıfırları BİLGİDİR (gider ekleme
    // ve kapatma yolu açık kalmalı).
    if (!bugunMu && !g.kayitVar) {
      return const SipBosDurum(
        ikon: 'CalendarDays',
        baslik: 'Bu güne ait hareket yok',
        aciklama: 'Bu gün sipariş, tahsilat ya da gider kaydedilmemiş',
      );
    }
    if (!bugunMu && _kapsamBos) {
      return SipBosDurum(
        ikon: 'CalendarDays',
        baslik: '$kapsamAdi bu gün çalışmamış',
        aciklama: 'Bu günün diğer kayıtlarını görmek için kapsamı "Tümü" yapın',
      );
    }

    // Büyük rakam: bugün kapanış önizlemesinin beklenen nakdi (kuryelerde kalan düşülmüş),
    // geçmişte kasaya giren net nakit. Kutular kasaya giren netin dökümüdür.
    final beklenen = bugunMu ? g.beklenenNakit : null;
    final tutar = beklenen ?? kasa.netNakit;
    final kuryelerde = gunKapsami && beklenen != null && kasa.netNakit > beklenen
        ? kasa.netNakit - beklenen
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KasaKarti(
          baslik: bugunMu
              ? (kuryeId == null
                    ? 'Kasada olması gereken nakit'
                    : '$kapsamAdi elinde olması gereken nakit')
              : 'Kasaya giren nakit',
          tutar: tutar,
          teslim: kasa.nakit - ek.tahsilatNakit,
          tahsilat: ek.tahsilatNakit,
          gider: kasa.gider,
          kuryelerde: kuryelerde,
          alt: kasaAlt,
        ),

        if (bugunMu && gunKapsami && !g.gunKapali) ...[
          const SizedBox(height: 32),
          KapatmadanOnce(
            acikSiparis: g.kapsam.acikSiparis,
            kuryeler: ek.kuryeler,
            giderAdet: ek.giderAdet,
            giderKurus: kasa.gider,
            onAcikSiparisler: onAcikSiparisler,
            onBirKismi: onBirKismi,
            onHepsi: onHepsi,
            onGiderEkle: onGiderEkle,
          ),
        ],

        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 14),
          child: Text(
            bugunMu ? 'Bugünün özeti' : 'Günün özeti',
            style: SipText.metin(19, w: 800).copyWith(letterSpacing: -.4),
          ),
        ),
        BugununOzeti(
          veri: ek.ozet,
          iskonto: g.kapsam.iskonto,
          eskiBorcKartHavale: ek.eskiBorcKartHavale,
          bugunMu: bugunMu,
        ),

        if (!bugunMu && ek.devirler.isNotEmpty) ...[
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 14),
            child: Text(
              'Kurye devri',
              style: SipText.metin(19, w: 800).copyWith(letterSpacing: -.4),
            ),
          ),
          KuryeDevriListesi(devirler: ek.devirler),
        ],

        const SizedBox(height: 32),
        GunGiderBolumu(
          db: db,
          gun: gun,
          toplamKurus: kasa.gider,
          bugunMu: bugunMu,
          kuryeId: kuryeId,
          haric: haric,
          // Ad TEK KİŞİ kapsamı dışında yazılır; kişi kapsamında kimin olduğu başlıkta.
          adYaz: kuryeId == null,
          onEkle: onGiderEkle,
          onIptal: onGiderIptal,
          onTumu: onGiderlerTumu,
          yenilemeAnahtari: giderTazeleme,
        ),

        // ══ AYRINTILAR (C tablosu) ══════════════════════════════════════════════════════
        // TAHSİLAT DÖKÜMÜ: ödeme türü satırına dokunmak o türün tahsilat listesini açar
        // (kullanıcı isteği 2026-08-11). Açılan döküm bu rakamlarla AYNI süzgeçten geçer.
        // Özet kartındaki ödeme türleri SİPARİŞİN ödemesidir; burası kasaya giren TAHSİLATTIR —
        // eski borç ödemeleri de dahil. İkisi ayrı sorulardır, ayrı yerde dururlar.
        const SipBolumBaslik('Tahsilatlar', ustBosluk: 32),
        DegerKarti(
          satirlar: [
            DegerSatiri(
              etiket: 'Nakit',
              deger: sipTutar(kasa.nakit),
              onTap: () => _turDetayi(context, 'nakit'),
            ),
            DegerSatiri(
              etiket: 'Kart',
              deger: sipTutar(kasa.kart),
              onTap: () => _turDetayi(context, 'kart'),
            ),
            DegerSatiri(
              etiket: 'Havale',
              deger: sipTutar(kasa.havale),
              onTap: () => _turDetayi(context, 'havale'),
            ),
            DegerSatiri(
              etiket: 'Toplam tahsilat (${g.kapsam.teslimat} teslimat)',
              deger: sipTutar(kasa.toplam),
              toplam: true,
            ),
          ],
        ),

        if (g.araTahsilatlar.isNotEmpty) ...[
          const SipBolumBaslik('Ara tahsilatlar', ustBosluk: 32),
          AraTahsilatKarti(
            kayitlar: g.araTahsilatlar,
            toplamKurus: g.araTahsilatToplamiKurus,
            kuryeAdiYaz: kuryeId == null,
            onIptal: onAraTahsilatIptal,
          ),
        ],

        // GÜNÜN veresiyesi birikmiş borcun ÜSTÜNDE: bayi önce o gün ne olduğunu okur.
        GunVeresiyeBolumu(
          db: db,
          gun: gun,
          kuryeId: kuryeId,
          haric: haric,
          bugunMu: bugunMu,
          toplamKurus: g.kapsam.veresiye,
        ),

        // AÇIK VERESİYE YALNIZ BUGÜN: `balance_kurus` anlık durumdur, geçmişe sarılamaz.
        if (gunKapsami && bugunMu) ...[
          const SipBolumBaslik('Açık veresiye', ustBosluk: 18),
          VeresiyeKarti(borc: g.ozet.borc),
        ],

        GunTeslimatlariBolumu(db: db, gun: gun, kuryeId: kuryeId, haric: haric, bugunMu: bugunMu),

        if (g.gunKapanislari.isNotEmpty) ...[
          SipBolumBaslik(bugunMu ? 'Bugünün kapanışları' : 'Kapanış kayıtları', ustBosluk: 18),
          for (var i = 0; i < g.gunKapanislari.length; i++)
            // GERİ ALMA SATIRLARI ÇİZİLMEZ: o satır bir kapanış değil, kapanışın iptalidir.
            if (g.gunKapanislari[i].reversesClosingId == null)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                child: ArsivSatiri(
                  kapanis: g.gunKapanislari[i],
                  kapsamAdi: _kapanisAdi(g.gunKapanislari[i]),
                  bugun: bugun,
                  geriAlinmis: geriAlinmisKapanislar.contains(g.gunKapanislari[i].id),
                  onTap: () => arsivDetaySheet(
                    context,
                    g.gunKapanislari[i],
                    kapsamAdi: _kapanisAdi(g.gunKapanislari[i]),
                    bugun: bugun,
                    geriAlinmis: geriAlinmisKapanislar.contains(g.gunKapanislari[i].id),
                    onGeriAl: onKapanisGeriAl == null
                        ? null
                        : () => onKapanisGeriAl!(g.gunKapanislari[i]),
                  ),
                ),
              ),
        ],
      ],
    );
  }
}
