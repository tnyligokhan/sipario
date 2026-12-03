// AÇIK SİPARİŞLERİN KURYEYE GÖRE GRUPLARI ve ELLE SIRALAMA — prototip `OrdersScreen` + `ArrangeList`.
//
// Açık sekmede, kuryesi olan bayide liste "Kuryesi yok", "Sizde" ve her aktif kurye diye
// bölünür. Her grubun kendi sırası vardır: grup başlığındaki sırala düğmesi o grubu sürüklenebilir
// listeye çevirir, "Sırayı kaydet" sırayı kalıcı yazar (`orders.sort_index`), "Vazgeç" hiçbir şey
// yazmaz. (Eski ekran her sürüklemede yazıyordu; prototip toplu kaydeder.)

import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'order_queries.dart' show OrderListItem;

enum KuryeGrupTuru { kuryesiz, ben, kurye }

class KuryeGrubu {
  const KuryeGrubu({
    required this.id,
    required this.baslik,
    required this.tur,
    required this.siparisler,
  });

  final String id;
  final String baslik;
  final KuryeGrupTuru tur;
  final List<OrderListItem> siparisler;

  int get toplamKurus => siparisler.fold(0, (s, o) => s + o.order.totalKurus);
}

/// Açık siparişin listedeki sırası: kalıcı sıra (rota ya da elle) önce, sonra en eski üstte.
List<OrderListItem> acikSirasi(List<OrderListItem> liste) {
  const sonda = 1 << 30;
  final kopya = [...liste];
  final ilk = {for (var i = 0; i < liste.length; i++) liste[i].order.id: i};
  kopya.sort((a, b) {
    final s = (a.order.sortIndex ?? sonda).compareTo(b.order.sortIndex ?? sonda);
    if (s != 0) return s;
    final z = a.order.occurredAt.compareTo(b.order.occurredAt);
    if (z != 0) return z;
    return ilk[a.order.id]!.compareTo(ilk[b.order.id]!);
  });
  return kopya;
}

/// [kuryeler]: aktif kuryeler (boş da olsalar grup olarak görünürler, "Elinde sipariş yok").
/// [ekip]: atanan kişinin adını bulmak için bütün kullanıcılar.
/// [benId]: oturumdaki kullanıcı — onun siparişleri "Sizde" grubundadır.
List<KuryeGrubu> kuryeGruplari({
  required List<OrderListItem> acik,
  required List<User> kuryeler,
  required List<User> ekip,
  String? benId,
}) {
  final sirali = acikSirasi(acik);
  List<OrderListItem> kimde(String? id) => [
    for (final o in sirali)
      if (o.order.assignedUserId == id) o,
  ];

  final gruplar = <KuryeGrubu>[];
  final kuryesiz = kimde(null);
  if (kuryesiz.isNotEmpty) {
    gruplar.add(
      KuryeGrubu(
        id: 'kuryesiz',
        baslik: 'Kuryesi yok',
        tur: KuryeGrupTuru.kuryesiz,
        siparisler: kuryesiz,
      ),
    );
  }
  if (benId != null) {
    final bende = kimde(benId);
    if (bende.isNotEmpty) {
      gruplar.add(
        KuryeGrubu(id: 'ben', baslik: 'Sizde', tur: KuryeGrupTuru.ben, siparisler: bende),
      );
    }
  }
  final gorulen = <String?>{null, benId};
  for (final k in kuryeler) {
    if (k.id == benId) continue;
    gorulen.add(k.id);
    gruplar.add(
      KuryeGrubu(id: k.id, baslik: k.name, tur: KuryeGrupTuru.kurye, siparisler: kimde(k.id)),
    );
  }
  // Kurye olmayan başka birine (patron, operatör) atanmış ya da pasifleşmiş kuryede kalmış
  // siparişler de görünmeli: listeden sessizce düşen sipariş teslim edilmeyen siparişti.
  final adlar = {for (final u in ekip) u.id: u.name};
  for (final o in sirali) {
    final id = o.order.assignedUserId;
    if (gorulen.contains(id)) continue;
    gorulen.add(id);
    gruplar.add(
      KuryeGrubu(
        id: id!,
        baslik: adlar[id] ?? 'Kurye',
        tur: KuryeGrupTuru.kurye,
        siparisler: kimde(id),
      ),
    );
  }
  return gruplar;
}

/// Grup başlığı: ikon (kuryesizde kırmızı nokta), ad, "N sipariş", sağda eylem ve toplam.
class SiparisGrupBasligi extends StatelessWidget {
  const SiparisGrupBasligi({super.key, required this.grup, this.onHepsiniVer, this.onSirala});

  final KuryeGrubu grup;

  /// Kuryesiz grupta birden çok sipariş varken "Hepsini ver".
  final VoidCallback? onHepsiniVer;

