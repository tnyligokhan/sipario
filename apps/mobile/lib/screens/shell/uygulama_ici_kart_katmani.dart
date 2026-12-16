// UYGULAMA İÇİ BİLDİRİM KARTI KATMANI — prototip `PushBanner`; denetleyici
// `bildirim/uygulama_ici_kart.dart`.
//
// Kabuğun Stack'inde en üstte durur. Bağlanınca denetleyiciye "yüzey var" der; o andan sonra
// ön planda gelen dürtü sistem rafına değil buraya düşer. Kart 6 saniye sonra kendiliğinden
// kapanır, X ile hemen kapanır. Dokununca kutudaki satır okundu sayılır ve hedef, sistem
// bildirimine dokunmakla AYNI yoldan açılır (`YerelBildirimServisi.dokunulanYol`): iki ayrı
// yönlendirme yazılsaydı biri bir gün ötekinden farklı ekran açardı.
//
// Hareket yalnız işlevseldir (F.3): kart yukarıdan kayarak gelir ki nereden çıktığı görülsün.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../bildirim/bildirim_servisi.dart';
import '../../bildirim/bildirim_sozlesmesi.dart';
import '../../bildirim/uygulama_ici_kart.dart';
import '../../data/app_database.dart';
import '../../repo/bildirim_kutusu.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

class UygulamaIciKartKatmani extends StatefulWidget {
  const UygulamaIciKartKatmani({super.key, required this.db, this.denetleyici});

  final AppDatabase db;

  /// Verilmezse uygulamanın tekili.
  final UygulamaIciKart? denetleyici;

  @override
  State<UygulamaIciKartKatmani> createState() => _UygulamaIciKartKatmaniState();
}

class _UygulamaIciKartKatmaniState extends State<UygulamaIciKartKatmani> {
  Timer? _zaman;
  int _sonSira = -1;

  UygulamaIciKart get _d => widget.denetleyici ?? uygulamaIciKart;

  @override
  void initState() {
    super.initState();
    _d.yuzeyBagla();
    _d.addListener(_degisti);
  }

  void _degisti() {
    if (!mounted) return;
    if (_d.gosterilen != null && _d.sira != _sonSira) {
      _sonSira = _d.sira;
      _zaman?.cancel();
      _zaman = Timer(kUygulamaIciKartSuresi, _d.kapat);
      unawaited(HapticFeedback.mediumImpact());
    }
    setState(() {});
  }

  Future<void> _dokun(BildirimTaslagi t) async {
    _zaman?.cancel();
    _d.kapat();
    await BildirimKutusu(widget.db).okunduIsaretle(
      t.kimlik,
      okunduAtIso: DateTime.now().toUtc().toIso8601String(),
    );
    final yol = t.yol;
    if (yol != null && yol.isNotEmpty) YerelBildirimServisi.dokunulanYol.value = yol;
  }

  @override
  void dispose() {
    _zaman?.cancel();
    _d.removeListener(_degisti);
    _d.yuzeyBirak();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _d.gosterilen;
    final ust = MediaQuery.paddingOf(context).top + 8;
    return Positioned(
      left: 12,
      right: 12,
      top: ust,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) => SlideTransition(
          position: Tween(begin: const Offset(0, -1.2), end: Offset.zero)
              .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
        child: t == null
            ? const SizedBox.shrink()
            : _Kart(
                key: ValueKey(_d.sira),
                taslak: t,
                onTap: () => _dokun(t),
                onKapat: () {
                  _zaman?.cancel();
                  _d.kapat();
                },
              ),
      ),
    );
  }
}

class _Kart extends StatelessWidget {
  const _Kart({super.key, required this.taslak, required this.onTap, required this.onKapat});

  final BildirimTaslagi taslak;
  final VoidCallback onTap;
  final VoidCallback onKapat;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      liveRegion: true,
      child: SipDokun(
        onTap: onTap,
        zemin: t.surface,
        basiliZemin: t.surface2,
        radius: SipRadius.br24,
        golge: SipGolge.lift,
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.ink, borderRadius: SipRadius.br14),
              child: SipIcon(bildirimIkonu(taslak.kategori.name),
                  boyut: 18, kalinlik: 2.4, renk: t.butter),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sipario · şimdi',
                      style: SipText.metin(12, w: 700).copyWith(color: t.muted)),
                  const SizedBox(height: 2),
                  Text(
                    taslak.baslik,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(14.5, w: 800, h: 1.3).copyWith(color: t.ink),
                  ),
                  Text(
                    taslak.detay ?? taslak.govde,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(13, h: 1.35).copyWith(color: t.muted),
                  ),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: 'Kapat',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onKapat,
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(child: SipIcon(SipIcons.x, boyut: 15, renk: t.faint)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
