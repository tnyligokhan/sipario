// BİLDİRİMLER EKRANI — uygulama içi bildirim kutusu (kullanıcı isteği 2026-08-21).
//
// Ana ekrandaki zil düğmesinden açılır. Verisi `BildirimKutusu`dur (cihaz-yerel; gerekçe
// `repo/bildirim_kutusu.dart`).
//
// ══ DOKUNUNCA NE OLUR ═══════════════════════════════════════════════════════════════════════
// Satır OKUNDU işaretlenir ve — yolu varsa — ekran o yolu ÇAĞIRANA döndürerek kapanır.
// Gezinmeyi bu ekran YAPMAZ: hedefler kabuğun bildiği şeylerdir (`_bildirimYoluAc`) ve sistem
// bildirimine dokunmakla buradaki satıra dokunmak AYNI yere gitmeli. İki ayrı yönlendirme
// yazsaydık, bir gün biri ötekinden farklı bir ekran açardı.
//
// ══ GÖRÜNÜM (dilim 10, prototip InboxPage) ════════════════════════════════════════════════
// Satırlar güne göre gruplanır: Bugün, Dün, Daha önce. Okunmamış satırın simgesi sarı zeminde
// ve sağında kırmızı nokta durur. Altta "Bildirim ayarları" ayarlar sayfasını açar; ekran bunu
// da kendisi yapmaz, [BildirimlerEkrani.ayarlarYolu] döndürür. Liste tembel kurulur (kutu 200
// satıra kadar büyür).
//
// ══ TEMİZLEME (kullanıcı isteği 2026-09-29) ═════════════════════════════════════════════════
// Eskiden silme bilinçli olarak yoktu ("kutu 200 satırda kendini buduyor"). Sahada bunun bedeli
// görüldü: okunmuş uyarılar haftalarca listede kalıyor ve yeni geleni aralarında aratıyordu.
// İki yol var: üstteki "Temizle" bütün listeyi (onayla) kaldırır, satırı SOLA KAYDIRMAK yalnız
// o satırı kaldırır. Kaldırılan satır silinmez, damgalanır — gerekçe `Bildirimler.temizlendiAt`.

import 'package:flutter/material.dart';

import '../../bildirim/uygulama_ici_kart.dart' show bildirimIkonu;
import '../../data/app_database.dart';
import '../../repo/bildirim_kutusu.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

class BildirimlerEkrani extends StatelessWidget {
  const BildirimlerEkrani({super.key, required this.db});

  final AppDatabase db;

