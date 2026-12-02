// Sipario tasarım sistemi — TOKEN'lar (tek kaynak).
// YENİ ARAYÜZ (docs/tasarim/sipario-v2.html, 2026-12-03): kâğıt beyazı zemin, siyah mürekkep,
// tereyağı sarısı vurgu. Diğer renkler yalnız durum içindir: kırmızı uyarı, yeşil olumlu.
// Kartlar yumuşak gölgeyle ayrılır ([SipGolge]); cam yüzey ([SipCam]) yalnız alt çubukta ve
// harita çiplerinde kullanılır.
//
// AÇIK tema prototipin `:root` bloğunun Dart karşılığıdır (değerler ENVANTER.md 0.1).
// KOYU tema prototipte çizilmez (yalnız Ayarlar'da anahtarı var); aynı kimlikten türetilmiştir:
// sıcak kömür zemin, açık mürekkep, vurgu tereyağı sarısı.
//
// KURAL: ekranlarda ham renk/ölçü/yarıçap KULLANILMAZ — her şey buradan gelir.
// Tema çalışma anında değiştiği için renkler `static const` DEĞİL, bir [ThemeExtension] içinde
// yaşar ve `context.sip.surface` biçiminde okunur.

import 'package:flutter/material.dart';

/// Tek yazı ailesi: Plus Jakarta Sans (değişken ağırlık, assets/fonts'a gömülü).
/// İki ad geriye uyum içindir: başlık/rakam ile gövde artık aynı ailedir.
const String sipFontAile = 'PlusJakartaSans';

/// Başlık ve rakam stilleri.
const String sipFontDisplay = sipFontAile;

/// Gövde metni stilleri.
const String sipFontBody = sipFontAile;

@immutable
class SipTokens extends ThemeExtension<SipTokens> {
  const SipTokens({
    required this.canvas,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.ink2,
    required this.muted,
    required this.line,
    required this.line2,
    required this.accent,
    required this.accentInk,
    required this.accentSoft,
    required this.hero,
    required this.hero2,
    required this.danger,
    required this.dangerSoft,
    required this.ok,
    required this.okSoft,
    required this.warn,
    required this.warnSoft,
    required this.butter,
    required this.butterInk,
    required this.faint,
    required this.ton,
    required this.ton2,
    required this.koyu,
  });

  /// Telefon çerçevesinin dışı (mobilde görünmez; tam ekranda [bg] kullanılır).
  final Color canvas;

  /// Ekran zemini.
  final Color bg;

  /// Kart / liste satırı yüzeyi.
  final Color surface;

  /// İkincil yüzey — basılı hâl, input zemini, çip, segment rayı.
  final Color surface2;

  /// Birincil metin.
  final Color ink;

  /// İkincil metin.
  final Color ink2;

  /// Sönük metin / etiket.
  final Color muted;

  /// İnce ayraç.
  final Color line;

  /// Belirgin kenarlık.
  final Color line2;

  /// Marka vurgusu (elektrik moru).
  final Color accent;

  /// Vurgu dolgusu üstündeki metin.
  final Color accentInk;

  /// Vurgunun yumuşak zemini.
  final Color accentSoft;

  /// Koyu mürekkep blok — ana ekran hero'su, alt nav, çekmece, toast, giriş ekranı.
  final Color hero;

  /// Hero'nun basılı / ikincil tonu.
  final Color hero2;

  /// Borç · hata · yıkıcı eylem.
  final Color danger;
  final Color dangerSoft;

  /// Alacak · başarı · tamam.
  final Color ok;
  final Color okSoft;

  /// Uyarı · not.
  final Color warn;
  final Color warnSoft;

  /// Marka vurgusu: tereyağı sarısı (prototip `--butter`). FAB, açık sipariş pili, anahtar
  /// topuzu, kaydırarak onay düğmesi, menü düğmesindeki baş harfler.
  final Color butter;

  /// Tereyağı dolgusu üstündeki mürekkep.
  final Color butterInk;

  /// En sönük metin: yer tutucu, pasif ikon (prototip `--faint`).
  final Color faint;

  /// İkon kutusu ve tonlu yüzey (prototip `--sky` / `--mint`).
  final Color ton;

  /// İkinci ton (prototip `--lilac`).
  final Color ton2;

  /// Koyu tema mı? (Sistem çubuğu ikon parlaklığı ve tersine dönen jetonlar için.)
  final bool koyu;

