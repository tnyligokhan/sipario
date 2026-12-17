// GÜNÜN TESLİMATLARI ve DÖKÜMLER — prototip `KasaDeliveriesPage` ve Kasa'nın "Dökümler"
// kartı (Kasa yeniden tasarımı, 2026-12-12).
//
// Liste TESLİM EDİLEN SİPARİŞLERDİR (eski "Günün teslimatları" bölümü tahsilat satırlarını
// döküyordu ve içine teslim olmayan borç ödemeleri de karışıyordu). Kapsam süzgeci kasa
// rakamlarıyla AYNIDIR: sahibi `teslim eden ?? atanan` (`kapsamaDusuyor`).
//
// SORGU: `idx_orders_status_occurred` durum öneki; aralık TESLİM anındadır, açılışta değil (dün
// açılıp bugün teslim edilen bugünün listesindedir, 2026-12-17). Gün ataması Dart'ta TR saatiyle
// (`kasaGunleri` ile aynı yöntem — damgalar farklı biçimde gelebilir, sınırda gün kaymamalı).
// Müşteri, adres ve kurye adları TOPLU okunur; satır başına sorgu yoktur.

import 'package:drift/drift.dart' show BooleanExpressionOperators, OrderingTerm, Variable;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../../repo/islem_sahibi.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../orders/order_bicim.dart' show odemeTipiEtiketi;
import 'kapatmadan_once.dart' show KasaBolumBasligi;
import 'kasa_hareketleri.dart';

/// Teslim edilmiş bir sipariş satırı.
class TeslimSatiri {
  const TeslimSatiri({
    required this.orderId,
    required this.musteriAd,
    required this.kurus,
    required this.odemeTuru,
    required this.occurredAt,
    this.code,
    this.adres,
    this.kuryeAd,
  });

  final String orderId;
  final int? code;
  final String musteriAd;
  final String? adres;
  final String? kuryeAd;
  final int kurus;
  final String odemeTuru;
  final String occurredAt;
}

/// [gun]de teslim edilen siparişler (yeniden eskiye). Kapsam: [userId] ya da [haric].
Future<List<TeslimSatiri>> gunTeslimleri(
  AppDatabase db,
  DateTime gun, {
  String? userId,
  String? haric,
}) async {
  final bas = trGunBasiUtc(gun);
  final satirlar = await db.customSelect(
    '''
    SELECT id, code, customer_id AS musteri, assigned_user_id AS atanan,
           delivered_by_user_id AS teslimEden, total_kurus AS tutar,
           payment_type AS odeme, COALESCE(delivered_at, occurred_at) AS zaman
      FROM orders
     WHERE status = 'delivered' AND deleted_at IS NULL
       AND COALESCE(delivered_at, occurred_at) >= ? AND COALESCE(delivered_at, occurred_at) < ?
     ORDER BY zaman DESC
    ''',
    variables: [
      Variable<String>(bas.subtract(const Duration(days: 1)).toIso8601String()),
      Variable<String>(bas.add(const Duration(days: 2)).toIso8601String()),
    ],
    readsFrom: {db.orders},
  ).get();
  final anahtar = trGunAnahtari(gun);
  final secilen = [
    for (final r in satirlar)
      if (DateTime.tryParse(r.read<String>('zaman')) case final an?)
        if (trGunAnahtari(trGunu(an)) == anahtar &&
            kapsamaDusuyor(
              siparisSahibi(
                deliveredByUserId: r.readNullable<String>('teslimEden'),
                assignedUserId: r.readNullable<String>('atanan'),
              ),
              userId: userId,
              haric: haric,
            ))
          r,
  ];
  if (secilen.isEmpty) return const [];

  final musteriIdler = {for (final r in secilen) ?r.readNullable<String>('musteri')};
  final kisiIdler = {
    for (final r in secilen)
      ?siparisSahibi(
        deliveredByUserId: r.readNullable<String>('teslimEden'),
        assignedUserId: r.readNullable<String>('atanan'),
      ),
  };
  final musteriler = musteriIdler.isEmpty
      ? const <Customer>[]
      : await (db.select(db.customers)..where((t) => t.id.isIn(musteriIdler))).get();
  final adresler = musteriIdler.isEmpty
      ? const <CustomerAddressesData>[]
      : await (db.select(db.customerAddresses)
            ..where((t) => t.customerId.isIn(musteriIdler) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.isPrimary)]))
          .get();
  final kisiler = kisiIdler.isEmpty
      ? const <User>[]
      : await (db.select(db.users)..where((t) => t.id.isIn(kisiIdler))).get();
  final adMap = {for (final m in musteriler) m.id: m.name};
  final adresMap = <String, String>{};
  for (final a in adresler) {
    adresMap.putIfAbsent(a.customerId, () => a.addressText);
  }
  final kisiMap = {for (final u in kisiler) u.id: u};

  return [
    for (final r in secilen)
      () {
        final musteri = r.readNullable<String>('musteri');
        final sahip = siparisSahibi(
          deliveredByUserId: r.readNullable<String>('teslimEden'),
          assignedUserId: r.readNullable<String>('atanan'),
        );
        final kisi = sahip == null ? null : kisiMap[sahip];
        return TeslimSatiri(
          orderId: r.read<String>('id'),
          code: r.readNullable<int>('code'),
          musteriAd: musteri == null ? 'Tezgâh satışı' : (adMap[musteri] ?? 'Müşteri'),
          adres: musteri == null ? null : adresMap[musteri],
          // Yalnız KURYE adı yazılır; dükkânın kendi teslimi adsız geçer (prototip).
          kuryeAd: kisi != null && kisi.role == 'kurye'
              ? kisi.name.trim().split(RegExp(r'\s+')).first
              : null,
          kurus: r.read<int>('tutar'),
          odemeTuru: r.readNullable<String>('odeme') ?? 'nakit',
          occurredAt: r.read<String>('zaman'),
        );
      }(),
  ];
}

