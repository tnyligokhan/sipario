// UYGULAMA İÇİ BİLDİRİM KARTI — prototip `PushBanner` (dilim 10).
//
// Uygulama ÖN PLANDAYKEN gelen dürtü sistem rafına değil ekranın üstüne kart olarak düşer:
// bayi uygulamaya bakıyorken telefonun kendi bildirimi aynı haberi ikinci kez gösterirdi.
// Kart 6 saniye durur, dokununca bildirimin hedefi açılır ve kutudaki satır okundu sayılır.
//
// ══ YÜZEY YOKSA SİSTEM BİLDİRİMİ ════════════════════════════════════════════════════════
// Kartı çizecek bir yüzey (kabuk) bağlı değilse [goster] false döner ve çağıran eski yola
// (sistem bildirimi) düşer. Giriş ekranında, sihirbazda ya da ilk indirmede gelen dürtü bu
// yüzden kaybolmaz.
//
// KATEGORİ TERCİHİ ÖNCE GELİR: kapalı kategori kart da açmaz (çağıran `kategoriAcikMi`yi
// karttan önce sorar); tercih kuralı tek yerde kalır.

import 'package:flutter/foundation.dart';

import 'bildirim_sozlesmesi.dart';

/// Kartın ekranda kalma süresi.
const Duration kUygulamaIciKartSuresi = Duration(seconds: 6);

/// Ekrandaki kart ve onu çizen yüzeylerin sayımı. Tek örnek: [uygulamaIciKart].
class UygulamaIciKart extends ChangeNotifier {
  BildirimTaslagi? _gosterilen;
  int _sira = 0;
  int _yuzey = 0;

  /// Şu an gösterilen taslak; yoksa null.
  BildirimTaslagi? get gosterilen => _gosterilen;

  /// Her yeni kartta artar: aynı kimlikle gelen ikinci dürtü de süreyi baştan başlatır.
  int get sira => _sira;

  /// Kartı çizebilecek bir yüzey bağlı mı?
  bool get yuzeyVar => _yuzey > 0;

  void yuzeyBagla() => _yuzey++;

  void yuzeyBirak() {
    if (_yuzey > 0) _yuzey--;
    if (_yuzey == 0) _gosterilen = null;
  }

  /// Kartı açar. Yüzey yoksa açmaz ve false döner (çağıran sistem bildirimine düşer).
  bool goster(BildirimTaslagi t) {
    if (!yuzeyVar) return false;
    _gosterilen = t;
    _sira++;
    notifyListeners();
    return true;
  }

  void kapat() {
    if (_gosterilen == null) return;
    _gosterilen = null;
    notifyListeners();
  }
}

final UygulamaIciKart uygulamaIciKart = UygulamaIciKart();

/// Bildirim kategorisinin simgesi (Lucide adı). Kart ve Bildirimler listesi aynısını kullanır;
/// [kategoriAdi] `BildirimKategori.name` biçimindedir (kutu satırı bunu saklar).
String bildirimIkonu(String kategoriAdi) => switch (kategoriAdi) {
      'siparisAtandi' => 'ClipboardList',
      'siparisIptal' || 'siparisIptalOnayi' => 'CircleX',
      'siparisTeslim' => 'CircleCheck',
      'kasaDevri' => 'Wallet',
      'giderOnayi' => 'ReceiptTurkishLira',
      'yeniCihaz' => 'Smartphone',
      'gunSonuOzeti' => 'ChartColumn',
      'gunKapanisHatirlatma' => 'CalendarClock',
      'guncellemeVar' => 'Download',
      'kullanimHakki' => 'Route',
      _ => 'Bell',
    };
