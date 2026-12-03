// "SİPARİŞİ KONTROL ET" — prototip `Composer` sepet penceresi (dilim 4, 2026-12-03).
//
// Eski üçüncü adımın yerini alır: alttan açılan pencere, altında "Mehmet Demir, Lara Cd. …".
// Kurye notu; ürünler (adet düğmeleri, ürün notu, yetkiliye iskonto) ve "Sepeti boşalt"; kurye
// seçimi 2×2 ("Sonra seçerim" · kuryeler "N açık siparişi var" · "Ben götürürüm"); sipariş notu.
// Alt düğme: "2 ürün, Mehmet · ₺240 · Siparişi aç".
//
// KURYE SEÇİMİ İSTEĞE BAĞLI (ENVANTER D.18): "Sonra seçerim" seçilen sipariş listede "Kuryesi
// yok" grubunda bekler (2026-08-13 zorunluluğu prototip lehine değişti). Tezgâh satışında ve
// atama yetkisi olmayan rolde bölüm hiç çizilmez.
//
// Pencere sepetin SAHİBİ DEĞİLDİR: [SiparisKontrolu] form ekranının işlemlerini taşır, sepet
// değiştikçe [SiparisKontrolu.degisim] haber verir ve pencere yeniden çizilir.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'order_parts.dart' show LineDraft;
import 'pos_catalog.dart' show AdetDugmeleri;

part 'siparis_kontrol_kurye.dart';

/// Pencerenin form ekranıyla sözleşmesi (parametre nesnesi).
class SiparisKontrolu {
  const SiparisKontrolu({
    required this.degisim,
    required this.satirlar,
    required this.toplamKurus,
    required this.nereye,
    required this.ilkAd,
    required this.not,
    required this.adetDegis,
    required this.adetYaz,
    required this.sil,
    required this.notYaz,
    required this.bosalt,
    this.iskonto,
    this.kuryeNotu,
    this.kuryeSecimi,
  });

  final Listenable degisim;
  final List<LineDraft> Function() satirlar;
  final int Function() toplamKurus;

  /// Pencere başlığının altı ("Mehmet Demir, Lara Cd. No 8").
  final String nereye;

  /// Alt düğmedeki ilk ad ("Mehmet").
  final String ilkAd;
  final TextEditingController not;
  final void Function(int i, int delta) adetDegis;
  final void Function(int i) adetYaz;
  final void Function(int i) sil;
  final void Function(int i) notYaz;
  final VoidCallback bosalt;

  /// Satır iskontosu — yalnız yetkiliye.
  final void Function(int i)? iskonto;
  final String? kuryeNotu;

  /// null = kurye bölümü çizilmez (tezgâh, kurye rolü, tek kişilik bayi).
  final KuryeSecimi? kuryeSecimi;
}

/// 2×2 kurye seçiminin verisi.
class KuryeSecimi {
  const KuryeSecimi({
    required this.kuryeler,
    required this.acikSayilari,
    required this.secili,
    required this.sec,
    this.benId,
  });

  final List<User> kuryeler;
  final Map<String, int> acikSayilari;
  final String? Function() secili;
  final ValueChanged<String?> sec;
  final String? benId;
}

/// Pencereyi açar; "Siparişi aç"a basılırsa true.
Future<bool> siparisKontrolAc(BuildContext context, SiparisKontrolu k) async {
  final sonuc = await sipSheet<bool>(
    context,
    baslik: 'Siparişi kontrol et',
    alt: k.nereye,
    tam: true,
    govde: (ctx) => ListenableBuilder(
      listenable: k.degisim,
      builder: (ctx, _) => _Govde(k: k),
    ),
    altBolum: (ctx) => ListenableBuilder(
      listenable: k.degisim,
      builder: (ctx, _) => _AcDugmesi(k: k),
    ),
  );
  return sonuc == true;
}

class _Govde extends StatelessWidget {
  const _Govde({required this.k});

  final SiparisKontrolu k;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final satirlar = k.satirlar();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if ((k.kuryeNotu ?? '').trim().isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: t.butter.withValues(alpha: 0.4),
              borderRadius: SipRadius.br18,
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'Kurye notu ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: k.kuryeNotu!.trim()),
                ],
              ),
              style: SipText.metin(13).copyWith(color: t.ink),
            ),
          ),
          const SizedBox(height: 24),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text('Ürünler', style: SipText.metin(12.5, w: 700).copyWith(color: t.muted)),
              ),
              if (satirlar.isNotEmpty)
                SipDokun(
                  onTap: k.bosalt,
                  radius: SipRadius.brHap,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Text(
                    'Sepeti boşalt',
                    style: SipText.metin(12.5, w: 600).copyWith(color: t.danger),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (satirlar.isEmpty)
          const SipBosDurumKutusu()
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: t.bg,
              borderRadius: const BorderRadius.all(Radius.circular(22)),
              border: Border.all(color: t.line),
            ),
            child: Column(
              children: [
                for (var i = 0; i < satirlar.length; i++) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                  _Satir(k: k, i: i, l: satirlar[i]),
                ],
              ],
            ),
          ),
        if (k.kuryeSecimi != null) ...[
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Kim götürecek',
              style: SipText.metin(12.5, w: 700).copyWith(color: t.muted),
            ),
          ),
          const SizedBox(height: 8),
          _KuryeIzgarasi(s: k.kuryeSecimi!),
        ],
        const SizedBox(height: 24),
        SipFormGrubu(
          baslik: 'Sipariş notu',
          children: [
            SipFormSatiri(
              etiket: 'Not',
              ikon: 'MessageSquareText',
              controller: k.not,
              ipucu: 'Örn. kapıcıya bırakılabilir',
            ),
          ],
        ),
      ],
    );
  }
}

