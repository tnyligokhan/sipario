// SİPARİŞ DETAYININ ALT BÖLÜMLERİ — prototip `OrderSheet`: Ürünler, bilgi kutusu (sipariş notu,
// götüren, ödeme özeti), "Cihazda" uyarısı ve sabit alt bölüm (Teslim et · Kuryeye ver /
// Götüreni değiştir · İptal; iptalde neden çipleri).

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../data/app_database.dart';
import 'order_queries.dart';

/// Prototip `CANCEL_REASONS` — iptalde zorunlu seçilir.
const List<String> kIptalNedenleri = [
  'Müşteri vazgeçti',
  'Adreste yok',
  'Yanlış sipariş',
  'Stok yok',
];

class SiparisUrunleri extends StatelessWidget {
  const SiparisUrunleri({super.key, required this.satirlar, this.onDuzenle});

  final List<OrderLine> satirlar;

  /// "Düzenle" — açık siparişte ve yetki varken.
  final VoidCallback? onDuzenle;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final toplam = satirlar.fold(0, (s, l) => s + l.lineTotalKurus);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text('Ürünler', style: SipText.metin(12.5, w: 700).copyWith(color: t.muted)),
              ),
              if (onDuzenle != null)
                SipDokun(
                  onTap: onDuzenle,
                  radius: SipRadius.brHap,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    children: [
                      SipIcon('PenLine', boyut: 13, renk: t.ink),
                      const SizedBox(width: 4),
                      Text('Düzenle', style: SipText.metin(12.5, w: 700).copyWith(color: t.ink)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final l in satirlar)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.ton, borderRadius: SipRadius.br18),
                  child: Text(
                    serbestMi(l) ? '1' : '${l.qty}',
                    style: SipText.tutar(15, w: 800).copyWith(color: t.ink),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(15, w: 600).copyWith(color: t.ink),
                      ),
                      Text(
                        serbestMi(l)
                            ? 'tek seferlik'
                            : '${sipPara(l.unitPriceKurus)} / ${l.unit ?? 'adet'}'
                                  '${l.discountKurus > 0 ? ', iskonto ${sipPara(l.discountKurus)}' : ''}',
                        style: SipText.tutar(12.5, w: 500).copyWith(color: t.muted),
                      ),
                      if ((l.note ?? '').trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: SipPil(
                            etiket: l.note!.trim(),
                            ikon: 'StickyNote',
                            renk: t.butterInk,
                            zemin: t.butter,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  sipPara(l.lineTotalKurus),
                  style: SipText.tutar(15, w: 700).copyWith(color: t.ink),
                ),
              ],
            ),
          ),
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.only(top: 14),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.line)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text('Toplam', style: SipText.metin(14, w: 600).copyWith(color: t.muted)),
              ),
              Text(
                sipPara(toplam),
                style: SipText.tutar(28, w: 800).copyWith(color: t.ink, height: 1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bilgi kutusunun bir satırı.
class SiparisBilgiSatiri {
  const SiparisBilgiSatiri({
    required this.ikon,
    required this.etiket,
    required this.deger,
    this.sag,
    this.onTap,
  });

  final String ikon;
  final String etiket;
  final String deger;
  final Widget? sag;
  final VoidCallback? onTap;
}

/// Sipariş notu · götüren · ödeme özeti kutusu. Satır yoksa hiç çizilmez.
class SiparisBilgiKutusu extends StatelessWidget {
  const SiparisBilgiKutusu({super.key, required this.satirlar});

  final List<SiparisBilgiSatiri> satirlar;

  @override
  Widget build(BuildContext context) {
    if (satirlar.isEmpty) return const SizedBox.shrink();
    final t = context.sip;
    return Container(
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: const BorderRadius.all(Radius.circular(22)),
        border: Border.all(color: t.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, s) in satirlar.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            SipDokun(
              onTap: s.onTap,
              padding: EdgeInsets.fromLTRB(16, 12, s.sag == null ? 16 : 8, 12),
              child: Row(
                children: [
                  SipIcon(s.ikon, boyut: 17, renk: t.faint),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.etiket, style: SipText.metin(11.5, w: 600).copyWith(color: t.muted)),
                        Text(s.deger, style: SipText.metin(14, w: 600).copyWith(color: t.ink)),
                      ],
                    ),
                  ),
                  if (s.sag != null) s.sag!,
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Cihazda, internet gelince gönderilecek" — sipariş henüz sunucuya gitmediyse.
class SiparisGonderilmediUyarisi extends StatelessWidget {
  const SiparisGonderilmediUyarisi({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          SipIcon('CloudOff', boyut: 14, renk: t.danger),
          const SizedBox(width: 6),
          Text(
            'Cihazda, internet gelince gönderilecek',
            style: SipText.metin(12.5, w: 600).copyWith(color: t.danger),
          ),
        ],
      ),
    );
  }
}

/// İptal kipinin gövdesi: neden çipleri + Vazgeç / onay. Neden seçilmeden onay pasif.
class IptalNedeniSecimi extends StatefulWidget {
  const IptalNedeniSecimi({
    super.key,
    required this.onayEtiketi,
    required this.onVazgec,
    required this.onOnay,
    this.baslik = 'Neden iptal ediliyor',
    this.aciklama,
  });

  /// "Siparişi iptal et" (yönetici) ya da "İptal iste" (kurye).
  final String onayEtiketi;

  /// Çiplerin üstündeki başlık; kuryede "Teslim edemedim" (prototip `CancelReqSheet`).
  final String baslik;

  /// Başlığın altındaki açıklama; kuryede isteğin patrona gittiğini söyler.
  final String? aciklama;
  final VoidCallback onVazgec;
  final ValueChanged<String> onOnay;

  @override
  State<IptalNedeniSecimi> createState() => _IptalNedeniSecimiState();
}

class _IptalNedeniSecimiState extends State<IptalNedeniSecimi> {
  String? _neden;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            widget.baslik,
            style: SipText.metin(13, w: 700).copyWith(color: t.muted),
          ),
        ),
        if (widget.aciklama != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(
              widget.aciklama!,
              style: SipText.metin(14, h: 1.5).copyWith(color: t.muted),
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final n in kIptalNedenleri)
              SipCip(etiket: n, secili: _neden == n, onTap: () => setState(() => _neden = n)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SipButon(etiket: 'Vazgeç', tur: SipButonTuru.ikincil, onTap: widget.onVazgec),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SipButon(
                etiket: widget.onayEtiketi,
                tur: SipButonTuru.mercan,
                onTap: _neden == null ? null : () => widget.onOnay(_neden!),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
