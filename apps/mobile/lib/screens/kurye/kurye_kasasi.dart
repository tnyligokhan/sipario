// KURYENİN KASAM SEKMESİ — prototip `CourierCash` (docs/tasarim/sipario-v2.html).
//
// Sıra: "Bugün / Kasam" başlığı · tereyağı "Üstümdeki nakit" kartı · ödeme türlerine göre
// döküm · saha giderleri · bilgi notu · devir durumu.
//
// KURYE KENDİ KASASINI DEVREDEMEZ (ENVANTER D.49): prototipteki kaydırmalı "nakdi devret"
// düğmesi TAŞINMAZ. Devir patronun sayımıyla yazılır (Kasa ve Kuryeler sayfalarındaki "Hepsini
// aldım"); kuryenin kendi telefonundan yazdığı bir devir, sayılmamış parayı kasaya girmiş
// gösterirdi. Kurye burada yalnız durumu görür: devredilmediyse "gün sonunda devret" bilgisi,
// devredildiyse yeşil onay.
//
// Rakamlar `kurye_verisi.dart`tan gelir; nakit patronun gördüğü rakamın aynısıdır.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../rehber/rehber_hedef.dart';
import '../../repo/gider_onayi.dart' show GiderOnayDurumu;
import '../../repo/gider_repository.dart' show GiderSatiri;
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../orders/order_bicim.dart' show odemeTipiEtiketi, saatBicimi;
import 'kurye_verisi.dart';

class KuryeKasasiEkrani extends StatefulWidget {
  const KuryeKasasiEkrani({
    super.key,
    required this.db,
    required this.kuryeId,
    required this.basHarf,
    required this.onMenu,
    this.onGiderEkle,
  });

  final AppDatabase db;

  /// Oturumdaki kurye; kimlik henüz inmediyse null ve kart sıfırla bekler.
  final String? kuryeId;
  final String basHarf;
  final VoidCallback onMenu;

  /// Saha gideri yetkisi yoksa (ya da salt okunur kipte) null; "Gider ekle" çizilmez.
  final VoidCallback? onGiderEkle;

  @override
  State<KuryeKasasiEkrani> createState() => _KuryeKasasiEkraniState();
}

class _KuryeKasasiEkraniState extends State<KuryeKasasiEkrani> {
  Stream<KuryeKasasi>? _akis;
  String? _akisKurye;

  Stream<KuryeKasasi>? _kasa() {
    final id = widget.kuryeId;
    if (id == null) return null;
    if (_akis == null || _akisKurye != id) {
      _akisKurye = id;
      _akis = watchKuryeKasasi(widget.db, id);
    }
    return _akis;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<KuryeKasasi>(
      stream: _kasa(),
      builder: (context, snap) {
        final k = snap.data ?? const KuryeKasasi();
        final giderEkle = k.devredildi ? null : widget.onGiderEkle;
        final giderBolumu = widget.onGiderEkle != null || k.giderler.isNotEmpty;
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
                child: SipSekmeBaslik(
                  ust: 'Bugün',
                  baslik: 'Kasam',
                  sag: [SipMenuDugmesi(basHarf: widget.basHarf, onTap: widget.onMenu)],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 0),
              sliver: SliverToBoxAdapter(child: _NakitKarti(k: k)),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 0),
              sliver: SliverToBoxAdapter(child: _Dokum(k: k)),
            ),
            if (giderBolumu) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 8),
                sliver: SliverToBoxAdapter(child: _GiderBasi(onEkle: giderEkle)),
              ),
              if (k.giderler.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde + 4),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Benzin, tamir gibi masraflar nakdinden düşer',
                      style: SipText.metin(12.5).copyWith(color: context.sip.muted),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
                  sliver: SliverList.builder(
                    itemCount: k.giderler.length,
                    itemBuilder: (context, i) => _GiderSatiri(
                      g: k.giderler[i],
                      ilk: i == 0,
                      son: i == k.giderler.length - 1,
                    ),
                  ),
                ),
            ],
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(SipSpace.govde + 4, 20, SipSpace.govde + 4, 0),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Kart ve havale doğrudan işletmeye geçer. Veresiye müşterinin hesabına '
                  'yazılır, kasaya girmez',
                  style: SipText.metin(12.5, h: 1.5).copyWith(color: context.sip.muted),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 0),
              sliver: SliverToBoxAdapter(child: _DevirDurumu(k: k)),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 144)),
          ],
        );
      },
    );
  }
}

/// Tereyağı "Üstümdeki nakit" kartı.
class _NakitKarti extends StatelessWidget {
  const _NakitKarti({required this.k});

  final KuryeKasasi k;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final soluk = t.butterInk.withValues(alpha: 0.6);
    final alt = k.devredildi
        ? '${sipPara(k.alinanKurus)} kasaya devredildi'
        : '${k.nakitTeslimSayisi} nakit teslimden'
            '${k.alinanKurus > 0 ? ', ${sipPara(k.alinanKurus)} ara tahsilatla alındı' : ''}';
    return RehberHedef(
      id: 'kurye.kasa',
      child: Container(
        padding: const EdgeInsets.all(SipSpace.govde),
        decoration: BoxDecoration(color: t.butter, borderRadius: SipRadius.br4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Üstümdeki nakit', style: SipText.metin(13, w: 600).copyWith(color: soluk)),
            Text(
              sipPara(k.devredildi ? 0 : k.nakitKurus),
              style: SipText.tutar(40, w: 800).copyWith(color: t.butterInk, letterSpacing: 40 * -0.045),
            ),
            Text(alt, style: SipText.metin(13, w: 600).copyWith(color: soluk)),
          ],
        ),
      ),
    );
  }
}

