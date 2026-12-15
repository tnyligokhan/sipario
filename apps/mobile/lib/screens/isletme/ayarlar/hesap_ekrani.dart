// HESAP — prototip `AccountPage` (dilim 8), mağaza kuralına ve E.8 kararına göre daraltılmış.
//
// ÜSTTE KİMLİK KARTI: ad, işletme, rol, kullanıcı adı ve firma kodu. Firma kodu kopyalanır:
// yeni kuryeye "firma kodu ne" sorusunun cevabı buradan verilir.
//
// MAĞAZA KURALI (pazarlıksız, `ayarlar_ekrani.dart` ile aynı): burada abonelik · ödeme · satın
// alma · fiyat · üyelik bağlantısı OLAMAZ. Prototipteki "Abonelik" bölümü TAŞINMADI. "Kullanım
// hakları" kalır: bir satın alma çağrısı değil, oto sıralamanın bu ay kaç kez kullanıldığıdır
// (çekmece rozetiyle aynı sunucu alanı).
//
// CİHAZLAR (E.8, kullanıcı 2026-12-03): ekip cihaz listesi ve uzaktan oturum kapatma YOK. Yalnız
// "Bu cihaz" satırı kalır ve hesabın açık olduğu telefonlar listesine götürür (güvenlik
// bildiriminin hedefi de o liste).
//
// PAROLA: mobilde parola değiştirme ucu yok. Patron web panelinden değiştirir; kurye ve tezgâh
// için parolayı işletme sahibi belirler. Çalışmayan bir form yerine yolu söyleriz.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../auth/session.dart';
import '../../../data/app_database.dart';
import '../../../guncelleme/surum_notlari.dart' show kSurumNotlari;
import '../../../theme/components/atoms.dart';
import '../../../theme/components/overlays.dart';
import '../../../theme/components/states.dart';
import '../../../theme/icons.dart';
import '../../../theme/tokens.dart';
import '../../../theme/typography.dart';
import '../../orders/musteri_eylemleri.dart' show uriAc;
import '../isletme_atomlari.dart';
import 'cihazlar_ekrani.dart';

/// Rolün ekranda okunan adı. Çekmecedeki `SipCekmece.rolAdi` ile AYNI sözcükleri kullanır.
String hesapRolAdi(String? rol) => switch (rol) {
      'patron' => 'Patron',
      'operator' => 'Tezgâh',
      'kurye' => 'Kurye',
      _ => 'Bilinmiyor',
    };

/// Rolün ne yapabildiğini bir cümlede anlatan alt satır. Cümle YETKİ İDDİA ETMEZ: matris
/// bayi ayarlarına göre değişir, tek tek saysaydı izinler değiştiği gün yalan söylerdi.
String hesapRolAciklamasi(String? rol) => switch (rol) {
      'patron' => 'Her şeye erişebilirsiniz',
      'operator' => 'Sipariş ve tahsilat yaparsınız, gün kapatma ve ayarlar patronda',
      'kurye' => 'Yetkilerinizi işletme sahibi belirler',
      _ => 'Oturum bilgisi okunamadı',
    };

class HesapEkrani extends StatelessWidget {
  const HesapEkrani({
    super.key,
    required this.db,
    required this.session,
    required this.onCikis,
    this.onEsitleme,
  });

  final AppDatabase db;
  final Session session;

  /// Çıkış akışı KABUĞUNDUR (onay + `session.logout()` + giriş ekranı). Burada tekrarlanmaz.
  final VoidCallback onCikis;