  // ── Hero (DAİMA koyu) üzerindeki katmanlar — her iki temada da aynı ──────────────────────
  static const Color onHero = Color(0xFFFFFFFF);
  static const Color onHeroStrong = Color(0xD9FFFFFF); // %85
  static const Color onHeroMid = Color(0x8CFFFFFF); // %55
  static const Color onHeroSoft = Color(0x61FFFFFF); // %38
  static const Color onHeroFill = Color(0x12FFFFFF); // %7  — hero üstü çip zemini
  static const Color onHeroFill2 = Color(0x1FFFFFFF); // %12 — hero üstü seçili/basılı
  static const Color onHeroLine = Color(0x14FFFFFF); // %8  — hero üstü ayraç

  /// Alt navigasyonda SEÇİLİ OLMAYAN sekme ikonu (CSS `.altnav-b` → `rgba(255,255,255,.45)`).
  /// `onHeroMid`ten (%55) ayrı tutulur: gezinme ikonları metinden bir tık daha geride durmalı.
  static const Color onHeroIcon = Color(0x73FFFFFF); // %45

  /// Hero üstündeki en sönük öğe — çekmece satırlarının chevron'u
  /// (CSS `.cekr` → `rgba(255,255,255,.22)`).
  static const Color onHeroFaint = Color(0x38FFFFFF); // %22

  /// Çekmecedeki çıkış düğmesi (CSS `.cek-cikis`). Hero üstünde `danger` jetonu okunmadığı için
  /// tasarım kendi kırmızı tonunu kullanır.
  static const Color heroCikisFill = Color(0x29E0525A); // %16
  static const Color heroCikisFill2 = Color(0x47E0525A); // %28 — basılı
  static const Color heroCikisInk = Color(0xFFFF9FA3);

  /// Hero üstündeki canlı senkron noktası (CSS `.ana-sync i`).
  static const Color heroDot = Color(0xFF3DDC97);

  /// Çekmece istatistik pili — hero üstünde tereyağı sarısı.
  static const Color heroPill = Color(0xFFF7D56E);

  /// Hero üstünde "konum yok" uyarısı (CSS `.md-konum.yok b`).
  static const Color onHeroWarn = Color(0xFFFFD79A);

  /// Perde — sheet · diyalog (prototip `bg-ink/40`).
  static const Color scrim = Color(0x66181715);

  /// Çekmece perdesi (prototip `bg-ink/35` + 2 px bulanıklık).
  static const Color scrimCekmece = Color(0x59181715);

