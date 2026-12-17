// GİDER EKLEME alt sayfası (kullanıcı isteği 2026-08-25) — kasadan çıkan nakdin kaydı.
//
// NEDEN GÜN ÖZETİNDE: gider, akşam sayılan parayla sistemin beklediği para arasındaki farkın
// adıdır. Ayrı bir "Giderler" ekranına konsaydı bayi onu ancak fark çıktıktan SONRA arar, oysa
// para çekmeceden çıkarken yazılmalı. Kaydın doğduğu yer ile okunduğu yer aynı ekrandır.
//
// NEDEN TUTAR + AÇIKLAMA + KATEGORİ, DAHA FAZLASI DEĞİL: bu bir kâr-zarar defteri değil, bir KASA
// düzeltmesidir. KDV ve fiş görseli ayrı bir üründür. KATEGORİ 2026-12-11'DE KAYIT ALANI OLDU
// (dilim 6, B.6): Giderler sayfası kategoriye göre kırılım ve süzgeç yapar; eskiden çip yalnız
// açıklamayı dolduruyordu. Bayi listesini Gider Kategorileri ekranından ya da buradan satır içi
// "Yeni kategori" ile kurar.
//
// TUTAR VE "NE" BİRLİKTE ZORUNLU (prototip `ExpenseSheet`): "ne" bir kategori YA DA serbest
// açıklamadır — ikisinden biri yeter.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/gider_kategorileri.dart';
import '../../repo/gider_onayi.dart' show GiderOnayDurumu;
import '../../repo/gider_repository.dart' show GiderSatiri;
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'gun_kapatma_sheet.dart' show kurusaCevir;
import 'gun_gider_bolumu.dart' show giderIkonu;

/// Gider sheet'inin sonucu: tutar (kuruş, POZİTİF) + açıklama + kategori.
@immutable
class GiderSonucu {
  const GiderSonucu({required this.kurus, required this.aciklama, this.kategori});

  final int kurus;
  final String aciklama;
  final String? kategori;
}

/// Kasadan nakit çıkışı kaydeder. [kapsamAdi] parayı kimin kasasından çıktığını söyler
/// (gün hesabında "Kasa", kişi kapsamında o kişinin adı) — kayıt o kişiye yazılacağı için
/// bayi bunu ONAYLAMADAN önce görmeli.
Future<GiderSonucu?> giderSheet(
  BuildContext context, {
  required String? kapsamAdi,
  int? mevcutNakit,
  GiderKategorileri kategoriler = GiderKategorileri.varsayilan,
  Future<String?> Function(String ad)? yeniKategori,
}) {
  return sipSheet<GiderSonucu>(
    context,
    baslik: 'Gider ekle',
    govde: (ctx) => _GiderGovdesi(
      kapsamAdi: kapsamAdi,
      mevcutNakit: mevcutNakit,
      kategoriler: kategoriler,
      yeniKategori: yeniKategori,
    ),
  );
}

/// GİDER AYRINTISI (prototip `ExpDetailSheet`, dilim 6) — `true` dönerse iptal istendi.
///
/// [iptalEdilebilir] false ise iptal düğmesi HİÇ çizilmez (yetki yok ya da zaten iptal). İptal
/// AYNI pencerede ikinci bir adımla onaylanır: satır kaydırılan bir listenin ortasında duruyor
/// ve kazara dokunuş kalıcı bir düzeltme kaydı yazardı (append-only: iptalin iptali yoktur).
///
/// GİDER ONAYI (2026-12-17): [onOnayla] verilir ve gider onay bekliyorsa "Onayla" çizilir;
/// iptal düğmesi o zaman "Reddet" der (red = iptal, para kuryenin kasasına döner).
Future<bool> giderDetaySheet(
  BuildContext context, {
  required GiderSatiri satir,
  required String zaman,
  required bool iptalEdilebilir,
  Future<void> Function()? onOnayla,
}) async {
  final sonuc = await sipSheet<bool>(
    context,
    baslik: 'Gider',
    govde: (ctx) => _GiderDetay(
        satir: satir, zaman: zaman, iptalEdilebilir: iptalEdilebilir, onOnayla: onOnayla),
  );
  return sonuc ?? false;
}

class _GiderDetay extends StatefulWidget {
  const _GiderDetay({
    required this.satir,
    required this.zaman,
    required this.iptalEdilebilir,
    this.onOnayla,
  });

  final GiderSatiri satir;
  final String zaman;
  final bool iptalEdilebilir;
  final Future<void> Function()? onOnayla;

  @override
  State<_GiderDetay> createState() => _GiderDetayState();
}

