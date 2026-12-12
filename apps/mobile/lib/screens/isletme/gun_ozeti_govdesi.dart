// KASA ekranının GÖVDESİ — prototip `KasaScreen` (Kasa yeniden tasarımı, 2026-12-12).
//
// Sıra prototipteki gibidir: kasa kartı · kapatmadan önce (ya da kuryeler) · para hareketleri ·
// günün özeti · dökümler. Eski ayrı bölümler (tahsilatlar, ara tahsilatlar, günün veresiyesi,
// açık veresiye, teslimat dökümü, kapanış kayıtları, giderler) bu düzende birleşti: her kalem
// "Para hareketleri"nden tek tek açılır, teslimler ve açık veresiye "Dökümler"de, kapanışlar
// kartın ve kurye kartlarının "Ayrıntı"sındadır.
//
// ══ GÖVDE HİÇBİR KARAR VERMEZ ═══════════════════════════════════════════════════════════════
// Gövde `GunSonuGorunumu` ve `KasaEk`i OLDUĞU GİBİ alır, para formülü yazmaz, yetki sormaz.
// Yetki/eylem kapıları EKRANDADIR; buraya null gelen bir geri arama "o yol kapalı" demektir.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/cash_handover_repository.dart';
import '../../repo/gider_repository.dart';
import '../../theme/components/states.dart';
import '../kasa/bugunun_ozeti.dart';
import '../kasa/kapatmadan_once.dart';
import '../kasa/kasa_hareketleri.dart';
import '../kasa/kasa_karti.dart';
import '../kasa/kasa_teslimatlari.dart';
import '../kasa/kasa_verisi.dart';
import '../kasa/kurye_karti.dart';
import '../kasa/para_hareketleri.dart';
import 'gun_kapsami.dart';
import 'gun_sonu_ozet.dart';

/// Kasa gövdesi.
class GunOzetiGovdesi extends StatelessWidget {
  const GunOzetiGovdesi({
    super.key,
    required this.gorunum,
    required this.ek,
    required this.kapsam,
    required this.kapsamAdi,
    this.kasaAlt,
    this.onAcikSiparisler,
    this.onBirKismi,
    this.onHepsi,
    this.onKapanisAyrinti,
    this.onAraTahsilat,
    this.onGiderEkle,
    this.onGider,
    this.onGiderlerTumu,
    this.onTeslimatlar,
    this.onBorclular,
  });

  final GunSonuGorunumu gorunum;
  final KasaEk ek;
  final GunKapsamSecenegi kapsam;

  /// Kapsamın tam adı ("Emre Kılıç") — kartın başlığında.
  final String kapsamAdi;

  /// Kasa kartının alt bölümü (kapat düğmesi / kapandı satırı / uyarı) — ekran kurar.
  final Widget? kasaAlt;

  final VoidCallback? onAcikSiparisler;
  final void Function(KuryeKasaDurumu)? onBirKismi;
  final void Function(KuryeKasaDurumu)? onHepsi;

  /// Kurye kapanışının ayrıntısı; null ise kurye kartında "Ayrıntı" çizilmez.
  final void Function(DayClosing)? onKapanisAyrinti;

  /// Ara tahsilat satırına dokunuş (iptal); null = salt okunur.
  final void Function(AraTahsilatKaydi)? onAraTahsilat;
  final VoidCallback? onGiderEkle;

  /// Gider satırına dokunuş (ayrıntı penceresi).
  final void Function(GiderSatiri)? onGider;
  final VoidCallback? onGiderlerTumu;

  /// "Günün teslimatları" sayfası.
  final VoidCallback? onTeslimatlar;

  /// "Açık veresiye" satırı (Borçlular ekranı); null ise satır dokunulmaz.
  final VoidCallback? onBorclular;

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
    final tur = kapsam.tur;

