// GÜN ÖZETİ ekranının ARA TAHSİLAT eylemleri — al · iptal et · çerçeve notu.
//
// NEDEN AYRI DOSYA: `day_end_screen.dart` iptal akışıyla 614 satıra çıkmıştı (depo sınırı 500) ve
// `gun_ozeti_govdesi.dart` bir tur önce tam olarak bu sebeple ayrılmıştı. Sınır KEYFİ DEĞİL: o
// ekran bu vardiyada yedi kez düzeltme aldı ve her turda okunması gereken yüzey büyüdü.
//
// AYRIM: burada UI AKIŞI vardır (önizle → sheet/onay göster → repo'ya yaz → sonucu bildir),
// EKRANDA ise DURUM ve YETKİ kalır. Yetki kapıları BİLEREK taşınmadı — K2 kuralı "ekran düğmeyi
// kapatır VE eylem fonksiyonu yetkiyi yeniden sorar" diyor ve iki kapının ikisi de rolü/kapsamı
// bilen tarafta, yani ekranda yaşamalı. Buradaki fonksiyonlar yetkiyi VARSAYAR; çağıran zaten
// sormuş olur.
//
// HİÇBİRİ PARA FORMÜLÜ YAZMAZ: beklenen nakit `CashHandoverRepository.onizle()`den, iptalin
// geçerliliği `araTahsilatIptal()`in kapılarından gelir. Bu dosya yalnız sırayı kurar.
//
// DÖNÜŞ DEĞERİ `bool` = "EKRAN TAZELENSİN Mİ". Hata yolunda da `true` döner ve bu bilinçli:
// repo bir engel bildirdiyse ekranın bildiği durum BAYATTIR (başka bir cihazdan kapanış ya da
// iptal inmiş olabilir) ve kullanıcıya hatayı gösterip ekranı eski hâlinde bırakmak, aynı
// düğmeye bir daha basmaya davet ederdi.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/cash_handover_repository.dart';
import '../../repo/day_closing_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import 'ara_tahsilat_sheet.dart';
import 'gun_kapatma_sheet.dart';
import 'gun_sonu_ozet.dart';

/// KURYE KAPSAMINDA SHEET İLE EKRAN AYNI ARALIĞI KONUŞMAYABİLİR — bunu söyleyen satırın metni.
///
/// Sheet'lerin rakamları o kuryenin PENCERESİNDEN gelir (son hesap kapanışından beri; kapanışı
/// yoksa alttan açık), ekrandaki kasa kartı ve ara tahsilat kartı ise TAKVİM GÜNÜNDEN. Hiç
/// kapanış yapmamış bir kurye dün 5.000, bugün 3.000 topladıysa ekran 3.000, sheet 8.000 der ve
/// bir tur boyunca bu ikisinin arasını açıklayan HİÇBİR satır yoktu — bayi hangisinin doğru
/// olduğunu soramıyordu.
///
/// KARŞILAŞTIRMA, HESAP DEĞİLDİR: burada hiçbir para türetilmiyor, iki çerçevenin AYNI parayı
/// kapsayıp kapsamadığı soruluyor. Rakamların ikisi de repo'dan geliyor. Çakışıyorlarsa (çoğu
/// gün böyle) satır çizilmez — açıklanacak bir fark yokken yazılan uyarı gürültüdür.
///
/// TEK METİN VAR, çünkü tek hâl ULAŞILABİLİR: pencere ancak kuryenin BUGÜNKÜ bir kapanışıyla
/// günün içinden başlayabilirdi, ama o kapanış kapsamı KİLİTLER (`kapsamKapali`) ve o hâlde ne
/// kapatma ne ara tahsilat sheet'i açılır. Yani ayrışma her zaman "pencere geriye sarkıyor"
/// yönündedir. İkinci bir dal yazmak, hiç oluşamayacak bir hâl için test edilemeyen kopya
/// yazmak olurdu.
Future<String?> cerceveNotu(
  AppDatabase db,
  GunSonuGorunumu g,
  String kuryeId,
  DateTime gun, {
  required int pencereNakit,
  required int pencereTeslim,
}) async {
  final gunTeslim = await CashHandoverRepository(db).teslimEdilenNakit(gun, kuryeId: kuryeId);
  if (pencereNakit == g.kapsam.kasa.nakit && pencereTeslim == gunTeslim) return null;
  // Metin FORMÜL İDDİA ETMEZ (beklenen nakdin tanımı repo'nundur ve bu vardiyada iki kez
  // değişti) — yalnız hangi ARALIĞIN kapsandığını söyler.
  return 'Önceki günlerden devreden nakit dahil';
}

