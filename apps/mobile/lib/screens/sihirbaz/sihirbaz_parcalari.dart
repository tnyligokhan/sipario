// İzin sihirbazının görsel parçaları — prototip `PermWizard` (docs/tasarim/sipario-v2.html).
//
// Davranış `izin_sihirbazi.dart`'ta, adım tanımları `izin_adimlari.dart`'ta.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Bir adımın kullanıcı tarafındaki sonucu.
enum IzinDurumu { bekliyor, verildi, reddedildi }

/// Üstteki parçalı ilerleme: her adım bir çubuk, sağda "Adım k/N".
///
/// Verilen adım mürekkep, reddedilen mercan, şu anki tereyağı, kalanlar soluk.
class SihirbazIlerleme extends StatelessWidget {
  const SihirbazIlerleme({
    super.key,
    required this.durumlar,
    required this.aktif,
    this.onGeri,
  });

  final List<IzinDurumu> durumlar;

  /// Şu anki adımın sırası (0'dan). `durumlar.length` ise deneme adımıdır.
  final int aktif;

  final VoidCallback? onGeri;

  /// İlerleme oranı (0..1) — testler ve erişilebilirlik için.
  double get oran => durumlar.isEmpty ? 1 : ((aktif + 1) / durumlar.length).clamp(0, 1);

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final n = durumlar.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 24, 0),
      child: Row(
        children: [
          if (onGeri != null)
            SipIkonButon(
              ikon: SipIcons.left,
              cap: 40,
              ikonBoyut: 20,
              renk: t.ink,
              etiket: 'Geri',
              tur: SipYuvarlakTur.hayalet,
              onTap: onGeri!,
            )
          else
            const SizedBox(width: 12),
          const SizedBox(width: 4),
          Expanded(
            child: Row(
              children: [
                for (var k = 0; k < n; k++) ...[
                  if (k > 0) const SizedBox(width: 6),
                  Expanded(
                    child: AnimatedContainer(
                      duration: SipHareket.sure(context, const Duration(milliseconds: 300)),
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: SipRadius.brHap,
                        color: switch (durumlar[k]) {
                          IzinDurumu.verildi => t.ink,
                          IzinDurumu.reddedildi => t.danger,
                          IzinDurumu.bekliyor => k == aktif ? t.butter : t.line,
                        },
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            aktif < n ? 'Adım ${aktif + 1}/$n' : 'Deneme',
            style: SipText.tutar(12.5).copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}

/// Adımın büyük ikon kutusu: tereyağı zemin; izin verilince mürekkep zemin + tereyağı tik.
class SihirbazIkonKutusu extends StatelessWidget {
  const SihirbazIkonKutusu({
    super.key,
    required this.ikon,
    this.verildi = false,
    this.zemin,
    this.renk,
  });

  final String ikon;
  final bool verildi;
  final Color? zemin;
  final Color? renk;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: zemin ?? (verildi ? t.ink : t.butter),
        borderRadius: SipRadius.br3,
      ),
      child: SipIcon(
        verildi ? SipIcons.check : ikon,
        boyut: 28,
        kalinlik: 2.1,
        renk: renk ?? (verildi ? t.butter : t.butterInk),
      ),
    );
  }
}

/// "Zorunlu" / "İsteğe bağlı" etiketi.
class SihirbazZorunluluk extends StatelessWidget {
  const SihirbazZorunluluk({super.key, required this.zorunlu});

  final bool zorunlu;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    // Hap yazısı kadar genişler (telefonda görüldü, 2026-12-16): `alignment` verilmiş Container
    // sınırlı genişlikte satırı doldurur, etiket ekran boyu siyah bir şerit oluyordu.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: zorunlu ? t.ink : t.line,
          borderRadius: SipRadius.brHap,
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            zorunlu ? 'Zorunlu' : 'İsteğe bağlı',
            style: SipText.metin(11, w: 700).copyWith(color: zorunlu ? t.bg : t.muted),
          ),
        ),
      ),
    );
  }
}

/// Büyük başlık (26/800).
class SihirbazBaslik extends StatelessWidget {
  const SihirbazBaslik(this.metin, {super.key, this.boyut = 26});

  final String metin;
  final double boyut;

  @override
  Widget build(BuildContext context) => Text(
        metin,
        style: SipText.metin(boyut, w: 800, h: 1.2)
            .copyWith(color: context.sip.ink, letterSpacing: -boyut * .035),
      );
}

/// Açıklama paragrafı (15, sönük).
class SihirbazMetin extends StatelessWidget {
  const SihirbazMetin(this.metin, {super.key});

  final String metin;

  @override
  Widget build(BuildContext context) => Text(
        metin,
        style: SipText.metin(15, h: 1.6).copyWith(color: context.sip.muted),
      );
}

/// Yeşil "İzin verildi" çipi.
class SihirbazVerildi extends StatelessWidget {
  const SihirbazVerildi({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: t.okSoft, borderRadius: SipRadius.brHap),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SipIcon(SipIcons.check, boyut: 15, kalinlik: 2.6, renk: t.ok),
          const SizedBox(width: 8),
          Text('İzin verildi', style: SipText.metin(13, w: 700).copyWith(color: t.ok)),
        ],
      ),
    );
  }
}

