// KİŞİYE ÖZEL KURYE YETKİLERİ — `KuryeYetkileriEkrani`nin KİŞİ KİPİ gövdesi (prototip
// `PermsPage` kişi kipi, dilim 8, 2026-12-15).
//
// Her satırın anahtarı kuryenin ETKİN değerini gösterir. Dokunuş o kuryeye özel bir karar yazar
// (açık ya da kapalı) ve satır "Özel" rozeti alır; "varsayılana dön" kararı siler, yetki yeniden
// bayi varsayılanından gelir. Satırın altında varsayılanın kendisi yazar: patron neyi
// devraldığını görmeli, yoksa bayi varsayılanı değişince kuryenin yetkisinin neden oynadığını
// anlayamaz.
//
// `false` ezmesi ile "ezme yok" AYRI durumlardır: ilki varsayılan açık olsa bile kapatır.
//
// YAZMA YOLU: `CourierRepository.kuryeIzinEzmeleriKaydet` (users LWW upsert → outbox → sunucu).

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../repo/courier_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../../repo/team.dart';
import 'isletme_atomlari.dart';
import 'kurye_yetki_bolumu.dart';

/// Kişiye özel ezmesi olan kurye kartındaki rozet.
const String kuryeOzelYetkiRozeti = 'Özel yetki';

/// "Hepsini varsayılana döndür" sonrası bildirimi.
const String kuryeYetkiSifirlandiMesaji = 'Yetkiler varsayılana döndürüldü';

class KisiselYetkiGovdesi extends StatefulWidget {
  const KisiselYetkiGovdesi({
    super.key,
    required this.db,
    required this.userId,
    required this.kisaAd,
    this.writable = true,
  });

  final AppDatabase db;
  final String userId;
  final String kisaAd;
  final bool writable;

  @override
  State<KisiselYetkiGovdesi> createState() => _KisiselYetkiGovdesiState();
}

class _KisiselYetkiGovdesiState extends State<KisiselYetkiGovdesi> {
  // İKİ AKIŞ birlikte: bayi varsayılanı (devralınan değeri göstermek için) ve bu kuryenin
  // ezmeleri. Patron başka bir cihazdan varsayılanı değiştirdiğinde satırlar aynı turda tazelenir.
  late final Stream<KuryeIzinleri> _varsayilanAkisi = watchKuryeIzinleri(widget.db);
  late final Stream<KuryeIzinEzmeleri> _ezmeAkisi = watchKuryeEzmeleri(widget.db, widget.userId);

  Future<void> _yaz(KuryeIzinEzmeleri yeni, {String? mesaj}) async {
    if (!widget.writable) {
      SipToast.goster(context, yetkiSaltOkunurUyarisi);
      return;
    }
    await CourierRepository(widget.db).kuryeIzinEzmeleriKaydet(widget.userId, yeni);
    if (mesaj != null && mounted) SipToast.goster(context, mesaj);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<KuryeIzinleri>(
      stream: _varsayilanAkisi,
      initialData: KuryeIzinleri.varsayilan,
      builder: (context, v) => StreamBuilder<KuryeIzinEzmeleri>(
        stream: _ezmeAkisi,
        initialData: KuryeIzinEzmeleri.bos,
        builder: (context, e) => _govde(
          v.data ?? KuryeIzinleri.varsayilan,
          e.data ?? KuryeIzinEzmeleri.bos,
        ),
      ),
    );
  }

  Widget _govde(KuryeIzinleri varsayilan, KuryeIzinEzmeleri ezme) {
    final ad = widget.kisaAd;
    // Etkin (çözülmüş) izinler: "bu kurye bugün ne yapabiliyor" sorusunun cevabı.
    final etkin = kuryeIzinleriCoz(varsayilan, ezme);
    final ozelSayi = kuryeYetkiSatirlari.where((s) => s.ezmeOku(ezme) != null).length;
    final acik = kuryeYetkiSatirlari.where((s) => s.oku(etkin)).length;

    return SipGovde(
      children: [
        YetkiHeroKarti(
          acikSayi: acik,
          toplam: kuryeYetkiSatirlari.length,
          baslik: '$ad yetkileri',
          aciklama: ozelSayi > 0
              ? 'Yalnız $ad için $ozelSayi yetki farklı. Varsayılan bırakılanlar genel ayardan '
                  'gelir'
              : '$ad genel ayarları kullanıyor. Değiştirdiğiniz yetki yalnız ona uygulanır',
        ),
        if (ozelSayi > 0) ...[
          const SizedBox(height: 16),
          _HepsiniDondur(
            onTap: () => _yaz(KuryeIzinEzmeleri.bos, mesaj: kuryeYetkiSifirlandiMesaji),
          ),
        ],
        for (final kat in kuryeYetkiKategorileri().entries) ...[
          const SizedBox(height: 16),
          YetkiKategoriKarti(
            kategoriAdi: kat.key,
            ozet: '${kat.value.where((s) => s.oku(etkin)).length}/${kat.value.length} açık',
            satirlar: [
              for (final s in kat.value)
                YetkiAnahtarSatiri(
                  anahtar: s.anahtar,
                  etiket: s.etiket,
                  aciklama: s.aciklama,
                  acik: s.oku(etkin),
                  ozel: s.ezmeOku(ezme) != null,
                  varsayilan: s.oku(varsayilan),
                  onDegis: (yeni) => _yaz(s.ezmeYaz(ezme, yeni)),
                  onVarsayilanaDon:
                      s.ezmeOku(ezme) == null ? null : () => _yaz(s.ezmeYaz(ezme, null)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _HepsiniDondur extends StatelessWidget {
  const _HepsiniDondur({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: t.butter.withValues(alpha: 0.5),
      basiliZemin: t.butter,
      radius: BorderRadius.circular(20),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SipIcon('Undo2', boyut: 18, renk: t.ink),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hepsini varsayılana döndür',
                    style: SipText.metin(14, w: 700).copyWith(color: t.ink)),
                Text('Kişiye özel ayarlar silinir, tüm yetkiler genel ayardan gelir',
                    style: SipText.metin(12, w: 500).copyWith(color: t.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
