// İPTAL ONAY AKIŞI — kuryenin iptal TALEBİ, patronun onay/ret kararı.
//
// ══ NEDEN VAR (kullanıcı isteği 2026-08-22) ═══════════════════════════════════════════════
// "Kurye siparişi iptal ettiğinde, patrona Onayla veya Reddet şeklinde bildirim gitmeli."
//
// Bugüne kadar iptal YALNIZ yöneticinin yetkisiydi (`yetkiler().siparisIptal` = ofis) ve
// kuryenin elinde hiçbir yol yoktu: müşteri kapıda "vazgeçtim" dediğinde kurye patronu arayıp
// anlatmak zorundaydı. Ters uç da kabul edilemezdi — kuryeye doğrudan iptal vermek, teslim
// edilmemiş bir işi kimseye sormadan defterden silmek demekti.
//
// ÇÖZÜM: kurye TALEP açar, sipariş AÇIK KALIR, karar patronundur.
//
// ══ NEDEN AYRI DOSYA ══════════════════════════════════════════════════════════════════════
// `order_detail_screen.dart` 376 satırdı ve bu akış hem bant hem düğme hem üç ayrı onay
// sheet'i getiriyordu (depo sınırı 500). Ayrım da konuya göre doğal: burada YALNIZ iptal
// kararının yüzeyi var, detay ekranı iki widget çağırıyor.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/order_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../repo/team.dart';
import 'order_detail_eylemler.dart' show YumusakTehlikeButonu;
import 'order_queries.dart';

/// BEKLEYEN İPTAL TALEBİ BANDI — sipariş detayının en üstünde.
///
/// İKİ AYRI YÜZ, TEK BİLEŞEN:
///  • İPTAL YETKİSİ OLAN (patron/tezgâh) → "Onayla" ve "Reddet" düğmeleri.
///  • YETKİSİ OLMAYAN (talebi açan kurye) → yalnız "onay bekliyor" bilgisi.
/// İkincisi olmadan kurye talebinin gidip gitmediğini bilemez ve aynı talebi tekrar açardı.
///
/// TALEP YOKSA HİÇBİR ŞEY ÇİZİLMEZ ([SizedBox.shrink]) — boş bir kutu, ekranı sebepsiz uzatır.
class IptalTalebiBandi extends StatelessWidget {
  const IptalTalebiBandi({
    super.key,
    required this.db,
    required this.order,
    this.writable = true,
  });

  final AppDatabase db;
  final Order order;

  /// Abonelik kilidi. Kilitliyken karar düğmeleri çizilmez ama BANT DURUR: patron bekleyen
  /// talebi görmeye devam etmeli, yoksa abonelik yenilendiğinde ondan haberi olmaz.
  final bool writable;

  @override
  Widget build(BuildContext context) {
    // Kapalı siparişte bekleyen talep zaten olamaz (`iptalTalebiCoz` teslim/iptali son olay
    // sayar), ama sorguyu hiç kurmamak daha ucuz.
    if (order.status != 'open') return const SizedBox.shrink();

    return StreamBuilder<IptalTalebi?>(
      stream: watchIptalTalebi(db, order.id),
      builder: (context, snap) {
        final talep = snap.data;
        if (talep == null) return const SizedBox.shrink();
        return _Bant(db: db, order: order, talep: talep, writable: writable);
      },
    );
  }
}

class _Bant extends StatefulWidget {
  const _Bant({
    required this.db,
    required this.order,
    required this.talep,
    required this.writable,
  });

  final AppDatabase db;
  final Order order;
  final IptalTalebi talep;
  final bool writable;

  @override
  State<_Bant> createState() => _BantState();
}

class _BantState extends State<_Bant> {
  /// ⚠️ YETKİ GELECEĞİ `build` İÇİNDE KURULMAZ, `initState`te BİR KEZ kurulur.
  ///
  /// Bant iki akışa (talep · ekip) abone ve her tikte yeniden çiziliyor. `FutureBuilder`ın
  /// geleceğini build'de üretmek, her tikte geleceği SIFIRLAR: "Onayla"/"Reddet" düğmeleri bir
  /// kare kaybolur, sonra geri gelir. Karar düğmesinin gözünün önünde titremesi, patronun
  /// yanlış düğmeye basmasına giden en kısa yoldur.
  late final Future<RolYetkileri> _yetki = oturumYetkileri(widget.db);

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final talep = widget.talep;
    final writable = widget.writable;
    final db = widget.db;

