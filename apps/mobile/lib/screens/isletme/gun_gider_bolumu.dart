// GÜNÜN GİDERLERİ — Kasa ekranının "Giderler" bölümü (kullanıcı isteği 2026-08-25; prototip
// `KasaExpenses` + `ExpRow` diline 2026-12-11'de geçti, dilim 6).
//
// TOPLAM VE İLK ÜÇ GİDER HER ZAMAN GÖRÜNÜR; fazlası "N gider daha" ile açılır.
//
// SIFIR HÂLİ DE YAZILIR ("gider yazılmadı"): bölümü gizlemek, gidersiz bir günle özelliğin hiç
// olmadığı bir sürümü ayırt edilemez kılardı. Bölüm ayrıca EKLEME kapısıdır — gizlenirse yol da
// gizlenmiş olur.
//
// TOPLAM BU BÖLÜMDE HESAPLANMAZ: `KasaOzeti.gider`den gelir, yani kasa kartındaki net nakdi
// üreten AYNI sayıdır. Kendi listesini toplasaydı bölüm ile kart bir gün ayrışır ve bayi hangi
// rakama güveneceğini soramazdı (bu depoda gün sonu tanımında üç kez yaşandı).

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/gider_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../orders/order_queries.dart' show saatBicimi;

/// Gider kategorisinin ikonu (prototip `EXP_ICON`). Kategori yoksa açıklamadan tahmin edilir;
/// bilinmeyen her şey makbuz ikonudur.
String giderIkonu(String? kategoriYaDaAciklama) {
  final k = trKucuk((kategoriYaDaAciklama ?? '').trim());
  if (k.startsWith('yakıt') || k.startsWith('benzin') || k.startsWith('mazot')) return 'Fuel';
  if (k.startsWith('yemek')) return 'Utensils';
  if (k.startsWith('bakım') || k.startsWith('tamir') || k.startsWith('lastik')) return 'Wrench';
  if (k.startsWith('mal alımı')) return 'PackagePlus';
  return 'ReceiptTurkishLira';
}

/// Tek gider satırı (prototip `ExpRow`): kategori ikonu · açıklama · saat ve giren · tutar.
class GiderSatirKarti extends StatelessWidget {
  const GiderSatirKarti({
    super.key,
    required this.satir,
    this.onIptal,
    this.adYaz = true,
    this.gunEtiketi,
  });

  final GiderSatiri satir;

  /// Satıra dokunuş; null ise satır DOKUNULAMAZ (yetkisiz kullanıcı ya da geçmiş gün).
  /// Dokunup "yetkiniz yok" görmek, olmayan bir yolu varmış gibi göstermektir.
  final VoidCallback? onIptal;

  /// Kişi kapsamında ad HER SATIRDA tekrarlanmaz — kimin olduğu zaten başlıkta yazıyor.
  final bool adYaz;

  /// Saatin önüne yazılan gün (Giderler sayfasında birden çok gün listelenirken); null = yok.
  final String? gunEtiketi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final iptal = satir.iptalEdildi;
    final ne = (satir.aciklama ?? '').trim();
    final kat = (satir.kategori ?? '').trim();
    final soluk = iptal ? t.faint : t.ink;

