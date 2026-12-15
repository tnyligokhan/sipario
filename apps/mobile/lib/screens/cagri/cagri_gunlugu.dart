// Çağrı geçmişi — prototip `CallsPage` (docs/tasarim/sipario-v2.html).
//
// Üstte bugünün özeti (Gelen, Cevapsız, Siparişe dönen), altında Tümü / Cevapsız / Kayıtsız
// süzgeci ve kişi süzgeci (patron "şu kuryenin aramaları" diye bakabilsin, 2026-08-13). Tümü
// görünümünde bugün cevapsız kalıp geri aranmamış çağrılar "Geri aranmayı bekliyor" başlığıyla
// en üste alınır ve aşağıdaki listede tekrar edilmez.
//
// LİSTE BUGÜNLE SINIRLI DEĞİL: son 50 çağrıyı gösterir (eski "Son Aramalar" davranışı; bayi
// "dün kim aramıştı" diye de bakıyor). Özet şeridi ise yalnız bugünü sayar ve "bugün" der.
//
// DOKUNMA KURALI (`onAramaAc`): numara KAYITLIYSA müşteri detayına gidilir, KAYITSIZSA çağrı
// kartı açılır. Karar çağırana (kabuğa) ait; bu ekran yalnız [AramaKaydi] döndürür.
// Satırdaki eylem düğmeleri de kabuğa bırakılır; verilmeyen eylemin düğmesi çizilmez.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../rehber/rehber_hedef.dart';
import '../../rehber/rehber_modeli.dart';
import '../../rehber/rehber_sahne.dart';
import '../../repo/call_log_repository.dart';
import '../../sync/yenileme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/ozet_kutusu.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'cagri_kuyrugu.dart';
import 'cagri_model.dart';
import 'cagri_satiri.dart';
import 'cagri_verisi.dart';

export 'cagri_satiri.dart';
export 'cagri_verisi.dart';

const _suzgecAdlari = ['Tümü', 'Cevapsız', 'Kayıtsız'];

/// Çağrı geçmişi ekranı — SAF GÖRÜNÜM (liste dışarıdan verilir).
/// Veriyle bağlanmış hâli için [CagriGunluguSayfasi].
class CagriGunluguEkrani extends StatelessWidget {
  const CagriGunluguEkrani({
    super.key,
    required this.aramalar,
    this.yukleniyor = false,
    this.onGeri,
    this.onAc,
    this.kisiler = const [],
    this.seciliKullaniciId,
    this.onKullaniciSec,
    this.ozet,
    this.suzgec = CagriSuzgeci.tumu,
    this.onSuzgec,
    this.onGeriAra,
    this.onKaydet,
    this.onSiparis,
  });

  final List<AramaKaydi> aramalar;
  final bool yukleniyor;
  final VoidCallback? onGeri;
  final ValueChanged<AramaKaydi>? onAc;

  /// Süzgeçte listelenecek kullanıcılar. BOŞSA ya da TEK kişilikse şerit HİÇ çizilmez —
  /// tek kişilik bayide "başkasının çağrıları" diye bir kavram yoktur.
  final List<User> kisiler;

  /// null = herkes.
  final String? seciliKullaniciId;
  final ValueChanged<String?>? onKullaniciSec;

  /// Bugünün özeti; null ise üst şerit ve "Geri aranmayı bekliyor" bölümü çizilmez.
  final CagriGunuOzeti? ozet;

  final CagriSuzgeci suzgec;

  /// null ise Tümü / Cevapsız / Kayıtsız şeridi çizilmez.
  final ValueChanged<CagriSuzgeci>? onSuzgec;

  final ValueChanged<AramaKaydi>? onGeriAra;
  final ValueChanged<AramaKaydi>? onKaydet;
  final ValueChanged<AramaKaydi>? onSiparis;

