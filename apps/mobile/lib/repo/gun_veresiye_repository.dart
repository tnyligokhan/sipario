// GÜNÜN VERESİYELERİ — "bugün ne kadar borç yazdım" sorusunun read-model'i.
//
// ══ NEDEN AYRI BİR OKUMA GEREKTİ (saha isteği 2026-08-18) ═══════════════════════════════════
// Gün özetinde "Açık Veresiye" kartı vardı ama o kart ANLIK BAKİYELERİ gösterir
// (`customers.balance_kurus`): aylardır birikmiş borcun toplamı. Bugün yazılan veresiye orada
// diğer her şeyin içinde erir — bayi "bugün kaç lira veresiye verdim" sorusunu SORAMAZ, çünkü
// 48.000 ₺'lik toplamın hangi kısmının bugüne ait olduğunu hiçbir ekran söylemiyordu.
//
// ══ NEDEN "GÜNÜN DEBIT'LERİ" DEĞİL ════════════════════════════════════════════════════════
// ⚠️ Bu, en kolay yanlış cevaptır. `OrderRepository.deliver` HER TESLİMDE tutarın TAMAMI kadar
// `debit` yazar — nakit teslimde bile. Borç, hemen ardından gelen `payment` satırıyla kapanır.
// Yani günün `debit` toplamı ciroya eşittir, veresiyeye değil; o rakamı "veresiye" diye
// göstermek nakit satışları da borç saymak olurdu.
//
// DOĞRU CEVAP SİPARİŞ BAZINDA NETTİR: bir siparişin o güne düşen hareketleri toplanır
// (`debit` + `payment` + `discount`) ve kalan POZİTİF fark o siparişin veresiyesidir. Kısmi
// ödeme kendiliğinden doğru çıkar: 200 ₺'lik siparişin 120'si alınmışsa veresiye 80'dir.
//
// ⚠️ NET **SİPARİŞ BAZINDA** ALINIR, GÜN GENELİNDE DEĞİL. Gün geneli tek bir toplam alınsaydı
// bir müşterinin fazla ödemesi (eski borcunu da kapatması) başka bir siparişin veresiyesini
// SESSİZCE gizlerdi — iki ayrı olay birbirini götürür, liste ile toplam ayrışırdı. Bu depoda
// `gunSonuBildirimVerisi` tam olarak öyle hesaplıyordu ve negatife düşmesin diye sonucu sıfıra
// kırpıyordu; kırpma, sorunun kendisini değil belirtisini örtüyordu.
//
// GEÇMİŞ SİPARİŞİN BUGÜNKÜ TAHSİLATI BU LİSTEYE GİRMEZ ve girmemelidir: o siparişin `debit`i
// bugüne düşmediği için grubun neti negatif çıkar ve grup elenir. Yani bugün kapanan eski bir
// borç, "bugün yazılmış veresiye"yi azaltamaz — iki farklı gündür.
//
// ══ AYNI GÜN MAHSUBU (saha bulgusu 2026-12-23) ════════════════════════════════════════════
// Müşteri ekranından alınan tahsilat (`LedgerRepository.tahsilat`) SİPARİŞE BAĞLANMAZ: müşteri
// "borcuma vereyim" der, kalem ayırmaz. Gruplama sipariş kimliğiyle yapıldığı için o ödeme kendi
// grubunda kalıyordu ve aynı gün veresiye teslim edilip akşam tahsil edilen sipariş gün sonunda
// HÂLÂ veresiye görünüyordu — müşterinin bakiyesi doğru, gün sonu yanlış.
//
// Çözüm [GunlukVeresiyeHesabi]: siparişsiz bir ödeme/alacak, AYNI MÜŞTERİNİN o gün KENDİNDEN
// ÖNCE doğmuş SİPARİŞ veresiyesine (en eskisinden başlayarak) mahsup edilir. Dört sınır
// bilinçlidir:
//  • Yalnız sipariş veresiyesi — elle yazılmış borç satış değildir, ona ödeme borç tahsilatıdır.
//  • Müşteri dışına taşmaz — bir müşterinin ödemesi başkasının borcunu gizleyemez (yukarıdaki
//    gün geneli netleme hatası tekrar etmez).
//  • Zaman sırası korunur — sabah eski borca verilen para akşamki veresiyeyi kapatmaz.
//  • Artan kısım eski borç tahsilatı olarak kalır; mahsup edilen kısım [GunlukVeresiyeHesabi.emilen]
//    ile kasa dökümünde bugünün satışına sayılır (aynı para iki yerde görünmez).
//
// TERS KAYIT, TERS ÇEVİRDİĞİ SATIRIN GRUBUNA GİRER: iptal edilen bir tahsilatın `correction`ı
// kendi başına pozitif bir grup olsaydı listeye "veresiye" diye düşerdi.

