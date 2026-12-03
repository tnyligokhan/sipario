// YENİ SİPARİŞTE YENİ MÜŞTERİ — prototip `Composer` "Yeni müşteri" formu (dilim 4, 2026-12-03).
//
// "Kişi" (ad, telefon) ve "Teslimat adresi"; numara başka müşteride kayıtlıysa "X bu numarayla
// kayıtlı · Onu seç". "Ürünlere geç" ad ve geçerli telefon olmadan çalışmaz. MÜŞTERİ KAYDI
// SİPARİŞLE BİRLİKTE yazılır (form ekranı `_kaydet`), vazgeçilen siparişte kayıt kalmaz.

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../data/outbox.dart' show phoneLast10;
import '../../theme/components/atoms.dart';
import '../../theme/icons.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import 'musteri_eylemleri.dart' show telefonE164;

/// Formun girdisi; form ekranı tutar (sipariş kaydında okunur).
class YeniMusteriTaslagi {
  YeniMusteriTaslagi({String ad = '', String telefon = '', String adres = ''})
    : ad = TextEditingController(text: ad),
      telefon = TextEditingController(text: telefon),
      adres = TextEditingController(text: adres);

  final TextEditingController ad;
  final TextEditingController telefon;
  final TextEditingController adres;

  String? get e164 => telefonE164(telefon.text);
  bool get gecerli => ad.text.trim().isNotEmpty && e164 != null;

  void dispose() {
    ad.dispose();
    telefon.dispose();
    adres.dispose();
  }
}

/// Bu numara kayıtlı bir müşteride mi? (son 10 hane, arayan tanıma kuralı)
Future<Customer?> numaraSahibi(AppDatabase db, String e164) async {
  final son10 = phoneLast10(e164);
  if (son10.length < 10) return null;
  final q =
      db.select(db.customers).join([
          innerJoin(db.customerPhones, db.customerPhones.customerId.equalsExp(db.customers.id)),
        ])
        ..where(
          db.customerPhones.phoneLast10.equals(son10) &
              db.customerPhones.deletedAt.isNull() &
              db.customers.deletedAt.isNull(),
        )
        ..limit(1);
  final r = await q.getSingleOrNull();
  return r?.readTable(db.customers);
}

class YeniMusteriFormu extends StatefulWidget {
  const YeniMusteriFormu({
    super.key,
    required this.db,
    required this.taslak,
    required this.onDevam,
    required this.onOnuSec,
    required this.onListedenSec,
  });

  final AppDatabase db;
  final YeniMusteriTaslagi taslak;
  final VoidCallback onDevam;
  final ValueChanged<Customer> onOnuSec;
  final VoidCallback onListedenSec;

  @override
  State<YeniMusteriFormu> createState() => _YeniMusteriFormuState();
}

class _YeniMusteriFormuState extends State<YeniMusteriFormu> {
  Customer? _sahip;
  String? _bakilan;

  @override
  void initState() {
    super.initState();
    _telefonDegisti();
  }

  Future<void> _telefonDegisti() async {
    final e164 = widget.taslak.e164;
    if (e164 == _bakilan) return setState(() {});
    _bakilan = e164;
    final sahip = e164 == null ? null : await numaraSahibi(widget.db, e164);
    if (!mounted || e164 != _bakilan) return;
    setState(() => _sahip = sahip);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sip;
    final tk = widget.taslak;
    final gecerli = tk.gecerli && _sahip == null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(SipSpace.govde, 8, SipSpace.govde, 32),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text('Yeni müşteri', style: SipText.sekmeBaslik.copyWith(color: t.ink)),
        ),
        const SizedBox(height: 16),
        SipFormGrubu(
          baslik: 'Kişi',
          kart: true,
          children: [
            SipFormSatiri(
              etiket: 'Ad soyad ya da işletme',
              ikon: 'UserRound',
              controller: tk.ad,
              ipucu: 'Örn. Gül Tekin',
              otomatikOdak: tk.ad.text.isEmpty,
              onChanged: (_) => setState(() {}),
            ),
            SipFormSatiri(
              etiket: 'Telefon',
              ikon: 'Phone',
              controller: tk.telefon,
              ipucu: '05xx xxx xx xx',
              klavye: TextInputType.phone,
              hata: _sahip != null ? 'Bu numara kayıtlı' : null,
              onChanged: (_) => _telefonDegisti(),
            ),
          ],
        ),
        if (_sahip != null) ...[
          const SizedBox(height: 8),
          SipDokun(
            onTap: () => widget.onOnuSec(_sahip!),
            zemin: t.butter.withValues(alpha: 0.5),
            radius: SipRadius.br20,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: _sahip!.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const TextSpan(text: ' bu numarayla kayıtlı'),
                      ],
                    ),
                    style: SipText.metin(13.5).copyWith(color: t.ink),
                  ),
                ),
                Text('Onu seç', style: SipText.metin(13, w: 700).copyWith(color: t.ink)),
                SipIcon('ChevronRight', boyut: 15, renk: t.ink),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        SipFormGrubu(
          baslik: 'Teslimat adresi',
          not: 'Müşteri kaydı siparişle birlikte açılır',
          kart: true,
          children: [
            SipFormSatiri(
              etiket: 'Adres',
              ikon: 'MapPin',
              controller: tk.adres,
              ipucu: 'Mahalle, sokak, kapı no',
            ),
          ],
        ),
        const SizedBox(height: 20),
        SipButon(
          etiket: gecerli
              ? 'Ürünlere geç'
              : (_sahip != null ? 'Bu numara kayıtlı' : 'Ad ve telefon girin'),
          sondakiIkon: gecerli ? 'ArrowRight' : null,
          yukseklik: SipButonBoy.buyuk,
          onTap: gecerli ? widget.onDevam : null,
        ),
        const SizedBox(height: 8),
        SipMetinButon(etiket: 'Listeden seç', onTap: widget.onListedenSec),
      ],
    );
  }
}
