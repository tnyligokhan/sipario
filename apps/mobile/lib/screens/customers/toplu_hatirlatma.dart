// TOPLU HATIRLATMA — Borçlular sayfasındaki "Toplu hatırlat" penceresi (prototip BulkRemindSheet).
//
// Seçilen her borçlu için WhatsApp hazır mesajla SIRAYLA açılır; gönder tuşuna bayi basar.
// Uygulama arka plana geçip geri dönünce sıradaki kişiye geçilir. Toplu gönderim WhatsApp'ın
// kendisinde değil, bayinin elindedir: bu pencere yalnız "bir sonraki" mesajı hazırlar.
//
// Mesaj metni tek kişilik hatırlatmayla AYNI kapıdan çıkar (`borcHatirlatmaMesaji` +
// `hatirlatmaHesapOzeti`); önizleme ile giden metin aynıdır. Gönderilen her kişi cihazdaki
// hatırlatma izine yazılır (`hatirlatma_izi.dart`).

import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../isletme/iban.dart' show ibanNormal;
import '../orders/musteri_eylemleri.dart' show whatsappAc;
import 'borc_hatirlatma.dart';
import 'borclular_verisi.dart';
import 'hatirlatma_izi.dart';

/// WhatsApp'ı açar ve bayi uygulamaya dönene kadar bekler. Başarıda null, aksi hâlde gerekçe.
/// Testler bu dikişi değiştirir (platform yaşam döngüsü testte yoktur).
typedef TopluWhatsappAcici = Future<String?> Function(String? telefon, String mesaj);

TopluWhatsappAcici topluWhatsappAc = _acVeDonusuBekle;

Future<String?> _acVeDonusuBekle(String? telefon, String mesaj) async {
  final gitti = Completer<void>();
  final dondu = Completer<void>();
  final dinleyici = AppLifecycleListener(
    onHide: () {
      if (!gitti.isCompleted) gitti.complete();
    },
    onResume: () {
      if (gitti.isCompleted && !dondu.isCompleted) dondu.complete();
    },
  );
  try {
    final gerekce = await whatsappAc(telefon, mesaj: mesaj);
    if (gerekce != null) return gerekce;
    // WhatsApp önde açılmadıysa (uygulama arka plana hiç geçmediyse) beklemeden devam edilir.
    await gitti.future.timeout(const Duration(seconds: 3), onTimeout: () {});
    if (gitti.isCompleted) await dondu.future;
    return null;
  } finally {
    dinleyici.dispose();
  }
}

/// Pencerenin durumu: kimler seçili, gönderim nerede. Gövde ile alt bölüm aynı nesneyi dinler.
class TopluHatirlatma extends ChangeNotifier {
  TopluHatirlatma({
    required this.db,
    required List<BorcluMusteri> borclular,
    required this.telefonlar,
    required this.ayar,
    HatirlatmaIzi? iz,
  })  : iz = iz ?? hatirlatmaIzi,
        borclular = [...borclular]..sort((a, b) => b.borcKurus.compareTo(a.borcKurus)) {
    // Varsayılan seçim: henüz hatırlatılmamış herkes (prototip).
    _secili.addAll([
      for (final b in this.borclular)
        if (this.iz.son(b.musteri.id) == null) b.musteri.id,
    ]);
  }

  final AppDatabase db;
  final List<BorcluMusteri> borclular;
  final Map<String, String> telefonlar;
  final TenantSetting? ayar;
  final HatirlatmaIzi iz;

  final Set<String> _secili = {};
  final Map<String, Future<String>> _mesajlar = {};
  int? _ilerleme;

  bool secili(String id) => _secili.contains(id);

  List<BorcluMusteri> get secilenler =>
      [for (final b in borclular) if (_secili.contains(b.musteri.id)) b];

  bool get hepsiSecili => _secili.length == borclular.length;

  bool get ibanVar => ibanNormal(ayar?.iban) != null;

  /// Gönderim sürerken kaçıncı kişide olunduğu; gönderim yoksa null.
  int? get ilerleme => _ilerleme;