/// Kuryeden ARA TAHSİLAT alır (sheet → kayıt). Ekran tazelensin mi diye `bool` döner.
///
/// ⚠️ YETKİYİ SORMAZ: çağıran (`day_end_screen.dart`) K2 kapısını zaten tutuyor. Burada ikinci
/// kez sormak, aynı kararın iki yerde yaşaması ve bir gün ayrışması demekti.
Future<bool> araTahsilatAl(
  BuildContext context, {
  required AppDatabase db,
  required GunSonuGorunumu gorunum,
  required String kuryeId,
  required String kuryeAdi,
  required String? alanUserId,
  required DateTime bugun,
}) async {
  // Beklenen tutar REPO'DAN gelir, ekranın kasa kartından DEĞİL. Kasa kartı günün TOPLAM
  // nakdini gösterir; kuryede fiilen kalan tutar ondan farklıdır ve tanımı repo'nundur
  // (2026-08-06'da kümülatife döndü). Ekran kendi çıkarmasını yapsaydı her tanım değişikliğinde
  // sessizce ayrışır, sheet'te yazan tutar kayda geçenden farklı olurdu.
  final repo = CashHandoverRepository(db);
  final onizleme = await repo.onizle(kuryeId);
  final not = await cerceveNotu(
    db,
    gorunum,
    kuryeId,
    bugun,
    pencereNakit: onizleme.toplananKurus,
    pencereTeslim: onizleme.teslimEdilenKurus,
  );
  if (!context.mounted) return false;

  final sonuc = await araTahsilatSheet(
    context,
    kuryeAdi: kuryeAdi,
    beklenen: onizleme.expectedKurus,
    cerceveNotu: not,
    senkron: gorunum.senkron,
  );
  if (sonuc == null || !context.mounted) return false;

  // ÜÇÜNCÜ KAPI repoda: kapsam kapalıysa `araTahsilat` StateError atar. Ekran kapıyı zaten
  // tutuyor (düğme çizilmiyor), ama sheet açıkken senkron başka bir cihazdan gelen kapanışı
  // indirebilir — o an ekranın bildiği durum bayattır. Mesaj repo'dan geldiği gibi basılır:
  // kullanıcıya "bir şeyler ters gitti" demek, tam olarak NE olduğunu bilirken bilgi saklamaktır.
  try {
    // Gün AÇIK kalır: `araTahsilat` kapanış yazmaz (bkz. repo'daki gerekçe).
    await repo.araTahsilat(
      fromUserId: kuryeId,
      toUserId: alanUserId,
      countedCashKurus: sonuc.sayilan,
      note: sonuc.not.isEmpty ? null : sonuc.not,
    );
  } on StateError catch (e) {
    if (!context.mounted) return false;
    SipToast.goster(context, e.message);
    return true; // ekranı gerçeğe döndür: kapanmış kapsam artık kilitli görünsün
  }
  if (!context.mounted) return false;

  SipToast.goster(context, '$kuryeAdi için ${sipTutar(sonuc.sayilan)} tahsilat kaydedildi');
  return true;
}

