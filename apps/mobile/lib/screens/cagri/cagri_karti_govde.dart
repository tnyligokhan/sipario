// Çağrı ekranının GÖVDE KUTULARI ve ALT DÜĞMELERİ — prototip `CallScreen`.
//
// Kutu: `rounded-[22px] bg-white/[.07] p-4`, etiket `11.5px bold beyaz %45 büyük harf`.
// Sıra: Adres → Bakiye + (Son ödeme | Son sipariş) ikilisi. Alt şerit: "Aynısını gönder"
// (her zamanki sipariş varsa), "Farklı sipariş"/"Sipariş aç" ve "Müşteri kartı". Kayıtsız
// numarada "Sipariş aç ve kaydet", "Yalnız müşteri olarak kaydet", "Kişisel numara…".

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'cagri_ayrinti.dart';
import 'cagri_karti_baslik.dart';
import 'cagri_model.dart';

/// Prototip `box`: %7 beyaz zemin, 22 köşe, 16 iç boşluk.
class CagriKutu extends StatelessWidget {
  const CagriKutu({super.key, required this.child, this.zemin = CagriRenk.kutu});

  final Widget child;
  final Color zemin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: zemin, borderRadius: BorderRadius.circular(22)),
      child: child,
    );
  }
}

/// Prototip `lbl`: 11.5 punto, kalın, beyaz %45, büyük harf, geniş aralık.
class CagriEtiket extends StatelessWidget {
  const CagriEtiket(this.metin, {super.key, this.renk = CagriRenk.yazi45});

  final String metin;
  final Color renk;

  @override
  Widget build(BuildContext context) => Text(
        trBuyuk(metin),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: SipText.metin(11.5, w: 700).copyWith(color: renk, letterSpacing: .92),
      );
}

/// Adres kutusu: adres + ilçe, müşteri notu (tereyağı), konum durumu.
class CagriAdresKutusu extends StatelessWidget {
  const CagriAdresKutusu({super.key, required this.kisi});

  final CagriKisi kisi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final adres = kisi.adres?.trim();
    final ilce = kisi.ilce?.trim();
    final not = kisi.not?.trim();
    return CagriKutu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const CagriEtiket('Adres'),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              text: adres == null || adres.isEmpty ? 'Adres girilmemiş' : adres,
              children: [
                if (ilce != null && ilce.isNotEmpty)
                  TextSpan(
                    text: ', $ilce',
                    style: SipText.metin(15.5, w: 600).copyWith(color: CagriRenk.yazi55),
                  ),
              ],
            ),
            style: SipText.metin(15.5, w: 700, h: 1.35).copyWith(color: CagriRenk.yazi),
          ),
          if (not != null && not.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: SipIcon('StickyNote', boyut: 15, renk: t.butter),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(not,
                      style: SipText.metin(13.5, w: 600, h: 1.35).copyWith(color: t.butter)),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SipIcon(kisi.konumVar ? 'MapPinCheck' : 'MapPinOff',
                  boyut: 13, renk: CagriRenk.yazi50),
              const SizedBox(width: 6),
              Text(
                kisi.konumVar ? 'Konum kayıtlı' : 'Konum alınmamış',
                style: SipText.metin(12.5, w: 600).copyWith(color: CagriRenk.yazi50),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bakiye + ikinci kutu. Açık sipariş varken ikinci kutu "Son ödeme"dir (açık siparişi zaten
/// sarı kutu anlatıyor), yoksa "Son sipariş" (prototip).
class CagriBakiyeIkilisi extends StatelessWidget {
  const CagriBakiyeIkilisi({super.key, required this.kisi, required this.ayrinti, this.simdi});

  final CagriKisi kisi;
  final CagriAyrinti ayrinti;

  /// Yalnız test içindir ("Bugün 10:24" sabitlensin).
  final DateTime? simdi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final bal = kisi.bakiyeKurus;
    final bakiye = _Hucre(
      etiket: 'Bakiye',
      deger: bal > 0 ? sipPara(bal) : bal < 0 ? sipPara(-bal) : 'Temiz',
      degerRengi: bal > 0 ? t.danger : CagriRenk.yazi,
      alt: bal > 0 ? 'borcu var' : bal < 0 ? 'alacağı var' : 'borcu yok',
    );
    final ikinci = ayrinti.acikSiparis != null ? _sonOdeme() : _sonSiparis();
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: bakiye),
          const SizedBox(width: 12),
          Expanded(child: ikinci),
        ],
      ),
    );
  }

  Widget _sonOdeme() {
    final o = ayrinti.sonOdeme;
    return _Hucre(
      etiket: 'Son ödeme',
      deger: o == null ? '—' : sipPara(o.tutarKurus),
      alt: o == null ? 'Kayıtlı ödeme yok' : '${o.tarih} · ${o.odemeEtiketi}',
    );
  }

  Widget _sonSiparis() {
    final s = kisi.sonSiparis;
    if (s == null) return const _Hucre(etiket: 'Son sipariş', deger: '—', alt: 'Siparişi yok');
    final z = s.zaman;
    final ref = (simdi ?? DateTime.now()).toLocal();
    final bugun = z != null && z.year == ref.year && z.month == ref.month && z.day == ref.day;
    final deger = z == null
        ? '—'
        : bugun
            ? 'Bugün ${cagriSaatMetni(z, simdi: ref)}'
            : cagriSaatMetni(z, simdi: ref);
    return _Hucre(
      etiket: 'Son sipariş',
      deger: deger,
      alt: [if (s.kod != null) '#${s.kod}', s.durumSozcugu].join(' · '),
    );
  }
}

