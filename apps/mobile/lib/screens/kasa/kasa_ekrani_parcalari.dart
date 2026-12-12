// KASA EKRANININ ÇİZİM PARÇALARI — başlık, kasa kartının alt bölümü ve sayfa geçişleri
// (prototip `KasaScreen` başlığı ve `heroFoot`, Kasa yeniden tasarımı 2026-12-12).
//
// NEDEN `part`: hepsi ekranın özel durumunu (seçili kapsam, gün, yetki kapıları) okur ve
// eylem fonksiyonlarını çağırır; ayrı kütüphane olsaydı bu durumun tamamını parametre olarak
// taşımak gerekirdi. `day_end_screen.dart` 500 satır sınırını aşmasın diye ayrıldı.

part of '../day_end_screen.dart';

/// Kasa ekranının başlığı, kart altı ve sayfa geçişleri.
extension _KasaEkraniParcalari on _DayEndScreenState {
  /// Bir kapanış kaydının TR saati ("18:40").
  String _kapanisSaati(DayClosing k) {
    final tr = DateTime.parse(k.occurredAt).toUtc().add(kTrOffset);
    return '${tr.hour.toString().padLeft(2, '0')}:${tr.minute.toString().padLeft(2, '0')}';
  }

  /// Seçili kapsamın geçerli (geri alınmamış) kapanışı; yoksa null.
  DayClosing? _gecerliKapanis(GunSonuGorunumu g) {
    for (final k in g.gunKapanislari) {
      if (k.reversesClosingId != null || g.geriAlinmisKapanislar.contains(k.id)) continue;
      if (k.userId == _kuryeId) return k;
    }
    return null;
  }

  /// Günün (dükkânın) geçerli kapanışı; yoksa null.
  DayClosing? _gunKapanisi(GunSonuGorunumu g) {
    for (final k in g.gunKapanislari) {
      if (k.reversesClosingId != null || g.geriAlinmisKapanislar.contains(k.id)) continue;
      if (k.userId == null) return k;
    }
    return null;
  }

  /// Kapatmayı durduran engelin metni (D.31); null = engel yok.
  String? _kapatmaEngeli(GunSonuGorunumu g) {
    if (g.kapsam.acikSiparis > 0) {
      return 'Önce açık siparişleri kapatın: ${g.kapsam.acikSiparis} açık sipariş var';
    }
    if (g.bugunMu && g.gunEngeli) {
      return 'Önce açık kurye hesaplarını kapatın: ${g.acikKuryeAdlari.join(', ')}';
    }
    return null;
  }

  /// Sekme başlığı: gün, "Kasa", geçmişte "Bugüne dön", takvim ve menü.
  Widget _kasaBasligi() {
    final gecmis = _gun != _bugun;
    final sag = <Widget>[
      if (gecmis)
        SipButon(
          etiket: 'Bugüne dön',
          tur: SipButonTuru.beyaz,
          yukseklik: SipButonBoy.kucuk,
          genisle: false,
          onTap: () => _gunSec(_bugun),
        ),
      if (_gecmisiGorebilir && !_kapsamsizKurye)
        SipIkonButon(
          ikon: 'CalendarDays',
          etiket: 'Tüm günler',
          // Şeritte görünmeyen eski bir gün seçiliyse takvim düğmesi koyu durur.
          tur: _bugun.difference(_gun).inDays > 6 ? SipYuvarlakTur.murekkep : SipYuvarlakTur.beyaz,
          onTap: _takvimAc,
        ),
    ];
    if (widget.onMenu == null) {
      return SipUst(
        baslik: 'Kasa',
        alt: kasaGunBasligi(_gun),
        onGeri: () => Navigator.of(context).maybePop(),
        sag: [...sag, const RehberYardimDugmesi(yuzey: RehberYuzey.gunSonu)],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 8, SipSpace.govde, 0),
      child: SipSekmeBaslik(
        ust: kasaGunBasligi(_gun),
        baslik: 'Kasa',
        sag: [...sag, SipMenuDugmesi(basHarf: widget.basHarf ?? '', onTap: widget.onMenu)],
      ),
    );
  }

