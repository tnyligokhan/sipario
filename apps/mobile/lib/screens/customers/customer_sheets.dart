// Müşteri para sheet'leri — Tahsilat (CSS `.kd-row`/`.kd-input`/`.th-chip`/`.odeme-b`) ve
// Bakiye Düzeltme. Kaynak: s-musteriler.jsx `MusteriDetay` içindeki iki Sheet.
//
// KIRMIZI ÇİZGİ #2 — defter APPEND-ONLY: hiçbir sheet `customers.balance_kurus`'a dokunmaz.
// Bakiye defterden yeniden hesaplanır (ledger_ops.recomputeCustomerBalance), biz yalnız YENİ
// kayıt yazarız. Tahsilat `payment(−)`, düzeltme `correction(imzalı)`.
// Para: kullanıcı yazımı ↔ kuruş dönüşümü YALNIZ money.dart (parseKurus) üzerinden.
//
// FAZLA TAHSİLAT SERBEST (2026-07-27, saha eksiği 5b): tahsilat açık borçtan fazla olabilir,
// müşteri alacaklı duruma geçer. Eskiden reddediliyordu; sahada müşteri 500 ₺ borcuna 600 ₺
// verdiğinde bayinin elinde iki kötü seçenek kalıyordu — ya 500 yazıp 100'ü kayıt dışı bırakmak,
// ya da farkı `correction` ile işlemek. İkisi de KASAYI yanlış gösterir: kasa toplamı `payment`
// satırlarından çıkar, `correction` oraya girmez. Kasaya giren para deftere girer; alacaklı
// bakiye zaten modelde var (`credit`/`correction` onu üretebiliyordu).
//
// ALAN KURUŞ KABUL EDER, ÇİPLER TAM LİRA YUVARLAR (2026-07-27). Tasarım (s-musteriler.jsx:88,157)
// alanı `\D` ile süzüyordu. Kaldırıldı çünkü gerekçesi tahsilatın YALNIZ BİR TİPİNİ kapsıyordu:
// "kasadan sayılan nakit tam liradır" doğru, ama `payment_type` nakit|kart|havale'dir — kartla
// veya havaleyle 85,50 ₺ tahsil etmek olağandır ve borcu TAM kapatır. Tam lira kısıtı orada
// karşılıksızdı ve kuruşlu borcu kapatmayı imkânsız kılıyordu.
//
// Çipler ise yuvarlak tutar önerir (prototip: ₺100/200/500, borçtan küçük olanlar) — onlar
// kısayoldur; kuruş isteyen alana yazar. TEK İSTİSNA "Tamamı" çipi: adı bir kesinlik iddiasıdır,
// borcun tamamını kuruşuyla doldurur (yoksa "Tamamı" borcu kapatmayan bir tutar yazardı).
// "Yarısı" çipi prototipte yok, dilim 5'te kalktı.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_database.dart';
import '../../data/ids.dart';
import '../../repo/ledger_ops.dart';
import '../../repo/ledger_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../data/money.dart';
import 'customer_widgets.dart';

/// Tahsilat penceresi — prototip `CollectSheet`. Tutar + ödeme tipi alır, deftere `payment`
/// yazar. `true` dönerse kayıt yapıldı.
Future<bool?> tahsilatSheet(
  BuildContext context, {
  required AppDatabase db,
  required String customerId,
  required int bakiyeKurus,
  String? musteriAd,
}) {
  final form = TahsilatFormu(db: db, customerId: customerId, bakiyeKurus: bakiyeKurus);
  return sipSheet<bool>(
    context,
    baslik: 'Tahsilat al',
    alt: tahsilatAltBasligi(musteriAd, bakiyeKurus),
    govde: (ctx) => _TahsilatGovde(form: form),
    altBolum: (ctx) => ListenableBuilder(
      listenable: form,
      builder: (ctx, _) {
        final n = form.girilen;
        return SipButon(
          etiket: n == null || n <= 0 ? 'Tutar girin' : '${sipPara(n)} tahsil et',
          yukseklik: SipButonBoy.buyuk,
          yukleniyor: form.calisiyor,
          onTap: n == null || n <= 0
              ? null
              : () async {
                  await form.kaydet();
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                },
        );
      },
    ),
  );
  // Form BURADA ATILMAZ: pencere kapanma animasyonu sürerken gövde hâlâ çizilir ve formu dinler
  // (teslim penceresindeki dersin aynısı). Nesne pencereyle birlikte erişilmez olur.
}

