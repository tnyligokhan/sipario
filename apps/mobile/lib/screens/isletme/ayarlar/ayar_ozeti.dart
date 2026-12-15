// AYARLAR SAYFASININ CANLI ÖZETİ — satır alt başlıklarındaki sayılar ve arayan tanıma durumu.
//
// Sayılar tek sorguda okunur (ürün, aktif kurye, muaf numara). Üç küçük tablonun sayımıdır,
// sayfa açıkken başka cihazdan inen değişiklik de görünsün diye akıştır.

import 'package:flutter/services.dart';

import '../../../data/app_database.dart';
import '../../sihirbaz/izin_sihirbazi.dart' show kPhase0Kanali;

/// Ayarlar satırlarının sayıları.
class AyarOzeti {
  const AyarOzeti({this.urun = 0, this.aktifKurye = 0, this.muaf = 0});

  /// Silinmemiş ürün sayısı (satışta olmayanlar dahil).
  final int urun;

  /// Durumu `active` olan kurye sayısı.
  final int aktifKurye;

  /// Silinmemiş muaf numara sayısı.
  final int muaf;
}

/// Ayarlar sayfasının sayıları — ürün, aktif kurye, muaf numara.
Stream<AyarOzeti> watchAyarOzeti(AppDatabase db) => db
    .customSelect(
      'SELECT '
      '(SELECT COUNT(*) FROM products WHERE deleted_at IS NULL) AS urun, '
      "(SELECT COUNT(*) FROM users WHERE role = 'kurye' AND status = 'active') AS kurye, "
      '(SELECT COUNT(*) FROM exempt_numbers WHERE deleted_at IS NULL) AS muaf',
      readsFrom: {db.products, db.users, db.exemptNumbers},
    )
    .watchSingle()
    .map((r) => AyarOzeti(
          urun: r.read<int>('urun'),
          aktifKurye: r.read<int>('kurye'),
          muaf: r.read<int>('muaf'),
        ));

/// Arayan tanımanın zorunlu iki izni verilmiş mi (arama rolü + üstte gösterme).
///
/// Kanal yoksa (test, iOS) null döner: durum bilinmiyor demektir, sayfa uydurma bir "hazır"
/// ya da "kaçırabilir" yazmaz.
Future<bool?> arayanTanimaHazirMi([MethodChannel kanal = kPhase0Kanali]) async {
  try {
    final s = await kanal.invokeMapMethod<String, dynamic>('status');
    if (s == null || s.isEmpty) return null;
    return s['hasScreeningRole'] == true && s['canDrawOverlays'] == true;
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}