  /// AÇIK tema — prototipin `:root` bloğu.
  ///
  /// `accent` artık ayrı bir renk değil, en güçlü vurgudur: açık temada MÜREKKEP (siyah düğme,
  /// seçili çip), koyu temada TEREYAĞI. Mor tamamen kalktı. `line`/`line2` prototipte saydamlıkla
  /// verilir (`rgb(40 32 20 / .06–.14)`); burada kâğıt zemin üstündeki opak karşılıkları durur.
  static const SipTokens acik = SipTokens(
    canvas: Color(0xFFE8E2D6),
    bg: Color(0xFFF6F3ED),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF0EDE7),
    ink: Color(0xFF181715),
    ink2: Color(0xFF4A463F),
    muted: Color(0xFF767066),
    line: Color(0xFFEAE6E0),
    line2: Color(0xFFD9D5CF),
    accent: Color(0xFF181715),
    accentInk: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFFBEFC6),
    hero: Color(0xFF181715),
    hero2: Color(0xFF262421),
    danger: Color(0xFFE25246),
    dangerSoft: Color(0xFFFADED8),
    ok: Color(0xFF1C8C58),
    okSoft: Color(0xFFE2F1E8),
    warn: Color(0xFF9A6A08),
    warnSoft: Color(0xFFFBEFC6),
    butter: Color(0xFFF7D56E),
    butterInk: Color(0xFF181715),
    faint: Color(0xFFA8A297),
    ton: Color(0xFFECE8E0),
    ton2: Color(0xFFDED9CF),
    koyu: false,
  );

  /// KOYU tema — prototipte çizilmez, aynı kimlikten türetilir (karar 2026-12-03).
  ///
  /// Önceki koyu temanın göz yorgunluğu kuralları (2026-08-19) aynen geçerli:
  ///   1. VURGU KOYUDA AÇILIR: `accent` tereyağı sarısıdır, üstündeki mürekkep koyudur
  ///      ([accentInk], [durumInk]).
  ///   2. ZEMİN NÖTR-SICAK KÖMÜR: mor tent yok; kâğıt beyazının koyu karşılığı.
  ///   3. BEYAZ IŞIK KISILIR: `ink` saf beyaz değil (~13:1), harf çevresinde hale yapmaz.
  static const SipTokens koyuTema = SipTokens(
    canvas: Color(0xFF0B0A09),
    bg: Color(0xFF161513),
    surface: Color(0xFF22201D),
    surface2: Color(0xFF2D2A26),
    ink: Color(0xFFE4E1DC),
    ink2: Color(0xFFC2BFB9),
    muted: Color(0xFF96938D),
    line: Color(0xFF34312C),
    line2: Color(0xFF4A463F),
    accent: Color(0xFFF7D56E),
    accentInk: Color(0xFF181715),
    accentSoft: Color(0xFF3A3220),
    hero: Color(0xFF0E0D0C),
    hero2: Color(0xFF1C1A17),
    danger: Color(0xFFEE8A7F),
    dangerSoft: Color(0xFF4A2622),
    ok: Color(0xFF6CC496),
    okSoft: Color(0xFF1B3427),
    warn: Color(0xFFE9C35E),
    warnSoft: Color(0xFF3A3220),
    butter: Color(0xFFF7D56E),
    butterInk: Color(0xFF181715),
    faint: Color(0xFF6F6A61),
    ton: Color(0xFF2D2A26),
    ton2: Color(0xFF38342F),
    koyu: true,
  );

  /// Bakiye işaretine göre renk: +borç danger · −alacak ok · 0 temiz ink
  /// (s-arayuz.jsx `bakiyeDurum()`).
  Color bakiyeRenk(int kurus) => kurus > 0 ? danger : (kurus < 0 ? ok : ink);

  /// Bakiyenin yumuşak zemini — rozet/şerit arka planı.
  Color bakiyeSoft(int kurus) =>
      kurus > 0 ? dangerSoft : (kurus < 0 ? okSoft : surface2);

  /// Bakiye etiketi — tasarımdaki üç sözcük.
  static String bakiyeEtiket(int kurus) =>
      kurus > 0 ? 'Borç' : (kurus < 0 ? 'Alacak' : 'Temiz');

  /// Stepper düğmesi / kapalı anahtarın topuzu.
  Color get knob => koyu ? const Color(0xFF4A463F) : const Color(0xFFFFFFFF);

  /// Devre dışı ana düğme — prototipte pasif düğme açık zeminde durur ve neyin eksik olduğunu
  /// SÖNÜK mürekkeple söyler (`disabled:bg-line/[.08] disabled:text-sub`).
  Color get disabledFill => surface2;
  Color get disabledInk => muted;

  /// DURUM DOLGUSU üstündeki mürekkep — `danger` / `ok` / `warn` bir ZEMİN olarak
  /// kullanıldığında (tehlike düğmesi, senkron bandı, sihirbaz rozeti) üstüne bu renk yazılır.
  /// Açık temada beyazdır — yani eski davranış. Koyu temada durum renkleri AÇILDIĞI için
  /// beyaz üstlerinde okunmaz (1,3:1); mürekkep koyuya döner. `accentInk`in durum renkleri
  /// için karşılığıdır; ayrı bir jeton olmasının sebebi vurgu ile durumun bağımsız
  /// ayarlanabilmesidir.
  Color get durumInk => koyu ? const Color(0xFF16151E) : const Color(0xFFFFFFFF);

  /// Toast — koyu temada tersine döner (CSS `.app.koyu .toast`).
  Color get toastFill => koyu ? ink : hero;
  Color get toastInk => koyu ? const Color(0xFF181715) : onHero;

  @override
  SipTokens copyWith({
    Color? canvas,
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? ink,
    Color? ink2,
    Color? muted,
    Color? line,
    Color? line2,
    Color? accent,
    Color? accentInk,
    Color? accentSoft,
    Color? hero,
    Color? hero2,
    Color? danger,
    Color? dangerSoft,
    Color? ok,
    Color? okSoft,
    Color? warn,
    Color? warnSoft,
    Color? butter,
    Color? butterInk,
    Color? faint,
    Color? ton,
    Color? ton2,
    bool? koyu,
  }) {
    return SipTokens(
      canvas: canvas ?? this.canvas,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      line2: line2 ?? this.line2,
      accent: accent ?? this.accent,
      accentInk: accentInk ?? this.accentInk,
      accentSoft: accentSoft ?? this.accentSoft,
      hero: hero ?? this.hero,
      hero2: hero2 ?? this.hero2,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      ok: ok ?? this.ok,
      okSoft: okSoft ?? this.okSoft,
      warn: warn ?? this.warn,
      warnSoft: warnSoft ?? this.warnSoft,
      butter: butter ?? this.butter,
      butterInk: butterInk ?? this.butterInk,
      faint: faint ?? this.faint,
      ton: ton ?? this.ton,
      ton2: ton2 ?? this.ton2,
      koyu: koyu ?? this.koyu,
    );
  }

  @override
  SipTokens lerp(ThemeExtension<SipTokens>? other, double t) {
    if (other is! SipTokens) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return SipTokens(
      canvas: c(canvas, other.canvas),
      bg: c(bg, other.bg),
      surface: c(surface, other.surface),
      surface2: c(surface2, other.surface2),
      ink: c(ink, other.ink),
      ink2: c(ink2, other.ink2),
      muted: c(muted, other.muted),
      line: c(line, other.line),
      line2: c(line2, other.line2),
      accent: c(accent, other.accent),
      accentInk: c(accentInk, other.accentInk),
      accentSoft: c(accentSoft, other.accentSoft),
      hero: c(hero, other.hero),
      hero2: c(hero2, other.hero2),
      danger: c(danger, other.danger),
      dangerSoft: c(dangerSoft, other.dangerSoft),
      ok: c(ok, other.ok),
      okSoft: c(okSoft, other.okSoft),
      warn: c(warn, other.warn),
      warnSoft: c(warnSoft, other.warnSoft),
      butter: c(butter, other.butter),
      butterInk: c(butterInk, other.butterInk),
      faint: c(faint, other.faint),
      ton: c(ton, other.ton),
      ton2: c(ton2, other.ton2),
      koyu: t < 0.5 ? koyu : other.koyu,
    );
  }
}

