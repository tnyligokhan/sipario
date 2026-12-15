// AYARLAR → HAKKINDA — sürüm · lisans · yenilikler.
//
// ══ MAĞAZA KURALI (pazarlıksız) ════════════════════════════════════════════════════════════
// Bu sayfada abonelik / ödeme / satın alma / fiyat / üyelik bağlantısı OLAMAZ. Lisans yalnız
// NÖTR bir bilgi satırı olarak durur ("N gün kaldı"); hiçbir eyleme bağlanmaz. Yasaklı sözcük
// testleri (`Abone`, `Satın al`, `Üye ol`, `Kaydol`) ayarların BEŞ sayfasını da tarar.

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../data/app_database.dart';
import '../../../guncelleme/guncelleme_sozlesmesi.dart' show kYapim;
import '../../../theme/components/states.dart';
import '../../../theme/icons.dart';
import '../../../theme/tokens.dart';
import '../../../theme/typography.dart';
import '../isletme_atomlari.dart';
import '../surum_notlari_ekrani.dart';

/// Uygulama sürümü — APK'nın KENDİSİNDEN okunur, elle yazılmaz.
///
/// Eskiden burada `'Sipario 3.2'` sabiti duruyordu ve APK'daki gerçek sürümle HİÇBİR bağı
/// yoktu: 2026-07-27'de dört ayrı APK derlendi, dördü de aynı sürümü gösteriyordu ve sahadaki
/// bayi hangisini test ettiğini söyleyemiyordu. İki yerde ayrı yazılan bir sayı, biri
/// güncellenip diğeri unutulduğunda sessizce yalan söyler.
///
/// `package_info_plus` Android'de `PackageManager`dan okur. YEREL bir sorgudur, ağ kullanmaz;
/// offline-first çizgisi korunur.
///
/// YAPI NUMARASI GÖSTERİLMEK ZORUNDA: saha testinde "hangi APK?" sorusunu tek başına o
/// cevaplıyor. Sürüm adı iki derleme arasında aynı kalabilir, yapı numarası kalamaz.
Future<String> siparioSurumunuOku() async {
  try {
    final bilgi = await PackageInfo.fromPlatform();
    return surumMetni(ad: bilgi.version, paketYapisi: bilgi.buildNumber);
  } catch (_) {
    // Platform kanalı yoksa (test ortamı, iOS'ta eksik kayıt) ÇÖKME — nötr metne düş.
    // Sayfanın tamamı bir sürüm satırı yüzünden açılamaz hâle gelemez.
    return 'Sipario';
  }
}

/// Sürüm satırının metni. SAF, testle kilitli.
///
/// [yapim] ÖNCE GELİR, [paketYapisi] yalnız yedektir (saha, 2026-11-06: "sürüm numarası yanlış
/// görünüyor"). `--split-per-abi` versionCode'a ABI sapması ekler: yayındaki arm64 APK ölçüldü,
/// yapım 618 iken `versionCode` 2618 (`guncelleme_sozlesmesi.dart`). Ekran o sayıyı yazınca telefon
/// "1.15.0 (2618)" diyor ve `surum.json`la hiç tutmuyordu; evrensel APK aynı derlemede 618 yazardı.
/// Yerel derlemede [yapim] 0'dır, o zaman paketin numarası gösterilir.
String surumMetni({required String ad, required String paketYapisi, int yapim = kYapim}) {
  final temizAd = ad.trim();
  if (temizAd.isEmpty) return 'Sipario';
  final yapi = yapim > 0 ? '$yapim' : paketYapisi.trim();
  return yapi.isEmpty ? 'Sipario $temizAd' : 'Sipario $temizAd ($yapi)';
}

class HakkindaEkrani extends StatelessWidget {
  const HakkindaEkrani({super.key, required this.db});

