// SİPARİŞ HARİTASININ GÖRÜNÜMÜ — tuval (pinler, rotalar, kuryeler) ve kamera.
//
// `siparis_harita.dart` 500 satır sınırını aştığı için ayrıldı (2026-09-29, kişi grupları
// eklenirken). Ekranın DURUMU (veri akışı, oto sıralama, kişi şeridi) orada, çizim burada.
// Dış yüzey değişmedi: `siparis_harita.dart` bu sınıfı yeniden dışa aktarır.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../sync/konum_api.dart';
import '../../theme/tokens.dart';
import 'harita_gruplari.dart';
import 'harita_icerigi.dart';
import 'harita_kurye_katmani.dart';
import 'harita_sorgulari.dart';
import 'harita_tuvali.dart';
import '../shell/bugun_ozeti.dart' show kGecikmeEsigi;
import 'siparis_gruplari.dart';

/// Haritanın kendisi — tuval (Yandex MapKit). Üstündeki başlık, lejant ve kart rayı ekranındır
/// (`siparis_harita.dart`); bu widget yalnız çizer ve kamerayı sürer.
///
/// Ekranın DURUMUNDAN ayrı bir widget: böylece harita tek başına (sahte duraklarla) test
/// edilebilir ve veri akışı ile çizim birbirine karışmaz. Görünüm motoru tanımaz; içeriği
/// [HaritaIcerigi] olarak kurar ve kamerayı [HaritaKamerasi] üzerinden sürer.
class SiparisHaritaGorunumu extends StatefulWidget {
  const SiparisHaritaGorunumu({
    super.key,
    required this.duraklar,
    required this.onDurak,
    this.cihaz,
    this.kuryeler = const [],
    this.onKurye,
    this.onKamera,
    this.secili,
    this.siraGoster = false,
    this.kuryeKipi = false,
    this.yol,
    this.gruplar,
    this.grupRenkleri = const {},
    this.kuryeRengi,
    this.grupYollari = const {},
    this.dukkan,
  });

  /// Dükkânın yeri (ayarlardan); varsa ayrı işaretle çizilir.
  final HaritaNoktasi? dukkan;

  /// Grup anahtarı → o kişinin gerçek yol çizgisi (gelenler; gelmeyen grup kuş uçuşuna düşer).
  final Map<String, List<HaritaNoktasi>> grupYollari;

  /// Kişi grupları (2026-09-29). null = tek renk, tek sıra (eski davranış); verilirse her
  /// grup kendi renginde ve kendi numarasıyla çizilir (`harita_gruplari.dart`).
  final List<SiparisGrubu<HaritaDuragi>>? gruplar;

  /// Grup anahtarı → renk.
  final Map<String, Color> grupRenkleri;

  /// Kurye kimliği → pin rengi (grubunun rengi). null = temanın vurgusu.
  final Color Function(String kullaniciId)? kuryeRengi;

  /// Durakları gerçek yollardan bağlayan çizgi — [YolCizgisiKatmani] sağlar; yoksa null ve
  /// harita kuş uçuşu kesikli çizgiye düşer.
  final List<HaritaNoktasi>? yol;

  final List<HaritaDuragi> duraklar;
  final HaritaNoktasi? cihaz;

  /// Canlı kuryeler — kapıyı [KuryeKatmani] açar; kapalıysa liste boştur.
  final List<CanliKonum> kuryeler;

  /// Dokunulan durak: ekran onu seçer ve alttaki kart rayını o karta kaydırır. Kamera pine
  /// yaklaşır (kart rayının üstüne oturtur).
  final ValueChanged<HaritaDuragi> onDurak;

  final void Function(CanliKonum kurye)? onKurye;

  /// Kamera hazır olunca ekrana verilir ("Sıradakine odakla" düğmesi kullanır).
  final ValueChanged<HaritaKamerasi>? onKamera;

  /// Kart rayında seçili sipariş — pini beyaz halkalı.
  final String? secili;

  /// Rota kipi (bir kişiye odaklanıldı ya da kuryenin kendi haritası): pin sıra numarası yazar.
  final bool siraGoster;

  /// Kuryenin kendi haritası: renk "sıradaki" (sarı) / "sonra" (siyah) / gecikmede (kırmızı).
  final bool kuryeKipi;

  /// Kadraja sığdırırken haritanın üstündeki katmanların payı: üstte başlık + lejant, altta kart
  /// rayı. Pin bir kartın altında kalırsa dokunulamaz.
  static const EdgeInsets kenarBoslugu = EdgeInsets.fromLTRB(48, 170, 48, 250);

