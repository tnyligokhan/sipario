// HARİTADA KİŞİ GRUPLARI — patron hem kendi siparişlerini hem kuryelerinkini AYRIŞTIRILMIŞ
// görür (kullanıcı kararı 2026-09-29).
//
// ══ AYRIŞTIRMA NASIL GÖRÜNÜR ════════════════════════════════════════════════════════════════
//  • RENK: her kişinin durakları kendi renginde; kuryenin canlı konum pini de aynı renkte.
//    Patron "mavi pinler Ali'nin" diye okur, pine dokunmadan kimde olduğunu bilir.
//  • NUMARA: her kişinin rotası 1'den başlar. Tek sıra (1..20) üç kişinin rotasını tek rota
//    gibi gösterirdi; oysa Ali'nin 1. durağı ile Veli'nin 1. durağı aynı anda gidilecek yerlerdir.
//  • ÇİZGİ: her kişinin rotası kendi renginde GERÇEK YOLDAN çizilir (`GrupYollariKatmani`,
//    kişi başına bir istek); başlangıçtan (patron: telefonu, kurye: canlı konumu) ilk durağa
//    kadarki bacak kesiklidir. Yol gelmezse (çevrimdışı) duraklar kuş uçuşu kesikli bağlanır.
//  • ODAK: üstteki rota düğmesinin penceresinde "Sırala"ya basılan kişiye harita indirgenir,
//    rota bandının çarpısı geri açar (prototip `MapPage`, 2026-12-04; eski kişi şeridi kalktı).
//
// SAF KURULUM: [grupluIcerik] widget kurmadan birim testiyle sınanır.

import 'package:flutter/material.dart';

import 'harita_icerigi.dart';
import 'harita_sorgulari.dart';
import 'siparis_gruplari.dart';

/// Gösterilen gruplardan haritanın içeriğini kurar.
///
/// [renkler] grup anahtarı → renk. [kuryeler] canlı kuryeler (renkleri zaten verilmiş).
/// Tek grup gösteriliyorsa rota tek çizgidir (yol çizgisi [yol] ile birlikte) ve o grup bir
/// kuryeninse rotanın başı kuryenin TAZE konumudur. Çok grupta her grubun kendi kesikli çizgisi.
HaritaIcerigi grupluIcerik({
  required List<SiparisGrubu<HaritaDuragi>> gruplar,
  required Map<String, Color> renkler,
  HaritaNoktasi? cihaz,
  List<KuryeIsareti> kuryeler = const [],
  List<HaritaNoktasi>? yol,
  Map<String, List<HaritaNoktasi>> yollar = const {},
  Color? Function(HaritaDuragi durak)? durakRengi,
  String? secili,
  bool siraGoster = false,
}) {
  HaritaNoktasi? basi(SiparisGrubu<HaritaDuragi> g) {
    if (g.kendi) return null; // cihaz — HaritaIcerigi.rotaBaslangici kendisi seçer
    for (final k in kuryeler) {
      if (k.id == g.kullaniciId && k.taze) return k.nokta;
    }
    return null;
  }

  final duraklar = [
    for (final g in gruplar)
      for (var i = 0; i < g.ogeler.length; i++)
        DurakIsareti(
          id: g.ogeler[i].orderId,
          no: i + 1,
          nokta: HaritaNoktasi(g.ogeler[i].lat, g.ogeler[i].lng),
          ad: g.ogeler[i].baslik,
          // Tek grupta renk yalnız kuryeye odaklanıldıysa değişir ("Siz" temanın vurgusudur)
          // ve grup anahtarı boştur (`DurakIsareti.grup` sözleşmesi).
          // Yeni arayüz (2026-12-03, ENVANTER D.24): pin rengi DURUMDAN gelir (kuryesiz /
          // kuryede / gecikmede); verilmezse eski kural (grup rengi). Yol çizgisi kişi renginde.
          renk: durakRengi != null
              ? durakRengi(g.ogeler[i])
              : (g.kendi && gruplar.length == 1 ? null : renkler[g.anahtar]),
          grup: gruplar.length > 1 ? g.anahtar : '',
          kod: g.ogeler[i].kod ?? '',
          siraGoster: siraGoster,
          secili: g.ogeler[i].orderId == secili,
        ),
  ];

  if (gruplar.length <= 1) {
    final g = gruplar.isEmpty ? null : gruplar.single;
    return HaritaIcerigi(
      duraklar: duraklar,
      cihaz: cihaz,
      kuryeler: kuryeler,
      yol: yol,
      rotaBasi: g == null ? null : basi(g),
      rotaRengi: g == null || g.kendi ? null : renkler[g.anahtar],
    );
  }

  // Çok grup: her grubun başlangıcı + durakları. Kendi grubunun başı cihazdır ama yalnız
  // duraklara yakınsa (evdeki patron rotanın başı değildir, `rotaBaslangici` kuralı).
  // Grubun GERÇEK YOLU geldiyse kesikli çizgi yalnız baştan ilk durağa kadardır.
  HaritaRotasi rota(SiparisGrubu<HaritaDuragi> g) {
    final noktalar = [for (final d in g.ogeler) HaritaNoktasi(d.lat, d.lng)];
    final bas = g.kendi
        ? HaritaIcerigi(
            cihaz: cihaz,
            duraklar: [
              for (final d in g.ogeler)
                DurakIsareti(id: d.orderId, no: 0, nokta: HaritaNoktasi(d.lat, d.lng), ad: ''),
            ],
          ).rotaBaslangici
        : basi(g);
    final gercek = HaritaRotasi(noktalar: const [], yol: yollar[g.anahtar]);
    final kesikli = gercek.yolVar
        ? [?bas, if (noktalar.isNotEmpty) noktalar.first]
        : [?bas, ...noktalar];
    return HaritaRotasi(
      noktalar: kesikli.length < 2 ? const [] : kesikli,
      renk: renkler[g.anahtar],
      yol: gercek.yolVar ? yollar[g.anahtar] : null,
    );
  }

  return HaritaIcerigi(
    duraklar: duraklar,
    cihaz: cihaz,
    kuryeler: kuryeler,
    cokluRota: true,
    rotalar: [for (final g in gruplar) rota(g)],
  );
}