  final AppDatabase db;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SipUst(baslik: 'Hakkında', onGeri: () => Navigator.of(context).maybePop()),
            Expanded(
              // BÖLÜM BAŞLIĞI YOK ve bilinçli: sayfa başlığı zaten "Hakkında" ve kartın ilk
              // satırı "Sürüm". Araya bir "Sürüm" başlığı koymak aynı kelimeyi iki kez üst
              // üste yazıyordu — ekranda tekrar, testte de belirsizlik (hangi "Sürüm"?).
              child: SipGovde(children: [
                const SizedBox(height: 16),
                // MARKA BAŞLIĞI (dilim 8, prototip `AboutPage`): logo + ad. Sürümün kendisi
                // kartın ilk satırında kalır; destek hattı sunucu ayarı tanımlanınca eklenecek.
                Center(
                  child: Container(
                    width: 76,
                    height: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.accent,
                      borderRadius: const BorderRadius.all(Radius.circular(24)),
                    ),
                    child: SipIcon(SipIcons.phoneCall, boyut: 34, kalinlik: 2.2, renk: t.accentInk),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text('Sipario',
                      style: SipText.metin(24, w: 800).copyWith(color: t.ink, letterSpacing: -0.7)),
                ),
                const SizedBox(height: 20),
                HakkindaKarti(db: db),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sürüm + lisans kartı. Lisans NÖTR bilgidir: gün sayısı ve kalan oto-sıralama hakkı
/// gösterilir, hiçbir eyleme bağlanmaz (mağaza kuralı).
///
/// Veri AKIŞTAN okunur, tek atıştan DEĞİL: `validUntilIso` ve `routeCredits` SUNUCU SAHİPLİ
/// alanlardır, senkron sırasında değişirler. `syncState()` tek atışıyla okunduğunda ekran
/// senkrondan sonra bayat değerde kalıyordu (bir vardiyada iki kez görüldü).
class HakkindaKarti extends StatelessWidget {
  const HakkindaKarti({super.key, required this.db});

  final AppDatabase db;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SyncMetaData>(
      stream: db.watchSyncState(),
      builder: (context, snap) {
        final meta = snap.data;
        return AyarKarti(satirlar: [
          // Sürüm APK'dan okunuyor (asenkron); gelene kadar satır yerini korur ve nötr
          // 'Sipario' yazar — yer değiştiren/zıplayan bir satır yerine sabit bir satır.
          FutureBuilder<String>(
            future: siparioSurumunuOku(),
            builder: (context, surum) => AyarSatiri(
              ikon: 'Info',
              baslik: 'Sürüm',
              altBaslik: surum.data ?? 'Sipario',
            ),
          ),
          // "Sunucu · API x.y.z" satırı KALDIRILDI (kullanıcı kararı 2026-09-29: sunucu bilgisi
          // hiçbir koşulda gösterilmez). Sözleşme sürümü önbellekte durmaya devam eder
          // (`sync_meta.api_version`); destek ihtiyacı doğarsa panelden okunur.
          AyarSatiri(
            ikon: 'BadgeCheck',
            baslik: 'Lisans',
            altBaslik: lisansMetni(meta),
            sag: _LisansRozeti(bitti: lisansBittiMi(meta)),
          ),
          // "Yenilikler" AYRI VE ETİKETLİ bir satır; "Sürüm" satırını dokunulabilir yapmak
          // daha az yer kaplardı ama keşfedilebilir olmazdı — bir bayi bilgi satırına
          // dokunmayı denemez. Chevron `onTap` verildiği için kendiliğinden çizilir.
          AyarSatiri(
            ikon: 'Sparkles',
            baslik: 'Yenilikler',
            altBaslik: 'Bu sürümde neler değişti',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SurumNotlariEkrani()),
            ),
          ),
        ]);
      },
    );
  }
}

/// Lisans satırının metni — tasarım `s-ayarlar.jsx:50` "248 gün kaldı · oto sıralama 34 hak".
///
/// Ekrandan BAĞIMSIZ (saf testle sınanır). Oto sıralama parçası yalnız özellik AÇIKKEN
/// (`routeCreditsMonthly > 0`) yazılır — kapalı bayide "0 hak" görünmesi yanlış olurdu.
/// [simdi] yalnız test içindir.
String lisansMetni(SyncMetaData? meta, {DateTime? simdi}) {
  final parcalar = <String>[_kalanSureMetni(meta, simdi: simdi)];
  if (meta != null && meta.routeCreditsMonthly > 0) {
    parcalar.add('oto sıralama ${meta.routeCredits} hak');
  }
  return parcalar.join(', ');
}

/// Süre doldu mu — lisans rozeti "Bitti" yazar. Durum bilinmiyorsa null: rozet "Etkin" demez,
/// hiç çizilmez ([_LisansRozeti] null için boş kalır).
bool? lisansBittiMi(SyncMetaData? meta, {DateTime? simdi}) {
  final t = DateTime.tryParse(meta?.validUntilIso ?? '');
  if (t == null) return null;
  return t.isBefore(simdi ?? DateTime.now());
}

/// Lisansın NÖTR durum rozeti; hiçbir eyleme bağlanmaz (mağaza kuralı).
class _LisansRozeti extends StatelessWidget {
  const _LisansRozeti({required this.bitti});

  final bool? bitti;

  @override
  Widget build(BuildContext context) {
    final b = bitti;
    if (b == null) return const SizedBox.shrink();
    final t = context.sip;
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: b ? t.danger.withValues(alpha: 0.10) : t.okSoft,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
      ),
      child: Text(b ? 'Bitti' : 'Etkin',
          style: SipText.metin(11.5, w: 700).copyWith(color: b ? t.danger : t.ok)),
    );
  }
}

String _kalanSureMetni(SyncMetaData? meta, {DateTime? simdi}) {
  final bitis = meta?.validUntilIso;
  if (bitis == null) return 'Durum bilinmiyor';
  final t = DateTime.tryParse(bitis);
  if (t == null) return 'Durum bilinmiyor';
  final kalan = t.difference(simdi ?? DateTime.now()).inDays;
  if (kalan < 0) return 'Süre doldu, yeni kayıt eklenemiyor';
  return '$kalan gün kaldı';
}