import 'package:drift/drift.dart';

import '../data/app_database.dart';
import '../data/tr_gun.dart';
import 'islem_sahibi.dart';

/// Bugün yazılmış TEK bir veresiye kalemi.
class VeresiyeSatiri {
  const VeresiyeSatiri({
    required this.musteriAd,
    required this.kurus,
    required this.occurredAt,
    this.adres,
    this.orderId,
    this.elle = false,
  });

  final String musteriAd;

  /// Müşterinin birincil adresi; yoksa null.
  final String? adres;

  /// Bugün borçta KALAN tutar (pozitif kuruş) — kısmi ödemede yalnız ödenmeyen kısım.
  final int kurus;

  /// Grubun EN GEÇ hareketinin anı (UTC ISO) — sıralama ve saat gösterimi bundan.
  final String occurredAt;

  /// Bağlı sipariş; elle borç girişinde null.
  final String? orderId;

  /// Siparişten değil ELLE yazılmış borç (`LedgerRepository.borcEkle`).
  ///
  /// Ayırt edilir çünkü ikisi farklı sorulara cevaptır: sipariş veresiyesi "sattım, parasını
  /// almadım", elle borç "defteri düzelttim / eski hesabı taşıdım". Aynı rozetle göstermek,
  /// düzeltmeleri satış sanmaya yol açardı.
  final bool elle;
}

/// Bir siparişin (ya da elle girişin) günlük net borç hesabı — SAF, doğrudan testlenir.
///
/// Ekranın ve toplamın AYNI koddan çıkması için ayrı bir sınıf: gruplama kuralı iki yerde
/// yazılsaydı liste ile başlıktaki rakam ayrışırdı (bu depoda gün sonu tanımında üç kez oldu).
class VeresiyeGrubu {
  VeresiyeGrubu({required this.anahtar, required this.orderId, required this.customerId});

  /// Gruplama anahtarı: sipariş kimliği ya da elle girişin kendi kayıt kimliği.
  final String anahtar;
  final String? orderId;
  final String? customerId;

  int net = 0;
  String enGecOccurredAt = '';

  /// Grubun EN ERKEN hareketinin anı — aynı gün mahsubunda "borç ödemeden önce mi doğdu" sorusu.
  String ilkOccurredAt = '';
  bool elleGiris = false;

  void ekle(LedgerEntry e) {
    net += e.amountKurus;
    if (e.occurredAt.compareTo(enGecOccurredAt) > 0) enGecOccurredAt = e.occurredAt;
    if (ilkOccurredAt.isEmpty || e.occurredAt.compareTo(ilkOccurredAt) < 0) {
      ilkOccurredAt = e.occurredAt;
    }
  }

  /// Bu grup bugün bir veresiye bıraktı mı?
  bool get veresiyeVar => net > 0;
}

/// Günün veresiye hesabı — gruplama + aynı gün mahsubu. SAF, doğrudan testlenir.
///
/// [kayitlar] YALNIZ o güne düşen defter satırları olmalı. [gecersizSiparisler] iptal edilmiş ya
/// da silinmiş siparişlerdir: grupları veresiye üretmez ve mahsup ALMAZ (iptal edilen siparişe
/// ödeme düşülseydi gerçek bir veresiye kapanmış görünürdü).
///
/// `credit` (elle alacak/indirim) de nette sayılır: borcu azaltan her hareket aynı gün içinde
/// yazıldıysa o borcu gerçekten azaltmıştır. Dışarıda bırakmak, aynı gün düzeltilmiş bir hatayı
/// hâlâ borç göstermek olurdu.
class GunlukVeresiyeHesabi {
  GunlukVeresiyeHesabi(List<LedgerEntry> kayitlar, {Set<String> gecersizSiparisler = const {}}) {
    _grupla(kayitlar, gecersizSiparisler);
    _mahsupEt();
  }