/// Köşe yarıçapları — CSS `--r1..--r4`.
abstract final class SipRadius {
  /// 12 — küçük çip · uyarı kutusu.
  static const double r1 = 12;

  /// 16 — liste satırı · input · standart kart.
  static const double r2 = 16;

  /// 22 — büyük kart · sheet üstü · çağrı kartı.
  static const double r3 = 22;

  /// 30 — hero eteği · giriş formu üstü.
  static const double r4 = 30;

  /// Tam yuvarlak (hap) — CSS `999px`.
  static const double hap = 999;

  static const BorderRadius br1 = BorderRadius.all(Radius.circular(r1));
  static const BorderRadius br2 = BorderRadius.all(Radius.circular(r2));
  static const BorderRadius br3 = BorderRadius.all(Radius.circular(r3));
  static const BorderRadius br4 = BorderRadius.all(Radius.circular(r4));
  static const BorderRadius brHap = BorderRadius.all(Radius.circular(hap));

  /// Hero eteği — yalnız alt köşeler yuvarlak.
  static const BorderRadius heroEtek = BorderRadius.only(
    bottomLeft: Radius.circular(r4),
    bottomRight: Radius.circular(r4),
  );

  /// Prototipte sık geçen ara değerler (`rounded-[14px]` … `rounded-[26px]`).
  static const double r14 = 14;
  static const double r18 = 18;
  static const double r20 = 20;
  static const double r24 = 24;
  static const double r26 = 26;

  static const BorderRadius br14 = BorderRadius.all(Radius.circular(r14));
  static const BorderRadius br18 = BorderRadius.all(Radius.circular(r18));
  static const BorderRadius br20 = BorderRadius.all(Radius.circular(r20));
  static const BorderRadius br24 = BorderRadius.all(Radius.circular(r24));
  static const BorderRadius br26 = BorderRadius.all(Radius.circular(r26));

  /// Sheet — yalnız üst köşeler yuvarlak (prototip `rounded-t-[32px]`).
  static const BorderRadius sheetUst = BorderRadius.only(
    topLeft: Radius.circular(32),
    topRight: Radius.circular(32),
  );

  /// Çekmece — sağ köşeler yuvarlak (prototip `rounded-r-[36px]`).
  static const BorderRadius cekmece = BorderRadius.only(
    topRight: Radius.circular(36),
    bottomRight: Radius.circular(36),
  );
}

/// Boşluk ölçeği — tasarımdaki tekrar eden padding/gap değerleri.
abstract final class SipSpace {
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 10;
  static const double xl = 12;
  static const double x2 = 14;
  static const double x3 = 16;

