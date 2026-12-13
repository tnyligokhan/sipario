// GÜN ÖZETİ KAPSAMI — "kimin işlemleri" sorusunun seçenekleri + seçici kontrol.
//
// ══ NEDEN SEGMENT DEĞİL DROPDOWN (kullanıcı isteği 2026-08-20) ═══════════════════════════
// Kapsam eskiden yatay bir segment şeridiydi ve içinde yalnız KURYELER vardı: "Tümü · Emre ·
// Hakan". İki sorunu birden taşıyordu:
//
//  1. Patronun kendi yaptığı işleri ayrı görebileceği bir kapsam YOKTU. Malı çoğu zaman patron
//     götürüyor, parayı patron alıyor ve o rakamlar yalnız "Tümü"nün içinde eriyordu.
//  2. Şerit ekip büyüdükçe taşıyor: dört kişilik bir bayide segment ya sıkışıyor ya kaydırma
//     istiyordu. Seçenek sayısı belirsizse doğru kontrol açılır listedir.
//
// Yeni liste ÜÇ KATMANDIR ve sırası bilinçli — genelden özele:
//     Tümü · Kendi işlemlerim · Elemanlar · [kişi kişi herkes]
//
// "ELEMANLAR" = BEN HARİÇ HERKES. `Tümü − Kendi işlemlerim` demek değildir; bu bir çıkarma
// işlemi değil, ayrı bir süzgeçtir (bkz. `repo/islem_sahibi.dart`). Aradaki farkı yaratan şey
// SAHİBİ BİLİNMEYEN kayıtlardır: onlar "Tümü"ye girer ama ne bana ne elemanlarıma yazılır.
// İki rakamın toplamı "Tümü"yü tutmayabilir ve bu bir hata değil, dürüstlüktür.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/tokens.dart';
import '../../repo/team.dart' show rolEtiketi;

/// Kasa'nın kapsam türü (prototip `kasaScopes` kimlikleri). "Kişi" prototipte yoktur: tezgâh
/// elemanı ya da patronun kendisi dışındaki kurye olmayan biri — dükkân kapsamı gibi okunur.
enum KasaKapsamTuru { tumu, ben, elemanlar, kurye, kisi }

/// Gün özetinde seçilebilen TEK bir kapsam.
///
/// [userId] ve [haric] AYNI ANDA DOLU OLAMAZ — ikisi de aynı sorunun (kimin işlemleri) iki ayrı
/// cevabıdır. Okuma katmanı da bunu böyle bekler.
class GunKapsamSecenegi {
  const GunKapsamSecenegi({
    required this.etiket,
    this.userId,
    this.haric,
    this.rol,
    this.ad,
    this.kendi = false,
  });

  /// Açılır listede ve başlıkta görünen ad.
  final String etiket;

  /// Tek kişi kapsamı — o kişinin işlemleri. Gün hesabında ve "Elemanlar"da null.
  final String? userId;

  /// "Elemanlar" kapsamı: BU kişi hariç herkes. Diğer kapsamlarda null.
  final String? haric;

  /// Seçili kişinin rolü (`patron|operator|kurye`). Kapatma/ara tahsilat kapıları buna bakar:
  /// kasa devri yalnız KURYE kapsamında anlamlıdır.
  final String? rol;

  /// Dükkânın tamamı mı?
  bool get gunHesabi => userId == null && haric == null;

  /// Kasa devrinin (kapatma · ara tahsilat) anlamlı olduğu tek kapsam: bir KURYE'nin kendisi.
  ///
  /// Patronun ya da tezgâhın "kendi işlemlerim" kapsamı buna GİRMEZ: kasa devri, nakdi taşıyan
  /// kişiden patrona geçişin kaydıdır; patronun kendi kendine devir yapması diye bir olay yoktur.
  bool get devirKapsami => userId != null && rol == 'kurye';

  /// Kişinin yalın adı (rol eki olmadan); kişi kapsamı dışında null.
  final String? ad;

  /// "Kendi işlemlerim" kapsamı mı?
  final bool kendi;

  /// Seçili kişi kurye mi (kurye kartı ve ara tahsilat bu kapsamda anlamlıdır)?
  bool get kuryeMi => userId != null && rol == 'kurye';

