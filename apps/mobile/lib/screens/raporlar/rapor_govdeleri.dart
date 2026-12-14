// RAPOR GÖVDELERİ — prototip `ReportPage` içindeki beş `body` (dilim 7). Her rapor bir
// [RaporGovdesi] alt sınıfıdır ve sayfaya SLIVER listesi verir: uzun listeler (ürünler,
// kuryeler) tembel kurulur, kısa bloklar tek kutudur.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../kasa/bugunun_ozeti.dart' show odemeRengi;
import 'rapor_parcalari.dart';
import 'rapor_satirlari.dart';
import 'rapor_sayfasi.dart';
import 'rapor_verisi.dart';

const raporOdemeEtiketleri = {
  'nakit': 'Nakit',
  'kart': 'Kart',
  'havale': 'Havale',
  'veresiye': 'Veresiye',
};

/// Bir raporun gövdesi.
abstract class RaporGovdesi {
  RaporGovdesi(this.veri, this.bugun);

  factory RaporGovdesi.icin(
    RaporTuru tur, {
    required RaporSayfaVerisi veri,
    required DateTime bugun,
    void Function(String musteriId)? onMusteri,
    void Function()? onBorclular,
  }) => switch (tur) {
    RaporTuru.satis => _SatisGovdesi(veri, bugun),
    RaporTuru.urun => _UrunGovdesi(veri, bugun),
    RaporTuru.kurye => _KuryeGovdesi(veri, bugun),
    RaporTuru.musteri => _MusteriGovdesi(veri, bugun, onMusteri),
    RaporTuru.tahsilat => _TahsilatGovdesi(veri, bugun, onBorclular),
  };

  final RaporSayfaVerisi veri;
  final DateTime bugun;

  RaporOzeti get r => veri.kiyas.simdi;
  RaporOzeti get p => veri.kiyas.onceki;

  List<Widget> slivers(BuildContext context);

  static Widget kutu(Widget w) => SliverToBoxAdapter(child: w);
}

class _SatisGovdesi extends RaporGovdesi {
  _SatisGovdesi(super.veri, super.bugun);

