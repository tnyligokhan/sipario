// MÜŞTERİ DETAYININ İLETİŞİM PENCERELERİ — prototip `CallOutSheet` ve `WaSheet` (dilim 5).
//
// ARA: ad, büyük numara, "Telefonla ara" + kopyala. Birden çok numarada hangisinin aranacağını
// mevcut numara seçici sorar (ENVANTER D.29: üç numaraya kadar seçim kodda kalır).
//
// WHATSAPP: şablon çipleri (Borç hatırlatma · Sipariş yolda · Konum iste · bayinin mesajları ·
// Boş mesaj) + düzenlenebilir metin. Mesaj GÖNDERİLMEZ, hazır açılır; gönder tuşuna bayi basar.
// Pencere herkese açıktır; yalnız Borç hatırlatma çipi `borcHatirlatma` yetkisine ve tanımlı
// IBAN'a bağlıdır (sipariş ayrıntısındaki bilgilendirme mesajlarıyla aynı kural).

import 'dart:async';
import 'dart:math' show max;

import 'package:drift/drift.dart' show BooleanExpressionOperators, OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_database.dart';
import '../../data/mesaj_sablonlari.dart';
import '../../repo/tenant_settings_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../isletme/iban.dart' show ibanNormal;
import '../orders/bilgilendirme_mesaji.dart' show SiparisMesajHazirlayici;
import '../orders/musteri_numara_secici.dart';
import 'borc_hatirlatma.dart';
import 'borclular_verisi.dart' show musteriHesapOzeti;

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Ara
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Arama penceresi. [telefon] gösterilen numaradır (maskeli olabilir); [kopyalanacak] null ise
/// kopya düğmesi çizilmez. Başarısızlıkta gerekçe toast'la söylenir.
Future<void> aramaSheetAc(
  BuildContext context, {
  required String ad,
  required String telefon,
  required String? kopyalanacak,
  required MusteriNumaraSecici numaraSecici,
}) => sipSheet<void>(
  context,
  baslik: 'Ara',
  govde: (ctx) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: [
        Text(
          ad,
          textAlign: TextAlign.center,
          style: SipText.metin(18, w: 800).copyWith(color: ctx.sip.ink),
        ),
        const SizedBox(height: 12),
        Text(
          telefon.isEmpty ? 'Numara kayıtlı değil' : telefon,
          textAlign: TextAlign.center,
          style: SipText.tutar(30, w: 800).copyWith(color: ctx.sip.ink, letterSpacing: -.9),
        ),
        const SizedBox(height: 12),
        Text(
          'Arama telefonunuzun kendi arama ekranından yapılır',
          textAlign: TextAlign.center,
          style: SipText.metin(12.5).copyWith(color: ctx.sip.muted),
        ),
      ],
    ),
  ),
  altBolum: (ctx) => Row(
    children: [
      Expanded(
        child: SipButon(
          etiket: 'Telefonla ara',
          ikon: 'Phone',
          yukseklik: SipButonBoy.buyuk,
          onTap: () async {
            final gerekce = await numaraSecici.ara(ctx);
            if (gerekce != null && ctx.mounted) SipToast.goster(ctx, gerekce);
          },
        ),
      ),
      if (kopyalanacak != null) ...[
        const SizedBox(width: 10),
        _KopyaDugmesi(metin: kopyalanacak, etiket: 'Numarayı kopyala'),
      ],
    ],
  ),
);

/// 56'lık hayalet kopya düğmesi; kopyalanınca kısa süre onay işareti gösterir.
class _KopyaDugmesi extends StatefulWidget {
  const _KopyaDugmesi({required this.metin, required this.etiket});

  /// Çağrı ANINDA okunur (WhatsApp metni düzenlenebilir).
  final Object metin;
  final String etiket;

  @override
  State<_KopyaDugmesi> createState() => _KopyaDugmesiState();
}

class _KopyaDugmesiState extends State<_KopyaDugmesi> {
  bool _tamam = false;
  Timer? _sayac;

  @override
  void dispose() {
    _sayac?.cancel();
    super.dispose();
  }

