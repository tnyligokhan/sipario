// KURYE SAYFASI — prototip `CourierPage` (dilim 8, 2026-12-15; ENVANTER A.8 "YOK – yeni").
//
// Koyu kart: ad, telefon ve kullanıcı adı, durum, son görülme, dört eylem (Ara · Haritada ·
// Düzenle · Yetkiler). Altında bugünkü nakit, elindeki siparişler, bugün teslim ettikleri ve
// son yedi gün.
//
// PARA EYLEMLERİ KASA'NIN KODUDUR: "Bir kısmını al" [araTahsilatAl], "Hepsini aldım"
// [bugunuKapat] çağırır; bu sayfa hiçbir tutarı kendisi hesaplamaz. Kapı çifttir (K2): düğme
// `gunuKapatma` yetkisi olmadan çizilmez, eylem de yetkiyi yeniden sorar.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/tr_gun.dart';
import '../../repo/team.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../kasa/tarih_araligi.dart';
import '../orders/harita_kurye_katmani.dart' show kuryeSonGorulme;
import '../orders/musteri_eylemleri.dart' show musteriyiAra;
import '../orders/order_detail_screen.dart' show siparisDetaySheetAc;
import '../raporlar/rapor_sayfasi.dart';
import 'gun_ozeti_eylemleri.dart';
import 'gun_sonu_ozet.dart' show gunSonuGorunumu;
import 'isletme_atomlari.dart';
import 'kurye_detay_parcalari.dart';
import 'kurye_formu.dart';
import 'kurye_karti.dart' show KuryeDurumCipi;
import 'kurye_ozeti.dart';
import 'kurye_yetkileri_ekrani.dart';

class KuryeDetayEkrani extends StatefulWidget {
  const KuryeDetayEkrani({
    super.key,
    required this.db,
    required this.kuryeId,
    required this.rol,
    this.writable = true,
    required this.yetki,
    this.kullaniciId,
    this.onHarita,
  });

  final AppDatabase db;
  final String kuryeId;
  final String? rol;
  final bool writable;
  final RolYetkileri yetki;
  final String? kullaniciId;
  final VoidCallback? onHarita;

  @override
  State<KuryeDetayEkrani> createState() => _KuryeDetayEkraniState();
}

class _KuryeDetayEkraniState extends State<KuryeDetayEkrani> {
  late final Stream<KuryeDetayi?> _akis = watchKuryeDetayi(widget.db, widget.kuryeId);
  late final Future<Map<String, String>> _sonGorulme = kuryeSonGorulmeleri(widget.db);

  bool get _paraAlabilir => widget.writable && widget.yetki.gunuKapatma;

  Future<void> _ara(KuryeOzeti o) async {
    final hata = await musteriyiAra(o.kurye.phone);
    if (hata != null && mounted) SipToast.goster(context, hata, hata: true);
  }

