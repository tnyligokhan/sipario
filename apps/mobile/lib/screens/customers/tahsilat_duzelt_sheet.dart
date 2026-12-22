// TAHSİLAT DÜZELT / İPTAL ET — tamamlanmış bir tahsilatın yanlış tutarını onarma (saha isteği
// 2026-12-23: 500 yerine 5.000 yazılmış tahsilat düzeltilemiyordu). Yalnız patron açar.
//
// Defter append-only kalır (kırmızı çizgi #2): iptal, tahsilatın tam tersi bir ters kayıttır;
// düzeltme, iptal + doğru tutarla yeni tahsilattır (`LedgerRepository.tahsilatDuzelt`). Eski
// kayıt hesap hareketlerinde görünür kalır ve "İptal edildi" olarak işaretlenir. Ters kayıt
// tahsilatın ödeme türünü taşıdığı için kasa da kendiliğinden düzelir.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_database.dart';
import '../../data/money.dart';
import '../../data/tr_gun.dart';
import '../../repo/ledger_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../isletme/gun_kapatma_sheet.dart' show gunSaatBicimi;
import 'customer_widgets.dart';

/// Pencerenin sonucu: kayıt yazıldıysa kullanıcıya gösterilecek kısa mesaj, vazgeçildiyse null.
Future<String?> tahsilatDuzeltSheet(
  BuildContext context, {
  required AppDatabase db,
  required LedgerEntry tahsilat,
}) {
  final form = TahsilatDuzeltFormu(db: db, tahsilat: tahsilat);
  final tip = tahsilat.paymentType;
  return sipSheet<String>(
    context,
    baslik: 'Tahsilatı düzelt',
    alt: [
      if (tip != null) odemeEtiketi(tip),
      gunSaatBicimi(tahsilat.occurredAt, bugun: trGunu(DateTime.now())),
    ].join(' · '),
    govde: (ctx) => _Govde(form: form),
    altBolum: (ctx) => ListenableBuilder(
      listenable: form,
      builder: (ctx, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SipButon(
            etiket: form.duzeltilebilir
                ? '${sipPara(form.girilen!)} olarak düzelt'
                : 'Doğru tutarı girin',
            yukseklik: SipButonBoy.buyuk,
            yukleniyor: form.calisiyor,
            onTap: form.duzeltilebilir
                ? () async {
                    final mesaj = await form.duzelt();
                    if (ctx.mounted && mesaj != null) Navigator.of(ctx).pop(mesaj);
                  }
                : null,
          ),
          const SizedBox(height: 10),
          SipButon(
            etiket: 'Tahsilatı iptal et',
            tur: SipButonTuru.ikincil,
            onTap: form.calisiyor
                ? null
                : () async {
                    final onay = await sipOnay(
                      ctx,
                      baslik: 'Tahsilat iptal edilsin mi?',
                      mesaj:
                          '${sipPara(form.eskiKurus)} müşterinin borcuna geri eklenir ve '
                          'kasadan düşülür. Kayıt hesap hareketlerinde görünür kalır',
                      onayEtiketi: 'İptal et',
                      tehlike: true,
                    );
                    if (!onay) return;
                    final mesaj = await form.iptalEt();
                    if (ctx.mounted && mesaj != null) Navigator.of(ctx).pop(mesaj);
                  },
          ),
        ],
      ),
    ),
  );
  // Form BURADA ATILMAZ: kapanma animasyonu sürerken gövde formu dinlemeye devam eder.
}

/// Pencerenin durumu — gövde ile alt bölüm aynı nesneyi dinler.
class TahsilatDuzeltFormu extends ChangeNotifier {
  TahsilatDuzeltFormu({required this.db, required this.tahsilat}) {
    tutar.text = tutarGirdisi(eskiKurus);
  }

  final AppDatabase db;
  final LedgerEntry tahsilat;
  final TextEditingController tutar = TextEditingController();
  bool calisiyor = false;

  /// Kayıttaki tutar (pozitif kuruş).
  int get eskiKurus => -tahsilat.amountKurus;

  int? get girilen => parseKurus(tutar.text);

  /// Düzeltme yalnız pozitif ve FARKLI bir tutarla yapılır; sıfır isteyen iptal eder.
  bool get duzeltilebilir {
    final n = girilen;
    return n != null && n > 0 && n != eskiKurus;
  }

  void degisti() => notifyListeners();

  Future<String?> duzelt() => _calis(() async {
    await LedgerRepository(db).tahsilatDuzelt(tahsilat.id, girilen!);
    return 'Tahsilat düzeltildi';
  });

  Future<String?> iptalEt() => _calis(() async {
    await LedgerRepository(db).tahsilatIptal(tahsilat.id);
    return 'Tahsilat iptal edildi';
  });

  Future<String?> _calis(Future<String> Function() islem) async {
    if (calisiyor) return null;
    calisiyor = true;
    notifyListeners();
    try {
      return await islem();
    } on StateError {
      // Başka bir cihaz aynı kaydı az önce iptal ettiyse ikinci ters kayıt yazılmaz.
      calisiyor = false;
      notifyListeners();
      return 'Bu tahsilat zaten iptal edilmiş';
    }
  }

  @override
  void dispose() {
    tutar.dispose();
    super.dispose();
  }
}

class _Govde extends StatelessWidget {
  const _Govde({required this.form});

  final TahsilatDuzeltFormu form;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ListenableBuilder(
      listenable: form,
      builder: (context, _) {
        final n = form.girilen;
        final fark = n == null ? 0 : n - form.eskiKurus;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SipTutarAlani(
              controller: form.tutar,
              etiket: 'Doğru tutar',
              klavye: const TextInputType.numberWithOptions(decimal: true),
              girdiFiltreleri: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
              onChanged: (_) => form.degisti(),
            ),
            const SizedBox(height: 18),
            Text(
              fark == 0
                  ? 'Kayıttaki tutar ${sipPara(form.eskiKurus)}'
                  : 'Kayıttaki ${sipPara(form.eskiKurus)}, müşterinin borcu '
                        '${sipPara(fark.abs())} ${fark < 0 ? 'artar' : 'azalır'}',
              textAlign: TextAlign.center,
              style: SipText.tutar(13, w: 600).copyWith(color: t.muted),
            ),
          ],
        );
      },
    );
  }
}