  Future<void> _kopyala() async {
    final m = widget.metin;
    final metin = m is ValueGetter<String> ? m() : '$m';
    await Clipboard.setData(ClipboardData(text: metin));
    if (!mounted) return;
    setState(() => _tamam = true);
    _sayac?.cancel();
    _sayac = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _tamam = false);
    });
  }

  @override
  Widget build(BuildContext context) => SipIkonButon(
    ikon: _tamam ? 'Check' : 'Copy',
    etiket: widget.etiket,
    tur: SipYuvarlakTur.hayalet,
    cap: 56,
    onTap: _kopyala,
  );
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// WhatsApp
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Pencerenin bir şablonu: çip adı ve çözülmüş metin.
typedef WaSablonu = ({String anahtar, String baslik, String metin});

/// Şablon anahtarları — çağıran ilk seçimi bunlarla ister.
abstract final class WaSablon {
  static const String borc = 'borc';
  static const String yolda = 'yolda';
  static const String konum = 'konum';
  static const String bos = 'bos';
}

/// Müşterinin WhatsApp şablonlarını çözer. Ekrandan bağımsızdır, doğrudan sınanır.
class MusteriWaSablonlari {
  const MusteriWaSablonlari({
    required this.db,
    required this.musteri,
    required this.konumVar,
    required this.borcHatirlatma,
    this.simdi,
  });

  final AppDatabase db;
  final Customer musteri;
  final bool konumVar;

  /// `borcHatirlatma` yetkisi.
  final bool borcHatirlatma;

  /// Yalnız test içindir.
  final DateTime? simdi;

  /// Sunulacak şablonlar, prototipin sırasıyla. "Boş mesaj" hep sondadır. İkinci değer borç
  /// şablonunun neden sunulmadığıdır (IBAN eksik); sunulduysa null.
  Future<(List<WaSablonu>, String?)> kur() async {
    final ayar = await TenantSettingsRepository(db).get();
    final sablonlar = MesajSablonlari.coz(ayar?.messageTemplatesJson);
    final acik = await _acikSiparis();
    final liste = <WaSablonu>[];
    String? borcNotu;

    if (borcHatirlatma && musteri.balanceKurus > 0) {
      if (ibanNormal(ayar?.iban) == null) {
        borcNotu = ibanEksikUyarisi;
      } else {
        liste.add((
          anahtar: WaSablon.borc,
          baslik: 'Borç hatırlatma',
          metin: borcHatirlatmaMesaji(
            musteriAd: musteri.name,
            borcKurus: musteri.balanceKurus,
            iban: ayar?.iban,
            isletmeAdi: ayar?.businessName,
            ibanAliciAdi: ayar?.ibanOwnerName,
            sablon: ayar?.reminderTemplate,
            isletmeTelefonu: ayar?.phone,
            hesap: await musteriHesapOzeti(db, musteri),
            tarih: simdi,
          ),
        ));
      }
    }

    final hazirlayici = acik == null
        ? null
        : SiparisMesajHazirlayici(
            db: db,
            order: acik,
            satirlar: await _satirlar(acik.id),
            simdi: simdi,
          );
    if (hazirlayici != null) {
      final yolda = kMesajTurleri.firstWhere((t) => t.anahtar == 'yola_cikti');
      liste.add((
        anahtar: WaSablon.yolda,
        baslik: 'Sipariş yolda',
        metin: await hazirlayici.bilgilendirme(sablonlar.metin(yolda)),
      ));
    }

    final musteriDegerleri = hatirlatmaDegerleri(
      musteriAd: musteri.name.trim().isEmpty ? 'Müşterimiz' : musteri.name,
      borcKurus: max(musteri.balanceKurus, 0),
      iban: ayar?.iban,
      isletmeAdi: ayar?.businessName,
      ibanAliciAdi: ayar?.ibanOwnerName,
      isletmeTelefonu: ayar?.phone,
      tarih: simdi,
    );
    Future<String> coz(String sablon) async => hazirlayici != null
        ? hazirlayici.bilgilendirme(sablon)
        : hatirlatmaSablonuUygula(sablon, degerler: musteriDegerleri);

    if (!konumVar) {
      liste.add((
        anahtar: WaSablon.konum,
        baslik: 'Konum iste',
        metin: await coz(sablonlar.metin(kKonumIsteMesaji)),
      ));
    }
    for (final o in sablonlar.ozel) {
      liste.add((anahtar: 'ozel:${o.id}', baslik: o.baslik, metin: await coz(o.metin)));
    }
    liste.add((anahtar: WaSablon.bos, baslik: 'Boş mesaj', metin: ''));
    return (liste, borcNotu);
  }

