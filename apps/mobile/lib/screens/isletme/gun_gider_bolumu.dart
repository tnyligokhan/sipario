// GİDER SATIRI ve kategori ikonu — prototip `ExpRow` / `EXP_ICON` (dilim 6). Satırı Giderler
// sayfası, ikonu gider penceresi ve Kasa dökümü kullanır. Eski "Giderler" bölümü Kasa yeniden
// tasarımında (2026-12-12) "Para hareketleri"nin Giderler satırına dönüştü.

import 'package:flutter/material.dart';

import '../../repo/gider_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../orders/order_queries.dart' show saatBicimi;

/// Gider kategorisinin ikonu (prototip `EXP_ICON`). Kategori yoksa açıklamadan tahmin edilir;
/// bilinmeyen her şey makbuz ikonudur.
String giderIkonu(String? kategoriYaDaAciklama) {
  final k = trKucuk((kategoriYaDaAciklama ?? '').trim());
  if (k.startsWith('yakıt') || k.startsWith('benzin') || k.startsWith('mazot')) return 'Fuel';
  if (k.startsWith('yemek')) return 'Utensils';
  if (k.startsWith('bakım') || k.startsWith('tamir') || k.startsWith('lastik')) return 'Wrench';
  if (k.startsWith('mal alımı')) return 'PackagePlus';
  return 'ReceiptTurkishLira';
}

/// Tek gider satırı (prototip `ExpRow`): kategori ikonu · açıklama · saat ve giren · tutar.
class GiderSatirKarti extends StatelessWidget {
  const GiderSatirKarti({
    super.key,
    required this.satir,
    this.onIptal,
    this.adYaz = true,
    this.gunEtiketi,
  });

  final GiderSatiri satir;

  /// Satıra dokunuş; null ise satır DOKUNULAMAZ (yetkisiz kullanıcı ya da geçmiş gün).
  /// Dokunup "yetkiniz yok" görmek, olmayan bir yolu varmış gibi göstermektir.
  final VoidCallback? onIptal;

  /// Kişi kapsamında ad HER SATIRDA tekrarlanmaz — kimin olduğu zaten başlıkta yazıyor.
  final bool adYaz;

  /// Saatin önüne yazılan gün (Giderler sayfasında birden çok gün listelenirken); null = yok.
  final String? gunEtiketi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final iptal = satir.iptalEdildi;
    final ne = (satir.aciklama ?? '').trim();
    final kat = (satir.kategori ?? '').trim();
    final soluk = iptal ? t.faint : t.ink;

    // İPTAL EDİLMİŞ SATIR TEKRAR DOKUNULAMAZ: ikinci bir iptal, parayı ikinci kez geri vermek
    // olurdu (ara tahsilat kartındaki kuralın aynısı).
    final dokunulur = onIptal != null && !iptal;
    return SipDokun(
      onTap: dokunulur ? onIptal : null,
      radius: SipRadius.br18,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.ink.withValues(alpha: .06), shape: BoxShape.circle),
              child: SipIcon(giderIkonu(kat.isEmpty ? ne : kat), boyut: 17, renk: soluk),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    // AÇIKLAMA İSTEĞE BAĞLIDIR; boşken satır "Gider" der. Boş bir başlık basmak
                    // ya da satırı gizlemek, kasadan çıkmış gerçek bir parayı görünmez kılardı.
                    ne.isNotEmpty ? ne : (kat.isNotEmpty ? kat : 'Gider'),
                    style: SipText.metin(14.5, w: 700).copyWith(
                      color: soluk,
                      decoration: iptal ? TextDecoration.lineThrough : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    [
                      // Prototip `ExpRow`: açıklama varsa kategori alt satırda yazar.
                      if (ne.isNotEmpty && kat.isNotEmpty) kat,
                      if (gunEtiketi != null) '${gunEtiketi!} ${saatBicimi(satir.occurredAt)}'
                      else saatBicimi(satir.occurredAt),
                      if (adYaz && satir.harcayanAd.isNotEmpty) satir.harcayanAd,
                      if (!satir.gonderildi) 'cihazda',
                      if (satir.onayBekliyor) 'onay bekliyor',
                      if (iptal) 'iptal edildi',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.tutar(12).copyWith(color: t.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '−${sipPara(satir.kurus)}',
              style: SipText.tutar(15, w: 800).copyWith(
                color: soluk,
                decoration: iptal ? TextDecoration.lineThrough : null,
                decorationColor: iptal ? t.faint : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
