// Gün sonu KAPATMA ve ARŞİV DETAYI alt sayfaları — tasarım s-gunsonu.jsx içindeki
// iki `Sheet` + Sipario.html `.kd-*` (kasa devri) ve `.gs-*` sınıfları.
//
// Kapatma sheet'i, gün/kurye hesabını sayılan nakitle mutabık kılıp arşive taşır. FARK ≠ 0
// KAPATMAYI ENGELLEMEZ (BRIEF: eksik para görünür kalmalı) — kanıt olarak arşive yazılır.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'gun_sonu_ozet.dart' show SenkronTazeligi;
import 'isletme_atomlari.dart';
import 'senkron_seridi.dart';
import '../kasa/banknot_sayaci.dart';

// ARŞİV DETAYI AYRI PARÇADA (500 satır kuralı — dosya 569 satıra çıkmıştı): burası bir hesabı
// KAPATIR, orası KAPANMIŞ bir hesabı geri OKUR. `part` seçildi ki bu dosyayı import eden altı
// çağrı yeri hiç değişmesin (`cash_handover_ara_tahsilat.dart` ile aynı desen).
part 'gun_arsiv_detay.dart';

/// Kapatma sheet'inin sonucu: sayılan nakit (girilmediyse null) + not.
@immutable
class KapatmaSonucu {
  const KapatmaSonucu({required this.sayilan, required this.not});

  final int? sayilan;
  final String not;
}

/// Hesabı kapat · kasa devri (prototip `CloseSheet`, Kasa yeniden tasarımı 2026-12-12).
///
/// [beklenen] kasada olması gereken nakittir; sayılan tutar bununla karşılaştırılır.
///
/// ══ SHEET HİÇBİR FORMÜL VE HİÇBİR ANLAM BİLMEZ (lead kararı 2026-08-06) ════════════════════
/// Döküm şöyle çizilir ve tek kuralı vardır: **üst − gider − orta == alt**.
///   • üst   = [tamNakit]    adı [ustEtiket] ile ÇAĞIRANDAN gelir
///   • gider = [giderTutar]  adı [giderEtiket] ile ÇAĞIRANDAN gelir
///   • orta  = [ortaTutar]   adı [ortaEtiket] ile ÇAĞIRANDAN gelir
///   • alt   = [beklenen]    "Beklenen nakit"
///
/// ETİKETLER NEDEN PARAMETRE: her biri kapsama göre BAŞKA BİR ŞEYİ ölçüyor (gün hesabında
/// "Kuryelerde kalan", kurye hesabında "Ara tahsilatla alınan" — zıt yönlü iki büyüklük). Bu
/// etiketleri sheet'in `gunHesabi` bayrağından çıkarmak, anlamı değişen sayıyı eski kelimesiyle
/// taşımaktır. Kopyayı çağıran verir, çünkü anlamı bilen odur.
///
/// [ortaTutar] NEGATİF OLABİLİR ve o zaman satır "+ tutar" olarak çizilir. Kimlik yine aynıdır.
///
/// SATIRLAR (prototip): gün hesabında üç satır da her zaman yazılır; kurye hesabında gider ve
/// orta satır yalnız sıfırdan farklıysa. Sayıların hepsi REPO'DAN gelir; sheet ne toplar ne
/// çıkarır.
///
/// [cerceveNotu] de ÇAĞIRANDAN gelir: kurye kapsamında rakamlar PENCERE çerçevesindendir,
/// arkadaki ekran ise GÜN konuşur. Metin formül iddia etmez, yalnız çerçeveyi söyler.
Future<KapatmaSonucu?> gunKapatmaSheet(
  BuildContext context, {
  required String kapsamAdi,
  required bool gunHesabi,
  required int beklenen,
  required int teslimat,
  int tamNakit = 0,
  String ustEtiket = 'Günün nakdi',
  String? ortaEtiket,
  int ortaTutar = 0,
  int giderTutar = 0,
  String giderEtiket = 'Gider (kasadan çıktı)',
  String? cerceveNotu,
  SenkronTazeligi? senkron,
  bool sayimIstenmiyor = false,
}) {
  return sipSheet<KapatmaSonucu>(
    context,
    baslik: sayimIstenmiyor
        ? '$kapsamAdi kapanışı'
        : (gunHesabi ? 'Günü kapat' : '$kapsamAdi hesabı'),
    alt: sayimIstenmiyor
        ? 'Geçmiş günün kasası bugün sayılamaz. Bu gün sayım olmadan kapanır'
        : gunHesabi
            ? 'Kasadaki nakdi sayın, fark varsa not düşün'
            : '$teslimat teslim · nakdi sayıp hesabı kapatın',
    govde: (ctx) => _KapatmaGovdesi(
      gunHesabi: gunHesabi,
      beklenen: beklenen,
      tamNakit: tamNakit,
      ustEtiket: ustEtiket,
      ortaEtiket: ortaEtiket,
      ortaTutar: ortaTutar,
      giderTutar: giderTutar,
      giderEtiket: giderEtiket,
      cerceveNotu: cerceveNotu,
      senkron: senkron,
      sayimIstenmiyor: sayimIstenmiyor,
    ),
  );
}

