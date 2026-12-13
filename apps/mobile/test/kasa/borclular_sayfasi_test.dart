// BORÇLULAR SAYFASI (dilim 5e, prototip DebtorsPage + BulkRemindSheet).
//
// Saf kurallar (borç yaşı, son ödeme, gün etiketi) widget kurmadan sınanır; sayfa testleri
// özetin, aramanın, sıralamanın ve toplu hatırlatmanın YÜZEYE çıktığını doğrular.

import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/screens/customers/borc_hatirlatma.dart' show ibanEksikUyarisi;
import 'package:sipario/screens/customers/borclular_verisi.dart';
import 'package:sipario/screens/customers/hatirlatma_izi.dart';
import 'package:sipario/repo/team.dart' show yetkiler;

import '../support/borclular_sayfasi.dart';
import '../support/musteri_detay_ortami.dart';

/// Defter satırı kurucusu — saf testlerin tek dili.
class _Defter {
  final List<LedgerEntry> satirlar = [];
  int _sayac = 0;

  String _ekle(String tur, int tutar, String gun, {String? iptalEttigi}) {
    final id = 'e${_sayac++}';
    satirlar.add(LedgerEntry(
      id: id,
      customerId: 'm1',
      entryType: tur,
      amountKurus: tutar,
      reversesEntryId: iptalEttigi,
      occurredAt: '${gun}T09:00:00',
      clientEventId: id,
    ));
    return id;
  }

  String borc(int tutar, String gun) => _ekle('debit', tutar, gun);
  String odeme(int tutar, String gun) => _ekle('payment', -tutar, gun);
  void iptal(String id, int tutar, String gun) =>
      _ekle('correction', tutar, gun, iptalEttigi: id);
}

