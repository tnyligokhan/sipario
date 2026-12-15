// AYARLAR — tek sayfa, aranabilir (dilim 8, prototip `SettingsPage`, 2026-12-15).
//
// ══ NEDEN TEK SAYFA ═══════════════════════════════════════════════════════════════════════
// 2026-08-13'te ayarlar dört sayfalık bir hub'a bölünmüştü (Hesap · Uygulama · Bildirimler ·
// Hakkında) ve işletme ayarları çekmecede ayrı bir hub'daydı. Yeni arayüzde bayi bir ayarı
// ARAYARAK bulur ("iban", "ses", "kurye"): bütün ayarlar gruplanmış tek listededir, arama
// kutusu listeyi süzer. Sayfalar kalmadı, satırlar kaldı; her satır yine kendi ekranını açar
// ya da yerinde anahtar çevirir.
//
// ROL: İşletme, Tanımlamalar (mesaj/gider), Ekip ve kısayollar yalnız patrona görünür. Ürünler
// ve muaf numaralar yetkiye bağlıdır. Bildirimler, Uygulama ve Hesap herkese açıktır.
//
// ══ MAĞAZA KURALI (pazarlıksız) ═══════════════════════════════════════════════════════════
// Ayarların HİÇBİR satırında abonelik / ödeme / satın alma / fiyat / üyelik bağlantısı OLAMAZ.
// Lisans yalnız NÖTR bir bilgi satırıdır (Hakkında). Yasaklı sözcük testi bütün sayfayı tarar.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/gider_kategorileri.dart';
import '../../rehber/rehber_hedef.dart';
import '../../rehber/rehber_modeli.dart';
import '../../rehber/rehber_sahne.dart';
import '../../repo/team.dart' show RolYetkileri;
import '../../repo/tenant_settings_repository.dart';
import '../../sync/yenileme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../cagri/arayan_tanima_ayari.dart';
import 'ayarlar/ayar_ogeleri.dart';
import 'ayarlar/ayar_ozeti.dart';
import 'ayarlar/bildirim_ayarlari_ekrani.dart';
import 'ayarlar/hakkinda_ekrani.dart';
import 'ayarlar/tahsilat_ayarlari_ekrani.dart';
import 'ayarlar/uygulama_ayarlari_ekrani.dart';
import 'hazirlanan_urun_ayari.dart';
import 'iban.dart';
import 'isletme_atomlari.dart';
import 'siparis_kodu_ayari.dart';

export 'ayarlar/ayar_ogeleri.dart' show AyarHedefi;
// Sürüm/lisans metinleri Hakkında sayfasındadır ama testler onları buradan import eder.
export 'ayarlar/hakkinda_ekrani.dart' show lisansMetni, siparioSurumunuOku, HakkindaKarti;

class AyarlarEkrani extends StatefulWidget {
  const AyarlarEkrani({
    super.key,
    required this.db,
    required this.yetki,
    this.rol,
    this.writable = true,
    this.onHedef,
    this.onSihirbaz,
    this.onOlcumler,
    this.koyuTema,
    this.onTema,
    this.arayanDurumu = arayanTanimaHazirMi,
  });

  final AppDatabase db;

  /// Rol + kurye izinlerinden türeyen yetki kümesi (kabuktan gelir). Zorunlu: nullable
  /// varsayılan bir kez yetki genişlemesine dönüşmüştü (2026-08-13).
  final RolYetkileri yetki;

  /// `patron|operator|kurye`.
  final String? rol;

  /// Abonelik bittiyse false: anahtarlar çevrilmez.
  final bool writable;

  /// Kabuğun açtığı sayfalar (kapılar orada). Verilmezse o satırlar dokunuşta bir şey yapmaz.
  final ValueChanged<AyarHedefi>? onHedef;

  /// Kurulum sihirbazı; dönünce arayan tanıma durumu yeniden okunur.
  final Future<void> Function()? onSihirbaz;

  /// Faz 0 gecikme ölçümleri — satır yalnız hata ayıklama derlemesinde çizilir.
  final VoidCallback? onOlcumler;

  final ValueListenable<bool>? koyuTema;
  final ValueChanged<bool>? onTema;

  /// Test dikişi: arayan tanıma izinlerinin durumu. null = bilinmiyor, kart çizilmez.
  final Future<bool?> Function() arayanDurumu;

