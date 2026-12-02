// Sipario paylaşılan atomlar — DOKUNMA YÜZEYİ VE DÜĞMELER.
// Kaynak: docs/tasarim/sipario-v2.html → `Pill`, `Round`, `.press` (basılı ölçek), `.soft` gölge.

import 'package:flutter/material.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Basılabilir yüzey — dalga YOK; zemin bir ton koyulaşır, istenirse hafifçe küçülür
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Tasarımdaki kart/satır dokunma geri bildirimi: Material dalgası DEĞİL, zeminin bir ton
/// koyulaşması (+ isteğe bağlı küçülme). [InkWell] yerine bu kullanılır.
class SipDokun extends StatefulWidget {
  const SipDokun({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.zemin,
    this.basiliZemin,
    this.radius = SipRadius.br2,
    this.padding,
    this.kenarlik,
    this.olcekle = false,
    this.basiliOlcek = SipHareket.basmaOlcekGenis,
    this.golge,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Normal zemin. Verilmezse saydam.
  final Color? zemin;

  /// Basılıyken zemin. Verilmezse `surface2`.
  final Color? basiliZemin;

  final BorderRadius radius;
  final EdgeInsetsGeometry? padding;
  final BoxBorder? kenarlik;

  /// Basılıyken küçülür mü (prototip `.press`).
  final bool olcekle;

  /// [olcekle] açıkken basılı ölçek: hap/yuvarlak düğme .95, geniş kart .985.
  final double basiliOlcek;

  /// Kart gölgesi (ör. [SipGolge.soft]).
  final List<BoxShadow>? golge;

  @override
  State<SipDokun> createState() => _SipDokunState();
}

class _SipDokunState extends State<SipDokun> {
  bool _basili = false;

  void _ayarla(bool v) {
    if (widget.onTap == null && widget.onLongPress == null) return;
    if (_basili != v) setState(() => _basili = v);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final aktif = widget.onTap != null || widget.onLongPress != null;
    final zemin = _basili && aktif
        ? (widget.basiliZemin ?? t.surface2)
        : (widget.zemin ?? Colors.transparent);

    Widget govde = AnimatedContainer(
      duration: SipHareket.sure(context, const Duration(milliseconds: 90)),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: zemin,
        borderRadius: widget.radius,
        border: widget.kenarlik,
        boxShadow: widget.golge,
      ),
      child: widget.child,
    );

    if (widget.olcekle) {
      govde = AnimatedScale(
        scale: _basili && aktif ? widget.basiliOlcek : 1,
        duration: SipHareket.sure(context, SipHareket.basma),
        curve: const Cubic(0.3, 0.7, 0.4, 1),
        child: govde,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onTapDown: (_) => _ayarla(true),
      onTapUp: (_) => _ayarla(false),
      onTapCancel: () => _ayarla(false),
      child: govde,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Düğmeler — prototip `Pill`
// ═══════════════════════════════════════════════════════════════════════════════════════════

enum SipButonTuru {
  /// `ink` — siyah dolgu, beyaz yazı. Ana eylem.
  birincil,

  /// `ghost` — açık zemin, mürekkep yazı.
  ikincil,

  /// Kırmızı dolgu — geri alınamaz eylem.
  tehlike,

  /// `butter` — tereyağı dolgu, mürekkep yazı.
  butter,

  /// `white` — beyaz kart + yumuşak gölge.
  beyaz,

  /// `glass` — koyu yüzey üstünde yarı saydam beyaz.
  cam,

  /// `coral` — soluk kırmızı zemin, kırmızı yazı (yıkıcı ama ikincil eylem).
  mercan,
}

/// Prototip boyları: `sm` 40, `md` 48, `lg` 56.
abstract final class SipButonBoy {
  static const double kucuk = 40;
  static const double orta = 48;
  static const double buyuk = 56;
}

/// CSS `filter: brightness(k)` karşılığı — RGB kanallarını [k] ile çarpar.
Color _parlaklik(Color c, double k) => Color.lerp(c, const Color(0xFF000000), 1 - k)!;

/// Prototip `Pill` — hap biçim, gölgesiz (beyaz tür hariç), basılıyken küçülür.
///
/// PASİF HÂL: düğme açık zeminde durur ve sönük mürekkeple yazılır; prototipte pasif ana
/// düğmenin etiketi neyin eksik olduğunu söyler ("Ad ve telefon girin"). Bu metni çağıran verir.
class SipButon extends StatelessWidget {
  const SipButon({
    super.key,
    required this.etiket,
    this.onTap,
    this.tur = SipButonTuru.birincil,
    this.ikon,
    this.yukseklik = SipButonBoy.orta,
    this.genisle = true,
    this.yatayPadding,
    this.yukleniyor = false,
    this.sondakiIkon,
  });

  final String etiket;
  final VoidCallback? onTap;
  final SipButonTuru tur;

  /// [SipIcons] anahtarı (metnin solunda).
  final String? ikon;

  /// [SipIcons] anahtarı (metnin sağında; ör. "Tümü ›").
  final String? sondakiIkon;

  /// [SipButonBoy] değerlerinden biri; yazı boyu buna göre seçilir.
  final double yukseklik;

  /// `true` ise satırı doldurur.
  final bool genisle;

  /// Yanlardan iç boşluk; verilmezse boya göre 16 / 20 / 24.
  final double? yatayPadding;

  final bool yukleniyor;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final pasif = onTap == null || yukleniyor;

    final (Color zemin, Color murekkep) = switch (tur) {
      SipButonTuru.birincil => (
          pasif ? t.disabledFill : t.accent,
          pasif ? t.disabledInk : t.accentInk
        ),
      SipButonTuru.ikincil => (t.surface2, pasif ? t.muted : t.ink),
      SipButonTuru.tehlike => (
          pasif ? t.disabledFill : t.danger,
          pasif ? t.disabledInk : t.durumInk
        ),
      SipButonTuru.butter => (
          pasif ? t.disabledFill : t.butter,
          pasif ? t.disabledInk : t.butterInk
        ),
      SipButonTuru.beyaz => (t.surface, pasif ? t.muted : t.ink),
      SipButonTuru.cam => (const Color(0x1AFFFFFF), SipTokens.onHero),
      SipButonTuru.mercan => (t.danger.withValues(alpha: 0.10), t.danger),
    };

    final yazi = yukseklik <= SipButonBoy.kucuk
        ? SipText.butonKucuk
        : (yukseklik >= SipButonBoy.buyuk ? SipText.butonBuyuk : SipText.buton);
    final ikonBoyu = yukseklik <= SipButonBoy.kucuk ? 16.0 : 18.0;

    final icerik = yukleniyor
        ? SizedBox.square(
            dimension: 19,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation(murekkep),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (ikon != null) ...[
                SipIcon(ikon!, boyut: ikonBoyu, kalinlik: 2, renk: murekkep),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  etiket,
                  style: yazi.copyWith(color: murekkep),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (sondakiIkon != null) ...[
                const SizedBox(width: 6),
                SipIcon(sondakiIkon!, boyut: ikonBoyu, kalinlik: 2, renk: murekkep),
              ],
            ],
          );

    final basiliZemin = switch (tur) {
      SipButonTuru.birincil => t.hero2,
      SipButonTuru.butter => _parlaklik(zemin, 0.97),
      _ => zemin,
    };
    final yatay = yatayPadding ??
        (yukseklik <= SipButonBoy.kucuk ? 16 : (yukseklik >= SipButonBoy.buyuk ? 24 : 20));

    return SipDokun(
      onTap: pasif ? null : onTap,
      zemin: zemin,
      basiliZemin: basiliZemin,
      radius: SipRadius.brHap,
      olcekle: true,
      basiliOlcek: SipHareket.basmaOlcek,
      golge: tur == SipButonTuru.beyaz && !t.koyu ? SipGolge.soft : null,
      child: SizedBox(
        height: yukseklik,
        width: genisle ? double.infinity : null,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: genisle ? 0 : yatay),
          child: Center(child: icerik),
        ),
      ),
    );
  }
}

/// Küçük metin düğmesi — bölüm başlığındaki "Tümü ›" gibi eylemler ve üst çubuk metinleri.
class SipMetinButon extends StatelessWidget {
  const SipMetinButon({
    super.key,
    required this.etiket,
    this.onTap,
    this.ikon,
    this.zemin,
    this.renk,
  });

  final String etiket;
  final VoidCallback? onTap;
  final String? ikon;
  final Color? zemin;
  final Color? renk;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final c = renk ?? t.ink;
    return SipDokun(
      onTap: onTap,
      zemin: zemin ?? t.surface,
      radius: SipRadius.brHap,
      olcekle: true,
      basiliOlcek: SipHareket.basmaOlcek,
      padding: EdgeInsets.symmetric(
        horizontal: ikon == null ? 13 : 14,
        vertical: ikon == null ? 8 : 9,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikon != null) ...[
            SipIcon(ikon!, boyut: 15, kalinlik: 2, renk: c),
            const SizedBox(width: 6),
          ],
          Text(etiket, style: SipText.ustMetin.copyWith(color: c)),
        ],
      ),
    );
  }
}