/// Pencerenin alt başlığı: "Ayşe Kaya, borcu ₺480"; borç yoksa "borcu yok".
String? tahsilatAltBasligi(String? musteriAd, int bakiyeKurus) {
  final ad = musteriAd?.trim() ?? '';
  final borc = bakiyeKurus > 0 ? 'borcu ${sipPara(bakiyeKurus)}' : 'borcu yok';
  return ad.isEmpty ? null : '$ad, $borc';
}

/// SİPARİŞ DIŞI BORÇ TAHSİLATININ TEK GİRİŞ NOKTASI — çağıran yalnız müşteri kimliğini bilir.
///
/// [tahsilatSheet] açık bakiyeyi PARAMETRE olarak ister; bu da onu ancak müşteri kaydını elinde
/// tutan ekranların (müşteri detayı) çağırabilmesi demekti. Burası bakiyeyi ÇAĞRI ANINDA defter
/// önbelleğinden okur (tek atış, akış değil: pencere açılmadan başlık ve tutar gerekiyor).
///
/// Müşteri bulunamazsa pencere AÇILMAZ ve `null` döner. `true` = tahsilat deftere yazıldı.
Future<bool?> borcTahsilatiAc(
  BuildContext context, {
  required AppDatabase db,
  required String customerId,
}) async {
  final musteri = await (db.select(db.customers)..where((t) => t.id.equals(customerId)))
      .getSingleOrNull();
  if (musteri == null || !context.mounted) return null;
  return tahsilatSheet(
    context,
    db: db,
    customerId: customerId,
    bakiyeKurus: musteri.balanceKurus,
    musteriAd: musteri.name,
  );
}