class _KapatmaGovdesi extends StatefulWidget {
  const _KapatmaGovdesi({
    required this.gunHesabi,
    required this.beklenen,
    required this.tamNakit,
    required this.ustEtiket,
    required this.ortaEtiket,
    required this.ortaTutar,
    required this.giderTutar,
    required this.giderEtiket,
    required this.cerceveNotu,
    required this.senkron,
    this.sayimIstenmiyor = false,
  });

  final bool gunHesabi;
  final int beklenen;
  final int tamNakit;
  final String ustEtiket;
  final String? ortaEtiket;
  final int ortaTutar;

  /// KASADAN ÇIKAN gider (POZİTİF kuruş; 2026-08-25).
  final int giderTutar;
  final String giderEtiket;

  /// Sheet'in çerçevesi ekranınkiyle çakışmıyorsa bunu söyleyen kısa satır; null ise çizilmez.
  final String? cerceveNotu;

  /// null ise tazelik şeridi hiç çizilmez (çağıran o kapsamda göstermemeye karar vermiştir).
  final SenkronTazeligi? senkron;

  /// GEÇMİŞ GÜN KİPİ (2026-08-21): sayım alanı HİÇ ÇİZİLMEZ ve kapanış `sayilan: null` döner.
  ///
  /// ⚠️ BU BİR KOLAYLIK DEĞİL, MUHASEBE KAPISIDIR. Geçmiş bir günün kasası BUGÜN sayılamaz —
  /// para çoktan çekmeceden çıktı. Sayım kutusu açık bırakılsaydı bayi bugünkü çekmecesini
  /// sayıp üç gün önceki güne yazardı ve `diff` arşive KALICI olarak yanlış donardı.
  final bool sayimIstenmiyor;

  @override
  State<_KapatmaGovdesi> createState() => _KapatmaGovdesiState();
}

class _KapatmaGovdesiState extends State<_KapatmaGovdesi> {
  final _sayilan = TextEditingController();
  final _not = TextEditingController();

  /// Banknot sayacı açık mı? Elle tutar yazılınca kapanır (iki giriş birbirini ezmesin).
  bool _banknot = false;

  @override
  void dispose() {
    _sayilan.dispose();
    _not.dispose();
    super.dispose();
  }

