// HATIRLATMA İZİ — "Hatırlatma gönderildi · Bugün 14:05" (prototip DebtorsPage + BulkRemind).
//
// CİHAZ-YEREL (karar, dilim 5): iz müşteri satırına yazılsaydı senkronlanırdı, ama müşteri
// yükü sunucuda TAM SATIR uygulanır ve bilinmeyen alan sözleşme değişikliği ister (API MINOR +
// göç). İz bir hatırlatıcıdır, para ya da kayıt değildir; cihazda tutmak yeter. Aynı bayinin
// iki telefonu birbirinin izini görmez — kabul edilen sınır.
//
// `tutamac_deposu.dart` deseni: veritabanı dizininde küçük bir JSON dosyası, yeni paket yok,
// hata yutulur (iz okunamazsa ekran izsiz çalışır). Testler `HatirlatmaIzi.bellek()` kullanır.
// İçerik yalnız müşteri kimliği ve zaman damgasıdır (kişisel veri yok). 30 günden eski iz
// okunurken atılır.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' show getDatabasesPath;

const String kHatirlatmaDosyaAdi = 'sipario_hatirlatma.json';

/// Uygulamanın kullandığı iz. Testler `HatirlatmaIzi.bellek()` ile değiştirir.
HatirlatmaIzi hatirlatmaIzi = HatirlatmaIzi();

class HatirlatmaIzi extends ChangeNotifier {
  HatirlatmaIzi() : _dizin = getDatabasesPath;

  /// Test kipi — disk yok.
  HatirlatmaIzi.bellek() : _dizin = null;

  static const Duration saklamaSuresi = Duration(days: 30);

  final Future<String> Function()? _dizin;
  Map<String, String> _iz = {};
  bool _yuklendi = false;

  /// Müşteriye en son hatırlatmanın zamanı (UTC ISO); yoksa null.
  String? son(String musteriId) => _iz[musteriId];

  Future<File?> _dosya() async {
    final dizin = _dizin;
    if (dizin == null) return null;
    try {
      return File(p.join(await dizin(), kHatirlatmaDosyaAdi));
    } on Object {
      return null;
    }
  }

  /// Diskteki izi bir kez okur; eski kayıtları atar.
  Future<void> yukle({DateTime? simdi}) async {
    if (_yuklendi) return;
    _yuklendi = true;
    final f = await _dosya();
    if (f == null) return;
    try {
      if (!await f.exists()) return;
      final ham = jsonDecode(await f.readAsString());
      if (ham is! Map) return;
      final sinir = (simdi ?? DateTime.now()).toUtc().subtract(saklamaSuresi);
      _iz = {
        for (final e in ham.entries)
          if (e.key is String && e.value is String && _taze(e.value as String, sinir))
            e.key as String: e.value as String,
      };
      notifyListeners();
    } on Object catch (e) {
      debugPrint('Hatırlatma izi okunamadı: $e');
    }
  }

  static bool _taze(String iso, DateTime sinir) {
    final t = DateTime.tryParse(iso);
    return t != null && t.isAfter(sinir);
  }

  /// Hatırlatma gönderildi (WhatsApp hazır mesajla açıldı).
  Future<void> isaretle(Iterable<String> musteriIdler, {DateTime? an}) async {
    final iso = (an ?? DateTime.now()).toUtc().toIso8601String();
    for (final id in musteriIdler) {
      _iz[id] = iso;
    }
    notifyListeners();
    final f = await _dosya();
    if (f == null) return;
    try {
      await f.writeAsString(jsonEncode(_iz), flush: true);
    } on Object catch (e) {
      debugPrint('Hatırlatma izi yazılamadı: $e');
    }
  }
}
