// UYARI KAPSÜLÜ ve UYARI PENCERESİ — prototip `Bands` + `AlertSheet` (docs/tasarim/sipario-v2.html).
//
// Eskiden ekranın tepesinde tam genişlik kırmızı bant vardı ve uzun cümlesi her sekmede yer
// kaplıyordu. Artık tek satırlık bir kapsül durur; ayrıntı ve eylem dokununca alttan açılan
// pencerededir (ENVANTER A.10 / B.10).
//
// METİNLER KODDAN GELİR: pencerenin gövdesi `sipBantMetni` (sözleşmesi ui_temel_test'te), offline
// eşiği `kSenkronUyariGunu`. "Sunucu" sözcüğü geçmez (ENVANTER D.13).
//
// ABONELİK METNİ NÖTRDÜR (mağaza kuralı, ENVANTER E.1): fiyat, "yenile", ödeme bağlantısı YOK.

import 'package:flutter/material.dart';

import '../../bildirim/kurallar/durum_kurallari.dart' show kSenkronUyariGunu;
import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Kapsülün anlattığı durum. İlk yedisi senkron bandının türleridir; `lutuf` abonelik süresinin
/// dolup 7 günlük pencerenin sürdüğünü, `abonelik` salt okunur gezintiyi anlatır.
enum UyariTuru { cevrimdisi, oturum, sunucu, hata, karantina, bekleyen, lutuf, abonelik }

UyariTuru uyariTuruBanttan(SipBantTuru b) => switch (b) {
      SipBantTuru.cevrimdisi => UyariTuru.cevrimdisi,
      SipBantTuru.oturum => UyariTuru.oturum,
      SipBantTuru.sunucu => UyariTuru.sunucu,
      SipBantTuru.hata => UyariTuru.hata,
      SipBantTuru.karantina => UyariTuru.karantina,
      SipBantTuru.bekleyen => UyariTuru.bekleyen,
    };

/// Kapsülün ve pencerenin ihtiyaç duyduğu her şey — tek değer nesnesi.
class Uyari {
  const Uyari(
    this.tur, {
    this.sayi = 0,
    this.sonBasarili,
    this.bitis,
    this.simdi,
  });

  final UyariTuru tur;

  /// Karantinadaki ya da sırada bekleyen kayıt sayısı.
  final int sayi;

  /// Son başarılı eşitlemenin SUNUCU damgası (`sync_meta.last_server_time_iso`).
  final DateTime? sonBasarili;

  /// Abonelik bitişi (lütuf ve abonelik pencereleri için).
  final DateTime? bitis;

  /// Test için sabit "şimdi".
  final DateTime? simdi;

  /// Bağlantı kaç gündür yok — eşiğin ([kSenkronUyariGunu]) altındaysa null.
  int? get kopukGun {
    final son = sonBasarili;
    if (son == null) return null;
    final gun = (simdi ?? DateTime.now()).difference(son).inDays;
    return gun >= kSenkronUyariGunu ? gun : null;
  }

  bool get koyu => tur == UyariTuru.abonelik;

  bool get kirmizi =>
      tur == UyariTuru.karantina || tur == UyariTuru.hata || tur == UyariTuru.oturum;

  String get ikon => switch (tur) {
        UyariTuru.cevrimdisi || UyariTuru.sunucu => 'CloudOff',
        UyariTuru.oturum => 'LogIn',
        UyariTuru.hata || UyariTuru.karantina => 'TriangleAlert',
        UyariTuru.bekleyen => 'CloudUpload',
        UyariTuru.lutuf => 'Clock',
        UyariTuru.abonelik => 'Lock',
      };

  /// Kapsüldeki tek satır.
  String get kapsul => switch (tur) {
        UyariTuru.cevrimdisi => 'Bağlantı yok',
        UyariTuru.oturum => 'Oturumunuz kapandı',
        UyariTuru.sunucu => 'Şu an bağlantı kurulamıyor',
        UyariTuru.hata => 'Kayıtlar gönderilemiyor',
        UyariTuru.karantina => '$sayi kayıt gönderilemedi',
        UyariTuru.bekleyen => sayi > 0 ? '$sayi kayıt sırada bekliyor' : 'Kayıtlar sırada bekliyor',
        UyariTuru.lutuf => 'Abonelik süreniz doldu',
        UyariTuru.abonelik => 'Abonelik sona erdi',
      };

  /// Kapsülün sağındaki kısa bilgi.
  String get meta => switch (tur) {
        UyariTuru.cevrimdisi when kopukGun != null => '$kopukGun gündür',
        UyariTuru.oturum => 'Giriş',
        _ => 'Ayrıntı',
      };

