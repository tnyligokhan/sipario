// BUGÜN EKRANININ PARÇALARI — prototip `HomeScreen` ve `DeliveryCard`.
//
// Buradaki widget'lar ekranın DURUMUNU okumaz: kendilerine verilen değeri çizerler. Akış
// abonelikleri ve geri çağrımlar ana dosyada (`ana_ekran.dart`).

part of 'ana_ekran.dart';

/// Üst satır: tarih · bulut · zil · baş harfli menü; altında "Merhaba, {ad}".
///
/// Kurye kabuğu da aynı satırı kullanır (prototip `CourierHome`), zilin yerine harita
/// düğmesiyle ([ikinciDugme]).
class AnaUst extends StatelessWidget {
  const AnaUst({
    super.key,
    required this.ad,
    required this.basHarf,
    required this.senkron,
    required this.onMenu,
    this.okunmamis = 0,
    this.onBildirimler,
    this.onSenkron,
    this.ikinciDugme,
  });

  final String ad;
  final String basHarf;
  final int okunmamis;
  final SenkronGorunumu senkron;
  final VoidCallback? onBildirimler;
  final VoidCallback onMenu;
  final VoidCallback? onSenkron;

  /// Zilin yerine çizilecek düğme; verilmezse zil.
  final Widget? ikinciDugme;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final nokta = switch (senkron) {
      SenkronGorunumu.cevrimdisi => t.danger,
      SenkronGorunumu.bekliyor => t.butter,
      SenkronGorunumu.gonderildi => t.ok,
    };
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SipSpace.govde,
        MediaQuery.paddingOf(context).top + 8,
        SipSpace.govde,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AnaEkran.tarih(DateTime.now()),
                  style: SipText.metin(13.5, w: 500).copyWith(color: t.muted),
                ),
              ),
              RehberHedef(
                id: 'ana.senkron',
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SipIkonButon(
                      ikon: senkron == SenkronGorunumu.cevrimdisi
                          ? 'CloudOff'
                          : (senkron == SenkronGorunumu.bekliyor ? 'RefreshCw' : 'Cloud'),
                      etiket: 'Senkron durumu',
                      renk: senkron == SenkronGorunumu.cevrimdisi ? t.danger : null,
                      onTap: onSenkron,
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IgnorePointer(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: nokta,
                            shape: BoxShape.circle,
                            border: Border.all(color: t.surface, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ikinciDugme ??
                  RehberHedef(
                    id: 'ana.zil',
                    child: SipIkonButon(
                      ikon: 'Bell',
                      etiket: 'Bildirimler',
                      rozet: okunmamis > 0 ? '$okunmamis' : null,
                      onTap: onBildirimler,
                    ),
                  ),
              const SizedBox(width: 10),
              RehberHedef(
                id: 'ana.menu',
                child: Semantics(
                  container: true,
                  button: true,
                  label: 'Menü',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onMenu,
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: t.hero, shape: BoxShape.circle),
                      // Baş harfler okunmaz: düğmenin adı "Menü"dür.
                      child: ExcludeSemantics(
                        child: Text(
                          basHarf,
                          style: SipText.metin(13, w: 800).copyWith(color: t.butter),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Merhaba, $ad',
            style: SipText.metin(
              28,
              w: 800,
              h: 1.2,
            ).copyWith(color: t.ink, letterSpacing: 28 * -0.035),
          ),
        ],
      ),
    );
  }
}

/// Aramanın açılır sonuç kartı: en çok dört müşteri ("Sipariş"), sonuç yoksa yeni müşteriyle sipariş.
/// Müşteri satırında baş harf dairesi YOK (kullanıcı tercihi).
class _AramaSonuclari extends StatelessWidget {
  const _AramaSonuclari({
    required this.akis,
    required this.sorgu,
    required this.onMusteri,
    required this.onYeni,
  });

  final Stream<List<CustomerRow>> akis;
  final String sorgu;
  final ValueChanged<String> onMusteri;
  final VoidCallback onYeni;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 8, SipSpace.govde, 0),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: t.koyu ? null : SipGolge.lift,
        ),
        child: StreamBuilder<List<CustomerRow>>(
          stream: akis,
          builder: (context, snap) {
            final liste = snap.data ?? const <CustomerRow>[];
            if (snap.hasData && liste.isEmpty) {
              return SipDokun(
                onTap: onYeni,
                radius: SipRadius.br20,
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: t.butter, shape: BoxShape.circle),
                      child: SipIcon('UserPlus', boyut: 18, renk: t.butterInk),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '“$sorgu”',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const TextSpan(text: ' kayıtlı değil\n'),
                            TextSpan(
                              text: 'Yeni müşteriyle sipariş aç',
                              style: TextStyle(color: t.muted),
                            ),
                          ],
                        ),
                        style: SipText.metin(14, h: 1.35).copyWith(color: t.ink),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Column(
              children: [
                for (final r in liste)
                  SipDokun(
                    onTap: () => onMusteri(r.customer.id),
                    radius: SipRadius.br20,
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.customer.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SipText.metin(15, w: 700).copyWith(color: t.ink),
                              ),
                              Text(
                                [
                                  if (r.customer.code != null) '#${r.customer.code}',
                                  if (r.phone != null) sipTelefon(r.phone!),
                                ].join(' · '),
                                style: SipText.tutar(12.5, w: 500).copyWith(color: t.muted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: t.hero, borderRadius: SipRadius.brHap),
                          child: Text(
                            'Sipariş',
                            style: SipText.metin(12.5, w: 600).copyWith(color: SipTokens.onHero),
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
    );
  }
}

class _GunKapandi extends StatelessWidget {
  const _GunKapandi({required this.saat});

  final String saat;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 20, SipSpace.govde, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(color: t.ton, borderRadius: SipRadius.br24),
        child: Row(
          children: [
            SipIcon('Lock', boyut: 18, renk: t.ink),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Gün $saat'de kapandı, yeni kayıtlar yarına yazılır",
                style: SipText.metin(13.5, w: 600).copyWith(color: t.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CevapsizSatiri extends StatelessWidget {
  const _CevapsizSatiri({required this.sayi, required this.onTap});

  final int sayi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: t.danger.withValues(alpha: 0.10),
      basiliZemin: t.danger.withValues(alpha: 0.16),
      radius: SipRadius.brHap,
      olcekle: true,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            SipIcon('PhoneMissed', boyut: 16, renk: t.danger),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$sayi cevapsız arama geri aranmayı bekliyor',
                style: SipText.metin(13, w: 700).copyWith(color: t.ink),
              ),
            ),
            SipIcon('ChevronRight', boyut: 15, renk: t.faint),
          ],
        ),
      ),
    );
  }
}

