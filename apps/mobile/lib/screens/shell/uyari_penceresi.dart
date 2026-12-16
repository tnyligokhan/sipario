// UYARI PENCERESİ — prototip `AlertSheet`. Kapsüle (`uyari_kapsulu.dart`) dokununca açılır.
//
// Başlık, gövde, eşitleme satırları ve karantinadaki son kayıtlar; altta "Şimdi dene" (senkronu
// tetikler) ya da oturum kapandıysa "Hesaba git". Abonelik penceresinde eylem YOKTUR (ENVANTER E.1).

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'uyari_kapsulu.dart';

/// Uyarı penceresi. [onSimdiDene] senkronu tetikler ve başarıyı döndürür; [onGiris] oturum
/// kapandığında Hesap sayfasını açar.
Future<void> uyariPenceresiAc(
  BuildContext context, {
  required Uyari uyari,
  required AppDatabase db,
  Future<bool> Function()? onSimdiDene,
  VoidCallback? onGiris,
}) {
  return sipSheet<void>(
    context,
    govde: (ctx) => _Govde(uyari: uyari, db: db),
    altBolum: (ctx) => _Alt(uyari: uyari, onSimdiDene: onSimdiDene, onGiris: onGiris),
  );
}

class _Govde extends StatelessWidget {
  const _Govde({required this.uyari, required this.db});

  final Uyari uyari;
  final AppDatabase db;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final tur = uyari.tur;
    final eslesme = tur == UyariTuru.cevrimdisi ||
        tur == UyariTuru.sunucu ||
        tur == UyariTuru.bekleyen ||
        tur == UyariTuru.hata;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: uyari.koyu ? t.ink : (uyari.kirmizi ? t.danger : t.butter),
            borderRadius: SipRadius.br3,
          ),
          child: SipIcon(uyari.ikon,
              boyut: 28,
              kalinlik: 2.1,
              renk: uyari.koyu ? t.butter : (uyari.kirmizi ? t.durumInk : t.butterInk)),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Column(
            children: [
              Text(uyari.baslik,
                  textAlign: TextAlign.center,
                  style: SipText.metin(21, w: 800, h: 1.2).copyWith(color: t.ink)),
              const SizedBox(height: 8),
              Text(uyari.govde,
                  textAlign: TextAlign.center,
                  style: SipText.metin(14, h: 1.55).copyWith(color: t.muted)),
            ],
          ),
        ),
        if (eslesme) ...[
          const SizedBox(height: 20),
          _Satirlar(satirlar: [
            (
              'Son eşitleme',
              Text(
                uyari.sonBasarili == null
                    ? 'Henüz yok'
                    : '${uyariTarihi(uyari.sonBasarili!.toLocal())} ${uyariSaati(uyari.sonBasarili!.toLocal())}',
                style: SipText.tutar(14).copyWith(color: t.ink),
              ),
            ),
            (
              'Telefonda bekleyen',
              StreamBuilder<int>(
                stream: db.watchBekleyenSayisi(),
                builder: (_, s) => Text('${s.data ?? 0} kayıt',
                    style: SipText.tutar(14).copyWith(color: t.ink)),
              ),
            ),
          ]),
        ],
        if ((tur == UyariTuru.lutuf || tur == UyariTuru.abonelik) && uyari.bitis != null) ...[
          const SizedBox(height: 20),
          _Satirlar(satirlar: [
            (
              'Bitiş',
              Text(uyariTarihi(uyari.bitis!.toLocal()),
                  style: SipText.tutar(14).copyWith(color: t.ink)),
            ),
          ]),
        ],
        if (tur == UyariTuru.karantina) ...[
          const SizedBox(height: 20),
          _KarantinaKayitlari(db: db),
        ],
      ],
    );
  }
}

/// Kâğıt zeminli satır grubu: solda etiket, sağda değer.
class _Satirlar extends StatelessWidget {
  const _Satirlar({required this.satirlar});