class _GiderDetayState extends State<_GiderDetay> {
  bool _soruyor = false;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final g = widget.satir;
    final ne = (g.aciklama ?? '').trim();
    final kat = (g.kategori ?? '').trim();
    final red = g.onayBekliyor;
    if (_soruyor) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(red ? 'Gider reddedilsin mi?' : 'Gider iptal edilsin mi?',
              style: SipText.metin(18, w: 800)),
          const SizedBox(height: 10),
          Text(
            red
                ? '${sipPara(g.kurus)} kuryenin kasasına geri eklenir ve kuryeye bildirilir. '
                    'Kayıt silinmez, reddedildi olarak kalır'
                : '${sipPara(g.kurus)} kasadaki nakde geri eklenir. '
                    'Kayıt silinmez, iptal edildi olarak kalır',
            style: SipText.metin(14.5, h: 1.5).copyWith(color: t.muted),
          ),
          const SizedBox(height: SipSpace.x3),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: SipButon(
                  etiket: 'Vazgeç',
                  tur: SipButonTuru.ikincil,
                  onTap: () => setState(() => _soruyor = false),
                ),
              ),
              Expanded(
                child: SipButon(
                  etiket: red ? 'Reddet' : 'İptal et',
                  tur: SipButonTuru.mercan,
                  onTap: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      );
    }
    Widget satir(String etiket, String deger) => SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(etiket, style: SipText.metin(13).copyWith(color: t.muted)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(deger,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.tutar(13.5, w: 700)),
                ),
              ],
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.butter, borderRadius: SipRadius.br18),
              child: SipIcon(giderIkonu(kat.isEmpty ? ne : kat), boyut: 24, renk: t.butterInk),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ne.isEmpty ? (kat.isEmpty ? 'Gider' : kat) : ne,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SipText.metin(18, w: 800)),
                  if (kat.isNotEmpty)
                    Text(kat, style: SipText.metin(13).copyWith(color: t.muted)),
                ],
              ),
            ),
            Text('−${sipPara(g.kurus)}',
                style: SipText.tutar(24, w: 800).copyWith(letterSpacing: -.7)),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(color: t.surface2, borderRadius: SipRadius.br20),
          child: Column(
            children: [
              satir('Saat', widget.zaman),
              satir('Giren', g.harcayanAd.isEmpty ? 'Bilinmiyor' : g.harcayanAd),
              satir('Kasa etkisi', g.iptalEdildi ? 'İptal edildi, kasaya geri döndü' : 'Nakitten düşüldü'),
              satir('Durum', g.gonderildi ? 'Gönderildi' : 'Cihazda, internet gelince gönderilir'),
              if (g.onay != GiderOnayDurumu.gerekmez)
                satir(
                    'Onay',
                    g.iptalEdildi
                        ? 'Reddedildi'
                        : (g.onayBekliyor ? 'Onay bekliyor' : 'Onaylandı')),
            ],
          ),
        ),
        if (red && widget.onOnayla != null) ...[
          const SizedBox(height: SipSpace.x3),
          SipButon(
            etiket: 'Onayla',
            ikon: 'Check',
            tur: SipButonTuru.birincil,
            onTap: () async {
              await widget.onOnayla!();
              if (context.mounted) Navigator.of(context).pop(false);
            },
          ),
        ],
        if (widget.iptalEdilebilir && !g.iptalEdildi) ...[
          SizedBox(height: red && widget.onOnayla != null ? 10 : SipSpace.x3),
          SipButon(
            etiket: red ? 'Reddet' : 'Gideri iptal et',
            ikon: red ? 'CircleX' : 'Trash2',
            tur: SipButonTuru.mercan,
            onTap: () => setState(() => _soruyor = true),
          ),
        ],
      ],
    );
  }
}

class _GiderGovdesi extends StatefulWidget {
  const _GiderGovdesi({
    required this.kapsamAdi,
    required this.mevcutNakit,
    required this.kategoriler,
    required this.yeniKategori,
  });

  final String? kapsamAdi;

  /// Kapsamda ŞU AN görünen nakit — girilen tutarın anlık karşılaştırması için. Alt menüden
  /// açılışta bilinmez (null) ve uyarı çizilmez.
  final int? mevcutNakit;

  /// Seçilebilir kategoriler (bayinin listesi).
  final GiderKategorileri kategoriler;

  /// Satır içi "Yeni kategori": kaydeder; hata metni ya da null döner. null ise düğme yok.
  final Future<String?> Function(String ad)? yeniKategori;

  @override
  State<_GiderGovdesi> createState() => _GiderGovdesiState();
}

class _GiderGovdesiState extends State<_GiderGovdesi> {
  final _tutar = TextEditingController();
  final _aciklama = TextEditingController();
  final _yeni = TextEditingController();
  late List<String> _kategoriler = [...widget.kategoriler.adlar];
  String? _kategori;
  bool _ekleniyor = false;

