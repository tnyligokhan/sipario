// Sipario paylaşılan DURUM ekranları — boş, iskelet, hata, çevrimdışı, üst başlık.
// Kaynak: tasarım s-bilesenler.jsx (`BosDurum`, `Iskelet`, `HataEkran`,
// `CevrimdisiBant`, `Ust`) + Sipario.html `.bos-*`, `.isk-*`, `.cbant`, `.ust-*`.

import 'package:flutter/material.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'atoms.dart';

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Gezinme kancası
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Kabuğun menü açıcısı. Prototipte HER sayfa başlığında menü düğmesi var (hızlı geçiş);
/// 32 ayrı ekran kurucusuna geri çağrım taşımak yerine kabuk kurulunca buraya bağlar,
/// sökülünce çözer. [SipUst] kendi `onMenu`su verilmezse bunu kullanır. Kabuk yokken (giriş
/// ekranı, tek başına çizilen test ekranı) null'dır ve menü düğmesi çizilmez.
abstract final class SipGezinme {
  static VoidCallback? menuAc;
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Üst başlık — CSS `.ust`
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Prototip `Page` başlığı — 64 px: solda beyaz yuvarlak geri, ortada 17/700 başlık, sağda
/// eylemler ve en sağda hayalet menü düğmesi (her sayfadan hızlı geçiş için).
///
/// [onGeri] yoksa başlık sola dayanır. [onMenu] verilirse menü düğmesi çizilir.
class SipUst extends StatelessWidget {
  const SipUst({
    super.key,
    required this.baslik,
    this.alt,
    this.onGeri,
    this.onMenu,
    this.sag = const [],
    this.menuGoster = true,
  });

  final String baslik;
  final String? alt;
  final VoidCallback? onGeri;

  /// Verilmezse kabuğun açıcısı ([SipGezinme.menuAc]) kullanılır.
  final VoidCallback? onMenu;

  /// false ise menü düğmesi hiç çizilmez (sihirbaz gibi akış içi sayfalar).
  final bool menuGoster;

  /// Sağdaki eylemler (CSS `.ust-sag`) — genelde [SipMetinButon] / [SipIkonButon].
  final List<Widget> sag;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final menu = menuGoster ? (onMenu ?? SipGezinme.menuAc) : null;
    final ortala = onGeri != null;
    final hiza = ortala ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final yaziHiza = ortala ? TextAlign.center : TextAlign.start;
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.x3, vertical: 10),
      child: Row(
        children: [
          if (onGeri != null)
            SipIkonButon(ikon: 'ChevronLeft', etiket: 'Geri', onTap: onGeri)
          else
            const SizedBox(width: 4),
          const SizedBox(width: SipSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: hiza,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  baslik,
                  style: SipText.ustBaslik.copyWith(color: t.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: yaziHiza,
                ),
                if (alt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      alt!,
                      style: SipText.ustAlt.copyWith(color: t.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: yaziHiza,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: SipSpace.md),
          for (var i = 0; i < sag.length; i++) ...[
            if (i > 0) const SizedBox(width: SipSpace.sm),
            sag[i],
          ],
          if (menu != null) ...[
            if (sag.isNotEmpty) const SizedBox(width: SipSpace.sm),
            SipIkonButon(
              ikon: SipIcons.menu,
              ikonBoyut: 18,
              tur: SipYuvarlakTur.hayalet,
              etiket: 'Menü',
              onTap: menu,
            ),
          ] else if (onGeri != null && sag.isEmpty)
            const SizedBox(width: 44),
        ],
      ),
    );
  }
}

/// Ekran gövdesi — CSS `.ekran-govde` (yatay 18, altta 20 iç boşluk, kaydırılabilir).
class SipGovde extends StatelessWidget {
  const SipGovde({
    super.key,
    required this.children,
    this.controller,
    this.altBosluk = SipSpace.x4,
    this.onYenile,
  });

  final List<Widget> children;
  final ScrollController? controller;
  final double altBosluk;

  /// Aşağı çekerek yenile (kullanıcı isteği 2026-07-29). Verilmezse jest HİÇ kurulmaz —
  /// yenilenecek bir şeyi olmayan bir ekranda dönen gösterge, iş yapıldığı yalanını söyler.
  final Future<void> Function()? onYenile;

  @override
  Widget build(BuildContext context) {
    final liste = ListView(
      controller: controller,
      // İçerik kısa olsa da jest çalışmalı: yenileme en çok BOŞ ekranda (yeni kurulum,
      // senkron gelmemiş cihaz) gerekiyor ve varsayılan fizik orada kaydırmayı kapatıyor.
      physics: onYenile == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(SipSpace.govde, 0, SipSpace.govde, altBosluk),
      children: children,
    );
    if (onYenile == null) return liste;
    return RefreshIndicator(onRefresh: onYenile!, child: liste);
  }
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Boş durum — CSS `.bos`
// ═══════════════════════════════════════════════════════════════════════════════════════════

class SipBosDurum extends StatelessWidget {
  const SipBosDurum({
    super.key,
    required this.baslik,
    this.aciklama,
    this.ikon = SipIcons.box,
    this.aksiyon,
    this.onAksiyon,
    this.hata = false,
    this.ton,
  });