  bool get _kisiSuzgeciVar => onKullaniciSec != null && kisiler.length > 1;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    // Scaffold + SafeArea: ekran tam sayfa PUSH ediliyor; ikisi olmadan başlık durum
    // çubuğunun altına giriyordu (2026-07-28 saha bulgusu).
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SipUst(
              baslik: 'Çağrı geçmişi',
              onGeri: onGeri,
              sag: const [RehberYardimDugmesi(yuzey: RehberYuzey.cagriGunlugu)],
            ),
            Expanded(child: yukleniyor ? const SipIskelet() : _govde(context)),
          ],
        ),
      ),
    );
  }

  Widget _govde(BuildContext context) {
    final t = context.sip;
    final ozet = this.ozet;
    // Bekleyenler yalnız süzülmemiş görünümde öne alınır: Cevapsız süzgecinde zaten listededir,
    // kişi süzgecinde ise bugünün özeti o kişiye göre değil dükkâna göredir.
    final bekleyenler = suzgec == CagriSuzgeci.tumu && seciliKullaniciId == null && ozet != null
        ? ozet.bekleyenler
        : const <AramaKaydi>[];
    final onde = {for (final b in bekleyenler) b.id};
    final liste = [
      for (final a in aramalar)
        if (!onde.contains(a.id)) a,
    ];

    return SipGovde(
      // Aşağı çekerek yenile: liste sunucudan senkronla besleniyor (kullanıcı isteği 2026-07-29).
      onYenile: yenile,
      altBosluk: SipSpace.x4 + MediaQuery.viewPaddingOf(context).bottom,
      children: [
        if (ozet != null) ...[_OzetSeridi(ozet: ozet), const SizedBox(height: 16)],
        if (onSuzgec != null) ...[
          SipSegment(
            secenekler: _suzgecAdlari,
            secili: suzgec.index,
            yukseklik: 40,
            onSec: (i) => onSuzgec!(CagriSuzgeci.values[i]),
          ),
          const SizedBox(height: 12),
        ],
        if (_kisiSuzgeciVar) ...[
          RehberHedef(
            id: 'cagri.suzgec',
            child: _KullaniciSuzgeci(
              kisiler: kisiler,
              secili: seciliKullaniciId,
              onSec: onKullaniciSec!,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (bekleyenler.isNotEmpty) ...[
          _Baslik('Geri aranmayı bekliyor', renk: t.danger),
          _Kart(ayrik: true, satirlar: [
            for (final a in bekleyenler) _satir(a, vurgulu: true),
          ]),
          const SizedBox(height: 16),
          if (liste.isNotEmpty) _Baslik('Son aramalar', renk: t.muted),
        ],
        if (liste.isNotEmpty)
          _Kart(satirlar: [
            for (var i = 0; i < liste.length; i++)
              rehberSar(i == 0 && bekleyenler.isEmpty ? 'cagri.satir' : null, _satir(liste[i])),
          ])
        else if (bekleyenler.isEmpty)
          _bosDurum(),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 0),
          child: Text(
            'Muaf numaralardan gelen aramalar listeye girmez',
            style: SipText.metin(12, w: 500, h: 1.45).copyWith(color: t.muted),
          ),
        ),
      ],
    );
  }

  Widget _satir(AramaKaydi a, {bool vurgulu = false}) => AramaSatiri(
        arama: a,
        onAc: onAc,
        onGeriAra: onGeriAra,
        onKaydet: onKaydet,
        onSiparis: onSiparis,
        vurgulu: vurgulu,
      );

  /// BOŞ DURUM SÜZGECİ BİLİR: süzülmüş listede "henüz arama yok" demek, bayiye dükkânda hiç
  /// çağrı olmadığını söylerdi; oysa yalnız seçilen süzgeçte yok.
  Widget _bosDurum() {
    final SipBosDurum bos;
    if (seciliKullaniciId != null) {
      bos = const SipBosDurum(
        baslik: 'Bu kullanıcının çağrısı yok',
        aciklama: 'Herkesi görmek için "Herkes"i seçin',
        ikon: SipIcons.phone,
      );
    } else if (suzgec != CagriSuzgeci.tumu) {
      bos = const SipBosDurum(
        baslik: 'Bu süzgeçte arama yok',
        aciklama: 'Hepsini görmek için "Tümü"yü seçin',
        ikon: SipIcons.phone,
      );
    } else {
      bos = const SipBosDurum(
        baslik: 'Henüz arama yok',
        aciklama: 'Gelen ve giden aramalar burada listelenir',
        ikon: SipIcons.phone,
      );
    }
    return SipKart(padding: const EdgeInsets.symmetric(vertical: 8), child: bos);
  }
}

