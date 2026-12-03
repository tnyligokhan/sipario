// BUGÜN ÖZETİ — Bugün ekranının okuma modeli (prototip `HomeScreen`).
//
// Bento kutuları, gider şeridi, kurye çubukları, cevapsız arama satırı ve aktif sipariş şeridi
// tek bir modelden çizilir. Hepsi YEREL veridir, çevrimdışı çalışır. İlgili tablolardan biri
// değişince model baştan hesaplanır (kasa hesabı repo fonksiyonlarından geldiği için tek SQL
// değildir; gün özetiyle AYNI fonksiyonlar kullanılır, paralel hesap yazılmaz).
//
// CİRO TANIMI (ENVANTER D.10): seçilen günde teslim edilen siparişlerin tutarı eksi kapıda
// iskonto; veresiye dahil, iptal hariç. Tahsilattan ayrı bir metriktir.
//
// GECİKME: açık siparişin üstünden 45 dakika geçtiyse gecikmededir (prototip sabiti, ayar yok).
// Sayım ekranda, o anki saatle yapılır ([BugunOzeti.gecikmede]); model zaman damgası taşır.

import 'dart:async';

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../../repo/cash_handover_repository.dart';
import '../../repo/day_closing_repository.dart';
import '../../repo/day_end_repository.dart';
import 'ana_ozet.dart' show trGunSiniri;

/// Gecikme eşiği.
const Duration kGecikmeEsigi = Duration(minutes: 45);

class BugunSiparis {
  const BugunSiparis({
    required this.id,
    required this.occurredAt,
    required this.musteriAd,
    required this.tutarKurus,
    this.kod,
    this.musteriId,
    this.musteriKodu,
    this.kuryeId,
    this.kuryeAd,
    this.kalemOzeti = '',
  });

  final String id;
  final DateTime occurredAt;
  final String musteriAd;
  final int tutarKurus;
  final int? kod;
  final String? musteriId;
  final int? musteriKodu;
  final String? kuryeId;
  final String? kuryeAd;
  final String kalemOzeti;

  bool gecikmis(DateTime simdi) => simdi.difference(occurredAt) >= kGecikmeEsigi;
}

class BugunKurye {
  const BugunKurye({required this.id, required this.ad, required this.teslim, required this.acik});

  final String id;
  final String ad;
  final int teslim;
  final int acik;
}

class BugunOzeti {
  const BugunOzeti({
    this.acik = const [],
    this.kasaNakitKurus = 0,
    this.kuryelerdeKurus = 0,
    this.ciroKurus = 0,
    this.teslimSayisi = 0,
    this.dunCiroKurus,
    this.alacakKurus = 0,
    this.borcluSayisi = 0,
    this.bugunAlinanKurus = 0,
    this.giderSayisi = 0,
    this.giderKurus = 0,
    this.kuryeler = const [],
    this.geriAranacak = 0,
    this.gunKapandi,
    this.siparisKoduMusteri = false,
  });

  /// Açık siparişler, EN ESKİ ÖNCE.
  final List<BugunSiparis> acik;
  final int kasaNakitKurus;
  final int kuryelerdeKurus;
  final int ciroKurus;
  final int teslimSayisi;

  /// Dünün cirosu; dün hiç teslim yoksa null (ilk gün "dün" yazılmaz).
  final int? dunCiroKurus;
  final int alacakKurus;
  final int borcluSayisi;

  /// Bugün eski borçtan alınan tahsilat.
  final int bugunAlinanKurus;
  final int giderSayisi;
  final int giderKurus;
  final List<BugunKurye> kuryeler;
  final int geriAranacak;

  /// Gün kapandıysa kapanış saati ("18:30"), değilse null.
  final String? gunKapandi;

  /// Kartta sipariş kodu yerine müşteri numarası mı yazılsın (Ayarlar › sipariş kodu).
  final bool siparisKoduMusteri;

  int get acikToplamKurus => acik.fold(0, (s, o) => s + o.tutarKurus);
  int get kuryesiz => acik.where((o) => o.kuryeId == null).length;
  int gecikmede(DateTime simdi) => acik.where((o) => o.gecikmis(simdi)).length;
  BugunSiparis? get enUzunBekleyen => acik.isEmpty ? null : acik.first;
}