  /// Eşitleme penceresi (kabuğun bulut düğmesiyle aynı). null ise satır çizilmez.
  final VoidCallback? onEsitleme;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SipUst(baslik: 'Hesap ve cihazlar', onGeri: () => Navigator.of(context).maybePop()),
            Expanded(
              // AKIŞTAN okunur: `sync_meta` sunucu sahipli alanlar taşır (rol, firma adı, hak)
              // ve senkron sırasında değişebilir.
              child: StreamBuilder<SyncMetaData>(
                stream: db.watchSyncState(),
                builder: (context, snap) => StreamBuilder<int>(
                  stream: db.watchBekleyenSayisi(),
                  builder: (context, bekleyen) => _Govde(
                    db: db,
                    meta: snap.data,
                    bekleyen: bekleyen.data ?? 0,
                    onCikis: onCikis,
                    onEsitleme: onEsitleme,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Govde extends StatelessWidget {
  const _Govde({
    required this.db,
    required this.meta,
    required this.bekleyen,
    required this.onCikis,
    required this.onEsitleme,
  });

  final AppDatabase db;
  final SyncMetaData? meta;
  final int bekleyen;
  final VoidCallback onCikis;
  final VoidCallback? onEsitleme;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final rol = meta?.userRole;
    final patron = rol == 'patron';
    final aylik = meta?.routeCreditsMonthly ?? 0;

    return SipGovde(
      children: [
        _KimlikKarti(meta: meta),
        if (patron && aylik > 0) ...[
          const SipBolumBaslik('Kullanım hakları', ustBosluk: 22),
          _HakKarti(kalan: meta?.routeCredits ?? 0, aylik: aylik),
        ],
        const SipBolumBaslik('Cihaz', ustBosluk: 22),
        AyarKarti(satirlar: [
          AyarSatiri(
            ikon: 'Smartphone',
            baslik: 'Bu cihaz',
            altBaslik: 'Sürüm ${kSurumNotlari.first.surum}, hesabın açık olduğu telefonlar',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => CihazlarEkrani(db: db)),
            ),
          ),
        ]),
        const SipBolumBaslik('Güvenlik ve veri', ustBosluk: 22),
        AyarKarti(satirlar: [
          AyarSatiri(
            ikon: 'KeyRound',
            baslik: 'Parolayı değiştir',
            // Kurye/tezgâh e-postası SENTETİKTİR, e-postayla sıfırlama onlar için çalışmaz.
            altBaslik: patron
                ? 'sipario.com.tr üzerinden değiştirilir'
                : 'Parolanızı işletme sahibi belirler',
            onTap: () => patron
                ? _parolaPenceresi(context)
                : SipToast.goster(context, 'Parola için işletme sahibine başvurun'),
          ),
          if (onEsitleme != null)
            AyarSatiri(
              ikon: 'RefreshCw',
              baslik: 'Eşitleme',
              altBaslik: bekleyen > 0
                  ? '$bekleyen kayıt gönderilmeyi bekliyor'
                  : 'Bütün kayıtlar gönderildi',
              onTap: onEsitleme,
            ),
        ]),
        const SizedBox(height: 22),
        SipButon(
          etiket: 'Bu cihazdan çıkış yap',
          ikon: 'LogOut',
          tur: SipButonTuru.ikincil,
          yukseklik: SipButonBoy.buyuk,
          onTap: onCikis,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
          child: Text(
            'Kayıtlarınız bu cihazda kalır, tekrar girdiğinizde kaldığı yerden gönderilir',
            textAlign: TextAlign.center,
            style: SipText.metin(12, w: 500, h: 1.45).copyWith(color: t.muted),
          ),
        ),
        const SizedBox(height: SipSpace.x3),
      ],
    );
  }

  Future<void> _parolaPenceresi(BuildContext context) => sipSheet<void>(
        context,
        baslik: 'Parolayı değiştir',
        govde: (ctx) => Text(
          'Parolanızı sipario.com.tr üzerinden değiştirebilirsiniz. Değiştirdiğinizde '
          'bütün cihazlardaki oturumlar kapanır, kuryeler yeniden giriş yapar',
          style: SipText.metin(14.5, w: 500, h: 1.5).copyWith(color: ctx.sip.muted),
        ),
        altBolum: (ctx) => SipButon(
          etiket: 'sipario.com.tr adresini aç',
          ikon: 'ExternalLink',
          yukseklik: SipButonBoy.buyuk,
          onTap: () async {
            Navigator.of(ctx).pop();
            final acildi = await uriAc([Uri.parse('https://sipario.com.tr')]);
            if (!acildi && context.mounted) {
              SipToast.goster(context, 'Tarayıcı açılamadı');
            }
          },
        ),
      );
}

/// Koyu kimlik kartı: ad, işletme, rol rozeti, kullanıcı adı ve firma kodu.
class _KimlikKarti extends StatelessWidget {
  const _KimlikKarti({required this.meta});

  final SyncMetaData? meta;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final ad = (meta?.userName ?? '').trim();
    final firma = (meta?.tenantName ?? '').trim();
    final kullanici = (meta?.savedUsername ?? '').trim();
    final kod = (meta?.tenantCode ?? meta?.savedTenantCode ?? '').trim();
    final rol = meta?.userRole;

    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: t.hero, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ad boşsa KİMLİK UYDURULMAZ: yer tutucu, yanlış hesapla girmiş bayiye
                    // doğru hesapta olduğunu düşündürürdü.
                    Text(ad.isEmpty ? 'Kullanıcı adı okunamadı' : ad,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(20, w: 800).copyWith(color: SipTokens.onHero)),
                    Text(firma.isEmpty ? 'Firma adı okunamadı' : firma,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SipText.metin(13, w: 500).copyWith(color: SipTokens.onHeroMid)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: t.butter, borderRadius: SipRadius.brHap),
                child: Text(hesapRolAdi(rol),
                    style: SipText.metin(11.5, w: 800).copyWith(color: t.butterInk)),
              ),
            ],
          ),
          if (kullanici.isNotEmpty || kod.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                if (kullanici.isNotEmpty)
                  Expanded(child: _KimlikKutusu(etiket: 'Kullanıcı adı', deger: '@$kullanici')),
                if (kullanici.isNotEmpty && kod.isNotEmpty) const SizedBox(width: 8),
                if (kod.isNotEmpty)
                  Expanded(
                    child: _KimlikKutusu(
                      etiket: 'Firma kodu',
                      deger: kod,
                      ikon: 'Copy',
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: kod));
                        if (context.mounted) SipToast.goster(context, 'Firma kodu kopyalandı');
                      },
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Text(hesapRolAciklamasi(rol),
              style: SipText.metin(12.5, w: 500, h: 1.45).copyWith(color: SipTokens.onHeroMid)),
        ],
      ),
    );
  }
}

