// AYARLAR → TAHSİLAT — paranın nasıl tahsil edildiğine dair ayarlar.
//
// ══ NEDEN İŞLETME PROFİLİNDEN ÇIKTI (kullanıcı eleştirisi 2026-08-13) ══════════════════════
// IBAN, IBAN alıcı adı ve fiş notu, "İşletme Profili" adlı TEK bir devasa formun içinde
// duruyordu — ad, yetkili, telefon, adres, vergi dairesi ve çalışma saatleriyle aynı sayfada.
// Kullanıcının tespiti şuydu: bunların İşletme kimliğiyle hiçbir ilgisi yok.
//
// Doğruydu. "İşletme" sorusu **biz kimiz**dir (unvan, iletişim, vergi, saatler). IBAN ise
// **parayı nasıl alıyoruz** sorusudur ve zamanla büyüyecek bir başlıktır: fiş/makbuz, ikinci
// hesap, ödeme yöntemleri hep buraya girer. Tek forma sıkıştırmak, her yeni ayarı bir öncekinin
// üstüne yığmak demekti.
//
// ⚠️ KISMİ KAYIT GÜVENLİDİR: `TenantSettingsRepository.save` artık `Value.absent()` sentineli
// kullanıyor, yani bu ekran YALNIZ kendi alanlarını gönderir ve işletme adına, vergi numarasına
// ya da kurye yetkilerine DOKUNMAZ. Bölme ancak bu temel değiştikten sonra güvenli oldu —
// öncesinde her ekran diğer 14 alanı elle taşımak zorundaydı (gerekçe repo doc'unda).

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/app_database.dart';
import '../../../repo/tenant_settings_repository.dart';
import '../../../theme/components/atoms.dart';
import '../../../theme/components/overlays.dart';
import '../../../theme/components/states.dart';
import '../../../theme/tokens.dart';
import '../../../theme/typography.dart';
import '../../customers/borc_hatirlatma.dart' show ibanOdemeBlogu;
import '../iban.dart';
import '../isletme_profili_ekrani.dart' show profilSaltOkunurUyarisi;

class TahsilatAyarlariEkrani extends StatefulWidget {
  const TahsilatAyarlariEkrani({super.key, required this.db, this.writable = true});

  final AppDatabase db;
  final bool writable;

  @override
  State<TahsilatAyarlariEkrani> createState() => _TahsilatAyarlariEkraniState();
}