  @override
  List<Widget> slivers(BuildContext context) {
    final t = context.sip;
    final odeme = r.odeme;
    final toplam = odeme.values.fold<int>(0, (s, v) => s + v);
    int yuzde(int v) => toplam == 0 ? 0 : (v * 100 / toplam).round();
    return [
      RaporGovdesi.kutu(
        RaporKpiSirasi(
          kpiler: [
            RaporKpi(
              etiket: 'Ciro',
              deger: sipPara(r.ciro),
              degisim: yuzdeDegisim(r.ciro, p.ciro),
              koyu: true,
            ),
            RaporKpi(
              etiket: 'Teslim edilen sipariş',
              deger: '${r.teslim}',
              degisim: yuzdeDegisim(r.teslim, p.teslim),
            ),
            RaporKpi(
              etiket: 'Ortalama sepet',
              deger: sipPara(r.ortalama),
              degisim: yuzdeDegisim(r.ortalama, p.ortalama),
            ),
            RaporKpi(
              etiket: 'İptal',
              deger: '${r.iptal} sipariş',
              degisim: yuzdeDegisim(r.iptal, p.iptal),
              ters: true,
            ),
          ],
        ),
      ),
      if (r.gunler.length > 1)
        RaporGovdesi.kutu(
          RaporKarti(
            baslik: 'Günlük ciro',
            child: RaporGunCubuklari(
              gunler: r.gunler,
              deger: (g) => g.ciro,
              bicim: sipPara,
              bugun: bugun,
            ),
          ),
        ),
      RaporGovdesi.kutu(
        RaporKarti(
          baslik: 'Ödeme türleri',
          sag: sipPara(toplam),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              if (toplam > 0)
                ClipRRect(
                  borderRadius: SipRadius.brHap,
                  child: SizedBox(
                    height: 14,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 3,
                      children: [
                        for (final tur in RaporOzeti.odemeSirasi)
                          if ((odeme[tur] ?? 0) > 0)
                            Expanded(
                              flex: odeme[tur]!,
                              child: ColoredBox(color: odemeRengi(t, tur)),
                            ),
                      ],
                    ),
                  ),
                ),
              Column(
                spacing: 10,
                children: [
                  for (final tur in RaporOzeti.odemeSirasi)
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: odemeRengi(t, tur),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            raporOdemeEtiketleri[tur]!,
                            style: SipText.metin(13.5, w: 600),
                          ),
                        ),
                        Text(
                          '%${yuzde(odeme[tur] ?? 0)}',
                          style: SipText.tutar(12.5).copyWith(color: t.faint),
                        ),
                        SizedBox(
                          width: 92,
                          child: Text(
                            sipPara(odeme[tur] ?? 0),
                            textAlign: TextAlign.right,
                            style: SipText.tutar(14, w: 800),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ];
  }
}

class _UrunGovdesi extends RaporGovdesi {
  _UrunGovdesi(super.veri, super.bugun);

  @override
  List<Widget> slivers(BuildContext context) {
    final t = context.sip;
    final satirlar = r.urunler;
    final adet = satirlar.fold<int>(0, (s, x) => s + x.adet);
    final toplam = satirlar.fold<int>(0, (s, x) => s + x.kurus);
    return [
      RaporGovdesi.kutu(
        RaporKpiSirasi(
          kpiler: [
            RaporKpi(etiket: 'Satılan adet', deger: '$adet', koyu: true),
            RaporKpi(etiket: 'Ürün çeşidi', deger: '${satirlar.length}'),
          ],
        ),
      ),
      // Ürün listesi kartın İÇİNDE tembel kurulur: kart zemini [DecoratedSliver]dır.
      DecoratedSliver(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: const BorderRadius.all(Radius.circular(26)),
          boxShadow: t.koyu ? null : SipGolge.soft,
        ),
        sliver: SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList.builder(
            itemCount: satirlar.isEmpty ? 2 : satirlar.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: RaporKartBasligi(
                    baslik: 'Ürünler',
                    sag: 'Ciroya göre',
                  ),
                );
              }
              if (satirlar.isEmpty) {
                return Text(
                  'Bu aralıkta satış yok',
                  style: SipText.metin(13).copyWith(color: t.muted),
                );
              }
              final x = satirlar[i - 1];
              return Padding(
                padding: EdgeInsets.only(top: i == 1 ? 0 : 16),
                child: RaporUrunSatiri(
                  sira: i,
                  urun: x,
                  oran: toplam == 0 ? 0 : x.kurus / toplam,
                ),
              );
            },
          ),
        ),
      ),
    ];
  }
}

class _KuryeGovdesi extends RaporGovdesi {
  _KuryeGovdesi(super.veri, super.bugun);

  @override
  List<Widget> slivers(BuildContext context) {
    final t = context.sip;
    final ks = r.kuryeler;
    final teslim = ks.fold<int>(0, (s, k) => s + k.teslim);
    return [
      RaporGovdesi.kutu(
        RaporKpiSirasi(
          kpiler: [
            RaporKpi(etiket: 'Toplam teslim', deger: '$teslim', koyu: true),
            RaporKpi(
              etiket: 'Kuryelerin topladığı nakit',
              deger: sipPara(ks.fold<int>(0, (s, k) => s + k.nakit)),
            ),
          ],
        ),
      ),
      if (ks.isEmpty)
        RaporGovdesi.kutu(
          RaporKarti(
            child: Text(
              'Bu aralıkta teslim yok',
              style: SipText.metin(13).copyWith(color: t.muted),
            ),
          ),
        )
      else
        SliverList.separated(
          itemCount: ks.length,
          separatorBuilder: (_, _) => const SizedBox(height: 16),
          itemBuilder: (context, i) =>
              RaporKuryeKarti(kurye: ks[i], toplam: teslim),
        ),
    ];
  }
}

class _MusteriGovdesi extends RaporGovdesi {
  _MusteriGovdesi(super.veri, super.bugun, this.onMusteri);

  final void Function(String musteriId)? onMusteri;