  Future<Order?> _acikSiparis() =>
      (db.select(db.orders)
            ..where(
              (t) =>
                  t.customerId.equals(musteri.id) & t.deletedAt.isNull() & t.status.equals('open'),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<OrderLine>> _satirlar(String orderId) => (db.select(
    db.orderLines,
  )..where((l) => l.orderId.equals(orderId) & l.deletedAt.isNull())).get();
}

/// Pencerenin durumu: seçili şablon ve düzenlenen metin. Gövde ile alt bölüm aynı nesneyi dinler.
class WaTaslagi extends ChangeNotifier {
  WaTaslagi(this.sablonlar, {String? ilk}) {
    final secilen = sablonlar.firstWhere((s) => s.anahtar == ilk, orElse: () => sablonlar.first);
    _secili = secilen.anahtar;
    metin.text = secilen.metin;
  }

  final List<WaSablonu> sablonlar;
  final TextEditingController metin = TextEditingController();
  late String _secili;

  String get secili => _secili;

  void sec(WaSablonu s) {
    _secili = s.anahtar;
    metin.text = s.metin;
    notifyListeners();
  }

  @override
  void dispose() {
    metin.dispose();
    super.dispose();
  }
}

/// WhatsApp penceresini açar. [ilk] verilirse o şablon seçili gelir (ör. "Borcu hatırlat").
/// [onAcildi] WhatsApp gerçekten açıldığında seçili şablonun anahtarıyla çağrılır (Borçlular
/// sayfası borç şablonuyla açılışı "Hatırlatma gönderildi" izi olarak yazar).
Future<void> whatsappSheetAc(
  BuildContext context, {
  required MusteriWaSablonlari kaynak,
  required String alici,
  required MusteriNumaraSecici numaraSecici,
  String? ilk,
  ValueChanged<String>? onAcildi,
}) async {
  final (sablonlar, borcNotu) = await kaynak.kur();
  if (!context.mounted) return;
  if (ilk == WaSablon.borc && borcNotu != null) SipToast.goster(context, borcNotu);
  final taslak = WaTaslagi(sablonlar, ilk: ilk);
  // Taslak BURADA ATILMAZ: pencere kapanırken gövde hâlâ çizilir ve metin denetleyicisini
  // kullanır (gerekçe `teslimSheetAc`); nesne pencereyle birlikte çöpe gider.
  await sipSheet<void>(
    context,
    baslik: 'WhatsApp',
    govde: (ctx) => _WaGovde(taslak: taslak, alici: alici),
    altBolum: (ctx) => Row(
      children: [
        Expanded(
          child: SipButon(
            etiket: "WhatsApp'ta aç",
            ikon: 'MessageCircle',
            yukseklik: SipButonBoy.buyuk,
            onTap: () async {
              final metin = taslak.metin.text.trim();
              final gerekce = await numaraSecici.whatsapp(ctx, mesaj: metin.isEmpty ? null : metin);
              if (gerekce == null) onAcildi?.call(taslak.secili);
              if (gerekce != null && ctx.mounted) SipToast.goster(ctx, gerekce);
            },
          ),
        ),
        const SizedBox(width: 10),
        _KopyaDugmesi(metin: () => taslak.metin.text, etiket: 'Mesajı kopyala'),
      ],
    ),
  );
}

class _WaGovde extends StatelessWidget {
  const _WaGovde({required this.taslak, required this.alici});

  final WaTaslagi taslak;
  final String alici;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ListenableBuilder(
      listenable: taslak,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: taslak.sablonlar.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final s = taslak.sablonlar[i];
                return SipCip(
                  etiket: s.baslik,
                  secili: taslak.secili == s.anahtar,
                  ton: t.ton,
                  onTap: () => taslak.sec(s),
                );
              },
            ),
          ),
          const SipFormEtiket('Mesaj'),
          SipInput(controller: taslak.metin, ipucu: 'Mesajınızı yazın', satirlar: 5),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SipIcon('Smartphone', boyut: 15, renk: t.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Alıcı $alici. Mesaj WhatsApp'ta sizin göndermeniz için hazır açılır",
                  style: SipText.metin(12.5).copyWith(color: t.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
