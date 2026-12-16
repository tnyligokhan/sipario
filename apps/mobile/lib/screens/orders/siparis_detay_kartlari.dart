// SİPARİŞ DETAYININ ÜST KARTLARI — prototip `Tracker` ve `OrderSheet` müşteri kartı.
//
// İzleyici: "Alındı → Mert'e verildi → Teslim" adımları ve saatleri. Kurye kullanmayan bayide iki
// adım (Alındı → Teslim). İptal edilmiş siparişte adımlar yerine iptal nedeni.
//
// Müşteri kartı: ad (dokununca müşteri sayfası), numara ve telefon, adres, borç, kurye notu;
// altında Ara / WhatsApp / Yol tarifi (konum yoksa Konum ekle).

import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'musteri_eylemleri.dart';
import 'order_queries.dart';

/// Siparişin olayları (zaman sırasıyla) — izleyicinin ve iptal nedeninin kaynağı.
Stream<List<OrderEvent>> watchSiparisOlaylari(AppDatabase db, String orderId) =>
    (db.select(db.orderEvents)
          ..where((e) => e.orderId.equals(orderId))
          ..orderBy([(e) => OrderingTerm.asc(e.occurredAt)]))
        .watch();

/// `cancelled` olayının yükündeki neden ("Müşteri vazgeçti"); yoksa null.
String? iptalNedeni(List<OrderEvent> olaylar) {
  for (final e in olaylar.reversed) {
    if (e.eventType != 'cancelled' || e.payload == null) continue;
    try {
      final yuk = jsonDecode(e.payload!);
      if (yuk is Map && yuk['reason'] is String && (yuk['reason'] as String).isNotEmpty) {
        return yuk['reason'] as String;
      }
    } on FormatException {
      return null;
    }
  }
  return null;
}

String? _sonZaman(List<OrderEvent> olaylar, String tur) {
  for (final e in olaylar.reversed) {
    if (e.eventType == tur) return e.occurredAt;
  }
  return null;
}

/// Türkçe yönelme eki: "Mert'e", "Ali'ye", "Emre'ye".
String yonelme(String ad) {
  const kalin = 'aıou';
  const unluler = 'aeıioöuü';
  final kucuk = ad.toLowerCase();
  String? son;
  for (var i = kucuk.length - 1; i >= 0; i--) {
    if (unluler.contains(kucuk[i])) {
      son = kucuk[i];
      break;
    }
  }
  final ek = (son != null && kalin.contains(son)) ? 'a' : 'e';
  final unluyleBiter = unluler.contains(kucuk.isEmpty ? '' : kucuk[kucuk.length - 1]);
  return "$ad'${unluyleBiter ? 'y' : ''}$ek";
}

class SiparisIzleyici extends StatelessWidget {
  const SiparisIzleyici({
    super.key,
    required this.order,
    required this.olaylar,
    required this.kuryeKisaAd,
    required this.ben,
    required this.tekKisilik,
  });

  final Order order;
  final List<OrderEvent> olaylar;

  /// Götürenin kısa adı (yoksa null).
  final String? kuryeKisaAd;