  /// Kart rayının ekranın altından örttüğü pay (yaklaşık). Dokunulan pine yaklaşılırken pin
  /// bunun ÜSTÜNE oturtulur.
  static const double rayOrtusu = 0.32;

  @override
  State<SiparisHaritaGorunumu> createState() => _SiparisHaritaGorunumuState();
}

class _SiparisHaritaGorunumuState extends State<SiparisHaritaGorunumu> {
  /// Tuval hazır olunca gelir; o ana dek düğmeler sessizce hiçbir şey yapmaz (motor stilini
  /// yüklerken kamerayı oynatmak kayıp bir komuttur).
  HaritaKamerasi? _kamera;

  /// Gecikme rengi zamana bağlıdır: harita açıkken 45 dakika dolan sipariş veri değişmeden de
  /// kırmızıya dönmeli. Dakikada bir yeniden çizilir; görseller önbellekten gelir.
  Timer? _saat;

  @override
  void initState() {
    super.initState();
    _saat = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _saat?.cancel();
    super.dispose();
  }

  List<KuryeIsareti> get _kuryeIsaretleri => [
    for (final k in widget.kuryeler)
      // Prototip `MapPage`: kurye işaretçisi tereyağı daire (kişi rengi 2026-12-03'te kalktı).
      kuryeIsareti(k, renk: context.sip.butter),
  ];

  /// Pinin durum rengi (prototip lejantı): gecikmede kırmızı, kuryede siyah, kuryesiz sarı.
  /// Kuryenin kendi haritasında ilk durak sarı ("Sıradaki"), sonrakiler siyah.
  Color _durumRengi(HaritaDuragi d) {
    final t = context.sip;
    final z = DateTime.tryParse(d.occurredAt);
    if (z != null && DateTime.now().difference(z) >= kGecikmeEsigi) {
      return t.danger;
    }
    if (widget.kuryeKipi) {
      return widget.duraklar.isNotEmpty &&
              widget.duraklar.first.orderId == d.orderId
          ? t.butter
          : const Color(0xFF181715);
    }
    return d.atananId != null ? const Color(0xFF181715) : t.butter;
  }

  HaritaIcerigi _icerik() {
    final gruplar = widget.gruplar;
    if (gruplar != null) {
      return grupluIcerik(
        gruplar: gruplar,
        renkler: widget.grupRenkleri,
        cihaz: widget.cihaz,
        kuryeler: _kuryeIsaretleri,
        yol: widget.yol,
        yollar: widget.grupYollari,
        durakRengi: _durumRengi,
        secili: widget.secili,
        siraGoster: widget.siraGoster,
      );
    }
    return _tekIcerik();
  }

  HaritaIcerigi _tekIcerik() => HaritaIcerigi(
    duraklar: [
      for (var i = 0; i < widget.duraklar.length; i++)
        DurakIsareti(
          id: widget.duraklar[i].orderId,
          no: i + 1,
          nokta: HaritaNoktasi(widget.duraklar[i].lat, widget.duraklar[i].lng),
          ad: widget.duraklar[i].baslik,
          renk: _durumRengi(widget.duraklar[i]),
          kod: widget.duraklar[i].kod ?? '',
          siraGoster: widget.siraGoster,
          secili: widget.duraklar[i].orderId == widget.secili,
        ),
    ],
    cihaz: widget.cihaz,
    kuryeler: _kuryeIsaretleri,
    yol: widget.yol,
  );

  void _dokunuldu(HaritaDokunusu dokunus) {
    switch (dokunus) {
      case DurakDokunusu(:final id):
        final durak = widget.duraklar.where((d) => d.orderId == id).firstOrNull;
        if (durak == null) return; // bayat dokunuş
        // Kamera pine yaklaşır; kart rayı alttan örttüğü için pin açık kalan bölgeye oturur.
        unawaited(
          _kamera?.durakaYaklas(
            HaritaNoktasi(durak.lat, durak.lng),
            ortulenOran: SiparisHaritaGorunumu.rayOrtusu,
          ),
        );
        widget.onDurak(durak);
      case KuryeDokunusu(:final id):
        for (final k in widget.kuryeler) {
          if (k.userId == id) return widget.onKurye?.call(k);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return haritaTuvaliUret(
      HaritaTuvaliAyari(
        icerik: _icerik().dukkanla(widget.dukkan),
        koyu: context.sip.koyu,
        kenarBoslugu: SiparisHaritaGorunumu.kenarBoslugu,
        onDokunus: _dokunuldu,
        onHazir: (k) {
          _kamera = k;
          widget.onKamera?.call(k);
        },
      ),
    );
  }
}
