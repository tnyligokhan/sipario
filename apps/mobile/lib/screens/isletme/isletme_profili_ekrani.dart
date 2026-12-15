// İŞLETME KİMLİĞİ ekranı — "biz kimiz" sorusunun tek cevabı.
//
// Kimlik · iletişim · adres · vergi · çalışma saatleri. Kalıcılık `tenant_settings`
// tablosunda TEK SATIR (id=1) olarak durur ve outbox'tan sunucuya LWW upsert ile gider.
//
// ══ NE BURADA DEĞİL, NEDEN (kullanıcı eleştirisi 2026-08-13) ═══════════════════════════════
// Bu ekran bir zamanlar YEDİ ayrı konuyu tek forma yığıyordu: kimlik, iletişim, vergi, saatler,
// IBAN, hatırlatma şablonu ve fiş notu. Kullanıcının tespiti şuydu: *"İşletme Kimliği düzenleme
// içerisindeki birçok şey orada olmasa da olur... mesaj şablonları ilerleyen zamanlarda artacak,
// orada olmaya devam mı edecek? Fiş bölümü özellikle — bunların İşletme altında olmasının
// mantığı yok."* Doğruydu ve asıl sorun uzunluk değil BÜYÜME YÖNÜYDÜ: şablon sayısı arttıkça
// vergi numarası bir metin duvarının içinde kaybolacaktı.
//
//   IBAN + fiş notu  → `ayarlar/tahsilat_ayarlari_ekrani.dart`   ("parayı nasıl alıyoruz")
//   hatırlatma metni → `ayarlar/mesaj_sablonlari_ekrani.dart`    (N şablona göre kurulmuş liste)
//
// Bölme ancak `TenantSettingsRepository.save` kısmi güncellemeye (`Value.absent()`) geçtikten
// SONRA güvenli oldu: öncesinde her ekran diğer 13 alanı elle taşımak zorundaydı ve birini
// unutmak bayinin IBAN'ını sessizce siliyordu.
//
// FİRMA KODU SUNUCU SAHİPLİDİR: kullanıcılar onunla giriş yapar, cihazdan değiştirilemez.
// Formda alan olarak değil, koyu hero blokta salt-okunur + kopyalanabilir gösterilir.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_database.dart';
import '../../repo/tenant_settings_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'dukkan_konumu_penceresi.dart';
import 'isletme_atomlari.dart';

// Geriye dönük yeniden dışa aktarım: IBAN yardımcılarını bu dosyadan alan çağıranlar var.
export 'iban.dart' show ibanNormal, ibanOkunur;

/// Salt-okunur kip uyarısı — diğer işletme ekranlarıyla aynı dil.
/// Metin GENELDİR ("ayarlar"), tek bir formun adını taşımaz: aynı uyarıyı Tahsilat ve Mesajlar
/// ekranları da gösteriyor ve "işletme profili değiştirilemez" demek, IBAN'ı düzenlemeye çalışan
/// bayiye yanlış ekranın adını söylerdi.
const String profilSaltOkunurUyarisi = 'Aboneliğiniz sona erdiği için ayarlar değiştirilemiyor';

/// Ekranın açılışta ihtiyaç duyduğu her şey: kayıtlı satır + sunucu sahipli firma kodu.
class IsletmeProfilVerisi {
  const IsletmeProfilVerisi({required this.satir, required this.firmaKodu});

  final TenantSetting? satir;
  final String? firmaKodu;
}

class IsletmeProfiliEkrani extends StatefulWidget {
  const IsletmeProfiliEkrani({super.key, required this.db, this.writable = true});

  final AppDatabase db;

  /// Abonelik salt-okunur kipinde false — profil okunur, kaydedilemez.
  final bool writable;

  @override
  State<IsletmeProfiliEkrani> createState() => _IsletmeProfiliEkraniState();
}

class _IsletmeProfiliEkraniState extends State<IsletmeProfiliEkrani> {
  late final TenantSettingsRepository _repo = TenantSettingsRepository(widget.db);
  late final Future<IsletmeProfilVerisi> _veri = _yukle();

