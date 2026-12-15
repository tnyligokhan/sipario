// KATMAN C — "NASIL YAPILIR": aranabilir görev tarifleri (prototip `HelpPage`).
//
// REHBERİN ATLANABİLİR OLMASININ BEDELİNİ BU EKRAN ÖDER. Tur bir kez izlenir ve unutulur;
// bayinin aylar sonra "veresiyeyi nasıl tahsil ediyordum" diye bakacağı kalıcı bir yer olmalı.
// Bu yüzden maddeler GÖREV bazlıdır, ekran bazlı değil.
//
// "BANA GÖSTER" (dilim 8, eski "eylemsiz" kararının yerini alır): tarif açıkken ilgili sayfayı
// açar. Ekran kendini kapatır ve hedefi kabuğa bırakır; kabuk sayfayı kendi kapısından açar,
// yani yetkisi olmayan kullanıcı sayfaya giremez. Hedefi olmayan tarifte düğme çizilmez.
//
// DESTEK KARTI YOK: destek hattı numarası henüz sunucuda tanımlanamıyor (ENVANTER F.2). Numara
// gelene kadar "Ara" düğmesi çizmek, çalmayan bir telefon göstermek olurdu.
//
// ARAMA AKSANA BAKMAZ (`rehber_modeli.dart` sadeleştirmesi): "urun" yazan "ürün"ü bulur.

import 'package:flutter/material.dart';

import '../theme/components/atoms.dart';
import '../theme/components/overlays.dart';
import '../theme/components/states.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'rehber_deposu.dart';
import 'rehber_modeli.dart';
import 'rehber_nasil.dart';

class NasilYapilirEkrani extends StatefulWidget {
  const NasilYapilirEkrani({super.key, required this.kuryeMi, this.onGoster});

  /// Kurye yalnız kendi yapabildiği işlerin tarifini görür. Yapamayacağı bir işi tarif etmek,
  /// olmayan bir yolu tarif etmektir.
  final bool kuryeMi;

  /// "Bana göster": ekran kapandıktan sonra hedef sayfayı açar. null ise düğme çizilmez.
  final ValueChanged<NasilHedef>? onGoster;

  @override
  State<NasilYapilirEkrani> createState() => _NasilYapilirEkraniState();
}

class _NasilYapilirEkraniState extends State<NasilYapilirEkrani> {
  final TextEditingController _arama = TextEditingController();

  /// null = bütün kategoriler.
  NasilKategori? _kategori;

  /// Açık olan tarifin başlığı; aynı anda tek tarif açık kalır.
  String? _acik;

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  void _ara(String _) => setState(() => _acik = null);

  void _goster(NasilHedef h) {
    Navigator.of(context).maybePop();
    widget.onGoster?.call(h);
  }

