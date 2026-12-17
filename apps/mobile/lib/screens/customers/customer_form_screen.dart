// Yeni müşteri / bilgileri düzenle — prototip `CustomerFormSheet` + `CustomerEditSheet` (dilim 5).
// Alttan açılan pencere: "Kişi" (ad, en çok 3 telefon), "Teslimat adresi" (adres, ilçe +
// kayıtlı ilçeler), "Kurye notu". Durum ve doğrulama `MusteriFormTaslagi`nda; kaydet düğmesi
// pencerenin alt bölümünde ve metni formun durumunu söyler.
//
// SESLİ GİRİŞ: ad, adres, ilçe ve not satırlarında mikrofon var (SipFormSatiri). TELEFONDA
// MİKROFON YOK — sesle rakam dikte etmek yanlış numara üretir ve arayan tanımayı kör eder
// (ENVANTER karar 52).

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../sync/geocode_api.dart' show GeocodeException;
import 'customer_location_picker.dart' show konumSecSheet;
import 'musteri_form_taslagi.dart';

export 'musteri_form_taslagi.dart' show MusteriFormSonucu;

/// Yeni müşteri penceresi. [onTel] gelen çağrıdan geliyorsa telefon alanı onunla açılır.
/// Kaydedilince yeni müşterinin, "Kartı aç" seçilince numaranın kayıtlı olduğu müşterinin
/// kimliğini döner; vazgeçilirse null. Kartı açmak çağıranın işidir (prototip `push`).
Future<MusteriFormSonucu?> musteriEkleSheet(BuildContext context,
    {required AppDatabase db, String? onTel, String? onAd}) {
  final taslak = MusteriFormTaslagi(db: db, onTel: onTel, onAd: onAd)..yukle();
  // Taslak BURADA ATILMAZ: pencere kapanırken gövde hâlâ çizilir (gerekçe `teslimSheetAc`).
  return sipSheet<MusteriFormSonucu>(
    context,
    baslik: 'Yeni müşteri',
    alt: 'Ad ve telefon yeterli, gerisi sonra da eklenir',
    govde: (ctx) => _MusteriFormGovdesi(
      taslak: taslak,
      onKartiAc: (c) => Navigator.of(ctx).pop((id: c.id, yeni: false)),
    ),
    klavyedeGizle: true,
    altBolum: (ctx) => _KaydetDugmesi(
      taslak: taslak,
      onKaydet: () async {
        final id = await taslak.kaydet();
        if (id != null && ctx.mounted) Navigator.of(ctx).pop((id: id, yeni: true));
      },
    ),
  );
}

/// Bilgileri düzenle penceresi; `true` dönerse kaydedildi.
Future<bool?> musteriDuzenleSheet(
  BuildContext context, {
  required AppDatabase db,
  required Customer musteri,
  required List<CustomerPhone> telefonlar,
  CustomerAddressesData? adres,
}) {
  final taslak =
      MusteriFormTaslagi(db: db, musteri: musteri, telefonlar: telefonlar, adres: adres)..yukle();
  return sipSheet<bool>(
    context,
    baslik: 'Bilgileri düzenle',
    alt: musteri.name,
    govde: (ctx) => _MusteriFormGovdesi(taslak: taslak),
    klavyedeGizle: true,
    altBolum: (ctx) => _KaydetDugmesi(
      taslak: taslak,
      onKaydet: () async {
        final id = await taslak.kaydet();
        if (id != null && ctx.mounted) Navigator.of(ctx).pop(true);
      },
    ),
  );
}

class _KaydetDugmesi extends StatelessWidget {
  const _KaydetDugmesi({required this.taslak, required this.onKaydet});

  final MusteriFormTaslagi taslak;
  final VoidCallback onKaydet;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: taslak,
        builder: (context, _) => SipButon(
          etiket: taslak.dugmeMetni,
          ikon: !taslak.duzenleme && taslak.kaydedilebilir ? 'Check' : null,
          yukseklik: SipButonBoy.buyuk,
          yukleniyor: taslak.calisiyor,
          onTap: taslak.kaydedilebilir ? onKaydet : null,
        ),
      );
}

class _MusteriFormGovdesi extends StatelessWidget {
  const _MusteriFormGovdesi({required this.taslak, this.onKartiAc});

  final MusteriFormTaslagi taslak;

