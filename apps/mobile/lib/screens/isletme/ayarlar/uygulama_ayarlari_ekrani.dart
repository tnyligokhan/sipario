// AYARLAR → UYGULAMA satırları — cihaza ait tercihler ve kurtarma işleri.
//
// DİLİM 8 (2026-12-15): ayrı "Uygulama" sayfası kalktı, satırlar tek sayfalık Ayarlar'ın
// Uygulama grubuna girdi (prototip `SettingsPage`). Satırlar burada kendi durumlarıyla yaşar,
// sayfa yalnız sıralar ve arar.
//
// Koyu tema ve arayan tanıma ÇEKMECEDE DE var (kısayol, ikinci kaynak değil): ikisi de aynı
// depoyu okuyup yazar (`tema_deposu.dart`, `arayan_tanima_ayari.dart`).
//
// MAĞAZA KURALI: abonelik / ödeme / satın alma / fiyat / üyelik bağlantısı OLAMAZ.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../sync/indirme_ilerlemesi.dart';
import '../../../theme/components/overlays.dart';
import '../../../theme/components/atoms.dart';
import '../../../theme/tokens.dart';
import '../../../theme/typography.dart';
import '../../../rehber/rehber_deposu.dart';
import '../../orders/order_list_parts.dart' show tutamacSagdaTercihi;
import '../../orders/tutamac_deposu.dart';
import '../isletme_atomlari.dart';

/// Koyu tema anahtarı. Değer DİNLENEBİLİR kaynaktan okunur (sahibi kabuk): sayfa push ile
/// açıldığı için düz `bool` geçmek, tema dönünce anahtarı eski konumunda bırakırdı.
class KoyuTemaSatiri extends StatelessWidget {
  const KoyuTemaSatiri({super.key, this.koyuTema, this.onTema});

  final ValueListenable<bool>? koyuTema;
  final ValueChanged<bool>? onTema;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: koyuTema ?? const AlwaysStoppedAnimation<bool>(false),
        builder: (context, koyu, _) => AyarSatiri(
          ikon: 'Moon',
          baslik: 'Koyu tema',
          altBaslik: 'Gece kullanımında gözü yormaz',
          onTap: () => onTema?.call(!koyu),
          sag: SipKnob(acik: koyu),
        ),
      );
}

/// Sürükleme tutamacının tarafı. Anahtarlı satırda alt başlık işlevi anlatır, durumu değil.
class TutamacSatiri extends StatefulWidget {
  const TutamacSatiri({super.key});

  @override
  State<TutamacSatiri> createState() => _TutamacSatiriState();
}

class _TutamacSatiriState extends State<TutamacSatiri> {
  bool _sagda = tutamacSagdaTercihi;

  Future<void> _cevir() async {
    final yeni = !_sagda;
    setState(() => _sagda = yeni);
    tutamacSagdaTercihi = yeni;
    await tutamacDeposu.yaz(yeni);
  }

  @override
  Widget build(BuildContext context) => AyarSatiri(
        ikon: 'GripVertical',
        baslik: 'Tutamaç sağda',
        altBaslik: 'Siparişleri elle sıralarken',
        onTap: _cevir,
        sag: SipKnob(acik: _sagda),
      );
}

/// Atlanan turlar kaybolmasın: rehber baştan gösterilir. Onay sorulmaz, iş verisine dokunmaz.
class RehberSifirlaSatiri extends StatelessWidget {
  const RehberSifirlaSatiri({super.key});

  @override
  Widget build(BuildContext context) => AyarSatiri(
        ikon: 'Compass',
        baslik: 'Rehberi baştan göster',
        altBaslik: 'Ekran turları ve ilk adımlar geri gelir',
        onTap: () async {
          await rehberDeposu.sifirla();
          if (context.mounted) SipToast.goster(context, 'Rehber baştan gösterilecek');
        },
      );
}

