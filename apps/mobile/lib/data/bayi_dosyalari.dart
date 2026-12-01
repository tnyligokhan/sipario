import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' show getDatabasesPath;

/// BAYİ BAŞINA YEREL DOSYA (2026-12-01) — telefonda başka bayiyle giriş HİÇBİR ŞEY SİLMEZ ve
/// HİÇBİR ŞEYİ KARIŞTIRMAZ.
///
/// ARIZA (test sunucusunda ölçüldü): yerel veritabanı tekti ve hangi bayiye ait olduğunu bilmiyordu.
/// Çıkış yalnız oturum alanlarını siler (bilerek: aynı bayi dönünce kaldığı yerden devam eder),
/// ama başka bayiyle girişte önceki bayinin müşterileri ve gönderilmemiş kayıtları yeni bayinin
/// oturumuyla sunucuya gitti. Sunucu bir kısmını yeni bayiye yazdı, kalanını kalıcı olarak reddetti
/// ve bant "gönderilemedi" diye kaldı. Tek "çözüm" uygulama verisini silmekti.
///
/// ÇÖZÜM: etkin bayinin dosyası her zaman `sipario.db`dir; arayan tanıma (`CustomerLookup.kt`)
/// sabit bu adı okur ve değişmez. Başka bayiyle girişte etkin dosya `sipario_<anahtar>.db` olarak
/// KENARA ALINIR, yeni bayinin kenardaki dosyası varsa ETKİN olur, yoksa boş dosya açılır ve sunucudan
/// tam indirilir. Önceki bayi geri girince dosyası döner, gönderilmemiş kayıtları kaldığı yerden gider.
///
/// Bu sınıf yalnız KARAR verir ve dosya TAŞIR; veritabanını açıp kapatmak kökün işidir (dosya
/// açıkken taşınamaz).

/// Kenardaki dosyanın anahtarı. Bayi kimliği bilinen dosya bayiyle, v33 öncesi bayisi bilinmeyen
/// dosya son kullanıcısıyla adlanır; ikisi de bilinmiyorsa [bilinmeyen] (veri asla silinmez).
abstract final class BayiAnahtari {
  static String bayi(String tenantId) => tenantId.toLowerCase();
  static String kullanici(String userId) => 'kullanici_${userId.toLowerCase()}';
  static String bilinmeyen(DateTime an) => 'bilinmeyen_${an.toUtc().millisecondsSinceEpoch}';
}

/// Girişte verilen karar: dosya değişecek mi, değişecekse eskisi hangi adla kenara alınacak ve
/// yenisi hangi adlarla aranacak.
class BayiKarari {
  const BayiKarari._(this.degisim, this.eskiAnahtar, this.yeniAdaylar);

  const BayiKarari.ayni() : this._(false, null, const []);

  /// Dosya değişmez: aynı bayi, bayisi bilinmeyen boş dosya ya da bayisini söylemeyen yanıt.
  final bool degisim;

  /// Etkin dosyanın kenara alınacağı anahtar ([degisim] true iken dolu).
  final String? eskiAnahtar;

  /// Yeni bayinin kenardaki dosyası bu sırayla aranır; ilk bulunan etkin olur.
  final List<String> yeniAdaylar;

  /// SAF KARAR — diske bakmaz, testte doğrudan koşar.
  ///
  /// [dosyaBayisi]/[dosyaKullanicisi] etkin dosyanın `sync_meta`sından, [dosyadaVeriVar] ise
  /// "bu dosya sunucuyla hiç konuştu mu ya da gönderilecek kaydı var mı" sorusundan gelir.
  ///
  /// BAYİSİ BİLİNMEYEN DOSYA (v33 öncesi kurulum, güncellemeden sonra hiç senkron olmamış):
  /// aynı kullanıcı giriyorsa aynı bayidir, dosya kalır ve ilk senkron bayiyi öğrenir. Başka
  /// kullanıcı giriyorsa sahibi kesin bilinemez; aynı bayinin iki kullanıcısı da olabilir. Yine
  /// de kenara alınır: yanlış bayiye yazmanın bedeli geri alınamaz, kenara almanın bedeli yalnız
  /// sunucudan bir kez tam indirmektir ve kenardaki dosya eski kullanıcı dönünce geri gelir.
  static BayiKarari ver({
    required String? dosyaBayisi,
    required String? dosyaKullanicisi,
    required bool dosyadaVeriVar,
    required String? yeniBayi,
    required String yeniKullanici,
    required DateTime an,
  }) {
    if (yeniBayi == null) return const BayiKarari.ayni();
    final adaylar = [BayiAnahtari.bayi(yeniBayi), BayiAnahtari.kullanici(yeniKullanici)];

    if (dosyaBayisi != null) {
      return dosyaBayisi.toLowerCase() == yeniBayi.toLowerCase()
          ? const BayiKarari.ayni()
          : BayiKarari._(true, BayiAnahtari.bayi(dosyaBayisi), adaylar);
    }
    if (!dosyadaVeriVar) return const BayiKarari.ayni();
    if (dosyaKullanicisi != null && dosyaKullanicisi.toLowerCase() == yeniKullanici.toLowerCase()) {
      return const BayiKarari.ayni();
    }
    final eski = dosyaKullanicisi != null
        ? BayiAnahtari.kullanici(dosyaKullanicisi)
        : BayiAnahtari.bilinmeyen(an);
    return BayiKarari._(true, eski, adaylar);
  }
}