/// Boş sepet kutusu.
class SipBosDurumKutusu extends StatelessWidget {
  const SipBosDurumKutusu({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: const BorderRadius.all(Radius.circular(22)),
      ),
      child: Column(
        children: [
          Text('Sepet boş', style: SipText.metin(16, w: 700).copyWith(color: t.ink)),
          const SizedBox(height: 4),
          Text('Katalogdan ürün ekleyin', style: SipText.metin(13.5).copyWith(color: t.muted)),
        ],
      ),
    );
  }
}

class _Satir extends StatelessWidget {
  const _Satir({required this.k, required this.i, required this.l});

  final SiparisKontrolu k;
  final int i;
  final LineDraft l;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final alt = l.serbest
        ? 'tek seferlik · ${sipPara(l.netKurus)}'
        : '${l.qty} × ${sipPara(l.birimFiyat)} = ${sipPara(l.netKurus)}'
              '${l.secimOzeti.isEmpty ? '' : ' · ${l.secimOzeti}'}'
              '${l.iskontoKurus > 0 ? ' · iskonto ${sipPara(l.iskontoKurus)}' : ''}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(14.5, w: 700).copyWith(color: t.ink),
                    ),
                    Text(alt, style: SipText.tutar(12.5, w: 600).copyWith(color: t.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (l.serbest)
                SipIkonButon(
                  ikon: 'Trash2',
                  cap: 36,
                  ikonBoyut: 15,
                  etiket: '${l.name} sil',
                  onTap: () => k.sil(i),
                )
              else
                AdetDugmeleri(
                  adet: l.qty,
                  ad: l.name,
                  acik: true,
                  onAzalt: () => k.adetDegis(i, -1),
                  onArtir: () => k.adetDegis(i, 1),
                  onAdet: () => k.adetYaz(i),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              _KucukCip(
                ikon: 'StickyNote',
                etiket: l.notVar ? l.note!.trim() : 'Ürün notu',
                dolu: l.notVar,
                onTap: () => k.notYaz(i),
              ),
              if (k.iskonto != null)
                _KucukCip(
                  ikon: 'Percent',
                  etiket: l.iskontoKurus > 0 ? 'İskonto ${sipPara(l.iskontoKurus)}' : 'İskonto',
                  dolu: l.iskontoKurus > 0,
                  onTap: () => k.iskonto!(i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KucukCip extends StatelessWidget {
  const _KucukCip({
    required this.ikon,
    required this.etiket,
    required this.dolu,
    required this.onTap,
  });

  final String ikon;
  final String etiket;
  final bool dolu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: dolu ? t.butter.withValues(alpha: 0.6) : null,
      radius: SipRadius.brHap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SipIcon(ikon, boyut: 13, renk: dolu ? t.ink : t.muted),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              etiket,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.metin(12, w: 600).copyWith(color: dolu ? t.ink : t.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _AcDugmesi extends StatelessWidget {
  const _AcDugmesi({required this.k});

  final SiparisKontrolu k;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final satirlar = k.satirlar();
    final adet = satirlar.fold(0, (s, l) => s + l.qty);
    final aktif = satirlar.isNotEmpty;
    return Opacity(
      opacity: aktif ? 1 : 0.4,
      child: Semantics(
        button: true,
        enabled: aktif,
        label: 'Siparişi aç',
        excludeSemantics: true,
        child: SipDokun(
          onTap: aktif ? () => Navigator.of(context).pop(true) : null,
          zemin: t.hero,
          radius: SipRadius.brHap,
          padding: const EdgeInsets.fromLTRB(24, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$adet ürün, ${k.ilkAd}',
                      style: SipText.tutar(
                        11.5,
                        w: 600,
                      ).copyWith(color: Colors.white.withValues(alpha: 0.6)),
                    ),
                    Text(
                      sipPara(k.toplamKurus()),
                      style: SipText.tutar(20, w: 800).copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(color: t.butter, borderRadius: SipRadius.brHap),
                child: Row(
                  children: [
                    Text(
                      'Siparişi aç',
                      style: SipText.metin(15, w: 800).copyWith(color: t.butterInk),
                    ),
                    const SizedBox(width: 8),
                    SipIcon('Check', boyut: 18, kalinlik: 2.6, renk: t.butterInk),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sepet değişimini pencereye bildiren basit sayaç.
class SepetDegisimi extends ChangeNotifier {
  void haberVer() => notifyListeners();
}
