// GİDERLER SAYFASI — prototip `ExpensesPage` (dilim 6, B.6): aralık, toplam, günlük ortalama,
// kategori kırılımı ve süzgeci, güne göre gruplama.
//
// Veri `GiderRepository.aralikGiderleri`ndendir; Kasa ekranının gün listesiyle AYNI yol
// (`gunGiderleri` onun tek günlük hâli), yani aralık toplamı gün toplamlarının toplamıdır.
// İptal edilen gider listede üstü çizili kalır ama toplama girmez (parası kasaya döndü).
//
// YETKİ: bugünün giderleri `sahaGideri`, geçmiş aralıklar `gecmisHesapArsivi` ister — geçmişi
// göremeyen kullanıcıda aralık çubuğu hiç çizilmez, sayfa bugüne kilitlidir.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../../repo/gider_onayi.dart';
import '../../repo/gider_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../isletme/gider_sheet.dart';
import '../isletme/gun_gider_bolumu.dart';
import 'kasa_gun_seridi.dart' show kasaGunBasligi;
import 'tarih_araligi.dart';

/// Giderler sayfası.
class GiderlerSayfasi extends StatefulWidget {
  const GiderlerSayfasi({
    super.key,
    required this.db,
    required this.bugun,
    this.kuryeId,
    this.haric,
    this.gecmisGorebilir = true,
    this.iptalEdebilir = false,
    this.iptalEdenUserId,
    this.onEkle,
  });

  final AppDatabase db;
  final DateTime bugun;

  /// Kapsam (Kasa ekranıyla aynı): kişi ya da "Elemanlar".
  final String? kuryeId;
  final String? haric;

  /// `gecmisHesapArsivi` — false ise yalnız bugün.
  final bool gecmisGorebilir;

  /// `sahaGideri` — yalnız BUGÜNÜN gideri iptal edilebilir (geçmiş gün yalnız görüntülenir).
  final bool iptalEdebilir;
  final String? iptalEdenUserId;

  /// "Gider ekle" (sağ üst); null ise düğme yok. Bittiğinde sayfa yeniden okunur.
  final Future<void> Function()? onEkle;

  @override
  State<GiderlerSayfasi> createState() => _GiderlerSayfasiState();
}

class _GiderlerSayfasiState extends State<GiderlerSayfasi> {
  late TarihAraligi _aralik = widget.gecmisGorebilir
      ? TarihAraligi.son(widget.bugun, 7)
      : TarihAraligi(widget.bugun, widget.bugun);
  String? _kategori;
  late Future<List<GiderSatiri>> _veri = _oku();

  Future<List<GiderSatiri>> _oku() => GiderRepository(widget.db).aralikGiderleri(
        _aralik.ilk,
        _aralik.son,
        userId: widget.kuryeId,
        haric: widget.haric,
      );

  // Blok gövde: ok gövdesi atanan Future'ı döndürür ve setState hata ayıklamada düşer.
  void _tazele() => setState(() {
        _veri = _oku();
      });

  String _kat(GiderSatiri g) {
    final k = (g.kategori ?? '').trim();
    // Kategorisiz (eski) kayıt "Diğer" diye GRUPLANMAZ: bayinin gerçekten "Diğer" seçtiği
    // giderlerle karışırdı (B.6).
    return k.isEmpty ? 'Kategorisiz' : k;
  }

  DateTime _gunu(GiderSatiri g) => trGunu(DateTime.parse(g.occurredAt).toUtc());

  String _gunEtiketi(DateTime g) {
    if (g == widget.bugun) return 'Bugün';
    if (g == widget.bugun.subtract(const Duration(days: 1))) return 'Dün';
    return kasaGunBasligi(g);
  }

  Future<void> _ac(GiderSatiri g) async {
    final gun = _gunu(g);
    final bugunku = gun == widget.bugun;
    final an = DateTime.parse(g.occurredAt).toUtc().add(kTrOffset);
    final saat = '${an.hour.toString().padLeft(2, '0')}:${an.minute.toString().padLeft(2, '0')}';
    final onaylar = GiderOnayi(widget.db);
    final yonetici = await onaylar.yoneticiMi();
    if (!mounted) return;
    final iptal = await giderDetaySheet(
      context,
      satir: g,
      zaman: '${_gunEtiketi(gun)} $saat',
      iptalEdilebilir: widget.iptalEdebilir && bugunku,
      onOnayla: yonetici && g.onayBekliyor ? () => _onayla(onaylar, g) : null,
    );
    if (!iptal || !mounted || !widget.iptalEdebilir || !bugunku) return;
    try {
      await GiderRepository(widget.db)
          .iptal(giderId: g.id, iptalEdenUserId: widget.iptalEdenUserId);
      if (mounted) SipToast.goster(context, '${sipPara(g.kurus)} gider iptal edildi');
    } on StateError catch (e) {
      if (mounted) SipToast.goster(context, e.message);
    }
    if (mounted) _tazele();
  }