  /// "Bildirim ayarları"na dokununca ekranın döndürdüğü yol. Kabuk ayarlar sayfasını açar.
  static const String ayarlarYolu = 'ayarlar';

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final kutu = BildirimKutusu(db);

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<List<BildirimlerData>>(
          stream: kutu.watchHepsi(),
          builder: (context, snap) {
            final liste = snap.data;
            final okunmamis = liste?.where((b) => b.okunduAt == null).length ?? 0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SipUst(
                  baslik: 'Bildirimler',
                  alt: okunmamis == 0 ? 'Tümü okundu' : '$okunmamis okunmamış',
                  onGeri: () => Navigator.of(context).maybePop(),
                  sag: [
                    // DÜĞME YALNIZ OKUNMAMIŞ VARKEN: hiçbir şey değiştirmeyen bir eylem
                    // sunmak, dokunduktan sonra "oldu mu" sorusu bırakır.
                    if (okunmamis > 0)
                      SipMetinButon(
                        etiket: 'Okundu say',
                        onTap: () => kutu.hepsiniOkunduIsaretle(
                          okunduAtIso: DateTime.now().toUtc().toIso8601String(),
                        ),
                      ),
                    // Liste boşken temizlenecek bir şey yoktur (aynı ilke: etkisiz eylem sunma).
                    if (liste != null && liste.isNotEmpty)
                      SipMetinButon(
                        etiket: 'Temizle',
                        onTap: () => _hepsiniTemizle(context, kutu),
                      ),
                  ],
                ),
                Expanded(
                  child: liste == null
                      ? const SipGovde(children: [SipIskelet(adet: 4)])
                      : liste.isEmpty
                          ? SipGovde(children: [
                              const SipBosDurum(
                                ikon: 'Bell',
                                baslik: 'Bildirim yok',
                                aciklama: 'Hatırlatmalar ve uyarılar burada birikir',
                              ),
                              _AyarlarDugmesi(
                                  onTap: () => Navigator.of(context).pop(ayarlarYolu)),
                            ])
                          : _Liste(
                              ogeler: bildirimGruplari(liste),
                              onKaldir: (b) => kutu.temizle(
                                b.id,
                                anIso: DateTime.now().toUtc().toIso8601String(),
                              ),
                              onTap: (b) async {
                                await kutu.okunduIsaretle(
                                  b.id,
                                  okunduAtIso: DateTime.now().toUtc().toIso8601String(),
                                );
                                if (!context.mounted) return;
                                final yol = b.yol;
                                if (yol != null && yol.isNotEmpty) {
                                  Navigator.of(context).pop(yol);
                                }
                              },
                              onAyarlar: () => Navigator.of(context).pop(ayarlarYolu),
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Bütün listeyi ONAYLA temizler. Onay şart: tek dokunuşla geri alınamaz bir toplu eylemdir
  /// ve düğme "Okundu say"ın hemen yanında duruyor — yanlış düğmeye basmak kolay.
  static Future<void> _hepsiniTemizle(BuildContext context, BildirimKutusu kutu) async {
    final onay = await sipOnay(
      context,
      baslik: 'Bildirimler temizlensin mi?',
      mesaj: 'Listedeki bütün bildirimler kaldırılır. Yeni bildirimler gelmeye devam eder.',
      onayEtiketi: 'Temizle',
      tehlike: true,
    );
    if (!onay) return;
    await kutu.hepsiniTemizle(anIso: DateTime.now().toUtc().toIso8601String());
  }
}

/// Düz listenin bir öğesi: grup başlığı ([baslik] dolu) ya da gruptaki bir satır.
typedef BildirimOgesi = ({String? baslik, BildirimlerData? kayit, bool ilk, bool son});

/// Kutuyu güne göre gruplar: "Bugün", "Dün", "Daha önce". SAF, doğrudan testlenir.
/// Liste zaten yeniden eskiye sıralıdır (`watchHepsi`), sıra korunur.
List<BildirimOgesi> bildirimGruplari(List<BildirimlerData> liste, {DateTime? simdi}) {
  final bugun = DateUtils.dateOnly(simdi ?? DateTime.now());
  String grup(BildirimlerData b) {
    final an = DateTime.tryParse(b.occurredAt)?.toLocal();
    if (an == null) return 'Daha önce';
    final fark = bugun.difference(DateUtils.dateOnly(an)).inDays;
    return fark <= 0 ? 'Bugün' : fark == 1 ? 'Dün' : 'Daha önce';
  }

  final sonuc = <BildirimOgesi>[];
  String? onceki;
  for (var i = 0; i < liste.length; i++) {
    final g = grup(liste[i]);
    if (g != onceki) sonuc.add((baslik: g, kayit: null, ilk: false, son: false));
    final sonraki = i + 1 < liste.length ? grup(liste[i + 1]) : null;
    sonuc.add((baslik: null, kayit: liste[i], ilk: g != onceki, son: sonraki != g));
    onceki = g;
  }
  return sonuc;
}

class _Liste extends StatelessWidget {
  const _Liste({
    required this.ogeler,
    required this.onTap,
    required this.onKaldir,
    required this.onAyarlar,
  });

  final List<BildirimOgesi> ogeler;
  final void Function(BildirimlerData) onTap;
  final void Function(BildirimlerData) onKaldir;
  final VoidCallback onAyarlar;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 4, SipSpace.govde, 40),
      itemCount: ogeler.length + 1,
      itemBuilder: (context, i) {
        if (i == ogeler.length) return _AyarlarDugmesi(onTap: onAyarlar);
        final o = ogeler[i];
        final b = o.kayit;
        if (b == null) return _GrupBasligi(o.baslik!, ilk: i == 0);
        return _Satir(
          key: ValueKey(b.id),
          kayit: b,
          ilk: o.ilk,
          son: o.son,
          onTap: () => onTap(b),
          onKaldir: () => onKaldir(b),
        );
      },
    );
  }
}

class _GrupBasligi extends StatelessWidget {
  const _GrupBasligi(this.metin, {required this.ilk});