  final String baslik;
  final String? aciklama;

  /// [SipIcons] anahtarı.
  final String ikon;

  /// Düğme etiketi; null ise düğme çizilmez.
  final String? aksiyon;
  final VoidCallback? onAksiyon;

  /// Hata hâli — ikon kutusu soluk kırmızı.
  final bool hata;

  /// İkon kutusunun zemini; verilmezse tereyağı (prototip `Empty` varsayılanı).
  final Color? ton;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    // Prototip `Empty`: py-12 px-8, 64 px tonlu kare (r22), 26 px ikon, aralık 12.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hata ? t.dangerSoft : (ton ?? t.butter),
              borderRadius: SipRadius.br3,
            ),
            child: SipIcon(
              ikon,
              boyut: 26,
              renk: hata ? t.danger : t.butterInk,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            baslik,
            style: SipText.bosBaslik.copyWith(color: t.ink),
            textAlign: TextAlign.center,
          ),
          if (aciklama != null) ...[
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 250),
              child: Text(
                aciklama!,
                style: SipText.bosAciklama.copyWith(color: t.muted),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          if (aksiyon != null) ...[
            const SizedBox(height: 12),
            SipButon(etiket: aksiyon!, onTap: onAksiyon, genisle: false),
          ],
        ],
      ),
    );
  }
}

/// CSS `HataEkran` — boş durumun danger varyantı, sabit metinlerle.
class SipHataEkran extends StatelessWidget {
  const SipHataEkran({super.key, this.onTekrar, this.aciklama});

  final VoidCallback? onTekrar;
  final String? aciklama;

