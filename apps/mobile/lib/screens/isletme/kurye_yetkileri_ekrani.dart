// KURYE YETKİLERİ — prototip `PermsPage` (dilim 8, 2026-12-15). İKİ KİPLİDİR:
//
//   • VARSAYILAN kipi (`userId == null`) — `tenant_settings`teki 14 değer: bütün kuryelerin
//     varsayılanı. Koyu kartta X/14 halkası, dört hızlı şablon (etkin olan işaretli) ve gruplar.
//   • KİŞİ kipi (`userId` verilir) — yalnız o kuryenin `users` satırındaki ezmeler; gövde
//     `kurye_kisisel_yetkiler.dart` içindedir.
//
// Rol kapısı (K2) İKİ KİPTE DE geçerlidir: kurye kendi yetki ekranını açamaz.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/tenant_settings_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../repo/team.dart';
import 'isletme_atomlari.dart';
import 'kurye_kisisel_yetkiler.dart';
import 'kurye_yetki_bolumu.dart';

class KuryeYetkileriEkrani extends StatelessWidget {
  const KuryeYetkileriEkrani({
    super.key,
    required this.db,
    this.writable = true,
    required this.rol,
    this.userId,
    this.kuryeAdi,
  });

  final AppDatabase db;
  final bool writable;
  final String? rol;

  /// Verilirse KİŞİ KİPİ: yalnız bu kuryenin ezmeleri düzenlenir. `null` iken bayi varsayılanı.
  final String? userId;

  /// Kişi kipinde başlıkta ve açıklamada geçen ad.
  final String? kuryeAdi;

  bool get _kisiKipi => userId != null;

  /// Kısa ad (ilk sözcük).
  String get _kisaAd {
    final ad = (kuryeAdi ?? '').trim();
    return ad.isEmpty ? 'Kurye' : ad.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final baslik = _kisiKipi ? '$_kisaAd yetkileri' : 'Kurye yetkileri';

    return YoneticiKapisi(
      rol: rol,
      baslik: baslik,
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SipUst(baslik: baslik, onGeri: () => Navigator.of(context).maybePop()),
              Expanded(
                child: _kisiKipi
                    ? KisiselYetkiGovdesi(
                        db: db,
                        userId: userId!,
                        kisaAd: _kisaAd,
                        writable: writable,
                      )
                    : _VarsayilanGovde(db: db, writable: writable),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VarsayilanGovde extends StatefulWidget {
  const _VarsayilanGovde({required this.db, required this.writable});

  final AppDatabase db;
  final bool writable;

  @override
  State<_VarsayilanGovde> createState() => _VarsayilanGovdeState();
}

class _VarsayilanGovdeState extends State<_VarsayilanGovde> {
  late final Stream<KuryeIzinleri> _akis = watchKuryeIzinleri(widget.db);

  Future<void> _yaz(KuryeIzinleri yeni, {String? mesaj}) async {
    if (!widget.writable) {
      SipToast.goster(context, yetkiSaltOkunurUyarisi);
      return;
    }
    await TenantSettingsRepository(widget.db).kuryeIzinleriKaydet(yeni);
    if (mesaj != null && mounted) SipToast.goster(context, mesaj);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<KuryeIzinleri>(
      stream: _akis,
      initialData: KuryeIzinleri.varsayilan,
      builder: (context, snap) {
        final izin = snap.data ?? KuryeIzinleri.varsayilan;
        final acik = kuryeYetkiSatirlari.where((s) => s.oku(izin)).length;
        return SipGovde(
          children: [
            YetkiHeroKarti(
              acikSayi: acik,
              toplam: kuryeYetkiSatirlari.length,
              baslik: 'Varsayılan kurye yetkileri',
              aciklama: 'Bütün kuryeler için varsayılan. Patron ve tezgâh hesapları bundan '
                  'etkilenmez',
            ),
            const SizedBox(height: 20),
            const _AraBaslik('Hızlı şablonlar'),
            _Sablonlar(
              izin: izin,
              onSec: (s) => _yaz(s.izinler, mesaj: '${s.ad} şablonu uygulandı'),
            ),
            for (final kat in kuryeYetkiKategorileri().entries) ...[
              const SizedBox(height: 16),
              YetkiKategoriKarti(
                kategoriAdi: kat.key,
                ozet: '${kat.value.where((s) => s.oku(izin)).length}/${kat.value.length} açık',
                satirlar: [
                  for (final s in kat.value)
                    YetkiAnahtarSatiri(
                      anahtar: s.anahtar,
                      etiket: s.etiket,
                      aciklama: s.aciklama,
                      acik: s.oku(izin),
                      onDegis: (v) => _yaz(s.yaz(izin, v)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            const _KisiselBilgi(),
          ],
        );
      },
    );
  }
}

class _AraBaslik extends StatelessWidget {
  const _AraBaslik(this.metin);

  final String metin;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Text(metin, style: SipText.metin(13, w: 700).copyWith(color: t.muted)),
    );
  }
}

/// 2×2 şablon kutuları; bayi varsayılanıyla birebir eşleşen işaretli.
class _Sablonlar extends StatelessWidget {
  const _Sablonlar({required this.izin, required this.onSec});

  final KuryeIzinleri izin;
  final ValueChanged<KuryeYetkiSablonu> onSec;

  @override
  Widget build(BuildContext context) {
    final s = kuryeYetkiSablonlari;
    Widget kutu(KuryeYetkiSablonu x) => Expanded(child: _SablonKutusu(sablon: x, secili: x.eslesir(izin), onTap: () => onSec(x)));
    return Column(
      children: [
        Row(children: [kutu(s[0]), const SizedBox(width: 8), kutu(s[1])]),
        const SizedBox(height: 8),
        Row(children: [kutu(s[2]), const SizedBox(width: 8), kutu(s[3])]),
      ],
    );
  }
}

class _SablonKutusu extends StatelessWidget {
  const _SablonKutusu({required this.sablon, required this.secili, required this.onTap});

  final KuryeYetkiSablonu sablon;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      selected: secili,
      button: true,
      child: SipDokun(
        onTap: onTap,
        zemin: secili ? t.butter : t.surface,
        basiliZemin: secili ? t.butter : t.surface2,
        radius: BorderRadius.circular(20),
        golge: secili || t.koyu ? null : SipGolge.soft,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(sablon.ad,
                      style: SipText.metin(14, w: 800)
                          .copyWith(color: secili ? t.butterInk : t.ink)),
                ),
                if (secili) SipIcon('Check', boyut: 15, kalinlik: 2.8, renk: t.butterInk),
              ],
            ),
            const SizedBox(height: 2),
            Text('${sablon.aciklama}, ${sablon.acikSayi} yetki',
                style: SipText.metin(12, w: 500)
                    .copyWith(color: secili ? t.butterInk.withValues(alpha: 0.7) : t.muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

/// Varsayılan kipinin altındaki bilgi: kişiye özel yetki nereden verilir.
class _KisiselBilgi extends StatelessWidget {
  const _KisiselBilgi();

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: t.koyu ? null : SipGolge.soft,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle),
            child: SipIcon('UserCog', boyut: 18, renk: t.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kişiye özel yetki',
                    style: SipText.metin(14.5, w: 700).copyWith(color: t.ink)),
                Text('Tek bir kuryeye farklı yetki, Kuryeler sayfasında kuryeye dokunup '
                    'Yetkiler düğmesinden verilir',
                    style: SipText.metin(12.5, w: 500, h: 1.35).copyWith(color: t.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