    // İKİ AYRI BOŞLUK, İKİ AYRI CÜMLE: "o gün hiç çalışılmadı" ile "o gün bu kişi çalışmadı"
    // aynı şey değil; geçmiş bir günde sıfırlarla dolu kasa kartı kasayı eksik sandırırdı.
    // ⚠️ BUGÜN BU KAPIDAN GEÇMEZ: gün devam ediyor, bugünün sıfırları BİLGİDİR.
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

    final hareketler = KasaHareketleri(
      ek: ek,
      gorunum: g,
      onGider: onGider,
      onAraTahsilat: onAraTahsilat,
    );
    final kuryeler = KuryeKartVerisi.kur(ek, g);
    void hareketAc(KasaHareketTuru k) => kasaHareketSheetAc(
          context,
          tur: k,
          satirlar: hareketler.satirlar(k),
          bugunMu: bugunMu,
          onTumGiderler: onGiderlerTumu,
          onGiderEkle: onGiderEkle,
        );
    void kapanisAyrinti(KuryeKartVerisi k) {
      final cl = k.kapanis;
      if (cl != null) onKapanisAyrinti?.call(cl);
    }

    final kapali = g.kapsamKapali;
    final kuryeKapsami = tur == KasaKapsamTuru.kurye || tur == KasaKapsamTuru.elemanlar;
    final dukkan = !kuryeKapsami;

    // ── Büyük rakam (prototip `heroCash`) ────────────────────────────────────────────────
    // Gün hesabında bugün: kapanış önizlemesinin beklenen nakdi (kuryelerde kalan düşülmüş);
    // kurye kapsamında onun cebindeki; "Elemanlar"da kuryelerde kalanların toplamı; geçmişte
    // ve kişi kapsamlarında kasaya giren net nakit.
    final beklenen = bugunMu ? g.beklenenNakit : null;
    final elemanlarda = kuryeler
        .where((k) => !k.devredildi && k.kalan > 0)
        .fold<int>(0, (a, k) => a + k.kalan);
    final int tutar = switch (tur) {
      KasaKapsamTuru.tumu => beklenen ?? kasa.netNakit,
      KasaKapsamTuru.kurye => bugunMu && kapali ? 0 : (beklenen ?? kasa.netNakit),
      KasaKapsamTuru.elemanlar => bugunMu ? elemanlarda : kasa.netNakit,
      _ => kasa.netNakit,
    };
    final kuryelerde = tur == KasaKapsamTuru.tumu && beklenen != null && kasa.netNakit > beklenen
        ? kasa.netNakit - beklenen
        : 0;
    final baslik = switch (tur) {
      KasaKapsamTuru.tumu => kapali ? 'Kasaya giren nakit' : 'Kasada olması gereken nakit',
      KasaKapsamTuru.ben => 'Kendi işlemlerinizden gelen nakit',
      KasaKapsamTuru.elemanlar => 'Elemanlarda olması gereken nakit',
      KasaKapsamTuru.kurye => '$kapsamAdi elinde olması gereken nakit',
      KasaKapsamTuru.kisi => '$kapsamAdi işlemlerinden gelen nakit',
    };
    final teslim = kasa.nakit - ek.tahsilatNakit;
    final kutular = [
      KasaKutusu(
        etiket: 'Teslim',
        isaret: '+',
        tutar: teslim,
        onTap: () => hareketAc(KasaHareketTuru.teslim),
      ),
      if (dukkan)
        KasaKutusu(
          etiket: 'Tahsilat',
          isaret: '+',
          tutar: ek.tahsilatNakit,
          onTap: () => hareketAc(KasaHareketTuru.tahsilat),
        )
      else
        KasaKutusu(
          etiket: 'Ara tahsilat',
          isaret: '−',
          tutar: hareketler.toplam(KasaHareketTuru.ara),
          onTap: () => hareketAc(KasaHareketTuru.ara),
        ),
      KasaKutusu(
        etiket: 'Gider',
        isaret: '−',
        tutar: kasa.gider,
        onTap: () => hareketAc(KasaHareketTuru.gider),
      ),
    ];

