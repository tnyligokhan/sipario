// GÜNCELLEMEDEN SONRAKİ YENİLİK PENCERESİ (kullanıcı isteği 2026-12-31).
//
// Sürüm notları menünün dibindeydi ve kimse bulamıyordu. Ana sayfaya kart konmadı (kullanıcı
// kararı); yeni sürümle ilk açılışta notlar alttan bir pencerede BİR KEZ açılır.
//
// ARAYA GİRMEZ: üstte başka bir sayfa ya da pencere varsa (çağrıdan ya da bildirimden açılış) ve
// ana ekranın rehber turu oynayacaksa beklenir, uygulama yeniden öne gelince tekrar denenir.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../guncelleme/surum_notlari.dart';
import '../../guncelleme/yenilik_deposu.dart';
import '../../rehber/rehber_deposu.dart';
import '../../rehber/rehber_modeli.dart';
import '../../theme/components/atoms.dart';
import '../../theme/components/overlays.dart';
import '../../theme/tokens.dart';
import 'surum_notlari_ekrani.dart';

/// Açılıştan sonra beklenen süre: bekleyen çağrı ya da bildirim kendi sayfasını önce açsın.
const Duration kYenilikGecikmesi = Duration(milliseconds: 900);

/// Kabuğu sarar, gerektiğinde pencereyi açar. Kendisi hiçbir şey çizmez.
class YenilikKapisi extends StatefulWidget {
  const YenilikKapisi({super.key, required this.child});

  final Widget child;

  @override
  State<YenilikKapisi> createState() => _YenilikKapisiState();
}

class _YenilikKapisiState extends State<YenilikKapisi> with WidgetsBindingObserver {
  final YenilikDeposu _depo = yenilikDeposu;
  Timer? _sayac;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _depo.addListener(_kur);
    _kur();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _kur();
    } else {
      _sayac?.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _depo.removeListener(_kur);
    _sayac?.cancel();
    super.dispose();
  }

  void _kur() {
    _sayac?.cancel();
    if (_depo.pencereGerekli) _sayac = Timer(kYenilikGecikmesi, _ac);
  }

  Future<void> _ac() async {
    if (!mounted || !_depo.pencereGerekli) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    if (rehberDeposu.otomatikOynarMi(RehberYuzey.ana)) return;
    unawaited(_depo.pencereGosterildi());
    final not = kSurumNotlari.first;
    final tumu = await sipSheet<bool>(
      context,
      baslik: 'Uygulama yenilendi',
      alt: 'Sürüm ${not.surum} · ${not.tarih}',
      govde: (_) => SurumMaddeleri(maddeler: not.maddeler),
      altBolum: (ctx) => Row(
        children: [
          Expanded(
            child: SipButon(
              etiket: 'Önceki sürümler',
              tur: SipButonTuru.ikincil,
              onTap: () => Navigator.of(ctx).pop(true),
            ),
          ),
          const SizedBox(width: SipSpace.sm),
          Expanded(
            child: SipButon(etiket: 'Tamam', onTap: () => Navigator.of(ctx).pop(false)),
          ),
        ],
      ),
    );
    if (tumu == null) return; // dışına dokunup kapattı: menüde "Yeni" durur
    unawaited(_depo.okundu()); // sayfa disk yazımını beklemesin
    if (!tumu || !mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SurumNotlariEkrani()));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
