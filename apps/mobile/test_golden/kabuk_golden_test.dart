// Dilim 1 — kabuk: çekmece ve alt çubuk. Prototip karşılıkları: `#drawer=1`, `#tab=home` alt kısmı.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/screens/shell/alt_nav.dart';
import 'package:sipario/screens/shell/cekmece.dart';
import 'package:sipario/screens/shell/cekmece_ozeti.dart';
import 'package:sipario/theme/components/atoms.dart';

import 'support/golden_sahnesi.dart';

class _Kabuk extends StatelessWidget {
  const _Kabuk({required this.cekmece});

  final bool cekmece;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SipMeshZemin(
        child: Stack(
          children: [
            Column(
              children: [
                const Expanded(child: SizedBox()),
                SipAltNav(aktif: SipSekme.ana, onSec: (_) {}, onEkle: () {}, acikSiparis: 6),
              ],
            ),
            SipCekmece(
              acik: cekmece,
              onKapat: () {},
              isletmeAdi: 'Yıldız Su ve Tüp',
              kullaniciAdi: 'Hasan Yıldız',
              rol: 'patron',
              onGiris: (_) {},
              aktif: CekmeceGiris.borclular,
              abonelikMetni: 'Deneme · 12 gün',
              otoSiralamaHakki: 4,
              otoSiralamaAylik: 50,
              surum: '1.23.0',
              isletmeGorunur: true,
              onDestek: () {},
              uyari: CekmeceUyarisi(
                ikon: 'CloudOff',
                metin: 'Çevrimdışı · 3 kayıt telefonda bekliyor',
                onTap: () {},
              ),
              ozet: const CekmeceOzeti(
                borcluSayisi: 4,
                borcToplamKurus: 422000,
                bugunArama: 8,
                geriAranacak: 2,
                acikSiparis: 6,
                okunmamis: 1,
                urunSayisi: 37,
                aktifKurye: 2,
                sahadakiKurye: 2,
                giderKategoriSayisi: 5,
                muafSayisi: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  testWidgets('kabuk — alt çubuk', (tester) async {
    await GoldenSahnesi(tester).ciz('d1_altcubuk', const _Kabuk(cekmece: false));
  });
  testWidgets('kabuk — çekmece', (tester) async {
    final s = GoldenSahnesi(tester);
    await s.ciz('d1_cekmece', const _Kabuk(cekmece: true), sureBekle: const Duration(seconds: 1));
  });
}
