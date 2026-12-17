// SİPARİŞ KARTI — prototip `OrderCard` (docs/tasarim/sipario-v2.html).
//
// Üst: müşteri adı · tutar; kalemler · kod; adres. Alt satır: açıkta bekleme süresi (45 dakikayı
// geçince kırmızı "· gecikti"), kapalıda "Teslim 14:32" / "İptal 14:32", gerekirse kurye ve ödeme
// tipi, internete gitmemişse bulut işareti; sağda "Kuryeye ver" ve onay (teslim) düğmesi.
//
// Kart hiçbir şeyi kendisi sorgulamaz: gösterdiği her değer [SiparisKartVerisi] ile gelir, her
// eylem geri çağrımdır. Gezinme ve yetki kararı ekranındır.

import 'package:flutter/material.dart';

import '../../data/tr_gun.dart' show ayniTrGunIso;
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../shell/bugun_ozeti.dart' show kGecikmeEsigi;
import 'gecen_sure_pili.dart' show SureTikleyici;
import 'order_bicim.dart';
import 'order_queries.dart' show OrderListItem;

/// Kartın gösterdiği her şey. Liste kurar, kart çizer.
class SiparisKartVerisi {
  const SiparisKartVerisi({
    required this.item,
    required this.kalemler,
    this.kod,
    this.adres,
    this.kuryeAd,
    this.kapanisZamani,
    this.gonderilmedi = false,
  });

  final OrderListItem item;

  /// "2 × Damacana, 1 × Tüp".
  final String kalemler;

  /// Bayi tercihine göre "#1047" ya da müşteri numarası; yoksa çizilmez.
  final String? kod;

  /// "Lara Cd. No 8, Muratpaşa".
  final String? adres;

  /// Kart kuryeyi göstermeliyse (gruplanmamış listede) kuryenin kısa adı.
  final String? kuryeAd;

  /// Teslim ya da iptal olayının zamanı (ISO).
  final String? kapanisZamani;

  /// Sipariş henüz internete gitmedi (cihazda bekliyor).
  final bool gonderilmedi;

  String get durum => item.order.status;
  bool get acik => durum == 'open';
}

/// Açık siparişin gecikip gecikmediği — ana sayfanın "gecikmede" sayımıyla aynı eşik.
bool siparisGecikti(String occurredAtIso, DateTime simdi) {
  final t = DateTime.tryParse(occurredAtIso);
  return t != null && simdi.difference(t) >= kGecikmeEsigi;
}

const Map<String, String> _odemeIkonu = {
  'nakit': 'Banknote',
  'kart': 'CreditCard',
  'havale': 'Landmark',
  'veresiye': 'NotebookPen',
};

class SiparisKarti extends StatelessWidget {
  const SiparisKarti({
    super.key,
    required this.veri,
    required this.onAc,
    this.durumGoster = false,
    this.onKuryeyeVer,
    this.onTeslim,
  });

  final SiparisKartVerisi veri;
  final VoidCallback onAc;

  /// Aramada farklı durumlar karışık gelir; kart durum pilini de çizer.
  final bool durumGoster;

  /// Kuryesi olmayan açık siparişte "Kuryeye ver". null ise düğme çizilmez (tek kişilik bayi,
  /// atama yetkisi yok).
  final VoidCallback? onKuryeyeVer;

  /// Onay düğmesi. null ise çizilmez (salt-okunur kip, kapalı sipariş).
  final VoidCallback? onTeslim;

  @override
  Widget build(BuildContext context) {
    if (!veri.acik) return _cerceve(context, gecikti: false, simdi: DateTime.now());
    return ValueListenableBuilder<DateTime>(
      valueListenable: SureTikleyici.ornek,
      builder: (context, simdi, _) => _cerceve(
        context,
        gecikti: siparisGecikti(veri.item.order.occurredAt, simdi),
        simdi: simdi,
      ),
    );
  }