/// Bakiye düzeltme sheet'i — imzalı tutar + ZORUNLU açıklama, deftere `correction` yazar.
Future<bool?> duzeltmeSheet(
  BuildContext context, {
  required AppDatabase db,
  required String customerId,
  required int bakiyeKurus,
}) {
  return sipSheet<bool>(
    context,
    baslik: 'Bakiye düzeltme',
    govde: (ctx) => _DuzeltmeGovde(db: db, customerId: customerId, bakiyeKurus: bakiyeKurus),
  );
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Tahsilat
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Tahsilat sonrası müşterinin bakiyesi (imzalı kuruş: + borç, − alacak).
///
/// Ekrandan AYRI saf fonksiyon — uyarı metninin dayanağı budur ve testi widget kurmadan yazılır.
/// Defterin kendi hesabıyla aynı işi yapar: `payment` satırı bakiyeye `−tahsil` olarak girer.
int tahsilatSonrasiBakiye(int bakiyeKurus, int tahsilKurus) => bakiyeKurus - tahsilKurus;

/// Girilen tahsilat tutarının hata metni; geçerliyse `null`.
///
/// Açık borçtan FAZLASI hatadır SAYILMAZ (dosya başlığındaki karar) — yalnız uyarı doğurur.
/// Tek kural: para gerçekten alınmış olmalı, yani tutar 0'dan büyük olmalı.
String? tahsilatHatasi(int? tahsilKurus) =>
    (tahsilKurus == null || tahsilKurus <= 0) ? 'Tutar girin' : null;

/// Tahsilat formunun durumu — gövde ile alt bölüm aynı nesneyi dinler.
class TahsilatFormu extends ChangeNotifier {
  TahsilatFormu({required this.db, required this.customerId, required int bakiyeKurus})
      : borc = bakiyeKurus > 0 ? bakiyeKurus : 0 {
    // Ön dolgu açık borcun TAMAMIDIR, kuruşuyla — en sık iş "borcu tam kapat"tır ve kart/havale
    // tahsilatında kuruş gerçektir (dosya başlığı).
    if (borc > 0) tutar.text = tutarGirdisi(borc);
  }

  final AppDatabase db;
  final String customerId;

  /// Açık borç (alacaklı ya da temiz müşteride 0).
  final int borc;

  final TextEditingController tutar = TextEditingController();
  String odeme = 'nakit';
  bool calisiyor = false;

  int? get girilen => parseKurus(tutar.text);

  /// Kısayol çipleri: borçtan küçük yuvarlak tutarlar (prototip); borç yoksa üçü de (avans).
  List<int> get kisayollar => [
        for (final v in const [10000, 20000, 50000])
          if (borc == 0 || v < borc) v,
      ];

  void yaz(String metin) {
    tutar.text = metin;
    notifyListeners();
  }

  void degisti() => notifyListeners();

  void odemeSec(String k) {
    odeme = k;
    notifyListeners();
  }

  Future<void> kaydet() async {
    final kurus = girilen;
    if (tahsilatHatasi(kurus) != null || calisiyor) return;
    calisiyor = true;
    notifyListeners();
    await LedgerRepository(db).tahsilat(customerId, kurus!, odeme);
  }

  @override
  void dispose() {
    tutar.dispose();
    super.dispose();
  }
}

/// Ödeme tipleri — prototip `PAY`: Nakit butter, Kart sky, Havale lilac.
const List<(String, String, String)> _odemeTipleri = [
  ('nakit', 'Nakit', 'Banknote'),
  ('kart', 'Kart', 'CreditCard'),
  ('havale', 'Havale', 'Landmark'),
];

class _TahsilatGovde extends StatelessWidget {
  const _TahsilatGovde({required this.form});

  final TahsilatFormu form;

  Color _ton(SipTokens t, String k) => switch (k) {
        'nakit' => t.butter,
        'kart' => t.ton,
        _ => t.ton2,
      };

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ListenableBuilder(
      listenable: form,
      builder: (context, _) {
        final n = form.girilen ?? 0;
        final borc = form.borc;
        // Fazla tahsilat REDDEDİLMEZ (dosya başlığı), ama sessiz de geçilmez.
        final String? bilgi = n > borc && n > 0
            ? 'Fark müşterinin alacağı olarak kalır'
            : (n > 0 && n < borc ? 'Kalan borç ${sipPara(borc - n)}' : null);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SipTutarAlani(
              controller: form.tutar,
              etiket: 'Tahsil edilen',
              otomatikOdak: borc == 0,
              // Rakam + ayraç: kartla/havaleyle kuruşlu tahsilat olağandır (dosya başlığı).
              klavye: const TextInputType.numberWithOptions(decimal: true),
              girdiFiltreleri: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
              onChanged: (_) => form.degisti(),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (borc > 0)
                  SipCip(
                    etiket: 'Tamamı',
                    // "Tamamı" KURUŞUYLA doldurur — adı bir kesinlik iddiası.
                    secili: form.girilen == borc,
                    ton: t.butter,
                    onTap: () => form.yaz(tutarGirdisi(borc)),
                  ),
                for (final v in form.kisayollar)
                  SipCip(
                    etiket: sipPara(v),
                    secili: form.girilen == v,
                    ton: t.butter,
                    onTap: () => form.yaz(tutarGirdisi(v)),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                for (final (i, (k, etiket, ikon)) in _odemeTipleri.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: form.odeme == k,
                      child: SipDokun(
                        onTap: () => form.odemeSec(k),
                        zemin: _ton(t, k).withValues(alpha: form.odeme == k ? 1 : .8),
                        radius: SipRadius.br24,
                        olcekle: true,
                        kenarlik: form.odeme == k ? Border.all(color: t.ink, width: 3) : null,
                        child: SizedBox(
                          height: 72,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SipIcon(ikon, boyut: 19, renk: t.ink),
                              const SizedBox(height: 6),
                              Text(etiket,
                                  style: SipText.metin(13.5, w: 700).copyWith(color: t.ink)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (bilgi != null) ...[
              const SizedBox(height: 24),
              Text(
                bilgi,
                textAlign: TextAlign.center,
                style: SipText.tutar(13, w: 600).copyWith(color: t.muted),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Bakiye düzeltme
// ═══════════════════════════════════════════════════════════════════════════════════════════

class _DuzeltmeGovde extends StatefulWidget {
  const _DuzeltmeGovde({required this.db, required this.customerId, required this.bakiyeKurus});

  final AppDatabase db;
  final String customerId;
  final int bakiyeKurus;

  @override
  State<_DuzeltmeGovde> createState() => _DuzeltmeGovdeState();
}

class _DuzeltmeGovdeState extends State<_DuzeltmeGovde> {
  final _tutar = TextEditingController();
  final _not = TextEditingController();
  bool _ekle = true;
  String? _tutarHatasi;
  String? _notHatasi;
  bool _calisiyor = false;

  @override
  void dispose() {
    _tutar.dispose();
    _not.dispose();
    super.dispose();
  }

  int get _kurus => parseKurus(_tutar.text) ?? 0;

  Future<void> _kaydet() async {
    final kurus = _kurus;
    final not = _not.text.trim();
    setState(() {
      _tutarHatasi = kurus <= 0 ? 'Tutar 0’dan büyük olmalı' : null;
      _notHatasi =
          not.length < 2 ? 'Düzeltmenin nedenini yazın, deftere kaydedilir' : null;
    });
    if (_tutarHatasi != null || _notHatasi != null) return;

    setState(() => _calisiyor = true);
    await bakiyeDuzeltmesiYaz(widget.db, widget.customerId, _ekle ? kurus : -kurus, not);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final b = widget.bakiyeKurus;
    final alacakliOlacak = !_ekle && _kurus > 0 && _kurus > (b > 0 ? b : 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SipTutarSatiri(
          etiket: 'Mevcut bakiye',
          kurus: b,
          renk: t.bakiyeRenk(b),
          sifirMetni: 'Temiz',
          etiketEkle: true,
        ),
        const SipFormEtiket('İşlem', ustBosluk: SipSpace.md),
        Row(
          children: [
            Expanded(
              child: SipSecimKutusu(
                etiket: 'Borç Ekle (+)',
                secili: _ekle,
                onTap: () => setState(() {
                  _ekle = true;
                  _tutarHatasi = null;
                }),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: SipSecimKutusu(
                etiket: 'Borç Azalt (−)',
                secili: !_ekle,
                onTap: () => setState(() {
                  _ekle = false;
                  _tutarHatasi = null;
                }),
              ),
            ),
          ],
        ),
        const SipFormEtiket('Tutar (₺)'),
        SipInput(
          controller: _tutar,
          // Tahsilat alanıyla AYNI: rakam + ayraç (tasarımın `replace(/\D/g,'')` filtresi —
          // s-musteriler.jsx:188 — kalktı). Düzeltmenin tek işi defteri gerçekle EŞİTLEMEKTİR;
          // tahsilat kuruş kabul ettiğine göre bakiyeler kuruşlu olur ve tam lira kısıtlı bir
          // düzeltme kuruşluk sapmayı kapatamaz — yani işlevini kaybeder.
          klavye: const TextInputType.numberWithOptions(decimal: true),
          girdiFiltreleri: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
          ipucu: '0',
          stil: SipText.tutar(17),
          hata: _tutarHatasi != null,
          onChanged: (_) => setState(() => _tutarHatasi = null),
        ),
        if (_tutarHatasi != null) SipHataSatiri(metin: _tutarHatasi!),
        const SipFormEtiket('Açıklama (zorunlu)'),
        SipInput(
          controller: _not,
          ipucu: 'Ör. eksik yazılan tutar, iade, pazarlık',
          hata: _notHatasi != null,
          onChanged: (_) => setState(() => _notHatasi = null),
        ),
        if (_notHatasi != null) SipHataSatiri(metin: _notHatasi!),
        if (alacakliOlacak)
          Padding(
            padding: const EdgeInsets.only(top: SipSpace.md),
            child: SipHataSatiri(
              metin: 'Bu düzeltmeyle müşteri alacaklı duruma geçecek',
              renk: t.muted,
              ikon: SipIcons.info,
            ),
          ),
        const SizedBox(height: 18),
        SipButon(
          etiket: 'Düzeltmeyi Kaydet',
          ikon: SipIcons.check,
          yukleniyor: _calisiyor,
          onTap: _kaydet,
        ),
      ],
    );
  }
}

/// Serbest bakiye düzeltmesi — mevcut bir kaydı TERS ÇEVİRMEZ, imzalı yeni bir `correction`
/// satırı ekler (append-only). Outbox olayı ve bakiye önbelleği [writeLedgerEntry] içinde,
/// AYNI transaction'da kurulur.
///
/// GEÇİCİ: `LedgerRepository.duzeltme()` bir `reversesEntryId` zorunlu kılıyor; serbest düzeltme
/// için repo metodu `backend` ajanından istendi (`bakiyeDuzelt`). O gelince burası ona devreder.
Future<String> bakiyeDuzeltmesiYaz(
  AppDatabase db,
  String customerId,
  int imzaliKurus,
  String not,
) async {
  final meta = await db.syncState();
  final at = correctedNowIso(meta.serverTimeOffsetMs);
  late String id;
  await db.transaction(() async {
    id = await writeLedgerEntry(
      db,
      entryType: 'correction',
      amountKurus: imzaliKurus,
      customerId: customerId,
      collectedByUserId: meta.userId,
      note: not,
      occurredAt: at,
      deviceId: meta.deviceId,
    );
  });
  return id;
}