const Map<String, String> _odemeIkonu = {
  'nakit': 'Banknote',
  'kart': 'CreditCard',
  'havale': 'Landmark',
  'veresiye': 'NotebookPen',
};

/// Ödeme türlerine göre bugünkü teslimler (dört satır, sabit uzunluk).
class _Dokum extends StatelessWidget {
  const _Dokum({required this.k});

  final KuryeKasasi k;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipKart(
      radius: SipRadius.br24,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < k.dokum.length; i++)
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: SipSpace.x3),
              decoration: BoxDecoration(
                border: i == k.dokum.length - 1 ? null : Border(bottom: BorderSide(color: t.line)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.surface2, shape: BoxShape.circle),
                    child: SipIcon(_odemeIkonu[k.dokum[i].tur] ?? 'Banknote', boyut: 16, renk: t.ink),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: odemeTipiEtiketi(k.dokum[i].tur)),
                        TextSpan(
                          text: ' · ${k.dokum[i].adet} teslim',
                          style: SipText.metin(14.5, w: 500).copyWith(color: t.muted),
                        ),
                      ]),
                      style: SipText.metin(14.5, w: 600).copyWith(color: t.ink),
                    ),
                  ),
                  Text(
                    sipPara(k.dokum[i].kurus),
                    style: SipText.tutar(15, w: 800).copyWith(color: t.ink),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _GiderBasi extends StatelessWidget {
  const _GiderBasi({required this.onEkle});

  final VoidCallback? onEkle;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: [
          Expanded(
            child: Text('Saha giderleri', style: SipText.metin(13, w: 700).copyWith(color: t.muted)),
          ),
          if (onEkle != null)
            SipDokun(
              onTap: onEkle,
              zemin: t.surface2,
              radius: SipRadius.brHap,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SipIcon('Plus', boyut: 14, renk: t.ink),
                  const SizedBox(width: 4),
                  Text('Gider ekle', style: SipText.metin(12.5, w: 700).copyWith(color: t.ink)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _GiderSatiri extends StatelessWidget {
  const _GiderSatiri({required this.g, required this.ilk, required this.son});

  final GiderSatiri g;
  final bool ilk;
  final bool son;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    const r = Radius.circular(SipRadius.r3);
    final aciklama = (g.aciklama ?? '').trim();
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.x3),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.vertical(top: ilk ? r : Radius.zero, bottom: son ? r : Radius.zero),
        border: son ? null : Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              aciklama.isNotEmpty ? aciklama : (g.kategori ?? 'Gider'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.metin(14, w: 600).copyWith(color: t.ink),
            ),
          ),
          // Gider onayı (2026-12-17): kurye kararın nerede olduğunu kendi kasasında görür.
          Text(
            [
              saatBicimi(g.occurredAt),
              if (g.onayBekliyor) 'onay bekliyor',
              if (g.onay == GiderOnayDurumu.onaylandi && !g.iptalEdildi) 'onaylandı',
              if (g.iptalEdildi) 'iptal edildi',
            ].join(' · '),
            style: SipText.tutar(12, w: 400).copyWith(color: t.muted),
          ),
          const SizedBox(width: 12),
          Text(
            '−${sipPara(g.kurus)}',
            style: SipText.tutar(14, w: 800).copyWith(color: t.danger),
          ),
        ],
      ),
    );
  }
}

/// Devir durumu: devredildiyse yeşil onay, değilse "gün sonunda devret" bilgisi (D.49).
class _DevirDurumu extends StatelessWidget {
  const _DevirDurumu({required this.k});

  final KuryeKasasi k;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    if (k.devredildi) {
      return Container(
        padding: const EdgeInsets.all(SipSpace.x3),
        decoration: BoxDecoration(color: t.okSoft, borderRadius: SipRadius.br3),
        child: Row(
          children: [
            SipIcon('CircleCheck', boyut: 20, renk: t.ok),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Kasa devredildi, patron gün sonunda kontrol eder',
                style: SipText.metin(14, w: 700).copyWith(color: t.ok),
              ),
            ),
          ],
        ),
      );
    }
    if (k.nakitKurus <= 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'Devredilecek nakit yok',
          textAlign: TextAlign.center,
          style: SipText.metin(13.5, w: 600).copyWith(color: t.muted),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(SipSpace.x3),
      decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.br3),
      child: Row(
        children: [
          SipIcon('HandCoins', boyut: 20, renk: t.ink),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Gün sonunda ${sipPara(k.nakitKurus)} nakdi patrona devret, devri patron kendi '
              'telefonundan alır',
              style: SipText.metin(13.5, w: 600, h: 1.4).copyWith(color: t.ink),
            ),
          ),
        ],
      ),
    );
  }
}