  /// Götüren oturumdaki kullanıcı mı ("Sizde").
  final bool ben;
  final bool tekKisilik;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    if (order.status == 'cancelled') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: t.ink.withValues(alpha: 0.05),
          borderRadius: SipRadius.br20,
        ),
        child: Row(
          children: [
            SipIcon('CircleX', boyut: 16, renk: t.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                iptalNedeni(olaylar) ?? 'İptal edildi',
                style: SipText.metin(13.5, w: 600).copyWith(color: t.muted),
              ),
            ),
          ],
        ),
      );
    }
    final kurye = order.assignedUserId != null;
    final adimlar = <(String, String?)>[
      ('Alındı', order.occurredAt),
      if (!tekKisilik)
        (
          kurye
              ? (ben ? 'Sizde' : '${yonelme(kuryeKisaAd ?? 'Kurye')} verildi')
              : 'Kuryeye verildi',
          kurye ? _sonZaman(olaylar, 'assigned') : null,
        ),
      ('Teslim', _sonZaman(olaylar, 'delivered')),
    ];
    final n = adimlar.length;
    final simdiki = order.status == 'delivered' ? n - 1 : (!tekKisilik && kurye ? 1 : 0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (var i = 0; i < n; i++) ...[
                _Nokta(dolu: i <= simdiki, simdiki: i == simdiki && order.status == 'open'),
                if (i < n - 1)
                  Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: i < simdiki ? t.ink : t.ink.withValues(alpha: 0.1),
                        borderRadius: SipRadius.brHap,
                      ),
                    ),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < n; i++)
                Expanded(
                  child: Column(
                    crossAxisAlignment: i == 0
                        ? CrossAxisAlignment.start
                        : (i == n - 1 ? CrossAxisAlignment.end : CrossAxisAlignment.center),
                    children: [
                      Text(
                        adimlar[i].$1,
                        style: SipText.metin(
                          12,
                          w: 600,
                        ).copyWith(color: i <= simdiki ? t.ink : t.faint),
                      ),
                      Text(
                        adimlar[i].$2 != null && i <= simdiki ? saatBicimi(adimlar[i].$2!) : '—',
                        style: SipText.tutar(12, w: 500).copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Nokta extends StatelessWidget {
  const _Nokta({required this.dolu, required this.simdiki});

  final bool dolu;
  final bool simdiki;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: dolu ? t.ink : t.ink.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        // Prototipte şimdiki adım "nefes alır"; süs animasyonu taşınmaz (F.3), yerine durağan
        // tereyağı halka.
        border: simdiki ? Border.all(color: t.butter, width: 3, strokeAlign: 1) : null,
      ),
    );
  }
}

/// Müşteri kartı. Müşterisiz siparişte [SiparisTezgahKarti] kullanılır.
class SiparisMusteriKarti extends StatelessWidget {
  const SiparisMusteriKarti({
    super.key,
    required this.musteri,
    required this.telefon,
    required this.adres,
    required this.onMusteri,
    this.onKonumEkle,
  });

  final Customer musteri;
  final String? telefon;
  final AdresBilgi? adres;
  final VoidCallback onMusteri;

  /// Konum penceresi: konum yokken "Konum ekle" düğmesi ve adres satırı açar.
  final VoidCallback? onKonumEkle;

  bool get _konumVar => adres?.lat != null && adres?.lng != null;

  Future<void> _sonuc(BuildContext context, Future<String?> islem) async {
    final hata = await islem;
    if (hata != null && context.mounted) SipToast.goster(context, hata, hata: true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final altSatir = [if (musteri.code != null) '#${musteri.code}', ?telefon].join(' · ');
    final adresMetni = adres?.tamMetin;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: t.bg, borderRadius: SipRadius.br24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SipDokun(
            onTap: onMusteri,
            radius: SipRadius.br20,
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              musteri.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SipText.metin(17, w: 800).copyWith(color: t.ink),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SipIcon('ChevronRight', boyut: 16, renk: t.faint),
                        ],
                      ),
                      if (altSatir.isNotEmpty)
                        Text(altSatir, style: SipText.tutar(13, w: 500).copyWith(color: t.muted)),
                    ],
                  ),
                ),
                if (musteri.balanceKurus > 0) ...[
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Borç', style: SipText.metin(11.5, w: 600).copyWith(color: t.muted)),
                      Text(
                        sipPara(musteri.balanceKurus),
                        style: SipText.tutar(15, w: 800).copyWith(color: t.danger),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Adres satırı AYRI dokunulur (müşteri düğmesinin İÇİNDE değil: iç içe dokunmada ikisi birden
          // ateşlenirdi): konum kaydı penceresi (kullanıcı isteği
          // 2026-07-29, kurye kapının önünde konumu tek dokunuşla kaydeder).
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onKonumEkle,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SipIcon('MapPin', boyut: 15, renk: t.muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      (adresMetni == null || adresMetni.isEmpty) ? 'Adres girilmemiş' : adresMetni,
                      style: SipText.metin(13, w: 500).copyWith(color: t.ink),
                    ),
                  ),
                  // Kapıdaki kurye konumu buradan alır (kullanıcı isteği 2026-12-15): adres satırının
                  // dokunulabildiği görünmüyordu. Adres yoksa kaydedilecek yer de yoktur.
                  if (onKonumEkle != null && adres != null) ...[
                    const SizedBox(width: 8),
                    _KonumHapi(konumVar: _konumVar),
                  ],
                ],
              ),
            ),
          ),
          if ((musteri.note ?? '').trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SipIcon('StickyNote', boyut: 14, renk: t.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Kurye notu ',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: musteri.note!.trim()),
                        ],
                      ),
                      style: SipText.metin(12.5).copyWith(color: t.ink),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                _EylemHapi(
                  ikon: 'Phone',
                  etiket: 'Ara',
                  onTap: () => _sonuc(context, musteriyiAra(telefon)),
                ),
                const SizedBox(width: 6),
                _EylemHapi(
                  ikon: 'MessageCircle',
                  etiket: 'WhatsApp',
                  onTap: () => _sonuc(context, whatsappAc(telefon)),
                ),
                const SizedBox(width: 6),
                // Adres varken konum hapı adresin yanında durur (2026-12-15); ikinci bir
                // "Konum ekle" aynı işi tekrar ederdi. Konum yoksa Yol tarifi nedenini söyler.
                _konumVar || (adres != null && onKonumEkle != null)
                    ? _EylemHapi(
                        ikon: 'Navigation',
                        etiket: 'Yol tarifi',
                        onTap: _konumVar
                            ? () => _sonuc(context, konumuHaritadaAc(adres, etiket: musteri.name))
                            : () => SipToast.goster(context,
                                'Konum kayıtlı değil, adresin yanındaki Konum al ile kaydedin'),
                      )
                    : _EylemHapi(
                        ikon: 'MapPinPlus',
                        etiket: 'Konum ekle',
                        onTap:
                            onKonumEkle ??
                            () =>
                                SipToast.goster(context, 'Konum kaydı için müşteri sayfasını açın'),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Adres satırının sağındaki konum durumu: konum yoksa "Konum al", varsa "Konum var".
/// Dokunuşu satırın kendisi karşılar (konum penceresi), hap yalnız görünür işarettir.
class _KonumHapi extends StatelessWidget {
  const _KonumHapi({required this.konumVar});

  final bool konumVar;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    // Prototip konumu uyarı rengiyle değil nötr yazar (`MapPinCheck`/`MapPinOff`, `text-sub`);
    // kayıtlı konum yeşil kalır, eksik konum gri haptır.
    final renk = konumVar ? t.ok : t.ink2;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: konumVar ? t.okSoft : t.surface2,
        borderRadius: SipRadius.brHap,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SipIcon(konumVar ? 'MapPinCheck' : 'MapPinPlus', boyut: 13, kalinlik: 2.2, renk: renk),
          const SizedBox(width: 4),
          Text(
            konumVar ? 'Konum var' : 'Konum al',
            style: SipText.metin(11.5, w: 800).copyWith(color: renk),
          ),
        ],
      ),
    );
  }
}

class _EylemHapi extends StatelessWidget {
  const _EylemHapi({required this.ikon, required this.etiket, required this.onTap});

  final String ikon;
  final String etiket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Expanded(
      child: Semantics(
        button: true,
        label: etiket,
        excludeSemantics: true,
        child: SipDokun(
          onTap: onTap,
          zemin: t.surface,
          radius: SipRadius.brHap,
          golge: t.koyu ? null : SipGolge.soft,
          olcekle: true,
          child: SizedBox(
            height: 44,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SipIcon(ikon, boyut: 16, renk: t.ink),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    etiket,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(13, w: 700).copyWith(color: t.ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Müşterisiz (tezgâh) siparişin kartı.
class SiparisTezgahKarti extends StatelessWidget {
  const SiparisTezgahKarti({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: t.bg, borderRadius: SipRadius.br24),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.surface, shape: BoxShape.circle),
            child: SipIcon('Store', boyut: 19, renk: t.ink),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tezgâh satışı', style: SipText.metin(16, w: 800).copyWith(color: t.ink)),
              Text('Müşterisiz satış', style: SipText.metin(12.5).copyWith(color: t.muted)),
            ],
          ),
        ],
      ),
    );
  }
}
