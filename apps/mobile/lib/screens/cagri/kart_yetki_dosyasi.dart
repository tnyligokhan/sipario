// YERLİ ÇAĞRI KARTININ YETKİSİ — kart hangi bölümleri çizebilir (dilim 10).
//
// Telefon çalarken kartı Kotlin çizer ve o anda Flutter motoru HİÇ BAŞLAMAZ; kullanıcının rolü
// yerli tarafa ancak iki tarafın da okuyabildiği düz bir dosyayla geçer (tema ve arayan tanıma
// tercihiyle aynı desen: `tema_deposu.dart`, `arayan_tanima_ayari.dart`). Yerli okuyucu
// `CallerAyrinti.yetkiOku`, dosya adı iki tarafta elle senkron tutulur.
//
// İçerik `anahtar=değer` satırlarıdır:
//   defter=1   hesap hareketleri çizilebilir (`musteriGecmisDefteri`)
//   siparis=1  her zamanki sipariş ve "Aynısını tekrarla" çizilebilir (`siparisAcma` + yazılabilir)
//   benim=<id> oturumdaki kullanıcı (açık sipariş "Sizde" mi)
//   muaf=1     kayıtsız numarada "Kişisel numara, bir daha gösterme" çizilebilir (patron)
//
// DOSYA YOKSA yerli kart yetkiye bağlı bölümleri ÇİZMEZ: kişinin göremeyeceği veriyi göstermektense
// eksik göstermek yeğdir. Dosya kabuk her açıldığında ve rol/abonelik değiştiğinde yazılır.

import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' show getDatabasesPath;

import 'cagri_eylem_kanali.dart' show cagriKopruAcik;

/// `CallerAyrinti.YETKI_DOSYA` aynası.
const String kKartYetkiDosyaAdi = 'sipario_kart_yetki.txt';

/// Kartın görebileceği veri — değer nesnesi. İçeriği yerli okuyucunun beklediği metindir.
class KartYetkisi {
  const KartYetkisi({
    required this.defter,
    required this.siparis,
    this.benimId,
    this.muaf = false,
  });

  final bool defter;
  final bool siparis;
  final String? benimId;
  final bool muaf;

  String get icerik => 'defter=${defter ? 1 : 0}\n'
      'siparis=${siparis ? 1 : 0}\n'
      'benim=${benimId ?? ''}\n'
      'muaf=${muaf ? 1 : 0}\n';
}

/// Yetkiyi diske yazar; aynı içeriği ikinci kez yazmaz (kabuk bunu her `sync_meta` turunda
/// çağırır, tur başına disk yazımı boşa iş olurdu).
class KartYetkiDosyasi {
  /// Cihazdaki gerçek depo.
  KartYetkiDosyasi() : _dizin = getDatabasesPath;

  /// Test/geçici kip — disk yok, son içerik bellekte durur.
  KartYetkiDosyasi.bellek() : _dizin = null;

  final Future<String> Function()? _dizin;
  String? _son;

  /// Son yazılan (ya da bellek kipinde tutulan) içerik.
  String? get son => _son;

  Future<void> yaz(KartYetkisi yetki) async {
    final icerik = yetki.icerik;
    if (icerik == _son) return;
    _son = icerik;
    final dizin = _dizin;
    // Köprü yalnız Android'de vardır; testte ve diğer platformlarda yerli kart yoktur.
    if (dizin == null || !cagriKopruAcik) return;
    try {
      await File(p.join(await dizin(), kKartYetkiDosyaAdi)).writeAsString(icerik, flush: true);
    } on Object catch (e) {
      // Yazılamazsa yerli kart yetkili bölümleri çizmez; arayan tanıma çalışmaya devam eder.
      debugPrint('Kart yetkisi yazılamadı: ${e.runtimeType}');
      _son = null;
    }
  }
}

/// Kabuğun kullandığı TEK depo — dikiş. Testler `.bellek()` ile değiştirir.
KartYetkiDosyasi kartYetkiDosyasi = KartYetkiDosyasi();