  int? get _sayilanKurus {
    final s = _sayilan.text.trim();
    if (s.isEmpty) return null;
    return kurusaCevir(s);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final sayilan = _sayilanKurus;
    final fark = sayilan == null ? 0 : sayilan - widget.beklenen;
    final hepsi = widget.gunHesabi;
    final orta = widget.ortaEtiket != null && (hepsi || widget.ortaTutar != 0);
    final satirlar = [
      (widget.ustEtiket, sipPara(widget.tamNakit)),
      if (hepsi || widget.giderTutar != 0)
        (widget.giderEtiket, '−${sipPara(widget.giderTutar.abs())}'),
      if (orta)
        (
          widget.ortaEtiket!,
          // İŞARET DEĞERDEN TÜRER: gün kapsamında orta tutar NEGATİF olabilir (kurye dünden
          // taşıdığını bugün teslim etti) — o zaman satır "+" yazar. Kelimeyi çağıran seçer.
          '${widget.ortaTutar < 0 ? '+' : '−'}${sipPara(widget.ortaTutar.abs())}',
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        // TAZELİK EN ÜSTTE: rakamları okumadan ÖNCE görünmeli.
        if (widget.senkron != null)
          SenkronTazeligiSeridi(tazelik: widget.senkron!, yalnizBayatta: widget.gunHesabi),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.br3),
          child: Column(
            children: [
              for (final (etiket, deger) in satirlar)
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: t.ink.withValues(alpha: .06)))),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(etiket,
                            style: SipText.metin(13.5, w: 600).copyWith(color: t.muted)),
                      ),
                      Text(deger, style: SipText.tutar(13.5, w: 800)),
                    ],
                  ),
                ),
              SizedBox(
                height: 56,
                child: Row(
                  children: [
                    Expanded(child: Text('Beklenen nakit', style: SipText.metin(14, w: 700))),
                    Text(sipPara(widget.beklenen),
                        style: SipText.tutar(22, w: 800).copyWith(letterSpacing: -.6)),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (widget.cerceveNotu != null) AlanNotu(widget.cerceveNotu!, tur: AlanNotuTuru.bilgi),

        // GEÇMİŞ GÜNDE SAYIM ALANI HİÇ ÇİZİLMEZ: pasif bir kutu "bir gün açılabilir" der, oysa
        // geçmiş bir günün kasası hiçbir koşulda sayılamaz.
        if (!widget.sayimIstenmiyor) ...[
          SipTutarAlani(
            controller: _sayilan,
            etiket: 'Sayılan nakit',
            klavye: const TextInputType.numberWithOptions(decimal: true),
            girdiFiltreleri: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,]'))],
            otomatikOdak: !_banknot,
            onChanged: (_) => setState(() => _banknot = false),
          ),
          if (_banknot)
            BanknotSayaci(
              onToplam: (lira) => setState(() => _sayilan.text = lira == 0 ? '' : '$lira'),
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: SipDokun(
                onTap: () => setState(() {
                  _banknot = true;
                  _sayilan.clear();
                }),
                zemin: t.ink.withValues(alpha: .06),
                radius: SipRadius.brHap,
                child: SizedBox(
                  height: 36,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        const SipIcon('Banknote', boyut: 15),
                        Text('Banknot banknot say', style: SipText.metin(12.5, w: 700)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (sayilan != null) _FarkHapi(fark: fark),
        ],

        SipFormGrubu(
          children: [
            SipFormSatiri(
              etiket: 'Not (isteğe bağlı)',
              ikon: 'StickyNote',
              controller: _not,
              ipucu: 'Fark açıklaması ya da devreden tutar',
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Kapanış bir özet kaydıdır, para kayıtları değişmez. İstediğinizde geri alabilirsiniz',
            style: SipText.metin(12.5, h: 1.5).copyWith(color: t.muted),
          ),
        ),
        // KAYDIRARAK ONAY (prototip `SlideConfirm`, D.32): kapanış arşive donar; yanlış
        // dokunuşla yazılmamalı. GEÇMİŞ GÜNDE KOŞULSUZ AÇIKTIR; sayım kipinde tutar girilmeden
        // kapatmak arşive "0 sayıldı" diye donan bir yalan üretirdi.
        SipKaydirOnay(
          etiket: widget.sayimIstenmiyor
              ? 'Bu günü kapat'
              : widget.gunHesabi
                  ? '${sipPara(sayilan ?? 0)} ile kapat'
                  : '${sipPara(sayilan ?? 0)} aldım, hesabı kapat',
          pasif: !widget.sayimIstenmiyor && sayilan == null,
          ipucu: 'Önce sayılan nakdi yazın',
          onOnay: () => Navigator.of(context).pop(
            KapatmaSonucu(
              sayilan: widget.sayimIstenmiyor ? null : sayilan,
              not: _not.text.trim(),
            ),
          ),
        ),
      ],
    );
  }
}

/// Sayılan ile beklenen arasındaki fark (prototip: "Tam, fark yok" · "Fazla çıktı" · "Eksik çıktı").
class _FarkHapi extends StatelessWidget {
  const _FarkHapi({required this.fark});

  final int fark;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final (etiket, ikon, zemin, renk) = switch (fark) {
      0 => ('Tam, fark yok', 'Check', t.okSoft, t.ok),
      > 0 => ('Fazla çıktı', 'Plus', t.ton, t.ink),
      _ => ('Eksik çıktı', 'Minus', t.dangerSoft, t.danger),
    };
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: zemin, borderRadius: SipRadius.br18),
      child: Row(
        children: [
          SipIcon(ikon, boyut: 15, kalinlik: 2.6, renk: renk),
          const SizedBox(width: 8),
          Expanded(child: Text(etiket, style: SipText.metin(13.5, w: 700).copyWith(color: renk))),
          if (fark != 0)
            Text(sipPara(fark.abs()), style: SipText.tutar(13.5, w: 700).copyWith(color: renk)),
        ],
      ),
    );
  }
}

