import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/bildirim/bildirim_kategori_satiri.dart';
import 'package:sipario/bildirim/bildirim_sozlesmesi.dart';

/// Bildirim tercihleri üç grupta listelenir (dilim 8). Yeni kategori bir gruba eklenmezse
/// ayarlarda HİÇ görünmez ve kapatılamaz; bu test onu yakalar.
void main() {
  test('her bildirim kategorisi tam bir gruptadır', () {
    final hepsi = [for (final (_, liste) in kBildirimGruplari) ...liste];
    expect(hepsi.toSet(), BildirimKategori.values.toSet());
    expect(hepsi.length, BildirimKategori.values.length, reason: 'iki grupta birden duran yok');
  });
}
