// "Siparişi kontrol et" penceresinin 2×2 kurye seçimi ("Kim götürecek").

part of 'siparis_kontrol_penceresi.dart';

class _KuryeIzgarasi extends StatelessWidget {
  const _KuryeIzgarasi({required this.s});

  final KuryeSecimi s;

  @override
  Widget build(BuildContext context) {
    final secenekler = <(String?, String, String, String)>[
      (null, 'Sonra seçerim', 'Siparişler listesinde bekler', 'Clock'),
      for (final k in s.kuryeler)
        if (k.id != s.benId)
          (
            k.id,
            k.name.trim().split(RegExp(r'\s+')).first,
            (s.acikSayilari[k.id] ?? 0) > 0
                ? '${s.acikSayilari[k.id]} açık siparişi var'
                : 'Elinde sipariş yok',
            'Moped',
          ),
      if (s.benId != null) (s.benId, 'Ben götürürüm', 'Kasa size yazılır', 'UserRound'),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.9,
      children: [
        for (final (id, ad, alt, ikon) in secenekler)
          _KuryeKutusu(
            ad: ad,
            alt: alt,
            ikon: ikon,
            secili: s.secili() == id,
            onTap: () => s.sec(id),
          ),
      ],
    );
  }
}

class _KuryeKutusu extends StatelessWidget {
  const _KuryeKutusu({
    required this.ad,
    required this.alt,
    required this.ikon,
    required this.secili,
    required this.onTap,
  });

  final String ad;
  final String alt;
  final String ikon;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final yazi = secili ? Colors.white : t.ink;
    return Semantics(
      button: true,
      selected: secili,
      label: ad,
      excludeSemantics: true,
      child: SipDokun(
        onTap: onTap,
        zemin: secili ? t.hero : t.bg,
        radius: SipRadius.br20,
        kenarlik: secili ? null : Border.all(color: t.line),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SipIcon(ikon, boyut: 17, renk: yazi),
                const Spacer(),
                if (secili)
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.butter, shape: BoxShape.circle),
                    child: SipIcon('Check', boyut: 12, kalinlik: 3, renk: t.butterInk),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              ad,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.metin(14, w: 700).copyWith(color: yazi),
            ),
            Text(
              alt,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SipText.metin(
                11.5,
              ).copyWith(color: secili ? Colors.white.withValues(alpha: 0.6) : t.muted),
            ),
          ],
        ),
      ),
    );
  }
}