/// "Dökümler" kartı: günün teslimatları ve açık veresiye.
class KasaDokumleri extends StatelessWidget {
  const KasaDokumleri({
    super.key,
    required this.bugunMu,
    required this.teslimAdet,
    this.onTeslimatlar,
    this.veresiyeMusteri = 0,
    this.veresiyeKurus = 0,
    this.onVeresiye,
  });

  final bool bugunMu;
  final int teslimAdet;
  final VoidCallback? onTeslimatlar;

  /// Açık veresiye — yalnız dükkân kapsamında ve bugün (0 ise satır çizilmez).
  final int veresiyeMusteri;
  final int veresiyeKurus;
  final VoidCallback? onVeresiye;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final teslim = teslimAdet > 0;
    final veresiye = veresiyeMusteri > 0;
    if (!teslim && !veresiye) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const KasaBolumBasligi(baslik: 'Dökümler'),
        SipKart(
          radius: SipRadius.br26,
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              if (teslim)
                KasaSatiri(
                  ikon: 'PackageCheck',
                  ikonZemin: t.ton,
                  baslik: bugunMu ? 'Bugünün teslimatları' : 'Günün teslimatları',
                  alt: 'Müşteri, adres, tutar ve ödeme türü',
                  tutar: '$teslimAdet teslim',
                  onTap: onTeslimatlar,
                ),
              if (veresiye)
                KasaSatiri(
                  ikon: 'NotebookPen',
                  ikonZemin: t.dangerSoft,
                  baslik: 'Açık veresiye',
                  alt: '$veresiyeMusteri müşterinin biriken borcu',
                  tutar: sipPara(veresiyeKurus),
                  tutarRengi: t.danger,
                  onTap: onVeresiye,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Günün teslimatları sayfası (prototip `KasaDeliveriesPage`): arama ve ödeme türü süzgeci.
class KasaTeslimatlariSayfasi extends StatefulWidget {
  const KasaTeslimatlariSayfasi({
    super.key,
    required this.db,
    required this.gun,
    required this.baslik,
    this.userId,
    this.haric,
    this.onSiparis,
  });

  final AppDatabase db;
  final DateTime gun;
  final String baslik;
  final String? userId;
  final String? haric;

  /// Bugünün teslimine dokunuş (sipariş ayrıntısı); null = yalnız görüntüleme.
  final void Function(String orderId)? onSiparis;

  @override
  State<KasaTeslimatlariSayfasi> createState() => _KasaTeslimatlariSayfasiState();
}

class _KasaTeslimatlariSayfasiState extends State<KasaTeslimatlariSayfasi> {
  late final Future<List<TeslimSatiri>> _veri =
      gunTeslimleri(widget.db, widget.gun, userId: widget.userId, haric: widget.haric);
  final _arama = TextEditingController();
  String _tur = 'tumu';

  static const _turler = ['nakit', 'kart', 'havale', 'veresiye'];

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  bool _eslesir(TeslimSatiri s) {
    if (_tur != 'tumu' && s.odemeTuru != _tur) return false;
    final q = _arama.text.trim().toLowerCase();
    if (q.isEmpty) return true;
    return s.musteriAd.toLowerCase().contains(q) || '${s.code ?? ''}'.contains(q);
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
            SipUst(baslik: widget.baslik, onGeri: () => Navigator.of(context).maybePop()),
            Expanded(
              child: FutureBuilder<List<TeslimSatiri>>(
                future: _veri,
                builder: (context, snap) {
                  final hepsi = snap.data;
                  if (hepsi == null) return const SizedBox.shrink();
                  final gorunen = hepsi.where(_eslesir).toList();
                  final toplam = gorunen.fold<int>(0, (a, s) => a + s.kurus);
                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(SipSpace.govde, 4, SipSpace.govde, 16),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 16,
                            children: [
                              SipArama(
                                controller: _arama,
                                ipucu: 'Müşteri adı ya da sipariş no',
                                sesli: false,
                                onChanged: (_) => setState(() {}),
                                onTemizle: () => setState(_arama.clear),
                              ),
                              SizedBox(
                                height: 40,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  clipBehavior: Clip.none,
                                  children: [
                                    SipCip(
                                      etiket: 'Tümü',
                                      sayi: hepsi.length,
                                      secili: _tur == 'tumu',
                                      onTap: () => setState(() => _tur = 'tumu'),
                                    ),
                                    for (final tur in _turler)
                                      if (hepsi.any((s) => s.odemeTuru == tur)) ...[
                                        const SizedBox(width: 8),
                                        SipCip(
                                          etiket: odemeTipiEtiketi(tur),
                                          sayi: hepsi.where((s) => s.odemeTuru == tur).length,
                                          secili: _tur == tur,
                                          onTap: () => setState(() => _tur = tur),
                                        ),
                                      ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (gorunen.isEmpty)
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
                          sliver: SliverToBoxAdapter(
                            child: SipKart(
                              radius: SipRadius.br24,
                              child: const SipBosDurum(
                                ikon: 'SearchX',
                                baslik: 'Eşleşen teslim yok',
                                aciklama: 'Aramayı ya da ödeme türünü değiştirin',
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(SipSpace.govde, 0, SipSpace.govde, 48),
                          sliver: DecoratedSliver(
                            decoration: BoxDecoration(
                              color: t.surface,
                              borderRadius: SipRadius.br24,
                              boxShadow: t.koyu ? null : SipGolge.soft,
                            ),
                            sliver: SliverPadding(
                              padding: const EdgeInsets.all(6),
                              sliver: SliverList.builder(
                                itemCount: gorunen.length + 1,
                                itemBuilder: (context, i) => i == gorunen.length
                                    ? _Toplam(adet: gorunen.length, kurus: toplam)
                                    : _TeslimSatiri(
                                        satir: gorunen[i],
                                        onTap: widget.onSiparis == null
                                            ? null
                                            : () => widget.onSiparis!(gorunen[i].orderId),
                                      ),
                              ),
                            ),
                          ),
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
}

class _TeslimSatiri extends StatelessWidget {
  const _TeslimSatiri({required this.satir, this.onTap});

  final TeslimSatiri satir;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final s = satir;
    final (zemin, yazi) = switch (s.odemeTuru) {
      'nakit' => (t.okSoft, t.ok),
      'kart' => (t.ton, t.ink),
      'veresiye' => (t.dangerSoft, t.danger),
      _ => (t.surface2, t.ink),
    };
    final alt = [
      kasaSaat(s.occurredAt),
      if (s.code != null) '#${s.code}',
      ?s.kuryeAd,
      if (s.adres != null && s.adres!.trim().isNotEmpty) s.adres!.trim(),
    ].join(' · ');
    final govde = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.musteriAd,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: SipText.metin(14.5, w: 700)),
                Text(alt,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.tutar(12).copyWith(color: t.muted)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 4,
            children: [
              Text(sipPara(s.kurus), style: SipText.tutar(14.5, w: 800)),
              Container(
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: zemin, borderRadius: SipRadius.brHap),
                child: Text(odemeTipiEtiketi(s.odemeTuru),
                    style: SipText.metin(10.5, w: 700).copyWith(color: yazi)),
              ),
            ],
          ),
        ],
      ),
    );
    if (onTap == null) return govde;
    return SipDokun(onTap: onTap, radius: SipRadius.br18, child: govde);
  }
}

class _Toplam extends StatelessWidget {
  const _Toplam({required this.adet, required this.kurus});

  final int adet;
  final int kurus;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: t.ink.withValues(alpha: .06)))),
      child: Row(
        children: [
          Expanded(
            child: Text('$adet teslim, toplam',
                style: SipText.tutar(12.5, w: 600).copyWith(color: t.muted)),
          ),
          Text(sipPara(kurus), style: SipText.tutar(16, w: 800).copyWith(letterSpacing: -.3)),
        ],
      ),
    );
  }
}