  final String metin;
  final bool ilk;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(8, ilk ? 4 : 20, 8, 8),
      child: Text(metin,
          style: SipText.metin(13, w: 700).copyWith(color: context.sip.muted)),
    );
  }
}

class _AyarlarDugmesi extends StatelessWidget {
  const _AyarlarDugmesi({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Center(
        child: SipMetinButon(etiket: 'Bildirim ayarları', ikon: 'Settings2', onTap: onTap),
      ),
    );
  }
}

class _Satir extends StatelessWidget {
  const _Satir({
    super.key,
    required this.kayit,
    required this.ilk,
    required this.son,
    required this.onTap,
    required this.onKaldir,
  });

  final BildirimlerData kayit;
  final bool ilk;
  final bool son;
  final VoidCallback onTap;

  /// Satır sola kaydırılınca çağrılır.
  final VoidCallback onKaldir;

  BorderRadius get _kose => BorderRadius.vertical(
        top: ilk ? const Radius.circular(24) : Radius.zero,
        bottom: son ? const Radius.circular(24) : Radius.zero,
      );

  @override
  Widget build(BuildContext context) {
    final t = context.sip;

    // SOLA KAYDIR = KALDIR. Tek yön: sağa kaydırma Android'de geri hareketiyle karışır.
    // Onay SORULMAZ: tek satırdır ve kaydırmanın kendisi bilinçli bir harekettir.
    return Dismissible(
      key: ValueKey('kaldir-${kayit.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onKaldir(),
      background: Container(
        padding: const EdgeInsets.symmetric(horizontal: SipSpace.x2),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(color: t.danger, borderRadius: _kose),
        child: Semantics(
          label: 'Bildirimi kaldır',
          child: SipIcon(SipIcons.trash, boyut: 18, kalinlik: 2.2, renk: t.durumInk),
        ),
      ),
      child: _govde(t),
    );
  }

  Widget _govde(SipTokens t) {
    final okunmadi = kayit.okunduAt == null;
    return Container(
      decoration: BoxDecoration(color: t.surface, borderRadius: _kose),
      child: Column(
        children: [
          SipDokun(
            onTap: onTap,
            zemin: Colors.transparent,
            basiliZemin: t.surface2,
            radius: _kose,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: okunmadi ? t.butter : t.surface2,
                    shape: BoxShape.circle,
                  ),
                  child: SipIcon(bildirimIkonu(kayit.kategori),
                      boyut: 18, renk: okunmadi ? t.butterInk : t.muted),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kayit.baslik,
                        style: SipText.metin(14.5, w: okunmadi ? 800 : 600, h: 1.3)
                            .copyWith(color: t.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        // DETAY VARSA O YAZILIR: gövde sistem rafında tek satıra sığsın diye
                        // kısaltılmıştır; burada yer var ve bayi tam cümleyi hak ediyor.
                        kayit.detay ?? kayit.govde,
                        style: SipText.metin(12.5, h: 1.35).copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      bildirimZamanEtiketi(kayit.occurredAt),
                      style: SipText.metin(11.5, w: 600).copyWith(color: t.faint),
                    ),
                    if (okunmadi) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: t.danger, shape: BoxShape.circle),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!son) Divider(height: 1, thickness: 1, indent: 68, color: t.line),
        ],
      ),
    );
  }
}

/// "3 dk önce" · "2 sa önce" · "Dün" · "12.08" — SAF, doğrudan testlenir.
///
/// [simdi] verilmezse cihaz saati. Bu bir GÖSTERİM etiketidir, para hesabı değil: cihaz saati
/// yanlışsa en fazla "5 dk önce" yerine "1 sa önce" yazar, hiçbir kayda dokunmaz.
String bildirimZamanEtiketi(String occurredAtIso, {DateTime? simdi}) {
  final an = DateTime.tryParse(occurredAtIso)?.toLocal();
  if (an == null) return '';
  final fark = (simdi ?? DateTime.now()).difference(an);

  if (fark.inMinutes < 1) return 'şimdi';
  if (fark.inMinutes < 60) return '${fark.inMinutes} dk önce';
  if (fark.inHours < 24) return '${fark.inHours} sa önce';
  if (fark.inDays == 1) return 'Dün';
  if (fark.inDays < 7) return '${fark.inDays} gün önce';
  return '${an.day.toString().padLeft(2, '0')}.${an.month.toString().padLeft(2, '0')}';
}