  /// Kasa'nın kapsam türü. Kuryenin kendi kapsamı KURYE'dir (kendi nakdini taşır).
  KasaKapsamTuru get tur => gunHesabi
      ? KasaKapsamTuru.tumu
      : haric != null
          ? KasaKapsamTuru.elemanlar
          : kuryeMi
              ? KasaKapsamTuru.kurye
              : kendi
                  ? KasaKapsamTuru.ben
                  : KasaKapsamTuru.kisi;

  /// Çipte yazan kısa ad (prototip `short`): Tümü · Ben · Elemanlar · kişinin ilk adı.
  String get kisaEtiket {
    if (kendi) return 'Ben';
    final a = ad;
    if (a == null || a.trim().isEmpty) return etiket;
    return a.trim().split(RegExp(r'\s+')).first;
  }

  /// Çipin ikonu (prototip `kasaScopes`).
  String get ikon => gunHesabi
      ? 'Store'
      : haric != null
          ? 'Users'
          : kuryeMi && !kendi
              ? 'Moped'
              : 'UserRound';

  bool ayniMi(GunKapsamSecenegi o) => userId == o.userId && haric == o.haric;
}

/// Seçilebilecek kapsamlar — TEK yerde üretilir ki gün özeti ile geçmiş gün ekranı aynı listeyi
/// göstersin.
///
/// KURYE YALNIZ KENDİNİ GÖRÜR (K2, kullanıcı kararı 2026-08-11): "Tümü" bile yok. Kapı burada
/// durur — ekran, kuryeye gün hesabını verebilecek bir seçenek ÜRETEMEZ.
///
/// [benimId] null ise (oturum çözülemedi) "Kendi işlemlerim" ve "Elemanlar" listelenmez: kime
/// ait olduğu bilinmeyen bir "kendi" kapsamı, rastgele bir kişinin rakamlarını gösterirdi.
List<GunKapsamSecenegi> gunKapsamlari({
  required String? rol,
  required String? benimId,
  required List<User> ekip,
}) {
  if (rol == 'kurye') {
    final ben = ekip.where((u) => u.id == benimId).toList();
    return [
      for (final u in ben)
        GunKapsamSecenegi(etiket: u.name, userId: u.id, rol: u.role, ad: u.name, kendi: true),
    ];
  }

  final baskalari = ekip.where((u) => u.id != benimId).toList();
  final benimSatir = ekip.where((u) => u.id == benimId).toList();

  return [
    const GunKapsamSecenegi(etiket: 'Tümü'),
    if (benimId != null && benimSatir.isNotEmpty)
      GunKapsamSecenegi(
        etiket: 'Kendi işlemlerim',
        userId: benimId,
        rol: benimSatir.first.role,
        ad: benimSatir.first.name,
        kendi: true,
      ),
    if (benimId != null && baskalari.isNotEmpty)
      GunKapsamSecenegi(etiket: 'Elemanlar', haric: benimId),
    for (final u in baskalari)
      GunKapsamSecenegi(
        etiket: '${u.name} (${rolEtiketi(u.role)})',
        userId: u.id,
        rol: u.role,
        ad: u.name,
      ),
  ];
}

/// Kasa kapsamı çip şeridi (prototip "Kimin kasası" grubu). Görünürlük kapısı ekrandadır.
class KasaKapsamCipleri extends StatelessWidget {
  const KasaKapsamCipleri({
    super.key,
    required this.secenekler,
    required this.secili,
    required this.onSec,
  });

  final List<GunKapsamSecenegi> secenekler;
  final GunKapsamSecenegi secili;
  final ValueChanged<GunKapsamSecenegi> onSec;

  @override
  Widget build(BuildContext context) {
    if (secenekler.isEmpty) return const SizedBox.shrink();
    return Semantics(
      container: true,
      label: 'Kimin kasası',
      child: SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(horizontal: SipSpace.govde),
          children: [
            for (final (i, s) in secenekler.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Center(
                child: SipCip(
                  etiket: s.kisaEtiket,
                  ikon: s.ikon,
                  secili: s.ayniMi(secili),
                  onTap: () => onSec(s),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
