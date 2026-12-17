// MÜŞTERİ FORMUNUN DURUMU — prototip `CustomerFormSheet` + `CustomerEditSheet` (dilim 5).
//
// Gövde ile alt bölüm (kaydet düğmesi) AYNI nesneyi dinler: düğmenin metni formun durumunu
// söyler ("Ad girin", "Telefonu tamamlayın", "Bu numara kayıtlı", "Değişiklik yok"), bu yüzden
// doğrulama ekranda değil burada yaşar.
//
// KONUM FORMDA YOK (dilim 5, prototip): konum müşteri kartındaki "Konum ekle" / menüdeki
// "Konumu güncelle" penceresinden alınır; yeni müşteri kaydedilince kart açılır ve düğme
// orada durur. Düzenlemede adres metni değişirse eski koordinat DÜŞER (başka adrese aittir),
// değişmezse korunur.
//
// TELEFON: en çok 3 numara (arayan tanıma ikinci numarayı da tanır); telefon alanında mikrofon
// yok (ENVANTER karar 52). Aynı numara başka müşterideyse kayıt DURUR.

import 'package:flutter/widgets.dart';

import '../../data/app_database.dart';
import '../../data/telefon_numarasi.dart';
import '../orders/yeni_musteri_formu.dart' show numaraSahibi;
import 'customer_form_ops.dart';
import 'customer_location_picker.dart' show AdresAdayi, adresAdaylariGetir, konumBulunamadiMesaji;
import '../../sync/geocode_api.dart' show GeocodeException;
import '../../theme/components/bicim.dart' show sipTelefon;

/// Yeni müşteri formunun sonucu: açılacak kartın kimliği; [yeni] false ise kayıt yapılmadı,
/// numara zaten kayıtlı olan müşterinin kartı istendi ("Kartı aç").
typedef MusteriFormSonucu = ({String id, bool yeni});

class MusteriFormTaslagi extends ChangeNotifier {
  MusteriFormTaslagi({
    required this.db,
    this.musteri,
    this.telefonlar = const [],
    this.adres,
    String? onTel,
    String? onAd,
  }) {
    ad.text = musteri?.name ?? onAd ?? '';
    teller.addAll([
      if (telefonlar.isEmpty)
        TextEditingController(text: onTel == null ? '' : sipTelefon(onTel))
      else
        for (final p in telefonlar.take(enFazlaTelefon))
          TextEditingController(text: sipTelefon(p.phoneE164)),
    ]);
    adresMetni.text = adres?.addressText ?? '';
    ilce.text = adres?.region ?? '';
    not.text = musteri?.note ?? '';
    _ilk = _ozet;
  }

  static const int enFazlaTelefon = 3;

  final AppDatabase db;
  final Customer? musteri;
  final List<CustomerPhone> telefonlar;
  final CustomerAddressesData? adres;

  final TextEditingController ad = TextEditingController();
  final List<TextEditingController> teller = [];
  final TextEditingController adresMetni = TextEditingController();
  final TextEditingController ilce = TextEditingController();
  final TextEditingController not = TextEditingController();

  late final String _ilk;

  /// Kayıtlı ilçeler (prototip `Picks`), en çok kullanılan önce.
  List<String> ilceler = const [];

  /// Girilen numaralardan biri BAŞKA bir müşteride kayıtlıysa o müşteri.
  Customer? mukerrer;

  bool calisiyor = false;
  bool _kapandi = false;

  /// Mükerrer sorgusunun sırası — eski sorgunun geç gelen cevabı yenisini ezmesin.
  int _sorgu = 0;

  bool get duzenleme => musteri != null;

  String get _ozet => [ad.text, for (final t in teller) t.text, adresMetni.text, ilce.text, not.text]
      .join('\u0000');

  /// Formun açılışından beri bir şey değişti mi (düzenleme "Değişiklik yok" için).
  bool get degisti => _ozet != _ilk;

  bool get adVar => ad.text.trim().isNotEmpty;

  /// Dolu satırların E.164 karşılıkları; çözülemeyen satır null.
  List<String?> get _cozulmus => [
        for (var i = 0; i < teller.length; i++)
          if (i == 0 || teller[i].text.trim().isNotEmpty) TelefonNumarasi.coz(teller[i].text)?.e164,
      ];

  /// İlk numara geçerli ve dolu ek numaraların hepsi çözülüyor.
  bool get telefonTamam => _cozulmus.every((e) => e != null);

  /// Satırın altına yazılacak hata; ilk satır mükerrer uyarısını taşır.
  String? telefonHatasi(int i) {
    if (i == 0 && mukerrer != null) {
      return duzenleme ? '${mukerrer!.name} bu numarayla kayıtlı' : 'Bu numara kayıtlı';
    }
    final ham = teller[i].text.trim();
    if (i > 0 && ham.isNotEmpty && TelefonNumarasi.coz(ham) == null) {
      return 'Geçerli telefon girin ya da boş bırakın';
    }
    return null;
  }

  bool get kaydedilebilir =>
      adVar && telefonTamam && mukerrer == null && (!duzenleme || degisti) && !calisiyor;