/// Dosya taşıma yüzeyi. Gerçeği [DiskBayiDosyalari]; testler sahtesini ya da geçici dizini verir.
abstract interface class BayiDosyalari {
  /// Etkin dosyayı [eskiAnahtar] ile kenara alır, [yeniAdaylar]dan ilk bulunanı etkin yapar.
  /// Bulunamazsa etkin dosya YOKTUR ve açılınca boş kurulur. Dönen değer etkin yapılan anahtar
  /// (null = yeni dosya). ÇAĞRILDIĞINDA VERİTABANI KAPALI OLMALIDIR.
  Future<String?> degistir({required String eskiAnahtar, required List<String> yeniAdaylar});
}

class DiskBayiDosyalari implements BayiDosyalari {
  DiskBayiDosyalari({Future<String> Function()? dizin, DateTime Function()? saat})
      : _dizin = dizin ?? getDatabasesPath,
        _saat = saat ?? DateTime.now;

  final Future<String> Function() _dizin;
  final DateTime Function() _saat;

  /// Etkin dosya — `AppDatabase._openOnDevice` ve `CustomerLookup.kt` ile AYNI ad.
  static const String etkinAd = 'sipario.db';

  /// SQLite'ın ana dosyanın yanında bıraktığı eşlikçiler. Ana dosyayla birlikte taşınmazsa
  /// yarım kalmış bir yazım öteki bayinin dosyasına uygulanırdı.
  static const List<String> eslikciler = ['', '-journal', '-wal', '-shm'];

  static String kenarAd(String anahtar) => 'sipario_$anahtar.db';

  @override
  Future<String?> degistir({required String eskiAnahtar, required List<String> yeniAdaylar}) async {
    final dizin = await _dizin();
    String yol(String ad) => p.join(dizin, ad);

    // 1) Etkin dosya kenara. Hedefte bir dosya zaten duruyorsa (olmamalı) ÜSTÜNE YAZILMAZ:
    //    o da zaman damgalı adla korunur. Bu sınıfın hiçbir yolu dosya silmez.
    String? kenaraAlinan;
    if (File(yol(etkinAd)).existsSync()) {
      var hedef = kenarAd(eskiAnahtar);
      if (File(yol(hedef)).existsSync()) {
        hedef = kenarAd('${eskiAnahtar}_${_saat().toUtc().millisecondsSinceEpoch}');
      }
      await _tasi(yol(etkinAd), yol(hedef));
      kenaraAlinan = yol(hedef);
    }

    // 2) Yeni bayinin kenardaki dosyası etkin olur. Düşerse eski dosya YERİNE DÖNER: yarım bir
    //    değişim, boş bir etkin dosya ve kenarda unutulmuş bir bayi bırakırdı.
    try {
      for (final aday in yeniAdaylar) {
        final kaynak = yol(kenarAd(aday));
        if (File(kaynak).existsSync()) {
          await _tasi(kaynak, yol(etkinAd));
          return aday;
        }
      }
      return null;
    } catch (_) {
      if (kenaraAlinan != null && !File(yol(etkinAd)).existsSync()) {
        await _tasi(kenaraAlinan, yol(etkinAd));
      }
      rethrow;
    }
  }

  /// Ana dosyayı ve varsa eşlikçilerini aynı adla taşır. Hedefte artık eşlikçi kaldıysa (önceki
  /// bir kapanıştan) önce O kenara alınır; yeni dosyaya yabancı bir günlük uygulanmasın.
  Future<void> _tasi(String kaynak, String hedef) async {
    for (final ek in eslikciler) {
      final h = File('$hedef$ek');
      if (ek.isNotEmpty && h.existsSync()) {
        await h.rename('$hedef$ek.artik_${_saat().toUtc().millisecondsSinceEpoch}');
      }
      final k = File('$kaynak$ek');
      if (k.existsSync()) await k.rename('$hedef$ek');
    }
  }
}
