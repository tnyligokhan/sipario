// DİLİM 10 — giriş sonrası ilk indirme, çağrı ekranının zengin bölümleri, uygulama içi bildirim
// kartı, bildirim kutusu grupları, güncelleme kapsülünde "Sonra" ve kurye izin sihirbazı.
// Fikstür: `test/support/dilim10_ortami.dart`.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/bildirim/bildirim_servisi.dart';
import 'package:sipario/bildirim/bildirim_sozlesmesi.dart';
import 'package:sipario/bildirim/push/push_servisi.dart';
import 'package:sipario/bildirim/push/push_sozlesmesi.dart';
import 'package:sipario/bildirim/uygulama_ici_kart.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/guncelleme/guncelleme_banti.dart';
import 'package:sipario/guncelleme/guncelleme_servisi.dart';
import 'package:sipario/guncelleme/guncelleme_sozlesmesi.dart';
import 'package:sipario/konum/cihaz_konumu.dart' as konum;
import 'package:sipario/repo/bildirim_kutusu.dart';
import 'package:sipario/screens/bildirim/bildirimler_ekrani.dart';
import 'package:sipario/screens/cagri/cagri_ek_eylemleri.dart';
import 'package:sipario/screens/cagri/kart_yetki_dosyasi.dart';
import 'package:sipario/screens/shell/alt_nav.dart';
import 'package:sipario/screens/shell/uyari_kapsulu.dart';
import 'package:sipario/screens/sihirbaz/izin_adimlari.dart';
import 'package:sipario/screens/sihirbaz/izin_sihirbazi.dart';
import 'package:sipario/screens/sihirbaz/sihirbaz_parcalari.dart';
import 'package:sipario/theme/app_theme.dart';

import '../support/dilim10_ortami.dart';