  String get baslik => switch (tur) {
        UyariTuru.cevrimdisi when kopukGun != null => '$kopukGun gündür bilgiler güncellenemedi',
        UyariTuru.cevrimdisi => 'İnternet bağlantısı yok',
        UyariTuru.oturum => 'Oturumunuz kapandı',
        UyariTuru.sunucu => 'Şu an bağlantı kurulamıyor',
        UyariTuru.hata => 'Kayıtlar gönderilemiyor',
        UyariTuru.karantina => 'Bazı kayıtlar gönderilemedi',
        UyariTuru.bekleyen => 'Kayıtlar sırada bekliyor',
        UyariTuru.lutuf => 'Abonelik süreniz doldu görünüyor',
        UyariTuru.abonelik => 'Aboneliğiniz sona erdi',
      };

  /// Pencerenin açıklaması. BAŞLIĞI TEKRAR ETMEZ (telefonda görüldü, 2026-12-16): eskiden bant
  /// metni ([sipBantMetni]) aynen basılıyordu ve o metin başlığın cümlesiyle açıldığı için
  /// pencere "İnternet bağlantısı yok. İnternet bağlantısı yok…" diye okunuyordu. Sözler aynı:
  /// kayıtlar telefonda durur, yalnız çevrimdışıda "bağlantı gelince gönderilecek" denir.
  String get govde => switch (tur) {
        UyariTuru.cevrimdisi when kopukGun != null =>
          'Kayıtlarınız telefonda duruyor, kaybolmaz. İnternet bağlantınızı kontrol edin; '
              'bağlantı gelince kayıtlar kendiliğinden gönderilir.',
        UyariTuru.cevrimdisi => 'Kayıtlarınız telefonda duruyor, bağlantı gelince gönderilecek',
        UyariTuru.oturum => 'Çıkış yapıp yeniden giriş yapın',
        UyariTuru.sunucu => 'Kayıtlarınız telefonda duruyor, birazdan yeniden denenecek',
        UyariTuru.hata => 'Kayıtlarınız telefonda duruyor, kaybolmaz. Destek ekibiyle görüşün.',
        UyariTuru.karantina => 'Kayıtlar telefonda duruyor, kaybolmaz. Diğer telefonlarda ve gün '
            'özetinde görünmezler; düzeltilmesi için destek ekibiyle görüşün.',
        UyariTuru.bekleyen => 'Kayıtlarınız telefonda duruyor. Aboneliğiniz yenilenince ya da '
            'uygulama güncellenince gönderilecek.',
        UyariTuru.lutuf =>
          'Bağlantı kurulunca netleşecek. Bu sürede kayıt yazmaya devam edebilirsiniz.',
        UyariTuru.abonelik => 'Kayıtlarınızı görebilirsiniz ama yeni sipariş, müşteri ve gider '
            'açılamaz. Erişiminizi sürdürmek için işletme yöneticinizle görüşün.',
      };

  /// "Şimdi dene" anlamlı mı? Oturum yeniden girişle, abonelik yöneticiyle çözülür.
  bool get denenir => tur != UyariTuru.oturum && tur != UyariTuru.abonelik;

  /// Pencere "Sonra" yerine "Şimdilik kapat" der: abonelik kapsülü kapatılamaz.
  bool get kalici => tur == UyariTuru.abonelik;
}

const List<String> _uyariAylari = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

String uyariTarihi(DateTime d) => '${d.day} ${_uyariAylari[d.month - 1]} ${d.year}';

String uyariSaati(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Tek satırlık uyarı kapsülü. Dokununca [onTap] (uyarı penceresi).
class UyariKapsulu extends StatelessWidget {
  const UyariKapsulu({super.key, required this.uyari, required this.onTap});

  final Uyari uyari;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final koyu = uyari.koyu;
    final zemin = koyu ? (t.koyu ? t.hero2 : t.ink) : t.surface;
    final yazi = koyu ? SipTokens.onHero : t.ink;
    return Semantics(
      button: true,
      label: uyari.kapsul,
      child: SipDokun(
        onTap: onTap,
        zemin: zemin,
        radius: SipRadius.brHap,
        golge: SipGolge.lift,
        padding: const EdgeInsets.fromLTRB(6, 6, 8, 6),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: uyari.kirmizi ? t.danger : t.butter,
                shape: BoxShape.circle,
              ),
              child: SipIcon(uyari.ikon,
                  boyut: 16, kalinlik: 2.3, renk: uyari.kirmizi ? t.durumInk : t.butterInk),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                uyari.kapsul,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SipText.metin(13.5, w: 700).copyWith(color: yazi),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              uyari.meta,
              style: SipText.metin(12.5, w: 700).copyWith(
                color: koyu ? t.butter : (uyari.kirmizi ? t.danger : t.muted),
              ),
            ),
            const SizedBox(width: 2),
            SipIcon(SipIcons.right,
                boyut: 16, renk: koyu ? SipTokens.onHeroSoft : t.faint),
          ],
        ),
      ),
    );
  }
}

