// BAĞLANTI PENCERESİ — prototip `SyncSheet`. Bulut düğmesine dokununca açılır.
//
// İnternet yoksa yazmaya devam edilebileceğini söyler (offline-first sözü), varsa son eşitlemeyi
// ve cihazda bekleyen kayıt sayısını gösterir. "Sunucu" sözcüğü kullanıcıya gösterilmez
// (kullanıcı kararı 2026-09-29): "Her şey sunucuda" yerine "Her şey gönderildi". Prototipteki
// "Bağlantıyı kes" anahtarı prototipin deneme aracıdır, taşınmaz.

import 'package:flutter/material.dart';

import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';

/// Bulut düğmesinin noktası: çevrimdışı kırmızı, bekleyen sarı, her şey gönderildi yeşil.
enum SenkronGorunumu { gonderildi, bekliyor, cevrimdisi }

Future<void> senkronPenceresiAc(
  BuildContext context, {
  required SenkronGorunumu durum,
  required int bekleyen,
  DateTime? sonEsitleme,
  Stream<int>? bekleyenAkisi,
}) {
  return sipSheet<void>(
    context,
    baslik: 'Bağlantı',
    // BEKLEYEN SAYISI CANLI (ENVANTER B.10): pencere açıkken kayıt gönderilince sayı düşer.
    govde: (ctx) => bekleyenAkisi == null
        ? _Govde(durum: durum, bekleyen: bekleyen, sonEsitleme: sonEsitleme)
        : StreamBuilder<int>(
            stream: bekleyenAkisi,
            initialData: bekleyen,
            builder: (_, s) => _Govde(
              durum: durum,
              bekleyen: s.data ?? bekleyen,
              sonEsitleme: sonEsitleme,
            ),
          ),
  );
}

class _Govde extends StatelessWidget {
  const _Govde({required this.durum, required this.bekleyen, this.sonEsitleme});

  final SenkronGorunumu durum;
  final int bekleyen;
  final DateTime? sonEsitleme;

  String get _sonEsitlemeMetni {
    final z = sonEsitleme;
    if (z == null) return 'Henüz eşitleme yapılmadı';
    final fark = DateTime.now().difference(z);
    if (fark.inMinutes < 1) return 'Son eşitleme az önce';
    if (fark.inMinutes < 60) return 'Son eşitleme ${fark.inMinutes} dk önce';
    final y = z.toLocal();
    return 'Son eşitleme ${y.hour.toString().padLeft(2, '0')}:${y.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final cevrimdisi = durum == SenkronGorunumu.cevrimdisi;
    final baslik = cevrimdisi
        ? 'İnternet yok'
        : (bekleyen > 0 ? 'Kayıtlar gönderiliyor' : 'Her şey gönderildi');
    final alt = cevrimdisi ? 'Sipariş, teslim ve tahsilat yazmaya devam edin' : _sonEsitlemeMetni;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cevrimdisi ? t.dangerSoft : t.ton,
            borderRadius: SipRadius.br26,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Color(0x99FFFFFF), shape: BoxShape.circle),
                child: SipIcon(cevrimdisi ? 'CloudOff' : 'Cloud', boyut: 22, renk: t.ink),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(baslik, style: SipText.metin(16, w: 800).copyWith(color: t.ink)),
                    const SizedBox(height: 2),
                    Text(alt, style: SipText.metin(13).copyWith(color: t.ink2)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: Text('Cihazda bekleyen kayıt',
                    style: SipText.metin(14.5, w: 500).copyWith(color: t.ink)),
              ),
              Text('$bekleyen', style: SipText.tutar(18, w: 800).copyWith(color: t.ink)),
            ],
          ),
        ),
      ],
    );
  }
}
