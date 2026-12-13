// BORÇLULAR — ana ekrandaki bento kutusunun açtığı liste (prototip DebtorsPage).
//
// NEDEN VAR (kullanıcı kararı 2026-07-29): bayinin "Borçlular" rakamına dokunma sebebi tektir:
// "kim borçlu, ne kadar, ne zamandan beri". Sayfa yalnız bakiyesi borçta olan müşterileri
// gösterir. Üstte koyu özet (toplam alacak, borç yaşı dağılımı, toplu hatırlatma), altında arama,
// sıralama ve kartlar.
//
// BU DOSYA YALNIZ KABUK: akışların bağlanması, arama/sıralama, özet. Sayıların kuralı
// `borclular_verisi.dart`ta (widget kurmadan test edilir), tek müşterinin kartı
// `borclu_karti.dart`ta, toplu hatırlatma `toplu_hatirlatma.dart`ta.
//
// İKİ SAYI AYRI DURUR ve toplanmaz: müşterinin DEFTER bakiyesi ile siparişlerden kalanların
// toplamı eşit olmak ZORUNDA DEĞİLDİR (gerekçe `borclular_verisi.dart` başlığında).

import 'package:flutter/material.dart';

import '../../data/ad_anahtari.dart';
import '../../data/app_database.dart';
import '../../rehber/rehber_hedef.dart';
import '../../rehber/rehber_modeli.dart';
import '../../rehber/rehber_sahne.dart';
import '../../sync/yenileme.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../orders/order_queries.dart' show watchBirincilTelefonlar, watchSiparisTahsilatlari;
import '../../repo/team.dart';
import 'borclu_karti.dart';
import 'borclular_verisi.dart';
import 'hatirlatma_izi.dart';
import 'toplu_hatirlatma.dart';

// Veri katmanı yeniden dışa aktarılır: `borclular_ekrani.dart`ı içe alan mevcut yollar
// (`home_shell.dart`, `ui_borclular_test.dart`) saf kuralları aynı kapıdan görmeye devam eder.
export 'borclular_verisi.dart';

class BorclularEkrani extends StatelessWidget {
  const BorclularEkrani({
    super.key,
    required this.db,
    required this.writable,
    required this.yetki,
    this.canAssign = false,
    this.iz,
  });

  final AppDatabase db;
  final bool writable;

  /// Rol bazlı yetki (K2) — ZORUNLU (2026-08-13, bkz. `CustomerDetailScreen.yetki`).
  final RolYetkileri yetki;

  /// Eski çağıranlarla uyum için durur; kart artık sipariş detayı açmaz.
  final bool canAssign;

