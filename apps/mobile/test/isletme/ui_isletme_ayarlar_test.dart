import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/repo/exempt_number_repository.dart';
import 'package:sipario/repo/tenant_settings_repository.dart';
import 'package:sipario/screens/cagri/arayan_tanima_ayari.dart';
import 'package:sipario/screens/cagri/cagri_gunlugu.dart';
import 'package:sipario/screens/isletme/ayarlar/bildirim_ayarlari_ekrani.dart';
import 'package:sipario/screens/isletme/ayarlar/hakkinda_ekrani.dart';
import 'package:sipario/screens/isletme/ayarlar/tahsilat_ayarlari_ekrani.dart';
import 'package:sipario/screens/isletme/ayarlar_ekrani.dart';
import 'package:sipario/screens/isletme/isletme_profili_ekrani.dart';
import 'package:sipario/screens/isletme/kuryeler_ekrani.dart';
import 'package:sipario/screens/isletme/muaf_ekrani.dart';
import 'package:sipario/screens/products/product_list_screen.dart';
import 'package:sipario/subscription/subscription_locked_screen.dart';
import 'package:sipario/theme/components/atoms.dart';

import '../support/ekran_yardimcilari.dart';
import '../support/yetki_yardimcilari.dart';

/// SİPARİO 3.0 AYAR/YÖNETİM ekranları — muaf telefonlar, işletme profili, kuryeler, ayarlar,
/// abonelik kilidi. Ürünler ve Gün Sonu `ui_isletme_test.dart` içinde kaldı; dosya 500 satır
/// sınırını aşınca bölündü ve paylaşılan yardımcılar `support/ekran_yardimcilari.dart`a taşındı.
/// Ekrandan bağımsız kurallar `isletme_kurallari_test.dart` içinde.
void main() {
  // Ayarlar ekranındaki arayan tanıma satırı gerçek deposuyla platform kanalına (sqflite
  // dizini) uzanır; widget testinde bellek deposuyla değiştirilir ve geri alınır.
  setUp(() {
    final eski = arayanTanimaDeposu;
    arayanTanimaDeposu = ArayanTanimaDeposu.bellek();
    addTearDown(() => arayanTanimaDeposu = eski);
  });
  // ═════════════════════════════════════════════════════════════════════════════════════════
  group('Muaf telefonlar', () {
      // ⚠️ `rol` AÇIKÇA VERİLİR (2026-08-17): yönetici kapısı artık tanınmayan/eksik rolde
      // KAPANIYOR. Rolsüz kurulan bir ekran testi, kapının kapalı hâlini ölçerdi — ekranın
      // içeriğini değil. Ekran zaten yalnız yöneticiye açık, test de öyle kurulmalı.
    testWidgets('eklenen numara DB\'ye yazılır ve listede görünür', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = ExemptNumberRepository(db);

      await ekranaKoy(tester, MuafEkrani(db: db, rol: 'patron'));
      expect(find.text('Muaf numara yok'), findsOneWidget);

      await tester.tap(find.text('Muaf numara ekle'));
      await sheetAnimasyonu(tester);

      final alanlar = find.byType(TextField);
      await tester.enterText(alanlar.at(0), 'Kurye Ali');
      await tester.enterText(alanlar.at(1), '05324152290');
      await tester.pump();
      await dokun(tester, find.text('Listeye Ekle'));
      await sheetAnimasyonu(tester);

      // Kalıcılık: bellekte değil, exempt_numbers tablosunda.
      final muafMi = await tester.runAsync(() => repo.isExempt('+905324152290'));
      expect(muafMi, isTrue,
          reason: 'çağrı kartı kapısı bu tabloya bakar — kayıt oraya düşmeli');

      expect(find.text('Kurye Ali'), findsOneWidget);
      expect(find.text(sipTelefon('05324152290')), findsOneWidget);
      expect(find.text('1 numara için çağrı kartı çıkmaz'), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('bilgi notu "Arayan kartı çıkmaz" vurgusunu taşır, boş durum tek satır',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());

      await ekranaKoy(tester, MuafEkrani(db: db, rol: 'patron'));

      // `SipNotKutusu.onEtiket` kalın parçayı metnin başına alır (tema kilitli: cümle ORTASINDA
      // kalınlaştırma yok) — ama vurgulanan cümle tasarımın cümlesidir.
      expect(find.textContaining('Arayan kartı çıkmaz'), findsOneWidget);
      expect(find.textContaining('Kurye, tedarikçi, kişisel numaralar'), findsOneWidget);
      expect(find.text('Muaf numara yok'), findsOneWidget);
      expect(find.textContaining('Eklediğiniz numaralar'), findsNothing,
          reason: 'boş durum açıklaması üstteki notu kelime kelime tekrar ediyordu');

      await kapat(tester);
    });
  });

  // ═════════════════════════════════════════════════════════════════════════════════════════
  group('İşletme profili', () {
    testWidgets('kaydedilen profil tenant_settings\'ten geri okunur', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = TenantSettingsRepository(db);

      await ekranaKoy(tester, IsletmeProfiliEkrani(db: db));

      // Alan sırası: ad · sahip · telefon · whatsapp · adres · açılış · kapanış · vergi dairesi ·
      // vergi no.
      final alanlar = find.byType(TextField);
      await tester.enterText(alanlar.at(0), 'Merkez Bayi');
      await tester.enterText(alanlar.at(1), 'Gökhan Tonyalı');
      await tester.enterText(alanlar.at(2), '0242 111 22 33');
      await tester.enterText(alanlar.at(4), 'Muratpaşa / Antalya');
      await tester.pump();

      await dokun(tester, find.text('Kaydet'));

      final satir = await tester.runAsync(() => repo.get());
      expect(satir, isNotNull, reason: 'profil tek satır (id=1) olarak kalıcıdır');
      expect(satir!.businessName, 'Merkez Bayi');
      expect(satir.ownerName, 'Gökhan Tonyalı');
      expect(satir.phone, '0242 111 22 33');
      expect(satir.addressText, 'Muratpaşa / Antalya');
      expect(satir.opensAt, '08:00');
      expect(satir.closesAt, '19:00');
      expect(satir.whatsapp, isNull, reason: 'boş bırakılan alan null yazılır');
      expect(satir.workingDays, '1111111', reason: 'gün seçilmediyse her gün açık yazılır');

      await kapat(tester);
    });

    testWidgets('zorunlu alanlar yıldızlı; adres fiş VAAT ETMEZ', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());

      await ekranaKoy(tester, IsletmeProfiliEkrani(db: db));

      // Tasarım `s-isletme.jsx:32,35,40` — yıldız olmadan zorunluluk ancak Kaydet'e basıp hata
      // alınca öğreniliyordu.
      expect(find.text('İşletme adı *'), findsOneWidget);
      expect(find.text('Yetkili *'), findsOneWidget);
      expect(find.text('Telefon *'), findsOneWidget);
      expect(find.text('WhatsApp hattı'), findsOneWidget,
          reason: 'opsiyonel alan yıldız TAŞIMAZ — işaret ayırt edici olmalı');

      // ADRES İPUCU FİŞ VAAT ETMİYOR (eskiden "Dükkân adresi (fişte görünür)").
      expect(find.text('Dükkân adresi'), findsOneWidget);
      expect(find.textContaining('fişte görünür'), findsNothing);

      await kapat(tester);
    });

    testWidgets('SAYFA YALNIZ KİMLİKTİR — IBAN, şablon ve fiş burada DEĞİL', (tester) async {
      // Kullanıcı eleştirisi 2026-08-13: yedi ayrı konu tek forma yığılmıştı ve mesaj şablonu
      // sayısı arttıkça vergi numarası bir metin duvarının içinde kaybolacaktı. Bu test
      // GERİ YIĞILMAYI engeller: bir sonraki ayar "hemen şuraya da ekleyeyim" diye buraya
      // düşerse kırılır ve kendi sayfasına gitmesi gerektiğini söyler.
      final db = AppDatabase(NativeDatabase.memory());

      await ekranaKoy(tester, IsletmeProfiliEkrani(db: db));

      expect(find.text('IBAN'), findsNothing, reason: 'IBAN → Ayarlar · Tahsilat');
      expect(find.text('IBAN ALICI ADI'), findsNothing);
      expect(find.text('Hatırlatma Mesajı'), findsNothing, reason: 'şablon → Ayarlar · Mesajlar');
      expect(find.text('Fiş Alt Notu'), findsNothing, reason: 'fiş → Ayarlar · Tahsilat');

      await kapat(tester);
    });

    testWidgets('çalışma günleri seçilir ve kaydedilir (dilim 8)', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = TenantSettingsRepository(db);
      await ekranaKoy(tester, IsletmeProfiliEkrani(db: db));

      final alanlar = find.byType(TextField);
      await tester.enterText(alanlar.at(0), 'Merkez Bayi');
      await tester.enterText(alanlar.at(1), 'Gökhan Tonyalı');
      await tester.enterText(alanlar.at(2), '0242 111 22 33');
      await dokun(tester, find.text('Paz'));
      await tester.pump();
      expect(find.text('Haftada 6 gün 08:00–19:00 arası açık'), findsOneWidget);

      await dokun(tester, find.text('Kaydet'));
      final satir = await tester.runAsync(() => repo.get());
      expect(satir!.workingDays, '1111110', reason: 'Pazar kapalı');

      await kapat(tester);
    });

    testWidgets('KISMİ KAYIT: kimlik kaydı IBAN ve şablona DOKUNMAZ', (tester) async {
      // ASIL KİLİT BU. Ayarlar ekranlara bölününce her ekran `save`e yalnız kendi alanlarını
      // veriyor; `save` bir LWW UPSERT olduğu için verilmeyen alan taşınmazsa SİLİNİR. Bu test
      // olmadan, kimlik formundan yapılan masum bir kayıt bayinin IBAN'ını sessizce siler ve
      // bunu ancak borçlulara mesaj göndermeye çalışınca fark ederdi.
      final db = AppDatabase(NativeDatabase.memory());
      final repo = TenantSettingsRepository(db);
      await tester.runAsync(() => repo.save(
            iban: const Value('TR330006100519786457841326'),
            ibanOwnerName: const Value('Mehmet Yılmaz'),
            reminderTemplate: const Value('Sayın *musteriadi*'),
          ));

      await ekranaKoy(tester, IsletmeProfiliEkrani(db: db));

      final alanlar = find.byType(TextField);
      await tester.enterText(alanlar.at(0), 'Merkez Bayi');
      await tester.enterText(alanlar.at(1), 'Gökhan Tonyalı');
      await tester.enterText(alanlar.at(2), '0242 111 22 33');
      await tester.pump();
      await dokun(tester, find.text('Kaydet'));

      final satir = await tester.runAsync(() => repo.get());
      expect(satir!.businessName, 'Merkez Bayi');
      expect(satir.iban, 'TR330006100519786457841326', reason: 'başka ekranın alanı SİLİNEMEZ');
      expect(satir.ibanOwnerName, 'Mehmet Yılmaz');
      expect(satir.reminderTemplate, 'Sayın *musteriadi*');

      // SUNUCUYA GİDEN PAYLOAD da taşımalı: yalnız cihazda korunup partide null gitseydi,
      // ikinci telefon IBAN'ı boş görürdü (LWW son yazanı kazandırır).
      final kuyruk = await tester.runAsync(() => db.select(db.outbox).get());
      expect(kuyruk!.last.payload, contains('TR330006100519786457841326'));

      await kapat(tester);
    });
  });
  // ═════════════════════════════════════════════════════════════════════════════════════════
  group('Kuryeler', () {
    testWidgets('liste ad ve telefonu gösterir, pasif kuryeyi işaretler', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await kuryeEkle(db, id: 'k1', ad: 'Emre', telefon: '05324152290');
        await kuryeEkle(db, id: 'k2', ad: 'Ali', durum: 'disabled');
        await kuryeEkle(db, id: 'p1', ad: 'Patron', rol: 'patron');
      });

      await ekranaKoy(tester, KuryelerEkrani(db: db, rol: 'patron', yetki: tamYetki));

      expect(find.text('2 kayıtlı, 1 aktif'), findsOneWidget,
          reason: 'patron listeye girmez — bu ekran yalnız kuryeleri yönetir');
      expect(find.text('Emre'), findsOneWidget);
      expect(find.text(sipTelefon('05324152290')), findsOneWidget);
      expect(find.text('Telefon yok'), findsOneWidget);
      expect(find.text('Pasif'), findsOneWidget, reason: 'pasif kurye durum çipiyle işaretlenir');
      expect(find.text('Patron'), findsNothing);

      await kapat(tester);
    });
  });

  // ═════════════════════════════════════════════════════════════════════════════════════════
  group('Mağaza kuralı ve rol kapıları', () {
    // ⚠️ TARAMA BEŞ SAYFAYI DA KAPSAR (2026-08-13). Ayarlar tek uzun listeden hub + beş sayfaya
    // bölündü; tarama eski hâlinde kalsaydı yalnız HUB'ı gezecekti — yani mağaza kuralını
    // koruyan test, kuralın geçerli olduğu yüzeyin beşte dördünü görmez hâle gelirdi. Bölünme,
    // taramanın kapsamını daraltmak için bir bahane değildir.
    const yasakliSozcukler = [
      'Abone',
      'Satın al',
      'Üye ol',
      'Kayıt ol',
      'Kaydol',
      'Ödeme yap',
      'Fiyat',
      '₺',
    ];

    void yasakliAra(String sayfa) {
      for (final yasak in yasakliSozcukler) {
        expect(find.textContaining(yasak), findsNothing,
            reason: '"$yasak" mobilde $sayfa sayfasında gösterilemez');
      }
    }

    testWidgets('AYARLARIN VE İŞLETMENİN SAYFALARINDA abonelik/ödeme/satın alma sözcüğü GEÇMEZ',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());

      // 1) Hub
      await ekranaKoy(tester, AyarlarEkrani(db: db, rol: 'patron', yetki: tamYetki));
      yasakliAra('Ayarlar');
      await kapat(tester);

      // 2) İşletme kimliği ve Tahsilat (eski İşletme hub'ının iki sayfası)
      await ekranaKoy(tester, IsletmeProfiliEkrani(db: db));
      yasakliAra('İşletme kimliği');
      await kapat(tester);
      await ekranaKoy(tester, TahsilatAyarlariEkrani(db: db, writable: true));
      yasakliAra('Tahsilat');
      await kapat(tester);

      // 3) Uygulama satırları artık Ayarlar sayfasının içinde, 1. adımda tarandı

      // 4) Bildirimler
      await ekranaKoy(tester, const BildirimAyarlariEkrani());
      yasakliAra('Bildirimler');
      await kapat(tester);

      // 5) Hakkında — lisans/sürüm burada yaşıyor, yani kuralın en çok zorlandığı sayfa.
      await ekranaKoy(tester, HakkindaEkrani(db: db));
      yasakliAra('Hakkında');

      // Lisans NÖTR bilgi olarak durabilir.
      expect(find.text('Lisans'), findsOneWidget);

      // SÜRÜM SATIRI ARTIK SABİT METİN DEĞİL — APK'dan okunuyor (`package_info_plus`), yapı
      // numarası da git commit sayısından türüyor. Eski hâli `'Sipario 3.2'` sabitiydi ve
      // APK'daki gerçek sürümle hiçbir bağı yoktu; testin o sabiti kilitlemesi, yalanı
      // kilitlemek anlamına geliyordu. Artık kilitlenen şey ikisi:
      //   1) satırın VAR olması (mağaza kuralı gereği lisans/sürüm bilgisi nötr biçimde durur),
      //   2) platform kanalı YOKKEN bile çökmeden çizilmesi — test ortamında `PackageInfo`
      //      çözülemez ve nötr 'Sipario'ya düşer. Bu düşüş yolu ürünü de korur: iOS'ta ya da
      //      eklenti kaydı eksikken ayarlar ekranının tamamı bir sürüm satırı yüzünden
      //      açılamaz hâle gelemez (LateInitializationError dersi, 2026-07-27).
      expect(find.text('Sürüm'), findsOneWidget);
      expect(find.textContaining('Sipario'), findsWidgets,
          reason: 'sürüm satırı çizilmeli — platform kanalı yoksa nötr metne düşer');

      await kapat(tester);
    });

    // AYARLAR TEK SAYFA (dilim 8, 2026-12-15): bütün ayarlar gruplu tek listede, arama süzer.
    // 2026-08-13 hub'ı (Hesap · Uygulama · Bildirimler · Hakkında) kalktı.
    testWidgets('Ayarlar tek sayfa: patron bütün grupları görür, arama süzer', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());

      await ekranaKoy(tester, AyarlarEkrani(db: db, rol: 'patron', yetki: tamYetki));

      for (final grup in ['İşletme', 'Tanımlamalar', 'Ekip', 'Bildirimler', 'Uygulama']) {
        expect(find.text(grup), findsWidgets, reason: '$grup grubu sayfada VAR');
      }
      expect(find.text('Koyu tema'), findsOneWidget, reason: 'Uygulama satırları yerinde');
      expect(find.text('İlgilenmeniz gerekenler'), findsOneWidget, reason: 'IBAN girilmedi');
      // ÇAĞRI GEÇMİŞİ AYARLARA DÖNMEDİ: bir iş kaydıdır, tercih değil (2026-08-13).
      expect(find.text('Çağrı Geçmişi'), findsNothing);

      await tester.enterText(find.byType(TextField).first, 'iban');
      await tester.pump();
      expect(find.text('Tahsilat bilgileri'), findsOneWidget);
      expect(find.text('Koyu tema'), findsNothing, reason: 'arama listeyi süzer');

      await tester.enterText(find.byType(TextField).first, 'zzzz');
      await tester.pump();
      expect(find.text('Bu adda ayar yok'), findsOneWidget);

      await kapat(tester);
    });

    testWidgets('tek kişilik işletme anahtarı ayarı yazar', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await ekranaKoy(tester, AyarlarEkrani(db: db, rol: 'patron', yetki: tamYetki));

      await tester.enterText(find.byType(TextField).first, 'tek kişilik');
      await tester.pump();
      await tester.tap(find.text('Tek kişilik işletme'));
      await akislariBekle(tester);

      final ayar = await tester.runAsync(() => db.select(db.tenantSettings).getSingle());
      expect(ayar?.soloBusiness, isTrue);

      await kapat(tester);
    });

    testWidgets('kurye yalnız kendi tercihlerini görür, işletme ve ekip gizli', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());

      await ekranaKoy(tester, AyarlarEkrani(db: db, rol: 'kurye', yetki: tamYetki));

      expect(find.text('Koyu tema'), findsOneWidget, reason: 'kendi cihaz tercihleri açık kalır');
      expect(find.text('Hesap ve cihazlar'), findsOneWidget);
      expect(find.text('İşletme kimliği'), findsNothing);
      expect(find.text('Kuryeler'), findsNothing);
      expect(find.text('Tek kişilik işletme'), findsNothing);
      expect(find.text('İlgilenmeniz gerekenler'), findsNothing);

      await kapat(tester);
    });

    // Faz 0 ölçüm ekranı tasarımda YOK ama silinemez: çağrı kartının 1 SANİYELİK bütçesini
    // (BRIEF kırmızı çizgisi) ölçen tek araç orası. Test sürümü debug derlemesidir; üretim
    // derlemesinde satır hiç derlenmez.
    testWidgets('Gecikme ölçümleri satırı geliştirme derlemesinde VAR ve ekranı açar',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      var acildi = false;

      await ekranaKoy(
        tester,
        AyarlarEkrani(db: db, rol: 'patron', yetki: tamYetki, onOlcumler: () => acildi = true),
      );
      await tester.enterText(find.byType(TextField).first, 'gecikme');
      await tester.pump();

      expect(find.text('Gecikme ölçümleri'), findsOneWidget,
          reason: 'ölü dal bırakmıyoruz: araç geliştirme derlemesinde erişilebilir kalmalı');
      expect(find.textContaining('geliştirme derlemesinde'), findsOneWidget);

      await tester.tap(find.text('Gecikme ölçümleri'));
      await tester.pump();
      expect(acildi, isTrue);

      await kapat(tester);
    });

    // "Arayan Tanıma öbeği çağrı geçmişini açar" TESTİ BURADAN KALDIRILDI (2026-08-13):
    // çağrı geçmişinin girişi artık ÇEKMECEDE. Kapsam kaybolmadı, iki parçaya ayrıldı:
    //   • Girişin ayarlarda OLMADIĞI → yukarıdaki "Ayarlar bir HUB" testi.
    //   • Girişin çekmecede olduğu ve doğru hedefi açtığı → `ui_kabuk_test.dart`
    //     ("İŞ bölümü menüden ulaşılamayan üç ekranı taşır").
    // Testi silmek yerine taşımak şart: bu depoda bir ekranın girişi bir kez kayboldu ve
    // ekran aylarca ölü kaldı.

    // Geçmiş satırı çağrı ANINDAKİ eşleşmeyi taşır (`call_logs.customer_id`). Arayan o çağrıdan
    // SONRA müşteri olarak kaydedilmişse satır hâlâ "kayıtsız" der; kayıt durumu bu yüzden
    // dokunma anında `cagriKisiCoz` ile yeniden çözülür. Eskiden burada koşulsuz
    // `CagriKisi.kayitsiz` geçiliyordu ve borçlu bir müşteri bile kartta kayıtsız görünüyordu.
    testWidgets('geçmişte kayıtsız görünen numara, sonradan kaydedildiyse defteri açar',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await tester.runAsync(() async {
        await CustomerRepository(db).create(
          name: 'Sonradan Kaydedilen',
          phones: [PhoneInput(phoneE164: '+905324152290')],
        );
        // Çağrı kaydı O ANDA eşleşmemişti: customerId NULL.
        await db.into(db.callLogs).insert(CallLogsCompanion.insert(
              id: 'cl1',
              phoneE164: '+905324152290',
              phoneLast10: '5324152290',
              direction: 'in',
              occurredAt: '2026-07-26T09:00:00Z',
              updatedOccurredAt: '2026-07-26T09:00:00Z',
            ));
      });

      // AKIŞ KABUĞA TAŞINDI (2026-08-13): çağrı geçmişi artık çekmeceden açılıyor ve arama
      // satırına dokunma mantığı `HomeShell._aramayiAc`ta yaşıyor. Ekran burada DOĞRUDAN
      // kurulur ve kabuğun geri çağrımı taklit EDİLMEZ — taklit etseydik test kendi sahte
      // kodunu doğrulardı. Sınanan şey `CagriGunluguSayfasi`nin satırı çizmesi ve dokunuşu
      // dışarı bildirmesi; "kayıtlıysa defter açılır" kararının kendisi kabuk testindedir.
      String? acilanNumara;
      await ekranaKoy(
        tester,
        CagriGunluguSayfasi(
          db: db,
          onGeri: () {},
          onAc: (arama) async => acilanNumara = arama.numara,
        ),
      );

      // Satır numarayla çizilir (kayıt anında eşleşme yoktu, `call_logs.customer_id` NULL).
      final satir = find.text(sipTelefon('+905324152290'));
      expect(satir, findsOneWidget, reason: 'geçmiş satırı kayıtsız gibi görünüyor — beklenen');
      await dokun(tester, satir);
      await akislariBekle(tester);

      expect(acilanNumara, '+905324152290',
          reason: 'satır dokunuşu numarayı olduğu gibi dışarı bildirir');

      await kapat(tester);
    });

    // Kilit ekranı: NÖTR kalmalı (Apple 3.1.3(f) / Google Play) ama çıkışsız duvar da olmamalı —
    // salt-okunur kipte mevcut kayıtlar OKUNABİLİR, tasarım bunun için "Kayıtları Görüntüle"
    // düğmesini koyuyor (`s-giris.jsx:69`).
    testWidgets('abonelik kilidi: tasarım metni + Kayıtları Görüntüle, satın alma çağrısı YOK',
        (tester) async {
      var goruntulendi = false;

      await ekranaKoy(
        tester,
        Scaffold(
          body: SubscriptionLockedScreen(
            bitis: DateTime(2026, 6, 30),
            onKayitlar: () => goruntulendi = true,
          ),
        ),
      );

      expect(find.text('Aboneliğiniz sona erdi'), findsOneWidget);
      // KİP ARTIK ROZETLE SÖYLENİYOR (2026-08-13 yeniden tasarımı): eskiden üç bilgiyi (okuma
      // açık · yazma kapalı · kiminle görüşülür) tek yoğun paragraf taşıyordu ve "ben şimdi ne
      // yapabiliyorum" sorusunun cevabı cümlenin ortasında kalıyordu. Kilitlenen şey cümlenin
      // kendisi değil, kullanıcının ÜÇ GERÇEĞİ de görmesi.
      expect(find.textContaining(trBuyuk('Yalnızca görüntüleme')), findsOneWidget);
      expect(find.text('Açık'), findsOneWidget, reason: 'ne yapabildiği yazmalı');
      expect(find.text('Kapalı'), findsOneWidget, reason: 'ne yapamadığı da yazmalı');
      expect(find.textContaining('okunmaya devam eder'), findsOneWidget);
      expect(find.textContaining('kaydedilemez'), findsOneWidget);
      expect(find.textContaining('işletme yöneticinizle görüşün'), findsOneWidget);
      expect(find.text('Bitiş: 30 Haziran 2026'), findsOneWidget);

      for (final yasak in ['Abone ol', 'Satın al', 'Üye ol', 'Kaydol', 'Ödeme yap', '₺']) {
        expect(find.textContaining(yasak), findsNothing,
            reason: '"$yasak" kilit ekranında gösterilemez (mağaza kuralı)');
      }

      await tester.tap(find.text('Kayıtları Görüntüle'));
      await tester.pump();
      expect(goruntulendi, isTrue, reason: 'düğme kabuğa geri dönüşü bildirir');

      await kapat(tester);
    });

    testWidgets('abonelik kilidi: kabuk geri dönüş vermezse düğme çizilmez', (tester) async {
      await ekranaKoy(tester, const Scaffold(body: SubscriptionLockedScreen()));

      expect(find.text('Kayıtları Görüntüle'), findsNothing,
          reason: 'rota sahibi kabuktur; işini yapamayacak düğme çizilmez');
      expect(find.textContaining('Bitiş:'), findsNothing,
          reason: 'bitiş bilinmiyorsa uydurma tarih basılmaz');

      await kapat(tester);
    });

    testWidgets('kurye rolü Ürünler / Kuryeler / Muaf ekranlarını göremez', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());

      for (final ekran in <Widget>[
        ProductListScreen(db: db, writable: true, rol: 'kurye'),
        KuryelerEkrani(db: db, rol: 'kurye', yetki: tamYetki),
        MuafEkrani(db: db, rol: 'kurye'),
      ]) {
        await ekranaKoy(tester, ekran);
        expect(find.text('Bu ekran size kapalı'), findsOneWidget,
            reason: '${ekran.runtimeType} kurye rolünde kapalı olmalı (K2)');
        expect(find.text('Yeni ürün ekle'), findsNothing);
        await kapat(tester);
      }
    });

    testWidgets('yönetici rolünde Kuryeler ekranı açılır', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());

      await ekranaKoy(tester, KuryelerEkrani(db: db, rol: 'operator', yetki: tamYetki));
      expect(find.text('Bu ekran size kapalı'), findsNothing);
      // Liste boşken ayrı bir boş-durum bloğu YOK (tasarımda yok): bilgi notu hem neden boş
      // olduğunu hem nereden doldurulacağını söylüyor.
      expect(find.text('Kayıtlı kurye yok'), findsNothing);
      expect(
        find.textContaining('web panelinden açılır'),
        findsOneWidget,
        reason: 'kurye EKLENEMEZ kısıtı ekranda açıkça yazılı olmalı — düğme yerine cümle',
      );
      expect(find.text('Yeni kurye ekle'), findsNothing,
          reason: 'repo kullanıcı oluşturamaz; işini yapamayacak düğme çizilmez');

      await kapat(tester);
    });
  });
}