/// "45" → 4500 · "45,5" → 4550. Geçersizse null (para: sessiz yuvarlama YOK).
int? kurusaCevir(String metin) {
  final s = metin.trim().replaceAll('.', '');
  if (s.isEmpty) return null;
  final parcalar = s.split(',');
  if (parcalar.length > 2) return null;
  final lira = int.tryParse(parcalar[0].isEmpty ? '0' : parcalar[0]);
  if (lira == null) return null;
  if (parcalar.length == 1) return lira * 100;
  final kurusMetni = parcalar[1];
  if (kurusMetni.isEmpty) return lira * 100;
  if (kurusMetni.length > 2) return null;
  if (int.tryParse(kurusMetni) == null) return null;
  return lira * 100 + int.parse(kurusMetni.padRight(2, '0'));
}

/// ISO8601 → "Bugün 18:05" · "Dün 09:20" · "24.07 18:05" (tasarım `s-gunsonu.jsx:85` `{a.tarih}`).
///
/// Arşiv birden çok günün kapanışını taşır; yalnız saat basılınca (eski `saatBicimiKisa`)
/// satırlar birbirinden ayırt edilemiyordu.
///
/// [bugun] ZORUNLUDUR ve DÜZELTİLMİŞ saatten gelen TR takvim günü olmalıdır
/// (`bugunTrDuzeltilmis`). Eskiden imza `{DateTime? simdi}` idi ve boş bırakılınca CİHAZ saatine
/// düşüyordu: kaydın GÜNÜ düzeltilmiş saatten, "Bugün/Dün" kelimesi cihaz saatinden çıkıyordu —
/// telefonu ileri kurulmuş bayi, bugün kapattığı hesabın altında "Dün 09:20" okuyordu. Varsayılan
/// bırakmıyoruz: sessiz bir yedek, bu kusurun tam olarak nasıl doğduğudur; parametre zorunlu
/// olunca her çağrı yerini derleyici sorar.
String gunSaatBicimi(String iso, {required DateTime bugun}) {
  final t = DateTime.tryParse(iso);
  if (t == null) return iso;
  final tr = t.toUtc().add(kTrOffset); // yalnız SAAT için; gün kararı `trGunu`nun
  final gun = trGunu(t);
  // Fark UTC üzerinden ölçülür: yerel takvimde gün uzunluğu DST'yle 23/25 saate kayabilir ve
  // `inDays` 23 saatlik bir farkı 0 sayardı. Türkiye'de DST yok ama test makinesinde olabilir.
  final fark = DateTime.utc(bugun.year, bugun.month, bugun.day)
      .difference(DateTime.utc(gun.year, gun.month, gun.day))
      .inDays;
  final saat = '${_iki(tr.hour)}:${_iki(tr.minute)}';
  // İleri tarihli kayıt (cihaz saati geri alınmış) gün.ay ile basılır — "-3 gün" saçmalığı yok.
  if (fark == 0) return 'Bugün $saat';
  if (fark == 1) return 'Dün $saat';
  return '${_iki(tr.day)}.${_iki(tr.month)} $saat';
}

String _iki(int n) => n.toString().padLeft(2, '0');