  /// Kasa kartının alt bölümü (prototip `heroFoot`). null = bölüm yok.
  Widget? _kasaAlt(GunSonuGorunumu g, KasaEk ek, List<User> ekip) {
    final bugun = g.bugunMu;
    switch (_secili.tur) {
      case KasaKapsamTuru.ben:
      case KasaKapsamTuru.kisi:
        return const KasaKapaliSatiri(
            metin: 'Kuryelerin nakdi bu hesaba girmez. Bütün kasa için Tümü’ye dönün');
      case KasaKapsamTuru.kurye:
        return _kuryeAlt(g, ekip);
      case KasaKapsamTuru.tumu:
      case KasaKapsamTuru.elemanlar:
        if (g.gunKapali) {
          final k = _gunKapanisi(g);
          final String metin;
          if (k == null) {
            metin = 'Gün kapandı';
          } else if (k.countedCashKurus == null) {
            metin = "${_kapanisSaati(k)}'de kapandı";
          } else {
            final fark = k.diffKurus;
            metin = "${_kapanisSaati(k)}'de ${sipPara(k.countedCashKurus!)} sayılarak kapandı · "
                '${fark == 0 ? 'fark yok' : '${fark > 0 ? '+' : '−'}${sipPara(fark.abs())} fark'}';
          }
          return KasaKapaliSatiri(
            metin: metin,
            kilit: true,
            eylemEtiket: 'Ayrıntı',
            eylemIkon: 'Info',
            // Geçmiş günde de açılır: kapanış kaydı o günün tek sayım kanıtıdır.
            onEylem: k != null ? () => _kapanisAyrintisi(k, ekip) : null,
          );
        }
        if (_secili.tur == KasaKapsamTuru.elemanlar) {
          return const KasaKapaliSatiri(
              metin: 'Her kuryenin hesabı ayrı kapanır. Aşağıdaki kartlardan kapatabilirsiniz');
        }
        if (!bugun) {
          if (!g.kayitVar) return null;
          return KasaUyariSatiri(
            metin: 'Bu gün kapatılmadı. Kuryedeki nakit sayılmayı bekliyor',
            eylem: _kapatmaCubugu(g)
                ? KasaKapatDugmesi(
                    etiket: 'Bu günü kapat',
                    sag: sipPara(g.kapsam.kasa.netNakit),
                    onTap: () => _kapat(ekip, g),
                  )
                : null,
          );
        }
        if (!_kapatabilir) return null;
        final engel = _kapatmaEngeli(g);
        final (tamam, toplam) =
            KapatmadanOnce.ilerleme(g.kapsam.acikSiparis, KuryeKartVerisi.kur(ek, g));
        return RehberHedef(
          id: 'gunsonu.altCubuk',
          child: KasaKapatDugmesi(
            etiket: 'Günü kapat',
            konu: toplam - tamam,
            // ENGEL VARKEN DE DOKUNULUR ve sebebini söyler (D.31 — engel kodda kalır).
            onTap: engel != null ? () => SipToast.goster(context, engel) : () => _kapat(ekip, g),
          ),
        );
    }
  }

  /// Kurye kapsamının kart altı.
  Widget? _kuryeAlt(GunSonuGorunumu g, List<User> ekip) {
    if (g.kapsamKapali) {
      final k = _gecerliKapanis(g);
      final saat = k == null ? '' : "${_kapanisSaati(k)}'de ";
      final tutar = k?.countedCashKurus ?? k?.expectedCashKurus;
      return KasaKapaliSatiri(
        metin: tutar == null ? 'Hesap ${saat}kapandı' : 'Hesap $saat${sipPara(tutar)} ile kapandı',
        eylemEtiket: 'Geri al',
        eylemIkon: 'Undo2',
        onEylem: g.bugunMu && k != null && _kapanisGeriAlabilir
            ? () => _kapanisiGeriAl(k, ekip)
            : null,
      );
    }
    if (!g.bugunMu) {
      return const KasaKapaliSatiri(metin: 'Bu gün kapatılmadı, kuryedeki nakit sayılmayı bekliyor');
    }
    if (!_kapatabilir) {
      return _kurye
          ? const KasaKapaliSatiri(
              metin: 'Günü işletme sahibi kapatır, siz kendi dökümünüzü görürsünüz')
          : null;
    }
    final engel = _kapatmaEngeli(g);
    final acik = g.kapsam.acikSiparis;
    final kapat = RehberHedef(
      id: 'gunsonu.altCubuk',
      child: KasaKapatDugmesi(
        etiket: 'Hesabı kapat',
        sag: acik > 0 ? '$acik açık sipariş' : 'Hazır',
        onTap: engel != null ? () => SipToast.goster(context, engel) : () => _kapat(ekip, g),
      ),
    );
    if (!_araTahsilatAlabilir(g)) return kapat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        kapat,
        SipButon(
          etiket: 'Bir kısmını al',
          ikon: 'HandCoins',
          tur: SipButonTuru.cam,
          onTap: () => _araTahsilat(ekip, g),
        ),
      ],
    );
  }

  /// Bir kapanışın ayrıntısı (prototip `ClosingSheet`) — geri alma yetkiye bağlı.
  Future<void> _kapanisAyrintisi(DayClosing k, List<User> ekip) => arsivDetaySheet(
        context,
        k,
        kapsamAdi: k.userId == null ? 'Gün hesabı' : (kullaniciAdi(ekip, k.userId) ?? 'Kurye'),
        bugun: _bugun,
        onGeriAl: _kapanisGeriAlabilir ? () => _kapanisiGeriAl(k, ekip) : null,
      );

  /// Giderler sayfası (prototip `ExpensesPage`). Kapsam ve yetkiler ekranınkiyle AYNI; dönüşte
  /// rakamlar tazelenir (sayfada iptal ya da ekleme yapılmış olabilir).
  Future<void> _giderleriAc(List<User> ekip, GunSonuGorunumu g) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => GiderlerSayfasi(
        db: widget.db,
        bugun: _bugun,
        kuryeId: _kuryeId,
        haric: _haric,
        gecmisGorebilir: _gecmisiGorebilir,
        iptalEdebilir: _giderIptalEdebilir,
        iptalEdenUserId: widget.kullaniciId,
        onEkle: _giderEkleyebilir(g) ? () => _giderEkle(ekip, g) : null,
      ),
    ));
    if (mounted) _giderTazele();
  }

  /// Günün teslimatları sayfası (prototip `KasaDeliveriesPage`), seçili kapsamla.
  Future<void> _teslimatlariAc() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => KasaTeslimatlariSayfasi(
          db: widget.db,
          gun: _gun,
          baslik: _gun == _bugun ? 'Günün teslimatları' : '${kasaGunBasligi(_gun)} teslimatları',
          userId: _kuryeId,
          haric: _haric,
        ),
      ));
}