  /// Hatırlatma izi; verilmezse uygulamanınki (testler bellek izi verir).
  final HatirlatmaIzi? iz;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SipUst(
              baslik: 'Borçlular',
              onGeri: () => Navigator.of(context).maybePop(),
              sag: const [RehberYardimDugmesi(yuzey: RehberYuzey.borclular)],
            ),
            Expanded(
              child: StreamBuilder<List<Customer>>(
                stream: watchBorcluMusteriler(db),
                builder: (context, snap) {
                  final musteriler = snap.data;
                  if (musteriler == null) return const SipIskelet(adet: 4);
                  if (musteriler.isEmpty) return const _BorcluYok();
                  return _Liste(
                    db: db,
                    musteriler: musteriler,
                    writable: writable,
                    yetki: yetki,
                    iz: iz ?? hatirlatmaIzi,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BorcluYok extends StatelessWidget {
  const _BorcluYok();

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return ListView(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 0, SipSpace.govde, 48),
      children: [
        SipKart(
          radius: const BorderRadius.all(Radius.circular(30)),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: t.ok.withValues(alpha: .12),
                  borderRadius: SipRadius.br3,
                ),
                child: SipIcon('CircleCheck', boyut: 28, renk: t.ok),
              ),
              const SizedBox(height: 12),
              Text('Borçlu yok', style: SipText.metin(19, w: 800).copyWith(color: t.ink)),
              const SizedBox(height: 12),
              Text(
                'Bütün müşterilerin hesabı kapalı, tüm hesaplar temiz',
                textAlign: TextAlign.center,
                style: SipText.metin(14, w: 500).copyWith(color: t.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Sıralama seçenekleri — prototipin sırası.
enum _Sira { tutar, eski, ad }

class _Liste extends StatefulWidget {
  const _Liste({
    required this.db,
    required this.musteriler,
    required this.writable,
    required this.yetki,
    required this.iz,
  });

  final AppDatabase db;
  final List<Customer> musteriler;
  final bool writable;
  final RolYetkileri yetki;
  final HatirlatmaIzi iz;

  @override
  State<_Liste> createState() => _ListeState();
}

class _ListeState extends State<_Liste> {
  final TextEditingController _arama = TextEditingController();
  _Sira _sira = _Sira.tutar;

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  List<String> get _idler => [for (final c in widget.musteriler) c.id];

  /// Ad (Türkçe katlanmış) ya da telefon rakamlarıyla eşleşir.
  bool _eslesir(BorcluMusteri b, String? telefon) {
    final q = _arama.text.trim();
    if (q.isEmpty) return true;
    if (b.musteri.nameFolded.contains(adAnahtari(q))) return true;
    final rakam = q.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^0+'), '');
    return rakam.isNotEmpty && (telefon ?? '').replaceAll(RegExp(r'\D'), '').contains(rakam);
  }

  List<BorcluMusteri> _sirala(List<BorcluMusteri> liste) => [...liste]..sort(switch (_sira) {
      _Sira.tutar => (a, b) => b.borcKurus.compareTo(a.borcKurus),
      _Sira.eski => (a, b) => b.ozet.yasGun.compareTo(a.ozet.yasGun),
      _Sira.ad => (a, b) => a.musteri.nameFolded.compareTo(b.musteri.nameFolded),
    });

  @override
  Widget build(BuildContext context) {
    final db = widget.db;
    // Akışlar borçlu kümesine göre daraltılır; küme değişince yeniden abone olunur.
    return StreamBuilder<List<Order>>(
      stream: watchBorcluSiparisleri(db, _idler),
      initialData: const [],
      builder: (context, siparisSnap) => StreamBuilder<Map<String, int>>(
        stream: watchSiparisTahsilatlari(db),
        initialData: const {},
        builder: (context, tahsilatSnap) => StreamBuilder<Map<String, List<LedgerEntry>>>(
          stream: watchBorcluDefteri(db, _idler),
          initialData: const {},
          builder: (context, defterSnap) => StreamBuilder<Map<String, String>>(
            // Hatırlatma müşterinin BİRİNCİL telefonuna gider.
            stream: watchBirincilTelefonlar(db),
            initialData: const {},
            builder: (context, telefonSnap) => StreamBuilder<TenantSetting?>(
              // IBAN + işletme adı mesajın içine girer; Ayarlar'da düzenlenince ANINDA doğru
              // metin kurulmalı (tek atış okuma bayat kalırdı).
              stream: watchIsletmeProfili(db),
              builder: (context, ayarSnap) => ListenableBuilder(
                listenable: widget.iz,
                builder: (context, _) => _govde(
                  context,
                  borcluListesiKur(
                    widget.musteriler,
                    siparisSnap.data ?? const [],
                    tahsilatSnap.data ?? const {},
                    defter: defterSnap.data ?? const {},
                  ),
                  telefonSnap.data ?? const {},
                  ayarSnap.data,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _govde(
    BuildContext context,
    List<BorcluMusteri> hepsi,
    Map<String, String> telefonlar,
    TenantSetting? ayar,
  ) {
    final t = context.sip;
    final liste = _sirala([
      for (final b in hepsi)
        if (_eslesir(b, telefonlar[b.musteri.id])) b,
    ]);
    return RefreshIndicator(
      onRefresh: yenile,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(SipSpace.govde, 0, SipSpace.govde, 48),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _OzetKarti(
            borclular: hepsi,
            onToplu: widget.yetki.borcHatirlatma
                ? () => topluHatirlatmaAc(
                      context,
                      db: widget.db,
                      borclular: hepsi,
                      telefonlar: telefonlar,
                      ayar: ayar,
                      iz: widget.iz,
                    )
                : null,
          ),
          const SizedBox(height: 16),
          SipArama(
            controller: _arama,
            ipucu: 'Borçlu ara',
            onChanged: (_) => setState(() {}),
            onTemizle: () => setState(_arama.clear),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text('${liste.length} borçlu',
                      style: SipText.tutar(13, w: 600).copyWith(color: t.muted)),
                ),
                SipSiraSecici(
                  secenekler: const ['En yüksek', 'En eski', 'A–Z'],
                  secili: _sira.index,
                  onSec: (i) => setState(() => _sira = _Sira.values[i]),
                ),
              ],
            ),
          ),
          for (final (i, b) in liste.indexed) ...[
            const SizedBox(height: 16),
            rehberSar(
              i == 0 ? 'borclu.kart' : null,
              BorcluKarti(
                db: widget.db,
                veri: b,
                writable: widget.writable,
                yetki: widget.yetki,
                telefon: telefonlar[b.musteri.id],
                iz: widget.iz,
              ),
            ),
          ],
          if (liste.isEmpty) ...[
            const SizedBox(height: 16),
            const SipKart(
              radius: SipRadius.br26,
              child: SipBosDurum(
                ikon: 'SearchX',
                baslik: 'Eşleşen borçlu yok',
                aciklama: 'Aramayı değiştirin',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Koyu özet: toplam alacak · kaç müşteride · toplu hatırlat · borç yaşı dağılımı.
class _OzetKarti extends StatelessWidget {
  const _OzetKarti({required this.borclular, required this.onToplu});

  final List<BorcluMusteri> borclular;
  final VoidCallback? onToplu;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final toplam = borclular.fold<int>(0, (s, b) => s + b.borcKurus);
    int dilim(bool Function(int yas) f) =>
        borclular.where((b) => f(b.ozet.yasGun)).fold<int>(0, (s, b) => s + b.borcKurus);
    final dilimler = [
      ('0–7 gün', dilim((y) => y <= 7), Colors.white.withValues(alpha: .7)),
      ('8–30 gün', dilim((y) => y > 7 && y <= 30), t.butter),
      ('30+ gün', dilim((y) => y > 30), t.danger),
    ];
    final soluk = Colors.white.withValues(alpha: .55);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: t.hero,
        borderRadius: const BorderRadius.all(Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Toplam alacak', style: SipText.metin(13, w: 600).copyWith(color: soluk)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        sipPara(toplam),
                        style: SipText.tutar(36, w: 800)
                            .copyWith(color: Colors.white, letterSpacing: -1.4, height: 1.25),
                      ),
                    ),
                    Text('${borclular.length} müşteride',
                        style: SipText.tutar(12.5, w: 600).copyWith(color: soluk)),
                  ],
                ),
              ),
              if (onToplu != null) ...[
                const SizedBox(width: 12),
                SipButon(
                  etiket: 'Toplu hatırlat',
                  ikon: 'MessageCircle',
                  tur: SipButonTuru.butter,
                  yukseklik: 44,
                  genisle: false,
                  onTap: onToplu,
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: SipRadius.brHap,
            child: SizedBox(
              height: 10,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 3,
                children: [
                  for (final (_, v, renk) in dilimler)
                    if (v > 0)
                      Expanded(
                        flex: (v * 1000 ~/ (toplam == 0 ? 1 : toplam)).clamp(1, 1000),
                        child: ColoredBox(color: renk),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final (ad, v, renk) in dilimler)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: renk, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text('$ad ${sipPara(v)}',
                        style: SipText.tutar(12, w: 600)
                            .copyWith(color: Colors.white.withValues(alpha: .7))),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
