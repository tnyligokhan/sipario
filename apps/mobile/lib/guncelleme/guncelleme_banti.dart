// Güncelleme kapsülü — prototip `Bands` içindeki güncelleme kapsülü. MÜDAHALESİZ tek satır.
//
// NEDEN DİYALOG DEĞİL: bayi sabah uygulamayı sipariş girmek için açıyor. Ortasına çıkan bir
// güncelleme diyaloğu, o an yapılacak işi bölmektir. Kapsül görünür ama yolu kapatmaz; bayi
// hazır olduğunda dokunur. Güncelleme yoksa hiçbir şey çizilmez (yükseklik sıfır).
//
// "SONRA" (X): kapsül o yapım için kapanır ve AYNI yapımda geri gelmez; daha yeni bir yapım
// yayınlanınca yeniden görünür. Damga cihazda saklanır (`GuncellemeServisi.sonra`).
//
// MAĞAZA DİLİ YOK: "Güncelle / İndir / Kur" serbest; fiyat, abonelik, satın alma sözcüğü ASLA
// (BRIEF mağaza kuralı). Bu kapsül zaten yalnız `saha` kanalında çiziliyor.

import 'package:flutter/material.dart';

import '../theme/components/dokunma.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'guncelleme_servisi.dart';
import 'guncelleme_sozlesmesi.dart';

/// Kapsül O AN çiziliyor mu?
///
/// TEK TANIM: hem kapsülün kendisi hem de kabuk bunu okur (durum çubuğu ikon rengi kapsülün
/// varlığına bakar). İki kopya koşul zamanla ayrışır ve ayrıştığı gün saat/pil okunmaz olur.
bool guncellemeBandiGorunurMu({GuncellemeServisi? servis, bool? kapali}) {
  if (kapali ?? guncellemeKapaliMi) return false;
  final s = servis ?? guncellemeServisi;
  final bilgi = s.bulunan.value;
  if (s.durum.value == GuncellemeDurumu.yok || bilgi == null) return false;
  // İnerken ya da kurulurken kapatılmış olsa bile görünür: süren işi gizlemek yanıltır.
  final suruyor =
      s.durum.value == GuncellemeDurumu.iniyor || s.durum.value == GuncellemeDurumu.kuruluyor;
  return suruyor || s.kapatilanYapim.value != bilgi.yapim;
}

class GuncellemeBanti extends StatelessWidget {
  const GuncellemeBanti({super.key, this.servis, this.kapali, this.ustBosluk = true});

  final GuncellemeServisi? servis;

  /// Derleme sabitini geçersiz kılar (test yolu).
  final bool? kapali;

  /// Durum çubuğu boşluğunu kendisi eklesin mi? Üstünde başka kapsül varsa o ekler.
  final bool ustBosluk;

  @override
  Widget build(BuildContext context) {
    if (kapali ?? guncellemeKapaliMi) return const SizedBox.shrink();
    final s = servis ?? guncellemeServisi;
    return ListenableBuilder(
      listenable: Listenable.merge([s.durum, s.bulunan, s.kapatilanYapim]),
      builder: (context, _) {
        final bilgi = s.bulunan.value;
        if (!guncellemeBandiGorunurMu(servis: s, kapali: kapali) || bilgi == null) {
          return const SizedBox.shrink();
        }
        final kapsul = Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: _Kapsul(servis: s, durum: s.durum.value, bilgi: bilgi),
        );
        return ustBosluk ? SafeArea(bottom: false, child: kapsul) : kapsul;
      },
    );
  }
}

class _Kapsul extends StatelessWidget {
  const _Kapsul({required this.servis, required this.durum, required this.bilgi});

