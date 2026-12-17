// ÇEKMECE ÖZETİ — menü satırlarının canlı alt bilgileri (prototip `Drawer`):
// "3 müşteri · ₺4.220", "Geri aranmayı bekleyen var", "6 açık sipariş", "Bugün ₺580" …
//
// Tek sorgu, tek akış: çekmece açıkken herhangi bir tablo değişince satırlar kendiliğinden
// tazelenir. Hepsi yerel veridir, çevrimdışı çalışır.

import 'package:drift/drift.dart';

import '../../data/app_database.dart';
import '../../data/gider_kategorileri.dart';
import '../../data/urun_kategorileri.dart';
import '../../data/tr_gun.dart';
import 'ana_ozet.dart' show trGunSiniri;

class CekmeceOzeti {
  const CekmeceOzeti({
    this.borcluSayisi = 0,
    this.borcToplamKurus = 0,
    this.bugunArama = 0,
    this.geriAranacak = 0,
    this.acikSiparis = 0,
    this.kuryeAcik = 0,
    this.okunmamis = 0,
    this.bugunGiderKurus = 0,
    this.urunSayisi = 0,
    this.aktifKurye = 0,
    this.sahadakiKurye = 0,
    this.giderKategoriSayisi = 0,
    this.urunKategoriSayisi = 0,
    this.muafSayisi = 0,
  });

  final int borcluSayisi;
  final int borcToplamKurus;
  final int bugunArama;

  /// Bugün cevapsız kalıp sonradan aynı numarayla hiç konuşulmamış numara sayısı.
  final int geriAranacak;
  final int acikSiparis;

  /// Oturumdaki kullanıcıya atanmış açık sipariş sayısı (kurye alt menüsündeki Teslimatlar
  /// rozeti). Kimlik `sync_meta`dan okunur; oturum yoksa 0.
  final int kuryeAcik;
  final int okunmamis;
  final int bugunGiderKurus;
  final int urunSayisi;
  final int aktifKurye;

  /// Üzerinde açık sipariş olan aktif kurye sayısı.
  final int sahadakiKurye;
  final int giderKategoriSayisi;
  final int urunKategoriSayisi;
  final int muafSayisi;
}

/// [gun] TR günüdür (bugün); gider ve arama sayımları bu güne göredir.
Stream<CekmeceOzeti> watchCekmeceOzeti(AppDatabase db, {DateTime? gun}) {
  final s = trGunSiniri(gun ?? trGunu(DateTime.now().toUtc()));
  final v = [Variable<String>(s.bas), Variable<String>(s.son)];
  return db
      .customSelect(
        '''
        SELECT
          (SELECT COUNT(*) FROM customers
             WHERE deleted_at IS NULL AND balance_kurus > 0)                    AS borclu,
          (SELECT COALESCE(SUM(balance_kurus), 0) FROM customers
             WHERE deleted_at IS NULL AND balance_kurus > 0)                    AS borc,
          (SELECT COUNT(*) FROM call_logs
             WHERE deleted_at IS NULL
               AND datetime(occurred_at) >= datetime(?)
               AND datetime(occurred_at) <  datetime(?))                        AS arama,
          (SELECT COUNT(DISTINCT m.phone_last10) FROM call_logs m
             WHERE m.deleted_at IS NULL AND m.direction = 'missed'
               AND datetime(m.occurred_at) >= datetime(?)
               AND datetime(m.occurred_at) <  datetime(?)
               AND NOT EXISTS (
                 SELECT 1 FROM call_logs s
                  WHERE s.deleted_at IS NULL AND s.phone_last10 = m.phone_last10
                    AND s.direction <> 'missed'
                    AND datetime(s.occurred_at) > datetime(m.occurred_at)))     AS geri,
          (SELECT COUNT(*) FROM orders
             WHERE deleted_at IS NULL AND status = 'open')                      AS acik,
          (SELECT COUNT(*) FROM orders
             WHERE deleted_at IS NULL AND status = 'open'
               AND assigned_user_id = (SELECT user_id FROM sync_meta WHERE id = 1)) AS benim,
          (SELECT COUNT(*) FROM bildirimler
             WHERE okundu_at IS NULL AND temizlendi_at IS NULL)                 AS okunmamis,
          (SELECT COALESCE(SUM(amount_kurus), 0) FROM ledger_entries
             WHERE entry_type = 'expense'
               AND datetime(occurred_at) >= datetime(?)
               AND datetime(occurred_at) <  datetime(?))                        AS gider,
          (SELECT COUNT(*) FROM products WHERE deleted_at IS NULL)              AS urun,
          (SELECT COUNT(*) FROM users
             WHERE role = 'kurye' AND status = 'active')                        AS kurye,
          (SELECT COUNT(DISTINCT o.assigned_user_id) FROM orders o
             JOIN users u ON u.id = o.assigned_user_id
             WHERE o.deleted_at IS NULL AND o.status = 'open'
               AND u.role = 'kurye' AND u.status = 'active')                    AS sahada,
          (SELECT COUNT(*) FROM exempt_numbers WHERE deleted_at IS NULL)        AS muaf,
          (SELECT expense_categories_json FROM tenant_settings LIMIT 1)         AS kategoriler,
          (SELECT product_categories_json FROM tenant_settings LIMIT 1)         AS urunKategorileri
        ''',
        variables: [...v, ...v, ...v],
        readsFrom: {
          db.customers,
          db.callLogs,
          db.orders,
          db.bildirimler,
          db.ledgerEntries,
          db.products,
          db.users,
          db.exemptNumbers,
          db.tenantSettings,
          db.syncMeta,
        },
      )
      .watchSingle()
      .map((r) => CekmeceOzeti(
            borcluSayisi: r.read<int>('borclu'),
            borcToplamKurus: r.read<int>('borc'),
            bugunArama: r.read<int>('arama'),
            geriAranacak: r.read<int>('geri'),
            acikSiparis: r.read<int>('acik'),
            kuryeAcik: r.read<int>('benim'),
            okunmamis: r.read<int>('okunmamis'),
            bugunGiderKurus: r.read<int>('gider'),
            urunSayisi: r.read<int>('urun'),
            aktifKurye: r.read<int>('kurye'),
            sahadakiKurye: r.read<int>('sahada'),
            muafSayisi: r.read<int>('muaf'),
            giderKategoriSayisi:
                GiderKategorileri.coz(r.readNullable<String>('kategoriler')).adlar.length,
            urunKategoriSayisi:
                UrunKategorileri.coz(r.readNullable<String>('urunKategorileri')).liste.length,
          ));
}
