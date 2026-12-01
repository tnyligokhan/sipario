import 'package:flutter/material.dart';

import 'auth/session.dart';
import 'data/app_database.dart';
import 'data/bayi_dosyalari.dart';

/// UYGULAMANIN EN ÜSTÜ — yerel veritabanının SAHİBİ (2026-12-01).
///
/// NEDEN AYRI BİR KATMAN: bayi değişiminde veritabanı dosyası değişir ve açık bir dosya
/// taşınamaz. Uygulamanın geri kalanı (oturum, senkron, push, ekranlar) veritabanını kurulurken
/// alır ve ömrü boyunca tutar. Dosyayı değiştirebilmek için onların HEPSİNİ söküp yeni dosyayla
/// yeniden kurmak gerekir; bunu ancak onları kuran katman yapabilir.
///
/// Değişim sırası pazarlıksızdır: (1) ağaç sökülür, böylece senkron ve zamanlayıcılar durur,
/// (2) dosya kapanır, (3) dosyalar taşınır, (4) yeni dosya açılır ve oturum ona yazılır,
/// (5) ağaç yeni dosyayla kurulur ve ilk senkron yeni bayinin verisini indirir.
class VeriKoku extends StatefulWidget {
  const VeriKoku({
    super.key,
    required this.db,
    required this.uygulama,
    this.dosyalar,
    this.ac,
  });

  /// İlk açılışta etkin dosya.
  final AppDatabase db;

  /// Verilen veritabanı ve değişim kancasıyla uygulamayı kurar. Her değişimde YENİDEN çağrılır.
  final Widget Function(AppDatabase db, Future<void> Function(BayiDegisimi) bayiDegistir) uygulama;

  /// Dosya taşıyıcı; verilmezse gerçek disk. Testler geçici dizin verir.
  final BayiDosyalari? dosyalar;

  /// Etkin dosyayı açar; verilmezse cihazdaki `sipario.db`.
  final AppDatabase Function()? ac;

  @override
  State<VeriKoku> createState() => _VeriKokuState();
}

class _VeriKokuState extends State<VeriKoku> {
  late AppDatabase _db = widget.db;
  late final BayiDosyalari _dosyalar = widget.dosyalar ?? DiskBayiDosyalari();
  late final AppDatabase Function() _ac = widget.ac ?? AppDatabase.file;

  /// Her değişimde artar; uygulamanın anahtarıdır, yani eski ağaç TAMAMEN sökülür.
  int _nesil = 0;
  bool _geciste = false;

  Future<void> _bayiDegistir(BayiDegisimi degisim) async {
    final eskiAnahtar = degisim.karar.eskiAnahtar;
    if (eskiAnahtar == null) return; // değişim kararı her zaman eski anahtarı taşır

    setState(() => _geciste = true);
    // Eski ağacın sökülmesi (dispose → senkron durur) bu karede olur; dosya ondan SONRA kapanır.
    await WidgetsBinding.instance.endOfFrame;
    await _db.close();

    AppDatabase yeni;
    try {
      await _dosyalar.degistir(eskiAnahtar: eskiAnahtar, yeniAdaylar: degisim.karar.yeniAdaylar);
      yeni = _ac();
      await degisim.yaz(yeni);
    } catch (_) {
      // Taşıma ya da yazım düştü: uygulama KAPALI bir veritabanıyla kalamaz. Etkin ne varsa
      // açılır ve giriş ekranı döner (oturum yazılmadığı için). Hiçbir dosya silinmedi.
      yeni = _ac();
    }
    if (!mounted) return;
    setState(() {
      _db = yeni;
      _nesil++;
      _geciste = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_geciste) return const _Gecis();
    return KeyedSubtree(key: ValueKey(_nesil), child: widget.uygulama(_db, _bayiDegistir));
  }
}

/// Dosya değişimi sürerken kısa bir bekleme ekranı. Uygulamanın teması bu anda yok (ağaç söküldü),
/// bu yüzden kendi sade çerçevesini taşır.
class _Gecis extends StatelessWidget {
  const _Gecis();

  @override
  Widget build(BuildContext context) => const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        ),
      );
}