  /// Kaydet düğmesinin metni — prototipteki sırayla.
  String get dugmeMetni {
    if (duzenleme) {
      if (mukerrer != null) return 'Bu numara başka müşteride';
      if (!degisti) return 'Değişiklik yok';
      if (!adVar || !telefonTamam) return 'Ad ve telefonu tamamlayın';
      return 'Değişiklikleri kaydet';
    }
    if (mukerrer != null) return 'Bu numara kayıtlı';
    if (!adVar && _telefonBos) return 'Ad ve telefon girin';
    if (!adVar) return 'Ad girin';
    if (!telefonTamam) return 'Telefonu tamamlayın';
    return 'Müşteriyi kaydet';
  }

  bool get _telefonBos => teller.first.text.trim().isEmpty;

  /// Açılışta kayıtlı ilçeleri okur ve (gelen çağrıdan açıldıysa) numarayı denetler.
  Future<void> yukle() async {
    ilceler = await kayitliIlceler(db);
    await telefonDegisti();
  }

  void degisiklik() => _bildir();

  void ilceSec(String deger) {
    ilce.text = deger;
    _bildir();
  }

  void telefonEkle() {
    if (teller.length >= enFazlaTelefon) return;
    teller.add(TextEditingController());
    _bildir();
  }

  void telefonCikar(int i) {
    if (i == 0 || i >= teller.length) return;
    teller.removeAt(i).dispose();
    telefonDegisti();
  }

  /// Numaralardan biri başka müşteride mi? Son sorgunun cevabı geçerlidir.
  Future<void> telefonDegisti() async {
    final sira = ++_sorgu;
    _bildir();
    Customer? bulunan;
    for (final e in _cozulmus) {
      if (e == null) continue;
      final sahip = await numaraSahibi(db, e);
      if (sahip != null && sahip.id != musteri?.id) {
        bulunan = sahip;
        break;
      }
    }
    if (sira != _sorgu || _kapandi) return;
    mukerrer = bulunan;
    _bildir();
  }

  /// ADRESTEN KONUM (kullanıcı isteği 2026-12-17): formda seçilen aday. Konum OTOMATİK atanmaz,
  /// adayı kullanıcı seçer (konum penceresiyle aynı kural). Seçimden sonra adres metni
  /// değişirse koordinat düşer — başka bir adrese aittir.
  AdresAdayi? secilenKonum;
  String? _konumAdresi;

  /// Seçilen konum hâlâ yazılı adrese mi ait?
  bool get konumSecili =>
      secilenKonum != null && _konumAdresi == adresMetni.text.trim();

  /// Yazılı adresin adayları; bulunamazsa ya da servis yanıt vermezse gerekçe fırlatır.
  Future<List<AdresAdayi>> konumAdaylari() async {
    final metin = adresMetni.text.trim();
    if (metin.length < 3) throw GeocodeException('Önce adresi yazın');
    final liste = await adresAdaylariGetir(db, metin);
    if (liste.isEmpty) throw GeocodeException(konumBulunamadiMesaji);
    return liste;
  }

  /// Formdaki konum satırının metni; kesinlik sokak ya da semtse onu da söyler.
  String get konumNotu {
    final not = secilenKonum?.kesinlikNotu;
    return not == null
        ? 'Konum seçildi, kayıtla birlikte yazılır'
        : 'Konum seçildi, kayıtla birlikte yazılır · $not';
  }

  void konumSec(AdresAdayi aday) {
    secilenKonum = aday;
    _konumAdresi = adresMetni.text.trim();
    _bildir();
  }

  /// Kaydeder; kaydedilen müşterinin kimliğini döner. Geçersizse null.
  Future<String?> kaydet() async {
    if (!kaydedilebilir) return null;
    calisiyor = true;
    _bildir();
    final numaralar = <String>[];
    for (final e in _cozulmus) {
      if (e != null && !numaralar.contains(e)) numaralar.add(e);
    }
    final metin = adresMetni.text.trim();
    final ayniAdres = adres != null && metin == adres!.addressText;
    final veri = MusteriFormVerisi(
      ad: ad.text.trim(),
      telefonlar: numaralar,
      adres: metin.isEmpty ? null : metin,
      ilce: ilce.text.trim().isEmpty ? null : ilce.text.trim(),
      not: not.text.trim().isEmpty ? null : not.text.trim(),
      lat: konumSecili ? secilenKonum!.lat : (ayniAdres ? adres!.lat : null),
      lng: konumSecili ? secilenKonum!.lng : (ayniAdres ? adres!.lng : null),
    );
    try {
      if (duzenleme) {
        await musteriGuncelle(db,
            customerId: musteri!.id, v: veri, eskiTelefonlar: telefonlar, eskiAdres: adres);
        return musteri!.id;
      }
      return await musteriOlustur(db, veri);
    } finally {
      calisiyor = false;
      _bildir();
    }
  }

  void _bildir() {
    if (!_kapandi) notifyListeners();
  }

  @override
  void dispose() {
    _kapandi = true;
    ad.dispose();
    for (final t in teller) {
      t.dispose();
    }
    adresMetni.dispose();
    ilce.dispose();
    not.dispose();
    super.dispose();
  }
}