  /// Ekran gövdesinin yatay iç boşluğu (prototip `px-5` → 20).
  static const double govde = 20;

  /// Sheet gövdesinin yatay iç boşluğu (prototip `px-6` → 24).
  static const double sheet = 24;

  static const double x4 = 20;
  static const double x5 = 22;
  static const double x6 = 26;
}

/// Gölgeler — prototip `.soft`, `.lift` ve sheet gölgesi (renk `rgb(60 40 10)`; sıcak, siyah değil).
/// Koyu temada gölge görünmez; orada katmanlar yüzey tonuyla ayrılır, aynı liste zararsızdır.
abstract final class SipGolge {
  /// Kart, beyaz yuvarlak düğme, çip (`0 1 2 / .04` + `0 12 32 -14 / .16`).
  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0A3C280A), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(
      color: Color(0x293C280A),
      offset: Offset(0, 12),
      blurRadius: 32,
      spreadRadius: -14,
    ),
  ];

  /// Yüzen katman: toast, FAB, menü balonu (`0 2 4 / .05` + `0 22 48 -18 / .28`).
  static const List<BoxShadow> lift = [
    BoxShadow(color: Color(0x0D3C280A), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(
      color: Color(0x473C280A),
      offset: Offset(0, 22),
      blurRadius: 48,
      spreadRadius: -18,
    ),
  ];

  /// Alt pencere üst kenarı (`0 -20 50 -20 / .35`, renk `rgb(40 30 10)`).
  static const List<BoxShadow> sheet = [
    BoxShadow(
      color: Color(0x59281E0A),
      offset: Offset(0, -20),
      blurRadius: 50,
      spreadRadius: -20,
    ),
  ];
}

/// Cam yüzey — prototip `.glass`. YALNIZ alt çubukta ve harita çiplerinde kullanılır.
/// Bulanıklık `BackdropFilter(ImageFilter.blur(sigmaX: bulaniklik/2 …))` ile çağıran tarafta verilir;
/// bu sınıf yalnız boyamayı tanımlar.
abstract final class SipCam {
  /// CSS `blur(22px)` — Flutter'da sigma ≈ yarıçap / 2.
  static const double bulaniklik = 22;

  static BoxDecoration kutu(SipTokens t, BorderRadius yaricap) => BoxDecoration(
        borderRadius: yaricap,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: t.koyu
              ? const [Color(0xB822201D), Color(0x9922201D)]
              : const [Color(0xB8FFFFFF), Color(0x85FFFFFF)],
        ),
        border: Border.all(
          color: t.koyu ? const Color(0x14FFFFFF) : const Color(0xBFFFFFFF),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x47281E0A),
            offset: Offset(0, 14),
            blurRadius: 34,
            spreadRadius: -14,
          ),
        ],
      );
}

/// Hareket — YALNIZ işlevsel geçişler (kullanıcı kararı 2026-12-03, ENVANTER F.3).
/// Süs animasyonu (sayı kayması, nabız, ipucu, sallanma, parıltı) YOKTUR. Telefonda
/// "animasyonları kaldır" açıksa ([azaltilmis]) geçişler de kapanır.
abstract final class SipHareket {
  /// Prototipin ortak eğrisi `cubic-bezier(.2,.85,.25,1)`.
  static const Curve egri = Cubic(0.2, 0.85, 0.25, 1);

  static const Duration basma = Duration(milliseconds: 180);
  static const Duration cekmece = Duration(milliseconds: 340);
  static const Duration sheet = Duration(milliseconds: 380);
  static const Duration sayfa = Duration(milliseconds: 320);
  static const Duration toast = Duration(milliseconds: 250);

  /// Basılı ölçek: yuvarlak/hap düğmeler .95, geniş satırlar .985.
  static const double basmaOlcek = 0.95;
  static const double basmaOlcekGenis = 0.985;

  static bool azaltilmis(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Azaltılmış harekette sıfır süre.
  static Duration sure(BuildContext context, Duration d) =>
      azaltilmis(context) ? Duration.zero : d;
}

/// `context.sip.accent` kısayolu. Tema uzantısı kayıtlı değilse AÇIK temaya düşer — böylece
/// widget testleri çıplak `MaterialApp` ile de patlamadan çalışır.
extension SipTokensContext on BuildContext {
  SipTokens get sip => Theme.of(this).extension<SipTokens>() ?? SipTokens.acik;
}