  /// Önizlemenin kişisi: ilk seçilen, kimse seçili değilse listenin ilki.
  BorcluMusteri? get onizlenen => secilenler.firstOrNull ?? borclular.firstOrNull;

  void degistir(String id) {
    if (_ilerleme != null) return;
    if (!_secili.remove(id)) _secili.add(id);
    notifyListeners();
  }

  void hepsiniDegistir() {
    if (_ilerleme != null) return;
    if (hepsiSecili) {
      _secili.clear();
    } else {
      _secili.addAll(borclular.map((b) => b.musteri.id));
    }
    notifyListeners();
  }

  /// Kişinin hatırlatma metni (tek kişilik hatırlatmayla aynı kapı). Sonuç önbelleğe alınır.
  Future<String> mesaj(BorcluMusteri v) => _mesajlar[v.musteri.id] ??= () async {
        final a = ayar;
        return borcHatirlatmaMesaji(
          musteriAd: v.musteri.name,
          borcKurus: v.borcKurus,
          iban: a?.iban,
          isletmeAdi: a?.businessName,
          ibanAliciAdi: a?.ibanOwnerName,
          sablon: a?.reminderTemplate,
          isletmeTelefonu: a?.phone,
          hesap: await hatirlatmaHesapOzeti(db, v),
        );
      }();

  /// Seçilenlere sırayla gönderir. Dönen sayılar kapanış bildirimini kurar.
  Future<({int gonderilen, int numarasiz})> gonder() async {
    final hedef = secilenler;
    var gonderilen = 0;
    var numarasiz = 0;
    _ilerleme = 0;
    notifyListeners();
    for (final v in hedef) {
      final telefon = telefonlar[v.musteri.id];
      if (telefon == null) {
        numarasiz++;
      } else {
        final gerekce = await topluWhatsappAc(telefon, await mesaj(v));
        if (gerekce == null) {
          gonderilen++;
          await iz.isaretle([v.musteri.id]);
        }
      }
      _ilerleme = _ilerleme! + 1;
      notifyListeners();
    }
    return (gonderilen: gonderilen, numarasiz: numarasiz);
  }
}

/// "Toplu hatırlatma" penceresini açar.
Future<void> topluHatirlatmaAc(
  BuildContext context, {
  required AppDatabase db,
  required List<BorcluMusteri> borclular,
  required Map<String, String> telefonlar,
  required TenantSetting? ayar,
  HatirlatmaIzi? iz,
}) async {
  final model = TopluHatirlatma(
    db: db,
    borclular: borclular,
    telefonlar: telefonlar,
    ayar: ayar,
    iz: iz,
  );
  // Model BURADA ATILMAZ: pencere kapanırken gövde hâlâ çizilir (gerekçe `teslimSheetAc`).
  final sonuc = await sipSheet<({int gonderilen, int numarasiz})>(
    context,
    baslik: 'Toplu hatırlatma',
    tam: true,
    govde: (ctx) => _Govde(model: model),
    altBolum: (ctx) => _AltBolum(model: model),
  );
  if (sonuc == null || !context.mounted) return;
  final parcalar = [
    if (sonuc.gonderilen > 0) '${sonuc.gonderilen} hatırlatma gönderildi',
    if (sonuc.numarasiz > 0) '${sonuc.numarasiz} kişinin numarası kayıtlı değil',
  ];
  if (parcalar.isNotEmpty) SipToast.goster(context, parcalar.join(', '));
}

class _AltBolum extends StatelessWidget {
  const _AltBolum({required this.model});

  final TopluHatirlatma model;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final i = model.ilerleme;
        final n = model.secilenler.length;
        if (i != null) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: SipRadius.brHap,
                child: SizedBox(
                  height: 10,
                  child: LinearProgressIndicator(
                    value: n == 0 ? 0 : i / n,
                    backgroundColor: t.ink.withValues(alpha: .08),
                    color: t.ink,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('WhatsApp açılıyor $i/$n',
                  style: SipText.tutar(13, w: 700).copyWith(color: t.muted)),
            ],
          );
        }
        return SipButon(
          etiket: '$n kişiye sırayla gönder',
          ikon: 'MessageCircle',
          yukseklik: SipButonBoy.buyuk,
          onTap: n == 0 || !model.ibanVar
              ? null
              : () async {
                  final sonuc = await model.gonder();
                  if (context.mounted) Navigator.of(context).pop(sonuc);
                },
        );
      },
    );
  }
}