    // İPTAL EDİLMİŞ SATIR TEKRAR DOKUNULAMAZ: ikinci bir iptal, parayı ikinci kez geri vermek
    // olurdu (ara tahsilat kartındaki kuralın aynısı).
    final dokunulur = onIptal != null && !iptal;
    return SipDokun(
      onTap: dokunulur ? onIptal : null,
      radius: SipRadius.br18,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.ink.withValues(alpha: .06), shape: BoxShape.circle),
              child: SipIcon(giderIkonu(kat.isEmpty ? ne : kat), boyut: 17, renk: soluk),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    // AÇIKLAMA İSTEĞE BAĞLIDIR; boşken satır "Gider" der. Boş bir başlık basmak
                    // ya da satırı gizlemek, kasadan çıkmış gerçek bir parayı görünmez kılardı.
                    ne.isNotEmpty ? ne : (kat.isNotEmpty ? kat : 'Gider'),
                    style: SipText.metin(14.5, w: 700).copyWith(
                      color: soluk,
                      decoration: iptal ? TextDecoration.lineThrough : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    [
                      // Prototip `ExpRow`: açıklama varsa kategori alt satırda yazar.
                      if (ne.isNotEmpty && kat.isNotEmpty) kat,
                      if (gunEtiketi != null) '${gunEtiketi!} ${saatBicimi(satir.occurredAt)}'
                      else saatBicimi(satir.occurredAt),
                      if (adYaz && satir.harcayanAd.isNotEmpty) satir.harcayanAd,
                      if (!satir.gonderildi) 'cihazda',
                      if (iptal) 'iptal edildi',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.tutar(12).copyWith(color: t.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '−${sipPara(satir.kurus)}',
              style: SipText.tutar(15, w: 800).copyWith(
                color: soluk,
                decoration: iptal ? TextDecoration.lineThrough : null,
                decorationColor: iptal ? t.faint : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Giderler" bölümü — prototip `KasaExpenses`: başlık, günün toplamı, ilk üç gider,
/// "N gider daha" ve "Gider ekle".
class GunGiderBolumu extends StatefulWidget {
  const GunGiderBolumu({
    super.key,
    required this.db,
    required this.gun,
    required this.toplamKurus,
    required this.bugunMu,
    this.kuryeId,
    this.haric,
    this.adYaz = true,
    this.onEkle,
    this.onIptal,
    this.onTumu,
    this.yenilemeAnahtari = 0,
  });

  final AppDatabase db;
  final DateTime gun;

  /// `KasaOzeti.gider` — kasa kartındaki net nakdi üreten AYNI sayı (bkz. dosya başlığı).
  final int toplamKurus;

  /// Görüntülenen gün bugün mü? Ekleme yalnız bugün mümkündür.
  final bool bugunMu;

  final String? kuryeId;
  final String? haric;
  final bool adYaz;

  /// "Gider ekle" kapısı; null ise düğme HİÇ çizilmez (yetkisiz kullanıcı, geçmiş gün ya da
  /// kapanmış kapsam). Yetki kararı EKRANDADIR — bölüm onu yalnız taşır.
  final VoidCallback? onEkle;

  /// Bir satırın eylemini üreten yapıcı; null ise satırlar dokunulamaz.
  final VoidCallback Function(GiderSatiri)? onIptal;

  /// "Tümü" — Giderler sayfası; null ise bağlantı çizilmez.
  final VoidCallback? onTumu;

  /// Artınca liste yeniden okunur — ekleme/iptal sonrası tazelemenin tek yolu.
  final int yenilemeAnahtari;

  @override
  State<GunGiderBolumu> createState() => _GunGiderBolumuState();
}

class _GunGiderBolumuState extends State<GunGiderBolumu> {
  bool _hepsi = false;
  late Future<List<GiderSatiri>> _veri = _oku();

  Future<List<GiderSatiri>> _oku() => GiderRepository(widget.db)
      .gunGiderleri(widget.gun, userId: widget.kuryeId, haric: widget.haric);

  @override
  void didUpdateWidget(GunGiderBolumu eski) {
    super.didUpdateWidget(eski);
    // Gün/kapsam değiştiyse ya da yeni bir kayıt yazıldıysa liste BAYATTIR: az önce eklediği
    // gideri listede göremeyen bayi kaydın yazılmadığını düşünürdü.
    if (eski.gun != widget.gun ||
        eski.kuryeId != widget.kuryeId ||
        eski.haric != widget.haric ||
        eski.yenilemeAnahtari != widget.yenilemeAnahtari ||
        eski.toplamKurus != widget.toplamKurus) {
      _veri = _oku();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return FutureBuilder<List<GiderSatiri>>(
      future: _veri,
      builder: (context, snap) {
        final satirlar = snap.data ?? const <GiderSatiri>[];
        final gecerli = satirlar.where((s) => !s.iptalEdildi).length;
        final gorunen = _hepsi ? satirlar : satirlar.take(3).toList();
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
                        Text('Giderler',
                            style: SipText.metin(19, w: 800).copyWith(letterSpacing: -.4)),
                        const SizedBox(height: 2),
                        Text(
                          gecerli > 0
                              ? '${widget.bugunMu ? 'Bugün' : 'Bu gün'} $gecerli gider, '
                                  'kasadaki nakitten düşüldü'
                              : (widget.bugunMu
                                  ? 'Yakıt, yemek gibi harcamalar kasadan düşülür'
                                  : 'Bu gün kasadan para çıkmamış'),
                          style: SipText.metin(12.5).copyWith(color: t.muted),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onTumu != null)
                    SipDokun(
                      onTap: widget.onTumu,
                      radius: SipRadius.brHap,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Tümü',
                              style: SipText.metin(13, w: 700).copyWith(color: t.muted)),
                          const SizedBox(width: 4),
                          SipIcon('ChevronRight', boyut: 15, renk: t.muted),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (satirlar.isNotEmpty || widget.onEkle != null)
              SipKart(
                radius: SipRadius.br26,
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (satirlar.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.bugunMu ? 'Bugünün toplamı' : 'Günün toplamı',
                                style: SipText.metin(12.5, w: 600).copyWith(color: t.muted),
                              ),
                            ),
                            // TOPLAM LİSTEDEN DEĞİL `KasaOzeti.gider`den: kasa kartıyla aynı
                            // sayı. İptaller zaten netlenmiştir.
                            Text('−${sipPara(widget.toplamKurus)}',
                                style: SipText.tutar(20, w: 800).copyWith(letterSpacing: -.4)),
                          ],
                        ),
                      ),
                      for (final s in gorunen)
                        GiderSatirKarti(
                          satir: s,
                          adYaz: widget.adYaz,
                          onIptal: s.iptalEdildi ? null : widget.onIptal?.call(s),
                        ),
                      if (!_hepsi && satirlar.length > 3)
                        SipDokun(
                          onTap: () => setState(() => _hepsi = true),
                          child: SizedBox(
                            height: 40,
                            child: Center(
                              child: Text('${satirlar.length - 3} gider daha',
                                  style: SipText.metin(12.5, w: 700).copyWith(color: t.muted)),
                            ),
                          ),
                        ),
                    ],
                    if (widget.onEkle != null) ...[
                      if (satirlar.isNotEmpty) const SizedBox(height: 4),
                      SipButon(
                        etiket: 'Gider ekle',
                        ikon: 'Plus',
                        tur: SipButonTuru.ikincil,
                        onTap: widget.onEkle,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
