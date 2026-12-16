// ABONELİK KİLİDİ — prototip `LockedScreen` (docs/tasarim/sipario-v2.html).
//
// Kâğıt zeminli tam ekran: kilit işareti, "Yalnızca görüntüleme" etiketi, ne açık ne kapalı,
// bitiş tarihi ve nötr yönlendirme. Tek eylem "Kayıtları görüntüle": kabuk uygulamayı salt
// okunur açar ve üstte kapatılamayan "Abonelik sona erdi" kapsülü durur.
//
// MAĞAZA KURALI (BRIEF, ENVANTER E.1 — pazarlıksız): fiyat, "Aboneliği yenile", ödeme akışı ya da
// ödeme sitesine bağlantı YOK. Prototipin SubscribeFlow / SubscribeSheet'i taşınmaz.

import 'package:flutter/material.dart';

import '../theme/components/atoms.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';

class SubscriptionLockedScreen extends StatelessWidget {
  const SubscriptionLockedScreen({super.key, this.bitis, this.onKayitlar});

  /// Abonelik bitişi (SyncMeta `validUntilIso`). null ise satır çizilmez — uydurma tarih basılmaz.
  final DateTime? bitis;

  /// "Kayıtları görüntüle" — kabuk salt okunur uygulamayı açar. Verilmezse düğme çizilmez
  /// (rota sahibi KABUKTUR; işini yapamayacak düğme çizilmez).
  final VoidCallback? onKayitlar;

  static const List<String> _aylar = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: t.koyu ? t.hero2 : t.ink,
                        borderRadius: SipRadius.br3,
                      ),
                      child: SipIcon(SipIcons.lock, boyut: 28, renk: t.butter),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: t.line, borderRadius: SipRadius.brHap),
                      child: Text(
                        'Yalnızca görüntüleme',
                        style: SipText.metin(12, w: 700).copyWith(color: t.muted),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Aboneliğiniz sona erdi',
                      style: SipText.metin(28, w: 800, h: 1.2)
                          .copyWith(color: t.ink, letterSpacing: -1),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Verileriniz yerinde duruyor ve silinmez',
                      style: SipText.metin(15).copyWith(color: t.muted),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      decoration: BoxDecoration(
                        color: t.surface,
                        borderRadius: SipRadius.br24,
                        boxShadow: SipGolge.soft,
                      ),
                      child: Column(
                        children: [
                          _DurumSatiri(
                            ikon: 'Eye',
                            renk: t.ok,
                            zemin: t.okSoft,
                            baslik: 'Açık',
                            metin: 'Müşteriler, siparişler, defter ve gün özeti okunmaya devam '
                                'eder',
                          ),
                          Divider(height: 1, thickness: 1, color: t.line),
                          _DurumSatiri(
                            ikon: SipIcons.ban,
                            renk: t.danger,
                            zemin: t.dangerSoft,
                            baslik: 'Kapalı',
                            metin: 'Yeni sipariş, tahsilat ve değişiklik kaydedilemez',
                          ),
                        ],
                      ),
                    ),
                    if (bitis != null) ...[
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          'Bitiş: ${bitis!.day} ${_aylar[bitis!.month - 1]} ${bitis!.year}',
                          style: SipText.tutar(13, w: 600).copyWith(color: t.muted),
                        ),
                      ),
                    ],
                    // NÖTR YÖNLENDİRME (mağaza kuralı): yalnız kiminle görüşüleceği söylenir.
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Erişiminizi sürdürmek için işletme yöneticinizle görüşün',
                        style: SipText.metin(13.5, h: 1.5).copyWith(color: t.muted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (onKayitlar != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: SipButon(
                  etiket: 'Kayıtları görüntüle',
                  ikon: 'Eye',
                  yukseklik: SipButonBoy.buyuk,
                  onTap: onKayitlar,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DurumSatiri extends StatelessWidget {
  const _DurumSatiri({
    required this.ikon,
    required this.renk,
    required this.zemin,
    required this.baslik,
    required this.metin,
  });

  final String ikon;
  final Color renk;
  final Color zemin;
  final String baslik;
  final String metin;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: zemin, shape: BoxShape.circle),
            child: SipIcon(ikon, boyut: 18, renk: renk),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(baslik, style: SipText.metin(14.5, w: 700).copyWith(color: t.ink)),
                Text(
                  metin,
                  style: SipText.metin(13, h: 1.5).copyWith(color: t.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