/// Prototip `Round` türleri.
enum SipYuvarlakTur { beyaz, murekkep, butter, hayalet, cam }

/// Prototip `Round` — yuvarlak ikon düğmesi (varsayılan 44 px, beyaz + yumuşak gölge),
/// isteğe bağlı kırmızı sayı rozeti.
class SipIkonButon extends StatelessWidget {
  const SipIkonButon({
    super.key,
    required this.ikon,
    this.onTap,
    this.cap = 44,
    this.ikonBoyut,
    this.kalinlik = 2,
    this.zemin,
    this.renk,
    this.etiket,
    this.tur = SipYuvarlakTur.beyaz,
    this.rozet,
  });

  final String ikon;
  final VoidCallback? onTap;
  final double cap;

  /// Verilmezse çapın %42'si (prototip `size * .42`).
  final double? ikonBoyut;
  final double kalinlik;

  /// Verilirse [tur]un zeminini ezer (eski çağrılar için).
  final Color? zemin;
  final Color? renk;
  final SipYuvarlakTur tur;

  /// Sağ üst köşedeki kırmızı sayı (ör. bekleyen bildirim). Boş/null ise çizilmez.
  final String? rozet;

  /// Erişilebilirlik etiketi (prototip `aria-label`).
  final String? etiket;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final (Color z, Color m) = switch (tur) {
      SipYuvarlakTur.beyaz => (t.surface, t.ink),
      SipYuvarlakTur.murekkep => (t.hero, SipTokens.onHero),
      SipYuvarlakTur.butter => (t.butter, t.butterInk),
      SipYuvarlakTur.hayalet => (t.surface2, t.ink),
      SipYuvarlakTur.cam => (const Color(0x1FFFFFFF), SipTokens.onHero),
    };
    final golgeli = zemin == null && tur == SipYuvarlakTur.beyaz && !t.koyu;
    final dugme = SipDokun(
      onTap: onTap,
      zemin: zemin ?? z,
      basiliZemin: zemin ?? z,
      radius: SipRadius.brHap,
      olcekle: true,
      basiliOlcek: SipHareket.basmaOlcek,
      golge: golgeli ? SipGolge.soft : null,
      child: SizedBox.square(
        dimension: cap,
        child: Center(
          child: SipIcon(
            ikon,
            boyut: ikonBoyut ?? (cap * 0.42).roundToDouble(),
            kalinlik: kalinlik,
            renk: renk ?? m,
          ),
        ),
      ),
    );
    // container: kendi anlam düğümü — sürüklenebilir bir başlığın içinde etiketi yutulmasın.
    return Semantics(
      container: true,
      button: true,
      label: etiket,
      child: rozet == null || rozet!.isEmpty
          ? dugme
          : Stack(
              clipBehavior: Clip.none,
              children: [
                dugme,
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: t.danger,
                      borderRadius: SipRadius.brHap,
                      border: Border.all(color: t.bg, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      rozet!,
                      style: SipText.tutar(10, w: 700).copyWith(color: t.durumInk, height: 1),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
