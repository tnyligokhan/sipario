// TESLİM ET — prototip `DeliverSheet` (docs/tasarim/sipario-v2.html, dilim 3c).
//
// Başlık "Teslim et", altında "Kuzey Kafe, 6 × Damacana". Sipariş tutarı büyük, yanında müşterinin
// önceki borcu. "Nasıl ödedi": Nakit · Kart · Havale · Veresiye; müşterinin en sık kullandığı
// tipte "genelde" etiketi. Alınan tutar varsayılan tamamıdır, "Farklı tutar" ile değişir (Tam
// tutar · Borcu da kapat · Yuvarla çipleri). Eksik alınırsa "Kalanı iskonto yap" anahtarı çıkar
// (yetkiye bağlı). "Sonuç" kutusu müşterinin borcunun nasıl değişeceğini yazar. Onay kaydırarak.
//
// ÖDEME TİPİ SEÇİMSİZ BAŞLAR (ENVANTER D.16, prototip): kaydırma "Önce ödeme tipini seçin" der.
// 2026-07-26'daki "nakit ön seçili" kararı prototip lehine değişti; "genelde" etiketi sık tipi
// tek bakışta gösterir.
//
// DEFTER KURALLARI DEĞİŞMEDİ (ENVANTER D.17): debit(+tutar), payment(−alınan, ödeme tipiyle),
// discount(−kırılan, ödeme tipsiz, kasaya dokunmaz). Saf kurallar `delivery_rules.dart`ta;
// bu dosya hiçbir şey yazmaz, [TeslimSonucu] döner, yazmayı çağıran yapar.
//
// Prototipteki "Konum teslimle kaydedilir" satırı taşınmadı: teslim konumu henüz kaydedilmiyor
// (ENVANTER A.3 açıkları); yapılmayan bir şeyi söylemek yanlış olur.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'order_queries.dart';
import 'teslim_formu.dart';

export 'delivery_rules.dart';
export 'teslim_formu.dart';

/// Teslim penceresinin sonucu: hangi ödeme tipiyle, NE KADAR tahsil edildi, ne kadar kırıldı.
class TeslimSonucu {
  const TeslimSonucu({required this.odemeTipi, required this.tahsilKurus, this.iskontoKurus = 0});

  /// 'nakit' | 'kart' | 'havale' | 'veresiye'. Hiç para alınmadıysa DAİMA 'veresiye'.
  final String odemeTipi;

  /// Tahsil edilen tutar (kuruş, ≥ 0). 0 = tamamı veresiye.
  final int tahsilKurus;

  /// Kırılan (borç YAZILMAYAN) tutar — pozitif kuruş, 0 = iskonto yok.
  final int iskontoKurus;
}

/// Teslim penceresini açar; onaylanırsa [TeslimSonucu], vazgeçilirse `null`.
///
/// [altBaslik] "Kuzey Kafe, 6 × Damacana". [genelde] müşterinin en sık ödeme tipi (etiket).
/// [iskontoYetkisi] false ise "Kalanı iskonto yap" hiç çıkmaz (2026-08-04 kullanıcı isteği).
Future<TeslimSonucu?> teslimSheetAc(
  BuildContext context, {
  required int toplamKurus,
  required bool musteriVar,
  int oncekiBakiyeKurus = 0,
  bool iskontoYetkisi = true,
  String? altBaslik,
  String? genelde,
}) async {
  final form = TeslimFormu(
    toplamKurus: toplamKurus,
    musteriVar: musteriVar,
    oncekiBakiyeKurus: oncekiBakiyeKurus,
    iskontoYetkisi: iskontoYetkisi,
  );
  final sonuc = await sipSheet<TeslimSonucu>(
    context,
    baslik: 'Teslim et',
    alt: altBaslik ?? (musteriVar ? null : 'Tezgâh satışı'),
    govde: (ctx) => ListenableBuilder(
      listenable: form,
      builder: (ctx, _) => _Govde(form: form, genelde: genelde),
    ),
    altBolum: (ctx) => ListenableBuilder(
      listenable: form,
      builder: (ctx, _) => SipKaydirOnay(
        etiket: form.onayEtiketi,
        ipucu: 'Önce ödeme tipini seçin',
        pasif: form.sonuc == null,
        onOnay: () {
          final s = form.sonuc;
          if (s != null) Navigator.of(ctx).pop(s);
        },
      ),
    ),
  );
  // Form BURADA ATILMAZ: pencere kapanma animasyonu sürerken gövde hâlâ çizilir ve formu dinler;
  // erken dispose "used after being disposed" hatası verir (testte yakalandı). Nesne pencereyle
  // birlikte erişilmez olur ve çöpe gider.
  return sonuc;
}

