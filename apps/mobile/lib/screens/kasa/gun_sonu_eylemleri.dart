// GÜN SONU EKRANININ PARA EYLEMLERİ — ara tahsilat · iptali · gider · iptali · günü kapatma.
//
// NEDEN AYRI DOSYA: `day_end_screen.dart` 513 satıra çıkmıştı (500 satır kuralı). Bölme çizgisi
// para ile çizim arasından geçiyor: buradaki üç eylem DEFTERE YAZAR (kasa devri, iptal kaydı,
// gün kapanışı) ve her biri geri alınamaz sonuçlar doğurur; ekranın geri kalanı okur ve çizer.
//
// ⚠️ KAPILAR ÇİFTTİR ve bu bilinçli: düğme zaten çizilmediği hâlde eylem yine yetkiyi sorar.
// Native/bayat bir dokunuş ya da ileride açılacak ikinci bir giriş noktası, çizim kapısını
// atlayabilir — yazma yolunun kendi kapısı olmalı.
//

part of 'day_end_screen.dart';

/// Gün sonu ekranının DEFTERE YAZAN yüzeyi.
extension _GunSonuEylemleri on _DayEndScreenState {
  Future<void> _araTahsilat(List<User> kuryeler, GunSonuGorunumu g) async {
    if (!_araTahsilatAlabilir(g)) return; // düğme zaten çizilmedi; çift kapı (K2 pazarlıksız)
    final tazelensin = await araTahsilatAl(
      context,
      db: widget.db,
      gorunum: g,
      kuryeId: _kuryeId!,
      kuryeAdi: _kapsamAdi(kuryeler),
      alanUserId: widget.kullaniciId,
      bugun: _bugun,
    );
    if (tazelensin && mounted) _tazele();
  }

  /// "Kapatmadan önce" listesindeki bir kuryenin görünümü — o kuryenin devir kapsamı, BUGÜN.
  /// Ara tahsilat ve kurye kapanışı bu görünümle çalışır; gün hesabının görünümüyle değil
  /// (çerçeve notu ve kapalılık kurye kapsamından okunur).
  Future<GunSonuGorunumu> _kuryeGorunumu(String kuryeId) async => gunSonuGorunumu(
        widget.db,
        await bugunTrDuzeltilmis(widget.db),
        kuryeId: kuryeId,
        devirKapsami: true,
      );

  /// "Bir kısmını al" — listedeki kuryeden ara tahsilat (D.34; yetki `gunuKapatma`).
  Future<void> _kuryedenAraTahsilat(KuryeKasaDurumu k) async {
    if (!_yetki.gunuKapatma) return; // çift kapı (K2 pazarlıksız)
    final g = await _kuryeGorunumu(k.kurye.id);
    if (!mounted || g.kapsamKapali) return;
    final tazelensin = await araTahsilatAl(
      context,
      db: widget.db,
      gorunum: g,
      kuryeId: k.kurye.id,
      kuryeAdi: k.kurye.name,
      alanUserId: widget.kullaniciId,
      bugun: _bugun,
    );
    if (tazelensin && mounted) _tazele();
  }

  /// "Hepsini aldım" — kuryenin SAYIMLI devri, yani kurye hesabının kapanışı (D.34). Aç/kapa
  /// anahtarı değildir; geri alma kapanış kaydından, yönetici parolasıyla yapılır.
  Future<void> _kuryeHesabiniKapat(List<User> ekip, KuryeKasaDurumu k) async {
    if (!_yetki.gunuKapatma) return; // çift kapı (K2 pazarlıksız)
    final g = await _kuryeGorunumu(k.kurye.id);
    if (!mounted || g.kapsamKapali) return;
    await _kapat(ekip, g, kuryeId: k.kurye.id, kuryeAdi: k.kurye.name);
  }

  /// Bir ara tahsilatı İPTAL eder (kullanıcı kararı 2026-08-13). Kayıt SİLİNMEZ — repo ters
  /// işaretli ikinci bir devir satırı yazar (BRIEF kırmızı çizgi #2).
  Future<void> _araTahsilatiIptalEt(AraTahsilatKaydi k) async {
    if (!_araTahsilatIptalEdebilir) return; // satır zaten dokunulamaz; çift kapı (K2 pazarlıksız)
    final tazelensin = await araTahsilatIptalEt(
      context,
      db: widget.db,
      kayit: k,
      iptalEdenUserId: widget.kullaniciId,
    );
    if (tazelensin && mounted) _tazele();
  }

