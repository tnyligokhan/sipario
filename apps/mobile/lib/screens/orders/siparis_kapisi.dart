// SİPARİŞ AÇMA KAPISI — yeni siparişin müşterisi belli olduğu anda koşan TEK doğrulama.
//
// NEDEN TEK DOSYA, TEK FONKSİYON: sipariş oluşturmanın birden çok giriş noktası var (sipariş
// listesindeki FAB, müşteri kartındaki "Sipariş Oluştur", çağrı kartı, form içindeki müşteri
// seçimi). Kuralı her birine kopyalamak, kopyalardan birinin güncellenmediği gün kapıyı SESSİZCE
// delmek demektir — kara liste kuralı bunu bir kez yaşadı (`kara_liste.dart` başlığı).
//
// KAPI FORMUN İÇİNDE DURUR, ÇAĞIRANLARDA DEĞİL. Bütün giriş noktaları `OrderFormScreen`e varır ve
// müşteri forma yalnız İKİ yoldan girer: dışarıdan hazır gelir (`initialCustomerId`) ya da adım
// 1'de seçilir. Kapıyı bu iki noktaya bağlamak, yarın eklenecek dördüncü giriş noktasını da
// kendiliğinden kapsar; çağıranlara dağıtılmış bir kapı ise yeni çağıranı kapsamaz.
//
// Ekran metinleri SÖZLEŞMEDİR — testler bu sabitlere/üreticilere bağlanır, dizgeye değil.

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../customers/kara_liste.dart';
import 'order_queries.dart';

const String acikSiparisUyariBasligi = 'Bu müşterinin açık siparişi var';
const String acikSiparisOnayEtiketi = 'Yine de oluştur';
const String acikSiparisVazgecEtiketi = 'Vazgeç';

/// Uyarı cümlesi. "Emin misiniz?" TEK BAŞINA hiçbir şey anlatmaz ve kullanıcıyı her seferinde
/// aynı refleksle onaylamaya alıştırır; karar ancak SAYIYLA verilir:
///  • kaç açık sipariş var (bir tane mi, yoksa müşteri üst üste mi arıyor),
///  • en yenisi ne zaman ve hangi kodla girildi (kullanıcı onu listede bulup bakabilsin).
///
/// Kod henüz atanmamışsa (sipariş senkronlanmadı — `siparisKodu` kuralı: uydurma numara YAZILMAZ)
/// satırda yalnız zaman kalır; eksik parça cümleyi bozmaz.
String acikSiparisUyariMesaji({
  required String musteriAd,
  required int adet,
  required Order enYeni,
  DateTime? simdi,
}) {
  final parcalar = [?siparisKodu(enYeni.code), saatBicimi(enYeni.occurredAt, simdi: simdi)];
  return '$musteriAd için $adet açık sipariş kayıtlı.\n'
      'En yenisi: ${parcalar.join(', ')}\n\n'
      'Yine de yeni bir sipariş oluşturulsun mu?';
}

/// Siparişi açmadan önce koşan kapı. `true` = devam edilebilir.
///
/// İKİ kural sırayla uygulanır ve sırası önemlidir:
///  1. KARA LİSTE — sert engel, onaylanamaz (yetkisi olan müşteri kaydından kaldırır).
///  2. AÇIK SİPARİŞ — yumuşak uyarı, onaylanabilir. Aynı müşteriye ikinci siparişi açmak MEŞRU
///     bir iştir (müşteri gerçekten bir şey daha isteyebilir); engellenmez, yalnız görünür kılınır.
///
/// AÇIK SİPARİŞİ OLMAYAN MÜŞTERİDE HİÇBİR ŞEY GÖSTERİLMEZ. Yanlış alarm, gerçek alarmı görünmez
/// yapar: her siparişte onaylanan bir diyalog iki gün içinde okunmadan kapatılan bir engele döner.
Future<bool> siparisAcmadanOnceDogrula(
  BuildContext context, {
  required AppDatabase db,
  required Customer musteri,
  bool acikSiparisSor = true,
}) async {
  if (karaListede(musteri)) {
    SipToast.goster(context, karaListeSiparisMesaji(musteri.name));
    return false;
  }
  if (!acikSiparisSor) return true;
  return acikSiparisUyarisi(context, db: db, musteriId: musteri.id);
}

