// KASA EKRANININ ÇİZİM PARÇALARI — başlık ve kasa kartının alt satırı (dilim 6).
//
// NEDEN `part`: ikisi de ekranın özel durumunu (seçili kapsam, gün, yetki kapıları) okur ve
// eylem fonksiyonlarını çağırır; ayrı kütüphane olsaydı bu durumun tamamını parametre olarak
// taşımak gerekirdi. `day_end_screen.dart` 500 satır sınırını aşmasın diye ayrıldı.

part of '../day_end_screen.dart';

/// Kasa ekranının başlığı ve kart altı satırı.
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

  /// Sekme başlığı: gün, "Kasa", durum rozeti (ya da "Bugüne dön") ve menü.
  Widget _kasaBasligi(GunSonuGorunumu? g) {
    final t = context.sip;
    final kapanis = g == null ? null : _gecerliKapanis(g);
    final Widget? durum = g == null
        ? null
        : !g.bugunMu
            ? SipButon(
                etiket: 'Bugüne dön',
                tur: SipButonTuru.beyaz,
                yukseklik: 40,
                genisle: false,
                onTap: () => _gunSec(_bugun),
              )
            : g.gunKapali
                ? SipPil(
                    etiket: kapanis == null ? 'Kapandı' : 'Kapandı ${_kapanisSaati(kapanis)}',
                    ikon: 'Lock',
                    renk: t.ok,
                    zemin: t.ok.withValues(alpha: .12),
                  )
                : SipPil(etiket: 'Gün açık', ikon: 'Sun', renk: t.butterInk, zemin: t.butter);
    if (widget.onMenu == null) {
      return SipUst(
        baslik: 'Kasa',
        alt: kasaGunBasligi(_gun),
        onGeri: () => Navigator.of(context).maybePop(),
        sag: [?durum, const RehberYardimDugmesi(yuzey: RehberYuzey.gunSonu)],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 8, SipSpace.govde, 0),
      child: SipSekmeBaslik(
        ust: kasaGunBasligi(_gun),
        baslik: 'Kasa',
        sag: [?durum, SipMenuDugmesi(basHarf: widget.basHarf ?? '', onTap: widget.onMenu)],
      ),
    );
  }

  /// Kasa kartının alt satırı. null = satır yok.
  Widget? _kasaAlt(GunSonuGorunumu g, KasaEk ek, List<User> ekip) {
    if (g.kapsamKapali) {
      final k = _gecerliKapanis(g);
      final saat = k == null ? '' : "${_kapanisSaati(k)}'de ";
      return KasaKapaliSatiri(
        metin: !g.bugunMu
            ? 'Bu gün ${saat}kapandı'
            : _kuryeId == null
                ? 'Gün ${saat}kapandı, yeni kayıtlar yarına yazılır'
                : '${_kapsamAdi(ekip)} hesabı ${saat}kapandı',
        onGeriAl: k != null && _kapanisGeriAlabilir ? () => _kapanisiGeriAl(k, ekip) : null,
      );
    }
    if (!g.bugunMu) {
      if (!g.kayitVar) return null;
      return KasaUyariSatiri(
        metin: 'Bu gün kapatılmadı',
        eylem: _kapatmaCubugu(g)
            ? SipButon(
                etiket: 'Bu günü kapat',
                ikon: 'Lock',
                tur: SipButonTuru.butter,
                onTap: () => _kapat(ekip, g),
              )
            : null,
      );
    }
    if (!_kapatabilir) {
      return _kurye
          ? const KasaKapaliSatiri(
              metin: 'Günü işletme sahibi kapatır, siz kendi dökümünüzü görürsünüz')
          : null;
    }
    final engel = _kapatmaEngeli(g);
    final (tamam, toplam) = _kuryeId == null
        ? KapatmadanOnce.ilerleme(g.kapsam.acikSiparis, ek.kuryeler)
        : (g.kapsam.acikSiparis == 0 ? 1 : 0, 1);
    final kapat = RehberHedef(
      id: 'gunsonu.altCubuk',
      child: KasaKapatDugmesi(
        etiket: _kuryeId == null ? 'Günü kapat' : 'Hesabı kapat',
        konu: toplam - tamam,
        // ENGEL VARKEN DE DOKUNULUR ve sebebini söyler: sessizce ölü bir düğme kullanıcıya
        // hiçbir şey anlatmıyordu (D.31 — engel kodda kalır, metni burada okunur).
        onTap: engel != null ? () => SipToast.goster(context, engel) : () => _kapat(ekip, g),
      ),
    );
    if (!_araTahsilatAlabilir(g)) return kapat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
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

  /// Giderler sayfası (prototip `ExpensesPage`). Kapsam ve yetkiler ekranınkiyle AYNI; dönüşte
  /// rakamlar ve gider listesi tazelenir (sayfada iptal ya da ekleme yapılmış olabilir).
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
}