/// Bir ara tahsilatı İPTAL eder (kullanıcı kararı 2026-08-13). Kayıt SİLİNMEZ — repo ters
/// işaretli ikinci bir devir satırı yazar (BRIEF kırmızı çizgi #2). Ekran tazelensin mi diye
/// `bool` döner.
///
/// ⚠️ YETKİYİ SORMAZ (bkz. [araTahsilatAl]); GEÇERLİLİĞİ de sormaz. İptalin mümkün olup
/// olmadığını REPO bilir ve orada dört kapı var (kayıt var mı · zaten iptal mi · kendisi iptal
/// kaydı mı · kapanışa bağlı mı) + kapalı kapsam engeli. Burada tekrarlasaydık ikisi bir gün
/// ayrışır ve satır dokunulabilir görünürken eylem patlardı.
Future<bool> araTahsilatIptalEt(
  BuildContext context, {
  required AppDatabase db,
  required AraTahsilatKaydi kayit,
  required String? iptalEdenUserId,
}) async {
  // ONAY ADIMI ZORUNLU: satır kaydırılan bir listenin ortasında duruyor ve kazara dokunuş
  // kalıcı bir düzeltme kaydı yazardı (iptalin iptali yoktur — yeni bir tahsilat girmek gerekir).
  final onay = await araTahsilatIptalOnayi(
    context,
    kuryeAdi: kayit.kuryeAdi,
    tutarKurus: kayit.countedCashKurus,
    occurredAt: kayit.occurredAt,
  );
  if (!onay || !context.mounted) return false;

  // ÜÇÜNCÜ KAPI REPODA (ara tahsilat/kapatma ile aynı desen): kayıt bu arada senkronla bir
  // kapanışa bağlanmış ya da başka bir cihazdan iptal edilmiş olabilir — o an ekranın bildiği
  // durum bayattır. Mesaj repo'dan geldiği gibi basılır: NE olduğunu bilirken "bir şeyler ters
  // gitti" demek bilgi saklamaktır.
  try {
    await CashHandoverRepository(db).araTahsilatIptal(
      handoverId: kayit.id,
      iptalEdenUserId: iptalEdenUserId,
    );
  } on StateError catch (e) {
    if (!context.mounted) return false;
    SipToast.goster(context, e.message);
    return true; // ekranı gerçeğe döndür
  }
  if (!context.mounted) return false;

  SipToast.goster(context, '${sipTutar(kayit.countedCashKurus)} tahsilat iptal edildi');
  return true;
}

/// [bugunuKapat] sonucu: ekran neyi tazelesin.
enum HesapKapatmaSonucu {
  /// Pencere kapatıldı, hiçbir şey yazılmadı.
  vazgecildi,

  /// Repo engelledi (kapsam başka cihazdan kapanmış olabilir); mesaj gösterildi, ekran gerçeğe dönmeli.
  engellendi,

  /// Kapanış yazıldı.
  kapatildi,
}