/// "Aramalar" başlığı + son arama kartı. Başlıktaki "Tümü" çağrı geçmişini açar (kullanıcı
/// 2026-12-17); prototipte bağlantı yok, başlık Aktif siparişler bölümünün kalıbıyla aynı.
/// "N gider onayınızı bekliyor" (2026-12-17): kuryenin girdiği giderler yöneticinin kararını
/// bekler. Cevapsız arama satırıyla aynı kalıp, tereyağı tonda (iş bekliyor, hata değil).
class _GiderOnaySatiri extends StatelessWidget {
  const _GiderOnaySatiri({required this.sayi, required this.onTap});

  final int sayi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return SipDokun(
      onTap: onTap,
      zemin: t.butter.withValues(alpha: 0.45),
      basiliZemin: t.butter.withValues(alpha: 0.6),
      radius: SipRadius.brHap,
      olcekle: true,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            SipIcon('ReceiptTurkishLira', boyut: 16, renk: t.butterInk),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$sayi gider onayınızı bekliyor',
                style: SipText.metin(13, w: 700).copyWith(color: t.ink),
              ),
            ),
            SipIcon('ChevronRight', boyut: 15, renk: t.faint),
          ],
        ),
      ),
    );
  }
}

class _SonAramaKarti extends StatelessWidget {
  const _SonAramaKarti({required this.arama, required this.onTap, required this.onTumu});

  final AramaKaydi arama;
  final VoidCallback onTap;
  final VoidCallback onTumu;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 28, SipSpace.govde, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SipBolumBaslik('Aramalar', eylem: 'Tümü', onEylem: onTumu, ustBosluk: 0, altBosluk: 14),
          _kart(t),
        ],
      ),
    );
  }

  Widget _kart(SipTokens t) {
    final cevapsiz = arama.tip == AramaTipi.cevapsiz;
    return SipDokun(
        onTap: onTap,
        zemin: t.surface,
        basiliZemin: t.surface,
        radius: SipRadius.brHap,
        olcekle: true,
        golge: t.koyu ? null : SipGolge.soft,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: cevapsiz ? t.dangerSoft : t.ton,
                shape: BoxShape.circle,
              ),
              child: SipIcon(cevapsiz ? 'PhoneMissed' : 'PhoneIncoming', boyut: 20, renk: t.ink),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Son arama · ${arama.saat}',
                    style: SipText.metin(12, w: 500).copyWith(color: t.muted),
                  ),
                  Text(
                    arama.ad ?? sipTelefon(arama.numara),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(15, w: 700).copyWith(color: t.ink),
                  ),
                ],
              ),
            ),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.hero, borderRadius: SipRadius.brHap),
              child: Text(
                'Sipariş aç',
                style: SipText.metin(13, w: 600).copyWith(color: SipTokens.onHero),
              ),
            ),
          ],
        ),
    );
  }
}
