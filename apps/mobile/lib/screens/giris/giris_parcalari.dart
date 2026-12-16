// Giriş ve parola kurtarma ekranlarının ortak parçaları — prototip `LoginScreen` / `ForgotSheet`.

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Tek hata kutusu (prototip `role="alert"` kutusu): mercan zemin, ikon + tek cümle.
///
/// Girişte YALNIZ BİR hata gösterilir (ENVANTER D.46): önce ilk doğrulama hatası, yoksa
/// sunucunun nötr metni. Üç alanın altına üç ayrı satır yazmak ekranı kalabalıklaştırıyordu.
class GirisHataKutusu extends StatelessWidget {
  const GirisHataKutusu(this.metin, {super.key});

  final String metin;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: t.dangerSoft, borderRadius: SipRadius.br18),
        child: Row(
          children: [
            SipIcon('CircleAlert', boyut: 17, kalinlik: 2.2, renk: t.danger),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                metin,
                style: SipText.metin(13.5, w: 600, h: 1.35).copyWith(color: t.danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kimlik alanı: etiket + solda ikonlu kutu. Öneri ve otomatik düzeltme KAPALI
/// (gerekçe `SipInput.klavyeOnerisi`); `visiblePassword` klavyesi Android'de öneri çubuğunu da
/// kapatır, yalnız `enableSuggestions: false` bazı Samsung klavyelerinde yetmiyor.
class GirisAlani extends StatelessWidget {
  const GirisAlani({
    super.key,
    required this.etiket,
    required this.ikon,
    required this.controller,
    required this.ipucu,
    this.aktif = true,
    this.hata = false,
    this.gizli = false,
    this.onChanged,
    this.onSubmitted,
    this.sonEk,
    this.ustBosluk = 14,
  });

  final String etiket;
  final String ikon;
  final TextEditingController controller;
  final String ipucu;
  final bool aktif;
  final bool hata;
  final bool gizli;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? sonEk;
  final double ustBosluk;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SipFormEtiket(etiket, ustBosluk: ustBosluk),
        SipInput(
          controller: controller,
          ipucu: ipucu,
          ikon: ikon,
          aktif: aktif,
          hata: hata,
          gizli: gizli,
          buyukHarfKipi: TextCapitalization.none,
          klavye: TextInputType.visiblePassword,
          klavyeOnerisi: false,
          sesli: false,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          sonEk: sonEk,
        ),
      ],
    );
  }
}

/// İki yol kartından biri (parola kurtarma): ikon dairesi + başlık + tek cümle.
class GirisYolKarti extends StatelessWidget {
  const GirisYolKarti({
    super.key,
    required this.ikon,
    required this.baslik,
    required this.metin,
  });

  final String ikon;
  final String baslik;
  final String metin;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: t.bg, borderRadius: SipRadius.br20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.surface, shape: BoxShape.circle),
            child: SipIcon(ikon, boyut: 18, renk: t.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(baslik, style: SipText.metin(14.5, w: 700).copyWith(color: t.ink)),
                const SizedBox(height: 2),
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
