// "BU SÜRÜMÜN NOTLARI GÖRÜLDÜ MÜ" — CİHAZ-YEREL, kalıcı (`rehber_deposu.dart` deseni).
//
// İKİ AYRI SORU, İKİ AYRI DAMGA:
//  • pencere: güncellemeden sonraki tek seferlik pencere bu sürüm için gösterildi mi. Gösterilince
//    yazılır, kapatma biçimine bakılmaz; aynı pencere ikinci kez açılıp kimseyi oyalamaz.
//  • okundu: kullanıcı notları gerçekten okudu mu ("Tamam" ya da Yenilikler sayfası). Yazılana
//    kadar menüdeki sürüm satırında "Yeni" durur; pencereyi aceleyle kapatan yine bulur.
//
// SESSİZ TARAF: durum okunamadıysa (dizin yok, test) hiçbir şey gösterilmez.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' show getDatabasesPath;

import 'surum_notlari.dart';

const String kYenilikDosyaAdi = 'sipario_yenilik.txt';

/// Uygulamanın kullandığı depo. Testler kendi örneğiyle değiştirir.
YenilikDeposu yenilikDeposu = YenilikDeposu();

class YenilikDeposu extends ChangeNotifier {
  YenilikDeposu({Future<String> Function()? dizin, String? surum})
      : _dizin = dizin ?? getDatabasesPath,
        surum = surum ?? kSurumNotlari.first.surum;

  final Future<String> Function() _dizin;

  /// Bu derlemenin sürümü (en üstteki not; pubspec ile aynı olduğu testle kilitli).
  final String surum;

  File? _dosya;
  String? _pencere;
  String? _okundu;
  bool _hazir = false;

  bool get pencereGerekli => _hazir && _pencere != surum && _okundu != surum;
  bool get yeniVar => _hazir && _okundu != surum;

  /// Açılışta bir kez okunur.
  ///
  /// Dosya hiç yoksa iki hâl vardır ve [oturumVardi] ayırır: oturum zaten açıksa bu eski bir
  /// kullanıcının güncellemesidir, notlar gösterilir. Oturum yoksa uygulama yeni kurulmuştur;
  /// "neler değişti" anlamsızdır, sürüm sessizce görülmüş sayılır.
  Future<void> yukle({required bool oturumVardi}) async {
    if (_hazir) return;
    try {
      final f = File(p.join(await _dizin(), kYenilikDosyaAdi));
      if (await f.exists()) {
        for (final satir in await f.readAsLines()) {
          final ayrac = satir.indexOf('=');
          if (ayrac <= 0) continue;
          final deger = satir.substring(ayrac + 1).trim();
          switch (satir.substring(0, ayrac).trim()) {
            case 'pencere':
              _pencere = deger;
            case 'okundu':
              _okundu = deger;
          }
        }
        _dosya = f;
      } else {
        _dosya = f;
        if (!oturumVardi) {
          _pencere = _okundu = surum;
          await _yaz();
        }
      }
      _hazir = true;
      notifyListeners();
    } on Object catch (e) {
      debugPrint('Yenilik durumu okunamadı: $e');
    }
  }

  Future<void> pencereGosterildi() async {
    if (!_hazir || _pencere == surum) return;
    _pencere = surum;
    notifyListeners();
    await _yaz();
  }

  Future<void> okundu() async {
    if (!yeniVar) return;
    _okundu = surum;
    notifyListeners();
    await _yaz();
  }

  Future<void> _yaz() async {
    try {
      await _dosya?.writeAsString('pencere=${_pencere ?? ''}\nokundu=${_okundu ?? ''}',
          flush: true);
    } on Object catch (e) {
      debugPrint('Yenilik durumu yazılamadı: $e');
    }
  }
}
