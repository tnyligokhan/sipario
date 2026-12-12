// Ara tahsilatın saat biçimi. Eski Gün Sonu kart parçaları (veresiye, ara tahsilat ve arşiv
// kartları) Kasa yeniden tasarımında (2026-12-12) yerini Kasa ekranının kendi parçalarına bıraktı.

import '../../data/tr_gun.dart';

/// UTC damgadan TR saati ("14:30"). Kaydırma `data/tr_gun.dart`taki TEK sabitten gelir —
/// elle yazılmış ikinci bir "+3", aynı tahsilatı iki farklı güne düşürmenin kısa yoludur.
String araTahsilatSaati(DateTime utc) {
  final tr = utc.toUtc().add(kTrOffset);
  return '${tr.hour.toString().padLeft(2, '0')}:${tr.minute.toString().padLeft(2, '0')}';
}