class _Govde extends StatelessWidget {
  const _Govde({required this.model});

  final TopluHatirlatma model;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final onizlenen = model.onizlenen;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!model.ibanVar) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: t.danger.withValues(alpha: .10),
                  borderRadius: SipRadius.br18,
                ),
                child: Text(ibanEksikUyarisi,
                    style: SipText.metin(13, w: 600).copyWith(color: t.danger)),
              ),
              const SizedBox(height: 16),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text('Mesaj önizlemesi · ${onizlenen?.musteri.name ?? ''}',
                  style: SipText.metin(12.5, w: 600).copyWith(color: t.muted)),
            ),
            const SizedBox(height: 8),
            if (onizlenen != null) _Balon(metin: model.mesaj(onizlenen)),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Kime gönderilsin',
                        style: SipText.metin(13, w: 700).copyWith(color: t.muted)),
                  ),
                  SipDokun(
                    onTap: model.hepsiniDegistir,
                    radius: SipRadius.br1,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Text(model.hepsiSecili ? 'Hiçbiri' : 'Hepsi',
                        style: SipText.metin(12.5, w: 700).copyWith(color: t.muted)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: SipRadius.br3,
                border: Border.all(color: t.ink.withValues(alpha: .08)),
              ),
              child: Column(
                children: [
                  for (final b in model.borclular)
                    _KisiSatiri(
                      veri: b,
                      secili: model.secili(b.musteri.id),
                      alt: _altMetin(b),
                      onTap: () => model.degistir(b.musteri.id),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Her kişi için WhatsApp hazır mesajla açılır, gönder tuşuna siz basarsınız',
                style: SipText.metin(12.5, w: 500, h: 1.5).copyWith(color: t.muted),
              ),
            ),
          ],
        );
      },
    );
  }

  String _altMetin(BorcluMusteri b) {
    final iz = model.iz.son(b.musteri.id);
    if (iz != null) return 'Hatırlatıldı · ${hatirlatmaZamani(iz)}';
    final tel = model.telefonlar[b.musteri.id];
    return tel == null ? 'Numara kayıtlı değil' : sipTelefon(tel);
  }
}

/// WhatsApp balonu — marka renkleri jetonlaştırılmaz (prototip `#dcf8c6` / `#111`).
class _Balon extends StatelessWidget {
  const _Balon({required this.metin});

  final Future<String> metin;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: .94,
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Color(0xFFDCF8C6),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          child: FutureBuilder<String>(
            future: metin,
            builder: (context, snap) => Text(
              snap.data ?? '',
              style: SipText.metin(13, w: 500, h: 1.6).copyWith(color: const Color(0xFF111111)),
            ),
          ),
        ),
      ),
    );
  }
}

class _KisiSatiri extends StatelessWidget {
  const _KisiSatiri({
    required this.veri,
    required this.secili,
    required this.alt,
    required this.onTap,
  });

  final BorcluMusteri veri;
  final bool secili;
  final String alt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      checked: secili,
      label: veri.musteri.name,
      child: SipDokun(
        onTap: onTap,
        radius: SipRadius.br2,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: secili ? t.ink : null,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                border: secili ? null : Border.all(color: t.ink.withValues(alpha: .18), width: 2),
              ),
              child: secili ? SipIcon('Check', boyut: 14, kalinlik: 3, renk: t.butter) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(veri.musteri.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(14.5, w: 700).copyWith(color: t.ink)),
                  Text(alt, style: SipText.metin(12, w: 500).copyWith(color: t.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(sipPara(veri.borcKurus),
                style: SipText.tutar(14, w: 800).copyWith(color: t.danger)),
          ],
        ),
      ),
    );
  }
}