    return StreamBuilder<List<User>>(
      stream: watchTeam(db),
      initialData: const [],
      builder: (context, ekipSnap) {
        // AD ÇÖZÜLEMEZSE HİÇ YAZILMAZ, ham kimlik BASILMAZ: çağrı atfındaki kuralın aynısı.
        final ad = kullaniciAdi(ekipSnap.data ?? const [], talep.isteyenUserId);
        final baslik = ad == null ? 'İptal talebi var' : '$ad iptal istedi';

        return FutureBuilder<RolYetkileri>(
          future: _yetki,
          builder: (context, yetkiSnap) {
            // Yetki gelene kadar KARAR DÜĞMESİ ÇİZİLMEZ (güvenli taraf): bir kare boyunca
            // görünen "Onayla" düğmesi, kuryenin kendi talebini onaylayabilmesi demekti.
            final karar = (yetkiSnap.data?.siparisIptal ?? false) && writable;

            // "Onay bekliyor" da yetki BİLİNENE KADAR yazılmaz: yoksa patron bir kare boyunca
            // kendi bekleyeceğini okur, sonra düğmeler belirir. Yanlış bir cümleyi kısa süre
            // göstermek, hiç göstermemekten kötüdür.
            final bekliyorYazilir = yetkiSnap.hasData && !karar;

            return Padding(
              padding: const EdgeInsets.only(top: SipSpace.xl),
              child: Container(
                padding: const EdgeInsets.all(SipSpace.x2),
                // Prototip (kurye iptal istiyor kutusu): `bg-coral/10`, mercan ikon, metin mürekkep.
                decoration: BoxDecoration(color: t.dangerSoft, borderRadius: SipRadius.br2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: SipIcon(SipIcons.alert, boyut: 16, kalinlik: 2, renk: t.danger),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(baslik,
                                  style: SipText.metin(13, w: 800).copyWith(color: t.ink)),
                              if (talep.gerekce != null) ...[
                                const SizedBox(height: 3),
                                Text(talep.gerekce!,
                                    style: SipText.metin(12.5).copyWith(color: t.ink2)),
                              ],
                              if (bekliyorYazilir) ...[
                                const SizedBox(height: 3),
                                Text('Onay bekliyor',
                                    style: SipText.metin(12).copyWith(color: t.muted)),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (karar) ...[
                      const SizedBox(height: SipSpace.xl),
                      Row(
                        children: [
                          Expanded(
                            child: YumusakTehlikeButonu(
                              etiket: 'Reddet',
                              onTap: () => _reddet(context),
                            ),
                          ),
                          const SizedBox(width: SipSpace.md),
                          Expanded(
                            child: SipButon(
                              etiket: 'Onayla',
                              yukseklik: 44,
                              onTap: () => _onayla(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// ONAY = İPTALİN KENDİSİ. Ayrı bir "cancel_approved" olayı AÇILMADI: iptalin tek doğru
  /// kaydı `cancelled`tır ve ikinci bir olay, siparişin durumunu türeten iki ayrı kural
  /// demekti. Onayın izi zaten geçmişte durur (talep → iptal, sırayla).
  Future<void> _onayla(BuildContext context) async {
    final onay = await sipOnay(
      context,
      baslik: 'İptal onaylansın mı?',
      mesaj: 'Sipariş iptal olarak işaretlenir, kayıt silinmez',
      onayEtiketi: 'Onayla',
      tehlike: true,
    );
    if (!onay || !context.mounted) return;
    await OrderRepository(widget.db).cancel(widget.order.id);
    if (!context.mounted) return;
    SipToast.goster(context, 'İptal onaylandı');
  }

  Future<void> _reddet(BuildContext context) async {
    await OrderRepository(widget.db).iptalTalebiniReddet(widget.order.id);
    if (!context.mounted) return;
    SipToast.goster(context, 'İptal talebi reddedildi');
  }
}