class _TahsilatAyarlariEkraniState extends State<TahsilatAyarlariEkrani> {
  late final _repo = TenantSettingsRepository(widget.db);
  late final Future<TenantSetting?> _veri = _repo.get();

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
            SipUst(baslik: 'Tahsilat', onGeri: () => Navigator.of(context).maybePop()),
            Expanded(
              child: FutureBuilder<TenantSetting?>(
                future: _veri,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const SipGovde(children: [SipIskelet(adet: 3)]);
                  }
                  return _Form(repo: _repo, satir: snap.data, writable: widget.writable);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form({required this.repo, required this.satir, required this.writable});

  final TenantSettingsRepository repo;
  final TenantSetting? satir;
  final bool writable;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _iban = TextEditingController(text: ibanOkunur(widget.satir?.iban));
  late final _alici = TextEditingController(text: widget.satir?.ibanOwnerName ?? '');

  String? _ibanHata;
  bool _kaydediyor = false;

  @override
  void dispose() {
    _iban.dispose();
    _alici.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    if (_kaydediyor) return;
    if (!widget.writable) {
      SipToast.goster(context, profilSaltOkunurUyarisi);
      return;
    }

    final hata = ibanHatasi(_iban.text);
    if (hata != null) {
      setState(() => _ibanHata = hata);
      return;
    }

    setState(() => _kaydediyor = true);
    // YALNIZ BU EKRANIN ALANLARI gönderilir. Fiş notu BİLEREK dışarıda: alan pasif olduğu için
    // kullanıcı onu değiştiremez ve göndermek, "dokunulmayan alan taşınır" kuralını gereksiz
    // yere sınamak olurdu.
    await widget.repo.save(
      iban: Value(ibanNormal(_iban.text.trim())),
      ibanOwnerName: Value(_bosNull(_alici.text)),
    );
    if (!mounted) return;
    setState(() => _kaydediyor = false);
    SipToast.goster(context, 'Tahsilat bilgileri kaydedildi');
  }

  String? _bosNull(String s) => s.trim().isEmpty ? null : s.trim();

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipGovde(
      children: [
        const SipBolumBaslik('Havale ve EFT', ustBosluk: 18),
        // ALICI ADI IBAN'IN HEMEN ALTINDA (kullanıcı isteği 2026-08-06): hesap sahibi çoğu zaman
        // ŞAHIS adıdır; banka uygulaması havale ekranında ad soyad ister.
        SipFormGrubu(children: [
          SipFormSatiri(
            etiket: 'IBAN',
            ikon: 'Landmark',
            controller: _iban,
            ipucu: 'TR00 0000 0000 0000 0000 0000 00',
            girdiFiltreleri: [IbanBicimi()],
            buyukHarfKipi: TextCapitalization.characters,
            sesli: false,
            hata: _ibanHata,
            onChanged: (_) {
              if (_ibanHata != null) setState(() => _ibanHata = null);
            },
          ),
          SipFormSatiri(
            etiket: 'IBAN alıcı adı',
            ikon: 'UserRound',
            controller: _alici,
            ipucu: 'Hesap sahibinin adı soyadı',
          ),
        ]),

        // ÖNİZLEME (dilim 8, prototip): borç hatırlatmasına GERÇEKTE eklenen blok, yazdıkça
        // değişir. Uydurma örnek metin değil, `ibanOdemeBlogu`nun kendi çıktısıdır.
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text('Hatırlatma mesajında böyle görünür',
              style: SipText.metin(12.5, w: 600).copyWith(color: t.muted)),
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_iban, _alici]),
          builder: (context, _) {
            final blok = ibanOdemeBlogu(
              iban: ibanNormal(_iban.text.trim()),
              aliciAdi: _alici.text,
              isletmeAdi: widget.satir?.businessName,
            );
            return Align(
              alignment: Alignment.centerLeft,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 320),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFFDCF8C6),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Text(
                  blok.isEmpty ? 'IBAN girilmedi, mesajda hesap bilgisi çıkmaz' : blok,
                  style: SipText.metin(13.5, w: 500, h: 1.45)
                      .copyWith(color: const Color(0xFF111111)),
                ),
              ),
            );
          },
        ),

        // FİŞ ALT NOTU hâlâ PASİF — `receipt_note` kolonunu okuyan hiçbir çıktı yok.
        const SizedBox(height: 20),
        Opacity(
          opacity: 0.7,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: t.surface2,
              borderRadius: const BorderRadius.all(Radius.circular(22)),
            ),
            child: Row(children: [
              SipIkonKutu(ikon: 'ReceiptText', cap: 40, ikonBoyut: 18, zemin: t.surface, radius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Fiş alt notu', style: SipText.metin(15, w: 700).copyWith(color: t.ink)),
                  Text('Teslim fişi özelliğiyle birlikte açılacak',
                      style: SipText.metin(12.5, w: 500).copyWith(color: t.muted)),
                ]),
              ),
            ]),
          ),
        ),

        Padding(
          padding: const EdgeInsets.only(top: SipSpace.govde),
          child: SipButon(
            etiket: 'Kaydet',
            onTap: _kaydet,
            yukleniyor: _kaydediyor,
            yukseklik: SipButonBoy.buyuk,
          ),
        ),
      ],
    );
  }
}

/// IBAN alanı biçimlendirici: harfleri büyütür, IBAN'da yeri olmayan karakterleri düşürür.
///
/// Boşluğa İZİN VERİLİR (silinmez): bayi hesabını bankadan gördüğü gibi "TR12 3456 …" yazar ve
/// kendi yazdığını okuyabilmelidir. Boşluk yalnız KAYDEDERKEN atılır — saklama biçimi tektir.
///
/// İŞLETME PROFİLİNDEN BURAYA TAŞINDI (2026-08-13): IBAN'ın yazıldığı tek ekran artık burası.
class IbanBicimi extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue eski, TextEditingValue yeni) {
    final temiz = yeni.text.toUpperCase().replaceAll(RegExp(r'[^0-9A-Z ]'), '');
    if (temiz == yeni.text) return yeni;
    // İmleç, düşen karakter sayısı kadar geri alınır; yoksa kullanıcı yazdıkça imleç sona atlar.
    final fark = yeni.text.length - temiz.length;
    final konum = (yeni.selection.baseOffset - fark).clamp(0, temiz.length);
    return TextEditingValue(
      text: temiz,
      selection: TextSelection.collapsed(offset: konum),
    );
  }
}