/// VERİYİ SUNUCUDAN BAŞTAN İNDİR — sıkışmış senkronun tek kurtarma yolu (saha arızası
/// 2026-09-12: imleç ilerleyip satırlar uygulanmazsa bir daha gelmez, çıkış+giriş de çözmez).
///
/// ONAY SORULUR: büyük bayide dakikalar sürer ve mobil veri harcar. İlerleme satırın altında
/// görünür ([IndirmeGostergesi]).
class BastanIndirSatiri extends StatelessWidget {
  const BastanIndirSatiri({super.key, required this.onBastanIndir});

  /// İndirme turu BAŞARIYLA bitti mi (sonuç bildirimi buna göre yazılır).
  final Future<bool> Function() onBastanIndir;

  Future<void> _indir(BuildContext context) async {
    if (indirmeIlerlemesi.suruyor) {
      SipToast.goster(context, 'İndirme sürüyor');
      return;
    }
    final onay = await sipOnay(
      context,
      baslik: 'Verileri baştan indir',
      mesaj: 'Bütün müşteri, ürün ve sipariş bilgileri yeniden indirilecek. '
          'Büyük bir listede bu birkaç dakika sürebilir. Kaydettiğiniz hiçbir şey silinmez.',
      onayEtiketi: 'İndir',
    );
    if (!onay || !context.mounted) return;
    SipToast.goster(context, 'Veriler indiriliyor');
    final basarili = await onBastanIndir();
    if (!context.mounted) return;
    SipToast.goster(
      context,
      basarili
          ? 'Veriler indirildi'
          : 'İndirme tamamlanamadı. İnternet bağlantınızı kontrol edip yeniden deneyin.',
    );
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AyarSatiri(
            ikon: 'CloudDownload',
            baslik: 'Verileri baştan indir',
            altBaslik: 'Müşteri ya da ürün eksik görünüyorsa',
            onTap: () => _indir(context),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 0, 14, 0),
            child: IndirmeGostergesi(),
          ),
        ],
      );
}

/// "Verileri baştan indir"in ilerlemesi (kullanıcı isteği 2026-09-26: "ne kadar kaldığını
/// gösteren bir şey olmalı"). Yalnız indirme sürerken çizilir; boşken yer kaplamaz.
///
/// Toplam biliniyorsa dolan çubuk + "3.200 / 31.400 kayıt, yüzde 10"; eski sunucu toplam
/// göndermezse belirsiz çubuk + inen sayı. Uydurma yüzde gösterilmez.
class IndirmeGostergesi extends StatelessWidget {
  const IndirmeGostergesi({super.key, this.ilerleme});

  /// Test dikişi; verilmezse uygulamanın tek ilerleme durumu dinlenir.
  final IndirmeIlerlemesi? ilerleme;

  @override
  Widget build(BuildContext context) {
    final kaynak = ilerleme ?? indirmeIlerlemesi;
    return ListenableBuilder(
      listenable: kaynak,
      builder: (context, _) {
        if (!kaynak.suruyor) return const SizedBox.shrink();
        final t = context.sip;
        final oran = kaynak.oran;
        final toplam = kaynak.toplam;
        final metin = toplam == null || oran == null
            ? '${sipSayi(kaynak.inen)} kayıt indirildi'
            : '${sipSayi(kaynak.inen)} / ${sipSayi(toplam)} kayıt, yüzde ${(oran * 100).floor()}';
        return Padding(
          padding: const EdgeInsets.only(top: SipSpace.md, bottom: SipSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: SipRadius.brHap,
                child: LinearProgressIndicator(
                  value: oran,
                  minHeight: 6,
                  backgroundColor: t.surface2,
                  color: t.accent,
                ),
              ),
              const SizedBox(height: SipSpace.sm),
              Text(metin, style: SipText.metin(12, w: 600).copyWith(color: t.muted)),
            ],
          ),
        );
      },
    );
  }
}
