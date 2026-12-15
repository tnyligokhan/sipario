// KURYELER — prototip `CouriersPage` (dilim 8, 2026-12-15).
//
// Üstte üç özet (Aktif kurye · Bugün teslim · Kuryelerde), altında kurye kartları. Karta
// dokununca KURYE SAYFASI açılır (`KuryeDetayEkrani`): düzenleme, yetkiler, nakit ve elindeki
// siparişler oradadır.
//
// YETKİLER İKİ YOLDAN açılır ve karıştırılmamalıdır:
//   • Başlıktaki kalkan düğmesi → BAYİ VARSAYILANI (bütün kuryeler).
//   • Kurye sayfasındaki "Yetkiler" → YALNIZ o kuryenin kişisel ayarı.
//
// KURYE EKLEME YOK (ENVANTER E.1): hesap web panelinde açılır ve bu ekranda açıkça yazar.

import 'package:flutter/material.dart';

import '../../rehber/rehber_hedef.dart';
import '../../rehber/rehber_modeli.dart';
import '../../rehber/rehber_sahne.dart';

import '../../data/app_database.dart';
import '../../repo/team.dart';
import '../../sync/yenileme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/ozet_kutusu.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'isletme_atomlari.dart';
import 'kurye_detay_ekrani.dart';
import 'kurye_karti.dart';
import 'kurye_ozeti.dart';
import 'kurye_yetkileri_ekrani.dart';

// Form yüzeyi yeniden dışa aktarılır: `kuryeFormHatalari` ve kaydetme dikişleri bu kapıdan
// çağrılıyor (`isletme_kurallari_test.dart`).
export 'kurye_formu.dart';

class KuryelerEkrani extends StatefulWidget {
  const KuryelerEkrani({
    super.key,
    required this.db,
    this.writable = true,
    required this.rol,
    required this.yetki,
    this.kullaniciId,
    this.onHarita,
  });

  final AppDatabase db;

  /// Abonelik salt-okunur kipinde false — liste okunur, düzenlenemez.
  final bool writable;

  /// Oturumdaki rol; kurye bu ekranı göremez (K2).
  final String? rol;

  /// Kurye sayfasındaki para eylemlerinin ve raporun kapısı.
  final RolYetkileri yetki;

  /// Oturumdaki kullanıcı: kuryeden alınan ara tahsilatın alıcısı.
  final String? kullaniciId;

  /// Kurye sayfasındaki "Haritada"; null ise düğme çizilmez.
  final VoidCallback? onHarita;

  @override
  State<KuryelerEkrani> createState() => _KuryelerEkraniState();
}

class _KuryelerEkraniState extends State<KuryelerEkrani> {
  late final Stream<KuryeListesi> _akis = watchKuryeListesi(widget.db);
  late final Stream<String?> _firmaKodu =
      widget.db.select(widget.db.syncMeta).watchSingleOrNull().map((m) => m?.tenantCode);
  late Future<Map<String, String>> _sonGorulme = kuryeSonGorulmeleri(widget.db);

  void _varsayilanYetkiler() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) =>
          KuryeYetkileriEkrani(db: widget.db, writable: widget.writable, rol: widget.rol),
    ));
  }

  void _kuryeAc(KuryeOzeti k) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => KuryeDetayEkrani(
        db: widget.db,
        kuryeId: k.kurye.id,
        writable: widget.writable,
        rol: widget.rol,
        yetki: widget.yetki,
        kullaniciId: widget.kullaniciId,
        onHarita: widget.onHarita,
      ),
    ));
  }

  Future<void> _yenile() async {
    setState(() => _sonGorulme = kuryeSonGorulmeleri(widget.db));
    await yenile();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return YoneticiKapisi(
      rol: widget.rol,
      baslik: 'Kuryeler',
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: StreamBuilder<KuryeListesi>(
            stream: _akis,
            builder: (context, snap) {
              final liste = snap.data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SipUst(
                    baslik: 'Kuryeler',
                    alt: liste == null
                        ? null
                        : '${liste.kuryeler.length} kayıtlı, ${liste.aktifSayi} aktif',
                    onGeri: () => Navigator.of(context).maybePop(),
                    sag: [
                      RehberHedef(
                        id: 'kurye.varsayilan',
                        child: SipIkonButon(
                          ikon: 'ShieldUser',
                          etiket: 'Kurye yetkileri',
                          onTap: _varsayilanYetkiler,
                        ),
                      ),
                      const RehberYardimDugmesi(yuzey: RehberYuzey.kuryeler),
                    ],
                  ),
                  Expanded(
                    child: liste == null
                        ? const SipGovde(children: [SipIskelet(adet: 3)])
                        : FutureBuilder<Map<String, String>>(
                            future: _sonGorulme,
                            builder: (context, gorulme) => StreamBuilder<String?>(
                              stream: _firmaKodu,
                              builder: (context, kod) => _Govde(
                                liste: liste,
                                sonGorulme: gorulme.data ?? const {},
                                firmaKodu: kod.data,
                                onYenile: _yenile,
                                onKurye: _kuryeAc,
                              ),
                            ),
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
}

class _Govde extends StatelessWidget {
  const _Govde({
    required this.liste,
    required this.sonGorulme,
    required this.firmaKodu,
    required this.onYenile,
    required this.onKurye,
  });

  final KuryeListesi liste;
  final Map<String, String> sonGorulme;
  final String? firmaKodu;
  final Future<void> Function() onYenile;
  final ValueChanged<KuryeOzeti> onKurye;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final kod = firmaKodu == null || firmaKodu!.isEmpty ? '' : ', firma kodu $firmaKodu';
    return SipGovde(
      onYenile: onYenile,
      children: [
        Row(
          children: [
            SipOzetKutusu(
              etiket: 'Aktif kurye',
              deger: '${liste.aktifSayi}',
              alt: '${liste.sahadaSayi} sahada',
              tur: OzetKutuTuru.koyu,
            ),
            const SizedBox(width: 8),
            SipOzetKutusu(
              etiket: 'Bugün teslim',
              deger: '${liste.teslimToplam}',
              alt: '${liste.acikToplam} açık sipariş',
            ),
            const SizedBox(width: 8),
            SipOzetKutusu(
              etiket: 'Kuryelerde',
              deger: sipTutar(liste.kuryelerdeKurus),
              alt: 'nakit',
            ),
          ],
        ),
        for (var i = 0; i < liste.kuryeler.length; i++) ...[
          const SizedBox(height: 12),
          rehberSar(
            i == 0 ? 'kurye.kart' : null,
            KuryeKarti(
              ozet: liste.kuryeler[i],
              sonGorulmeIso: sonGorulme[liste.kuryeler[i].kurye.id],
              onTap: () => onKurye(liste.kuryeler[i]),
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
          child: Text(
            'Yeni kurye hesabı web panelinden açılır. Kuryeler kendi telefonlarında kullanıcı adı '
            've parolayla girer$kod',
            style: SipText.metin(12.5, w: 500, h: 1.45).copyWith(color: t.muted),
          ),
        ),
      ],
    );
  }
}
