// BORÇLULAR listesinin tek kartı (prototip DebtorsPage kartı): ad · numara · borç · borcun yaşı,
// altında defter özeti (ödenmemiş siparişler · sipariş dışı borç · son ödeme · hatırlatma izi),
// en altta "Tahsilat al" ve "Hatırlat".
//
// NEDEN AYRI DOSYA: `borclular_ekrani.dart` 500 satır kuralını aşmıştı. Kart kendi veri akışını
// KURMAZ — ihtiyacı olan her şey (telefon, IBAN, şablon, defter özeti) yukarıdaki akışlardan
// hazır iner. Sipariş satırları yeni arayüzde kartta listelenmez (prototip): tek tek siparişler
// müşteri kartının hesap hareketlerindedir, kart yalnız özeti verir.

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../orders/musteri_numara_secici.dart';
import '../../repo/team.dart';
import 'borclular_verisi.dart';
import 'customer_detail_screen.dart';
import 'customer_sheets.dart' show borcTahsilatiAc;
import 'hatirlatma_izi.dart';
import 'musteri_iletisim_sheetleri.dart';

/// Bir borçlunun kartı.
class BorcluKarti extends StatelessWidget {
  const BorcluKarti({
    super.key,
    required this.db,
    required this.veri,
    required this.writable,
    required this.yetki,
    this.telefon,
    this.iz,
  });

  final AppDatabase db;
  final BorcluMusteri veri;
  final bool writable;
  final RolYetkileri yetki;

  /// Müşterinin birincil telefonu (E.164).
  final String? telefon;

  /// Hatırlatma izi; verilmezse uygulamanınki.
  final HatirlatmaIzi? iz;

  HatirlatmaIzi get _iz => iz ?? hatirlatmaIzi;

  Future<void> _musteriAc(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CustomerDetailScreen(
            db: db,
            customerId: veri.musteri.id,
            writable: writable,
            yetki: yetki,
          ),
        ),
      );

  Future<void> _tahsilat(BuildContext context) async {
    if (!writable) {
      SipToast.goster(context, 'Aboneliğiniz sona erdiği için yeni kayıt eklenemiyor');
      return;
    }
    final ok = await borcTahsilatiAc(context, db: db, customerId: veri.musteri.id);
    if (ok == true && context.mounted) SipToast.goster(context, 'Tahsilat kaydedildi');
  }

  /// WhatsApp penceresini borç hatırlatma şablonuyla açar (prototip `remind` = WaSheet tpl borc).
  ///
  /// SALT-OKUNUR KİP ENGELLEMEZ: bu bir YAZMA değil, mesaj hazırlama eylemidir. Abonelik bittiğinde
  /// bile bayi alacağını isteyebilmeli. Yetkisi olmayana dokunuşta sebep söylenir.
  Future<void> _hatirlat(BuildContext context) async {
    if (!yetki.borcHatirlatma) {
      SipToast.goster(context, 'Hatırlatma gönderme yetkiniz yok');
      return;
    }
    final adresler = await (db.select(db.customerAddresses)
          ..where((a) => a.customerId.equals(veri.musteri.id) & a.deletedAt.isNull()))
        .get();
    if (!context.mounted) return;
    await whatsappSheetAc(
      context,
      kaynak: MusteriWaSablonlari(
        db: db,
        musteri: veri.musteri,
        konumVar: adresler.any((a) => a.lat != null && a.lng != null),
        borcHatirlatma: yetki.borcHatirlatma,
      ),
      alici: veri.musteri.name,
      numaraSecici: MusteriNumaraSecici(
        db: db,
        customerId: veri.musteri.id,
        yedekNumara: telefon,
      ),
      ilk: WaSablon.borc,
      onAcildi: (anahtar) {
        if (anahtar == WaSablon.borc) _iz.isaretle([veri.musteri.id]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final m = veri.musteri;
    final ozet = veri.ozet;
    final kimlik = [
      if (m.code != null) '#${m.code}',
      if (telefon != null) sipTelefon(telefon!),
    ].join(' · ');
    return SipKart(
      radius: SipRadius.br26,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SipDokun(
            onTap: () => _musteriAc(context),
            radius: SipRadius.br2,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SipText.metin(16, w: 800).copyWith(color: t.ink)),
                      if (kimlik.isNotEmpty)
                        Text(kimlik, style: SipText.tutar(12.5, w: 500).copyWith(color: t.muted)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(sipPara(veri.borcKurus),
                        style: SipText.tutar(20, w: 800).copyWith(color: t.danger, height: 1.25)),
                    const SizedBox(height: 4),
                    _YasPili(gun: ozet.yasGun),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Ozet(veri: veri, izZamani: _iz.son(m.id)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SipButon(
                  etiket: 'Tahsilat al',
                  ikon: 'HandCoins',
                  yukseklik: 44,
                  onTap: () => _tahsilat(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SipButon(
                  etiket: 'Hatırlat',
                  ikon: 'MessageCircle',
                  tur: SipButonTuru.ikincil,
                  yukseklik: 44,
                  onTap: () => _hatirlat(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Borcun yaşı: "12 gündür" (30+ kırmızı, 8–30 tereyağı) ya da "Bugün".
class _YasPili extends StatelessWidget {
  const _YasPili({required this.gun});

  final int gun;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final (Color zemin, Color yazi) = gun > 30
        ? (t.danger, Colors.white)
        : gun > 7
            ? (t.butter, t.butterInk)
            : (t.ink.withValues(alpha: .07), t.muted);
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: zemin, borderRadius: SipRadius.brHap),
      child: Text(gun > 0 ? '$gun gündür' : 'Bugün',
          style: SipText.tutar(11, w: 700).copyWith(color: yazi)),
    );
  }
}

/// Kartın kâğıt kutusu: siparişler · sipariş dışı borç · son ödeme · hatırlatma izi.
class _Ozet extends StatelessWidget {
  const _Ozet({required this.veri, required this.izZamani});

  final BorcluMusteri veri;
  final String? izZamani;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final sade = SipText.metin(12.5, w: 500).copyWith(color: t.muted);
    final kalin = SipText.tutar(12.5, w: 700).copyWith(color: t.ink);
    Widget satir(String sol, String sag) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(sol, style: sade)),
            const SizedBox(width: 12),
            Text(sag, style: kalin),
          ],
        );
    final siparisler = veri.siparisler;
    final son = veri.ozet.sonOdeme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: t.bg, borderRadius: SipRadius.br2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          if (siparisler.isEmpty)
            Text('Ödenmemiş sipariş yok, borç elle girilmiş', style: sade)
          else
            satir(
              '${siparisler.length} ödenmemiş sipariş · en eskisi '
              '${gunEtiketi(siparisler.last.order.occurredAt)}',
              sipPara(veri.siparisToplami),
            ),
          if (siparisler.isNotEmpty && veri.farkKurus > 0)
            satir('Bu siparişler dışında defter kaydı', sipPara(veri.farkKurus)),
          satir(
            'Son ödeme',
            son == null
                ? 'Hiç ödeme yok'
                : '${gunEtiketi(son.occurredAt)} · ${sipPara(son.amountKurus.abs())}',
          ),
          if (izZamani != null)
            Row(
              children: [
                SipIcon('Check', boyut: 13, kalinlik: 2.6, renk: t.ok),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Hatırlatma gönderildi · ${hatirlatmaZamani(izZamani!)}',
                      style: SipText.metin(12.5, w: 600).copyWith(color: t.ok)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
