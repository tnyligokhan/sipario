// ARŞİV DETAYI — kapatılmış bir hesabı kuruşu kuruşuna geri okuyan alt sayfa.
//
// NEDEN AYRI DOSYA: `gun_kapatma_sheet.dart` 569 satıra çıkmıştı (depo sınırı 500). Ayrım
// KONUYA göre: ana dosya bir hesabı KAPATIR (form, sayım, fark), burası KAPANMIŞ bir hesabı
// GÖSTERİR ve — yetki verilmişse — geri almayı başlatır.
//
// NEDEN `part` (ayrı kütüphane değil): `gun_kapatma_sheet.dart`ı import eden altı dosya var ve
// hepsi `arsivDetaySheet`i oradan alıyor. Ayrı bir kütüphane, altı import satırını yalnız
// dosya taşındığı için oynatmak demekti; `part` çağrı yerlerini HİÇ değiştirmez ve dosyanın
// private yardımcılarına (`gunSaatBicimi` gibi) erişimi de korur.

part of 'gun_kapatma_sheet.dart';

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Arşiv detayı
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Kapanışın ayrıntısı (prototip `ClosingSheet`). [kapsamAdi] gün hesabında "Gün hesabı",
/// kurye kapanışında kuryenin adıdır (kayıtta yalnız `user_id` durur, ad `users` aynasından çözülür).
/// [bugun] "Bugün/Dün" etiketinin referans günüdür — DÜZELTİLMİŞ saatten gelmeli.
///
/// "Kapanışı geri al" yalnız GEÇERLİ bir kapanışta ve [onGeriAl] verildiğinde çizilir — yetki
/// kapısı ÇAĞIRANDADIR (`yetkiler().gunuKapatma` + oturum), pencere karar vermez.
Future<void> arsivDetaySheet(
  BuildContext context,
  DayClosing k, {
  required String kapsamAdi,
  required DateTime bugun,
  bool geriAlinmis = false,
  Future<void> Function()? onGeriAl,
}) {
  final geriAl = onGeriAl != null && !geriAlinmis;
  return sipSheet<void>(
    context,
    baslik: k.userId == null ? 'Gün hesabı' : '$kapsamAdi hesabı',
    alt: "${gunSaatBicimi(k.occurredAt, bugun: bugun)}'de kapandı",
    altBolum: !geriAl
        ? null
        : (ctx) => SipButon(
              etiket: 'Kapanışı geri al',
              ikon: 'Undo2',
              tur: SipButonTuru.mercan,
              yukseklik: SipButonBoy.buyuk,
              onTap: () async {
                // Pencere ÖNCE kapanır: geri alma akışı kendi onayını ve parola penceresini
                // açıyor; üst üste üç katman kullanıcıyı nerede olduğunu bilmez hâle getirirdi.
                Navigator.of(ctx).maybePop();
                await onGeriAl();
              },
            ),
    govde: (ctx) => _ArsivDetay(kapanis: k, geriAlinmis: geriAlinmis),
  );
}

class _ArsivDetay extends StatelessWidget {
  const _ArsivDetay({required this.kapanis, this.geriAlinmis = false});

  final DayClosing kapanis;

  /// Bu kapanış SONRADAN geri alındı mı (2026-08-18). Kayıt yerinde durur, geçerliliği düşer.
  final bool geriAlinmis;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final k = kapanis;
    final fark = k.diffKurus;
    final not = (k.note ?? '').trim();
    final satirlar = [
      ('Teslim', '${k.deliveryCount} teslimat', null),
      ('Beklenen nakit', sipPara(k.expectedCashKurus), null),
      ('Sayılan nakit', k.countedCashKurus == null ? 'Sayılmadı' : sipPara(k.countedCashKurus!), null),
      (
        'Fark',
        fark == 0 ? 'Yok' : '${fark > 0 ? '+' : '−'}${sipPara(fark.abs())}',
        fark < 0 ? t.danger : null,
      ),
      if (not.isNotEmpty) ('Not', not, null),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.br3),
          child: Column(
            children: [
              for (final (i, (etiket, deger, renk)) in satirlar.indexed)
                Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  decoration: i == satirlar.length - 1
                      ? null
                      : BoxDecoration(
                          border: Border(
                              bottom: BorderSide(color: t.ink.withValues(alpha: .06)))),
                  child: Row(
                    children: [
                      Text(etiket,
                          style: SipText.metin(13.5, w: 600).copyWith(color: t.muted)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          deger,
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: SipText.tutar(13.5, w: 800).copyWith(color: renk),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        // GERİ ALINMIŞ KAPANIŞ: kayıt DURUR, geçersizliği yazıyla söylenir (2026-08-18).
        if (geriAlinmis)
          const SipNotKutusu(
            metin: 'Bu kapanış geri alındı, rakamlar kapanış anındaki hâli gösterir',
            ikon: SipIcons.info,
            tur: SipNotTuru.uyari,
          ),
      ],
    );
  }
}
