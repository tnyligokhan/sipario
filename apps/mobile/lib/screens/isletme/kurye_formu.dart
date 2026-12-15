// KURYE DÜZENLEME PENCERESİ — prototip `CourierFormSheet` (dilim 8, 2026-12-15).
//
// İki gruplu form: Kurye (ad, telefon, sipariş alabilir) ve Giriş bilgileri (kullanıcı adı,
// yeni parola). Alan doğrulaması [kuryeFormHatalari]nda yaşar ve saf test edilir.
//
// KURYE EKLEME YOK (ENVANTER E.1): sunucuda ekleme ucu yok, hesap web panelinde açılır. Pencere
// yalnız düzenler.
//
// KAYDETME AKIŞI DA BURADADIR ([kuryeyiDuzenle]): Kuryeler listesi ve kurye sayfası aynı yolu
// çağırır. Sıra önemli: önce profil (çevrimdışı çalışır, outbox'a düşer), sonra kimlik (ONLINE).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth/session.dart';
import '../../data/app_database.dart';
import '../../repo/courier_repository.dart';
import '../../sync/team_api.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/tokens.dart';
import 'isletme_atomlari.dart';

/// Salt-okunur kip uyarısı — ürün/muaf ekranlarındaki eşdeğerleriyle aynı dil.
const String kuryeSaltOkunurUyarisi = 'Aboneliğiniz sona erdiği için kayıt değiştirilemiyor';

/// `users` aynasından yalnız kuryeler.
List<User> kuryeleriAyikla(List<User> ekip) => ekip.where((u) => u.role == 'kurye').toList();

bool kuryeAktifMi(User u) => u.status == 'active';

/// Kimlik güncelleme dikişi — testler bunu sahteler.
Future<bool> Function({
  required AppDatabase db,
  required String userId,
  String? username,
  String? password,
}) kuryeKimligiGuncelle = _sunucudaKimlikGuncelle;

Future<bool> _sunucudaKimlikGuncelle({
  required AppDatabase db,
  required String userId,
  String? username,
  String? password,
}) async {
  final meta = await db.syncState();
  final token = meta.authToken;
  if (token == null) {
    throw TeamApiException('Oturumunuz bulunamadı. Çıkış yapıp yeniden girin.');
  }

  return TeamApi(baseUrl: Session.baseUrlOf(meta), token: token)
      .kimlikGuncelle(userId, username: username, password: password);
}

@immutable
class KuryeGirdisi {
  const KuryeGirdisi({
    required this.ad,
    required this.telefon,
    required this.aktif,
    required this.kullaniciAdi,
    this.parola,
  });

  final String ad;
  final String? telefon;
  final bool aktif;
  final String kullaniciAdi;
  final String? parola;
}

Future<KuryeGirdisi?> kuryeFormuAc(
  BuildContext context, {
  required User kurye,
  required List<User> tumKuryeler,
}) {
  return sipSheet<KuryeGirdisi>(
    context,
    baslik: 'Kuryeyi düzenle',
    alt: kurye.name,
    govde: (ctx) => _KuryeFormu(kurye: kurye, tumKuryeler: tumKuryeler),
  );
}

/// Kuryeyi düzenler: pencereyi açar, sonucu yerelde ve gerekirse sunucuda kaydeder.
Future<void> kuryeyiDuzenle(
  BuildContext context, {
  required AppDatabase db,
  required User kurye,
  required bool writable,
}) async {
  if (!writable) {
    SipToast.goster(context, kuryeSaltOkunurUyarisi);
    return;
  }
  final repo = CourierRepository(db);
  final tumKuryeler = kuryeleriAyikla(await repo.watchAll().first);
  if (!context.mounted) return;
  final sonuc = await kuryeFormuAc(context, kurye: kurye, tumKuryeler: tumKuryeler);
  if (sonuc == null || !context.mounted) return;

  await repo.updateProfile(
    kurye.id,
    name: sonuc.ad,
    phone: sonuc.telefon,
    isActive: sonuc.aktif,
  );
  if (!context.mounted) return;

  final yeniAd = (sonuc.kullaniciAdi.isEmpty || sonuc.kullaniciAdi == kurye.username)
      ? null
      : sonuc.kullaniciAdi;
  if (yeniAd == null && sonuc.parola == null) {
    SipToast.goster(context, 'Kurye kaydedildi');
    return;
  }

  try {
    final oturumDustu = await kuryeKimligiGuncelle(
      db: db,
      userId: kurye.id,
      username: yeniAd,
      password: sonuc.parola,
    );
    if (!context.mounted) return;
    SipToast.goster(
      context,
      oturumDustu
          ? 'Giriş bilgileri güncellendi. Kurye yeni parolayla tekrar girmeli'
          : 'Kurye kaydedildi',
    );
  } on TeamApiException catch (e) {
    if (context.mounted) SipToast.goster(context, e.mesaj);
  }
}

class _KuryeFormu extends StatefulWidget {
  const _KuryeFormu({required this.kurye, required this.tumKuryeler});

  final User kurye;
  final List<User> tumKuryeler;

  @override
  State<_KuryeFormu> createState() => _KuryeFormuState();
}

class _KuryeFormuState extends State<_KuryeFormu> {
  late final TextEditingController _ad = TextEditingController(text: widget.kurye.name);
  late final TextEditingController _telefon =
      TextEditingController(text: widget.kurye.phone ?? '');

  late final TextEditingController _kullaniciAdi =
      TextEditingController(text: widget.kurye.username);

  final TextEditingController _parola = TextEditingController();