/// Bugünün üç kutusu.
class _OzetSeridi extends StatelessWidget {
  const _OzetSeridi({required this.ozet});

  final CagriGunuOzeti ozet;

  @override
  Widget build(BuildContext context) {
    final bekleyen = ozet.bekleyenler.length;
    return Row(
      children: [
        SipOzetKutusu(
          etiket: 'Gelen',
          deger: '${ozet.gelen}',
          alt: 'bugün',
          tur: OzetKutuTuru.koyu,
        ),
        const SizedBox(width: 8),
        SipOzetKutusu(
          etiket: 'Cevapsız',
          deger: '${ozet.cevapsiz}',
          alt: bekleyen > 0 ? '$bekleyen geri aranmadı' : 'hepsi arandı',
          tur: bekleyen > 0 ? OzetKutuTuru.uyari : OzetKutuTuru.normal,
        ),
        const SizedBox(width: 8),
        SipOzetKutusu(
          etiket: 'Siparişe dönen',
          deger: '%${ozet.siparisYuzdesi}',
          alt: 'gelen aramaların',
        ),
      ],
    );
  }
}

class _Baslik extends StatelessWidget {
  const _Baslik(this.metin, {required this.renk});

  final String metin;
  final Color renk;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: Text(metin, style: SipText.metin(13, w: 700).copyWith(color: renk)),
      );
}

/// Satırları tek kartta, araya ince çizgiyle dizer.
class _Kart extends StatelessWidget {
  const _Kart({required this.satirlar, this.ayrik = false});

  final List<Widget> satirlar;

