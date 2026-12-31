// Müşteri detayındaki HESAP HAREKETLERİ — prototip `CustomerDetail` "Hesap hareketleri" sekmesi.
//
// Satır: tonlu ikon kutusu · tür (+ ödeme tipi) · "gün saat · not" · imzalı tutar · o anki bakiye.
// Sorgu mantığı ekrandan AYRI top-level fonksiyonlardadır (watchLedger, watchHesapHareketleri) —
// saf async testle sınanır. Para HER YERDE int kuruş.
//
// Silme/EZME YOK (kırmızı çizgi #2): bir hareketi "geri almak" ancak ters kayıtla olur
// (LedgerRepository.duzeltme) — kaynak satır defterde durur. Bu bölüm yalnız okur; düzeltme
// müşteri menüsündeki "Bakiye düzeltme" satırından açılır. TEK İSTİSNA tahsilat satırıdır
// (2026-12-23): [CustomerLedgerSection.onTahsilat] verilirse (patron) iptal edilmemiş tahsilata
// dokunmak düzelt/iptal penceresini açar; iptal edilmiş tahsilat "İptal edildi" yazar.

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../isletme/gun_kapatma_sheet.dart' show gunSaatBicimi;
import 'customer_widgets.dart';

/// Müşterinin defter hareketleri — en yeni önce. occurred_at eşitse id (uuid7) son tiebreak.
Stream<List<LedgerEntry>> watchLedger(AppDatabase db, String customerId) {
  final q = db.select(db.ledgerEntries)..where((t) => t.customerId.equals(customerId));
  q.orderBy([(t) => OrderingTerm.desc(t.occurredAt), (t) => OrderingTerm.desc(t.id)]);
  return q.watch();
}

/// Ekranın bir satırı: hareket + bağlı siparişin numarası + o hareketten SONRAKİ bakiye +
/// ters kayıtla iptal edilip edilmediği + (sipariş borcuysa) parasının teslimde alınıp alınmadığı.
typedef HesapHareketi = ({
  LedgerEntry e,
  int? siparisNo,
  int bakiye,
  bool iptal,
  bool teslimdeOdendi,
});

/// Hesap hareketleri — en yeni önce, her satırda o andaki bakiye (prototip "bakiye ₺X").
///
/// Bakiye en ESKİDEN toplanır: defter append-only olduğu için her satırın ardından kalan bakiye
/// kendisinden önceki hareketlerin toplamıdır. Bağlı siparişin numarası "Sipariş #1042" notu için
/// aynı sorguda okunur (satır başına ayrı sorgu yok).
Stream<List<HesapHareketi>> watchHesapHareketleri(AppDatabase db, String customerId) {
  final q = db.select(db.ledgerEntries).join([
    leftOuterJoin(db.orders, db.orders.id.equalsExp(db.ledgerEntries.relatedOrderId)),
  ])
    ..where(db.ledgerEntries.customerId.equals(customerId))
    ..orderBy([
      OrderingTerm.asc(db.ledgerEntries.occurredAt),
      OrderingTerm.asc(db.ledgerEntries.id),
    ]);
  return q.watch().map((satirlar) {
    var bakiye = 0;
    final liste = <HesapHareketi>[];
    final kayitlar = [for (final r in satirlar) r.readTable(db.ledgerEntries)];
    // Ters kayıt müşterinin kendi defterindedir: iptal edilen satırlar aynı sorgudan çıkar.
    final iptaller = {
      for (final e in kayitlar)
        if (e.reversesEntryId != null) e.reversesEntryId!,
    };
    // Siparişe bağlı ödeme yalnız TESLİMDE doğar (sonradan alınan tahsilat siparişsizdir).
    // İptal edilen ödeme sayılmaz: parası geri dönen sipariş yeniden veresiyedir.
    final odenenSiparisler = {
      for (final e in kayitlar)
        if (e.entryType == 'payment' && !iptaller.contains(e.id)) ?e.relatedOrderId,
    };
    for (final (i, r) in satirlar.indexed) {
      final e = kayitlar[i];
      bakiye += e.amountKurus;
      liste.add((
        e: e,
        siparisNo: r.readTableOrNull(db.orders)?.code,
        bakiye: bakiye,
        iptal: iptaller.contains(e.id),
        teslimdeOdendi: e.entryType == 'debit' && odenenSiparisler.contains(e.relatedOrderId),
      ));
    }
    return liste.reversed.toList();
  });
}

/// Hareket türünün Türkçe adı — prototip: Veresiye · Tahsilat · Düzeltme kaydı; uygulamanın
/// fazladan iki türü Alacak ve İskonto aynı dille adlandırılır.
String defterTipEtiketi(LedgerEntry e) => switch (e.entryType) {
      'debit' => 'Veresiye',
      'payment' => 'Tahsilat',
      'credit' => 'Alacak',
      'correction' => 'Düzeltme kaydı',
      'discount' => 'İskonto',
      _ => e.entryType,
    };

/// Satırın ekrandaki adı. Her teslim deftere önce siparişin TAM tutarını borç yazar, alınan parayı
/// ayrı satırda düşer; parası teslimde alınan siparişin borç satırı "Veresiye" değil "Sipariş"tir
/// (saha bulgusu 2026-12-31: nakit kapatılan sipariş önce veresiye yazılmış gibi okunuyordu).
String hareketAdi(HesapHareketi h) => h.teslimdeOdendi ? 'Sipariş' : defterTipEtiketi(h.e);