/// Adım reddedilince çıkan not: zorunluda mercan, isteğe bağlıda sönük yazı.
class SihirbazReddedildi extends StatelessWidget {
  const SihirbazReddedildi({super.key, required this.zorunlu});

  final bool zorunlu;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: t.dangerSoft, borderRadius: SipRadius.br18),
      child: Text(
        zorunlu
            ? 'Bu izin kartın çalışması için zorunludur'
            : 'Bu izni atladınız. Sonra Menü, Ayarlar bölümünden açabilirsiniz',
        style: SipText.metin(13.5, w: 600, h: 1.5)
            .copyWith(color: zorunlu ? t.danger : t.muted),
      ),
    );
  }
}

/// Pil adımındaki ayar kartı: dokununca sistem ayarını açar; açıldıysa mürekkep zemin.
class SihirbazAyarKarti extends StatelessWidget {
  const SihirbazAyarKarti({
    super.key,
    required this.baslik,
    required this.aciklama,
    required this.acildi,
    required this.onTap,
  });

  final String baslik;
  final String aciklama;
  final bool acildi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: acildi ? t.ink : t.surface,
      radius: SipRadius.br3,
      golge: acildi ? null : SipGolge.soft,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: acildi ? t.butter : t.line,
              shape: BoxShape.circle,
            ),
            child: SipIcon(acildi ? SipIcons.check : 'Settings2',
                boyut: 18, renk: acildi ? t.butterInk : t.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(baslik,
                    style: SipText.metin(15, w: 700).copyWith(color: acildi ? t.bg : t.ink)),
                Text(
                  acildi ? 'Açıldı' : aciklama,
                  style: SipText.metin(12.5)
                      .copyWith(color: acildi ? t.bg.withValues(alpha: .6) : t.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Zeminsiz ikincil metin düğmesi ("Şimdilik atla", "Bu adımı geç", "Yine de devam et").
class SihirbazAtlaButonu extends StatelessWidget {
  const SihirbazAtlaButonu({super.key, required this.etiket, required this.onTap});

  final String etiket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: Colors.transparent,
      basiliZemin: t.surface2,
      radius: SipRadius.brHap,
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Center(
        child: Text(etiket, style: SipText.metin(13.5, w: 700).copyWith(color: t.muted)),
      ),
    );
  }
}

/// Karşılamadaki koyu pano: örnek bir gelen arama kartı ve güvence satırı.
///
/// Kartta gerçek kişi ya da tutar YOKTUR (prototipin örnek verisi taşınmaz, ENVANTER E.3);
/// kart ne göreceğini söyler.
class SihirbazKarsilamaPanosu extends StatelessWidget {
  const SihirbazKarsilamaPanosu({super.key, required this.kurye});

  final bool kurye;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      height: 210,
      decoration: BoxDecoration(
        color: t.koyu ? t.hero2 : t.ink,
        borderRadius: BorderRadius.circular(32),
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: SipRadius.br3,
              boxShadow: SipGolge.lift,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.butter, borderRadius: SipRadius.br14),
                  child: SipIcon(kurye ? 'BellRing' : 'PhoneIncoming',
                      boyut: 20, renk: t.butterInk),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(kurye ? 'Yeni teslimat' : 'Gelen arama',
                          style: SipText.metin(11.5, w: 700).copyWith(color: t.muted)),
                      Text(kurye ? 'Sana sipariş verildi' : 'Müşteriniz ekranda',
                          style: SipText.metin(16, w: 800).copyWith(color: t.ink)),
                      // Prototipin üçüncü satırı ("₺480 borç · 2 Damacana") örnek veri taşır;
                      // burada kartın NE göstereceği yazar, koyu panoda boşluk da kalmaz.
                      Text(kurye ? 'Adres ve tutar hazır' : 'Borcu ve her zamanki siparişi',
                          style: SipText.metin(12.5, w: 700)
                              .copyWith(color: kurye ? t.muted : t.danger)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Row(
            children: [
              const SipIcon('ShieldCheck', boyut: 15, renk: SipTokens.onHeroMid),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  kurye
                      ? 'İzinler yalnız teslimat için kullanılır'
                      : 'İzinler yalnız arayanı tanımak için kullanılır',
                  style: SipText.metin(12.5, w: 600).copyWith(color: SipTokens.onHeroMid),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Deneme adımındaki izin özeti: her satırda izin adı ve Verildi / Eksik / Atlandı.
class SihirbazOzetSatiri extends StatelessWidget {
  const SihirbazOzetSatiri({
    super.key,
    required this.ikon,
    required this.ad,
    required this.verildi,
    required this.zorunlu,
  });

  final String ikon;
  final String ad;
  final bool verildi;
  final bool zorunlu;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            SipIcon(ikon, boyut: 17, renk: t.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(ad,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(14, w: 600).copyWith(color: t.ink)),
            ),
            Text(
              verildi ? 'Verildi' : (zorunlu ? 'Eksik' : 'Atlandı'),
              style: SipText.metin(12.5, w: 700)
                  .copyWith(color: verildi ? t.ok : (zorunlu ? t.danger : t.faint)),
            ),
          ],
        ),
      ),
    );
  }
}