void main() {
  final bugun = DateTime(2026, 11, 27, 15);

  group('borcOzeti — saf kural', () {
    test('defter yoksa yaş 0 ve son ödeme yok', () {
      final o = borcOzeti(const [], bugun);
      expect(o.yasGun, 0);
      expect(o.sonOdeme, isNull);
    });

    test('ödeme EN ESKİ borçtan düşülür, yaş kapanmayan ilk borcun günüdür', () {
      final d = _Defter()
        ..borc(10000, '2026-10-20')
        ..borc(5000, '2026-11-10')
        ..odeme(10000, '2026-11-12');
      expect(borcOzeti(d.satirlar, bugun).yasGun, 17,
          reason: '20 Ekim borcu kapandı, açık kalan 10 Kasım borcudur');
    });

    test('kısmi ödeme borcu kapatmaz, yaş eskide kalır', () {
      final d = _Defter()
        ..borc(10000, '2026-10-20')
        ..odeme(4000, '2026-11-12');
      expect(borcOzeti(d.satirlar, bugun).yasGun, 38);
    });

    test('son ödeme iptal edilmişse bir öncekine düşer', () {
      final d = _Defter()..borc(20000, '2026-11-01');
      d.odeme(3000, '2026-11-05');
      final son = d.odeme(5000, '2026-11-20');
      d.iptal(son, 5000, '2026-11-21');
      final o = borcOzeti(d.satirlar, bugun);
      expect(o.sonOdeme?.amountKurus, -3000);
    });
  });

  group('gün etiketi', () {
    test('Bugün · Dün · gün ay · başka yıl', () {
      expect(gunEtiketi('2026-11-27T08:00:00', simdi: bugun), 'Bugün');
      expect(gunEtiketi('2026-11-26T23:00:00', simdi: bugun), 'Dün');
      expect(gunEtiketi('2026-11-03T10:00:00', simdi: bugun), '3 Kasım');
      expect(gunEtiketi('2025-12-30T10:00:00', simdi: bugun), '30 Aralık 2025');
      expect(gunEtiketi('bozuk', simdi: bugun), '');
    });

    test('hatırlatma zamanı bugün ve dün için saat taşır', () {
      final iso = DateTime(2026, 11, 27, 14, 5).toUtc().toIso8601String();
      expect(hatirlatmaZamani(iso, simdi: bugun), 'Bugün 14:05');
      final eski = DateTime(2026, 11, 20, 14, 5).toUtc().toIso8601String();
      expect(hatirlatmaZamani(eski, simdi: bugun), '20 Kasım');
    });
  });

  group('HatirlatmaIzi', () {
    test('işaretlenen müşterinin son hatırlatması okunur', () async {
      final iz = HatirlatmaIzi.bellek();
      var bildirim = 0;
      iz.addListener(() => bildirim++);
      expect(iz.son('m1'), isNull);
      await iz.isaretle(['m1'], an: DateTime.utc(2026, 11, 27, 11));
      expect(iz.son('m1'), '2026-11-27T11:00:00.000Z');
      expect(bildirim, 1);
    });
  });

  group('Borçlular sayfası', () {
    late MusteriDetayOrtami ortam;
    late String ayse;
    late String kerem;

    Future<void> kur(WidgetTester tester) async {
      ortam = MusteriDetayOrtami();
      await tester.runAsync(() async {
        ayse = await ortam.musteriEkle('Ayşe Kara', borc: 7500);
        await ortam.telefonEkle(ayse, '+905321112233');
        kerem = await ortam.musteriEkle('Kerem Su');
        await ortam.telefonEkle(kerem, '+905334445566');
        final s = await ortam.siparisAc(kerem, [(null, 'Damacana', 12000, 1)]);
        await ortam.veresiyeTeslim(s);
        await ortam.musteriEkle('Temiz Hesap');
      });
    }

    testWidgets('özet, kart ve defter özeti prototipteki gibi çizilir', (tester) async {
      await kur(tester);
      final sayfa = BorclularSayfasi(tester, ortam);
      await sayfa.ac();

      expect(find.text('Toplam alacak'), findsOneWidget);
      expect(find.text('₺195'), findsOneWidget);
      expect(find.text('2 müşteride'), findsOneWidget);
      expect(find.text('0–7 gün ₺195'), findsOneWidget);
      expect(find.text('8–30 gün ₺0'), findsOneWidget);
      expect(find.text('30+ gün ₺0'), findsOneWidget);
      expect(find.text('Toplu hatırlat'), findsOneWidget);
      expect(find.text('2 borçlu'), findsOneWidget);
      expect(find.text('Temiz Hesap'), findsNothing);

      expect(find.text('₺120'), findsWidgets);
      expect(find.textContaining('0533 444 55 66'), findsOneWidget);
      expect(find.text('Bugün'), findsNWidgets(2), reason: 'iki borç da bugün doğdu');
      expect(find.text('1 ödenmemiş sipariş · en eskisi Bugün'), findsOneWidget);
      expect(find.text('Ödenmemiş sipariş yok, borç elle girilmiş'), findsOneWidget);
      expect(find.text('Hiç ödeme yok'), findsNWidgets(2));
      expect(find.text('Tahsilat al'), findsNWidgets(2));
      expect(find.text('Hatırlat'), findsNWidgets(2));

      await sayfa.kapat();
    });

    testWidgets('arama ad ve telefonla süzer, eşleşme yoksa söyler', (tester) async {
      await kur(tester);
      final sayfa = BorclularSayfasi(tester, ortam);
      await sayfa.ac();

      await sayfa.ara('ayş');
      expect(find.text('Ayşe Kara'), findsOneWidget);
      expect(find.text('Kerem Su'), findsNothing);
      expect(find.text('1 borçlu'), findsOneWidget);

      await sayfa.ara('0533 444');
      expect(find.text('Kerem Su'), findsOneWidget);
      expect(find.text('Ayşe Kara'), findsNothing);

      await sayfa.ara('zzz');
      expect(find.text('Eşleşen borçlu yok'), findsOneWidget);
      expect(find.text('Aramayı değiştirin'), findsOneWidget);
      expect(find.text('Toplam alacak'), findsOneWidget, reason: 'özet aramadan etkilenmez');

      await sayfa.kapat();
    });

    testWidgets('sıralama: en yüksek önce, A–Z adla', (tester) async {
      await kur(tester);
      final sayfa = BorclularSayfasi(tester, ortam);
      await sayfa.ac();

      expect(sayfa.sira(['Ayşe Kara', 'Kerem Su']), ['Kerem Su', 'Ayşe Kara']);
      await sayfa.sirala('A–Z');
      expect(sayfa.sira(['Ayşe Kara', 'Kerem Su']), ['Ayşe Kara', 'Kerem Su']);

      await sayfa.kapat();
    });

    testWidgets('hatırlatma yetkisi yoksa toplu hatırlat çizilmez', (tester) async {
      await kur(tester);
      final sayfa = BorclularSayfasi(tester, ortam);
      await sayfa.ac(yetki: yetkiler(rol: 'kurye', atamaHedefiVar: true));

      expect(find.text('Toplam alacak'), findsOneWidget);
      expect(find.text('Toplu hatırlat'), findsNothing);

      await sayfa.kapat();
    });

    testWidgets('IBAN yoksa toplu gönderim kapalı ve sebebi yazar', (tester) async {
      await kur(tester);
      final sayfa = BorclularSayfasi(tester, ortam);
      await sayfa.ac();
      await sayfa.topluAc();

      expect(find.text('Toplu hatırlatma'), findsOneWidget);
      expect(find.text(ibanEksikUyarisi), findsOneWidget);
      await sayfa.dokun('2 kişiye sırayla gönder');
      expect(sayfa.acilanlar, isEmpty);

      await sayfa.kapat();
    });

    testWidgets('toplu hatırlatma seçilenlere sırayla gönderir ve izi yazar', (tester) async {
      await kur(tester);
      await tester.runAsync(ortam.ibanTanimla);
      final sayfa = BorclularSayfasi(tester, ortam);
      await sayfa.ac();
      await sayfa.topluAc();

      expect(find.text('Mesaj önizlemesi · Kerem Su'), findsOneWidget,
          reason: 'borcu en yüksek olan ilk sırada');
      expect(find.text('Kime gönderilsin'), findsOneWidget);
      expect(find.text('2 kişiye sırayla gönder'), findsOneWidget);

      await sayfa.dokun('Hiçbiri');
      expect(find.text('0 kişiye sırayla gönder'), findsOneWidget);
      await sayfa.dokun('Hepsi');
      await sayfa.dokun('Kerem Su');
      expect(find.text('1 kişiye sırayla gönder'), findsOneWidget);
      expect(find.text('Mesaj önizlemesi · Ayşe Kara'), findsOneWidget);

      await sayfa.gonder('1 kişiye sırayla gönder');
      expect(sayfa.acilanlar, hasLength(1));
      expect(sayfa.acilanlar.single.$1, '+905321112233');
      expect(sayfa.acilanlar.single.$2, contains('Ayşe Kara'));
      expect(sayfa.iz.son(ayse), isNotNull);
      expect(sayfa.iz.son(kerem), isNull);
      expect(find.text('1 hatırlatma gönderildi'), findsOneWidget);
      expect(find.textContaining('Hatırlatma gönderildi · Bugün'), findsOneWidget);

      // Yeniden açınca hatırlatılan kişi seçili gelmez.
      await sayfa.topluAc();
      expect(find.text('1 kişiye sırayla gönder'), findsOneWidget);
      expect(find.textContaining('Hatırlatıldı · Bugün'), findsOneWidget);

      await sayfa.kapat();
    });
  });
}
