// İLK İNDİRME — prototip `SyncingScreen` (docs/tasarim/sipario-v2.html).
//
// Girişten (ve izin sihirbazından) sonra, bu telefona veri hiç inmemişse (`snapshot_done`
// false) kabuktan önce gösterilir. Çubuk `IndirmeIlerlemesi`ni, kırılım satırları türe göre
// sayaçları okur. Sunucu toplamı bildirmiyorsa (eski sürüm) çubuk belirsiz akar.
//
// BİTİŞ: `sync_meta.snapshot_done` true olunca ekran kendiliğinden kapanır. Yarıda kalırsa
// indirme kaldığı yerden sürer (imleç diskte, `sync_cekme.dart`); ekran bunu söyler ve
// "Yeniden dene" ile senkronu tetikler. "Şimdilik geç" uygulamaya geçer — offline-first: veri
// gelmese de kullanıcı yazmaya başlayabilir, indirme arkada devam eder.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_database.dart';
import '../../sync/indirme_ilerlemesi.dart';
import '../../sync/sync_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'giris_parcalari.dart';

class IlkIndirmeEkrani extends StatefulWidget {
  const IlkIndirmeEkrani({
    super.key,
    required this.db,
    required this.onBitti,
    this.sync,
    this.ilerleme,
  });

  final AppDatabase db;

  /// İndirme bitince ya da "Şimdilik geç" denince.
  final VoidCallback onBitti;

  /// Tur sonuçları (hata) ve "Yeniden dene". null ise (test) hata yolu kapalıdır.
  final SyncService? sync;

  /// Verilmezse uygulamanın tekili.
  final IndirmeIlerlemesi? ilerleme;

  @override
  State<IlkIndirmeEkrani> createState() => _IlkIndirmeEkraniState();
}

class _IlkIndirmeEkraniState extends State<IlkIndirmeEkrani> {
  StreamSubscription<SyncMetaData>? _metaSub;
  StreamSubscription<SyncOutcome>? _durumSub;
  bool _bitti = false;
  bool _hata = false;

  IndirmeIlerlemesi get _ilerleme => widget.ilerleme ?? indirmeIlerlemesi;

  @override
  void initState() {
    super.initState();
    _metaSub = widget.db.watchSyncState().listen((m) {
      if (m.snapshotDone) _bitir();
    });
    _durumSub = widget.sync?.status.listen((o) {
      if (!mounted) return;
      setState(() => _hata = !o.ok);
    });
  }

  void _bitir() {
    if (_bitti || !mounted) return;
    _bitti = true;
    widget.onBitti();
  }

  Future<void> _yenidenDene() async {
    setState(() => _hata = false);
    await widget.sync?.syncNow();
  }

  @override
  void dispose() {
    unawaited(_metaSub?.cancel());
    unawaited(_durumSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SipTheme.sistemCubuklari(t),
      child: Scaffold(
        backgroundColor: t.bg,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _ilerleme,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(alignment: Alignment.centerLeft, child: SipMarka()),
                        const SizedBox(height: 20),
                        Text(
                          'Verileriniz indiriliyor',
                          style: SipText.metin(26, w: 800, h: 1.2)
                              .copyWith(color: t.ink, letterSpacing: -.9),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'İlk açılışta bir kez yapılır. Sonra her şey telefonda durur, internet '
                          'olmasa da çalışır',
                          style: SipText.metin(14.5, h: 1.5).copyWith(color: t.muted),
                        ),
                        const SizedBox(height: 32),
                        _Cubuk(oran: _ilerleme.oran),
                        const SizedBox(height: 20),
                        _Kirilim(ilerleme: _ilerleme),
                        if (_hata) ...[
                          const SizedBox(height: 16),
                          const GirisHataKutusu(
                            'İnternet bağlantısı kurulamadı. Bağlantı gelince indirme kaldığı '
                            'yerden sürer',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_hata)
                        SipButon(
                          etiket: 'Yeniden dene',
                          ikon: 'RefreshCw',
                          yukseklik: SipButonBoy.buyuk,
                          onTap: _yenidenDene,
                        ),
                      SipDokun(
                        onTap: _bitir,
                        zemin: Colors.transparent,
                        basiliZemin: t.surface2,
                        radius: SipRadius.brHap,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Center(
                          child: Text('Şimdilik geç',
                              style: SipText.metin(13.5, w: 700).copyWith(color: t.muted)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// İlerleme çubuğu ve yüzde. Toplam bilinmiyorsa belirsiz çubuk, yüzde yazılmaz.
class _Cubuk extends StatelessWidget {
  const _Cubuk({required this.oran});

  final double? oran;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: SipRadius.brHap,
          child: LinearProgressIndicator(
            value: oran,
            minHeight: 10,
            backgroundColor: t.line,
            valueColor: AlwaysStoppedAnimation(t.ink),
          ),
        ),
        if (oran != null) ...[
          const SizedBox(height: 8),
          Text(
            '%${(oran! * 100).round()}',
            textAlign: TextAlign.end,
            style: SipText.tutar(12.5, w: 700).copyWith(color: t.muted),
          ),
        ],
      ],
    );
  }
}

/// Tür kırılımı: Müşteriler, Ürünler, Siparişler, Defter — inen satır sayısıyla.
class _Kirilim extends StatelessWidget {
  const _Kirilim({required this.ilerleme});

  final IndirmeIlerlemesi ilerleme;

  static const _satirlar = [
    ('Users', 'Müşteriler', 'customer'),
    ('Package', 'Ürünler', 'product'),
    ('ClipboardList', 'Siparişler', 'order'),
    ('NotebookPen', 'Defter', 'ledger_entry'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: SipRadius.br24,
        boxShadow: SipGolge.soft,
      ),
      child: Column(
        children: [
          for (final (i, (ikon, ad, tur)) in _satirlar.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _TurIkonu(ikon: ikon, dolu: ilerleme.turSayisi(tur) > 0),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(ad,
                          style: SipText.metin(14.5, w: 600).copyWith(color: t.ink)),
                    ),
                    Text(
                      sipSayi(ilerleme.turSayisi(tur)),
                      style: SipText.tutar(13, w: 700).copyWith(color: t.muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TurIkonu extends StatelessWidget {
  const _TurIkonu({required this.ikon, required this.dolu});

  final String ikon;
  final bool dolu;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: dolu ? t.ink : t.line, shape: BoxShape.circle),
      child: SipIcon(ikon, boyut: 16, renk: dolu ? t.butter : t.ink),
    );
  }
}
