// KATMAN A — ANA EKRANDAKİ "İLK ADIMLAR" KARTI.
//
// NEDEN TUR DEĞİL DE LİSTE: bir açılış turu, kullanıcının HİÇBİR bağlamının ve hiçbir
// motivasyonunun olmadığı tek anda gösterilir; izlense bile hatırlanmaz. Görev listesi tam
// tersini yapar — kullanıcıyı seyirci değil YAPAN konumuna koyar, bölünebilir, geri
// dönülebilir ve ilerlemesi görünür. BRIEF'in ölçütü de budur: "kurulumdan sonra ~10 dakika
// içinde 'telefon çaldı, ekranda müşteri çıktı' anını yaşamazsa uygulamayı bırakır" —
// o ana götüren şey anlatı değil, sırayla yapılan beş iştir.
//
// KART KENDİLİĞİNDEN KAYBOLUR: zorunlu maddeler bitince çizilmez (bkz. [GorevDurumu.tamamlandi]).
// Kullanıcı erken kapatabilir; Ayarlar → Uygulama → "Rehberi baştan göster" geri getirir.
//
// ⚠️ VERİSİ OLAN BAYİ BU KARTI HİÇ GÖRMEZ: güncellemeyle gelen mevcut bayide ürün, müşteri ve
// sipariş zaten vardır, yani kart ilk karede "tamamlandı" sayılıp çizilmez. Bu istenen
// davranıştır — çalışan bir dükkâna "ilk müşterini kaydet" demek ürünü küçültür.

import 'package:flutter/material.dart';

import '../data/app_database.dart';
import '../theme/components/atoms.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'gorev_ilerlemesi.dart';
import 'rehber_deposu.dart';
import 'rehber_hedef.dart';
import 'rehber_modeli.dart';

class GorevKarti extends StatefulWidget {
  const GorevKarti({
    super.key,
    required this.db,
    required this.kuryeMi,
    required this.onGorev,
    this.kullaniciId,
  });

  final AppDatabase db;

  /// Hangi madde kümesi gösterilecek. Kuryede maddeler kurulum değil İŞ adımlarıdır.
  final bool kuryeMi;

  /// Kurye maddeleri için gerekli — kimlik yoksa hiçbir madde bitmiş sayılmaz.
  final String? kullaniciId;

  /// Maddeye dokunulduğunda. GEZİNME KARARI KABUĞUNDUR (`onArama`, `onBorclular` deseninin
  /// aynısı): bu kart hangi ekranın hangi yetkiyle açılacağını bilmez, yalnız niyeti devreder.
  final ValueChanged<RehberGorev> onGorev;

  @override
  State<GorevKarti> createState() => _GorevKartiState();
}

class _GorevKartiState extends State<GorevKarti> {
  /// Akış BİR KEZ kurulur — build içinde kurulan akış kabuğun her setState'inde aboneliği
  /// koparır ve kart bir kare boyunca boş duruma düşerdi (`ana_ekran.dart`ta iki kez yaşandı).
  Stream<GorevDurumu>? _akis;
  bool? _akisKurye;
  String? _akisKullanici;

  Stream<GorevDurumu> _izle() {
    if (_akis == null ||
        _akisKurye != widget.kuryeMi ||
        _akisKullanici != widget.kullaniciId) {
      _akisKurye = widget.kuryeMi;
      _akisKullanici = widget.kullaniciId;
      _akis = watchGorevDurumu(
        widget.db,
        kuryeMi: widget.kuryeMi,
        kullaniciId: widget.kullaniciId,
      );
    }
    return _akis!;
  }

  Future<void> _kapat() async {
    await rehberDeposu.gorevKartiniKapat();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!rehberDeposu.gorevKartiAcik) return const SizedBox.shrink();
    return StreamBuilder<GorevDurumu>(
      stream: _izle(),
      builder: (context, snap) {
        final d = snap.data;
        // VERİ GELMEDEN ÇİZİLMEZ: yarım saniyelik de olsa "0/5 hiçbir şey yapmadın" göstermek,
        // dolu bir dükkânın ana ekranında yanlış bir cümledir.
        if (d == null || d.tamamlandi || d.kitle.isEmpty) return const SizedBox.shrink();
        // Prototipte bölümler arası 28 boşluk: üstteki boşluk kartın kendisindedir ki kart
        // çizilmediğinde selamla arama arasında çift boşluk kalmasın.
        return Padding(
          padding: const EdgeInsets.only(top: 28),
          child: RehberHedef(
            id: 'ana.gorev',
            child: _Kart(
              durum: d,
              baslik: widget.kuryeMi ? 'İlk gününü tamamla' : 'İşletmenizi hazırlayalım',
              onKapat: _kapat,
              onGorev: widget.onGorev,
            ),
          ),
        );
      },
    );
  }
}