const Map<String, String> _odemeIkonu = {
  'nakit': 'Banknote',
  'kart': 'CreditCard',
  'havale': 'Landmark',
  'veresiye': 'NotebookPen',
};

class _Govde extends StatelessWidget {
  const _Govde({required this.form, this.genelde});

  final TeslimFormu form;
  final String? genelde;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final f = form;
    final bakiye = f.oncekiBakiyeKurus;
    final sonucGoster =
        f.odeme != null && f.musteriVar && (f.odeme == 'veresiye' || f.fark != 0 || bakiye > 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    Text(
                      'Sipariş tutarı',
                      style: SipText.metin(12.5, w: 600).copyWith(color: t.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sipPara(f.toplamKurus),
                      style: SipText.tutar(34, w: 800).copyWith(color: t.ink, height: 1),
                    ),
                  ],
                ),
              ),
              if (bakiye > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Önceki borç',
                      style: SipText.metin(11.5, w: 600).copyWith(color: t.muted),
                    ),
                    Text(
                      sipPara(bakiye),
                      style: SipText.tutar(15, w: 800).copyWith(color: t.danger),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _baslik(context, 'Nasıl ödedi'),
        const SizedBox(height: 8),
        Semantics(
          container: true,
          label: 'Ödeme tipi',
          child: Row(
            children: [
              for (final (i, tip) in odemeTipleri.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _OdemeKarosu(
                    tip: tip,
                    secili: f.odeme == tip,
                    genelde: genelde == tip && f.odeme != tip,
                    kapali: !odemeTipiSecilebilir(tip, musteriVar: f.musteriVar),
                    onTap: () => f.odemeSec(tip),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!f.musteriVar)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              'Tezgâh satışında veresiye yazılamaz',
              style: SipText.metin(12, w: 500).copyWith(color: t.muted),
            ),
          ),
        if (f.odeme != null && f.odeme != 'veresiye' && f.musteriVar) ...[
          const SizedBox(height: 20),
          if (f.farkliTutar) _FarkliTutar(form: f) else _TamTutar(form: f),
        ],
        if (f.iskontoSorulur && f.fark < 0) ...[
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: t.bg,
              borderRadius: const BorderRadius.all(Radius.circular(22)),
              border: Border.all(color: t.line),
            ),
            child: SipToggle(
              ikon: 'Percent',
              etiket: 'Kalanı iskonto yap',
              altEtiket: '${sipPara(-f.fark)} borç yazılmaz, sipariş kapanır',
              acik: f.iskonto,
              onDegis: f.iskontoDegistir,
            ),
          ),
        ],
        if (f.hata != null) ...[
          const SizedBox(height: 8),
          Text(f.hata!, style: SipText.metin(12.5, w: 600).copyWith(color: t.danger)),
        ],
        if (sonucGoster) ...[
          const SizedBox(height: 20),
          _baslik(context, 'Sonuç'),
          const SizedBox(height: 8),
          _SonucKutusu(form: f),
        ],
      ],
    );
  }

  Widget _baslik(BuildContext context, String metin) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Text(metin, style: SipText.metin(12.5, w: 700).copyWith(color: context.sip.muted)),
  );
}

class _OdemeKarosu extends StatelessWidget {
  const _OdemeKarosu({
    required this.tip,
    required this.secili,
    required this.genelde,
    required this.kapali,
    required this.onTap,
  });

  final String tip;
  final bool secili;
  final bool genelde;
  final bool kapali;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final karo = Semantics(
      button: true,
      selected: secili,
      enabled: !kapali,
      child: SipDokun(
        onTap: kapali ? null : onTap,
        zemin: secili ? t.hero : t.bg,
        radius: const BorderRadius.all(Radius.circular(22)),
        kenarlik: secili ? null : Border.all(color: t.line),
        olcekle: true,
        child: SizedBox(
          height: 80,
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: secili ? t.butter : t.surface,
                  shape: BoxShape.circle,
                ),
                child: SipIcon(_odemeIkonu[tip]!, boyut: 17, renk: secili ? t.butterInk : t.ink),
              ),
              const SizedBox(height: 6),
              Text(
                odemeTipiEtiketi(tip),
                style: SipText.metin(12.5, w: 700).copyWith(color: secili ? Colors.white : t.ink),
              ),
            ],
          ),
        ),
      ),
    );
    return Opacity(
      opacity: kapali ? 0.35 : 1,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          karo,
          if (genelde)
            Positioned(
              top: -7,
              child: IgnorePointer(
                child: SipPil(etiket: 'genelde', renk: t.butterInk, zemin: t.butter),
              ),
            ),
        ],
      ),
    );
  }
}

