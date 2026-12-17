// Sipario paylaşılan KATMANLAR — alt pencere (sheet), onay diyaloğu, toast.
// Kaynak: docs/tasarim/sipario-v2.html → `Sheet`, toast (`App` içindeki `flash`).
//
// Material'ın hazır `SnackBar`ı KULLANILMIYOR: alt çubuğu iter ve hap biçimini tutturamaz.

import 'package:flutter/material.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'atoms.dart';

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Sheet — prototip `Sheet`
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Sürükleyip kapatma eşiği (prototip: tutamaç 110 px aşağı inince kapanır).
const double kSheetKapatmaEsigi = 110;

/// Alttan açılan pencere.
///
/// * [baslik] ve [alt] (açıklama satırı) üst bölümdedir; tutamaçtan ya da başlıktan aşağı
///   sürükleyince 110 px'te kapanır. Gövdeden sürüklemek kapatmaz, gövdeyi kaydırır.
/// * İçerik kayınca başlığın altında, kaydırılacak içerik kaldıkça [altBolum]ün üstünde ince ayraç
///   belirir.
/// * [tam] true ise ekranı (durum çubuğu altı 10 px hariç) doldurur; değilse içeriğe göre büyür.
///   Pencere hiçbir zaman durum çubuğunun altına taşmaz.
/// * [klavyedeGizle] true ise klavye açıkken [altBolum] (formun Kaydet düğmesi) çizilmez
///   (kullanıcı isteği 2026-12-17): yazarken düğme klavyenin üstünde alanların yerini kapatıyordu.
///   Giriş gibi yazıp hemen gönderilen pencerelerde KAPALI kalır.
///
/// Dönüş değeri [Navigator.pop] ile verilen değerdir — `await sipSheet<int>(...)`.
Future<T?> sipSheet<T>(
  BuildContext context, {
  String? baslik,
  String? alt,
  required WidgetBuilder govde,
  WidgetBuilder? altBolum,
  bool tam = false,
  bool disariTiklaKapat = true,
  bool klavyedeGizle = false,
  Color perde = SipTokens.scrim,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: disariTiklaKapat,
    // Sürükleme penceremizin kendi üst bölümünde (eşik 110 px); Material'ınki kapalı.
    enableDrag: false,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: perde,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: _SheetCercevesi(
        baslik: baslik,
        alt: alt,
        govde: govde,
        altBolum: altBolum,
        tam: tam,
        surukle: disariTiklaKapat,
        klavyedeGizle: klavyedeGizle,
      ),
    ),
  );
}

class _SheetCercevesi extends StatefulWidget {
  const _SheetCercevesi({
    required this.baslik,
    required this.alt,
    required this.govde,
    required this.altBolum,
    required this.tam,
    required this.surukle,
    this.klavyedeGizle = false,
  });

  final String? baslik;
  final String? alt;
  final WidgetBuilder govde;
  final WidgetBuilder? altBolum;
  final bool tam;
  final bool surukle;
  final bool klavyedeGizle;

  @override
  State<_SheetCercevesi> createState() => _SheetCercevesiState();
}

class _SheetCercevesiState extends State<_SheetCercevesi> {
  final ScrollController _kaydirma = ScrollController();
  double _dy = 0;
  bool _surukleniyor = false;
  bool _ustAyrac = false;
  bool _altAyrac = false;

  @override
  void dispose() {
    _kaydirma.dispose();
    super.dispose();
  }

  bool _olcumIsle(ScrollMetricsNotification n) {
    _kenarlariGuncelle(n.metrics);
    return false;
  }

  bool _kaydirmaIsle(ScrollNotification n) {
    _kenarlariGuncelle(n.metrics);
    return false;
  }

  void _kenarlariGuncelle(ScrollMetrics m) {
    final ust = m.pixels > 2;
    final altta = m.maxScrollExtent - m.pixels > 2;
    if (ust != _ustAyrac || altta != _altAyrac) {
      setState(() {
        _ustAyrac = ust;
        _altAyrac = altta;
      });
    }
  }

  void _surukleBasla(DragStartDetails _) => setState(() => _surukleniyor = true);

  void _surukle(DragUpdateDetails d) =>
      setState(() => _dy = (_dy + d.delta.dy).clamp(0, double.infinity));