  final Map<String, VeresiyeGrubu> _gruplar = {};
  final Set<String> _gecersizAnahtarlar = {};
  final Map<String, int> _emilen = {};

  /// Bugün veresiye bırakan gruplar (mahsuptan SONRA net > 0).
  List<VeresiyeGrubu> get gruplar => [
    for (final g in _gruplar.values)
      if (g.veresiyeVar && !_gecersizAnahtarlar.contains(g.anahtar)) g,
  ];

  /// Siparişsiz bir ödemenin (ya da alacağın) aynı gün veresiyesine mahsup edilen kısmı
  /// (pozitif kuruş). Ters kayıt satırları ve siparişe bağlı ödemeler için 0.
  int emilen(String entryId) => _emilen[entryId] ?? 0;

  void _grupla(List<LedgerEntry> kayitlar, Set<String> gecersiz) {
    // Ters kayıt anahtarını ters çevirdiği satırdan devralır. SIRAYA GÜVENİLMEZ: iki satır aynı
    // milisaniyede yazılabilir ve uuid7 aynı ms içinde sırasızdır — anahtar zincirden çözülür.
    final kimlikle = {for (final e in kayitlar) e.id: e};
    String anahtarBul(LedgerEntry e, [int derinlik = 0]) {
      if (e.relatedOrderId != null) return e.relatedOrderId!;
      final kaynak = kimlikle[e.reversesEntryId];
      if (kaynak == null || derinlik > 8) return e.id;
      return anahtarBul(kaynak, derinlik + 1);
    }

    for (final e in kayitlar) {
      // ⚠️ GİDER BURAYA GİREMEZ (2026-08-25) ve bu satır bir savunma değil, ZORUNLULUKTUR: gider
      // satırının müşterisi de siparişi de YOKTUR ve tutarı POZİTİFTİR — yani aşağıdaki gruplama
      // onu kendi başına bir gruba koyar, `net > 0` çıkar ve akşam benzin parası bayiye
      // "Müşterisiz kayıt · bugün yazılan veresiye" diye görünürdü. Kasadan çıkan para bir alacak
      // değildir; tipin kendisi elenir, tutarın işareti bunu yakalayamaz. Gider onayı da öyle.
      if (e.entryType == 'expense' || e.entryType == 'expense_approval') continue;
      final anahtar = anahtarBul(e);
      // Ters kayıt siparişe bağlı bir tahsilatı çeviriyorsa grubun siparişi odur.
      final orderId =
          e.relatedOrderId ?? (anahtar != e.id && !kimlikle.containsKey(anahtar) ? anahtar : null);
      final grup = _gruplar.putIfAbsent(
        anahtar,
        () => VeresiyeGrubu(anahtar: anahtar, orderId: orderId, customerId: e.customerId),
      );
      if (orderId != null && gecersiz.contains(orderId)) _gecersizAnahtarlar.add(anahtar);
      // Siparişsiz kayıt tek başına bir gruptur ve yalnız `debit` ise anlamlıdır: siparişsiz bir
      // `payment` (borç tahsilatı) kendi grubunda negatif net verir, mahsuptan artanı elenir.
      if (orderId == null && e.entryType == 'debit' && anahtar == e.id) grup.elleGiris = true;
      grup.ekle(e);
    }
  }

  void _mahsupEt() {
    final odemeler = [
      for (final g in _gruplar.values)
        if (g.orderId == null && g.net < 0 && g.customerId != null) g,
    ]..sort((a, b) => a.ilkOccurredAt.compareTo(b.ilkOccurredAt));
    for (final o in odemeler) {
      final borclar = [
        for (final g in _gruplar.values)
          // YALNIZ SİPARİŞ VERESİYESİ: elle yazılmış borç bir satış değil, taşınan/düzeltilen
          // hesaptır — ona yapılan ödeme "bugünün satışı" sayılamaz, borç tahsilatı kalır.
          if (g.customerId == o.customerId &&
              g.orderId != null &&
              g.net > 0 &&
              !_gecersizAnahtarlar.contains(g.anahtar) &&
              g.ilkOccurredAt.compareTo(o.ilkOccurredAt) <= 0)
            g,
      ]..sort((a, b) => a.ilkOccurredAt.compareTo(b.ilkOccurredAt));
      for (final b in borclar) {
        if (o.net >= 0) break;
        final pay = b.net < -o.net ? b.net : -o.net;
        b.net -= pay;
        o.net += pay;
        _emilen[o.anahtar] = (_emilen[o.anahtar] ?? 0) + pay;
      }
    }
  }
}

