// Dilim 0 — tasarım sistemi vitrini. Prototipin Bugün ve Teslim ekranlarındaki bileşenleri
// aynı ölçüde dizer; prototip çekimiyle gözle karşılaştırılır (bkz. support/golden_sahnesi.dart).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/theme/components/atoms.dart';
import 'package:sipario/theme/components/states.dart';
import 'package:sipario/theme/tokens.dart';
import 'package:sipario/theme/typography.dart';

import 'support/golden_sahnesi.dart';

class _Vitrin1 extends StatelessWidget {
  const _Vitrin1();

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Scaffold(
      body: SipMeshZemin(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              SipSekmeBaslik(
                ust: 'Cuma, 27 Kasım',
                baslik: 'Merhaba, Hasan',
                sag: [
                  const SipIkonButon(ikon: 'Cloud', etiket: 'Senkron durumu'),
                  const SipIkonButon(ikon: 'Bell', etiket: 'Bildirimler', rozet: '2'),
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.hero, shape: BoxShape.circle),
                    child: Text('HY', style: SipText.metin(13, w: 800).copyWith(color: t.butter)),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: SipArama(
                  controller: _bos,
                  ipucu: 'Kim arıyor? İsim ya da telefon',
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SipBento(
                        koyu: true,
                        ikon: 'ClipboardList',
                        etiket: 'Açık sipariş',
                        yukseklik: 288,
                        govde: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 12),
                            Text('6',
                                style: SipText.tutar(44, w: 800)
                                    .copyWith(color: SipTokens.onHero, height: 1)),
                            Text('₺2.900',
                                style: SipText.metin(13, w: 700)
                                    .copyWith(color: SipTokens.onHeroMid)),
                            const Spacer(),
                            Text('1 gecikmede',
                                style: SipText.metin(12, w: 700).copyWith(color: SipTokens.onHero)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        children: [
                          SipBento(
                              ikon: 'Wallet',
                              etiket: 'Kasadaki nakit',
                              deger: '₺455',
                              alt: '₺915 kuryelerde',
                              yukseklik: 72),
                          SizedBox(height: 10),
                          SipBento(
                              ikon: 'TrendingUp',
                              etiket: 'Bugünkü ciro',
                              deger: '₺1.695',
                              alt: '6 teslim · dün ₺4.930',
                              yukseklik: 72),
                          SizedBox(height: 10),
                          SipBento(
                              ikon: 'NotebookPen',
                              etiket: 'Alacak',
                              deger: '₺4.220',
                              alt: 'bugün ₺120 alındı',
                              yukseklik: 72),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: SipKapsul(
                  ikon: 'CloudOff',
                  metin: 'Bağlantı yok · 2 gündür',
                  meta: 'Ayrıntı',
                ),
              ),
              const SipBolumBaslik('Aktif siparişler', eylem: 'Tümü'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(spacing: 8, runSpacing: 8, children: const [
                  SipCip(etiket: 'Açık', secili: true, sayi: 6),
                  SipCip(etiket: 'Teslim', secili: false, sayi: 6),
                  SipCip(etiket: 'İptal', secili: false, sayi: 1),
                  SipDurumPili(durum: 'open'),
                  SipDurumPili(durum: 'delivered'),
                  SipDurumPili(durum: 'cancelled'),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final _bos = TextEditingController();

class _Vitrin2 extends StatelessWidget {
  const _Vitrin2();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SipUst(baslik: 'Müşteri', onGeri: _hic, onMenu: _hic),
            SipFormGrubu(
              baslik: 'Kişi',
              not: 'Ad ve telefon yeterli, gerisi sonra da eklenir',
              children: [
                SipFormSatiri(
                    etiket: 'Ad soyad ya da işletme',
                    ikon: 'User',
                    controller: TextEditingController(text: 'Ayşe Kaya')),
                SipFormSatiri(
                    etiket: 'Telefon',
                    ikon: 'Phone',
                    hata: 'Bu numara kayıtlı',
                    controller: TextEditingController(text: '0532 418 27 90')),
                SipToggle(
                    etiket: 'Satışta',
                    altEtiket: 'Sipariş ekranında görünür',
                    acik: true,
                    grupta: true,
                    onDegis: (_) {}),
              ],
            ),
            const SizedBox(height: 10),
            SipSecenekler(secenekler: const ['Muratpaşa', 'Konyaaltı', 'Kepez'], secili: 'Muratpaşa', onSec: (_) {}),
            const SizedBox(height: 16),
            SipTutarAlani(controller: TextEditingController(text: '900'), etiket: 'Alınan tutar'),
            const SizedBox(height: 16),
            Row(children: [
              const Expanded(child: SipButon(etiket: 'Vazgeç', tur: SipButonTuru.ikincil, onTap: _hic)),
              const SizedBox(width: 10),
              const Expanded(child: SipButon(etiket: 'Kaydet', onTap: _hic)),
            ]),
            const SizedBox(height: 10),
            const SipButon(etiket: 'Ad ve telefon girin'),
            const SizedBox(height: 10),
            const SipButon(etiket: 'Sipariş', tur: SipButonTuru.butter, ikon: 'Plus', onTap: _hic),
            const SizedBox(height: 16),
            SipKaydirOnay(etiket: '₺800 al, ₺100 borca yaz', onOnay: _hic),
            const SizedBox(height: 10),
            SipKaydirOnay(etiket: 'Teslim et', pasif: true, ipucu: 'Önce ödeme tipini seçin', onOnay: _hic),
            SipBosDurum(
              ikon: 'ClipboardList',
              baslik: 'Açık sipariş yok',
              aciklama: 'Yeni sipariş için sarı artı düğmesine dokunun',
            ),
          ],
        ),
      ),
    );
  }
}

void _hic() {}

void main() {
  testWidgets('vitrin 1 — açık tema', (tester) async {
    await GoldenSahnesi(tester).ciz('d0_vitrin1_acik', const _Vitrin1());
  });
  testWidgets('vitrin 1 — koyu tema', (tester) async {
    await GoldenSahnesi(tester).ciz('d0_vitrin1_koyu', const _Vitrin1(), koyu: true);
  });
  testWidgets('vitrin 2 — açık tema', (tester) async {
    await GoldenSahnesi(tester).ciz('d0_vitrin2_acik', const _Vitrin2(), boyut: const Size(430, 1400));
  });
  testWidgets('vitrin 2 — koyu tema', (tester) async {
    await GoldenSahnesi(tester)
        .ciz('d0_vitrin2_koyu', const _Vitrin2(), koyu: true, boyut: const Size(430, 1400));
  });
}