  @override
  void dispose() {
    _tutar.dispose();
    _aciklama.dispose();
    _yeni.dispose();
    super.dispose();
  }

  int? get _kurus {
    final s = _tutar.text.trim();
    if (s.isEmpty) return null;
    return kurusaCevir(s);
  }

  Future<void> _kategoriKaydet() async {
    final ad = _yeni.text.trim();
    if (ad.isEmpty) {
      setState(() => _ekleniyor = false);
      return;
    }
    final hata = await widget.yeniKategori!(ad);
    if (!mounted) return;
    if (hata != null) {
      SipToast.goster(context, hata);
      return;
    }
    setState(() {
      if (!_kategoriler.contains(ad)) _kategoriler = [..._kategoriler, ad];
      _kategori = ad;
      _yeni.clear();
      _ekleniyor = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final kurus = _kurus;
    final nakit = widget.mevcutNakit;
    final ne = _aciklama.text.trim();
    // Prototip: tutar ve "ne" (kategori YA DA açıklama) birlikte zorunlu — "200 ₺ çıktı"
    // tek başına kasayı açıklar ama listede ne olduğu okunamaz.
    final tamam = (kurus ?? 0) > 0 && (_kategori != null || ne.isNotEmpty);
    final ipucu = (kurus ?? 0) <= 0
        ? 'Tutar girin'
        : (_kategori == null && ne.isEmpty)
            ? 'Ne gideri olduğunu yazın'
            : '${sipPara(kurus!)} kaydet';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // KAYDIN KİME YAZILACAĞI EN ÜSTTE: gider `collected_by_user_id`ye düşer; yanlış kişiye
        // yazılan bir gider akşam BAŞKASININ kasasını eksik gösterir.
        Padding(
          padding: const EdgeInsets.only(bottom: 16, left: 4),
          // Gün hesabında kapsam adı verilmez (null): kasa tektir, "Gün kasası" diye bir şey yok.
          child: Text(
              widget.kapsamAdi == null
                  ? 'Nakit kasadan düşülür'
                  : 'Nakit ${widget.kapsamAdi} kasasından düşülür',
              style: SipText.metin(13.5).copyWith(color: t.muted)),
        ),
        SipTutarAlani(
          controller: _tutar,
          etiket: 'Tutar',
          otomatikOdak: true,
          klavye: const TextInputType.numberWithOptions(decimal: true),
          girdiFiltreleri: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,]'))],
          onChanged: (_) => setState(() {}),
        ),
        // KASADAKİNDEN FAZLASI SÖYLENİR ama ENGELLENMEZ: para gerçekten çıkmış olabilir.
        if (kurus != null && nakit != null && kurus > nakit)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Text('Bu tutar kasada görünen nakitten fazla, yine de kaydedilir',
                style: SipText.metin(12.5, w: 600).copyWith(color: t.danger)),
          ),
        const SizedBox(height: 20),
        SipFormGrubu(
          children: [
            SipFormSatiri(
              ikon: 'PenLine',
              etiket: 'Ne gideri',
              controller: _aciklama,
              ipucu: 'Örn. Benzin, lastik tamiri',
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text('Kategori', style: SipText.metin(12.5, w: 700).copyWith(color: t.muted)),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final ad in _kategoriler)
              SipCip(
                etiket: ad,
                ikon: giderIkonu(ad),
                secili: _kategori == ad,
                onTap: () => setState(() => _kategori = _kategori == ad ? null : ad),
              ),
            if (widget.yeniKategori != null && !_ekleniyor)
              SipDokun(
                onTap: () => setState(() => _ekleniyor = true),
                radius: SipRadius.brHap,
                kenarlik: Border.all(color: t.ink.withValues(alpha: .18), width: 2),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SipIcon('Plus', boyut: 14, kalinlik: 2.4, renk: t.muted),
                    const SizedBox(width: 6),
                    Text('Yeni kategori',
                        style: SipText.metin(13, w: 600).copyWith(color: t.muted)),
                  ],
                ),
              ),
          ],
        ),
        if (_ekleniyor) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SipInput(
                  controller: _yeni,
                  ipucu: 'Örn. Kırtasiye',
                  otomatikOdak: true,
                  onSubmitted: (_) => _kategoriKaydet(),
                ),
              ),
              const SizedBox(width: 8),
              SipIkonButon(
                ikon: 'Check',
                etiket: 'Kategoriyi ekle',
                tur: SipYuvarlakTur.murekkep,
                onTap: _kategoriKaydet,
              ),
            ],
          ),
        ],
        const SizedBox(height: SipSpace.x3),
        SipButon(
          etiket: ipucu,
          onTap: !tamam
              ? null
              : () => Navigator.of(context).pop(
                    GiderSonucu(kurus: kurus!, aciklama: ne, kategori: _kategori),
                  ),
        ),
      ],
    );
  }
}