  Future<IsletmeProfilVerisi> _yukle() async {
    final satir = await _repo.get();
    final sunucu = await _repo.readOnlyServerFields();
    return IsletmeProfilVerisi(satir: satir, firmaKodu: sunucu.tenantCode);
  }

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
            SipUst(
              baslik: 'İşletme kimliği',
              onGeri: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: FutureBuilder<IsletmeProfilVerisi>(
                future: _veri,
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const SipGovde(children: [SipIskelet(adet: 4)]);
                  }
                  return _Form(
                    repo: _repo,
                    veri: snap.data!,
                    writable: widget.writable,
                  );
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
  const _Form({required this.repo, required this.veri, required this.writable});

  final TenantSettingsRepository repo;
  final IsletmeProfilVerisi veri;
  final bool writable;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _alanlar = <String, TextEditingController>{
    'ad': TextEditingController(text: widget.veri.satir?.businessName ?? ''),
    'sahip': TextEditingController(text: widget.veri.satir?.ownerName ?? ''),
    'telefon': TextEditingController(text: widget.veri.satir?.phone ?? ''),
    'whatsapp': TextEditingController(text: widget.veri.satir?.whatsapp ?? ''),
    'adres': TextEditingController(text: widget.veri.satir?.addressText ?? ''),
    'vergiDairesi': TextEditingController(text: widget.veri.satir?.taxOffice ?? ''),
    'vergiNo': TextEditingController(text: widget.veri.satir?.taxNumber ?? ''),
    'acilis': TextEditingController(text: widget.veri.satir?.opensAt ?? '08:00'),
    'kapanis': TextEditingController(text: widget.veri.satir?.closesAt ?? '19:00'),
  };

  /// Açık günler, Pazartesiden (dilim 8). Kayıt yoksa her gün açık.
  late final List<bool> _gunler = calismaGunleriCoz(widget.veri.satir?.workingDays);

  Map<String, String> _hata = const {};
  bool _kaydediyor = false;

  @override
  void dispose() {
    for (final c in _alanlar.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _metin(String anahtar) => _alanlar[anahtar]!.text.trim();

  void _temizle() {
    if (_hata.isNotEmpty) setState(() => _hata = const {});
  }

  Future<void> _kaydet() async {
    if (_kaydediyor) return;
    if (!widget.writable) {
      SipToast.goster(context, profilSaltOkunurUyarisi);
      return;
    }

    final hatalar = isletmeProfilHatalari({
      for (final girdi in _alanlar.entries) girdi.key: girdi.value.text,
    });
    if (hatalar.isNotEmpty) {
      setState(() => _hata = hatalar);
      return;
    }

    setState(() => _kaydediyor = true);
    // YALNIZ KİMLİK ALANLARI gönderilir. IBAN, hatırlatma şablonu ve fiş notu artık kendi
    // ekranlarında ve `Value.absent()` sayesinde bu kayıt onlara DOKUNMAZ — iki ekranın aynı
    // satırı çevrimdışı yazması artık birbirini ezmez.
    await widget.repo.save(
      businessName: Value(_metin('ad')),
      ownerName: Value(_metin('sahip')),
      phone: Value(_metin('telefon')),
      whatsapp: Value(_bosNull('whatsapp')),
      addressText: Value(_bosNull('adres')),
      taxOffice: Value(_bosNull('vergiDairesi')),
      taxNumber: Value(_bosNull('vergiNo')),
      opensAt: Value(_metin('acilis')),
      closesAt: Value(_metin('kapanis')),
      workingDays: Value(_gunler.map((a) => a ? '1' : '0').join()),
    );
    if (!mounted) return;
    setState(() => _kaydediyor = false);
    SipToast.goster(context, 'İşletme kimliği kaydedildi');
  }

  /// Boş metin null olarak yazılır — "girilmedi" ile "boş bırakıldı" aynı şey, kolon nullable.
  String? _bosNull(String anahtar) {
    final s = _metin(anahtar);
    return s.isEmpty ? null : s;
  }

  Future<void> _kodKopyala(String kod) async {
    await Clipboard.setData(ClipboardData(text: kod));
    if (mounted) SipToast.goster(context, 'Firma kodu kopyalandı');
  }

  @override
  Widget build(BuildContext context) {
    final kod = widget.veri.firmaKodu;
    final t = context.sip;
    return SipGovde(
      children: [
        const SizedBox(height: SipSpace.sm),
        // KİMLİK KARTI (dilim 8, prototip `BusinessPage`): ad + yetkili canlı, altında firma kodu.
        ListenableBuilder(
          listenable: Listenable.merge(
              [_alanlar['ad']!, _alanlar['sahip']!, _alanlar['telefon']!]),
          builder: (context, _) => FirmaKoduKarti(
            kod: kod,
            ad: _metin('ad'),
            alt: [_metin('sahip'), if (_metin('telefon').isNotEmpty) sipTelefon(_metin('telefon'))].where((e) => e.isNotEmpty).join(' · '),
            onKopyala: kod == null ? null : () => _kodKopyala(kod),
          ),
        ),

        // Yıldız = zorunlu alan. İşaret olmadan kullanıcı hangi alanı boş bırakabileceğini
        // ancak Kaydet'e basıp hata alınca öğreniyordu.
        const SizedBox(height: 26),
        SipFormGrubu(baslik: 'Kimlik', children: [
          _alan('ad', 'İşletme adı *', 'Örn. Merkez Bayi', ikon: 'Store'),
          _alan('sahip', 'Yetkili *', 'Ad soyad', ikon: 'UserRound'),
        ]),
        const SizedBox(height: 26),
        SipFormGrubu(baslik: 'İletişim', children: [
          _alan('telefon', 'Telefon *', '0242 000 00 00', ikon: 'Phone', telefon: true),
          _alan('whatsapp', 'WhatsApp hattı', 'Boş bırakılabilir',
              ikon: 'MessageCircle', telefon: true),
          // İPUCU FİŞ VAAT ETMEZ (2026-08-13): uygulamada fiş diye bir çıktı yok.
          _alan('adres', 'Adres', 'Dükkân adresi', ikon: 'MapPin'),
        ]),
        // DÜKKÂN KONUMU (2026-12-16): formun Kaydet'ini beklemez, seçilince yazılır.
        const SizedBox(height: 10),
        DukkanKonumuSatiri(repo: widget.repo, adres: () => _metin('adres'),
            writable: widget.writable, saltOkunurUyarisi: profilSaltOkunurUyarisi),

        // ÇALIŞMA GÜNLERİ (dilim 8): yedi gün düğmesi, kayıt `working_days`a yazılır.
        const SizedBox(height: 26),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text('Çalışma saatleri',
              style: SipText.metin(12.5, w: 700).copyWith(color: t.muted)),
        ),
        GunSecici(
          gunler: _gunler,
          onDegis: (i) => setState(() => _gunler[i] = !_gunler[i]),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: SipFormGrubu(children: [
            _alan('acilis', 'Açılış', '08:00', ikon: 'Sunrise', saat: true),
          ])),
          const SizedBox(width: 10),
          Expanded(
              child: SipFormGrubu(children: [
            _alan('kapanis', 'Kapanış', '19:00', ikon: 'Sunset', saat: true),
          ])),
        ]),
        if (_hata['saat'] != null) AlanNotu(_hata['saat']!),
        ListenableBuilder(
          listenable: Listenable.merge([_alanlar['acilis']!, _alanlar['kapanis']!]),
          builder: (context, _) => Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(
              calismaOzeti(_gunler, _metin('acilis'), _metin('kapanis')),
              style: SipText.metin(12.5, w: 500).copyWith(color: t.muted),
            ),
          ),
        ),

        const SizedBox(height: 26),
        SipFormGrubu(baslik: 'Vergi', not: 'İsteğe bağlı', children: [
          _alan('vergiDairesi', 'Vergi dairesi', 'Örn. Muratpaşa', ikon: 'Landmark'),
          _alan('vergiNo', 'Vergi no', '10 ya da 11 hane', ikon: 'Hash', telefon: true),
        ]),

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

  Widget _alan(
    String anahtar,
    String etiket,
    String ipucu, {
    required String ikon,
    bool telefon = false,
    bool saat = false,
  }) =>
      SipFormSatiri(
        etiket: etiket,
        ikon: ikon,
        controller: _alanlar[anahtar]!,
        ipucu: ipucu,
        klavye: saat ? TextInputType.datetime : (telefon ? TextInputType.phone : null),
        girdiFiltreleri:
            saat ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9:]'))] : null,
        sesli: telefon || saat ? false : null,
        hata: saat ? null : _hata[anahtar],
        onChanged: (_) => _temizle(),
      );
}

/// "Her gün 08:00–19:00 arası açık" / "Haftada 6 gün …". SAF, testle sınanır.
String calismaOzeti(List<bool> gunler, String acilis, String kapanis) {
  final n = gunler.where((g) => g).length;
  if (n == 0) return 'Açık gün seçilmedi';
  final gun = n == 7 ? 'Her gün' : 'Haftada $n gün';
  return '$gun $acilis–$kapanis arası açık';
}

/// Yedi gün düğmesi; açık gün koyu, kapalı gün soluk.
class GunSecici extends StatelessWidget {
  const GunSecici({super.key, required this.gunler, required this.onDegis});