    final tumuKapsami = tur == KasaKapsamTuru.tumu;
    final kuryeKartlari = tumuKapsami || tur == KasaKapsamTuru.elemanlar;
    final tumuTeslim = kuryeler.isNotEmpty && kuryeler.every((k) => k.devredildi || !k.nakitVar);
    final sonucEtiket = switch (tur) {
      KasaKapsamTuru.tumu => kapali ? 'Kasaya giren nakit' : 'Kasada olması gereken',
      KasaKapsamTuru.kurye => kapali ? 'Kasaya teslim edilen' : 'Elde olması gereken',
      KasaKapsamTuru.elemanlar => tumuTeslim ? 'Kasaya teslim edilen' : 'Elde olması gereken',
      KasaKapsamTuru.ben => 'Kendi işlemlerinizden',
      KasaKapsamTuru.kisi => '$kapsamAdi işlemlerinden',
    };
    final ozetBaslik = '${bugunMu ? 'Bugünün özeti' : 'Günün özeti'}'
        '${tumuKapsami ? '' : ' · ${kapsam.kisaEtiket}'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 32,
      children: [
        KasaKarti(
          baslik: baslik,
          tutar: tutar,
          kutular: kutular,
          kuryelerde: kuryelerde,
          kuryelerdeAlt: kapali ? 'Kapanışta sayıldı' : 'Kasaya henüz gelmedi',
          onKuryelerde: () => hareketAc(KasaHareketTuru.kurye),
          alt: kasaAlt,
        ),
        if (tumuKapsami && bugunMu && !kapali)
          KapatmadanOnce(
            acikSiparis: g.kapsam.acikSiparis,
            kuryeler: kuryeler,
            kuryeEngeli: g.gunEngeli,
            onAcikSiparisler: onAcikSiparisler,
            onBirKismi: onBirKismi,
            onHepsi: onHepsi,
            onAyrinti: onKapanisAyrinti == null ? null : kapanisAyrinti,
          )
        else if (kuryeKartlari && kuryeler.isNotEmpty)
          KuryelerBolumu(
            kuryeler: kuryeler,
            kapali: kapali,
            canli: bugunMu,
            onBirKismi: onBirKismi,
            onHepsi: onHepsi,
            onAyrinti: onKapanisAyrinti == null ? null : kapanisAyrinti,
          ),
        ParaHareketleri(
          hareketler: hareketler,
          dukkan: dukkan,
          kuryeKapsami: kuryeKapsami,
          // Kuryelerdeki nakit yalnız BUGÜN bilinir; geçmiş günün devri kurye kartlarındadır.
          gunKapsami: tumuKapsami && bugunMu,
          kuryelerde: kuryelerde,
          sonucEtiket: sonucEtiket,
          sonuc: tutar,
          iskonto: g.kapsam.iskonto,
          onAc: hareketAc,
          onGiderEkle: onGiderEkle,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            KasaBolumBasligi(baslik: ozetBaslik),
            BugununOzeti(
              veri: ek.ozet,
              bugunMu: bugunMu,
              bosBaslik: tumuKapsami ? null : 'Bu kapsamda sipariş yok',
            ),
          ],
        ),
        KasaDokumleri(
          bugunMu: bugunMu,
          teslimAdet: g.kapsam.teslimat,
          onTeslimatlar: onTeslimatlar,
          // AÇIK VERESİYE YALNIZ BUGÜN ve dükkân kapsamında: `balance_kurus` anlık durumdur.
          veresiyeMusteri: dukkan && bugunMu ? g.ozet.borc.borclular.length : 0,
          veresiyeKurus: dukkan && bugunMu ? g.ozet.borc.toplamAcikBorc : 0,
          onVeresiye: onBorclular,
        ),
      ],
    );
  }
}
