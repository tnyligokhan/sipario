// AYARLAR SAYFASININ ÖĞELERİ ve araması (dilim 8, prototip `SettingsPage`).
//
// Her ayar bir [AyarOgesi]dir: hangi grupta durduğu, başlığı, alt başlığı ve ARAMA anahtarları.
// Satırın kendisi `kur` ile çizilir; sipariş kodu ya da arayan tanıma gibi kendi durumunu
// taşıyan satırlar da aynı listeye böyle girer. Arama başlık + alt başlık + anahtar + grup
// üzerinde Türkçe katlanmış metinle yapılır ("iban", "ses", "kurye").

import 'package:flutter/material.dart';

import '../../../data/ad_anahtari.dart';
import '../../../theme/components/atoms.dart';
import '../../../theme/icons.dart';
import '../../../theme/tokens.dart';
import '../../../theme/typography.dart';
import '../isletme_atomlari.dart';

/// Ayarlar sayfasından KABUĞUN açtığı sayfalar. Kapılar kabuktadır: çekmeceyle aynı
/// fonksiyondan geçer, iki giriş iki ayrı yetkiyle açılmaz.
enum AyarHedefi {
  isletme,
  urunler,
  mesajlar,
  giderKategorileri,
  muaf,
  kuryeler,
  kuryeYetkileri,
  hesap,
  yardim,
}

/// Tek bir ayar satırı.
class AyarOgesi {
  const AyarOgesi({
    required this.grup,
    required this.baslik,
    required this.kur,
    this.alt = '',
    this.anahtar = '',
  });

  /// Kart başlığı: İşletme, Tanımlamalar, Ekip, Bildirimler, Uygulama, Hesap.
  final String grup;
  final String baslik;
  final String alt;

  /// Ekranda görünmeyen arama sözcükleri.
  final String anahtar;
  final WidgetBuilder kur;

  bool eslesir(String katlanmisArama) =>
      adAnahtari('$baslik $alt $anahtar $grup').contains(katlanmisArama);
}

/// Aramaya göre süzülmüş, grup sırası korunmuş öğeler.
class AyarListesi {
  AyarListesi(this.hepsi);

  final List<AyarOgesi> hepsi;

  Map<String, List<AyarOgesi>> gruplar(String arama) {
    final q = adAnahtari(arama);
    final sonuc = <String, List<AyarOgesi>>{};
    for (final o in hepsi) {
      if (q.isEmpty || o.eslesir(q)) (sonuc[o.grup] ??= []).add(o);
    }
    return sonuc;
  }
}

/// Grup başlığı + beyaz kart.
class AyarGrubu extends StatelessWidget {
  const AyarGrubu({super.key, required this.baslik, required this.ogeler, this.renk});

  final String baslik;
  final List<AyarOgesi> ogeler;
  final Color? renk;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Text(baslik, style: SipText.metin(13, w: 700).copyWith(color: renk ?? t.muted)),
        ),
        AyarKarti(satirlar: [for (final o in ogeler) Builder(builder: o.kur)]),
      ],
    );
  }
}

/// Arayan tanıma durum kartı. Hazırsa koyu, eksikse uyarı tonunda; durum bilinmiyorsa
/// çağıran kartı hiç çizmez (uydurma "hazır" yazılmaz).
class ArayanDurumKarti extends StatelessWidget {
  const ArayanDurumKarti({super.key, required this.hazir, required this.onTap});

  final bool hazir;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final yazi = hazir ? t.surface : t.ink;
    return SipDokun(
      onTap: onTap,
      zemin: hazir ? t.koyu ? t.surface2 : t.ink : t.danger.withValues(alpha: 0.10),
      radius: const BorderRadius.all(Radius.circular(26)),
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        SipIkonKutu(
          ikon: hazir ? 'ShieldCheck' : 'ShieldAlert',
          cap: 48,
          ikonBoyut: 22,
          zemin: hazir ? t.butter : t.danger,
          renk: hazir ? t.butterInk : Colors.white,
          radius: 24,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(hazir ? 'Arayan tanıma hazır' : 'Arayan tanıma kaçırabilir',
                style: SipText.metin(16, w: 800).copyWith(color: t.koyu ? t.ink : yazi)),
            Text(
              hazir
                  ? 'Telefon çaldığında müşteri kartı çıkar'
                  : 'Telefon izinleri eksik, kurulumu yeniden yapın',
              style: SipText.metin(12.5, w: 500).copyWith(
                  color: hazir && !t.koyu ? t.surface.withValues(alpha: 0.6) : t.muted),
            ),
          ]),
        ),
        SipIcon(SipIcons.chevR, boyut: 17, renk: hazir && !t.koyu ? t.surface : t.faint),
      ]),
    );
  }
}

/// 2×2 kısayol kutusu (prototipte İşletme · Kuryeler · Bildirimler · Mesajlar).
class AyarKisayolu extends StatelessWidget {
  const AyarKisayolu({
    super.key,
    required this.ikon,
    required this.baslik,
    required this.alt,
    required this.onTap,
  });

  final String ikon;
  final String baslik;
  final String alt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: t.surface,
      radius: const BorderRadius.all(Radius.circular(22)),
      golge: t.koyu ? null : SipGolge.soft,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SipIkonKutu(
            ikon: ikon, cap: 40, ikonBoyut: 18, zemin: t.butter, renk: t.butterInk, radius: 20),
        const SizedBox(height: 10),
        Text(baslik, style: SipText.metin(14.5, w: 700).copyWith(color: t.ink)),
        Text(alt,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SipText.metin(12, w: 500).copyWith(color: t.muted)),
      ]),
    );
  }
}