/// Prototip `GuardSheet` — yeni arayüzde (2026-12-03, ENVANTER D.20) SİPARİŞ KAYDEDİLİRKEN sorulur:
/// "Bu müşterinin açık siparişi var", en yenisinin kartı (kod, ne zaman, kalemler, tutar, kimde)
/// ve Vazgeç / Yine de oluştur. Açık sipariş yoksa hiçbir şey sormadan true döner.
Future<bool> acikSiparisUyarisi(
  BuildContext context, {
  required AppDatabase db,
  required String musteriId,
}) async {
  final acik = await acikSiparisler(db, musteriId);
  if (acik.isEmpty) return true;
  final enYeni = acik.first;
  final kalemler = await (db.select(
    db.orderLines,
  )..where((l) => l.orderId.equals(enYeni.id) & l.deletedAt.isNull())).get();
  final kurye = enYeni.assignedUserId == null
      ? null
      : await (db.select(
          db.users,
        )..where((u) => u.id.equals(enYeni.assignedUserId!))).getSingleOrNull();
  if (!context.mounted) return false;
  final sonuc = await sipSheet<bool>(
    context,
    baslik: acikSiparisUyariBasligi,
    govde: (ctx) => _UyariGovdesi(
      siparis: enYeni,
      kalemler: kalemler,
      kuryeAdi: kurye?.name,
      adet: acik.length,
    ),
    altBolum: (ctx) => Row(
      children: [
        Expanded(
          child: SipButon(
            etiket: acikSiparisVazgecEtiketi,
            tur: SipButonTuru.ikincil,
            yukseklik: SipButonBoy.buyuk,
            onTap: () => Navigator.of(ctx).pop(false),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SipButon(
            etiket: acikSiparisOnayEtiketi,
            yukseklik: SipButonBoy.buyuk,
            onTap: () => Navigator.of(ctx).pop(true),
          ),
        ),
      ],
    ),
  );
  return sonuc == true;
}

class _UyariGovdesi extends StatelessWidget {
  const _UyariGovdesi({
    required this.siparis,
    required this.kalemler,
    required this.kuryeAdi,
    required this.adet,
  });

  final Order siparis;
  final List<OrderLine> kalemler;
  final String? kuryeAdi;
  final int adet;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final kod = siparisKodu(siparis.code);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.butter.withValues(alpha: 0.6),
            borderRadius: const BorderRadius.all(Radius.circular(22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      kod == null ? 'EN YENİSİ' : 'EN YENİSİ · $kod',
                      style: SipText.metin(
                        12,
                        w: 800,
                      ).copyWith(color: t.ink.withValues(alpha: 0.55), letterSpacing: 1),
                    ),
                  ),
                  Text(
                    '${gecenSure(siparis.occurredAt)} önce',
                    style: SipText.tutar(12.5, w: 700).copyWith(color: t.ink),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      kalemler.map((l) => '${l.qty} × ${l.productName}').join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(15.5, w: 800).copyWith(color: t.ink),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    sipPara(siparis.totalKurus),
                    style: SipText.tutar(15.5, w: 800).copyWith(color: t.ink),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${kuryeAdi == null ? 'Henüz kuryeye verilmedi' : '${kuryeAdi!.split(' ').first} götürüyor'}'
                '${adet > 1 ? ' · toplam $adet açık sipariş' : ''}',
                style: SipText.metin(13, w: 600).copyWith(color: t.ink.withValues(alpha: 0.7)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Yine de yeni bir sipariş oluşturulsun mu? Müşteri aynı siparişi ikinci kez veriyor olabilir',
            style: SipText.metin(14.5).copyWith(color: t.muted, height: 1.5),
          ),
        ),
      ],
    );
  }
}