/// [assignedTo] verilirse açık siparişler yalnız o kişiye atananlardır (kurye kapsamı).
Stream<BugunOzeti> watchBugunOzeti(AppDatabase db, {String? assignedTo}) {
  late final StreamController<BugunOzeti> kanal;
  StreamSubscription<Set<TableUpdate>>? abone;
  var hesaplaniyor = false;
  var tekrar = false;

  Future<void> hesapla() async {
    if (hesaplaniyor) {
      tekrar = true;
      return;
    }
    hesaplaniyor = true;
    try {
      do {
        tekrar = false;
        final o = await _hesapla(db, assignedTo: assignedTo);
        if (!kanal.isClosed) kanal.add(o);
      } while (tekrar);
    } catch (e, s) {
      if (!kanal.isClosed) kanal.addError(e, s);
    } finally {
      hesaplaniyor = false;
    }
  }

  kanal = StreamController<BugunOzeti>(
    onListen: () {
      unawaited(hesapla());
      abone = db
          .tableUpdates(TableUpdateQuery.onAllTables([
            db.orders,
            db.orderLines,
            db.ledgerEntries,
            db.customers,
            db.users,
            db.callLogs,
            db.cashHandovers,
            db.dayClosings,
            db.tenantSettings,
          ]))
          .listen((_) => unawaited(hesapla()));
    },
    onCancel: () async {
      await abone?.cancel();
      abone = null;
    },
  );
  return kanal.stream;
}