  void _surukleBitir(DragEndDetails d) {
    final hiz = d.primaryVelocity ?? 0;
    if (_dy > kSheetKapatmaEsigi || hiz > 900) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _surukleniyor = false;
      _dy = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final mq = MediaQuery.of(context);
    // useSafeArea üst boşluğu zaten düşüyor; prototip durum çubuğunun altında 10 px daha bırakır.
    final enCok = mq.size.height - mq.padding.top - 10 - mq.viewInsets.bottom;
    final altBosluk = mq.padding.bottom;
    // Klavye açıkken formun alt bölümü gizlenir ([sipSheet] `klavyedeGizle`).
    final altYok = widget.altBolum == null ||
        (widget.klavyedeGizle && MediaQuery.viewInsetsOf(context).bottom > 0);

    final ust = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: widget.surukle ? _surukleBasla : null,
      onVerticalDragUpdate: widget.surukle ? _surukle : null,
      onVerticalDragEnd: widget.surukle ? _surukleBitir : null,
      child: AnimatedContainer(
        duration: SipHareket.sure(context, const Duration(milliseconds: 200)),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: _ustAyrac ? t.line : Colors.transparent),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 24,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(color: t.line2, borderRadius: SipRadius.brHap),
                ),
              ),
            ),
            if (widget.baslik != null)
              _SheetBaslik(baslik: widget.baslik!, alt: widget.alt)
            else
              const SizedBox(height: 12),
          ],
        ),
      ),
    );

    final govde = NotificationListener<ScrollMetricsNotification>(
      onNotification: _olcumIsle,
      child: NotificationListener<ScrollNotification>(
        onNotification: _kaydirmaIsle,
        child: SingleChildScrollView(
          controller: _kaydirma,
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            SipSpace.sheet,
            4,
            SipSpace.sheet,
            altYok ? SipSpace.sheet + altBosluk : SipSpace.sheet,
          ),
          child: Builder(builder: widget.govde),
        ),
      ),
    );

    final alt = altYok
        ? null
        : AnimatedContainer(
            duration: SipHareket.sure(context, const Duration(milliseconds: 200)),
            padding: EdgeInsets.fromLTRB(SipSpace.sheet, 12, SipSpace.sheet, 28 + altBosluk),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: _altAyrac ? t.line : Colors.transparent),
              ),
            ),
            child: Builder(builder: widget.altBolum!),
          );

    final pencere = Container(
      width: double.infinity,
      height: widget.tam ? enCok : null,
      constraints: BoxConstraints(maxHeight: enCok),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: SipRadius.sheetUst,
        boxShadow: t.koyu ? null : SipGolge.sheet,
      ),
      child: Column(
        mainAxisSize: widget.tam ? MainAxisSize.max : MainAxisSize.min,
        children: [
          ust,
          if (widget.tam) Expanded(child: govde) else Flexible(child: govde),
          ?alt,
        ],
      ),
    );

    return AnimatedContainer(
      duration: _surukleniyor
          ? Duration.zero
          : SipHareket.sure(context, const Duration(milliseconds: 280)),
      curve: SipHareket.egri,
      transform: Matrix4.translationValues(0, _dy, 0),
      child: pencere,
    );
  }
}

/// Başlık + açıklama + kapat düğmesi (prototip `px-6 pt-3 pb-4`).
class _SheetBaslik extends StatelessWidget {
  const _SheetBaslik({required this.baslik, this.alt});