  @override
  Widget build(BuildContext context) {
    return SipBosDurum(
      hata: true,
      ikon: SipIcons.alert,
      baslik: 'Liste yüklenemedi',
      aciklama: aciklama ??
          'Bağlantınızı kontrol edip tekrar deneyin',
      aksiyon: onTekrar == null ? null : 'Tekrar Dene',
      onAksiyon: onTekrar,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// İskelet — CSS `.isk-*` + `.sh` parıltı animasyonu
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Liste yüklenirken gösterilen iskelet satırlar. Tasarımda spinner YOK — liste ekranları
/// doğrudan iskelete düşer (algılanan hız için).
class SipIskelet extends StatelessWidget {
  const SipIskelet({super.key, this.adet = 5});

  final int adet;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      children: [
        for (var i = 0; i < adet; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 2 : 7),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: SipRadius.br20,
                boxShadow: t.koyu ? null : SipGolge.soft,
              ),
              child: const Row(
                children: [
                  SipParilti(genislik: 38, yukseklik: 38, radius: 12),
                  SizedBox(width: SipSpace.xl),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FractionallySizedBox(
                          widthFactor: 0.55,
                          child: SipParilti(yukseklik: 11, radius: 6),
                        ),
                        SizedBox(height: 7),
                        FractionallySizedBox(
                          widthFactor: 0.35,
                          child: SipParilti(yukseklik: 11, radius: 6),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: SipSpace.xl),
                  SipParilti(genislik: 62, yukseklik: 11, radius: 6),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Yükleniyor yer tutucusu — DURAĞAN soluk dikdörtgen.
///
/// Eskiden soldan sağa akan parıltıydı; kullanıcı kararıyla (2026-12-03, "parıltı yok, yalnız
/// işlevsel hareket") hareketsiz. Ad geriye uyum için korunur.
class SipParilti extends StatelessWidget {
  const SipParilti({
    super.key,
    this.genislik,
    required this.yukseklik,
    this.radius = 6,
  });

  final double? genislik;
  final double yukseklik;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: genislik,
        height: yukseklik,
        decoration: BoxDecoration(
          color: context.sip.surface2,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Çevrimdışı bandı — CSS `.cbant`
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Ağ yokken ekranın en üstünde duran kırmızı bant. Offline-first sözü burada görünür kılınır:
/// "kaydedilip bağlanınca gönderilecek" — kullanıcı veri kaybetmediğini bilmeli.
/// Bandın anlattığı gerçek. Üçü AYRI durumdur ve tek metinle anlatılamaz (2026-07-27 saha
/// arızası): oturum ölmüşken "bağlanınca gönderilecek" demek bayiyi boşuna bekletir — hiçbir şey
/// gönderilmeyecektir, yeniden giriş yapması gerekir. Kullanıcıya ne yapacağını söylemeyen bir
/// uyarı, uyarı değildir.
enum SipBantTuru {
  /// SUNUCUYA HİÇ ULAŞILAMADI. Offline-first sözü geçerli: yazmaya devam et, sonra gidecek.
  cevrimdisi,

  /// Sunucuya ULAŞILDI ve oturum reddedildi (401/403) ya da yerelde token yok.
  oturum,

  /// Sunucuya ULAŞILDI ama o veremedi (5xx / 429). Geçici — kendi kendine düzelir.
  sunucu,

  /// Sunucu isteğimizi KALICI olarak geri çevirdi (4xx) ya da beklenmedik yanıt geldi.
  /// Ne ağ ne oturum. Kullanıcı çözemez, verisi güvende.
  hata,

  /// Bir ya da daha çok kayıt KARANTİNADA: sunucu kabul etmedi, kayıt cihazda DURUYOR ve
  /// sunucuya hiç ulaşmadı. Senkronun geri kalanı çalışıyor olabilir — bu bant o yüzden ayrıdır:
  /// "çevrimdışı" da "senkron durdu" da yanlış olurdu.
  karantina,

  /// Sunucu kayıtları BİLEREK ertelemiş: abonelik kilitli (`locked`) ya da sunucu bu istemcinin
  /// tanımadığı bir durum döndürmüş (sürüm çarpıklığı). Kayıtlar `pending` duruyor, deneme
  /// sayaçları artmıyor, engel kalkınca kendiliğinden akacaklar.
  ///
  /// NEDEN AYRI BİR BANT (2026-08-09 borcu): bu sayı hesaplanıyor ve taşınıyordu ama HİÇ
  /// okunmuyordu — tur "başarılı" sayıldığı için çip "güncel" derken kayıtlar cihazda
  /// birikiyordu. `karantina` demek yanlış olurdu (kayıt reddedilmedi, ertelendi), `hata` demek
  /// de yanlış olurdu ("destekle görüşün" — oysa çare abonelik ya da güncelleme).
  bekleyen,
}

/// Bandın uzun metni — kabuk artık tek satırlık uyarı kapsülü çizer, bu metin kapsüle dokununca
/// açılan uyarı penceresinin gövdesidir (ENVANTER A.10). Sözleşme aynıdır: yalnız `cevrimdisi`
/// "bağlantı gelince gönderilecek" sözünü verir.
String sipBantMetni(SipBantTuru tur) => switch (tur) {
        SipBantTuru.cevrimdisi => 'İnternet bağlantısı yok. Kayıtlarınız telefonda duruyor, '
            'bağlantı gelince gönderilecek.',
        SipBantTuru.oturum => 'Oturumunuz kapandı. Çıkış yapıp yeniden giriş yapın.',
        SipBantTuru.sunucu => 'Şu an bağlantı kurulamıyor. Kayıtlarınız telefonda duruyor, '
            'birazdan yeniden denenecek.',
        // "telefonda duruyor" CÜMLEDEN ÇIKARILMADI: bandın işi yalnız arızayı söylemek değil,
        // veri kaybı korkusunu kesmek (BRIEF kırmızı çizgi #3). O ifade çıkarılınca bant
        // kısalıyor ama bayinin ilk sorusu ("kayıtlarım gitti mi?") cevapsız kalıyor.
        SipBantTuru.hata => 'Kayıtlarınız gönderilemiyor. Telefonda duruyor, kaybolmaz. '
            'Destek ekibiyle görüşün.',
        SipBantTuru.karantina => 'Bazı kayıtlar gönderilemedi. Telefonda duruyor, kaybolmaz. '
            'Destek ekibiyle görüşün.',
        // "bağlanınca gönderilecek" DEMEZ: ağ zaten var, engel abonelik ya da sürüm. Verilemeyecek
        // bir söz vermemek bu bandın kuruluş ilkesidir (2026-07-27 dersi, dosya başlığı).
        SipBantTuru.bekleyen => 'Bazı kayıtlar sırada bekliyor. Telefonda duruyor; aboneliğiniz '
            'yenilenince ya da uygulama güncellenince gönderilecek.',
      };

class SipCevrimdisiBant extends StatelessWidget {
  const SipCevrimdisiBant({super.key, this.tur = SipBantTuru.cevrimdisi});

  final SipBantTuru tur;

  // ⚠️ ADRES SATIRI KALDIRILDI (kullanıcı kararı 2026-09-29: "uygulamalarda sunucu bilgisi
  // hiçbir koşulda geçmemeli"). Bant eskiden altına "sunucu: <adres>" yazıyordu; tünel
  // adreslerinin değiştiği geliştirme günlerinin teşhis aracıydı. Sahada bayiye hiçbir şey
  // anlatmıyor, altyapıyı ise herkese gösteriyordu.

  /// Metin SÖZLEŞMEDİR (ui_temel_test.dart): `cevrimdisi` metni offline-first sözünü verir,
  /// DİĞERLERİ VERMEZ — verilemeyecek bir söz vermek bayiyi boşuna bekletir.
  ///
  /// "Sunucu" sözcüğü GEÇMEZ: bayi için sunucu diye bir şey yoktur. `cevrimdisi` ile `sunucu`
  /// yine AYRI anlatılır — internet varken "internet yok" demek bayiye modemini kurcalatır.
  String get metin => sipBantMetni(tur);

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      width: double.infinity,
      color: t.danger,
      padding: const EdgeInsets.symmetric(horizontal: SipSpace.x2, vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SipIcon(
            SipIcons.sync,
            boyut: 15,
            kalinlik: 2.2,
            renk: t.durumInk,
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              metin,
              style: SipText.metin(11.5, w: 600).copyWith(color: t.durumInk),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