  Future<void> _rehberiSifirla() async {
    await rehberDeposu.sifirla();
    if (mounted) SipToast.goster(context, 'Ekran turları ve ilk adımlar baştan gösterilecek');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final hepsi = nasilYapilirListesi(kuryeMi: widget.kuryeMi);
    final bulunan = nasilYapilirListesi(kuryeMi: widget.kuryeMi, arama: _arama.text);
    final gruplar = [
      for (final k in NasilKategori.values)
        if (_kategori == null || _kategori == k)
          (kategori: k, maddeler: [for (final n in bulunan) if (n.kategori == k) n]),
    ].where((g) => g.maddeler.isNotEmpty).toList();
    final toplam = gruplar.fold(0, (a, g) => a + g.maddeler.length);
    final aramaVar = _arama.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SipUst(baslik: 'Yardım', onGeri: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(SipSpace.govde, SipSpace.md, SipSpace.govde,
                    SipSpace.x6 + MediaQuery.viewPaddingOf(context).bottom),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                    child: Text('Ne yapmak istiyorsun',
                        style: SipText.metin(24, w: 800).copyWith(color: t.ink)),
                  ),
                  SipArama(
                    controller: _arama,
                    ipucu: 'Veresiye, kurye, konum gibi',
                    onChanged: _ara,
                    onTemizle: () => setState(() {
                      _arama.clear();
                      _acik = null;
                    }),
                  ),
                  const SizedBox(height: 12),
                  _KategoriCipleri(
                    kategoriler: {for (final n in hepsi) n.kategori},
                    secili: _kategori,
                    onSec: (k) => setState(() {
                      _kategori = k;
                      _acik = null;
                    }),
                  ),
                  const SizedBox(height: 20),
                  if (gruplar.isEmpty)
                    SipKart(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: SipBosDurum(
                        baslik: '"${_arama.text}" için bir tarif yok',
                        aciklama: 'Başka bir kelime dene ya da Tümü çipini seç',
                        ikon: 'SearchX',
                      ),
                    ),
                  for (final g in gruplar) ...[
                    _GrupBasligi(g.kategori),
                    SipKart(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < g.maddeler.length; i++) ...[
                            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                            _Tarif(
                              madde: g.maddeler[i],
                              acik: _acik == g.maddeler[i].baslik,
                              onDokun: () => setState(() => _acik =
                                  _acik == g.maddeler[i].baslik ? null : g.maddeler[i].baslik),
                              onGoster: widget.onGoster == null ? null : _goster,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  if (aramaVar && toplam > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('$toplam konu bulundu',
                          style: SipText.metin(12.5, w: 500).copyWith(color: t.muted)),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                    SipButon(
                      etiket: 'Rehberi baştan göster',
                      ikon: 'Compass',
                      tur: SipButonTuru.ikincil,
                      yukseklik: SipButonBoy.kucuk,
                      genisle: false,
                      onTap: _rehberiSifirla,
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KategoriCipleri extends StatelessWidget {
  const _KategoriCipleri({required this.kategoriler, required this.secili, required this.onSec});

  /// Bu rolün tarifi olan kategoriler; boş kategori çipi çizilmez.
  final Set<NasilKategori> kategoriler;
  final NasilKategori? secili;
  final ValueChanged<NasilKategori?> onSec;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          SipCip(etiket: 'Tümü', secili: secili == null, onTap: () => onSec(null)),
          for (final k in NasilKategori.values)
            if (kategoriler.contains(k)) ...[
              const SizedBox(width: 8),
              SipCip(etiket: k.ad, ikon: k.ikon, secili: secili == k, onTap: () => onSec(k)),
            ],
        ],
      ),
    );
  }
}

class _GrupBasligi extends StatelessWidget {
  const _GrupBasligi(this.kategori);

  final NasilKategori kategori;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        children: [
          SipIcon(kategori.ikon, boyut: 15, renk: t.muted),
          const SizedBox(width: 8),
          Text(kategori.ad, style: SipText.metin(13, w: 700).copyWith(color: t.muted)),
        ],
      ),
    );
  }
}

/// Tek tarif — kapalıyken yalnız başlık, açıkken numaralı adımlar ve "Bana göster".
class _Tarif extends StatelessWidget {
  const _Tarif({
    required this.madde,
    required this.acik,
    required this.onDokun,
    required this.onGoster,
  });

  final NasilYapilir madde;
  final bool acik;
  final VoidCallback onDokun;
  final ValueChanged<NasilHedef>? onGoster;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final hedef = madde.hedef;
    return Container(
      color: acik ? t.butter.withValues(alpha: 0.35) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            expanded: acik,
            child: SipDokun(
              onTap: onDokun,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(madde.baslik,
                        style: SipText.metin(14.5, w: 700).copyWith(color: t.ink)),
                  ),
                  const SizedBox(width: 12),
                  SipIcon(acik ? SipIcons.up : SipIcons.down,
                      boyut: 17, kalinlik: 2.2, renk: t.muted),
                ],
              ),
            ),
          ),
          if (acik)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < madde.adimlar.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Numara ADIM SIRASINI anlatır: tarifler sırayla yapılır.
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: t.hero, shape: BoxShape.circle),
                            child: Text('${i + 1}',
                                style: SipText.tutar(12, w: 800)
                                    .copyWith(color: SipTokens.onHero)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(madde.adimlar[i],
                                  style: SipText.metin(14, h: 1.35).copyWith(color: t.ink)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (hedef != null && onGoster != null)
                    // Row: SipButon içeriği ortalarken sınırlı genişlikte satırı doldurur;
                    // Row'un sınırsız genişliği düğmeyi içeriği kadar tutar.
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(children: [
                        SipButon(
                          etiket: 'Bana göster',
                          ikon: 'ArrowRight',
                          yukseklik: SipButonBoy.kucuk,
                          genisle: false,
                          onTap: () => onGoster!(hedef),
                        ),
                      ]),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
