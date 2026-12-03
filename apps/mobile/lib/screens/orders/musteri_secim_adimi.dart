// YENİ SİPARİŞ — ADIM 1 "Kime gidiyor?" (prototip `Composer` müşteri adımı, dilim 4).
//
// Büyük başlık, arama ("İsim, telefon ya da adres"), iki kart: siyah "Yeni müşteri" ve beyaz
// "Tezgâh satışı" (ENVANTER D.19: tezgâh kartı geri geldi; veresiye müşterisiz yazılamaz kuralı
// teslimde kalır). Altında "Son sipariş verenler": en son sipariş veren üstte, satırda adres,
// numara ve telefon; sağda borç (kırmızı) ve "1 açık" işareti.
//
// Liste en fazla [sinir] müşteri çizer (2026-09-26 şikâyeti: binlerce müşteriyi belleğe alıp
// çizmek ekranı hantallaştırıyordu); aranan müşteri görünmüyorsa yazmaya devam edilir.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../customers/customer_list_screen.dart'
    show watchCustomerRows, CustomerRow, MusteriSirasi;
import 'order_queries.dart' show AdresBilgi;
import 'siparis_liste_sorgulari.dart' show watchAcikSiparisSayilari;

class MusteriSecimAdimi extends StatefulWidget {
  const MusteriSecimAdimi({
    super.key,
    required this.db,
    required this.arama,
    required this.sorgu,
    required this.onSorgu,
    required this.onTemizle,
    required this.onSec,
    this.onYeniMusteri,
    this.onTezgah,
  });

  static const sinir = 50;

  final AppDatabase db;
  final TextEditingController arama;
  final String sorgu;
  final ValueChanged<String> onSorgu;
  final VoidCallback onTemizle;
  final ValueChanged<Customer> onSec;

  /// null = salt-okunur kip (kart pasif çizilir).
  final VoidCallback? onYeniMusteri;

  /// Müşterisiz (tezgâh) satış. null = kart çizilmez.
  final VoidCallback? onTezgah;

  @override
  State<MusteriSecimAdimi> createState() => _MusteriSecimAdimiState();
}

class _MusteriSecimAdimiState extends State<MusteriSecimAdimi> {
  late final Stream<Map<String, int>> _acik = watchAcikSiparisSayilari(widget.db);
  Stream<List<CustomerRow>>? _akis;
  String? _akisSorgu;