  late bool _aktif = kuryeAktifMi(widget.kurye);

  Map<String, String> _hata = const {};

  @override
  void dispose() {
    _ad.dispose();
    _telefon.dispose();
    _kullaniciAdi.dispose();
    _parola.dispose();
    super.dispose();
  }

  void _temizle() {
    if (_hata.isNotEmpty) setState(() => _hata = const {});
  }

  void _kaydet() {
    final hatalar = kuryeFormHatalari(
      ad: _ad.text,
      telefon: _telefon.text,
      aktif: _aktif,
      duzenlenenId: widget.kurye.id,
      tumKuryeler: widget.tumKuryeler,
      kullaniciAdi: _kullaniciAdi.text,
      parola: _parola.text,
    );
    if (hatalar.isNotEmpty) {
      setState(() => _hata = hatalar);
      return;
    }
    final tel = _telefon.text.trim();
    final parola = _parola.text;
    Navigator.of(context).pop(KuryeGirdisi(
      ad: _ad.text.trim(),
      telefon: tel.isEmpty ? null : tel,
      aktif: _aktif,
      kullaniciAdi: _kullaniciAdi.text.trim().toLowerCase(),
      parola: parola.isEmpty ? null : parola,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SipFormGrubu(
          baslik: 'Kurye',
          children: [
            SipFormSatiri(
              etiket: 'Ad soyad',
              ikon: 'UserRound',
              controller: _ad,
              ipucu: 'Örn. Emre',
              hata: _hata['ad'],
              buyukHarfKipi: TextCapitalization.words,
              onChanged: (_) => _temizle(),
            ),
            SipFormSatiri(
              etiket: 'Telefon',
              ikon: 'Phone',
              controller: _telefon,
              ipucu: '05xx xxx xx xx',
              klavye: TextInputType.phone,
              girdiFiltreleri: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 +()-]'))],
              hata: _hata['telefon'],
              onChanged: (_) => _temizle(),
            ),
            SipToggle(
              etiket: 'Sipariş alabilir',
              altEtiket: 'Kapalıyken sipariş atanamaz',
              ikon: 'Power',
              acik: _aktif,
              grupta: true,
              onDegis: (v) => setState(() {
                _aktif = v;
                _hata = const {};
              }),
            ),
          ],
        ),
        if (_hata['aktif'] != null) AlanNotu(_hata['aktif']!),
        const SizedBox(height: SipSpace.lg),
        SipFormGrubu(
          baslik: 'Giriş bilgileri',
          not: 'Parolayı değiştirirseniz kuryenin açık oturumu kapanır. Bu işlem internet ister',
          children: [
            SipFormSatiri(
              etiket: 'Kullanıcı adı',
              ikon: 'AtSign',
              controller: _kullaniciAdi,
              ipucu: 'Örn. emre',
              hata: _hata['kullaniciAdi'],
              girdiFiltreleri: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._-]'))],
              buyukHarfKipi: TextCapitalization.none,
              klavye: TextInputType.visiblePassword,
              klavyeOnerisi: false,
              sesli: false,
              onChanged: (_) => _temizle(),
            ),
            SipFormSatiri(
              etiket: 'Yeni parola',
              ikon: 'Lock',
              controller: _parola,
              ipucu: 'Değiştirmeyecekseniz boş bırakın',
              hata: _hata['parola'],
              buyukHarfKipi: TextCapitalization.none,
              klavye: TextInputType.visiblePassword,
              klavyeOnerisi: false,
              sesli: false,
              onChanged: (_) => _temizle(),
            ),
          ],
        ),
        const SizedBox(height: SipSpace.x3),
        SipButon(etiket: 'Kaydet', onTap: _kaydet, yukseklik: SipButonBoy.buyuk),
      ],
    );
  }
}

/// Kurye formu doğrulaması — saf test edilebilir.
Map<String, String> kuryeFormHatalari({
  required String ad,
  required String telefon,
  required bool aktif,
  required String duzenlenenId,
  required List<User> tumKuryeler,
  String? kullaniciAdi,
  String? parola,
}) {
  final hatalar = <String, String>{};
  final temizAd = ad.trim();
  final digerleri = tumKuryeler.where((k) => k.id != duzenlenenId);

  if (temizAd.length < 2) {
    hatalar['ad'] = 'Kurye adı girin (en az 2 karakter)';
  } else if (digerleri.any((k) => trKucuk(k.name) == trKucuk(temizAd))) {
    hatalar['ad'] = 'Bu adla kayıtlı kurye zaten var';
  }

  final haneler = telefon.replaceAll(RegExp(r'\D'), '');
  if (telefon.trim().isNotEmpty && (haneler.length < 10 || haneler.length > 11)) {
    hatalar['telefon'] = 'Geçerli telefon girin (10-11 hane) ya da boş bırakın';
  }

  if (!aktif && !digerleri.any(kuryeAktifMi)) {
    hatalar['aktif'] = 'Son aktif kurye pasif yapılamaz, sipariş atanacak kimse kalmaz';
  }

  if (kullaniciAdi != null && kullaniciAdi.trim().isNotEmpty) {
    final k = kullaniciAdi.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9._-]{3,60}$').hasMatch(k)) {
      hatalar['kullaniciAdi'] =
          'Kullanıcı adı en az 3 karakter; harf, rakam, nokta, tire ve alt çizgi kullanılabilir';
    }
  }

  if (parola != null && parola.isNotEmpty && parola.length < 4) {
    hatalar['parola'] = 'Parola en az 4 karakter olmalı';
  }

  return hatalar;
}