  /// Grupta birden çok sipariş varken sırala düğmesi.
  final VoidCallback? onSirala;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final uyari = grup.tur == KuryeGrupTuru.kuryesiz;
    final dolu = grup.siparisler.isNotEmpty;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            if (uyari)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: t.danger, shape: BoxShape.circle),
              )
            else
              SipIcon(
                grup.tur == KuryeGrupTuru.ben ? 'UserRound' : 'Moped',
                boyut: 16,
                kalinlik: 2.2,
                renk: dolu ? t.ink : t.faint,
              ),
            const SizedBox(width: 8),
            // Ad ve sayı tek Expanded içinde: Flexible + Spacer kalan alanı yarı yarıya bölüyor,
            // toplam sağa yaslanmıyordu (golden'da görüldü).
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      grup.baslik,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          SipText.metin(14.5, w: 800).copyWith(color: uyari ? t.danger : t.ink),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dolu ? '${grup.siparisler.length} sipariş' : 'Elinde sipariş yok',
                    style: SipText.tutar(13, w: 600).copyWith(color: t.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (onHepsiniVer != null)
              SipButon(
                etiket: 'Hepsini ver',
                yukseklik: SipButonBoy.kucuk,
                genisle: false,
                yatayPadding: 12,
                onTap: onHepsiniVer,
              )
            else if (dolu) ...[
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
                sipPara(grup.toplamKurus),
                style: SipText.tutar(13, w: 700).copyWith(color: t.ink),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Elle sıralama listesi: tutamaçtan tutup sürükle, "Sırayı kaydet" ile yaz.
class ElleSiraListesi extends StatefulWidget {
  const ElleSiraListesi({
    super.key,
    required this.siparisler,
    required this.altSatir,
    required this.tutamacSagda,
    required this.onKaydet,
    required this.onVazgec,
  });

  final List<OrderListItem> siparisler;

  /// Satırın alt metni ("Muratpaşa · 2 × Damacana").
  final String Function(OrderListItem) altSatir;
  final bool tutamacSagda;
  final ValueChanged<List<OrderListItem>> onKaydet;
  final VoidCallback onVazgec;

  @override
  State<ElleSiraListesi> createState() => _ElleSiraListesiState();
}

class _ElleSiraListesiState extends State<ElleSiraListesi> {
  late final List<OrderListItem> _sira = [...widget.siparisler];

  bool get _degisti {
    for (var i = 0; i < _sira.length; i++) {
      if (_sira[i].order.id != widget.siparisler[i].order.id) return true;
    }
    return false;
  }

  void _tasi(int eski, int yeni) => setState(() {
    if (yeni > eski) yeni--;
    _sira.insert(yeni, _sira.removeAt(eski));
  });

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: SipRadius.br24,
            boxShadow: t.koyu ? null : SipGolge.soft,
          ),
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: _sira.length,
            onReorder: _tasi,
            proxyDecorator: (child, _, _) => Material(
              color: Colors.transparent,
              child: DecoratedBox(
                decoration: BoxDecoration(boxShadow: SipGolge.lift, borderRadius: SipRadius.br18),
                child: child,
              ),
            ),
            itemBuilder: (context, i) => _Satir(
              key: ValueKey(_sira[i].order.id),
              sira: i,
              item: _sira[i],
              alt: widget.altSatir(_sira[i]),
              tutamacSagda: widget.tutamacSagda,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              SipIcon('Info', boyut: 14, renk: t.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tutamaçtan tutup sürükleyin. Tutamaç ${widget.tutamacSagda ? 'sağda' : 'solda'}, '
                  'Ayarlar’dan değiştirebilirsiniz',
                  style: SipText.metin(12).copyWith(color: t.muted),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SipButon(etiket: 'Vazgeç', tur: SipButonTuru.ikincil, onTap: widget.onVazgec),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SipButon(
                etiket: 'Sırayı kaydet',
                ikon: 'Check',
                onTap: _degisti ? () => widget.onKaydet(_sira) : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Satir extends StatelessWidget {
  const _Satir({
    super.key,
    required this.sira,
    required this.item,
    required this.alt,
    required this.tutamacSagda,
  });

  final int sira;
  final OrderListItem item;
  final String alt;
  final bool tutamacSagda;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final ad = item.customerName ?? 'Tezgâh satışı';
    final tutamac = ReorderableDragStartListener(
      index: sira,
      child: Semantics(
        label: '$ad sırasını değiştir',
        button: true,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: t.bg, borderRadius: SipRadius.br14),
          child: SipIcon('GripVertical', boyut: 19, renk: t.muted),
        ),
      ),
    );
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: t.surface, borderRadius: SipRadius.br18),
      child: Row(
        children: [
          if (!tutamacSagda) ...[tutamac, const SizedBox(width: 12)],
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: sira == 0 ? t.butter : t.bg, shape: BoxShape.circle),
            child: Text(
              '${sira + 1}',
              style: SipText.tutar(12.5, w: 800).copyWith(color: sira == 0 ? t.butterInk : t.ink),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ad,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(14.5, w: 700).copyWith(color: t.ink),
                ),
                Text(
                  alt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SipText.metin(12).copyWith(color: t.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            sipPara(item.order.totalKurus),
            style: SipText.tutar(13.5, w: 800).copyWith(color: t.ink),
          ),
          if (tutamacSagda) ...[const SizedBox(width: 12), tutamac],
        ],
      ),
    );
  }
}