  Stream<List<CustomerRow>> _musteriler() {
    if (_akis == null || _akisSorgu != widget.sorgu) {
      _akisSorgu = widget.sorgu;
      _akis = watchCustomerRows(widget.db, widget.sorgu,
          sira: widget.sorgu.trim().isEmpty ? MusteriSirasi.sonSiparis : MusteriSirasi.ad,
          limit: MusteriSecimAdimi.sinir);
    }
    return _akis!;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return StreamBuilder<Map<String, int>>(
      stream: _acik,
      builder: (context, acikSnap) => StreamBuilder<List<CustomerRow>>(
        stream: _musteriler(),
        builder: (context, snap) {
          final liste = snap.data;
          final acik = acikSnap.data ?? const {};
          return ListView(
            padding: const EdgeInsets.fromLTRB(SipSpace.govde, 8, SipSpace.govde, 32),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text('Kime gidiyor?',
                    style: SipText.sekmeBaslik.copyWith(color: t.ink)),
              ),
              const SizedBox(height: 16),
              SipArama(
                controller: widget.arama,
                ipucu: 'İsim, telefon ya da adres',
                onChanged: widget.onSorgu,
                onTemizle: widget.onTemizle,
                // Bu adımın tek işi müşteriyi bulmak ve iş telefon çalarken yapılır: klavye
                // hemen gelsin.
                otomatikOdak: true,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 114,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _Kart(
                        ikon: SipIcons.userPlus,
                        baslik: 'Yeni müşteri',
                        alt: 'Ad ve telefonla',
                        koyu: true,
                        onTap: widget.onYeniMusteri,
                      ),
                    ),
                    if (widget.onTezgah != null) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Kart(
                          ikon: 'Store',
                          baslik: 'Tezgâh satışı',
                          alt: 'Dükkânda teslim',
                          koyu: false,
                          onTap: widget.onTezgah,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.sorgu.trim().isEmpty ? 'Son sipariş verenler' : 'Eşleşen müşteriler',
                        style: SipText.metin(13, w: 700).copyWith(color: t.muted),
                      ),
                    ),
                    if (liste != null)
                      Text('${liste.length} müşteri',
                          style: SipText.metin(12, w: 600).copyWith(color: t.faint)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (liste == null)
                const SipIskelet(adet: 4)
              else if (liste.isEmpty)
                SipKart(
                  child: SipBosDurum(
                    ikon: SipIcons.users,
                    baslik: widget.sorgu.trim().isEmpty
                        ? 'Henüz müşteri yok'
                        : '"${widget.sorgu.trim()}" için müşteri yok',
                    aciklama: 'Yeni müşteri kartından ekleyebilirsiniz',
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: SipRadius.br24,
                    boxShadow: t.koyu ? null : SipGolge.soft,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final (i, r) in liste.indexed) ...[
                        if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                        _MusteriSatiri(
                          satir: r,
                          acik: acik[r.customer.id] ?? 0,
                          onTap: () => widget.onSec(r.customer),
                        ),
                      ],
                    ],
                  ),
                ),
              if (liste != null && liste.length >= MusteriSecimAdimi.sinir)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'Aradığınızı bulamadıysanız ad, telefon ya da adres yazın',
                    textAlign: TextAlign.center,
                    style: SipText.metin(12, w: 600).copyWith(color: t.muted),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Kart extends StatelessWidget {
  const _Kart({
    required this.ikon,
    required this.baslik,
    required this.alt,
    required this.koyu,
    required this.onTap,
  });

  final String ikon;
  final String baslik;
  final String alt;
  final bool koyu;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Semantics(
        button: true,
        label: baslik,
        excludeSemantics: true,
        child: SipDokun(
          onTap: onTap,
          zemin: koyu ? t.hero : t.surface,
          radius: SipRadius.br24,
          golge: koyu || t.koyu ? null : SipGolge.soft,
          olcekle: true,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: koyu ? t.butter : t.bg,
                  shape: BoxShape.circle,
                ),
                child: SipIcon(ikon, boyut: 17, renk: koyu ? t.butterInk : t.ink),
              ),
              const Spacer(),
              Text(baslik,
                  style: SipText.metin(15, w: 800)
                      .copyWith(color: koyu ? Colors.white : t.ink)),
              Text(alt,
                  style: SipText.metin(12.5).copyWith(
                      color: koyu ? Colors.white.withValues(alpha: 0.6) : t.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MusteriSatiri extends StatelessWidget {
  const _MusteriSatiri({required this.satir, required this.acik, required this.onTap});

  final CustomerRow satir;
  final int acik;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final c = satir.customer;
    final a = satir.adres;
    final adres = a == null
        ? null
        : AdresBilgi(metin: a.addressText, bolge: a.region, lat: a.lat, lng: a.lng).tamMetin;
    return SipDokun(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(16, w: 700).copyWith(color: t.ink)),
                if (adres != null && adres.isNotEmpty)
                  Text(adres,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(12.5).copyWith(color: t.muted)),
                Text.rich(
                  TextSpan(children: [
                    if (c.code != null)
                      TextSpan(text: '#${c.code}  ', style: TextStyle(color: t.faint)),
                    if (satir.phone != null) TextSpan(text: sipTelefon(satir.phone!)),
                  ]),
                  style: SipText.tutar(12.5, w: 600).copyWith(color: t.ink2),
                ),
              ],
            ),
          ),
          if (c.balanceKurus > 0 || acik > 0) ...[
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (c.balanceKurus > 0)
                  Text(sipPara(c.balanceKurus),
                      style: SipText.tutar(14, w: 800).copyWith(color: t.danger)),
                if (acik > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(color: t.butter, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 4),
                      Text('$acik açık',
                          style: SipText.metin(12, w: 600).copyWith(color: t.ink2)),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Yeni sipariş üst satırı: solda beyaz yuvarlak kapat, ortada "Yeni sipariş" ve iki parçalı
/// adım göstergesi (birincisi dolu).
class YeniSiparisBasligi extends StatelessWidget {
  const YeniSiparisBasligi({super.key, required this.onKapat, this.adim = 1});

  final VoidCallback onKapat;
  final int adim;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          SipIkonButon(ikon: SipIcons.x, etiket: 'Kapat', onTap: onKapat),
          Expanded(
            child: Column(
              children: [
                Text('Yeni sipariş', style: SipText.metin(13, w: 700).copyWith(color: t.ink)),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 2; i++) ...[
                      if (i > 1) const SizedBox(width: 4),
                      Container(
                        width: 24,
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= adim ? t.ink : t.ink.withValues(alpha: 0.12),
                          borderRadius: SipRadius.brHap,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}