Future<BugunOzeti> _hesapla(AppDatabase db, {String? assignedTo}) async {
  final gun = await bugunTrDuzeltilmis(db);
  final dun = gun.subtract(const Duration(days: 1));
  final b = trGunSiniri(gun);
  final d = trGunSiniri(dun);
  final kurye = assignedTo == null ? '' : 'AND o.assigned_user_id = ?';

  final acikSatirlar = await db.customSelect(
    '''
    SELECT o.id AS id, o.code AS kod, o.occurred_at AS zaman, o.total_kurus AS tutar,
           o.assigned_user_id AS kurye_id, u.name AS kurye_ad,
           o.customer_id AS musteri_id, c.name AS musteri, c.code AS musteri_kodu,
           (SELECT group_concat(
                     CASE WHEN l.is_custom = 1 THEN l.product_name
                          ELSE l.qty || ' × ' || l.product_name END, ', ')
              FROM order_lines l
             WHERE l.order_id = o.id AND l.deleted_at IS NULL) AS kalemler
      FROM orders o
      LEFT JOIN customers c ON c.id = o.customer_id
      LEFT JOIN users u ON u.id = o.assigned_user_id
     WHERE o.deleted_at IS NULL AND o.status = 'open' $kurye
     ORDER BY datetime(o.occurred_at) ASC
    ''',
    variables: [if (assignedTo != null) Variable<String>(assignedTo)],
  ).get();

  final acik = [
    for (final r in acikSatirlar)
      BugunSiparis(
        id: r.read<String>('id'),
        kod: r.readNullable<int>('kod'),
        occurredAt: DateTime.parse(r.read<String>('zaman')),
        tutarKurus: r.read<int>('tutar'),
        kuryeId: r.readNullable<String>('kurye_id'),
        kuryeAd: r.readNullable<String>('kurye_ad'),
        musteriAd: r.readNullable<String>('musteri') ?? 'Tezgâh satışı',
        musteriId: r.readNullable<String>('musteri_id'),
        musteriKodu: r.readNullable<int>('musteri_kodu'),
        kalemOzeti: r.readNullable<String>('kalemler') ?? '',
      ),
  ];

  Future<(int, int)> ciro(({String bas, String son}) s) async {
    final r = await db.customSelect(
      '''
      SELECT
        (SELECT COUNT(*) FROM orders
          WHERE deleted_at IS NULL AND status = 'delivered'
            AND datetime(occurred_at) >= datetime(?) AND datetime(occurred_at) < datetime(?)) AS adet,
        (SELECT COALESCE(SUM(total_kurus), 0) FROM orders
          WHERE deleted_at IS NULL AND status = 'delivered'
            AND datetime(occurred_at) >= datetime(?) AND datetime(occurred_at) < datetime(?)) AS tutar,
        (SELECT COALESCE(SUM(e.amount_kurus), 0) FROM ledger_entries e
           JOIN orders o ON o.id = e.related_order_id
          WHERE e.entry_type = 'discount' AND o.deleted_at IS NULL AND o.status = 'delivered'
            AND datetime(o.occurred_at) >= datetime(?) AND datetime(o.occurred_at) < datetime(?)) AS iskonto
      ''',
      variables: [for (var i = 0; i < 3; i++) ...[Variable<String>(s.bas), Variable<String>(s.son)]],
    ).getSingle();
    // İskonto satırları eksi tutarlıdır (defter kuralı); ciro tutar + iskontodur.
    return (r.read<int>('adet'), r.read<int>('tutar') + r.read<int>('iskonto'));
  }

  final (teslim, ciroBugun) = await ciro(b);
  final (dunTeslim, ciroDun) = await ciro(d);

  final genel = await db.customSelect(
    '''
    SELECT
      (SELECT COUNT(*) FROM customers WHERE deleted_at IS NULL AND balance_kurus > 0) AS borclu,
      (SELECT COALESCE(SUM(balance_kurus), 0) FROM customers
        WHERE deleted_at IS NULL AND balance_kurus > 0)                              AS alacak,
      (SELECT COUNT(*) FROM ledger_entries WHERE entry_type = 'expense' AND amount_kurus > 0
          AND reverses_entry_id IS NULL
          AND id NOT IN (SELECT reverses_entry_id FROM ledger_entries WHERE reverses_entry_id IS NOT NULL)
          AND datetime(occurred_at) >= datetime(?) AND datetime(occurred_at) < datetime(?)) AS gider_adet,
      (SELECT COALESCE(SUM(amount_kurus), 0) FROM ledger_entries WHERE entry_type = 'expense'
          AND datetime(occurred_at) >= datetime(?) AND datetime(occurred_at) < datetime(?)) AS gider,
      (SELECT COUNT(DISTINCT m.phone_last10) FROM call_logs m
        WHERE m.deleted_at IS NULL AND m.direction = 'missed'
          AND datetime(m.occurred_at) >= datetime(?) AND datetime(m.occurred_at) < datetime(?)
          AND NOT EXISTS (SELECT 1 FROM call_logs s
                           WHERE s.deleted_at IS NULL AND s.phone_last10 = m.phone_last10
                             AND s.direction <> 'missed'
                             AND datetime(s.occurred_at) > datetime(m.occurred_at)))       AS geri,
      (SELECT order_code_display FROM tenant_settings LIMIT 1)                           AS kod_gosterimi,
      (SELECT occurred_at FROM day_closings
        WHERE scope = 'day' AND reverses_closing_id IS NULL
          AND id NOT IN (SELECT reverses_closing_id FROM day_closings WHERE reverses_closing_id IS NOT NULL)
          AND datetime(occurred_at) >= datetime(?) AND datetime(occurred_at) < datetime(?)
        ORDER BY occurred_at DESC LIMIT 1)                                               AS kapanis
    ''',
    variables: [for (var i = 0; i < 4; i++) ...[Variable<String>(b.bas), Variable<String>(b.son)]],
  ).getSingle();

  final kuryeSatirlari = await db.customSelect(
    '''
    SELECT u.id AS id, u.name AS ad,
      (SELECT COUNT(*) FROM orders o WHERE o.deleted_at IS NULL AND o.status = 'delivered'
          AND COALESCE(o.delivered_by_user_id, o.assigned_user_id) = u.id
          AND datetime(o.occurred_at) >= datetime(?) AND datetime(o.occurred_at) < datetime(?)) AS teslim,
      (SELECT COUNT(*) FROM orders o WHERE o.deleted_at IS NULL AND o.status = 'open'
          AND o.assigned_user_id = u.id) AS acik
      FROM users u
     WHERE u.role = 'kurye' AND u.status = 'active'
     ORDER BY u.name
    ''',
    variables: [Variable<String>(b.bas), Variable<String>(b.son)],
  ).get();

  final kasa = await DayEndRepository(db).kasaOzeti(gun);
  final kuryelerde = await CashHandoverRepository(db).kuryelerinGunlukNetDegisimi(gun);
  final alinan = await DayEndRepository(db).eskiBorcTahsilati(gun);

  String? kapanis;
  final k = genel.readNullable<String>('kapanis');
  if (k != null && await DayClosingRepository(db).kapaliMi(ClosingScope.day, localDate: gun)) {
    final tr = DateTime.parse(k).toUtc().add(const Duration(hours: 3));
    kapanis = '${tr.hour.toString().padLeft(2, '0')}:${tr.minute.toString().padLeft(2, '0')}';
  }

  return BugunOzeti(
    acik: acik,
    kasaNakitKurus: kasa.netNakit - (kuryelerde > 0 ? kuryelerde : 0),
    kuryelerdeKurus: kuryelerde > 0 ? kuryelerde : 0,
    ciroKurus: ciroBugun,
    teslimSayisi: teslim,
    dunCiroKurus: dunTeslim == 0 ? null : ciroDun,
    alacakKurus: genel.read<int>('alacak'),
    borcluSayisi: genel.read<int>('borclu'),
    bugunAlinanKurus: alinan,
    giderSayisi: genel.read<int>('gider_adet'),
    giderKurus: genel.read<int>('gider'),
    kuryeler: [
      for (final r in kuryeSatirlari)
        BugunKurye(
          id: r.read<String>('id'),
          ad: r.read<String>('ad'),
          teslim: r.read<int>('teslim'),
          acik: r.read<int>('acik'),
        ),
    ],
    geriAranacak: genel.read<int>('geri'),
    gunKapandi: kapanis,
    siparisKoduMusteri: (genel.readNullable<String>('kod_gosterimi') ?? 'musteri') == 'musteri',
  );
}