/// BUGÜNÜN hesabını kapatır: [kuryeId] verilirse o kuryenin hesabı ("Hepsini aldım", D.34),
/// verilmezse gün hesabı. Kasa ekranı ve kurye sayfası AYNI akışı çağırır; para formülü tek yerde.
///
/// ⚠️ YETKİYİ SORMAZ (dosya başındaki ayrım): çağıran K2 kapısını tutar.
Future<HesapKapatmaSonucu> bugunuKapat(
  BuildContext context, {
  required AppDatabase db,
  required GunSonuGorunumu gorunum,
  required String kapsamAdi,
  String? kuryeId,
}) async {
  final scope = kuryeId == null ? ClosingScope.day : ClosingScope.courier;

  // ÜÇ RAKAM DA REPO'DAN GELİR — ekran hiçbirini çıkarmaz, çıkarmamalı da.
  //
  // TARİHÇE (2026-08-06, iki kez ısırdı): önce burada görünüm modelinin "günün nakdi − ara
  // tahsilat" getter'ı kullanılıyordu. O formül GÜN kapsamında doğru, KURYE kapsamında
  // yanlıştı — kurye kapanışı beklenen tutarı kendi mutabakat penceresinden türetiyordu ve
  // ikisini üst üste koymak aynı parayı iki kez düşürüyordu. Sheet'te yazan tutar arşive
  // donan tutardan AYRIŞACAKTI ve kayıtlar append-only olduğu için o fark kalıcı olurdu.
  // Getter o yüzden repo'dan tamamen kaldırıldı; beklenen nakdin tanımı artık tek yerde
  // (`DayClosingRepository.onizle`) yaşıyor ve iki kapsam onu paylaşıyor.
  //
  // Yani buradaki kural sadece üslup değil: bu ekranda para formülü yazmak, sessizce yalan
  // bir arşiv kaydı üretmenin en kısa yoludur.
  // GÜN, YAZMA ANINDA yeniden okunur (`_gun` alanına güvenilmez): ekran akşamdan beri açık
  // durmuş ve gece yarısını geçmiş olabilir. Damga DÜZELTİLMİŞ sunucu saatinden gelir — cihaz
  // saati 40 dk ileriyken 23:40'ta `bugunTr()` yarını verir ve kapanış yanlış güne yazılırdı.
  final gun = await bugunTrDuzeltilmis(db);
  final onizleme = await DayClosingRepository(db)
      .onizle(scope, userId: kuryeId, localDate: gun);
  // Çerçeve satırı YALNIZ kurye kapsamındadır: gün kapsamında sheet de ekran da TAKVİM GÜNÜ
  // konuşur, açıklanacak bir aralık farkı yoktur.
  final not = kuryeId == null
      ? null
      : await cerceveNotu(
          db,
          gorunum,
          kuryeId,
          gun,
          pencereNakit: onizleme.gunNakitKurus,
          pencereTeslim: onizleme.dusulenKurus,
        );
  if (!context.mounted) return HesapKapatmaSonucu.vazgecildi;

  final sonuc = await gunKapatmaSheet(
    context,
    kapsamAdi: kapsamAdi,
    gunHesabi: kuryeId == null,
    beklenen: onizleme.expectedCashKurus,
    tamNakit: onizleme.gunNakitKurus,
    teslimat: onizleme.deliveryCount,
    // ETİKETLER KAPSAMDAN DEĞİL, VERİDEN TÜRER. `kuryeId == null` diye çıkarım yapmıyoruz:
    // düşülen tutarın ne olduğunu repo `dusulenKalem` ile SÖYLÜYOR. Çıkarım yapsaydık, tanım
    // bir daha değiştiğinde (bu vardiyada üç kez değişti) ekran sessizce eski anlamı yazmaya
    // devam ederdi; enum ise yeni bir değer eklendiği an derlemeyi kırar.
    ustEtiket: switch (onizleme.dusulenKalem) {
      // Kurye kapsamında üst satır günün tamamı DEĞİL, o kuryenin PENCERE nakdidir (son
      // kapanışından beri topladığı). Kurye gün içinde bir kez kapatıp yeniden çalışmışsa
      // "Günün nakdi" yazmak yanlış olur — kimlik ancak aynı çerçevede tutar.
      DusulenKalem.teslimEdilen => 'Topladığı nakit',
      DusulenKalem.kuryelerdeKalan => 'Günün nakdi',
    },
    // "Ara tahsilatla alınan" (prototip) EDİLGEN biçimdedir ve bilinçlidir: bu sheet'i kurye de
    // patron da açıyor;
    // edilgen biçim ikisinde de doğru okunuyor ("aldığım"/"verdiğim" ayrımına düşmüyor).
    //
    // GÜN KAPSAMINDA İŞARET KELİMEYİ DE DEĞİŞTİRİR. Düşülen tutar orada kuryelerin O GÜNKÜ NET
    // DEĞİŞİMİDİR ve negatif olabilir: kurye dünden taşıdığı nakdi bugün teslim ettiyse kasaya
    // günün kendi nakdinden FAZLASI girer. "Kuryelerde kalan: + 5.000 ₺" cümlesi o durumda
    // düpedüz yalandır — o para kuryede KALMADI, tam tersine kuryeden GELDİ. İşareti düzeltip
    // kelimeyi bırakmak, bu vardiyanın altı kez ısırdığı hatanın aynısı olurdu: anlamı değişen
    // sayıyı eski kelimesiyle taşımak.
    //
    // KURYE kapsamında böyle bir dal YOK ve olmamalı: teslim ancak AYNI pencerede toplanmış
    // paradan yapılabilir (`_pencere` alttan açıktır), yani orada negatif matematiksel olarak
    // imkânsızdır. Dal açsaydık, hiç oluşamayacak bir hâl için test edilemeyen kopya yazardık.
    ortaEtiket: switch (onizleme.dusulenKalem) {
      DusulenKalem.teslimEdilen => 'Ara tahsilatla alınan',
      DusulenKalem.kuryelerdeKalan => onizleme.dusulenKurus < 0
          ? 'Kuryelerden devir'
          : 'Kuryelerde kalan',
    },
    ortaTutar: onizleme.dusulenKurus,
    // GİDER SATIRI (2026-08-25): beklenen tutar giderden sonraki paradır ve döküm bunu
    // yazmazsa bayi sebepsiz küçülmüş bir rakam görür. Sıfırken satır hiç çizilmez.
    giderTutar: onizleme.giderKurus,
    giderEtiket: kuryeId == null ? 'Gider (kasadan çıktı)' : 'Saha gideri',
    cerceveNotu: not,
    // TAZELİK HER İKİ KAPSAMA DA geçilir (lead kararı 2026-08-06): kurye kendi telefonundan
    // da ara tahsilat teslim edebildiği için "günü kapatan cihaz zaten tahsilatı alan
    // cihazdır" varsayımı tutmuyor — risk simetrik. Gürültü ayarı sheet'in içinde: gün
    // kapsamında şerit yalnız BAYATKEN çizilir.
    senkron: gorunum.senkron,
  );
  if (sonuc == null || !context.mounted) return HesapKapatmaSonucu.vazgecildi;

  // Kapanış rakamları burada YENİDEN hesaplanmaz: repo submit anında kendi önizlemesini
  // çağırır, böylece arşive donan tutar ekranın gösterdiğiyle aynı koddan çıkar.
  // Fark ≠ 0 kapatmayı ENGELLEMEZ (BRIEF: eksik para görünür kalmalı) — kanıt olarak yazılır.
  //
  // ÜÇÜNCÜ KAPI REPODA (ara tahsilattaki desenin aynısı): kapanmış kapsam `StateError` atar.
  // Ekran düğmeyi zaten kapatıyor, ama sheet AÇIKKEN senkron başka bir cihazdan gelen kapanışı
  // indirebilir — o an ekranın bildiği durum bayattır. Yakalamasaydık kullanıcı, sayımını
  // girip "Kapat"a bastıktan sonra hiçbir açıklama görmeden çöken bir ekranla kalırdı. Mesaj
  // repo'dan geldiği gibi basılır: NE olduğunu bilirken "bir şeyler ters gitti" demek bilgi
  // saklamaktır.
  try {
    await DayClosingRepository(db).kapat(
      scope: scope,
      userId: kuryeId,
      countedCashKurus: sonuc.sayilan,
      note: sonuc.not.isEmpty ? null : sonuc.not,
      alsoHandover: kuryeId != null,
      localDate: gun,
    );
  } on StateError catch (e) {
    if (context.mounted) SipToast.goster(context, e.message);
    return HesapKapatmaSonucu.engellendi;
  }
  if (!context.mounted) return HesapKapatmaSonucu.kapatildi;

  SipToast.goster(
    context,
    kuryeId == null ? 'Gün kapatıldı ve arşivlendi' : '$kapsamAdi hesabı kapatıldı ve arşivlendi',
  );
  return HesapKapatmaSonucu.kapatildi;
}