  /// Yalnız yeni müşteride: mükerrer numaranın sahibinin kartını açar.
  final ValueChanged<Customer>? onKartiAc;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: taslak,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _kisi(context),
            if (taslak.mukerrer != null && onKartiAc != null) ...[
              const SizedBox(height: 8),
              _MukerrerKarti(musteri: taslak.mukerrer!, onAc: () => onKartiAc!(taslak.mukerrer!)),
            ],
            const SizedBox(height: 20),
            SipFormGrubu(
              baslik: 'Teslimat adresi',
              children: [
                SipFormSatiri(
                  etiket: 'Adres',
                  ikon: 'MapPin',
                  controller: taslak.adresMetni,
                  ipucu: 'Mahalle, sokak, kapı no',
                  onChanged: (_) => taslak.degisiklik(),
                  // Adresten konum al (2026-12-17): adaylardan biri seçilir, kayıtla yazılır.
                  sondaki: SipIkonButon(
                    ikon: taslak.konumSecili ? 'MapPinCheck' : 'MapPinPlus',
                    cap: 36,
                    ikonBoyut: 16,
                    tur: SipYuvarlakTur.hayalet,
                    etiket: 'Adresten konum al',
                    onTap: () => _konumAl(context),
                  ),
                ),
                SipFormSatiri(
                  etiket: 'İlçe',
                  ikon: 'Map',
                  controller: taslak.ilce,
                  ipucu: 'Muratpaşa',
                  buyukHarfKipi: TextCapitalization.words,
                  onChanged: (_) => taslak.degisiklik(),
                ),
              ],
            ),
            if (taslak.konumSecili)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                  taslak.konumNotu,
                  style: SipText.metin(12, w: 500).copyWith(color: context.sip.muted),
                ),
              ),
            if (taslak.ilceler.isNotEmpty) ...[
              const SizedBox(height: 10),
              SipSecenekler(
                etiket: 'Kayıtlı ilçeler',
                secenekler: taslak.ilceler,
                secili: taslak.ilce.text,
                onSec: taslak.ilceSec,
              ),
            ],
            const SizedBox(height: 20),
            SipFormGrubu(
              baslik: 'Kurye notu',
              not: taslak.duzenleme
                  ? 'Kurye bu notu siparişin üstünde görür'
                  : 'Konumu adres satırındaki işaretten ya da sonra müşteri kartından ekleyebilirsiniz',
              children: [
                SipFormSatiri(
                  etiket: 'Not',
                  ikon: 'StickyNote',
                  controller: taslak.not,
                  ipucu: 'Örn. zil bozuk, kapıyı çalın',
                  onChanged: (_) => taslak.degisiklik(),
                ),
              ],
            ),
          ],
        ),
      );

  Future<void> _konumAl(BuildContext context) async {
    try {
      final adaylar = await taslak.konumAdaylari();
      if (!context.mounted) return;
      final aday = await konumSecSheet(context, adaylar);
      if (aday != null) taslak.konumSec(aday);
    } on GeocodeException catch (e) {
      if (context.mounted) SipToast.goster(context, e.message);
    }
  }

  Widget _kisi(BuildContext context) {
    final t = context.sip;
    final teller = taslak.teller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SipFormGrubu(
          baslik: 'Kişi',
          children: [
            SipFormSatiri(
              etiket: 'Ad soyad ya da işletme',
              ikon: 'UserRound',
              controller: taslak.ad,
              ipucu: 'Örn. Gül Tekin',
              otomatikOdak: !taslak.duzenleme && taslak.ad.text.isEmpty,
              buyukHarfKipi: TextCapitalization.words,
              onChanged: (_) => taslak.degisiklik(),
            ),
            for (var i = 0; i < teller.length; i++)
              SipFormSatiri(
                key: ObjectKey(teller[i]),
                etiket: i == 0 ? 'Telefon' : 'Telefon ${i + 1}',
                ikon: 'Phone',
                controller: teller[i],
                ipucu: '05xx xxx xx xx',
                klavye: TextInputType.phone,
                hata: taslak.telefonHatasi(i),
                onChanged: (_) => taslak.telefonDegisti(),
                sondaki: i == 0
                    ? null
                    : SipIkonButon(
                        ikon: SipIcons.x,
                        cap: 36,
                        ikonBoyut: 15,
                        tur: SipYuvarlakTur.hayalet,
                        etiket: 'Telefonu sil',
                        onTap: () => taslak.telefonCikar(i),
                      ),
              ),
          ],
        ),
        if (teller.length < MusteriFormTaslagi.enFazlaTelefon)
          Align(
            alignment: Alignment.centerLeft,
            child: SipDokun(
              onTap: taslak.telefonEkle,
              padding: const EdgeInsets.fromLTRB(4, 10, 12, 2),
              radius: SipRadius.br1,
              child: Text(
                'Telefon ekle (${teller.length}/${MusteriFormTaslagi.enFazlaTelefon})',
                style: SipText.metin(13, w: 700).copyWith(color: t.ink2),
              ),
            ),
          ),
      ],
    );
  }
}

/// Prototip: "<b>Ad</b> bu numarayla kayıtlı · Kartı aç" (butter zemin).
class _MukerrerKarti extends StatelessWidget {
  const _MukerrerKarti({required this.musteri, required this.onAc});

  final Customer musteri;
  final VoidCallback onAc;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onAc,
      zemin: t.butter.withValues(alpha: 0.5),
      radius: SipRadius.br20,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: musteri.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                const TextSpan(text: ' bu numarayla kayıtlı'),
              ]),
              style: SipText.metin(13.5, h: 1.35).copyWith(color: t.ink),
            ),
          ),
          const SizedBox(width: 8),
          Text('Kartı aç', style: SipText.metin(13, w: 700).copyWith(color: t.ink)),
          SipIcon('ChevronRight', boyut: 15, renk: t.ink),
        ],
      ),
    );
  }
}

/// TR telefonunu E.164'e çevirir; geçersizse null. Kabul edilen yazımlar:
/// 05321112233 / 5321112233 / +905321112233 / 90 532 111 22 33 (boşluk-tire önemsiz).
String? normalizePhoneTR(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  String ten;
  if (digits.length == 10) {
    ten = digits; // 5321112233
  } else if (digits.length == 11 && digits.startsWith('0')) {
    ten = digits.substring(1); // 05321112233
  } else if (digits.length == 12 && digits.startsWith('90')) {
    ten = digits.substring(2); // 905321112233
  } else {
    return null;
  }
  // Mobil ve sabit hatlar: TR'de ulusal numara 10 hane ve 0 ile başlamaz.
  if (ten.startsWith('0')) return null;
  return '+90$ten';
}
