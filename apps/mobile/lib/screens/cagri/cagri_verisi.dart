// ÇAĞRI GEÇMİŞİNİN VERİSİ — `call_logs` sorguları ve bugünün özeti.
//
// Ekran (`cagri_gunlugu.dart`) yalnız [AramaKaydi] ve [CagriGunuOzeti] tanır; sorgunun
// ayrıntısı burada durur. `cagri_gunlugu.dart` bu dosyayı dışa aktarır, eski içe aktarma
// yolları (`show aramaKayitlariAkisi`, `show sonAramaAkisi`) aynen çalışır.
//
// İKİ KURAL SORGUDA, EKRANDA DEĞİL:
//  1. MUAF NUMARA listeye girmez. Muaf numara (eş, tedarikçi) çağrı kartını zaten susturur;
//     geçmişte görünmesi "Geri aranmayı bekliyor" listesini kendi eşinin cevapsızıyla doldururdu.
//     Süzme `limit` ile birlikte sorguda yapılır, yoksa son 50 kaydın bir kısmı ekranda
//     kaybolur ve liste sessizce kısalırdı.
//  2. GERİ ARAMA türetilir: cevapsız çağrıdan SONRA aynı numarayla kurulan ilk temas (giden
//     arama ya da açılan gelen arama). Ayrı bir alan yazılmaz; iki telefondan gelen kayıtlar
//     senkronla birleştiğinde de doğru kalır. Alt sorgu `idx_call_logs_last10` ile çözülür.

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import 'cagri_model.dart';

/// Çağrı geçmişi süzgeci (prototip: Tümü / Cevapsız / Kayıtsız).
enum CagriSuzgeci { tumu, cevapsiz, kayitsiz }

/// Depoda cevapsız çağrıyı anlatan yön değerleri ([aramaTipiCoz] ile aynı tanım).
const _cevapsizYonler = ['missed', 'cevapsiz'];

/// Süzgeçte listelenecek kullanıcılar — aynadaki AKTİF kayıtlar, ada göre.
///
/// `users` sunucu kaynaklı bir önbellektir; pasife alınmış kişi süzgeçte durmaz ama onun ESKİ
/// çağrıları listede kalmaya devam eder (kayıt silinmez). Bu bilinçli: geçmiş, kadro
/// değiştiğinde yeniden yazılmaz.
Stream<List<User>> watchAktifKullanicilar(AppDatabase db) => (db.select(db.users)
      ..where((u) => u.status.equals('active'))
      ..orderBy([(u) => OrderingTerm.asc(u.name)]))
    .watch();

/// `call_logs` + `customers` + `users` sol birleşimi → ekranın modeli. Yeni çağrı üstte.
///
/// Müşteri adı JOIN'den gelir: çağrı kaydı yalnız `customer_id` tutar, ad zamanla değişebilir
/// ve listede GÜNCEL ad görünmelidir.
///
/// [kullaniciId] verilirse YALNIZ o kullanıcının çağrıları (patron "şu kuryenin aramaları" diye
/// bakabilmeli). [suzgec] cevapsız ya da kayıtsız çağrılara daraltır. [sonrasiIso] verilirse
/// yalnız o andan sonraki çağrılar (bugünün özeti). Hepsi sorguda: listeyi çekip Dart tarafında
/// elemek `limit` ile birleşince sessizce yanlış olurdu.
Stream<List<AramaKaydi>> aramaKayitlariAkisi(
  AppDatabase db, {
  int limit = 50,
  String? kullaniciId,
  CagriSuzgeci suzgec = CagriSuzgeci.tumu,
  String? sonrasiIso,
}) {
  final g = db.alias(db.callLogs, 'g');
  final geriArama = subqueryExpression<String>(
    db.selectOnly(g)
      ..addColumns([g.occurredAt.min()])
      ..where(g.phoneLast10.equalsExp(db.callLogs.phoneLast10) &
          g.occurredAt.isBiggerThan(db.callLogs.occurredAt) &
          g.direction.isNotIn(_cevapsizYonler) &
          g.deletedAt.isNull()),
  );
  final muaf = db.selectOnly(db.exemptNumbers)
    ..addColumns([db.exemptNumbers.id])
    ..where(db.exemptNumbers.phoneLast10.equalsExp(db.callLogs.phoneLast10) &
        db.exemptNumbers.deletedAt.isNull());

  final sorgu = db.select(db.callLogs).join([
    leftOuterJoin(db.customers, db.customers.id.equalsExp(db.callLogs.customerId)),
    // Çağrıyı karşılayan kullanıcının ADI buradan gelir; kayıt yalnız kimliği tutar.
    leftOuterJoin(db.users, db.users.id.equalsExp(db.callLogs.userId)),
  ])
    ..addColumns([geriArama])
    ..where(db.callLogs.deletedAt.isNull() & notExistsQuery(muaf))
    ..orderBy([OrderingTerm.desc(db.callLogs.occurredAt)])
    ..limit(limit);

  if (kullaniciId != null) sorgu.where(db.callLogs.userId.equals(kullaniciId));
  if (sonrasiIso != null) sorgu.where(db.callLogs.occurredAt.isBiggerOrEqualValue(sonrasiIso));
  switch (suzgec) {
    case CagriSuzgeci.tumu:
      break;
    case CagriSuzgeci.cevapsiz:
      sorgu.where(db.callLogs.direction.isIn(_cevapsizYonler));
    case CagriSuzgeci.kayitsiz:
      sorgu.where(db.callLogs.customerId.isNull());
  }

  return sorgu.watch().map((satirlar) {
    final simdi = DateTime.now();
    return [
      for (final s in satirlar)
        aramaKaydinaCevir(
          s.readTable(db.callLogs),
          s.readTableOrNull(db.customers),
          kullanici: s.readTableOrNull(db.users),
          geriAramaIso: s.read(geriArama),
          simdi: simdi,
        ),
    ];
  });
}