  final String baslik;
  final String? alt;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(SipSpace.sheet, 12, SipSpace.sheet, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: SipText.sheetBaslik.copyWith(color: t.ink)),
                if (alt != null) ...[
                  const SizedBox(height: 4),
                  Text(alt!, style: SipText.sheetAlt.copyWith(color: t.muted)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          SipIkonButon(
            ikon: SipIcons.x,
            cap: 36,
            tur: SipYuvarlakTur.hayalet,
            etiket: 'Kapat',
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Onay diyaloğu
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// İki düğmeli onay. `true` döndüyse kullanıcı onayladı.
/// [tehlike] true ise onay düğmesi kırmızı olur (silme, iptal, çıkış).
Future<bool> sipOnay(
  BuildContext context, {
  required String baslik,
  String? mesaj,
  String onayEtiketi = 'Onayla',
  String vazgecEtiketi = 'Vazgeç',
  bool tehlike = false,
}) async {
  final t = context.sip;
  final sonuc = await showDialog<bool>(
    context: context,
    barrierColor: SipTokens.scrim,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Material(
            color: t.surface,
            borderRadius: SipRadius.br26,
            child: Padding(
              padding: const EdgeInsets.all(SipSpace.sheet),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(baslik, style: SipText.sheetBaslik.copyWith(color: t.ink)),
                  if (mesaj != null) ...[
                    const SizedBox(height: 8),
                    Text(mesaj, style: SipText.diyalogMesaj.copyWith(color: t.muted)),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: SipButon(
                          etiket: vazgecEtiketi,
                          tur: SipButonTuru.ikincil,
                          onTap: () => Navigator.of(ctx).pop(false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SipButon(
                          etiket: onayEtiketi,
                          tur: tehlike ? SipButonTuru.tehlike : SipButonTuru.birincil,
                          onTap: () => Navigator.of(ctx).pop(true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return sonuc ?? false;
}

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Toast — prototip `flash`
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// Kısa bildirim hapı: solda yuvarlak ikon, 2,4 sn durur.
///
/// Konum: alt çubuğun üstünde; alt pencere (sheet) açıkken ekranın ÜSTÜNDE çıkar ki pencere
/// onu örtmesin (prototip). [hata] true ise beyaz zemin, kırmızı ikon ve ince kırmızı halka.
/// Üst üste çağrılırsa öncekini düşürür.
class SipToast {
  SipToast._();

  static OverlayEntry? _acik;
  static int _sira = 0;

  static void goster(
    BuildContext context,
    String mesaj, {
    String? ikon,
    bool hata = false,
    bool? ustte,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _acik?.remove();
    _acik = null;
    final benimSiram = ++_sira;

    final t = context.sip;
    final mq = MediaQuery.of(context);
    final yukarida = ustte ?? (ModalRoute.of(context) is PopupRoute);
    final girdi = OverlayEntry(
      builder: (ctx) => Positioned(
        left: 16,
        right: 16,
        top: yukarida ? mq.padding.top + 10 : null,
        bottom: yukarida ? null : 104 + mq.padding.bottom,
        child: IgnorePointer(
          child: Center(
            child: _ToastGovde(
              mesaj: mesaj,
              ikon: ikon ?? (hata ? 'TriangleAlert' : 'Check'),
              hata: hata,
              t: t,
              yukarida: yukarida,
            ),
          ),
        ),
      ),
    );
    _acik = girdi;
    overlay.insert(girdi);

    Future.delayed(const Duration(milliseconds: 2400), () {
      if (_sira != benimSiram) return; // araya yeni toast girdi
      girdi.remove();
      if (identical(_acik, girdi)) _acik = null;
    });
  }

  /// Ekran kapanırken açık toast varsa temizle (yetim OverlayEntry bırakma).
  static void temizle() {
    _acik?.remove();
    _acik = null;
    _sira++;
  }
}

class _ToastGovde extends StatefulWidget {
  const _ToastGovde({
    required this.mesaj,
    required this.ikon,
    required this.hata,
    required this.t,
    required this.yukarida,
  });

  final String mesaj;
  final String ikon;
  final bool hata;
  final SipTokens t;
  final bool yukarida;

  @override
  State<_ToastGovde> createState() => _ToastGovdeState();
}

class _ToastGovdeState extends State<_ToastGovde> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: SipHareket.toast,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SipHareket.azaltilmis(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final zemin = widget.hata ? t.surface : t.toastFill;
    final murekkep = widget.hata ? t.ink : t.toastInk;
    return FadeTransition(
      opacity: _c,
      child: SlideTransition(
        position: Tween(
          begin: Offset(0, widget.yukarida ? -0.25 : 0.25),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut)),
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
            decoration: BoxDecoration(
              color: zemin,
              borderRadius: SipRadius.br26,
              border: widget.hata ? Border.all(color: t.danger.withValues(alpha: 0.3)) : null,
              boxShadow: SipGolge.lift,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: widget.hata ? t.danger : t.butter,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: SipIcon(
                    widget.ikon,
                    boyut: 15,
                    kalinlik: 2.4,
                    renk: widget.hata ? t.durumInk : t.butterInk,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    widget.mesaj,
                    style: SipText.toast.copyWith(color: murekkep),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