  static const kisaAdlar = ['Pzt', 'Sal', 'Çar', 'Prş', 'Cum', 'Cmt', 'Paz'];
  static const adlar = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

  final List<bool> gunler;
  final ValueChanged<int> onDegis;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Row(children: [
      for (var i = 0; i < 7; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            button: true,
            selected: gunler[i],
            label: '${adlar[i]} ${gunler[i] ? 'açık' : 'kapalı'}',
            excludeSemantics: true,
            child: SipDokun(
              onTap: () => onDegis(i),
              zemin: gunler[i] ? t.ink : t.surface,
              golge: gunler[i] || t.koyu ? null : SipGolge.soft,
              radius: const BorderRadius.all(Radius.circular(14)),
              child: SizedBox(
                height: 44,
                child: Center(
                  child: Text(kisaAdlar[i],
                      style: SipText.metin(12.5, w: 700)
                          .copyWith(color: gunler[i] ? t.surface : t.faint)),
                ),
              ),
            ),
          ),
        ),
      ],
    ]);
  }
}

/// CSS `.fk-kart` — koyu hero blok: "FİRMA KODU" + kod + Kopyala.
class FirmaKoduKarti extends StatelessWidget {
  const FirmaKoduKarti({super.key, required this.kod, this.onKopyala, this.ad = '', this.alt = ''});