/// Ana ekrandaki "Son Arama" kutusunun verisi — yalnız EN SON arama, kayıt yoksa `null`.
Stream<AramaKaydi?> sonAramaAkisi(AppDatabase db) =>
    aramaKayitlariAkisi(db, limit: 1).map((liste) => liste.isEmpty ? null : liste.first);

/// Tek satırın çevrimi. Sonucu yazılmamış kayıtsız çağrıda "Kayıtsız numara" notu gösterilir.
AramaKaydi aramaKaydinaCevir(
  CallLog c,
  Customer? musteri, {
  User? kullanici,
  String? geriAramaIso,
  DateTime? simdi,
}) {
  final tip = aramaTipiCoz(c.direction);
  final zaman = DateTime.tryParse(c.occurredAt)?.toLocal();
  return AramaKaydi(
    id: c.id,
    numara: c.phoneE164,
    saat: cagriSaatMetni(DateTime.tryParse(c.occurredAt), simdi: simdi),
    tip: tip,
    musteriId: musteri?.id,
    ad: musteri?.name,
    sonuc: c.outcome ?? (musteri == null ? 'Kayıtsız numara' : null),
    kullaniciId: c.userId,
    // Ad AYNADAN çözülür; kullanıcı silinmişse ya da ayna henüz inmemişse null kalır ve ekran
    // ham UUID basmaz.
    kullaniciAdi: kullanici?.name,
    zaman: zaman,
    siparisVar: c.relatedOrderId != null,
    geriAramaZamani: tip == AramaTipi.cevapsiz && geriAramaIso != null
        ? DateTime.tryParse(geriAramaIso)?.toLocal()
        : null,
  );
}

/// Bugünün çağrı özeti (prototip üst şeridi: Gelen, Cevapsız, Siparişe dönen).
class CagriGunuOzeti {
  const CagriGunuOzeti(this.aramalar);

  /// Bugünkü bütün çağrılar, yeni üstte.
  final List<AramaKaydi> aramalar;

  Iterable<AramaKaydi> get _gelenler => aramalar.where((a) => a.tip != AramaTipi.giden);

  /// Gelen çağrı sayısı; cevapsızlar dahil (dükkânı arayan herkes).
  int get gelen => _gelenler.length;

  int get cevapsiz => aramalar.where((a) => a.tip == AramaTipi.cevapsiz).length;

  /// Cevapsız kalıp sonrasında hiç temas kurulmamış çağrılar.
  List<AramaKaydi> get bekleyenler => [
        for (final a in aramalar)
          if (a.geriAranmayiBekliyor) a,
      ];

  /// Gelen aramaların yüzde kaçından sipariş doğdu (tam sayı).
  int get siparisYuzdesi {
    final n = gelen;
    if (n == 0) return 0;
    return (_gelenler.where((a) => a.siparisVar).length * 100 / n).round();
  }
}

/// Bugünün çağrı özeti. Gün sınırı sunucu saatiyle düzeltilmiş Türkiye günüdür (kayıtlar da
/// o saatle yazılır). Bir günde 500 çağrıyı aşan bayi yok; tavan sorgunun sınırsız
/// büyümesini önler.
Stream<CagriGunuOzeti> watchCagriGunuOzeti(AppDatabase db) async* {
  final gun = await bugunTrDuzeltilmis(db);
  yield* aramaKayitlariAkisi(
    db,
    limit: 500,
    sonrasiIso: trGunBasiUtc(gun).toIso8601String(),
  ).map(CagriGunuOzeti.new);
}
