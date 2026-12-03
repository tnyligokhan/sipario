// KURYEYE VER penceresinin satırları — kişi seçimi ve isteğe bağlı ek sipariş.

part of 'kuryeye_ver_sheet.dart';

class _KisiSatiri extends StatelessWidget {
  const _KisiSatiri({
    required this.ad,
    required this.alt,
    required this.secili,
    required this.oneri,
    required this.onTap,
    this.suAnda,
  });

  final String ad;
  final String alt;
  final bool secili;
  final bool oneri;
  final String? suAnda;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final yazi = secili ? Colors.white : t.ink;
    return Semantics(
      button: true,
      selected: secili,
      child: SipDokun(
        onTap: onTap,
        zemin: secili ? t.hero : t.surface,
        radius: const BorderRadius.all(Radius.circular(22)),
        kenarlik: secili ? null : Border.all(color: t.line),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: secili ? t.butter : null,
                shape: BoxShape.circle,
                border: secili ? null : Border.all(color: t.line2, width: 2),
              ),
              child: secili ? SipIcon('Check', boyut: 14, kalinlik: 3, renk: t.butterInk) : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          ad,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SipText.metin(16, w: 800).copyWith(color: yazi),
                        ),
                      ),
                      if (oneri) ...[
                        const SizedBox(width: 8),
                        SipPil(etiket: 'Öneri', renk: t.butterInk, zemin: t.butter),
                      ],
                      if (suAnda != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          suAnda!,
                          style: SipText.metin(
                            11.5,
                            w: 700,
                          ).copyWith(color: secili ? Colors.white.withValues(alpha: 0.6) : t.faint),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    alt,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SipText.metin(
                      12.5,
                    ).copyWith(color: secili ? Colors.white.withValues(alpha: 0.65) : t.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EkSatir extends StatelessWidget {
  const _EkSatir({
    required this.ad,
    required this.alt,
    required this.tutar,
    required this.secili,
    required this.onTap,
  });

  final String ad;
  final String alt;
  final int tutar;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    return Semantics(
      checked: secili,
      child: SipDokun(
        onTap: onTap,
        radius: SipRadius.br18,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: secili ? t.hero : null,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                border: secili ? null : Border.all(color: t.line2, width: 2),
              ),
              child: secili ? SipIcon('Check', boyut: 14, kalinlik: 3, renk: t.butter) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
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
            Text(sipPara(tutar), style: SipText.tutar(14, w: 800).copyWith(color: t.ink)),
          ],
        ),
      ),
    );
  }
}