  /// SAHA GİDERİ EKLER (kullanıcı isteği 2026-08-25) — kasadan çıkan nakdin defter kaydı.
  ///
  /// KAYIT SEÇİLİ KAPSAMA YAZILIR: kişi kapsamındaysa o kişiye, gün hesabındaysa oturumdaki
  /// kullanıcıya. Ayrı bir "kim harcadı" seçicisi YOK — patron Ali'nin benzinini yazmak istiyorsa
  /// kapsamı Ali'ye çevirir, tıpkı ondan ara tahsilat alırken yaptığı gibi. İki ayrı yol açmak,
  /// aynı kararın iki yerden verilmesi olurdu.
  ///
  /// ⚠️ YETKİ KAPISI ÇİFTTİR (K2 pazarlıksız): düğme zaten çizilmedi, eylem yine sorar.
  Future<void> _giderEkle(List<User> kuryeler, GunSonuGorunumu g) async {
    if (!_giderEkleyebilir(g)) return;
    final sonuc = await GiderAkisi(
      db: widget.db,
      kapsamAdi: _kuryeId == null ? null : _kapsamAdi(kuryeler),
      harcayanId: _kuryeId ?? widget.kullaniciId,
      // Kapsamda ŞU AN görünen nakit — yalnız "bu tutar kasadakinden fazla" uyarısı için.
      // Kayda giden hiçbir rakam bundan türemez.
      mevcutNakit: g.kapsam.kasa.netNakit,
    ).calistir(context);
    if (!mounted) return;

    switch (sonuc) {
      case GiderAkisiSonucu.vazgecildi:
        return;
      case GiderAkisiSonucu.kaydedildi:
        _giderTazele();
      case GiderAkisiSonucu.engellendi:
        _tazele(); // ekranı gerçeğe döndür: kapanmış kapsam artık kilitli görünsün
    }
  }

  /// Bir gideri İPTAL eder. Kayıt SİLİNMEZ — repo ters işaretli ikinci bir gider satırı yazar
  /// (BRIEF kırmızı çizgi #2). Onay adımı ZORUNLU: satır kaydırılan bir listenin ortasında duruyor
  /// ve kazara dokunuş kalıcı bir düzeltme kaydı yazardı.
  /// Gider satırına dokunuş: AYRINTI penceresi (prototip `ExpDetailSheet`). İptal düğmesi
  /// yalnız `sahaGideri` yetkisiyle çizilir; iptalin kendisi yine yetkiyi sorar (çift kapı).
  Future<void> _giderIptalEt(GiderSatiri s) async {
    final an = DateTime.parse(s.occurredAt).toUtc().add(kTrOffset);
    final gun = DateTime(an.year, an.month, an.day);
    final saat = '${an.hour.toString().padLeft(2, '0')}:${an.minute.toString().padLeft(2, '0')}';
    final onaylar = GiderOnayi(widget.db);
    final yonetici = await onaylar.yoneticiMi();
    if (!mounted) return;
    final onay = await giderDetaySheet(
      context,
      satir: s,
      zaman: '${gun == _bugun ? 'Bugün' : kasaGunBasligi(gun)} $saat',
      iptalEdilebilir: _giderIptalEdebilir,
      // Kuryenin gideri onay bekliyorsa yönetici burada da onaylar (2026-12-17).
      onOnayla: yonetici && s.onayBekliyor
          ? () async {
              try {
                await onaylar.onayla(s.id);
                if (mounted) SipToast.goster(context, '${sipPara(s.kurus)} gider onaylandı');
              } on StateError catch (e) {
                if (mounted) SipToast.goster(context, e.message);
              }
              if (mounted) _giderTazele();
            }
          : null,
    );
    if (!onay || !mounted || !_giderIptalEdebilir) return;

    try {
      await GiderRepository(widget.db)
          .iptal(giderId: s.id, iptalEdenUserId: widget.kullaniciId);
    } on StateError catch (e) {
      if (!mounted) return;
      SipToast.goster(context, e.message);
      _giderTazele();
      return;
    }
    if (!mounted) return;

    SipToast.goster(context, '${sipPara(s.kurus)} gider iptal edildi');
    _giderTazele();
  }

  /// Kapatılmış bir hesabı GERİ ALIR (kullanıcı kararı 2026-08-18). Kayıt SİLİNMEZ — repo ters
  /// bir kapanış satırı yazar ve varsa bağlı kasa devrini de aynı transaction'da geri alır
  /// (BRIEF kırmızı çizgi #2).
  ///
  /// Yetki kapısı BURADA DA sorulur (çift kapı, K2 pazarlıksız): düğme çizilmemiş olsa bile bu
  /// fonksiyon kendi başına güvenli olmalı.
  Future<void> _kapanisiGeriAl(DayClosing kapanis, List<User> kuryeler) async {
    if (!_kapanisGeriAlabilir) return;
    final tazelensin = await kapanisGeriAl(
      context,
      db: widget.db,
      session: widget.session!,
      kapanis: kapanis,
      kapsamAdi: kapanis.userId == null
          ? 'Gün'
          : (kullaniciAdi(kuryeler, kapanis.userId) ?? 'Kurye'),
    );
    if (tazelensin && mounted) _tazele();
  }

