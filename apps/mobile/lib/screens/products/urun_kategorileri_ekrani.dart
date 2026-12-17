// ÜRÜN KATEGORİLERİ ekranı (kullanıcı isteği 2026-12-17: "Tanımlamalar menüsünün altına ürün
// kategorisi ekleme alanı"). Gider kategorileri ekranının kalıbı.
//
// Liste `tenant_settings.product_categories`te durur ve bayinin bütün cihazlarına iner. Silinen
// kategorinin ürünleri silinmez, Ürünler sayfasında "Diğer" bölümüne geçer.

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/urun_kategorileri.dart';
import '../../repo/tenant_settings_repository.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../isletme/isletme_atomlari.dart';

const String urunKategoriSaltOkunurUyarisi =
    'Aboneliğiniz sona erdiği için liste değiştirilemiyor';

class UrunKategorileriEkrani extends StatefulWidget {
  const UrunKategorileriEkrani({
    super.key,
    required this.db,
    required this.writable,
    required this.rol,
  });

  final AppDatabase db;

  /// Abonelik salt-okunur kipinde false; liste okunur, değiştirilemez.
  final bool writable;

  /// Oturumdaki rol; kurye bu ekranı göremez.
  final String? rol;

  @override
  State<UrunKategorileriEkrani> createState() => _UrunKategorileriEkraniState();
}

class _UrunKategorileriEkraniState extends State<UrunKategorileriEkrani> {
  late final TenantSettingsRepository _repo = TenantSettingsRepository(widget.db);
  late final Stream<UrunKategorileri> _akis = _repo.watchUrunKategorileri();
  final _ad = TextEditingController();
  String? _hata;

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  Future<void> _ekle(UrunKategorileri mevcut) async {
    if (!widget.writable) {
      SipToast.goster(context, urunKategoriSaltOkunurUyarisi);
      return;
    }
    final hata = mevcut.eklemeHatasi(_ad.text);
    if (hata != null) {
      setState(() => _hata = hata);
      return;
    }
    await _repo.urunKategorileriKaydet(mevcut.ile(_ad.text));
    if (!mounted) return;
    _ad.clear();
    SipToast.goster(context, 'Kategori eklendi');
  }

  Future<void> _sil(UrunKategorileri mevcut, UrunKategorisi k) async {
    if (!widget.writable) {
      SipToast.goster(context, urunKategoriSaltOkunurUyarisi);
      return;
    }
    if (!mevcut.silinebilir) {
      SipToast.goster(context, 'Listede en az bir kategori kalmalı');
      return;
    }
    final onay = await sipOnay(
      context,
      baslik: 'Kategori silinsin mi?',
      mesaj: '"${k.etiket}" listeden kalkacak, ürünleri silinmez ve Diğer bölümünde görünür',
      onayEtiketi: 'Sil',
      tehlike: true,
    );
    if (!onay || !mounted) return;
    await _repo.urunKategorileriKaydet(mevcut.haric(k.kimlik));
    if (mounted) SipToast.goster(context, 'Kategori silindi');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return YoneticiKapisi(
      rol: widget.rol,
      baslik: 'Ürün kategorileri',
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          bottom: false,
          child: StreamBuilder<UrunKategorileri>(
            stream: _akis,
            builder: (context, snap) {
              final kategoriler = snap.data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SipUst(
                    baslik: 'Ürün kategorileri',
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
                                    ipucu: 'Örn. Şarküteri',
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
                                for (final k in kategoriler.liste)
                                  _Satir(kategori: k, onSil: () => _sil(kategoriler, k)),
                              ]),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
                                child: Text(
                                  'Kaldırılan kategorideki ürünler silinmez, Diğer bölümüne geçer',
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
  const _Satir({required this.kategori, required this.onSil});

  final UrunKategorisi kategori;
  final VoidCallback onSil;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      child: Row(
        children: [
          SipIkonKutu(
              ikon: kategori.ikon, cap: 40, ikonBoyut: 17, zemin: t.ton, renk: t.ink, radius: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              kategori.etiket,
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
            etiket: '${kategori.etiket} kategorisini sil',
            onTap: onSil,
          ),
        ],
      ),
    );
  }
}
