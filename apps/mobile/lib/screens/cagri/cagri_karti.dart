// Çağrı ekranının FLUTTER karşılığı — prototip `CallScreen` (docs/tasarim/sipario-v2.html).
//
// Prototip: tam ekran mürekkep zemin, üstte "Gelen arama" ve kapat, ortada kaydırılan bilgi
// kutuları, altta sabit düğme şeridi. Simülatördeki üç senaryo bu ekranın üç hâlidir:
// "Kayıtlı müşteri arıyor" (borç, her zamanki sipariş), "Siparişini soruyor" (açık sipariş ve
// kuryesi en üstte), "Yeni numara arıyor" (kayıtsız numara).
//
// Telefon çalarken çizilen kart BU DEĞİL — o saf Kotlin'dir (android/.../CallerCard.kt) ve aynı
// düzeni aynı sırayla çizer; birini değiştirirsen ötekini de güncelle.
//
// Parçalar: `cagri_karti_baslik.dart` (üst şerit, ad/numara, haplar), `cagri_karti_govde.dart`
// (adres, bakiye ikilisi, alt düğmeler), `cagri_karti_ayrinti.dart` (açık sipariş, her zamanki,
// hesap hareketleri).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import '../../theme/tokens.dart';
import 'cagri_ayrinti.dart';
import 'cagri_karti_ayrinti.dart';
import 'cagri_karti_baslik.dart';
import 'cagri_karti_govde.dart';
import 'cagri_model.dart';

/// Ekranın kapanma sebebi. Gezinme kararını çağıran verir — bu ekran `lib/screens/orders`
/// ya da `lib/screens/customers` altındaki ekranları TANIMAZ.
///
/// [defter] "Müşteri kartı" düğmesidir (müşterinin sayfası; ad geçmişten kaldı). [yeniSiparis]
/// kayıtsız numarada "Sipariş aç ve kaydet"tir: form numarayı yeni müşteri olarak taşır.
enum CagriEylemi { kapat, siparis, defter, kaydet, tekrar, kuryeAra, muaf, yeniSiparis }

/// Çağrı ekranını tam ekran açar (prototip `absolute inset-0 z-[60] a-fade`).
///
/// Muaf numaralarda ekran HİÇ AÇILMAZ ve `null` döner — muaf listesi son 10 hane üzerinden
/// karşılaştırılır. (Gerçek cihazda aynı kapı native tarafta, `CallerCard.muafMi`.)
Future<CagriEylemi?> cagriKartiGoster(
  BuildContext context, {
  required CagriKisi kisi,
  Iterable<String> muafNumaralar = const [],
  AramaTipi yon = AramaTipi.gelen,
  CagriAyrinti ayrinti = CagriAyrinti.bos,
  bool muafEklenebilir = false,
}) {
  if (numaraMuafMi(kisi.numara, muafNumaralar)) {
    return Future<CagriEylemi?>.value();
  }
  return showGeneralDialog<CagriEylemi>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Çağrı ekranı',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (ctx, _, _) {
      void kapat(CagriEylemi e) => Navigator.of(ctx).pop(e);
      return CagriKarti(
        kisi: kisi,
        yon: yon,
        ayrinti: ayrinti,
        onKapat: () => kapat(CagriEylemi.kapat),
        onSiparis: () => kapat(CagriEylemi.siparis),
        onDefter: () => kapat(CagriEylemi.defter),
        onKaydet: () => kapat(CagriEylemi.kaydet),
        onYeniSiparis: () => kapat(CagriEylemi.yeniSiparis),
        onTekrar: () => kapat(CagriEylemi.tekrar),
        onKuryeAra: () => kapat(CagriEylemi.kuryeAra),
        onMuaf: muafEklenebilir ? () => kapat(CagriEylemi.muaf) : null,
      );
    },
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(opacity: anim, child: child),
  );
}

/// Çağrı ekranının kendisi. Testlerde ve gömülü kullanımda doğrudan kurulabilir; verilen
/// alanı doldurur (tam ekranda tüm ekranı).
class CagriKarti extends StatelessWidget {
  const CagriKarti({
    super.key,
    required this.kisi,
    this.yon = AramaTipi.gelen,
    this.ayrinti = CagriAyrinti.bos,
    this.onKapat,
    this.onSiparis,
    this.onDefter,
    this.onKaydet,
    this.onYeniSiparis,
    this.onTekrar,
    this.onKuryeAra,
    this.onMuaf,
    this.simdi,
  });

  final CagriKisi kisi;
  final AramaTipi yon;

  /// Zengin bölümlerin verisi (dilim 10). Boşsa ilgili kutular çizilmez.
  final CagriAyrinti ayrinti;

  final VoidCallback? onKapat;
  final VoidCallback? onSiparis;
  final VoidCallback? onDefter;
  final VoidCallback? onKaydet;
  final VoidCallback? onYeniSiparis;
  final VoidCallback? onTekrar;
  final VoidCallback? onKuryeAra;

  /// Yalnız patrona ve kayıtsız numarada verilir: "Kişisel numara, bir daha gösterme".
  final VoidCallback? onMuaf;

  /// Yalnız test içindir ("Son sipariş" kutusundaki "Bugün" kararı sabitlensin).
  final DateTime? simdi;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final tekrarTutari = ayrinti.herZamanki.isEmpty || ayrinti.tekrarSiparisId == null
        ? null
        : ayrinti.herZamankiToplamKurus;
    // Koyu zeminde durum çubuğu simgeleri açık olur (telefonda saat ve pil görünmüyordu).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
      color: t.hero,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CagriUstSerit(yon: yon, onKapat: onKapat),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: kisi.kayitli
                    ? _kayitliGovde()
                    : CagriKayitsizBlok(numara: kisi.numara, ayrinti: ayrinti),
              ),
            ),
            CagriEylemler(
              kisi: kisi,
              tekrarToplamKurus: tekrarTutari,
              onTekrar: onTekrar,
              onSiparis: onSiparis,
              onDefter: onDefter,
              onYeniSiparis: onYeniSiparis,
              onKaydet: onKaydet,
              onMuaf: onMuaf,
            ),
          ],
        ),
      ),
      ),
    );
  }

  /// Prototipin sırası: başlık, açık sipariş, adres, bakiye ikilisi, her zamanki, hareketler.
  Widget _kayitliGovde() {
    final bolumler = <Widget>[
      CagriKimBlok(kisi: kisi, ayrinti: ayrinti),
      if (ayrinti.acikSiparis case final acik?)
        CagriAcikSiparisKutusu(siparis: acik, onKuryeAra: onKuryeAra),
      CagriAdresKutusu(kisi: kisi),
      CagriBakiyeIkilisi(kisi: kisi, ayrinti: ayrinti, simdi: simdi),
      if (ayrinti.herZamanki.isNotEmpty) CagriHerZamankiKutusu(ayrinti: ayrinti),
      if (ayrinti.hareketler.isNotEmpty) CagriHareketlerKutusu(ayrinti: ayrinti),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < bolumler.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          bolumler[i],
        ],
      ],
    );
  }
}
