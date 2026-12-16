// PUSH SERVİSİ — Firebase Cloud Messaging'in tek dokunma noktası.
//
// SORUMLULUK SINIRI: bu dosya jetonu alır, dinleyicileri kurar ve gelen dürtüyü çözer.
// "Ne yazacak" kararı SAF katmandadır (`push_sozlesmesi.dart`), "nasıl çizilecek" kararı
// mevcut bildirim altyapısındadır (`bildirim_servisi.dart`). Push YENİ BİR BİLDİRİM YOLU
// AÇMAZ: sessiz saatler, günlük bütçe ve kategori kısma kuralları aynen geçerlidir.
//
// ── DÜRTÜ VERİ TAŞIMAZ, "GEL BAK" DER ────────────────────────────────────────────────────
// Gelen mesajda müşteri adı, adres, tutar YOKTUR (BRIEF kırmızı çizgi #4 — kişisel veri
// Google'ın sunucularından geçmez). Sıra şudur: dürtü gelir → SENKRON koşar → veri yerel
// veritabanına iner → bildirim YEREL veriden çizilir. Bunun ikinci bir faydası var ve
// mimari olarak asıl önemli olan o: dürtü kaybolsa bile (telefon kapalıydı, Play Services
// takıldı, cihazda Play Services yok) veri mevcut periyodik senkronla akmaya devam eder.
// Push bu üründe HIZLANDIRICIDIR, taşıyıcı değil — "push gelmezse ürün çalışmaz" durumu
// tasarım gereği doğamaz.
//
// ── BİLDİRİM KAPALI ≠ VERİ GELMESİN ──────────────────────────────────────────────────────
// Bayi bir kategoriyi kısmışsa BİLDİRİM çizilmez ama SENKRON YİNE KOŞAR. İkisini birbirine
// bağlamak, "bu bildirimi istemiyorum" diyen bayinin siparişlerinin de geç gelmesi demekti.
//
// ── ARKA PLAN SINIRI (bilerek, yazılı) ───────────────────────────────────────────────────
// Uygulama arka plandayken/kapalıyken dürtü AYRI BİR ISOLATE'te karşılanır. Orada yalnız
// bildirim çizilir; senkron KOŞULMAZ ve müşteri adı OKUNMAZ. Sebep: ikinci bir isolate'ten
// aynı SQLite dosyasına yazmak, bu ürünün en hassas yerinde (para ve defter kayıtları) bir
// yarış riski açar. Bildirim jenerik olur ("Size bir sipariş atandı"), uygulama açılınca
// senkron zaten koşar ve ayrıntı orada görünür. Kaybedilen: arka plan bildiriminde müşteri
// adı. Kazanılan: defterin bütünlüğü. Takas bilinçlidir.

import 'dart:async';
import 'dart:ui' show DartPluginRegistrant;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../bildirim_ayarlari.dart';
import '../bildirim_servisi.dart';
import '../bildirim_sozlesmesi.dart';
import 'push_sozlesmesi.dart';

/// Uygulama ARKA PLANDAYKEN/KAPALIYKEN gelen dürtü. Ayrı isolate'te koşar.
///
/// `@pragma('vm:entry-point')` ZORUNLU: release derlemesinde ağaç sarsma (tree shaking) bu
/// fonksiyonu "çağıranı yok" diye siler ve arka plan bildirimleri YALNIZ RELEASE'te kaybolur —
/// debug'da çalıştığı için fark edilmesi en zor arıza sınıfı.
@pragma('vm:entry-point')
Future<void> pushArkaPlanIsleyici(RemoteMessage mesaj) async {
  try {
    /*
     * ⚠️ EKLENTİ KAYDI ELLE YAPILIR — BU SATIR OLMADAN ARKA PLAN BİLDİRİMİ HİÇ ÇİZİLMEZ.
     *
     * Bu fonksiyon AYRI BİR ISOLATE'te koşar ve orada `main()` hiç çalışmaz; Flutter'ın
     * eklenti kayıtları (`flutter_local_notifications`, `sqflite`) o isolate'te KURULU
     * DEĞİLDİR. Kayıt yapılmazsa şu zincir işler ve hepsi SESSİZDİR:
     *   `YerelBildirimServisi.kur()` → platform kanalı yok → istisna → yutulur
     *   `goster()` → `izinDurumu()` → eklenti çözülemez → `false`
     *   → bildirim çizilmeden `return`.
     *
     * Sonuç: uygulama ÖN PLANDAYKEN bildirim gelir, ARKA PLANDAYKEN gelmez — yani tam da
     * bildirimin en çok gerektiği durumda çalışmaz (kurye telefonu cebindedir, uygulama
     * kapalıdır). Hiçbir hata da görünmez.
     *
     * 2026-08-14'te sahada bu yaşandı: izin açıktı, senkron çalışıyordu, sipariş kurye
     * telefonunda görünüyordu — bildirim yoktu.
     */
    DartPluginRegistrant.ensureInitialized();

    await Firebase.initializeApp();
    final coz = pushMesajiCoz(mesaj.data);
    if (coz == null) return;
    // Bu isolate'in KENDİ servisi: `bildirimServisi` global'i burada kurulu değildir.
    // Tercih dosyası (sessiz saatler, kısılan kategoriler) diskten okunur — iki isolate aynı
    // dosyayı okur, yalnız sayaç yazımında kısa bir yarış olabilir; sonucu en fazla bir
    // bildirimin bütçeden iki kez düşmesidir, veri değil.
    final servis = YerelBildirimServisi();
    await servis.kur();
    await servis.goster(pushTaslagi(coz));
  } on Object catch (e) {
    // Arka plan isolate'inde atılan istisna sessizce sürecin ölümüne gider; yutup loglamak
    // hem tanıyı korur hem de bir sonraki dürtünün gelmesini engellemez.
    debugPrint('Arka plan push işlenemedi: $e');
  }
}