/// Prototip `StartCard`: siyah kart, halka sayaç, ikonlu satırlar.
class _Kart extends StatelessWidget {
  const _Kart({
    required this.durum,
    required this.baslik,
    required this.onKapat,
    required this.onGorev,
  });

  final GorevDurumu durum;
  final String baslik;
  final VoidCallback onKapat;
  final ValueChanged<RehberGorev> onGorev;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: t.hero, borderRadius: BorderRadius.circular(30)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('İlk adımlar',
                        style: SipText.metin(12.5, w: 700)
                            .copyWith(color: Colors.white.withValues(alpha: 0.5))),
                    Text(baslik,
                        style: SipText.metin(20, w: 800).copyWith(
                            color: Colors.white, letterSpacing: -0.4, height: 1.25)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _Halka(sayac: durum.sayac, toplam: durum.toplam),
              const SizedBox(width: 6),
              // Kapatma prototipte görünmez ama Ayarlar'daki "Rehberi baştan göster" onu
              // varsayar ("ilk adımlar geri gelir"); bayi kartı erken kapatabilmeli.
              SipIkonButon(
                ikon: SipIcons.x,
                cap: 36,
                ikonBoyut: 16,
                tur: SipYuvarlakTur.murekkep,
                renk: Colors.white.withValues(alpha: 0.5),
                etiket: 'İlk adımlar listesini kapat',
                onTap: onKapat,
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final g in durum.kitle) ...[
            _Satir(gorev: g, bitti: durum.bittiMi(g), onTap: () => onGorev(g)),
            if (g != durum.kitle.last) const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

/// İlerleme halkası: butter yay, ortada "n/m".
class _Halka extends StatelessWidget {
  const _Halka({required this.sayac, required this.toplam});

  final int sayac;
  final int toplam;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      label: '$sayac/$toplam tamam',
      excludeSemantics: true,
      child: SizedBox(
        width: 56,
        height: 56,
        child: CustomPaint(
          painter: _HalkaBoya(oran: toplam == 0 ? 0 : sayac / toplam, renk: t.butter),
          child: Center(
            child: Text('$sayac/$toplam',
                style: SipText.tutar(14, w: 800).copyWith(color: Colors.white)),
          ),
        ),
      ),
    );
  }
}

class _HalkaBoya extends CustomPainter {
  _HalkaBoya({required this.oran, required this.renk});

  final double oran;
  final Color renk;

  @override
  void paint(Canvas canvas, Size size) {
    // Prototip: viewBox 36, r 15, çizgi 3.5 — ölçü orantılı büyütülür.
    final k = size.width / 36;
    final merkez = size.center(Offset.zero);
    final r = 15 * k;
    final kalem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5 * k
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(merkez, r, kalem..color = Colors.white.withValues(alpha: 0.12));
    if (oran <= 0) return;
    canvas.drawArc(Rect.fromCircle(center: merkez, radius: r), -1.5707963, 6.2831853 * oran,
        false, kalem..color = renk);
  }

  @override
  bool shouldRepaint(_HalkaBoya eski) => eski.oran != oran || eski.renk != renk;
}

/// Tek madde: ikon yuvarlağı · başlık + alt başlık · ok.
class _Satir extends StatelessWidget {
  const _Satir({required this.gorev, required this.bitti, required this.onTap});

  final RehberGorev gorev;
  final bool bitti;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final satir = SipDokun(
      // BİTMİŞ MADDE DE DOKUNULABİLİR KALIR: "ürünlerini ekle" bitmiş olsa da bayi oraya
      // gitmek isteyebilir; bitmiş satırı pasifleştirmek listeyi bir engele çevirirdi.
      onTap: onTap,
      zemin: bitti ? Colors.transparent : Colors.white.withValues(alpha: 0.07),
      basiliZemin: Colors.white.withValues(alpha: 0.11),
      radius: BorderRadius.circular(20),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bitti ? t.butter : Colors.white.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: SipIcon(bitti ? 'Check' : gorev.ikon,
                boyut: 18, kalinlik: bitti ? 2.6 : 2, renk: bitti ? t.butterInk : Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  gorev.baslik,
                  style: SipText.metin(14.5, w: 700).copyWith(
                    color: Colors.white,
                    decoration: bitti ? TextDecoration.lineThrough : null,
                    decorationColor: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  gorev.istegeBagli ? '${gorev.altBaslik} · isteğe bağlı' : gorev.altBaslik,
                  style: SipText.metin(12).copyWith(color: Colors.white.withValues(alpha: 0.5)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!bitti) ...[
            const SizedBox(width: 8),
            SipIcon('ChevronRight', boyut: 17, renk: Colors.white.withValues(alpha: 0.4)),
          ],
        ],
      ),
    );
    return bitti ? Opacity(opacity: 0.55, child: satir) : satir;
  }
}