/// Günün veresiye gruplarını döner — [GunlukVeresiyeHesabi.gruplar]ın kısayolu.
List<VeresiyeGrubu> veresiyeGruplari(
  List<LedgerEntry> kayitlar, {
  Set<String> gecersizSiparisler = const {},
}) => GunlukVeresiyeHesabi(kayitlar, gecersizSiparisler: gecersizSiparisler).gruplar;

/// Günün veresiye okumaları. Hiçbir tabloya YAZMAZ.
class GunVeresiyeRepository {
  GunVeresiyeRepository(this.db);
  final AppDatabase db;

  /// [localDate] gününde yazılan veresiyeler, EN YENİ ÜSTTE.
  ///
  /// [userId] verilirse kapsam daralır ve KAPSAM İKİ KAYNAKTAN çözülür, çünkü iki kayıt tipi
  /// atfını farklı yerde taşır: sipariş veresiyesinin sahibi siparişi TESLİM EDEN kişidir
  /// ([siparisSahibi] — `delivered_by_user_id`, yoksa eski kayıtlarda atama), elle borç
  /// girişinin sahibi ise onu YAZAN kişidir (`collected_by_user_id`). Tek alana bakılsaydı
  /// kurye kapsamında sipariş veresiyeleri toptan kaybolurdu.
  ///
  /// ⚠️ ESKİDEN SİPARİŞ VERESİYESİNİN SAHİBİ "ATANAN KURYE"YDİ (2026-08-20'de düzeltildi).
  /// Saha bulgusu: 1.200 ₺lik sipariş Ali'ye aktarıldı, patron siparişi kendisi teslim edip
  /// veresiye işaretledi — borç ALİ'nin hesabında göründü. Atama bir niyettir; borcu doğuran
  /// olay teslimdir ve onu kim yaptıysa borç onundur.
  Future<List<VeresiyeSatiri>> gununVeresiyeleri(
    DateTime localDate, {
    String? userId,
    String? haric,
  }) async {
    final p = gunPenceresi(localDate);
    final hepsi = await (db.select(
      db.ledgerEntries,
    )..where((t) => t.occurredAt.isBetweenValues(p.alt, p.ust))).get();
    final gunun = hepsi.where((e) => ayniTrGunIso(e.occurredAt, localDate)).toList();
    if (gunun.isEmpty) return const [];

    final siparisIdler = {
      for (final e in gunun)
        if (e.relatedOrderId != null) e.relatedOrderId!,
    };
    final siparisler = siparisIdler.isEmpty
        ? const <Order>[]
        : await (db.select(db.orders)..where((t) => t.id.isIn(siparisIdler))).get();
    final sahip = {
      for (final o in siparisler)
        o.id: siparisSahibi(
          deliveredByUserId: o.deliveredByUserId,
          assignedUserId: o.assignedUserId,
        ),
    };
    // İPTAL EDİLEN SİPARİŞ ELENİR: iptalde borç ters kayıtla kapanmıyorsa bile o sipariş
    // teslim edilmemiştir ve veresiye üretmez. `deleted_at` dolu olan da aynı sebeple düşer.
    final gecerli = {
      for (final o in siparisler)
        if (o.deletedAt == null && o.status != 'cancelled') o.id,
    };
    final gruplar = veresiyeGruplari(
      gunun,
      // Bulunamayan sipariş de geçersizdir: kaydı yokken veresiyesi de mahsubu da olmaz.
      gecersizSiparisler: siparisIdler.difference(gecerli),
    );
    if (gruplar.isEmpty) return const [];

    // Elle girişlerin atfı kayıttan gelir; sipariş grubunun atfı siparişten.
    final elleAtif = {for (final e in gunun) e.id: e.collectedByUserId};

    final secilen = <VeresiyeGrubu>[];
    for (final g in gruplar) {
      if (g.orderId != null && !gecerli.contains(g.orderId)) continue;
      if (userId != null || haric != null) {
        final grupSahibi = g.orderId != null ? sahip[g.orderId] : elleAtif[g.anahtar];
        if (!kapsamaDusuyor(grupSahibi, userId: userId, haric: haric)) continue;
      }
      secilen.add(g);
    }
    if (secilen.isEmpty) return const [];

    final musteriIdler = {
      for (final g in secilen)
        if (g.customerId != null) g.customerId!,
    };
    final musteriler = musteriIdler.isEmpty
        ? const <Customer>[]
        : await (db.select(db.customers)..where((t) => t.id.isIn(musteriIdler))).get();
    final adresler = musteriIdler.isEmpty
        ? const <CustomerAddressesData>[]
        : await (db.select(db.customerAddresses)
                ..where((t) => t.customerId.isIn(musteriIdler))
                ..where((t) => t.deletedAt.isNull()))
              .get();

    final adMap = {for (final m in musteriler) m.id: m.name};
    final adresMap = <String, String>{};
    for (final a in adresler) {
      if (a.isPrimary || !adresMap.containsKey(a.customerId)) {
        adresMap[a.customerId] = a.addressText;
      }
    }

    final satirlar = [
      for (final g in secilen)
        VeresiyeSatiri(
          // ⚠️ MÜŞTERİSİZ VERESİYE OLMAZ ama savunma bırakılıyor: müşterisiz tezgâh satışı
          // veresiye kalamaz (borcu kime yazacağız?). Yine de böyle bir kayıt görülürse
          // listede GÖRÜNSÜN — sessizce elemek, bir veri hatasını gizlemek olurdu.
          musteriAd: g.customerId == null ? 'Müşterisiz kayıt' : (adMap[g.customerId] ?? 'Müşteri'),
          adres: g.customerId == null ? null : adresMap[g.customerId],
          kurus: g.net,
          occurredAt: g.enGecOccurredAt,
          orderId: g.orderId,
          elle: g.elleGiris,
        ),
    ];
    satirlar.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return satirlar;
  }