  /// GEÇMİŞ BİR GÜNÜ KAPATIR — sayım İSTENMEDEN (kullanıcı isteği 2026-08-21).
  ///
  /// ══ NEDEN YALNIZ GÜN KAPSAMI ═══════════════════════════════════════════════════════════
  /// Kurye kapanışı bir MUTABAKAT PENCERESİNİ kapatır (`CashHandoverRepository._pencere` son
  /// kurye kapanışından başlar). Geçmiş bir güne kurye kapanışı yazmak pencereyi o güne taşır ve
  /// o günden bugüne toplanmış ama teslim edilmemiş para BEKLENENDEN DÜŞER — yani kuryenin
  /// cebindeki gerçek nakit sessizce silinir.
  ///
  /// ══ NEDEN SAYIM YOK ════════════════════════════════════════════════════════════════════
  /// Üç gün önceki kasa bugün sayılamaz. Sayım alınsaydı `diff` arşive KALICI olarak yanlış
  /// donardı (append-only). Kayıt "sayım yapılmadı" (counted=null, fark 0) olarak geçer.
  ///
  /// AÇIK SİPARİŞ ENGELİ DURUYOR ve durmalı: o sipariş hâlâ gerçekten açıktır ve kullanıcı onu
  /// teslim edip ya da iptal edip günü kapatabilir. Aşılabilir olduğu için ölü bir engel değil.
  Future<void> _gecmisGunuKapat(GunSonuGorunumu g) async {
    if (!_kapatmaCubugu(g)) return; // çift kapı (K2 pazarlıksız)

    final onizleme =
        await DayClosingRepository(widget.db).onizle(ClosingScope.day, localDate: _gun);
    if (!mounted) return;

    final sonuc = await gunKapatmaSheet(
      context,
      kapsamAdi: kasaGunBasligi(_gun),
      gunHesabi: true,
      beklenen: onizleme.expectedCashKurus,
      tamNakit: onizleme.gunNakitKurus,
      teslimat: onizleme.deliveryCount,
      ortaEtiket:
          onizleme.dusulenKurus < 0 ? 'Kuryelerden devir' : 'Kuryelerde kalan',
      ortaTutar: onizleme.dusulenKurus,
      giderTutar: onizleme.giderKurus,
      sayimIstenmiyor: true,
    );
    if (sonuc == null || !mounted) return;

    try {
      await DayClosingRepository(widget.db).kapat(
        scope: ClosingScope.day,
        countedCashKurus: null, // sayım YOK — sheet de istemedi
        note: sonuc.not.isEmpty ? null : sonuc.not,
        localDate: _gun,
      );
    } on StateError catch (e) {
      if (!mounted) return;
      SipToast.goster(context, e.message);
      _tazele();
      return;
    }
    if (!mounted) return;
    SipToast.goster(context, '${gunTamBasligi(_gun)} kapatıldı');
    _kapanistanSonraTazele();
  }

  /// [kuryeId] verilirse seçili kapsam yerine o kuryenin hesabı kapatılır ("Hepsini aldım",
  /// D.34); [g] o zaman kuryenin görünümüdür ([_kuryeGorunumu]).
  Future<void> _kapat(List<User> kuryeler, GunSonuGorunumu g,
      {String? kuryeId, String? kuryeAdi}) async {
    final kid = kuryeId ?? _kuryeId;
    // GEÇMİŞ GÜN AYRI BİR AKIŞTIR ve burada AYRIŞIR: sayım istenmez, yalnız gün kapsamı
    // kapatılır ve damga seçili güne yazılır (gerekçeler [_gecmisGunuKapat] üzerinde).
    if (!g.bugunMu) return _gecmisGunuKapat(g);

    if (!_kapatabilir) return; // düğme zaten kapalı; çift kapı (K2 pazarlıksız)
    // Kart üstünden kapatılan kurye hesabının adı seçili kapsamdan DEĞİL kuryeden gelir:
    // gün kapsamındayken "Hepsini aldım" pencereyi "Gün hesabı hesabı" başlığıyla açıyordu.
    final kapsamAdi = kuryeAdi ?? _kapsamAdi(kuryeler);
    final sonuc = await bugunuKapat(
      context,
      db: widget.db,
      gorunum: g,
      kapsamAdi: kapsamAdi,
      kuryeId: kid,
    );
    if (!mounted) return;
    switch (sonuc) {
      case HesapKapatmaSonucu.vazgecildi:
        return;
      case HesapKapatmaSonucu.engellendi:
        _tazele(); // ekranı gerçeğe döndür: kapanmış kapsam artık kilitli görünsün
      case HesapKapatmaSonucu.kapatildi:
        // BANT DA TAZELENİR: bugün kapatıldığında "kapanmamış günler" sayacı bir azalır.
        _kapanistanSonraTazele();
    }
  }
}