class _Hucre extends StatelessWidget {
  const _Hucre({required this.etiket, required this.deger, required this.alt, this.degerRengi});

  final String etiket;
  final String deger;
  final String alt;
  final Color? degerRengi;

  @override
  Widget build(BuildContext context) {
    return CagriKutu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CagriEtiket(etiket),
          const SizedBox(height: 6),
          Text(
            deger,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SipText.tutar(20, w: 800)
                .copyWith(color: degerRengi ?? CagriRenk.yazi, height: 1.2),
          ),
          const SizedBox(height: 2),
          Text(
            alt,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SipText.metin(12, w: 600).copyWith(color: CagriRenk.yazi50),
          ),
        ],
      ),
    );
  }
}

/// Alt düğme şeridi. Bir eylemin geri çağrısı null ise o düğme çizilmez (yetki kabukta).
class CagriEylemler extends StatelessWidget {
  const CagriEylemler({
    super.key,
    required this.kisi,
    this.tekrarToplamKurus,
    this.onTekrar,
    this.onSiparis,
    this.onDefter,
    this.onYeniSiparis,
    this.onKaydet,
    this.onMuaf,
  });

  final CagriKisi kisi;

  /// Her zamanki siparişin tutarı; null ise "Aynısını gönder" çizilmez.
  final int? tekrarToplamKurus;
  final VoidCallback? onTekrar;
  final VoidCallback? onSiparis;

  /// "Müşteri kartı": müşterinin sayfası (eylem adı geçmişten `defter` kaldı).
  final VoidCallback? onDefter;

  /// Kayıtsız numara: "Sipariş aç ve kaydet".
  final VoidCallback? onYeniSiparis;
  final VoidCallback? onKaydet;
  final VoidCallback? onMuaf;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: CagriRenk.ayrac)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: kisi.kayitli ? _kayitli(context) : _kayitsiz(context),
      ),
    );
  }

  List<Widget> _kayitli(BuildContext context) {
    final t = context.sip;
    final tekrar = tekrarToplamKurus != null && onTekrar != null;
    return [
      if (tekrar) ...[
        SipDokun(
          onTap: onTekrar,
          zemin: t.butter,
          radius: SipRadius.brHap,
          olcekle: true,
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.only(left: 24, right: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Aynısını gönder',
                        style: SipText.metin(16, w: 800).copyWith(color: t.butterInk)),
                  ),
                  Text(sipPara(tekrarToplamKurus!),
                      style: SipText.tutar(15, w: 800).copyWith(color: t.butterInk)),
                  const SizedBox(width: 12),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: t.hero, shape: BoxShape.circle),
                    child: Center(
                      child: SipIcon('Repeat', boyut: 19, kalinlik: 2.4, renk: t.butter),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
      Row(
        children: [
          if (onSiparis != null)
            Expanded(
              child: CagriHapDugme(
                ikon: 'ClipboardPlus',
                metin: tekrar ? 'Farklı sipariş' : 'Sipariş aç',
                sari: !tekrar,
                onTap: onSiparis,
              ),
            ),
          if (onSiparis != null && onDefter != null) const SizedBox(width: 10),
          if (onDefter != null)
            Expanded(
              child: CagriHapDugme(ikon: 'IdCard', metin: 'Müşteri kartı', onTap: onDefter),
            ),
        ],
      ),
    ];
  }

  List<Widget> _kayitsiz(BuildContext context) => [
        if (onYeniSiparis != null) ...[
          CagriHapDugme(
            ikon: 'ClipboardPlus',
            metin: 'Sipariş aç ve kaydet',
            sari: true,
            buyuk: true,
            onTap: onYeniSiparis,
          ),
          const SizedBox(height: 10),
        ],
        if (onKaydet != null)
          CagriHapDugme(ikon: 'UserPlus', metin: 'Yalnız müşteri olarak kaydet', onTap: onKaydet),
        if (onMuaf != null)
          SipDokun(
            onTap: onMuaf,
            radius: SipRadius.brHap,
            child: SizedBox(
              height: 44,
              child: Center(
                child: Text(
                  'Kişisel numara, bir daha gösterme',
                  style: SipText.metin(13.5, w: 600).copyWith(color: CagriRenk.yazi55),
                ),
              ),
            ),
          ),
      ];
}

/// Prototip `Pill`: tereyağı (birincil) ya da cam (ikincil), `md` 48 px; [buyuk] 64 px (`h-16`).
/// Yazı prototipte `font-semibold` (600).
class CagriHapDugme extends StatelessWidget {
  const CagriHapDugme({
    super.key,
    required this.ikon,
    required this.metin,
    this.onTap,
    this.sari = false,
    this.buyuk = false,
  });

  final String ikon;
  final String metin;
  final VoidCallback? onTap;
  final bool sari;
  final bool buyuk;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final renk = sari ? t.butterInk : CagriRenk.yazi;
    return SipDokun(
      onTap: onTap,
      zemin: sari ? t.butter : CagriRenk.cam,
      basiliZemin: sari ? null : CagriRenk.camBasili,
      radius: SipRadius.brHap,
      olcekle: true,
      child: SizedBox(
        height: buyuk ? 64 : 48,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SipIcon(ikon, boyut: buyuk ? 20 : 17, kalinlik: buyuk ? 2.3 : 2, renk: renk),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  metin,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(buyuk ? 16 : 14.5, w: 600)
                      .copyWith(color: renk),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
