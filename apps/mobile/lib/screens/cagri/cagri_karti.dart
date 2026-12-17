// Çağrı kartının FLUTTER karşılığı — prototip `CallScreen` (docs/tasarim/sipario-v2.html).
//
// Prototip (kullanıcı kararı 2026-12-17): tam ekran DEĞİL, ekranın ORTASINDA tek beyaz kart;
// arkada hafif karartma, dışına dokununca kapanır. İçerik sade: başlık (nokta, yön, numara,
// kapat), ad ve tek satır adres, borç/not etiketleri, açık sipariş YA DA her zamanki sipariş,
// düğmeler. Hesap hareketleri, adres ve bakiye kutuları kalktı. Simülatördeki üç senaryo bu
// kartın üç hâlidir: "Kayıtlı müşteri arıyor", "Siparişini soruyor", "Yeni numara arıyor".
//
// Telefon çalarken çizilen kart BU DEĞİL — o saf Kotlin'dir (android/.../CallerCard.kt) ve aynı
// düzeni aynı sırayla çizer; birini değiştirirsen ötekini de güncelle.
//
// Parçalar: `cagri_karti_baslik.dart` (üst satır, ad/numara, etiketler), `cagri_karti_ayrinti.dart`
// (açık sipariş, her zamanki), `cagri_karti_govde.dart` (düğmeler).

import 'package:flutter/material.dart';

import '../../theme/tokens.dart';
import 'cagri_ayrinti.dart';
import 'cagri_karti_ayrinti.dart';
import 'cagri_karti_baslik.dart';
import 'cagri_karti_govde.dart';
import 'cagri_model.dart';

/// Kartın kapanma sebebi. Gezinme kararını çağıran verir — bu kart `lib/screens/orders`
/// ya da `lib/screens/customers` altındaki ekranları TANIMAZ.
///
/// [defter] "Müşteri kartı" düğmesidir (müşterinin sayfası; ad geçmişten kaldı). [yeniSiparis]
/// kayıtsız numarada "Sipariş aç ve kaydet"tir: form numarayı yeni müşteri olarak taşır.
/// [siparisGor] açık siparişin penceresini açar.
enum CagriEylemi { kapat, siparis, defter, kaydet, tekrar, kuryeAra, muaf, yeniSiparis, siparisGor }

/// Prototip `bg-ink/30` karartma.
const Color kCagriKarartma = Color(0x4D181715);

/// Çağrı kartını ekranın ortasında açar (prototip `flex items-center` + `a-rise`).
///
/// Muaf numaralarda kart HİÇ AÇILMAZ ve `null` döner — muaf listesi son 10 hane üzerinden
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
    barrierLabel: 'Çağrı kartı',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (ctx, _, _) {
      void kapat(CagriEylemi e) => Navigator.of(ctx).pop(e);
      return CagriKartiKatmani(
        onKapat: () => kapat(CagriEylemi.kapat),
        child: CagriKarti(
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
          onSiparisGor: () => kapat(CagriEylemi.siparisGor),
          onMuaf: muafEklenebilir ? () => kapat(CagriEylemi.muaf) : null,
        ),
      );
    },
    transitionBuilder: (ctx, anim, _, child) {
      final e = CurvedAnimation(parent: anim, curve: SipHareket.egri);
      return FadeTransition(
        opacity: e,
        child: SlideTransition(
          // Prototip `a-rise`: 14 px aşağıdan yerine oturur.
          position: Tween(begin: const Offset(0, .02), end: Offset.zero).animate(e),
          child: child,
        ),
      );
    },
  );
}

/// Karartma + ortadaki kart. Karartmaya dokunmak kartı kapatır (prototip `onClick=dismissCall`).
/// Kart ekrana sığmazsa (büyük yazı tipi, kısa ekran) kendi içinde kayar, ortada kalır.
class CagriKartiKatmani extends StatelessWidget {
  const CagriKartiKatmani({super.key, required this.child, this.onKapat});

  final Widget child;
  final VoidCallback? onKapat;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            label: 'Kartı kapat',
            button: true,
            child: GestureDetector(
              onTap: onKapat,
              child: const ColoredBox(color: kCagriKarartma),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

/// Kartın kendisi: beyaz yüzey, 30 köşe, `lift` gölge, `p-5 pt-3.5`, bölümler arası 16.
/// Testlerde ve gömülü kullanımda doğrudan kurulabilir; yüksekliği içeriği kadardır.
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
    this.onSiparisGor,
    this.onMuaf,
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
  final VoidCallback? onSiparisGor;

  /// Yalnız patrona ve kayıtsız numarada verilir: "Kişisel numara, bir daha gösterme".
  final VoidCallback? onMuaf;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final acik = ayrinti.acikSiparis;
    final tekrarTutari = ayrinti.herZamanki.isEmpty || ayrinti.tekrarSiparisId == null
        ? null
        : ayrinti.herZamankiToplamKurus;
    final bolumler = <Widget>[
      if (kisi.kayitli) ...[
        CagriKimBlok(kisi: kisi, ayrinti: ayrinti),
        if (acik != null)
          CagriAcikSiparisKutusu(siparis: acik, onKuryeAra: onKuryeAra)
        else if (ayrinti.herZamanki.isNotEmpty)
          CagriHerZamankiKutusu(ayrinti: ayrinti),
        if (ayrinti.favoriler.isNotEmpty) CagriFavoriKutusu(favoriler: ayrinti.favoriler),
      ] else
        CagriKayitsizBlok(numara: kisi.numara, ayrinti: ayrinti),
      CagriEylemler(
        kisi: kisi,
        acikSiparisVar: acik != null,
        tekrarToplamKurus: tekrarTutari,
        onTekrar: onTekrar,
        onSiparis: onSiparis,
        onDefter: onDefter,
        onSiparisGor: onSiparisGor,
        onYeniSiparis: onYeniSiparis,
        onKaydet: onKaydet,
        onMuaf: onMuaf,
      ),
    ];
    return Material(
      type: MaterialType.transparency,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(SipRadius.r4),
          boxShadow: t.koyu ? null : SipGolge.lift,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CagriUstSerit(
              yon: yon,
              numara: kisi.kayitli ? kisi.numara : null,
              onKapat: onKapat,
            ),
            // Başlıktan sonra 12 (prototip `gap-4` + `-mt-1`), bölümler arası 16.
            for (var i = 0; i < bolumler.length; i++) ...[
              SizedBox(height: i == 0 ? 12 : 16),
              bolumler[i],
            ],
          ],
        ),
      ),
    );
  }
}
