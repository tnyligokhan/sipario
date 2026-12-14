// RAPORU PAYLAŞMA — PDF (dilim 7, ENVANTER F.4; prototip `share`).
//
// İKİ ADIM, iki sorumluluk:
//   1. [RaporBelgesi.bolumler] raporu sade bir "başlık + satırlar" modeline çevirir — ekranda ne
//      yazıyorsa belgede de o yazar, rakamlar aynı [RaporOzeti]nden gelir. Test bu modeli okur.
//   2. [RaporBelgesi.pdf] modeli sayfaya döker. Yazı tipi uygulamaya gömülü Plus Jakarta Sans'tır:
//      `pdf` paketinin yerleşik yazı tipleri Türkçe harfleri (ş ğ ı İ) ve ₺ işaretini taşımaz.
//      Dosya DEĞİŞKEN yazı tipidir ve paket yalnız varsayılan kalınlığı (400) çizer; belge bu
//      yüzden kalın yazı kullanmaz, sıralamayı boyut ve renkle kurar.
//
// Belge telefonda, internetsiz üretilir ve paylaşım penceresiyle bayinin kendi eliyle gider —
// hiçbir yere kendiliğinden yollanmaz.

import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../theme/components/atoms.dart' show sipPara;
import 'rapor_govdeleri.dart' show raporOdemeEtiketleri;
import 'rapor_parcalari.dart' show raporGunAdi;
import 'rapor_sayfasi.dart';
import 'rapor_verisi.dart';

/// Belgenin bir bölümü: başlık ve "etiket · değer" satırları.
class RaporBolumu {
  const RaporBolumu(this.baslik, this.satirlar);

  final String baslik;
  final List<(String, String)> satirlar;
}

/// Paylaşılacak rapor.
class RaporBelgesi {
  RaporBelgesi({required this.tur, required this.veri, required this.bugun});

  final RaporTuru tur;
  final RaporSayfaVerisi veri;
  final DateTime bugun;

  RaporOzeti get _r => veri.kiyas.simdi;