class _TamTutar extends StatelessWidget {
  const _TamTutar({required this.form});

  final TeslimFormu form;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      height: 60,
      padding: const EdgeInsets.fromLTRB(16, 0, 6, 0),
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: const BorderRadius.all(Radius.circular(22)),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Alınan tutar', style: SipText.metin(11.5, w: 600).copyWith(color: t.muted)),
                Text(
                  '${sipPara(form.toplamKurus)}, tamamı',
                  style: SipText.tutar(16, w: 800).copyWith(color: t.ink),
                ),
              ],
            ),
          ),
          SipButon(
            etiket: 'Farklı tutar',
            tur: SipButonTuru.beyaz,
            yukseklik: SipButonBoy.kucuk,
            genisle: false,
            yatayPadding: 14,
            onTap: form.farkliTutarAc,
          ),
        ],
      ),
    );
  }
}

class _FarkliTutar extends StatelessWidget {
  const _FarkliTutar({required this.form});

  final TeslimFormu form;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final f = form;
    final bakiye = f.oncekiBakiyeKurus;
    final hizli = <(String, int)>[
      ('Tam tutar', f.toplamKurus),
      if (bakiye > 0) ('Borcu da kapat', f.toplamKurus + bakiye),
      if (f.toplamKurus % 5000 != 0 && f.toplamKurus > 5000)
        ('Yuvarla', (f.toplamKurus ~/ 5000) * 5000),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SipTutarAlani(
          controller: f.tutar,
          etiket: 'Alınan tutar',
          otomatikOdak: true,
          klavye: const TextInputType.numberWithOptions(decimal: true),
          girdiFiltreleri: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,]'))],
          onChanged: (_) => f.tutarDegisti(),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (etiket, kurus) in hizli)
              SipDokun(
                onTap: () => f.tutarYaz(kurus),
                zemin: f.alinan == kurus ? t.hero : t.bg,
                radius: SipRadius.brHap,
                kenarlik: f.alinan == kurus ? null : Border.all(color: t.line),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '$etiket '),
                      TextSpan(
                        text: sipPara(kurus),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  style: SipText.tutar(
                    12.5,
                    w: 700,
                  ).copyWith(color: f.alinan == kurus ? Colors.white : t.ink),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SonucKutusu extends StatelessWidget {
  const _SonucKutusu({required this.form});

  final TeslimFormu form;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final f = form;
    final bakiye = f.oncekiBakiyeKurus;
    final yeni = f.yeniBakiye;
    final fark = f.fark;
    final iskontoMu = f.iskonto && f.iskontoSorulur;
    final borcMetni = yeni > 0 && yeni == bakiye
        ? '${sipPara(bakiye)}, değişmez'
        : yeni > 0
        ? '${sipPara(bakiye)} → ${sipPara(yeni)}'
        : yeni < 0
        ? '${sipPara(-yeni)} alacaklı'
        : (bakiye > 0 ? '${sipPara(bakiye)} → kapandı' : 'Borcu yok');
    Widget satir(String etiket, String deger, {Color? renk}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(etiket, style: SipText.metin(13.5, w: 600).copyWith(color: t.muted)),
          ),
          Text(deger, style: SipText.tutar(14.5, w: 700).copyWith(color: renk ?? t.ink)),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: const BorderRadius.all(Radius.circular(22)),
        border: Border.all(color: t.line),
      ),
      child: Column(
        children: [
          if (f.odeme == 'veresiye')
            satir('Borca yazılan', sipPara(f.toplamKurus), renk: t.danger)
          else ...[
            satir('Alınan, ${odemeTipiEtiketi(f.odeme!).toLowerCase()}', sipPara(f.alinan ?? 0)),
            if (fark < 0)
              satir(
                iskontoMu ? 'İskonto' : 'Borca yazılan',
                sipPara(-fark),
                renk: iskontoMu ? null : t.danger,
              )
            else if (fark > 0)
              satir('Önceki borçtan düşülen', sipPara(fark), renk: t.ok),
          ],
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: satir(
              'Müşterinin borcu',
              borcMetni,
              renk: yeni > bakiye ? t.danger : (yeni < bakiye ? t.ok : null),
            ),
          ),
        ],
      ),
    );
  }
}