  /// [musteriIdler] müşterilerinin [localDate] günündeki AYNI GÜN MAHSUPLARI: siparişsiz ödeme
  /// kimliği → o günün veresiyesine düşülen kuruş. Kasa dökümü bu sayıyla bir tahsilatı "bugünün
  /// satışı" ve "eski borç" kısımlarına ayırır; veresiye listesiyle AYNI hesaptan çıkar.
  Future<Map<String, int>> gunIciMahsuplar(DateTime localDate, Set<String> musteriIdler) async {
    if (musteriIdler.isEmpty) return const {};
    final p = gunPenceresi(localDate);
    final hepsi =
        await (db.select(db.ledgerEntries)
              ..where((t) => t.customerId.isIn(musteriIdler))
              ..where((t) => t.occurredAt.isBetweenValues(p.alt, p.ust)))
            .get();
    final gunun = hepsi.where((e) => ayniTrGunIso(e.occurredAt, localDate)).toList();
    final siparisIdler = {
      for (final e in gunun)
        if (e.relatedOrderId != null) e.relatedOrderId!,
    };
    final siparisler = siparisIdler.isEmpty
        ? const <Order>[]
        : await (db.select(db.orders)..where((t) => t.id.isIn(siparisIdler))).get();
    final gecerli = {
      for (final o in siparisler)
        if (o.deletedAt == null && o.status != 'cancelled') o.id,
    };
    final hesap = GunlukVeresiyeHesabi(gunun, gecersizSiparisler: siparisIdler.difference(gecerli));
    return {
      for (final e in gunun)
        if (hesap.emilen(e.id) > 0) e.id: hesap.emilen(e.id),
    };
  }

  /// Günün veresiye TOPLAMI (pozitif kuruş). [gununVeresiyeleri] ile AYNI koddan çıkar —
  /// liste ile başlıktaki rakam ayrışamaz.
  Future<int> toplam(DateTime localDate, {String? userId, String? haric}) async {
    final satirlar = await gununVeresiyeleri(localDate, userId: userId, haric: haric);
    return satirlar.fold<int>(0, (s, v) => s + v.kurus);
  }
}