  final GuncellemeServisi servis;
  final GuncellemeDurumu durum;
  final SurumBilgisi bilgi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final iniyor = durum == GuncellemeDurumu.iniyor;
    final kuruluyor = durum == GuncellemeDurumu.kuruluyor;
    final hata = durum == GuncellemeDurumu.hata;
    final suruyor = iniyor || kuruluyor;
    return SipDokun(
      onTap: suruyor ? null : servis.indirVeKur,
      zemin: t.koyu ? t.hero2 : t.ink,
      radius: SipRadius.brHap,
      golge: SipGolge.lift,
      child: ClipRRect(
        borderRadius: SipRadius.brHap,
        child: SizedBox(
          height: 48,
          child: Stack(
            children: [
              if (iniyor)
                ValueListenableBuilder<double>(
                  valueListenable: servis.ilerleme,
                  builder: (_, o, _) => FractionallySizedBox(
                    widthFactor: o.clamp(0, 1),
                    child: const ColoredBox(color: SipTokens.onHeroFill2),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 8, 6),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: hata ? t.danger : t.butter,
                        shape: BoxShape.circle,
                      ),
                      child: suruyor
                          ? SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation(t.butterInk),
                              ),
                            )
                          : SipIcon(hata ? 'RotateCcw' : 'Download',
                              boyut: 16,
                              kalinlik: 2.4,
                              renk: hata ? t.durumInk : t.butterInk),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _Metin(durum: durum, bilgi: bilgi)),
                    if (iniyor)
                      ValueListenableBuilder<double>(
                        valueListenable: servis.ilerleme,
                        builder: (_, o, _) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text('%${(o * 100).round()}',
                              style: SipText.tutar(13, w: 800).copyWith(color: SipTokens.onHero)),
                        ),
                      )
                    else if (kuruluyor)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text('birazdan',
                            style: SipText.metin(12.5, w: 600)
                                .copyWith(color: SipTokens.onHeroMid)),
                      )
                    else ...[
                      _EylemDugmesi(hata: hata),
                      Semantics(
                        button: true,
                        label: 'Sonra',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: servis.sonra,
                          child: const SizedBox.square(
                            dimension: 32,
                            child: Center(
                              child: SipIcon(SipIcons.x, boyut: 15, renk: SipTokens.onHeroSoft),
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _Metin extends StatelessWidget {
  const _Metin({required this.durum, required this.bilgi});

  final GuncellemeDurumu durum;
  final SurumBilgisi bilgi;

  @override
  Widget build(BuildContext context) {
    final stil = SipText.metin(13.5, w: 700).copyWith(color: SipTokens.onHero);
    final baslik = switch (durum) {
      GuncellemeDurumu.iniyor => 'İndiriliyor',
      GuncellemeDurumu.kuruluyor => 'Kurulum başlıyor',
      GuncellemeDurumu.hata => 'İndirme yarım kaldı',
      _ => 'Yeni sürüm hazır',
    };
    // Sürüm YALNIZ "bulundu" hâlinde yazar; yapım numarası hiç yazmaz (makine anahtarıdır).
    return Row(
      children: [
        Flexible(child: Text(baslik, maxLines: 1, overflow: TextOverflow.ellipsis, style: stil)),
        if (durum == GuncellemeDurumu.bulundu) ...[
          const SizedBox(width: 6),
          Text(bilgi.surum,
              style: SipText.tutar(13.5, w: 600).copyWith(color: SipTokens.onHeroMid)),
        ],
      ],
    );
  }
}

/// Tereyağı "Güncelle" düğmesi — indirme ikonu ve eylem sözcüğü. Hata hâlinde "Tekrar dene".
class _EylemDugmesi extends StatelessWidget {
  const _EylemDugmesi({required this.hata});

  final bool hata;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: t.butter, borderRadius: SipRadius.brHap),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SipIcon(hata ? SipIcons.sync : SipIcons.indir,
              boyut: 14, kalinlik: 2.4, renk: t.butterInk),
          const SizedBox(width: 6),
          Text(
            hata ? 'Tekrar dene' : 'Güncelle',
            style: SipText.metin(13, w: 800).copyWith(color: t.butterInk),
          ),
        ],
      ),
    );
  }
}