  /// "Satış raporu 21–27 Aralık" → dosya adı.
  String get dosyaAdi {
    final a = _r.aralik;
    String g(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final ad = switch (tur) {
      RaporTuru.satis => 'satis',
      RaporTuru.urun => 'urun',
      RaporTuru.kurye => 'kurye',
      RaporTuru.musteri => 'musteri',
      RaporTuru.tahsilat => 'tahsilat',
    };
    return 'sipario-$ad-raporu-${g(a.ilk)}${a.gunSayisi > 1 ? '_${g(a.son)}' : ''}.pdf';
  }

  /// Aralık satırı: "21–27 Aralık · 7 gün".
  String get aralikSatiri =>
      '${_r.aralik.etiket(bugun)} · ${_r.aralik.gunSayisi} gün';

  /// Raporun belge modeli.
  List<RaporBolumu> get bolumler {
    final r = _r;
    switch (tur) {
      case RaporTuru.satis:
        final odeme = r.odeme;
        return [
          RaporBolumu('Özet', [
            ('Ciro', sipPara(r.ciro)),
            ('Teslim edilen sipariş', '${r.teslim}'),
            ('Ortalama sepet', sipPara(r.ortalama)),
            ('İptal', '${r.iptal} sipariş'),
          ]),
          RaporBolumu('Ödeme türleri', [
            for (final tur in RaporOzeti.odemeSirasi)
              (raporOdemeEtiketleri[tur]!, sipPara(odeme[tur] ?? 0)),
          ]),
          if (r.gunler.length > 1)
            RaporBolumu('Günlük ciro', [
              for (final g in r.gunler) (raporGunAdi(g.gun), sipPara(g.ciro)),
            ]),
        ];
      case RaporTuru.urun:
        return [
          RaporBolumu('Özet', [
            ('Satılan adet', '${r.urunler.fold<int>(0, (s, x) => s + x.adet)}'),
            ('Ürün çeşidi', '${r.urunler.length}'),
          ]),
          RaporBolumu('Ürünler', [
            for (final u in r.urunler)
              (u.ad, '${u.adet} adet · ${sipPara(u.kurus)}'),
          ]),
        ];
      case RaporTuru.kurye:
        return [
          RaporBolumu('Özet', [
            (
              'Toplam teslim',
              '${r.kuryeler.fold<int>(0, (s, k) => s + k.teslim)}',
            ),
            (
              'Kuryelerin topladığı nakit',
              sipPara(r.kuryeler.fold<int>(0, (s, k) => s + k.nakit)),
            ),
          ]),
          for (final k in r.kuryeler)
            RaporBolumu(k.ad, [
              ('Teslim', '${k.teslim}'),
              ('Nakit', sipPara(k.nakit)),
              ('Günlük ortalama', '${k.gunlukOrtalama}'),
            ]),
        ];
      case RaporTuru.musteri:
        return [
          RaporBolumu('Özet', [
            ('Sipariş veren', '${r.musteriler.length}'),
            ('Yeni müşteri', '${r.yeniMusteri}'),
            (
              'Tekrar alan',
              r.musteriler.isEmpty
                  ? '—'
                  : '%${(r.tekrarAlan * 100 / r.musteriler.length).round()}',
            ),
          ]),
          RaporBolumu('En çok alanlar', [
            for (final m in r.musteriler.take(10))
              (m.ad, '${m.siparis} sipariş · ${sipPara(m.kurus)}'),
          ]),
        ];
      case RaporTuru.tahsilat:
        final net = r.alacakDegisimi;
        return [
          RaporBolumu('Özet', [
            ('Veresiyeye yazılan', sipPara(r.veresiye)),
            ('Tahsil edilen', sipPara(r.tahsilat)),
            (
              'Alacaktaki değişim',
              net > 0
                  ? '${sipPara(net)} arttı'
                  : net < 0
                  ? '${sipPara(-net)} azaldı'
                  : 'Değişmedi',
            ),
            if (veri.toplamAlacak != null)
              ('Bugünkü toplam alacak', sipPara(veri.toplamAlacak!)),
          ]),
          if (r.gunler.length > 1)
            RaporBolumu('Günlük veresiye ve tahsilat', [
              for (final g in r.gunler)
                (
                  raporGunAdi(g.gun),
                  'Veresiye ${sipPara(g.veresiye)} · Tahsilat ${sipPara(g.tahsilat)}',
                ),
            ]),
        ];
    }
  }

  /// PDF baytları. [yaziTipi] gömülecek TTF'dir.
  Future<Uint8List> pdf(ByteData yaziTipi) {
    final font = pw.Font.ttf(yaziTipi);
    const murekkep = PdfColor.fromInt(0xFF1F1A14);
    const soluk = PdfColor.fromInt(0xFF8A8172);
    const cizgi = PdfColor.fromInt(0xFFE8E2D6);
    final belge = pw.Document(
      title: tur.baslik,
      creator: 'Sipario',
      theme: pw.ThemeData.withFont(base: font, bold: font),
    );
    belge.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (_) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Sipario',
                style: const pw.TextStyle(fontSize: 10, color: soluk),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                tur.baslik,
                style: const pw.TextStyle(fontSize: 22, color: murekkep),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                aralikSatiri,
                style: const pw.TextStyle(fontSize: 11, color: soluk),
              ),
            ],
          ),
        ),
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            '${raporGunAdi(bugun)} ${bugun.year} · Sayfa ${ctx.pageNumber}/${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: soluk),
          ),
        ),
        build: (_) => [
          for (final b in bolumler) ...[
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
              child: pw.Text(
                b.baslik,
                style: const pw.TextStyle(fontSize: 14, color: murekkep),
              ),
            ),
            if (b.satirlar.isEmpty)
              pw.Text(
                'Bu aralıkta kayıt yok',
                style: const pw.TextStyle(fontSize: 11, color: soluk),
              ),
            for (final (etiket, deger) in b.satirlar)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 5),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: cizgi, width: .6),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        etiket,
                        style: const pw.TextStyle(
                          fontSize: 11,
                          color: murekkep,
                        ),
                      ),
                    ),
                    pw.Text(
                      deger,
                      style: const pw.TextStyle(fontSize: 11, color: murekkep),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
    return belge.save();
  }
}

/// Varsayılan paylaşım: PDF üret, Android paylaşım penceresini aç.
Future<void> raporPdfPaylas(BuildContext context, RaporBelgesi belge) async {
  final yazi = await rootBundle.load('assets/fonts/PlusJakartaSans.ttf');
  final baytlar = await belge.pdf(yazi);
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(
          baytlar,
          mimeType: 'application/pdf',
          name: belge.dosyaAdi,
        ),
      ],
      fileNameOverrides: [belge.dosyaAdi],
      title: belge.tur.baslik,
      subject: '${belge.tur.baslik} ${belge.aralikSatiri}',
    ),
  );
}