  @override
  List<Widget> slivers(BuildContext context) {
    final t = context.sip;
    final ms = r.musteriler;
    return [
      RaporGovdesi.kutu(
        RaporKpiSirasi(
          kpiler: [
            RaporKpi(
              etiket: 'Sipariş veren',
              deger: '${ms.length}',
              koyu: true,
            ),
            RaporKpi(etiket: 'Yeni müşteri', deger: '${r.yeniMusteri}'),
            RaporKpi(
              etiket: 'Tekrar alan',
              deger: ms.isEmpty
                  ? '—'
                  : '%${(r.tekrarAlan * 100 / ms.length).round()}',
            ),
          ],
        ),
      ),
      RaporGovdesi.kutu(
        RaporKarti(
          baslik: 'En çok alanlar',
          sag: 'Tutara göre',
          child: ms.isEmpty
              ? Text(
                  'Bu aralıkta sipariş yok',
                  style: SipText.metin(13).copyWith(color: t.muted),
                )
              : Column(
                  spacing: 4,
                  children: [
                    for (var i = 0; i < ms.length && i < 10; i++)
                      RaporMusteriSatiri(
                        sira: i + 1,
                        musteri: ms[i],
                        onTap: onMusteri,
                      ),
                  ],
                ),
        ),
      ),
    ];
  }
}

class _TahsilatGovdesi extends RaporGovdesi {
  _TahsilatGovdesi(super.veri, super.bugun, this.onBorclular);

  final void Function()? onBorclular;

  @override
  List<Widget> slivers(BuildContext context) {
    final t = context.sip;
    final net = r.alacakDegisimi;
    final artti = net > 0;
    final renk = artti ? t.danger : t.ok;
    return [
      RaporGovdesi.kutu(
        RaporKpiSirasi(
          kpiler: [
            RaporKpi(
              etiket: 'Veresiyeye yazılan',
              deger: sipPara(r.veresiye),
              degisim: yuzdeDegisim(r.veresiye, p.veresiye),
              ters: true,
            ),
            RaporKpi(
              etiket: 'Tahsil edilen',
              deger: sipPara(r.tahsilat),
              degisim: yuzdeDegisim(r.tahsilat, p.tahsilat),
            ),
          ],
        ),
      ),
      RaporGovdesi.kutu(
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: artti ? t.dangerSoft : t.okSoft,
            borderRadius: const BorderRadius.all(Radius.circular(22)),
          ),
          child: Row(
            spacing: 12,
            children: [
              SipIcon(
                artti ? 'TrendingUp' : 'TrendingDown',
                boyut: 20,
                renk: renk,
              ),
              Expanded(
                child: Text(
                  net > 0
                      ? 'Bu aralıkta alacak ${sipPara(net)} arttı'
                      : net < 0
                      ? 'Bu aralıkta alacak ${sipPara(-net)} azaldı'
                      : 'Bu aralıkta alacak değişmedi',
                  style: SipText.metin(13.5, w: 600),
                ),
              ),
            ],
          ),
        ),
      ),
      if (r.gunler.length > 1)
        RaporGovdesi.kutu(
          RaporKarti(
            baslik: 'Günlük veresiye ve tahsilat',
            child: RaporCiftCubuk(gunler: r.gunler),
          ),
        ),
      if (veri.toplamAlacak != null)
        RaporGovdesi.kutu(
          SipDokun(
            onTap: onBorclular,
            radius: const BorderRadius.all(Radius.circular(22)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(Radius.circular(22)),
                boxShadow: t.koyu ? null : SipGolge.soft,
              ),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bugünkü toplam alacak',
                          style: SipText.metin(14.5, w: 700),
                        ),
                        Text(
                          'Borçlular sayfasında ayrıntı',
                          style: SipText.metin(12.5).copyWith(color: t.muted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    sipPara(veri.toplamAlacak!),
                    style: SipText.tutar(17, w: 800).copyWith(color: t.danger),
                  ),
                  if (onBorclular != null)
                    SipIcon('ChevronRight', boyut: 17, renk: t.faint),
                ],
              ),
            ),
          ),
        ),
    ];
  }
}