/// Gelen dürtüde senkronu koşturacak kanca. `true` dönerse veri güncellendi sayılır.
typedef PushSenkronKancasi = Future<void> Function();

/// Dürtüde adı geçen kaydın YEREL veriden okunan tamamlayıcı bilgisi (müşteri adı, adres).
/// `null` dönmesi normaldir — senkron o kaydı henüz getirmemiş olabilir.
typedef PushAyrintiKancasi = Future<PushEkBilgi?> Function(PushMesaji mesaj);

/// Push jetonunu sunucuya bildiren kanca.
typedef PushJetonKancasi = Future<void> Function(String jeton);

/// Gelen veriyi çözen işlev. Testte değiştirilir: yerel yapım derleme sabitidir ve `flutter test`
/// altında 0 olduğu için yeni sürüm dürtüsü başka türlü buraya ulaşamaz.
typedef PushCozucu = PushMesaji? Function(Map<String, dynamic>? veri);

/// Yeni sürüm dürtüsünde bandı hemen getiren kanca.
typedef PushSurumKancasi = Future<void> Function();

/// Ön plandaki dürtüyü uygulama içi karta çeviren kanca (`bildirim/uygulama_ici_kart.dart`).
/// `true` dönerse kart açıldı ve kutuya yazıldı, sistem bildirimi çizilmez. `false` = kartı
/// çizecek yüzey yok, sistem bildirimine düşülür.
typedef PushKartKancasi = Future<bool> Function(BildirimTaslagi taslak);

/// Ön plan dinleyicilerini ve jeton yaşam döngüsünü yöneten servis.
///
/// Bağımlılıklar KANCA olarak alınır (senkron, ayrıntı okuma, jeton bildirimi): böylece bu
/// sınıf ne `SyncEngine`i ne veritabanını ne de HTTP istemcisini tanır ve testte Firebase'e
/// hiç dokunmadan sınanabilir.
class PushServisi {
  PushServisi({
    required this.senkronKos,
    required this.jetonBildir,
    this.ayrintiOku,
    this.surumDenetle,
    this.onPlanKarti,
    this.coz = pushMesajiCoz,
    BildirimServisi? bildirim,
    FirebaseMessaging? mesajlasma,
  })  : _bildirim = bildirim,
        _mesajlasma = mesajlasma;

  final PushSenkronKancasi senkronKos;
  final PushJetonKancasi jetonBildir;
  final PushAyrintiKancasi? ayrintiOku;
  final PushSurumKancasi? surumDenetle;
  final PushKartKancasi? onPlanKarti;
  final PushCozucu coz;

  final BildirimServisi? _bildirim;
  final FirebaseMessaging? _mesajlasma;

  BildirimServisi get _b => _bildirim ?? bildirimServisi;

  StreamSubscription<RemoteMessage>? _mesajAboneligi;
  StreamSubscription<String>? _jetonAboneligi;