  final List<(String, Widget)> satirlar;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Container(
      decoration: BoxDecoration(color: t.bg, borderRadius: SipRadius.br20),
      child: Column(
        children: [
          for (final (i, (etiket, deger)) in satirlar.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            SizedBox(
              height: 48,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(etiket,
                          style: SipText.metin(13.5).copyWith(color: t.muted)),
                    ),
                    deger,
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

/// Karantinadaki son kayıtlar: türü ve zamanı. Kayıt telefonda durur, silinmez.
class _KarantinaKayitlari extends StatelessWidget {
  const _KarantinaKayitlari({required this.db});

  final AppDatabase db;

  static String turAdi(String t) => switch (t) {
        'order' => 'Sipariş',
        'ledger' => 'Hesap hareketi',
        'customer' || 'customer_phone' || 'customer_address' => 'Müşteri',
        'product' => 'Ürün',
        'cash_handover' => 'Kasa devri',
        'day_closing' => 'Gün kapanışı',
        'expense' => 'Gider',
        'call_log' => 'Çağrı kaydı',
        'exempt_number' => 'Muaf numara',
        _ => 'Kayıt',
      };

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final sorgu = (db.select(db.outbox)
          ..where((o) => o.status.equals('rejected'))
          ..orderBy([(o) => OrderingTerm.desc(o.id)])
          ..limit(5))
        .watch();
    return StreamBuilder<List<OutboxData>>(
      stream: sorgu,
      builder: (_, s) {
        final kayitlar = s.data ?? const <OutboxData>[];
        if (kayitlar.isEmpty) return const SizedBox.shrink();
        return Column(
          children: [
            for (final k in kayitlar)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: t.bg, borderRadius: SipRadius.br20),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: t.surface, shape: BoxShape.circle),
                      child: SipIcon(SipIcons.receipt, boyut: 18, renk: t.ink),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(turAdi(k.entityType),
                              style: SipText.metin(14.5, w: 700).copyWith(color: t.ink)),
                          Text(
                            _zaman(k.occurredAt),
                            style: SipText.metin(12.5, w: 600).copyWith(color: t.danger),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  static String _zaman(String iso) {
    final d = DateTime.tryParse(iso)?.toLocal();
    if (d == null) return 'Gönderilemedi';
    return '${uyariTarihi(d)} ${uyariSaati(d)} · gönderilemedi';
  }
}

class _Alt extends StatefulWidget {
  const _Alt({required this.uyari, this.onSimdiDene, this.onGiris});

  final Uyari uyari;
  final Future<bool> Function()? onSimdiDene;
  final VoidCallback? onGiris;

  @override
  State<_Alt> createState() => _AltState();
}

class _AltState extends State<_Alt> {
  bool _deniyor = false;

  Future<void> _dene() async {
    setState(() => _deniyor = true);
    final ok = await widget.onSimdiDene!();
    if (!mounted) return;
    setState(() => _deniyor = false);
    final nav = Navigator.of(context);
    SipToast.goster(
      context,
      ok ? 'Bağlantı kuruldu, kayıtlar gönderildi' : 'Bağlantı kurulamadı, sonra yeniden denenecek',
      ikon: ok ? 'Cloud' : 'CloudOff',
      hata: !ok,
      ustte: true,
    );
    if (ok) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.uyari;
    final kapat = SipMetinDugmesi(
      etiket: u.kalici ? 'Şimdilik kapat' : 'Sonra',
      onTap: () => Navigator.of(context).pop(),
    );
    final Widget? birincil = switch (u.tur) {
      UyariTuru.oturum when widget.onGiris != null => SipButon(
          etiket: 'Hesaba git',
          ikon: 'LogIn',
          yukseklik: SipButonBoy.buyuk,
          onTap: () {
            Navigator.of(context).pop();
            widget.onGiris!();
          },
        ),
      _ when u.denenir && widget.onSimdiDene != null => SipButon(
          etiket: 'Şimdi dene',
          ikon: 'RefreshCw',
          yukseklik: SipButonBoy.buyuk,
          yukleniyor: _deniyor,
          onTap: _deniyor ? null : _dene,
        ),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (birincil != null) ...[birincil, const SizedBox(height: 6)],
        kapat,
      ],
    );
  }
}

/// Zeminsiz metin düğmesi ("Sonra", "Şimdilik kapat").
class SipMetinDugmesi extends StatelessWidget {
  const SipMetinDugmesi({super.key, required this.etiket, required this.onTap});

  final String etiket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: Colors.transparent,
      basiliZemin: t.surface2,
      radius: SipRadius.brHap,
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Center(
        child: Text(etiket, style: SipText.metin(13.5, w: 700).copyWith(color: t.muted)),
      ),
    );
  }
}
