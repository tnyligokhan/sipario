// PAROLA KURTARMA — giriş ekranından açılan sheet (kullanıcı isteği 2026-08-13).
//
// ══ NEDEN VAR ═══════════════════════════════════════════════════════════════════════════════
// Mobilde parola kurtarma yolu HİÇ YOKTU: uygulamada "şifremi unuttum" geçen tek bir satır bile
// yoktu ve kullanıcı parolasını unuttuğunda yapabildiği tek şey birini aramaktı. Pilot bayilerde
// bu, birinci sıradaki destek çağrısıdır.
//
// ══ GÖRÜNÜM (prototip `ForgotSheet`, ENVANTER D.47) ═══════════════════════════════════════
// Önce iki alan; düğme ikisi de en az 3 karakter olana kadar pasif. İstekten sonra "İsteğiniz
// alındı" ve İKİ YOL KARTI gösterilir, düğme "Girişe dön" olur. Kartlar herkese AYNIDIR: hesabın
// var olup olmadığı ya da rolü cevaptan öğrenilemez.
//
// ══ NEDEN İKİ GERÇEK YAZILIYOR ══════════════════════════════════════════════════════
// Bu üründe her kullanıcının e-postası GERÇEK DEĞİLDİR:
//   • PATRON gerçek bir adresle kayıtlıdır → sıfırlama bağlantısı ona gider.
//   • KURYE/OPERATÖR adresi sentetiktir (`<kullanıcı>@<kod>.sipario.local`) → o adrese giden
//     posta hiçbir yere ulaşmaz; parolalarını bayi yöneticisi belirler.
//
// Sunucu bu ayrımı CEVABINDA SÖYLEYEMEZ: "bu hesap kurye" demek, geçerli firma kodu + kullanıcı
// adı çiftlerinin numaralandırılmasına kapı açardı (giriş ekranının nötr hata kuralının aynısı).
// Yanıt her koşulda aynıdır. Dolayısıyla ayrım EKRANDA, İSTEKTEN ÖNCE anlatılır — cevaptan
// öğrenilemeyecek bir şeyi baştan söylemek hem dürüst hem güvenlidir. Aksi hâlde kurye
// bağlantıyı bekler, hiç gelmez ve "uygulama bozuk" der.

import 'package:flutter/material.dart';

import '../../auth/auth_api.dart';
import '../../auth/session.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'giris_parcalari.dart';

/// Giriş ekranındaki "Parolamı unuttum" akışını açar.
///
/// [firmaKodu] / [kullaniciAdi] giriş formundan ÖN DOLDURULUR: kullanıcı zaten yazmıştır ve
/// aynı iki alanı ikinci kez istemek, kurtarma yolunu gereksiz yere zorlaştırırdı.
Future<void> parolaKurtarmaAc(
  BuildContext context, {
  required Session session,
  String firmaKodu = '',
  String kullaniciAdi = '',
}) {
  return sipSheet<void>(
    context,
    baslik: 'Parolamı unuttum',
    govde: (ctx) => _Govde(
      session: session,
      firmaKodu: firmaKodu,
      kullaniciAdi: kullaniciAdi,
    ),
  );
}

class _Govde extends StatefulWidget {
  const _Govde({
    required this.session,
    required this.firmaKodu,
    required this.kullaniciAdi,
  });

  final Session session;
  final String firmaKodu;
  final String kullaniciAdi;

  @override
  State<_Govde> createState() => _GovdeState();
}

class _GovdeState extends State<_Govde> {
  late final _firma = TextEditingController(text: widget.firmaKodu);
  late final _kullanici = TextEditingController(text: widget.kullaniciAdi);

  bool _busy = false;
  String? _hata;

  /// İstek sunucuya ulaştı mı? Doluysa form yerine iki yol kartı gösterilir. Sunucunun metni
  /// ekrana basılmaz: kartlar aynı şeyi herkese aynı biçimde söyler.
  bool _gonderildi = false;

  @override
  void initState() {
    super.initState();
    _firma.addListener(_tazele);
    _kullanici.addListener(_tazele);
  }

  void _tazele() => setState(() {});

  /// Düğme ancak iki alan da en az 3 karakter olunca açılır (prototip `ok`).
  bool get _hazir => _firma.text.trim().length >= 3 && _kullanici.text.trim().length >= 3;

  @override
  void dispose() {
    _firma.dispose();
    _kullanici.dispose();
    super.dispose();
  }

  Future<void> _gonder() async {
    if (_busy || !_hazir) return;
    setState(() {
      _busy = true;
      _hata = null;
    });
    try {
      await widget.session.parolaSifirlamaIste(
        tenantCode: _firma.text.trim(),
        username: _kullanici.text.trim(),
      );
      if (mounted) setState(() => _gonderildi = true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _hata = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;

    if (_gonderildi) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SipIkonKutu(
                ikon: SipIcons.check,
                cap: 48,
                ikonBoyut: 22,
                kalinlik: 2.6,
                zemin: t.okSoft,
                renk: t.ok,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'İsteğiniz alındı',
                  style: SipText.metin(18, w: 800).copyWith(color: t.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const GirisYolKarti(
            ikon: 'Store',
            baslik: 'İşletme sahibiyseniz',
            metin: 'Kayıtlı e-posta adresinize sıfırlama bağlantısı gönderilir',
          ),
          const SizedBox(height: 16),
          const GirisYolKarti(
            ikon: SipIcons.truck,
            baslik: 'Kurye ya da tezgâhta çalışıyorsanız',
            metin: 'Parolanızı işletme sahibi belirler, sıfırlama için ona başvurun',
          ),
          const SizedBox(height: 24),
          SipButon(
            etiket: 'Girişe dön',
            yukseklik: SipButonBoy.buyuk,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: SipSpace.md),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Firma kodu ve kullanıcı adını girin',
          style: SipText.metin(14).copyWith(color: t.muted),
        ),
        GirisAlani(
          etiket: 'Firma kodu',
          ikon: 'Store',
          controller: _firma,
          ipucu: 'Örn. merkezbayi',
          aktif: !_busy,
          ustBosluk: 10,
        ),
        GirisAlani(
          etiket: 'Kullanıcı adı',
          ikon: 'UserRound',
          controller: _kullanici,
          ipucu: 'Örn. mehmet.usta',
          aktif: !_busy,
          onSubmitted: (_) => _gonder(),
        ),
        if (_hata != null) ...[
          const SizedBox(height: 14),
          GirisHataKutusu(_hata!),
        ],
        const SizedBox(height: 24),
        SipButon(
          etiket: 'Sıfırlama bağlantısı gönder',
          ikon: 'Send',
          yukseklik: SipButonBoy.buyuk,
          yukleniyor: _busy,
          onTap: _hazir ? _gonder : null,
        ),
        // Düğme sheet'in en dibine YAPIŞMASIN: jest çubuğu olan cihazlarda parmağın altında
        // kalırdı.
        const SizedBox(height: SipSpace.md),
      ],
    );
  }
}