  /// Açılışta bir kez (oturum AÇILDIKTAN sonra) çağrılır.
  ///
  /// OTURUMDAN SONRA olması şart: jeton sunucudaki cihaz kaydına yazılır ve o kayıt bir
  /// bayiye aittir. Girişten önce alınan jetonun gidecek bir adresi yoktur.
  ///
  /// HATA YUTAR: Firebase kurulamazsa (Play Services yok — Huawei; ya da yapılandırma eksik)
  /// uygulama normal çalışmaya devam eder ve veri mevcut senkronla akar.
  Future<void> kur() async {
    try {
      await Firebase.initializeApp();
      final fm = _mesajlasma ?? FirebaseMessaging.instance;

      FirebaseMessaging.onBackgroundMessage(pushArkaPlanIsleyici);

      /*
       * İZİN İSTENMİYOR, DURUM OKUNUYOR. Bildirim izni bu üründe bayi ayarlardan
       * bildirimleri açtığında istenir (`YerelBildirimServisi.kur` yorumundaki karar:
       * "açılışta izin diyaloğu göstermek esnafı kaçırır"). Push'un kendi izin diyaloğunu
       * açması o kararı arkadan dolanmak olurdu.
       *
       * İZİN OLMASA DA JETON ALINIR ve dinleyiciler kurulur: dürtünün SENKRON tetikleme
       * işlevi bildirimden bağımsızdır ve izinsiz de değerlidir.
       */
      final jeton = await fm.getToken();

      /*
       * HER ADIM AYRI AYRI KAYDEDİLİR (2026-08-14, sahadan gelen "bildirim gelmiyor"
       * şikâyetinden sonra). Önceki sürümde bu blok sessizdi: jeton alınamazsa, bildirilemezse
       * ya da Firebase hiç kurulamazsa aynı sonuç doğuyordu — hiçbir şey. Arıza telefonda mı
       * sunucuda mı diye sorulduğunda bakılacak tek bir yer bile yoktu.
       */
      if (jeton == null || jeton.isEmpty) {
        await bildirimAyarlari.pushDurumuYaz(PushDurumu.jetonAlinamadi);
      } else {
        await jetonBildir(jeton);
      }

      // JETON YENİLENİR ve bu akış olmadan push bir gün sessizce ölür: veri temizleme, cihaz
      // geri yükleme ya da Google'ın kendi döndürmesi jetonu değiştirir.
      _jetonAboneligi = fm.onTokenRefresh.listen((yeni) {
        if (yeni.isNotEmpty) unawaited(jetonBildir(yeni));
      });

      _mesajAboneligi = FirebaseMessaging.onMessage.listen(
        (m) => unawaited(onPlandaMesaj(m.data)),
      );
    } on Object catch (e) {
      // Play Services yok (Huawei) ya da yapılandırma eksik. Ürün çalışmaya devam eder:
      // push HIZLANDIRICIDIR, taşıyıcı değil.
      await bildirimAyarlari.pushDurumuYaz(PushDurumu.kurulamadi);
      debugPrint('Push kurulamadı (Play Services/yapılandırma?): $e');
    }
  }

  /// Uygulama ÖN PLANDAYKEN gelen dürtü. Test bu metodu doğrudan çağırır — Firebase gerekmez.
  ///
  /// SIRA ÖNEMLİ: önce senkron, sonra bildirim. Tersi olsaydı bayi bildirime dokunduğunda
  /// henüz inmemiş bir siparişi arardı; "bildirim geldi ama ekranda yok" güveni en hızlı
  /// bitiren şeydir.
  Future<void> onPlandaMesaj(Map<String, dynamic> veri) async {
    final mesaj = coz(veri);
    if (mesaj == null) return;

    // YENİ SÜRÜMDE SENKRONLUK VERİ YOKTUR. Uygulama açıkken asıl haber banttır: kontrol bandı
    // açar ve bildirimi aynı kimlikle kendisi çizer, burada ikinci kez çizilmez.
    if (mesaj.kategori == BildirimKategori.guncellemeVar && surumDenetle != null) {
      await surumDenetle!();
      return;
    }

    // SENKRON KATEGORİ TERCİHİNDEN ÖNCE VE ONDAN BAĞIMSIZ: bayi bildirimi kısmış olabilir,
    // ama verinin gelmesini istememesi diye bir şey yok.
    try {
      await senkronKos();
    } on Object catch (e) {
      // Senkron patlarsa bildirim yine gösterilir — dürtünün haber verdiği olay GERÇEKTİR;
      // yalnız ayrıntısı eksik kalır.
      debugPrint('Push sonrası senkron koşamadı: $e');
    }

    if (!await _b.kategoriAcikMi(mesaj.kategori)) return;

    PushEkBilgi? ek;
    try {
      ek = await ayrintiOku?.call(mesaj);
    } on Object catch (e) {
      debugPrint('Push ayrıntısı okunamadı: $e');
    }

    final taslak = pushTaslagi(mesaj, ayrinti: ek?.ad, detaySatiri: ek?.adres);
    // UYGULAMA AÇIKKEN KART (dilim 10): bayi ekrana bakıyor, sistem rafı aynı haberi ikinci
    // kez göstermesin. Kart çizilemezse (yüzey yok, hata) eski yol: sistem bildirimi.
    try {
      if (await onPlanKarti?.call(taslak) ?? false) return;
    } on Object catch (e) {
      debugPrint('Uygulama içi kart açılamadı: $e');
    }
    await _b.goster(taslak);
  }

  /// Oturum kapanınca dinleyiciler bırakılır.
  Future<void> kapat() async {
    await _mesajAboneligi?.cancel();
    await _jetonAboneligi?.cancel();
    _mesajAboneligi = null;
    _jetonAboneligi = null;
  }
}
