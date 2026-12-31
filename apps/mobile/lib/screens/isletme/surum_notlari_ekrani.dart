// YENİLİKLER — sürüm notları ekranı. Veri ve kurallar `guncelleme/surum_notlari.dart`ta.
//
// Menü başlığındaki sürüm satırından ve Ayarlar → Hakkında → Yenilikler'den açılır; açılınca bu
// sürümün notları okunmuş sayılır (`yenilik_deposu.dart`). Ağa ÇIKMAZ: metinler derlemenin içindedir
// (gerekçe kaynak dosyanın başlığında), yani çevrimdışı bayide de eksiksiz açılır.
//
// MAĞAZA KURALI (BRIEF): bu ekranda fiyat/abonelik/satın alma/üyelik dili YOKTUR. Notların
// kendisi de aynı kurala tabidir ve testle taranır.

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../guncelleme/surum_notlari.dart';
import '../../guncelleme/yenilik_deposu.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Cihazda KOŞAN sürümün adı ("0.14.0"); okunamazsa null.
///
/// Yapı numarası BİLEREK alınmaz — bu ekranın sorusu "hangi APK?" değil "hangi sürümdeyim?".
/// Platform kanalı yoksa (test ortamı) ÇÖKMEZ, null döner ve ekran yalnız "şu anki" işaretini
/// kaybeder: notlar bir sürüm etiketi yüzünden okunamaz hâle gelemez.
Future<String?> calisanSurumAdi() async {
  try {
    final bilgi = await PackageInfo.fromPlatform();
    final ad = bilgi.version.trim();
    return ad.isEmpty ? null : ad;
  } catch (_) {
    return null;
  }
}

class SurumNotlariEkrani extends StatelessWidget {
  const SurumNotlariEkrani({super.key, this.surumOkuyucu});

  /// Test/önizleme yolu — verilmezse cihazın gerçek sürümü ([calisanSurumAdi]).
  final Future<String?> Function()? surumOkuyucu;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.sip.bg,
      body: SafeArea(
        child: Column(
          children: [
            SipUst(
              baslik: 'Yenilikler',
              alt: 'Sipario\'da neler değişti',
              onGeri: () => Navigator.of(context).pop(),
            ),
            Expanded(
              // Sürüm okuması ASENKRON ama liste ONA BAĞLI DEĞİL: notlar hemen çizilir,
              // gelen sürüm yalnız bir rozet ekler. Ters kursaydık (FutureBuilder tüm
              // listeyi sarsaydı) platform kanalının yavaş olduğu ilk karede ekran boş
              // görünür ve bayi "yenilik yok" sanırdı.
              child: FutureBuilder<String?>(
                future: (surumOkuyucu ?? calisanSurumAdi)(),
                builder: (context, snap) => _Liste(calisanSurum: snap.data),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Liste extends StatefulWidget {
  const _Liste({required this.calisanSurum});

  final String? calisanSurum;

  @override
  State<_Liste> createState() => _ListeState();
}

/// AKORDEON (dilim 10, prototip NotesPage): bir anda tek kart açıktır. Açılışta cihazda koşan
/// sürümün kartı açılır; o bilinmiyorsa en yenisi. Kullanıcı bir kartı açınca seçim onundur,
/// sürüm okuması sonradan gelse de değişmez.
class _ListeState extends State<_Liste> {
  int? _acik;
  bool _secildi = false;

  @override
  void initState() {
    super.initState();
    yenilikDeposu.okundu();
  }

  @override
  Widget build(BuildContext context) {
    final simdiki = surumNotuBul(widget.calisanSurum);
    final varsayilan = simdiki == null ? 0 : kSurumNotlari.indexOf(simdiki);
    final acik = _secildi ? _acik : varsayilan;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 4, SipSpace.govde, 40),
      itemCount: kSurumNotlari.length + 1,
      itemBuilder: (context, i) {
        if (i == kSurumNotlari.length) {
          return Padding(
            padding: const EdgeInsets.only(top: SipSpace.md),
            child: Text(
              'Daha eski sürümlerin notları listede tutulmuyor',
              textAlign: TextAlign.center,
              style: SipText.yardimci.copyWith(color: context.sip.muted),
            ),
          );
        }
        final not = kSurumNotlari[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _NotKarti(
            not: not,
            simdiki: identical(not, simdiki),
            acik: acik == i,
            onTap: () => setState(() {
              _secildi = true;
              _acik = acik == i ? null : i;
            }),
          ),
        );
      },
    );
  }
}

class _NotKarti extends StatelessWidget {
  const _NotKarti({
    required this.not,
    required this.simdiki,
    required this.acik,
    required this.onTap,
  });

  final SurumNotu not;

  /// Cihazda KOŞAN sürüm bu mu? Rozet yalnız burada çizilir.
  final bool simdiki;
  final bool acik;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: SipRadius.br26,
        boxShadow: SipGolge.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            expanded: acik,
            child: SipDokun(
              onTap: onTap,
              zemin: Colors.transparent,
              basiliZemin: t.surface2,
              radius: SipRadius.br26,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            // "Sürüm" sözcüğü BİLEREK yazılıyor: çıplak bir "0.14.0" bayiye
                            // bir numara olduğunu söyler ama neyin numarası olduğunu söylemez.
                            Text(
                              'Sürüm ${not.surum}',
                              style: SipText.tutar(17, w: 800).copyWith(color: t.ink),
                            ),
                            // METİN "kullandığınız", "güncel" DEĞİL: ekran daha yeni bir sürümün
                            // yayınlanıp yayınlanmadığını bilmez (bunu güncelleme kapsülü
                            // bilir). Söylediği tek şey: bu telefonda şu an bu sürüm koşuyor.
                            if (simdiki)
                              SipPil(etiket: 'Kullandığınız sürüm', renk: t.ok, zemin: t.okSoft),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${not.tarih} · ${not.maddeler.length} değişiklik',
                          style: SipText.metin(12.5).copyWith(color: t.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: acik ? .5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: SipIcon('ChevronDown', boyut: 18, renk: t.faint),
                  ),
                ],
              ),
            ),
          ),
          if (acik)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SurumMaddeleri(maddeler: not.maddeler),
            ),
        ],
      ),
    );
  }
}

/// Bir sürümün maddeleri — bu sayfa ve güncelleme sonrası pencere aynı parçayı çizer.
class SurumMaddeleri extends StatelessWidget {
  const SurumMaddeleri({super.key, required this.maddeler});

  final List<String> maddeler;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final madde in maddeler)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: _Madde(madde)),
        ],
      );
}

/// Tek bir yenilik satırı — noktalı madde.
class _Madde extends StatelessWidget {
  const _Madde(this.metin);

  final String metin;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nokta metnin İLK SATIRIYLA hizalanır (üstle değil): madde sarmalandığında
        // ortalanmış bir nokta listeyi eğri gösterir.
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: t.muted, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            metin,
            style: SipText.metin(14, h: 1.5).copyWith(color: t.ink),
          ),
        ),
      ],
    );
  }
}
