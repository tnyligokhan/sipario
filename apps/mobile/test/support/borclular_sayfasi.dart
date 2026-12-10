// BORÇLULAR SAYFASI TESTLERİNİN SAYFA NESNESİ (dilim 5e, 2026-12-10) — sayfayı kurar, arar,
// sıralar, toplu hatırlatmayı yürütür. WhatsApp açılışları sahte açıcıya düşer ve kaydedilir.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/customers/borclular_ekrani.dart';
import 'package:sipario/screens/customers/hatirlatma_izi.dart';
import 'package:sipario/screens/customers/toplu_hatirlatma.dart';
import 'package:sipario/screens/team.dart';

import 'kabuk_yardimcilari.dart';
import 'musteri_detay_ortami.dart';
import 'yetki_yardimcilari.dart';

class BorclularSayfasi {
  BorclularSayfasi(this.tester, this.ortam);

  final WidgetTester tester;
  final MusteriDetayOrtami ortam;
  final HatirlatmaIzi iz = HatirlatmaIzi.bellek();

  /// Toplu gönderimde açılan WhatsApp'lar: (telefon, mesaj).
  final List<(String?, String)> acilanlar = [];

  late final TopluWhatsappAcici _eskiAcici;

  Future<void> ac({RolYetkileri? yetki}) async {
    _eskiAcici = topluWhatsappAc;
    topluWhatsappAc = (telefon, mesaj) async {
      acilanlar.add((telefon, mesaj));
      return null;
    };
    addTearDown(() => topluWhatsappAc = _eskiAcici);
    await ekranaKoy(
      tester,
      BorclularEkrani(db: ortam.db, writable: true, yetki: yetki ?? tamYetki, iz: iz),
    );
    await bekle();
  }

  /// Akış turları: sorgular gerçek zamanda koşar, ardından çizim.
  Future<void> bekle() async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> ara(String metin) async {
    await tester.enterText(find.byType(TextField).first, metin);
    await tester.pump();
  }

  Future<void> sirala(String secenek) async {
    await tester.tap(find.text(secenek));
    await tester.pump();
  }

  /// Kartların ekrandaki sırası (verilen adlar arasından, yukarıdan aşağı).
  List<String> sira(List<String> adlar) {
    final konum = {for (final a in adlar) a: tester.getTopLeft(find.text(a).first).dy};
    return [...adlar]..sort((a, b) => konum[a]!.compareTo(konum[b]!));
  }

  Future<void> topluAc() async {
    await tester.tap(find.text('Toplu hatırlat'));
    await bekle();
  }

  Future<void> dokun(String metin) async {
    await tester.tap(find.text(metin).last);
    await tester.pump();
  }

  /// Toplu gönderimi başlatır ve bitişini bekler.
  Future<void> gonder(String dugme) async {
    await tester.tap(find.text(dugme));
    await bekle();
    await bekle();
  }

  Future<void> kapat() async {
    await kapatAgaci(tester);
    await tester.runAsync(ortam.kapat);
  }
}

/// `kabuk_yardimcilari.kapat` ile ad çakışmasın diye ince sarmal.
Future<void> kapatAgaci(WidgetTester tester) => kapat(tester);