void main() {
  late Dilim10Ortami o;

  setUp(() => o = Dilim10Ortami());
  tearDown(() => o.kapat());

  group('Çağrı ekranı — zengin bölümler (prototip CallScreen)', () {
    Future<void> tamBayi() async {
      final cid = await o.musteri();
      final damacana = await o.urun('Damacana', 5000);
      final pasif = await o.urun('Bardak su', 1500, aktif: false);
      await o.ozelFiyat(cid, {damacana: 4500});
      await o.siparis(cid, [(damacana, 'Damacana', 4500, 2), (pasif, 'Bardak su', 1500, 1)],
          teslim: true);
      await o.kurye('k2', 'Ali Demir', telefon: '+905550001122');
      await o.siparis(cid, [(damacana, 'Damacana', 4500, 1)], kurye: 'k2');
      await o.tahsilat(cid, 2000);
      await o.karaListe(cid);
      await o.cagri('c1', dkOnce: 30);
      await o.cagri('c2', yon: 'missed', dkOnce: 10);
      await o.cagri('c3', yon: 'outgoing', dkOnce: 5);
    }

    test('açık sipariş kuryede, her zamanki özel fiyatlı, bugünkü arama', () async {
      await tamBayi();
      final a = await o.ayrinti();

      final acik = a.acikSiparis!;
      expect(acik.kuryeAdi, 'Ali Demir');
      expect(acik.kuryeAranabilir, isTrue);
      expect(acik.ozet, '1 × Damacana', reason: 'prototip itemsText: "6 × Damacana"');
      expect(acik.tutarKurus, 4500);

      expect(a.herZamanki, hasLength(1), reason: 'satıştan kalkan ürün atlanır');
      expect(a.herZamanki.single.ad, 'Damacana');
      expect(a.herZamanki.single.ozelFiyat, isTrue);
      expect(a.herZamankiToplamKurus, 9000);
      expect(a.tekrarSiparisId, isNotNull);

      expect(a.bugunkuArama, 2, reason: 'giden arama sayılmaz, cevapsız sayılır');
      expect(a.karaListede, isTrue);
    });

    test('yetki yoksa veri hiç okunmaz', () async {
      await tamBayi();
      final a = await o.ayrinti(siparisAcabilir: false);
      expect(a.herZamanki, isEmpty);
      expect(a.acikSiparis, isNotNull, reason: 'açık sipariş herkese görünür');
    });

    test('sipariş bu kişideyse "Sizde", kurye araması çizilmez', () async {
      final cid = await o.musteri();
      await o.kurye(Dilim10Ortami.benimId, 'Ben', telefon: '+905550009988');
      await o.siparis(cid, [(null, 'Su', 1000, 1)], kurye: Dilim10Ortami.benimId);
      final acik = (await o.ayrinti()).acikSiparis!;
      expect(acik.sizde, isTrue);
      expect(acik.kuryeAranabilir, isFalse);
    });

    test('favori ürünler bayinin sırasıyla okunur, bulunamayan ürün elenir, pasif kalır', () async {
      final cid = await o.musteri();
      final tup = await o.urun('Tüp', 90000);
      final damacana = await o.urun('Damacana', 5000);
      final pasif = await o.urun('Maden suyu', 1500, aktif: false);
      await o.favoriler(cid, [tup, 'silinmis-urun', damacana, pasif]);

      final a = await o.ayrinti();
      expect(a.favoriler, ['Tüp', 'Damacana', 'Maden suyu'],
          reason: 'sıra müşteri kartındaki sıradır; stokta olmayan ürün favori olarak kalır');
    });

    test('favori yoksa liste boş, kayıtsız numarada okunmaz', () async {
      await o.musteri();
      expect((await o.ayrinti()).favoriler, isEmpty);
      expect((await o.ayrinti(no: '+905440001111')).favoriler, isEmpty);
    });

    testWidgets('favori ürün varsa kartta "Favori ürünleri" kutusu çizilir', (tester) async {
      late dynamic k;
      await tester.runAsync(() async {
        await o.musteri();
        k = await o.kisi();
      });
      await o.koy(tester, o.kart(k, const CagriAyrinti(favoriler: ['Damacana', 'Tüp'])));
      expect(find.text('Favori ürünleri'), findsOneWidget);
      expect(find.text('Damacana, Tüp'), findsOneWidget);

      await o.koy(tester, o.kart(k, CagriAyrinti.bos));
      expect(find.text('Favori ürünleri'), findsNothing);
    });

    test('kayıtsız numarada yalnız bugünkü arama sayısı okunur', () async {
      const no = '+905440001111';
      await o.cagri('x1', no: no);
      await o.cagri('x2', no: no, dkOnce: 2);
      final a = await o.ayrinti(no: no);
      expect(a.bugunkuArama, 2);
      expect(a.acikSiparis, isNull);
      expect(a.herZamanki, isEmpty);
    });

    // Kart tek bilgi kutusu taşır: açık sipariş varsa o (her zamanki ve "Aynısını gönder"
    // çizilmez), yoksa her zamanki sipariş. Hesap hareketleri kartta yok (2026-12-17).
    testWidgets('açık siparişte kutu ve "Siparişi gör", "Kuryeyi ara" eylem döndürür',
        (tester) async {
      late CagriAyrinti a;
      late dynamic k;
      await tester.runAsync(() async {
        await tamBayi();
        k = await o.kisi();
        a = await o.ayrinti();
      });
      await o.koy(tester, o.kart(k, a));

      expect(find.text('Açık siparişi var'), findsOneWidget);
      expect(find.text('1 × Damacana'), findsOneWidget);
      expect(find.text('Ali Demir götürüyor'), findsOneWidget);
      expect(find.text('Kara listede'), findsOneWidget);
      expect(find.text('Bugün 2. araması'), findsOneWidget);
      expect(find.text('Her zamanki siparişi'), findsNothing);
      expect(find.text('Aynısını gönder'), findsNothing);
      expect(find.textContaining('Hesap hareketleri'), findsNothing);

      await tester.tap(find.text('Kuryeyi ara'));
      await tester.tap(find.text('Siparişi gör'));
      expect(o.kuryeAraSayisi, 1);
      expect(o.siparisGorSayisi, 1);
    });

    testWidgets('açık sipariş yoksa her zamanki tek satırda ve "Aynısını gönder"', (tester) async {
      late CagriAyrinti a;
      late dynamic k;
      await tester.runAsync(() async {
        await tamBayi();
        k = await o.kisi();
        a = await o.ayrinti();
      });
      final kapali = CagriAyrinti(
        herZamanki: a.herZamanki,
        tekrarSiparisId: a.tekrarSiparisId,
        bugunkuArama: a.bugunkuArama,
      );
      await o.koy(tester, o.kart(k, kapali));

      expect(find.text('Her zamanki siparişi'), findsOneWidget);
      expect(find.text('2 × Damacana'), findsOneWidget);
      expect(find.text('₺90'), findsWidgets);
      expect(find.text('Açık siparişi var'), findsNothing);

      await tester.tap(find.text('Aynısını gönder'));
      expect(o.tekrarSayisi, 1);
    });

    testWidgets('kayıtsız kartta "Kişisel numara" yalnız verilince çizilir', (tester) async {
      late dynamic k;
      await tester.runAsync(() async => k = await o.kisi(no: '+905440001111'));
      await o.koy(tester, o.kart(k, CagriAyrinti.bos));
      expect(find.text('Kişisel numara, bir daha gösterme'), findsNothing);

      await o.koy(tester, o.kart(k, CagriAyrinti.bos, muaf: true));
      await tester.tap(find.text('Kişisel numara, bir daha gösterme'));
      expect(o.muafSayisi, 1);
    });

    test('muaf ekleme ikinci kez yazmaz', () async {
      await cagriNumarasiniMuafYap(o.db, '05440001111');
      await cagriNumarasiniMuafYap(o.db, '+905440001111');
      final satirlar = await o.db.select(o.db.exemptNumbers).get();
      expect(satirlar, hasLength(1));
    });
  });

  group('İlk indirme ekranı (prototip SyncingScreen)', () {
    testWidgets('tür kırılımı sayaçları yazar, toplam bilinmiyorsa yüzde yok', (tester) async {
      o.ilerleme.basla(null);
      o.ilerleme.sayfaIslendi(120, turler: {'customer': 100, 'order': 20});
      await o.koy(tester, o.ilkIndirme());

      expect(find.text('Verileriniz indiriliyor'), findsOneWidget);
      expect(find.text('Müşteriler'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('indirme bitince bir kez kapanır, "Şimdilik geç" de kapatır', (tester) async {
      await tester.runAsync(o.snapshotBitti);
      await o.koy(tester, o.ilkIndirme());
      await tester.pump();
      await tester.pump();
      expect(o.bittiSayisi, 1);

      await tester.tap(find.text('Şimdilik geç'));
      expect(o.bittiSayisi, 1, reason: 'bitiş bir kez bildirilir');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
    });
  });

  group('Uygulama içi bildirim kartı (prototip PushBanner)', () {
    const taslak = BildirimTaslagi(
      kategori: BildirimKategori.siparisAtandi,
      baslik: 'Size bir sipariş atandı',
      govde: 'Ayşe Kaya',
      kimlik: 'push-1',
      yol: 'siparisler',
    );

    testWidgets('yüzey yokken açılmaz; açılınca 6 sn sonra kapanır', (tester) async {
      expect(o.kartDenetleyici.goster(taslak), isFalse);
      await o.koy(tester, o.kartKatmani());
      expect(o.kartDenetleyici.yuzeyVar, isTrue);

      expect(o.kartDenetleyici.goster(taslak), isTrue);
      await tester.pump();
      expect(find.text('Size bir sipariş atandı'), findsOneWidget);

      await tester.pump(kUygulamaIciKartSuresi);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Size bir sipariş atandı'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
      expect(o.kartDenetleyici.yuzeyVar, isFalse);
    });

    testWidgets('dokununca kutudaki satır okundu olur ve hedef yolu açılır', (tester) async {
      await tester.runAsync(
          () => BildirimKutusu(o.db).yaz(taslak, occurredAtIso: '2026-12-16T10:00:00Z'));
      await o.koy(tester, o.kartKatmani());
      o.kartDenetleyici.goster(taslak);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Size bir sipariş atandı'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();

      expect(YerelBildirimServisi.dokunulanYol.value, 'siparisler');
      YerelBildirimServisi.dokunulanYol.value = null;
      final satir = await tester.runAsync(() => o.db.select(o.db.bildirimler).getSingle());
      expect(satir!.okunduAt, isNotNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
    });

    test('ön planda kart açılırsa sistem bildirimi çizilmez', () async {
      final sahte = SahteBildirimServisi();
      final kartlar = <String>[];
      final servis = PushServisi(
        senkronKos: () async {},
        jetonBildir: (_) async {},
        bildirim: sahte,
        coz: (_) => const PushMesaji(
          kategori: BildirimKategori.siparisAtandi,
          varlikId: 's1',
        ),
        onPlanKarti: (t) async {
          kartlar.add(t.kimlik);
          return true;
        },
      );
      await servis.onPlandaMesaj({'x': 'y'});
      expect(kartlar, hasLength(1));
      expect(sahte.gosterilenler, isEmpty);
    });
  });

  group('Bildirimler — gün grupları', () {
    test('Bugün, Dün, Daha önce sırası korunur', () {
      final simdi = DateTime(2026, 12, 16, 12);
      BildirimlerData satir(String id, DateTime an) => BildirimlerData(
            id: id,
            kategori: 'sistem',
            baslik: id,
            govde: '',
            occurredAt: an.toUtc().toIso8601String(),
          );
      final ogeler = bildirimGruplari([
        satir('a', simdi.subtract(const Duration(hours: 1))),
        satir('b', simdi.subtract(const Duration(hours: 2))),
        satir('c', simdi.subtract(const Duration(days: 1))),
        satir('d', simdi.subtract(const Duration(days: 5))),
      ], simdi: simdi);

      expect([for (final x in ogeler) x.baslik ?? x.kayit!.id],
          ['Bugün', 'a', 'b', 'Dün', 'c', 'Daha önce', 'd']);
      expect(ogeler[1].ilk, isTrue);
      expect(ogeler[2].son, isTrue);
    });

    testWidgets('"Okundu say" hepsini okur, "Bildirim ayarları" ayar yolunu döndürür',
        (tester) async {
      await tester.runAsync(() => o.kutuyaYaz('k1', 'Yeni sipariş', an: DateTime.now()));
      String? donen;
      await tester.pumpWidget(MaterialApp(
        theme: SipTheme.acik(),
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () async => donen = await Navigator.of(c).push<String>(
                MaterialPageRoute(builder: (_) => BildirimlerEkrani(db: o.db))),
            child: const Text('aç'),
          ),
        ),
      ));
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
      expect(find.text('Bugün'), findsOneWidget);

      await tester.tap(find.text('Okundu say'));
      await tester.pumpAndSettle();
      expect(find.text('Tümü okundu'), findsOneWidget);

      await tester.tap(find.text('Bildirim ayarları'));
      await tester.pumpAndSettle();
      expect(donen, BildirimlerEkrani.ayarlarYolu);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
    });
  });

  group('Güncelleme kapsülü — "Sonra"', () {
    test('kapatılan yapım gizlenir, daha yeni yapım yeniden görünür', () async {
      final servis = GuncellemeServisi(kapatmaDizini: () async => '/olmayan/dizin');
      addTearDown(servis.durum.dispose);
      addTearDown(servis.bulunan.dispose);
      addTearDown(servis.ilerleme.dispose);
      servis.bulunan.value = const SurumBilgisi(
        yapim: 900,
        surum: '1.18.0',
        apkArm64: 'a',
        apkEvrensel: 'b',
        boyutArm64: 1,
        boyutEvrensel: 2,
      );
      servis.durum.value = GuncellemeDurumu.bulundu;
      expect(guncellemeBandiGorunurMu(servis: servis, kapali: false), isTrue);

      await servis.sonra();
      expect(guncellemeBandiGorunurMu(servis: servis, kapali: false), isFalse);

      servis.bulunan.value = const SurumBilgisi(
        yapim: 901,
        surum: '1.18.1',
        apkArm64: 'a',
        apkEvrensel: 'b',
        boyutArm64: 1,
        boyutEvrensel: 2,
      );
      expect(guncellemeBandiGorunurMu(servis: servis, kapali: false), isTrue);
    });
  });

  group('Kurye izin sihirbazı — üç adım, deneme adımı yok', () {
    const kanal = MethodChannel('test/sihirbaz10');

    setUp(() {
      konum.konumIzni = ({bool iste = false}) async => false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(kanal, (cagri) async => switch (cagri.method) {
                'status' => <String, dynamic>{
                    'sdkInt': 33,
                    'manufacturer': 'samsung',
                    'hasNotificationPermission': true,
                  },
                'batteryGuide' => <String>['Pil ayarlarını açın'],
                _ => null,
              });
    });

    tearDown(() {
      konum.konumIzni = konum.gercekKonumIzni;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(kanal, null);
    });

    testWidgets('konum geçilebilir, son adımdan sonra sihirbaz biter', (tester) async {
      var bitti = 0;
      await o.koy(tester, IzinSihirbazi(channel: kanal, kurye: true, onBitti: () => bitti++));
      await tester.tap(find.text('Kuruluma başla'));
      await tester.pumpAndSettle();
      expect(find.text('Adım 1/3'), findsOneWidget);

      await tester.tap(find.text('Devam et'));
      await tester.pumpAndSettle();
      expect(find.text('Adım 2/3'), findsOneWidget);

      // Geçiş iki dokunuştur: önce adımın neden gerekli olduğu söylenir.
      await tester.tap(find.text('Bu adımı geç'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yine de devam et'));
      await tester.pumpAndSettle();
      expect(find.text('Adım 3/3'), findsOneWidget);

      await tester.tap(find.text('Bu adımı geç'));
      await tester.pumpAndSettle();
      expect(bitti, 1, reason: 'kuryede deneme çağrısı adımı yok');
      expect(find.text('Deneme çağrısı yap'), findsNothing);
    });
  });

  // Telefonda sayfa sayfa denetimde bulunan açıklar (2026-12-16).
  group('Telefon denetimi — yerli kart ve küçük açıklar', () {
    test('kartı dene: son siparişin müşterisi, sipariş yoksa null', () async {
      expect(await cagriDenemeNumarasi(o.db), isNull);
      final cid = await o.musteri();
      await o.siparis(cid, [(null, 'Su', 1000, 1)]);
      expect(await cagriDenemeNumarasi(o.db), Dilim10Ortami.numara);
    });

    test('yerli kartın yetki dosyası okunur biçimde ve bir kez yazılır', () async {
      final dosya = KartYetkiDosyasi.bellek();
      await dosya.yaz(const KartYetkisi(defter: true, siparis: false, benimId: 'u1'));
      expect(dosya.son, 'defter=1\nsiparis=0\nbenim=u1\nmuaf=0\n');
      await dosya.yaz(const KartYetkisi(defter: false, siparis: false));
      expect(dosya.son, 'defter=0\nsiparis=0\nbenim=\nmuaf=0\n');
    });

    test('uyarı penceresinin açıklaması başlığı tekrar etmez', () {
      for (final tur in UyariTuru.values) {
        final u = Uyari(tur, sayi: 2);
        expect(u.govde.startsWith(u.baslik), isFalse, reason: '$tur başlığı tekrar ediyor');
      }
      expect(const Uyari(UyariTuru.cevrimdisi).govde, contains('bağlantı gelince gönderilecek'));
    });

    // Kabuktaki gibi Scaffold gövdesinde: Scaffold gövdenin viewInsets'ini sıfırlar, klavye
    // pencereden okunmazsa menü klavyeyi hiç görmez (ilk düzeltme tam bu yüzden işlemiyordu).
    testWidgets('klavye açıkken alt menü çizilmez', (tester) async {
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: SipTheme.acik(),
        home: Scaffold(
          body: Stack(children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: KlavyeyleGizlenir(
                child: SipAltNav(aktif: SipSekme.ana, onSec: (_) {}, onEkle: () {}),
              ),
            ),
          ]),
        ),
      ));
      expect(find.text('Bugün'), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pump();
      expect(find.text('Bugün'), findsNothing);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pump();
      expect(find.text('Bugün'), findsOneWidget);
    });

    testWidgets('Zorunlu etiketi yazısı kadar, satırı doldurmaz', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: SipTheme.acik(),
        home: const Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [SihirbazZorunluluk(zorunlu: true)],
          ),
        ),
      ));
      final hap = tester.getSize(find.ancestor(of: find.text('Zorunlu'), matching: find.byType(Container)).first);
      expect(hap.width, lessThan(200));
    });

    test('pil adımı ikinci ayar ekranı olmayan telefonda da doğru konuşur', () {
      for (final iz in [...izinAdimlari, ...kuryeIzinAdimlari]) {
        expect(iz.neden, isNot(contains('iki ayar')), reason: iz.anahtar);
      }
    });

    test('yeni sürüm bildirimi artık olmayan şeridi anlatmaz', () {
      final t = yeniSurumTaslagi(surum: '1.18.0', yapim: '900');
      expect(t.detay, isNot(contains('şerit')));
      expect(t.detay, contains('Yeni sürüm hazır'));
    });
  });
}