  /// Kuryenin gideri onaylanır (2026-12-17); bildirimi sunucu kuryeye gönderir.
  Future<void> _onayla(GiderOnayi onaylar, GiderSatiri g) async {
    try {
      await onaylar.onayla(g.id);
      if (mounted) SipToast.goster(context, '${sipPara(g.kurus)} gider onaylandı');
    } on StateError catch (e) {
      if (mounted) SipToast.goster(context, e.message);
    }
    if (mounted) _tazele();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SipUst(
              baslik: 'Giderler',
              onGeri: () => Navigator.of(context).maybePop(),
              sag: [
                if (widget.onEkle != null)
                  SipIkonButon(
                    ikon: 'Plus',
                    etiket: 'Gider ekle',
                    tur: SipYuvarlakTur.murekkep,
                    onTap: () async {
                      await widget.onEkle!();
                      if (mounted) _tazele();
                    },
                  ),
              ],
            ),
            Expanded(
              child: FutureBuilder<List<GiderSatiri>>(
                future: _veri,
                builder: (context, snap) {
                  final hepsi = snap.data;
                  return ListView(
                    padding: const EdgeInsets.only(bottom: 48),
                    children: [
                      if (widget.gecmisGorebilir) ...[
                        AralikCubugu(
                          secili: _aralik,
                          bugun: widget.bugun,
                          onSec: (a) => setState(() {
                            _aralik = a;
                            _kategori = null;
                            _veri = _oku();
                          }),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(SipSpace.govde + 4, 8, 0, 0),
                          child: Text(
                            '${_aralik.etiket(widget.bugun)} · ${_aralik.gunSayisi} gün',
                            style: SipText.metin(12.5, w: 600).copyWith(color: t.muted),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
                        child: hepsi == null ? const SipIskelet(adet: 3) : _govde(hepsi),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _govde(List<GiderSatiri> hepsi) {
    final t = context.sip;
    final gecerli = hepsi.where((g) => !g.iptalEdildi).toList();
    // Kategori kırılımı SÜZGEÇTEN BAĞIMSIZDIR (prototip): çipler ve çubuk aralığın tamamını
    // gösterir, seçili kategori yalnız listeyi ve büyük rakamı daraltır.
    final kirilim = <String, int>{};
    for (final g in gecerli) {
      kirilim[_kat(g)] = (kirilim[_kat(g)] ?? 0) + g.kurus;
    }
    final kategoriler = kirilim.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final kirilimToplam = kategoriler.fold<int>(0, (s, e) => s + e.value);
    final secilen = _kategori == null ? hepsi : hepsi.where((g) => _kat(g) == _kategori).toList();
    final secilenGecerli = secilen.where((g) => !g.iptalEdildi).toList();
    final toplam = secilenGecerli.fold<int>(0, (s, g) => s + g.kurus);
    final gunSayisi = widget.gecmisGorebilir ? _aralik.gunSayisi : 1;
    final tonlar = [
      t.butter,
      Colors.white.withValues(alpha: .7),
      Colors.white.withValues(alpha: .4),
      Colors.white.withValues(alpha: .2),
      Colors.white.withValues(alpha: .1),
    ];

    final gruplar = <DateTime, List<GiderSatiri>>{};
    for (final g in secilen) {
      gruplar.putIfAbsent(_gunu(g), () => []).add(g);
    }
    final gunler = gruplar.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: t.hero,
            borderRadius: const BorderRadius.all(Radius.circular(28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_kategori == null ? 'Toplam gider' : '$_kategori gideri',
                  style: SipText.metin(13, w: 600)
                      .copyWith(color: Colors.white.withValues(alpha: .55))),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(sipPara(toplam),
                    style: SipText.tutar(36, w: 800)
                        .copyWith(color: Colors.white, letterSpacing: -1.4, height: 1.25)),
              ),
              Text(
                '${secilenGecerli.length} kayıt'
                '${gunSayisi > 1 ? ' · günde ortalama ${sipPara((toplam / gunSayisi / 100).round() * 100)}' : ''}',
                style: SipText.tutar(12.5, w: 600)
                    .copyWith(color: Colors.white.withValues(alpha: .55)),
              ),
              if (kategoriler.isNotEmpty) ...[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: SipRadius.brHap,
                  child: SizedBox(
                    height: 10,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 3,
                      children: [
                        for (final (i, e) in kategoriler.indexed)
                          Expanded(
                            flex: (e.value * 1000 ~/ (kirilimToplam == 0 ? 1 : kirilimToplam))
                                .clamp(1, 1000),
                            child: ColoredBox(color: tonlar[i % tonlar.length]),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    for (final (i, e) in kategoriler.indexed)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: tonlar[i % tonlar.length],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('${e.key} ${sipPara(e.value)}',
                              style: SipText.tutar(12, w: 600)
                                  .copyWith(color: Colors.white.withValues(alpha: .7))),
                        ],
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (kategoriler.length > 1)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                SipCip(
                  etiket: 'Tümü',
                  secili: _kategori == null,
                  onTap: () => setState(() => _kategori = null),
                ),
                for (final e in kategoriler) ...[
                  const SizedBox(width: 8),
                  SipCip(
                    etiket: e.key,
                    ikon: giderIkonu(e.key),
                    secili: _kategori == e.key,
                    onTap: () => setState(() => _kategori = e.key),
                  ),
                ],
              ],
            ),
          ),
        if (gunler.isEmpty)
          SipKart(
            radius: const BorderRadius.all(Radius.circular(28)),
            child: const SipBosDurum(
              ikon: 'ReceiptTurkishLira',
              baslik: 'Bu aralıkta gider yok',
              aciklama: 'Gider eklediğinizde burada gün gün görünür',
            ),
          )
        else
          for (final gun in gunler)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(_gunEtiketi(gun),
                            style: SipText.metin(13, w: 700).copyWith(color: t.muted)),
                      ),
                      Text(
                        '−${sipPara(gruplar[gun]!.where((g) => !g.iptalEdildi).fold<int>(0, (s, g) => s + g.kurus))}',
                        style: SipText.tutar(12.5, w: 700).copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
                SipKart(
                  radius: SipRadius.br24,
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    children: [
                      for (final g in gruplar[gun]!)
                        GiderSatirKarti(
                          satir: g,
                          adYaz: widget.kuryeId == null,
                          onIptal: () => _ac(g),
                        ),
                    ],
                  ),
                ),
              ],
            ),
      ],
    );
  }
}