  /// Zeminli (vurgulu) satırlar çizgiyle değil boşlukla ayrılır: çizgi zeminlerin arasında
  /// görünmez ve satırlar birbirine yapışık dururdu (kullanıcı bulgusu 2026-12-16).
  final bool ayrik;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipKart(
      padding: const EdgeInsets.all(6),
      child: Column(
        children: [
          for (var i = 0; i < satirlar.length; i++) ...[
            if (i > 0)
              ayrik
                  ? const SizedBox(height: 6)
                  : Divider(height: 1, thickness: 1, indent: 12, endIndent: 12, color: t.line),
            satirlar[i],
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Veri bağlantısı
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Çağrı geçmişini DB'den okuyup ekrana besleyen sayfa.
///
/// Açılışta native çağrı kuyruğunu ([CagriKuyrugu]) boşaltır: telefon çalarken Flutter motoru
/// başlamadığı için çağrılar o an düz metin bir dosyaya birikir, tabloya buradan geçer.
class CagriGunluguSayfasi extends StatefulWidget {
  const CagriGunluguSayfasi({
    super.key,
    required this.db,
    this.limit = 50,
    this.onGeri,
    this.onAc,
    this.onGeriAra,
    this.onKaydet,
    this.onSiparis,
  });

  final AppDatabase db;
  final int limit;
  final VoidCallback? onGeri;
  final ValueChanged<AramaKaydi>? onAc;
  final ValueChanged<AramaKaydi>? onGeriAra;
  final ValueChanged<AramaKaydi>? onKaydet;
  final ValueChanged<AramaKaydi>? onSiparis;

  @override
  State<CagriGunluguSayfasi> createState() => _CagriGunluguSayfasiState();
}

class _CagriGunluguSayfasiState extends State<CagriGunluguSayfasi> {
  /// null = herkes. Seçiliyken yalnız o kullanıcının çağrıları listelenir.
  String? _kullaniciId;
  CagriSuzgeci _suzgec = CagriSuzgeci.tumu;

  late Stream<List<AramaKaydi>> _akis = _akisKur();
  late final Stream<CagriGunuOzeti> _ozet = watchCagriGunuOzeti(widget.db);
  late final Stream<List<User>> _kisiler = watchAktifKullanicilar(widget.db);

  Stream<List<AramaKaydi>> _akisKur() => aramaKayitlariAkisi(widget.db,
      limit: widget.limit, kullaniciId: _kullaniciId, suzgec: _suzgec);

  void _yenidenKur(VoidCallback degisim) => setState(() {
        degisim();
        _akis = _akisKur();
      });

  /// Kuyruk boşaltma bilerek `await` EDİLMEZ: ekran beklemeden çizilir, yeni satırlar
  /// yazıldıkça stream kendiliğinden tazelenir.
  late final Future<int> _bosaltma = CagriKuyrugu(CallLogRepository(widget.db)).bosalt();

  @override
  void initState() {
    super.initState();
    _bosaltma.ignore();
  }

  @override
  Widget build(BuildContext context) {
    // KİMLER LİSTELENİR: aynadaki aktif kullanıcılar, çağrısı olanlar değil — yalnız çağrısı
    // olanları göstermek "Emre hiç aramamış mı" sorusunu sorulamaz hâle getirirdi.
    return StreamBuilder<List<User>>(
      stream: _kisiler,
      builder: (context, kisiSnap) => StreamBuilder<CagriGunuOzeti>(
        stream: _ozet,
        builder: (context, ozetSnap) => StreamBuilder<List<AramaKaydi>>(
          stream: _akis,
          builder: (context, anlik) => CagriGunluguEkrani(
            aramalar: anlik.data ?? const [],
            // Süzgeç değişince akış yeniden kurulur ve StreamBuilder bir an `waiting`e döner;
            // iskelet yalnız HİÇ veri yokken çizilir, yoksa her geçişte liste yanıp söner.
            yukleniyor: anlik.connectionState == ConnectionState.waiting && !anlik.hasData,
            onGeri: widget.onGeri,
            onAc: widget.onAc,
            kisiler: kisiSnap.data ?? const <User>[],
            seciliKullaniciId: _kullaniciId,
            onKullaniciSec: (id) => _yenidenKur(() => _kullaniciId = id),
            ozet: ozetSnap.data,
            suzgec: _suzgec,
            onSuzgec: (s) => _yenidenKur(() => _suzgec = s),
            onGeriAra: widget.onGeriAra,
            onKaydet: widget.onKaydet,
            onSiparis: widget.onSiparis,
          ),
        ),
      ),
    );
  }
}

/// Kullanıcıya göre süzme şeridi — "Tümü" + aktif kullanıcılar, yatay kaydırmalı.
///
/// NEDEN SEGMENT DEĞİL: sabit genişlikte eşit dilimler üç kişiden sonra adları kırpar; bir
/// bayide beş kurye olabilir. Yatay hap şeridi ad uzunluğu ne olursa olsun okunur kalır.
class _KullaniciSuzgeci extends StatelessWidget {
  const _KullaniciSuzgeci({
    required this.kisiler,
    required this.secili,
    required this.onSec,
  });

  final List<User> kisiler;
  final String? secili;
  final ValueChanged<String?> onSec;

  @override
  Widget build(BuildContext context) {
    // "Herkes" HER ZAMAN İLK: süzgeçten çıkış yolu, girişten daha kolay bulunabilir olmalı.
    final secenekler = <({String? id, String etiket})>[
      (id: null, etiket: 'Herkes'),
      for (final k in kisiler) (id: k.id, etiket: k.name),
    ];

    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: secenekler.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final t = context.sip;
          final s = secenekler[i];
          final secildi = s.id == secili;
          return SipDokun(
            onTap: () => onSec(s.id),
            zemin: secildi ? t.hero : t.surface,
            basiliZemin: secildi ? t.hero : t.surface2,
            radius: SipRadius.brHap,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              child: Text(
                s.etiket,
                style: SipText.metin(12.5, w: 700)
                    .copyWith(color: secildi ? SipTokens.onHero : t.ink2),
              ),
            ),
          );
        },
      ),
    );
  }
}