class _KimlikKutusu extends StatelessWidget {
  const _KimlikKutusu({required this.etiket, required this.deger, this.ikon, this.onTap});

  final String etiket;
  final String deger;
  final String? ikon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SipDokun(
      onTap: onTap,
      zemin: const Color(0x14FFFFFF),
      basiliZemin: const Color(0x24FFFFFF),
      radius: BorderRadius.circular(18),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(etiket,
                  style: SipText.metin(11, w: 600).copyWith(color: SipTokens.onHeroMid)),
              if (ikon != null) ...[
                const SizedBox(width: 4),
                SipIcon(ikon!, boyut: 11, renk: SipTokens.onHeroMid),
              ],
            ],
          ),
          Text(deger,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.metin(14.5, w: 700).copyWith(color: SipTokens.onHero)),
        ],
      ),
    );
  }
}

/// Oto sıralama hakkı: kalan / aylık, çubuk ve azaldığında uyarı.
class _HakKarti extends StatelessWidget {
  const _HakKarti({required this.kalan, required this.aylik});

  final int kalan;
  final int aylik;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final az = kalan <= 3;
    final oran = (kalan / aylik).clamp(0.0, 1.0);
    return SipKart(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SipIkonKutu(ikon: 'Route', cap: 40, ikonBoyut: 18, zemin: t.surface2, renk: t.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Oto sıralama',
                        style: SipText.metin(15, w: 700).copyWith(color: t.ink)),
                    Text('Haritada teslim sırasını en kısa yola dizer',
                        style: SipText.metin(12.5, w: 500).copyWith(color: t.muted)),
                  ],
                ),
              ),
              Text.rich(TextSpan(children: [
                TextSpan(
                    text: '$kalan',
                    style: SipText.tutar(20, w: 800).copyWith(color: az ? t.danger : t.ink)),
                TextSpan(
                    text: '/$aylik',
                    style: SipText.tutar(13, w: 700).copyWith(color: t.muted)),
              ])),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: SipRadius.brHap,
            child: LinearProgressIndicator(
              value: oran,
              minHeight: 10,
              backgroundColor: t.line,
              color: az ? t.danger : t.hero,
            ),
          ),
          const SizedBox(height: 8),
          Text('Bu ay ${(aylik - kalan).clamp(0, aylik)} kez kullanıldı, ay başında yenilenir',
              style: SipText.metin(12, w: 500).copyWith(color: t.muted)),
          if (az) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration:
                  BoxDecoration(color: t.dangerSoft, borderRadius: BorderRadius.circular(14)),
              child: Text(
                '${kalan > 0 ? 'Hakkınız azaldı' : 'Hakkınız bitti'}. Siparişleri elle '
                'sıralayabilirsiniz, hak ay başında yenilenir',
                style: SipText.metin(12.5, w: 600).copyWith(color: t.danger),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