  @override
  State<AyarlarEkrani> createState() => _AyarlarEkraniState();
}

class _AyarlarEkraniState extends State<AyarlarEkrani> {
  final _arama = TextEditingController();
  String _q = '';
  bool? _arayanHazir;

  late final Stream<AyarOzeti> _ozet = watchAyarOzeti(widget.db);
  late final Stream<TenantSetting?> _ayar = TenantSettingsRepository(widget.db).watch();

  bool get _patron => widget.rol == 'patron';

  @override
  void initState() {
    super.initState();
    unawaited(_arayaniOku());
  }

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  Future<void> _arayaniOku() async {
    final h = await widget.arayanDurumu();
    if (mounted) setState(() => _arayanHazir = h);
  }

  Future<void> _sihirbaz() async {
    final s = widget.onSihirbaz;
    if (s == null) {
      SipToast.goster(context, 'Kurulum sihirbazı şu an açılamıyor');
      return;
    }
    await s();
    await _arayaniOku();
  }

  void _hedef(AyarHedefi h) => widget.onHedef?.call(h);

  void _ac(Widget ekran) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ekran));

  Future<void> _tekKisilik(bool acik) async {
    if (!widget.writable) {
      SipToast.goster(context, 'Ayar şu an değiştirilemiyor');
      return;
    }
    await TenantSettingsRepository(widget.db).tekKisilikKaydet(acik);
  }

  List<AyarOgesi> _ogeler(AyarOzeti o, TenantSetting? a) {
    final y = widget.yetki;
    final iban = ibanOkunur(a?.iban);
    final alici = (a?.ibanOwnerName ?? '').trim();
    final ad = (a?.businessName ?? '').trim();
    final tek = a?.soloBusiness ?? false;
    final gider = GiderKategorileri.coz(a?.expenseCategoriesJson).adlar.length;
    AyarOgesi satir(String grup, String ikon, String baslik, String alt, VoidCallback onTap,
            {String anahtar = ''}) =>
        AyarOgesi(
          grup: grup,
          baslik: baslik,
          alt: alt,
          anahtar: anahtar,
          kur: (_) => AyarSatiri(ikon: ikon, baslik: baslik, altBaslik: alt, onTap: onTap),
        );

    return [
      if (_patron) ...[
        satir('İşletme', 'Store', 'İşletme kimliği',
            ad.isEmpty ? 'Ad, adres, çalışma saatleri, vergi' : '$ad, çalışma saatleri, vergi',
            () => _hedef(AyarHedefi.isletme),
            anahtar: 'ad adres telefon vergi saat firma kodu gün'),
        satir(
            'İşletme',
            'Landmark',
            'Tahsilat bilgileri',
            iban.isEmpty
                ? 'IBAN girilmedi'
                : (alici.isEmpty ? 'IBAN girildi, alıcı adı eksik' : 'IBAN ve alıcı adı girildi'),
            () => _ac(TahsilatAyarlariEkrani(db: widget.db, writable: widget.writable)),
            anahtar: 'iban havale eft banka'),
        AyarOgesi(
          grup: 'İşletme',
          baslik: 'Sipariş satırındaki kod',
          anahtar: 'numara müşteri kodu sipariş kodu',
          kur: (_) => SiparisKoduSatiri(db: widget.db, writable: widget.writable),
        ),
        AyarOgesi(
          grup: 'İşletme',
          baslik: 'Tek kişilik işletme',
          alt: 'Kurye adımları gizlenir, teslimi siz yaparsınız',
          anahtar: 'kurye solo',
          kur: (_) => AyarSatiri(
            ikon: 'User',
            baslik: 'Tek kişilik işletme',
            altBaslik: 'Kurye adımları gizlenir, teslimi siz yaparsınız',
            onTap: () => _tekKisilik(!tek),
            sag: SipKnob(acik: tek),
          ),
        ),
        AyarOgesi(
          grup: 'İşletme',
          baslik: 'Ürün içerikleri',
          alt: 'Hazırlanan ürünlerde malzeme seçimi',
          anahtar: 'malzeme reçete hazırlanan dönerci',
          kur: (_) => HazirlananUrunSatiri(db: widget.db, writable: widget.writable),
        ),
      ],
      if (y.urunYonetimi)
        satir('Tanımlamalar', 'Package', 'Ürünler', '${o.urun} ürün',
            () => _hedef(AyarHedefi.urunler),
            anahtar: 'katalog stok kategori barkod'),
      if (_patron) ...[
        satir('Tanımlamalar', 'MessageSquareText', 'Mesaj şablonları',
            'WhatsApp hazır metinleri', () => _hedef(AyarHedefi.mesajlar),
            anahtar: 'whatsapp sms hatırlatma mesaj'),
        satir('Tanımlamalar', 'Tags', 'Gider kategorileri', '$gider kategori',
            () => _hedef(AyarHedefi.giderKategorileri),
            anahtar: 'gider yakıt'),
      ],
      if (y.muafTelefonYonetimi)
        satir('Tanımlamalar', 'PhoneOff', 'Muaf numaralar',
            o.muaf == 0 ? 'Kart çıkmayacak numara yok' : '${o.muaf} numarada kart çıkmaz',
            () => _hedef(AyarHedefi.muaf),
            anahtar: 'arama kart çıkmasın'),
      if (_patron) ...[
        satir('Ekip', 'Moped', 'Kuryeler',
            o.aktifKurye == 0 ? 'Henüz kurye yok' : '${o.aktifKurye} aktif kurye',
            () => _hedef(AyarHedefi.kuryeler),
            anahtar: 'kurye ekle parola'),
        satir('Ekip', 'ShieldUser', 'Kurye yetkileri',
            'Kuryelerin görebildiği ve yapabildiği işler', () => _hedef(AyarHedefi.kuryeYetkileri),
            anahtar: 'izin yetki iskonto maske'),
      ],
      satir('Bildirimler', 'Bell', 'Bildirim tercihleri',
          'Hangi bildirimler gelsin, ne zaman sussun',
          () => _ac(BildirimAyarlariEkrani(yoneticiMi: widget.rol != 'kurye')),
          anahtar: 'bildirim sessiz ses'),
      AyarOgesi(
        grup: 'Uygulama',
        baslik: 'Arayan tanıma',
        anahtar: 'çağrı kart arayan',
        kur: (_) => const ArayanTanimaSatiri(),
      ),
      AyarOgesi(
        grup: 'Uygulama',
        baslik: 'Tutamaç sağda',
        alt: 'Siparişleri elle sıralarken',
        anahtar: 'sıralama solak sürükleme',
        kur: (_) => const TutamacSatiri(),
      ),
      AyarOgesi(
        grup: 'Uygulama',
        baslik: 'Koyu tema',
        alt: 'Gece kullanımında gözü yormaz',
        anahtar: 'karanlık gece tema görünüm',
        kur: (_) => KoyuTemaSatiri(koyuTema: widget.koyuTema, onTema: widget.onTema),
      ),
      satir('Uygulama', 'PhoneIncoming', 'Arayan tanıma kurulumu',
          'Telefon izinlerini adım adım yeniden ver', _sihirbaz,
          anahtar: 'izin pil kart çıkmıyor'),
      AyarOgesi(
        grup: 'Uygulama',
        baslik: 'Rehberi baştan göster',
        alt: 'Ekran turları ve ilk adımlar geri gelir',
        anahtar: 'tur yardım',
        kur: (_) => const RehberSifirlaSatiri(),
      ),
      AyarOgesi(
        grup: 'Uygulama',
        baslik: 'Verileri baştan indir',
        alt: 'Müşteri ya da ürün eksik görünüyorsa',
        anahtar: 'senkron eşitleme eksik',
        // İmleci sıfırla, sonra HEMEN bir tur aç: yoksa bayi iki dakikalık zamanlayıcıyı beklerdi.
        kur: (_) => BastanIndirSatiri(onBastanIndir: () async {
          await senkronBastanIndir(widget.db);
          return yenile();
        }),
      ),
      if (kDebugMode && widget.onOlcumler != null)
        satir('Uygulama', 'Clock', 'Gecikme ölçümleri', 'Yalnız geliştirme derlemesinde görünür',
            widget.onOlcumler!),
      satir('Hesap', 'CircleUser', 'Hesap ve cihazlar', 'Oturumunuz ve bağlı telefonlar',
          () => _hedef(AyarHedefi.hesap),
          anahtar: 'parola çıkış cihaz telefon'),
      satir('Hesap', 'CircleHelp', 'Yardım', 'Nasıl yapılır', () => _hedef(AyarHedefi.yardim),
          anahtar: 'destek'),
      satir('Hesap', 'Info', 'Hakkında', 'Sürüm bilgisi ve yenilikler',
          () => _ac(HakkindaEkrani(db: widget.db)),
          anahtar: 'sürüm lisans'),
    ];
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
              baslik: 'Ayarlar',
              onGeri: () => Navigator.of(context).maybePop(),
              sag: const [RehberYardimDugmesi(yuzey: RehberYuzey.ayarlar)],
            ),
            Expanded(
              child: StreamBuilder<AyarOzeti>(
                stream: _ozet,
                builder: (context, oz) => StreamBuilder<TenantSetting?>(
                  stream: _ayar,
                  builder: (context, ay) =>
                      _govde(oz.data ?? const AyarOzeti(), ay.data),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _govde(AyarOzeti o, TenantSetting? a) {
    final t = context.sip;
    final gruplar = AyarListesi(_ogeler(o, a)).gruplar(_q);
    final aramasiz = _q.trim().isEmpty;
    final ibanYok = _patron && ibanOkunur(a?.iban).isEmpty;
    final ad = (a?.businessName ?? '').trim();
    const bosluk = SizedBox(height: 20);

    return SipGovde(children: [
      const SizedBox(height: 4),
      SipArama(
        controller: _arama,
        ipucu: 'Ayar ara, örn. IBAN, ses, kurye',
        onChanged: (v) => setState(() => _q = v),
        onTemizle: () => setState(() => _q = ''),
      ),
      if (aramasiz) ...[
        if (_arayanHazir != null) ...[
          bosluk,
          ArayanDurumKarti(hazir: _arayanHazir!, onTap: _sihirbaz),
        ],
        if (ibanYok) ...[
          bosluk,
          AyarGrubu(baslik: 'İlgilenmeniz gerekenler', renk: t.danger, ogeler: [
            AyarOgesi(
              grup: '',
              baslik: 'IBAN girilmedi',
              kur: (_) => AyarSatiri(
                ikon: 'Landmark',
                baslik: 'IBAN girilmedi',
                altBaslik: 'Borç hatırlatmalarında hesap bilgisi çıkmaz',
                onTap: () => _ac(TahsilatAyarlariEkrani(db: widget.db, writable: widget.writable)),
              ),
            ),
          ]),
        ],
        if (_patron) ...[
          bosluk,
          _kisayollar(ad, o),
        ],
      ],
      if (gruplar.isEmpty) ...[
        bosluk,
        const SipKart(
          child: SipBosDurum(
            ikon: 'SearchX',
            baslik: 'Bu adda ayar yok',
            aciklama: 'Başka bir kelime deneyin ya da Yardım sayfasına bakın',
          ),
        ),
      ],
      for (final (i, g) in gruplar.entries.indexed) ...[
        bosluk,
        if (i == 0)
          RehberHedef(id: 'ayarlar.kart', child: AyarGrubu(baslik: g.key, ogeler: g.value))
        else
          AyarGrubu(baslik: g.key, ogeler: g.value),
      ],
      if (aramasiz) ...[
        bosluk,
        Center(
          child: Text('Ayarlar anında kaydedilir',
              style: SipText.metin(12, w: 500).copyWith(color: t.faint)),
        ),
      ],
      const SizedBox(height: 32),
    ]);
  }

  Widget _kisayollar(String ad, AyarOzeti o) {
    Widget kutu(String ikon, String baslik, String alt, VoidCallback onTap) => Expanded(
          child: AyarKisayolu(ikon: ikon, baslik: baslik, alt: alt, onTap: onTap),
        );
    return Column(children: [
      Row(children: [
        kutu('Store', 'İşletme', ad.isEmpty ? 'Kimlik ve saatler' : ad,
            () => _hedef(AyarHedefi.isletme)),
        const SizedBox(width: 8),
        kutu('Moped', 'Kuryeler', '${o.aktifKurye} aktif', () => _hedef(AyarHedefi.kuryeler)),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        kutu('Bell', 'Bildirimler', 'Ses ve sessiz saatler',
            () => _ac(BildirimAyarlariEkrani(yoneticiMi: widget.rol != 'kurye'))),
        const SizedBox(width: 8),
        kutu('MessageSquareText', 'Mesajlar', 'Hazır metinler',
            () => _hedef(AyarHedefi.mesajlar)),
      ]),
    ]);
  }
}