  final String? kod;
  final VoidCallback? onKopyala;

  /// İşletme adı ve "yetkili · telefon"; boşsa yer tutucu yazılır.
  final String ad;
  final String alt;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: t.hero,
        borderRadius: const BorderRadius.all(Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ad.isEmpty ? 'İşletme adı' : ad,
              style: SipText.metin(22, w: 800)
                  .copyWith(color: SipTokens.onHero, letterSpacing: -0.5, height: 1.15)),
          const SizedBox(height: 2),
          Text(alt.isEmpty ? 'Yetkili' : alt,
              style: SipText.metin(13, w: 500).copyWith(color: SipTokens.onHeroMid)),
          const SizedBox(height: 16),
          SipDokun(
            onTap: onKopyala,
            zemin: SipTokens.onHeroFill2,
            radius: const BorderRadius.all(Radius.circular(18)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Firma kodu',
                      style: SipText.metin(11, w: 600).copyWith(color: SipTokens.onHeroMid)),
                  Text(kod ?? 'Henüz alınmadı',
                      style: SipText.metin(17, w: 800)
                          .copyWith(color: SipTokens.onHero, letterSpacing: 0.3)),
                ]),
              ),
              if (onKopyala != null)
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: t.butter,
                    borderRadius: const BorderRadius.all(Radius.circular(18)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    SipIcon('Copy', boyut: 14, renk: t.butterInk),
                    const SizedBox(width: 6),
                    Text('Kopyala',
                        style: SipText.metin(12.5, w: 800).copyWith(color: t.butterInk)),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 10),
          Text('Kullanıcılarınız bu kodla giriş yapar, değiştirilemez',
              style: SipText.metin(12, w: 500).copyWith(color: SipTokens.onHeroMid)),
        ],
      ),
    );
  }
}

/// Kimlik doğrulaması — ekrandan BAĞIMSIZ (saf testle sınanır). Alan adı → hata metni.
/// Saat hatası tek anahtarda (`saat`) toplanır: iki alan tek kural, tek satır uyarı.
///
/// IBAN ve ŞABLON KURALLARI BURADAN ÇIKTI (2026-08-13): alanlar kendi ekranlarına taşınınca
/// kuralları da yanlarında gitti — `ibanHatasi` (iban.dart) ve `hatirlatmaSablonuHatasi`
/// (borc_hatirlatma.dart). Kuralı burada bırakmak, artık ÇAĞIRAN OLMAYAN bir dal ve testinin
/// koruduğu ölü kod anlamına gelirdi: yeşil kalır ama üründe hiçbir şey doğrulamaz.
Map<String, String> isletmeProfilHatalari(Map<String, String> alanlar) {
  final hatalar = <String, String>{};
  String al(String k) => (alanlar[k] ?? '').trim();
  String haneler(String k) => al(k).replaceAll(RegExp(r'\D'), '');

  if (al('ad').length < 2) hatalar['ad'] = 'İşletme adı girin (en az 2 karakter)';
  if (al('sahip').length < 2) hatalar['sahip'] = 'Yetkili adı girin';

  final tel = haneler('telefon');
  if (tel.length < 10 || tel.length > 11) {
    hatalar['telefon'] = 'Geçerli telefon girin (10-11 hane)';
  }

  final wa = haneler('whatsapp');
  if (al('whatsapp').isNotEmpty && (wa.length < 10 || wa.length > 11)) {
    hatalar['whatsapp'] = 'Geçerli numara girin ya da boş bırakın';
  }

  final vno = al('vergiNo');
  if (vno.isNotEmpty && !RegExp(r'^\d{10,11}$').hasMatch(vno)) {
    hatalar['vergiNo'] = 'Vergi no 10-11 rakam olmalı';
  }

  if (!_saatGecerli(al('acilis')) || !_saatGecerli(al('kapanis'))) {
    hatalar['saat'] = 'Saatleri SS:DD biçiminde girin';
  }

  return hatalar;
}

bool _saatGecerli(String s) {
  final m = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(s);
  if (m == null) return false;
  final saat = int.parse(m.group(1)!);
  final dakika = int.parse(m.group(2)!);
  return saat < 24 && dakika < 60;
}
