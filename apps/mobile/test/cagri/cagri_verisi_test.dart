// ÇAĞRI GEÇMİŞİNİN VERİ KURALLARI (prototip `CallsPage`, dilim 8).
//
// KİLİTLENENLER:
//   ① geri arama TÜRETİLİR: cevapsızdan SONRA aynı numarayla kurulan ilk temas (giden ya da
//     açılan gelen). Önceki temas ve başka numara sayılmaz, silinmiş kayıt sayılmaz;
//   ② muaf numara listeye ve özete hiç girmez (silinmiş muaf kaydı süzmez);
//   ③ Cevapsız ve Kayıtsız süzgeçleri sorguda çalışır;
//   ④ bugün özeti: gelen (cevapsız dahil), cevapsız, bekleyen, siparişe dönen yüzdesi.

import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/cagri/cagri_gunlugu.dart';
import 'package:sipario/screens/cagri/cagri_model.dart';

import '../support/cagri_ortami.dart';

void main() {
  late CagriOrtami o;

  setUp(() => o = CagriOrtami());
  tearDown(() => o.kapat());

  Future<Map<String, AramaKaydi>> kayitlar({CagriSuzgeci suzgec = CagriSuzgeci.tumu}) async => {
        for (final a in await aramaKayitlariAkisi(o.db, suzgec: suzgec).first) a.id: a,
      };

  group('geri arama', () {
    test('cevapsızdan sonraki giden arama geri arama sayılır', () async {
      await o.cagri('c1', numara: '+905321112233', yon: 'missed', dkOnce: 30);
      await o.cagri('g1', numara: '05321112233', yon: 'outgoing', dkOnce: 10);

      final c1 = (await kayitlar())['c1']!;
      expect(c1.geriAramaZamani, isNotNull, reason: 'son 10 hane eşleşir, biçim farkı önemsiz');
      expect(c1.geriAranmayiBekliyor, isFalse);
    });

    test('cevapsızdan sonra açılan gelen arama da temastır', () async {
      await o.cagri('c1', numara: '+905321112233', yon: 'missed', dkOnce: 30);
      await o.cagri('i1', numara: '+905321112233', yon: 'incoming', dkOnce: 5);
      expect((await kayitlar())['c1']!.geriAranmayiBekliyor, isFalse);
    });

    test('önceki temas, ikinci cevapsız, başka numara ve silinmiş kayıt geri arama değildir',
        () async {
      await o.cagri('once', numara: '+905321112233', yon: 'outgoing', dkOnce: 60);
      await o.cagri('c1', numara: '+905321112233', yon: 'missed', dkOnce: 30);
      await o.cagri('c2', numara: '+905321112233', yon: 'missed', dkOnce: 20);
      await o.cagri('baska', numara: '+905329998877', yon: 'outgoing', dkOnce: 10);
      await o.cagri('sil', numara: '+905321112233', yon: 'outgoing', dkOnce: 5, silinmis: true);

      final k = await kayitlar();
      expect(k['c1']!.geriAranmayiBekliyor, isTrue);
      expect(k['c2']!.geriAranmayiBekliyor, isTrue);
      expect(k.containsKey('sil'), isFalse);
    });

    test('geri arama alanı yalnız cevapsız satırda dolar', () async {
      await o.cagri('i1', numara: '+905321112233', yon: 'incoming', dkOnce: 30);
      await o.cagri('g1', numara: '+905321112233', yon: 'outgoing', dkOnce: 10);
      expect((await kayitlar())['i1']!.geriAramaZamani, isNull);
    });
  });

  test('muaf numara listeye girmez; silinmiş muaf kaydı süzmez', () async {
    await o.muaf('+905551112233');
    await o.muaf('+905554445566', silinmis: true);
    await o.cagri('muaf', numara: '+905551112233', yon: 'missed', dkOnce: 10);
    await o.cagri('eski', numara: '+905554445566', yon: 'missed', dkOnce: 10);
    await o.cagri('normal', numara: '+905321112233', yon: 'incoming', dkOnce: 5);

    final k = await kayitlar();
    expect(k.keys, unorderedEquals(['eski', 'normal']));
    final ozet = await watchCagriGunuOzeti(o.db).first;
    expect(ozet.aramalar.map((a) => a.id), isNot(contains('muaf')));
  });

  test('Cevapsız ve Kayıtsız süzgeçleri sorguda daraltır', () async {
    await o.musteri('m1', 'Ahmet');
    await o.cagri('c1', numara: '+905321112233', yon: 'missed', dkOnce: 30);
    await o.cagri('i1', numara: '+905329998877', yon: 'incoming', dkOnce: 20, musteriId: 'm1');
    await o.cagri('g1', numara: '+905321112233', yon: 'outgoing', dkOnce: 10);

    expect((await kayitlar(suzgec: CagriSuzgeci.cevapsiz)).keys, ['c1']);
    expect((await kayitlar(suzgec: CagriSuzgeci.kayitsiz)).keys, unorderedEquals(['c1', 'g1']));
    expect((await kayitlar()).keys, hasLength(3));
  });

  test('bugün özeti: gelen, cevapsız, bekleyen ve siparişe dönen yüzde', () async {
    await o.cagri('c1', numara: '+905321112233', yon: 'missed', dkOnce: 3);
    await o.cagri('c2', numara: '+905321110000', yon: 'missed', dkOnce: 2);
    await o.cagri('g2', numara: '+905321110000', yon: 'outgoing', dkOnce: 1);
    await o.cagri('s1', numara: '+905329998877', yon: 'incoming', dkOnce: 2, siparisId: 'o1');
    await o.cagri('i1', numara: '+905327776655', yon: 'incoming', dkOnce: 1);
    // Dünden kalan çağrı özete girmez.
    await o.cagri('dun', numara: '+905320000000', yon: 'missed', dkOnce: 60 * 30);

    final ozet = await watchCagriGunuOzeti(o.db).first;
    expect(ozet.gelen, 4, reason: 'cevapsızlar dahil, giden hariç');
    expect(ozet.cevapsiz, 2);
    expect(ozet.bekleyenler.map((a) => a.id), ['c1']);
    expect(ozet.siparisYuzdesi, 25);
  });

  test('aramasız günde özet sıfırdır, yüzde sıfıra bölünmez', () async {
    final ozet = await watchCagriGunuOzeti(o.db).first;
    expect(ozet.gelen, 0);
    expect(ozet.siparisYuzdesi, 0);
    expect(ozet.bekleyenler, isEmpty);
  });
}