/// Tek satırlık tam etiket (tür + ödeme tipi) — "Tahsilat · Havale". DB değeri değişmez.
String defterHareketEtiketi(LedgerEntry e) {
  final tip = e.paymentType;
  return e.entryType == 'payment' && tip != null
      ? '${defterTipEtiketi(e)} · ${odemeEtiketi(tip)}'
      : defterTipEtiketi(e);
}

/// İmzalı tutar: bakiyeyi artıran "+", düşüren "−" (U+2212). Prototip `+₺480` / `−₺120`.
String imzaliTutarText(int amountKurus) =>
    '${amountKurus < 0 ? '−' : '+'}${sipPara(amountKurus.abs())}';

/// Satırın ikonu ve ton zemini — prototip: Veresiye peach ArrowUpRight, Tahsilat mint
/// ArrowDownLeft, Düzeltme kaydı lilac Undo2.
({String ikon, Color zemin}) hareketGorunumu(SipTokens t, String entryType) =>
    switch (entryType) {
      'debit' => (ikon: 'ArrowUpRight', zemin: t.dangerSoft),
      'payment' || 'credit' => (ikon: 'ArrowDownLeft', zemin: t.ton),
      'discount' => (ikon: 'Percent', zemin: t.ton2),
      _ => (ikon: 'Undo2', zemin: t.ton2),
    };

/// Hesap hareketleri kartı — müşteri detayının listesine gömülür (kendi başına scroll AÇMAZ).
class CustomerLedgerSection extends StatelessWidget {
  const CustomerLedgerSection({
    super.key,
    required this.db,
    required this.customerId,
    this.writable = true,
    this.onTahsilat,
  });

  final AppDatabase db;
  final String customerId;

  /// KULLANILMIYOR — bölüm hiçbir şey yazmaz; parametre mevcut çağrı yerleri için duruyor.
  final bool writable;

  /// İptal edilmemiş bir tahsilata dokunulunca çağrılır. Null ise (yetki yok ya da salt-okunur)
  /// hiçbir satır dokunulmaz.
  final void Function(LedgerEntry tahsilat)? onTahsilat;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return StreamBuilder<List<HesapHareketi>>(
      stream: watchHesapHareketleri(db, customerId),
      builder: (context, snap) {
        final satirlar = snap.data;
        if (satirlar == null) return const SipIskelet(adet: 3);
        if (satirlar.isEmpty) {
          return SipKart(
            radius: SipRadius.br4,
            padding: EdgeInsets.zero,
            child: SipBosDurum(
              ikon: 'NotebookPen',
              baslik: 'Hesap kaydı yok',
              aciklama: 'Veresiye teslim ya da tahsilat olunca burada görünür',
              ton: t.ton,
            ),
          );
        }
        final bugun = trGunu(DateTime.now());
        return SipKart(
          radius: SipRadius.br4,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final h in satirlar)
                _HareketSatiri(
                  h: h,
                  bugun: bugun,
                  onTap: onTahsilat != null && h.e.entryType == 'payment' && !h.iptal
                      ? () => onTahsilat!(h.e)
                      : null,
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Text(
                  'Kayıtlar silinmez. Yanlış kayıt düzeltme kaydıyla kapatılır, eskisi görünür kalır',
                  style: SipText.metin(12, h: 1.6).copyWith(color: t.muted),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Prototip hareket satırı. Yalnız [onTap] verilen tahsilat satırı dokunulur; dokunmak kaydı
/// değiştirmez, düzelt/iptal penceresini açar.
class _HareketSatiri extends StatelessWidget {
  const _HareketSatiri({required this.h, required this.bugun, this.onTap});

  final HesapHareketi h;
  final DateTime bugun;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final e = h.e;
    final gorunum = hareketGorunumu(t, e.entryType);
    final not = e.note?.trim();
    final alt = [
      gunSaatBicimi(e.occurredAt, bugun: bugun),
      if (h.iptal) 'İptal edildi',
      if (not != null && not.isNotEmpty)
        not
      else if (h.siparisNo != null)
        'Sipariş #${h.siparisNo}',
    ].join(' · ');
    final tip = e.paymentType;

    final satir = Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          SipIkonKutu(
            ikon: gorunum.ikon,
            cap: 44,
            radius: 16,
            ikonBoyut: 18,
            kalinlik: 2.3,
            zemin: h.teslimdeOdendi ? t.ton2 : gorunum.zemin,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        hareketAdi(h),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(14.5, w: 700).copyWith(color: t.ink),
                      ),
                    ),
                    if (e.entryType == 'payment' && tip != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        '· ${odemeEtiketi(tip)}',
                        style: SipText.metin(14.5, w: 500).copyWith(color: t.muted),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  alt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(12).copyWith(color: t.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                imzaliTutarText(e.amountKurus),
                style: SipText.tutar(15, w: 800).copyWith(
                  color: e.entryType == 'payment' && !h.iptal ? t.ok : t.ink,
                  decoration: h.iptal ? TextDecoration.lineThrough : null,
                ),
              ),
              Text(
                'bakiye ${sipPara(h.bakiye)}',
                style: SipText.tutar(11.5, w: 500).copyWith(color: t.faint),
              ),
            ],
          ),
        ],
      ),
    );
    if (onTap == null) return satir;
    return Semantics(
      button: true,
      child: SipDokun(onTap: onTap, radius: SipRadius.br4, child: satir),
    );
  }
}
