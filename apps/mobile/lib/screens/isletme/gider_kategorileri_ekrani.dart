// GİDER KATEGORİLERİ ekranı (saha, 2026-11-05: "Gider kategorilerini uygulama içinden ekleyebilme").
//
// Liste `tenant_settings.expense_categories`te durur ve bayinin bütün cihazlarına iner. Kategori bir
// etikettir: gider sheet'inde dokunuşla açıklamayı doldurur (bkz. `data/gider_kategorileri.dart`).
// Listeden silmek eski giderleri değiştirmez, bu yüzden silme tombstone istemez.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/gider_kategorileri.dart';
import '../../repo/tenant_settings_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'gun_gider_bolumu.dart' show giderIkonu;
import 'isletme_atomlari.dart';

const String giderKategoriSaltOkunurUyarisi =
    'Aboneliğiniz sona erdiği için liste değiştirilemiyor';

class GiderKategorileriEkrani extends StatefulWidget {
  const GiderKategorileriEkrani({
    super.key,
    required this.db,
    required this.writable,
    required this.rol,
  });

  final AppDatabase db;

  /// Abonelik salt-okunur kipinde false; liste okunur, değiştirilemez.
  final bool writable;

  /// Oturumdaki rol; kurye bu ekranı göremez (K2).
  final String? rol;

  @override
  State<GiderKategorileriEkrani> createState() => _GiderKategorileriEkraniState();
}

/// DİLİM 8 (prototip `ExpCatsPage`): ekleme penceresi kalktı, ad üstteki alana yazılıp artıyla
/// eklenir; liste tek beyaz kartta, her satırda kategori ikonu.
class _GiderKategorileriEkraniState extends State<GiderKategorileriEkrani> {
  late final TenantSettingsRepository _repo = TenantSettingsRepository(widget.db);
  late final Stream<GiderKategorileri> _akis = _repo.watchGiderKategorileri();
  final _ad = TextEditingController();
  String? _hata;

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  Future<void> _ekle(GiderKategorileri mevcut) async {
    if (!widget.writable) {
      SipToast.goster(context, giderKategoriSaltOkunurUyarisi);
      return;
    }
    final hata = mevcut.eklemeHatasi(_ad.text);
    if (hata != null) {
      setState(() => _hata = hata);
      return;
    }
    final ad = _ad.text.trim();
    await _repo.giderKategorileriKaydet(mevcut.ile(ad));
    if (!mounted) return;
    _ad.clear();
    SipToast.goster(context, 'Kategori eklendi');
  }

  Future<void> _sil(GiderKategorileri mevcut, String ad) async {
    if (!widget.writable) {
      SipToast.goster(context, giderKategoriSaltOkunurUyarisi);
      return;
    }
    if (!mevcut.silinebilir) {
      SipToast.goster(context, 'Listede en az bir kategori kalmalı');
      return;
    }
    final onay = await sipOnay(
      context,
      baslik: 'Kategori silinsin mi?',
      mesaj: '"$ad" listeden kalkacak, eski giderler değişmez',
      onayEtiketi: 'Sil',
      tehlike: true,
    );
    if (!onay || !mounted) return;
    await _repo.giderKategorileriKaydet(mevcut.haric(ad));
    if (mounted) SipToast.goster(context, 'Kategori silindi');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return YoneticiKapisi(
      rol: widget.rol,
      baslik: 'Gider kategorileri',
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: StreamBuilder<GiderKategorileri>(
            stream: _akis,
            builder: (context, snap) {
              final kategoriler = snap.data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SipUst(
                    baslik: 'Gider kategorileri',
                    onGeri: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: SipGovde(
                      children: kategoriler == null
                          ? const [SipIskelet(adet: 3)]
                          : [
                              const SizedBox(height: SipSpace.sm),
                              Row(children: [
                                Expanded(
                                  child: SipInput(
                                    controller: _ad,
                                    ipucu: 'Örn. Kırtasiye',
                                    hata: _hata != null,
                                    onChanged: (_) {
                                      if (_hata != null) setState(() => _hata = null);
                                    },
                                    onSubmitted: (_) => _ekle(kategoriler),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SipIkonButon(
                                  ikon: SipIcons.plus,
                                  tur: SipYuvarlakTur.murekkep,
                                  cap: 48,
                                  etiket: 'Kategori ekle',
                                  onTap: () => _ekle(kategoriler),
                                ),
                              ]),
                              if (_hata != null) AlanNotu(_hata!),
                              const SizedBox(height: 16),
                              AyarKarti(satirlar: [
                                for (final ad in kategoriler.adlar)
                                  _Satir(ad: ad, onSil: () => _sil(kategoriler, ad)),
                              ]),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
                                child: Text(
                                  'Kaldırılan kategorideki eski giderler kaybolmaz, adıyla kalır',
                                  style: SipText.metin(12.5, w: 500).copyWith(color: t.muted),
                                ),
                              ),
                            ],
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

class _Satir extends StatelessWidget {
  const _Satir({required this.ad, required this.onSil});

  final String ad;
  final VoidCallback onSil;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      child: Row(
        children: [
          SipIkonKutu(
              ikon: giderIkonu(ad), cap: 40, ikonBoyut: 17, zemin: t.ton2, renk: t.ink, radius: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              ad,
              style: SipText.metin(14.5, w: 700).copyWith(color: t.ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SipIkonButon(
            ikon: SipIcons.trash,
            cap: 38,
            ikonBoyut: 16,
            renk: t.muted,
            zemin: Colors.transparent,
            etiket: '$ad kategorisini sil',
            onTap: onSil,
          ),
        ],
      ),
    );
  }
}