  void _yetkiler(KuryeOzeti o) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => KuryeYetkileriEkrani(
        db: widget.db,
        writable: widget.writable,
        rol: widget.rol,
        userId: o.kurye.id,
        kuryeAdi: o.kurye.name,
      ),
    ));
  }

  /// "Bir kısmını al" — kuryeden ara tahsilat (D.34).
  Future<void> _birKismi(KuryeOzeti o) async {
    if (!_paraAlabilir) return; // çift kapı (K2)
    final gun = await bugunTrDuzeltilmis(widget.db);
    final g = await gunSonuGorunumu(widget.db, gun, kuryeId: o.kurye.id, devirKapsami: true);
    if (!mounted || g.kapsamKapali) return;
    await araTahsilatAl(
      context,
      db: widget.db,
      gorunum: g,
      kuryeId: o.kurye.id,
      kuryeAdi: o.kurye.name,
      alanUserId: widget.kullaniciId,
      bugun: gun,
    );
  }

  /// "Hepsini aldım" — kuryenin sayımlı devri, yani kurye hesabının kapanışı (D.34).
  Future<void> _hepsi(KuryeOzeti o) async {
    if (!_paraAlabilir) return; // çift kapı (K2)
    final gun = await bugunTrDuzeltilmis(widget.db);
    final g = await gunSonuGorunumu(widget.db, gun, kuryeId: o.kurye.id, devirKapsami: true);
    if (!mounted || g.kapsamKapali) return;
    await bugunuKapat(context, db: widget.db, gorunum: g, kapsamAdi: o.kurye.name, kuryeId: o.kurye.id);
  }

  Future<void> _raporAc() async {
    final bugun = await bugunTrDuzeltilmis(widget.db);
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RaporSayfasi(
        db: widget.db,
        bugun: bugun,
        tur: RaporTuru.kurye,
        aralik: RaporAraligi(TarihAraligi.son(bugun, 7)),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return YoneticiKapisi(
      rol: widget.rol,
      baslik: 'Kurye',
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: StreamBuilder<KuryeDetayi?>(
            stream: _akis,
            builder: (context, snap) {
              final d = snap.data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SipUst(
                    baslik: d?.ozet.kisaAd ?? 'Kurye',
                    onGeri: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: d == null
                        ? SipGovde(children: [
                            if (snap.connectionState == ConnectionState.waiting)
                              const SipIskelet(adet: 3)
                            else
                              const SipBosDurum(ikon: 'Moped', baslik: 'Kurye bulunamadı'),
                          ])
                        : FutureBuilder<Map<String, String>>(
                            future: _sonGorulme,
                            builder: (context, g) => _govde(d, g.data?[widget.kuryeId]),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _govde(KuryeDetayi d, String? sonGorulmeIso) {
    final o = d.ozet;
    final tel = (o.kurye.phone ?? '').trim();
    final nick = o.kurye.username.trim();
    final gorulme = sonGorulmeIso == null ? '' : kuryeSonGorulme(sonGorulmeIso);
    return SipGovde(
      children: [
        KuryeHeroKarti(
          ad: o.kurye.name,
          alt: [tel.isEmpty ? 'Telefon yok' : sipTelefon(tel), if (nick.isNotEmpty) '@$nick']
              .join(', '),
          durum: KuryeDurumCipi(ozet: o, koyuZemin: true),
          bilgi: gorulme.isEmpty ? 'Konum bilgisi yok' : 'Son görülme $gorulme',
          eylemler: [
            if (tel.isNotEmpty) KuryeEylemi(ikon: 'Phone', etiket: 'Ara', onTap: () => _ara(o)),
            if (widget.onHarita != null)
              KuryeEylemi(ikon: 'Map', etiket: 'Haritada', onTap: widget.onHarita!),
            KuryeEylemi(
              ikon: 'PenLine',
              etiket: 'Düzenle',
              onTap: () => kuryeyiDuzenle(context,
                  db: widget.db, kurye: o.kurye, writable: widget.writable),
            ),
            KuryeEylemi(ikon: 'ShieldUser', etiket: 'Yetkiler', onTap: () => _yetkiler(o)),
          ],
        ),
        if (o.kasa != null) ...[
          const KuryeBolumBasligi('Bugünkü nakit'),
          KuryeNakitKarti(
            kasa: o.kasa!,
            onBirKismi: _paraAlabilir ? () => _birKismi(o) : null,
            onHepsi: _paraAlabilir ? () => _hepsi(o) : null,
          ),
        ],
        KuryeBolumBasligi('Elindeki siparişler', sag: '${d.elinde.length}'),
        KuryeElindekiler(
          siparisler: d.elinde,
          onSiparis: (id) => siparisDetaySheetAc(
            context,
            db: widget.db,
            orderId: id,
            writable: widget.writable,
            canAssign: widget.yetki.atama,
          ),
        ),
        if (d.teslimler.isNotEmpty) ...[
          KuryeBolumBasligi(
            'Bugün teslim ettikleri',
            sag: '${d.teslimler.length} sipariş, ${sipTutar(d.teslimToplamKurus)}',
          ),
          KuryeTeslimleri(teslimler: d.teslimler),
        ],
        KuryeBolumBasligi('Son 7 gün', sag: 'Toplam ${d.haftaToplam} teslim'),
        KuryeHaftaKarti(
          hafta: d.hafta,
          onRapor: widget.yetki.gecmisHesapArsivi ? _raporAc : null,
        ),
      ],
    );
  }
}