  Widget _cerceve(BuildContext context, {required bool gecikti, required DateTime simdi}) {
    final t = context.sip;
    final o = veri.item.order;
    final iptal = veri.durum == 'cancelled';
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: SipRadius.br24,
        boxShadow: t.koyu ? null : SipGolge.soft,
        border: gecikti ? Border.all(color: t.danger.withValues(alpha: 0.4)) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SipDokun(
            onTap: onAc,
            olcekle: true,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        veri.item.customerName ?? 'Tezgâh satışı',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(16, w: 700).copyWith(
                          color: iptal ? t.faint : t.ink,
                          decoration: iptal ? TextDecoration.lineThrough : null,
                          decorationColor: t.faint,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      sipPara(o.totalKurus),
                      style: SipText.tutar(16, w: 800).copyWith(color: t.ink),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        veri.kalemler,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(13).copyWith(color: t.muted),
                      ),
                    ),
                    if (veri.kod != null) ...[
                      const SizedBox(width: 12),
                      Text(veri.kod!, style: SipText.tutar(13, w: 600).copyWith(color: t.faint)),
                    ],
                  ],
                ),
                if (veri.adres != null && veri.adres!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    veri.adres!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(12.5).copyWith(color: t.faint),
                  ),
                ],
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Row(
                children: [
                  if (durumGoster) ...[SipDurumPili(durum: veri.durum), const SizedBox(width: 12)],
                  // Expanded + sola hizalı: Flexible ile Spacer kalan alanı YARI YARIYA bölüyor,
                  // onay düğmesi kartın sağına yaslanmıyordu (golden'da görüldü).
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _AltBilgi(veri: veri, gecikti: gecikti, simdi: simdi),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (veri.acik && onKuryeyeVer != null && o.assignedUserId == null) ...[
                    SipButon(
                      etiket: 'Kuryeye ver',
                      tur: SipButonTuru.ikincil,
                      yukseklik: SipButonBoy.kucuk,
                      genisle: false,
                      yatayPadding: 16,
                      onTap: onKuryeyeVer,
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (veri.acik && onTeslim != null)
                    SipIkonButon(
                      ikon: 'Check',
                      cap: 38,
                      ikonBoyut: 18,
                      tur: SipYuvarlakTur.murekkep,
                      etiket: '${siparisKodu(o.code) ?? ''} teslim et'.trim(),
                      onTap: onTeslim,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Alt satırın sol yanı: süre ya da kapanış saati, kurye, ödeme tipi, bulut işareti.
class _AltBilgi extends StatelessWidget {
  const _AltBilgi({required this.veri, required this.gecikti, required this.simdi});

  final SiparisKartVerisi veri;
  final bool gecikti;
  final DateTime simdi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final o = veri.item.order;
    final stil = SipText.tutar(12.5, w: 700).copyWith(color: t.muted);
    Widget ikonlu(String ikon, String metin, {Color? renk}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SipIcon(ikon, boyut: 14, kalinlik: 2.3, renk: renk ?? t.muted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            metin,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: renk == null ? stil : stil.copyWith(color: renk),
          ),
        ),
      ],
    );
    final parcalar = <Widget>[
      // DEVREDEN SİPARİŞ (2026-12-17): önceki günlerde açılıp hâlâ teslim edilmemiş sipariş bugünün
      // işidir; teslim edilince bugünün teslimatına yazılır. İşaret kartta bunu söyler.
      if (veri.acik && !ayniTrGunIso(o.occurredAt, simdi))
        ikonlu('CalendarClock', 'Devreden', renk: t.ink),
      if (veri.acik)
        ikonlu(
          'Timer',
          '${gecenSure(o.occurredAt, simdi: simdi)}${gecikti ? ' · gecikti' : ''}',
          renk: gecikti ? t.danger : null,
        )
      else
        Text(
          '${veri.durum == 'delivered' ? 'Teslim' : 'İptal'}'
          '${veri.kapanisZamani == null ? '' : ' ${saatBicimi(veri.kapanisZamani!, simdi: simdi)}'}',
          style: stil,
        ),
      if (veri.kuryeAd != null) ikonlu('Moped', veri.kuryeAd!),
      if (o.paymentType != null && veri.durum == 'delivered')
        ikonlu(_odemeIkonu[o.paymentType] ?? 'Banknote', odemeTipiEtiketi(o.paymentType!)),
      if (veri.gonderilmedi)
        Semantics(
          label: 'Cihazda, internet gelince gönderilecek',
          child: SipIcon('CloudOff', boyut: 14, renk: t.danger),
        ),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: parcalar,
    );
  }
}
