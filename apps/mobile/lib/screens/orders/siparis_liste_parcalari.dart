// Siparişler ekranının küçük parçaları — durum sekmeleri ve özet satırı (prototip `OrdersScreen`).

import 'package:flutter/material.dart';

import '../../theme/components/atoms.dart';
import '../../theme/components/states.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'order_queries.dart' show OrderFilter;

/// Açık / Teslim / İptal sekmeleri, her birinin yanında sayısı. Aramada hiçbiri seçili değildir.
class SiparisDurumSekmeleri extends StatelessWidget {
  const SiparisDurumSekmeleri({
    super.key,
    required this.etiketler,
    required this.sayilar,
    required this.secili,
    required this.onSec,
  });

  final List<String> etiketler;
  final List<int> sayilar;

  /// Seçili sekmenin sırası; aramada -1.
  final int secili;
  final ValueChanged<int> onSec;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      container: true,
      label: 'Sipariş durumu',
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: t.ink.withValues(alpha: 0.06),
          borderRadius: SipRadius.brHap,
        ),
        child: Row(
          children: [
            for (var i = 0; i < etiketler.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == secili,
                  child: SipDokun(
                    onTap: () => onSec(i),
                    zemin: i == secili ? t.hero : Colors.transparent,
                    radius: SipRadius.brHap,
                    child: SizedBox(
                      height: 44,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            etiketler[i],
                            style: SipText.metin(
                              13.5,
                              w: 700,
                            ).copyWith(color: i == secili ? Colors.white : t.muted),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${sayilar[i]}',
                            style: SipText.tutar(
                              12,
                              w: 800,
                            ).copyWith(color: i == secili ? t.butter : t.faint),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "6 açık  1 gecikmede ............ ₺2.900" — listenin üstündeki özet.
class SiparisOzetSatiri extends StatelessWidget {
  const SiparisOzetSatiri({
    super.key,
    required this.metin,
    required this.toplamKurus,
    this.gecikmede = 0,
    this.onSirala,
  });

  final String metin;
  final int toplamKurus;
  final int gecikmede;

  /// Gruplanmamış açık listede birden çok sipariş varken sırala düğmesi.
  final VoidCallback? onSirala;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final stil = SipText.tutar(13, w: 600).copyWith(color: t.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Text(metin, style: stil),
          if (gecikmede > 0) ...[
            const SizedBox(width: 12),
            Text('$gecikmede gecikmede', style: stil.copyWith(color: t.danger)),
          ],
          const Spacer(),
          if (onSirala != null) ...[
            SipIkonButon(
              ikon: 'ArrowUpDown',
              cap: 32,
              ikonBoyut: 15,
              tur: SipYuvarlakTur.hayalet,
              etiket: 'Sırayı elle düzenle',
              onTap: onSirala,
            ),
            const SizedBox(width: 8),
          ],
          Text(
            sipPara(toplamKurus),
            style: stil.copyWith(color: t.ink, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Tembel listenin bir satırının TARİFİ: [kur] yalnız satır ekrana girince çağrılır, böylece
/// 500 kartlık açık sekmede ekran dışındaki kartlar hiç kurulmaz. [kart] tur hedefinin ilk
/// bloğunu ayırmak içindir (özet + ilk kart).
class ListeParcasi {
  const ListeParcasi(this.kur, {this.kart = false});
  ListeParcasi.hazir(Widget w, {this.kart = false}) : kur = (() => w);

  final Widget Function() kur;
  final bool kart;
}

/// Listenin boş durumu: aramada "eşleşen yok", sekmede sekmeye göre karşılama metni.
class SiparisListesiBos extends StatelessWidget {
  const SiparisListesiBos({
    super.key,
    required this.aranan,
    required this.sekme,
    required this.onTemizle,
  });

  final bool aranan;
  final OrderFilter sekme;
  final VoidCallback onTemizle;

  @override
  Widget build(BuildContext context) {
    final (baslik, aciklama) = aranan
        ? ('Eşleşen sipariş yok', 'İsim, telefon ya da sipariş numarasını kontrol edin')
        : switch (sekme) {
            OrderFilter.acik => (
              'Açık sipariş yok',
              'Yeni sipariş için sarı artı düğmesine dokunun',
            ),
            OrderFilter.teslim => ('Bugün henüz teslim yok', null),
            _ => ('İptal edilen sipariş yok', null),
          };
    return SipKart(
      child: SipBosDurum(
        ikon: aranan ? 'Search' : 'ClipboardList',
        baslik: baslik,
        aciklama: aciklama,
        aksiyon: aranan ? 'Aramayı temizle' : null,
        onAksiyon: aranan ? onTemizle : null,
      ),
    );
  }
}
