// Siparişler ekranının parçaları — kurye süzgeci ve tutamaç tercihi. Eski liste gövdesi
// (`SiparisListesi`) dilim 5'te kalktı; liste artık `siparis_karti.dart` kartlarını çizer.
// `order_list_screen.dart` 500 satır sınırını aştığı için buraya ayrıldı; ekran yalnız DURUM ve
// akış birleştirmesi yapar, çizim burada.

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../../theme/components/overlays.dart';
import '../../theme/icons.dart';
import 'order_queries.dart';
import 'order_sheets.dart' show SecimSatiri;

/// Kurye süzgeci sheet'inin "hepsi" yanıtı. `null` VAZGEÇMEK demektir; ikisi ayrı olmalı,
/// yoksa sheet'i kapatan kullanıcının süzgeci sessizce sıfırlanırdı.
const String kTumKuryeler = '__tumu__';

/// Kurye süzgecinde listelenecek kişiler.
///
/// `watchAktifKuryeler` (team.dart) YALNIZ `role = 'kurye'` döner; kullanıcının açık notu ise
/// "patronun kendisi de aslında bir kurye olarak görünmeli" — tek/iki kişilik bayide teslimatı
/// patron yapar ve siparişler ona atanır. Bu yüzden süzgeç adayları aktif patron/operator/kurye
/// kullanıcılarının HEPSİDİR.
///
/// ATAMA SORGUSU DA ARTIK AYNI KÜMEYE BAKIYOR (2026-08-20, `watchAtamaHedefleri`): bu doc bir
/// tur boyunca "atama hâlâ yalnız kuryeler" diyordu ve o cümle artık yanlış. İki sorgu ayrı
/// duruyor çünkü biri PASİFLERİ de kapsayabilecek bir görüntüleme süzgeci, öteki bir yazma
/// hedefidir; ama ikisi de rolle sınırlı değildir.
Stream<List<User>> watchKuryeSuzgecAdaylari(AppDatabase db) => (db.select(db.users)
      ..where((t) => t.status.equals('active'))
      ..where((t) => t.role.isIn(const ['kurye', 'patron', 'operator']))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]))
    .watch();

/// Kurye süzgeci kime görünür? Yalnız PATRONA (kurye zaten kendi işini görür, ona süzgeç
/// gürültüdür). Rol `sync_meta.user_role`dan gelir — giriş yanıtı yazar, senkron tazeler.
///
/// Operatöre de açmak istenirse tek satır: `rol == 'patron' || rol == 'operator'`. Bilerek
/// yapılmadı — talep "patron" diyor, kapı gereğinden geniş açılmıyor.
bool kuryeSuzgeciGorunur(String? rol) => rol == 'patron';

/// Seçili süzgecin başlıkta görünen adı. Seçim yoksa nötr "Kurye".
String kuryeSuzgecEtiketi(String? seciliId, List<User> adaylar) {
  if (seciliId == null) return 'Kurye';
  if (seciliId == kAtanmamisKurye) return 'Atanmamış';
  for (final u in adaylar) {
    if (u.id == seciliId) return u.name;
  }
  return 'Kurye'; // kullanıcı listeden düşmüş (pasifleşmiş) — etiket uydurulmaz
}

/// Sürükle-bırak tutamacının tarafı — `true` SAĞ (varsayılan), `false` SOL.
///
/// SAHA HATASI 4: tasarım tutamacı sola koyuyordu; telefonu sağ eliyle tutan bayinin başparmağı
/// ekranın soluna yetişmiyor. Varsayılan SAĞ, sol elini kullananlar için tercih [ElleBant]ta.
///
/// KALICIDIR: değeri `tutamac_deposu.dart` diske yazar ve açılışta (`main.dart`) buraya basar.
/// Değişken o okumanın RAM'deki aynasıdır — ekranlar senkron okumak zorunda (build sırasında
/// `await` edilemez), disk erişimi açılışta bir kez olur.
///
/// Bu dosya depoyu İMPORT ETMEZ (tersi geçerli): çizim katmanı `dart:io`ya bağlanmasın, widget
/// testleri platform kanalı olmadan koşabilsin.
bool tutamacSagdaTercihi = true;

// ═══════════════════════════════════════════════════════════════════════════════════════════
// Kurye süzgeci sheet'i — saha hatası 6
// ═══════════════════════════════════════════════════════════════════════════════════════════

/// "Kuryeye Göre" sheet'i. Dönen değer: [kTumKuryeler] · kullanıcı id'si · [kAtanmamisKurye];
/// `null` = vazgeçildi.
///
/// Patronun kendisi de listede durur (kullanıcı kararı) — tek kişilik bayide teslimatı o yapar
/// ve siparişler ona atanır; onu listeden çıkarmak kendi işini süzemez hâle getirirdi.
Future<String?> kuryeSuzgecSheet(
  BuildContext context, {
  required List<User> adaylar,
  required String? seciliId,
}) =>
    sipSheet<String>(
      context,
      baslik: 'Kuryeye Göre',
      govde: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SecimSatiri(
            etiket: 'Tüm kuryeler',
            ikon: SipIcons.users,
            secili: seciliId == null,
            onTap: () => Navigator.of(ctx).pop(kTumKuryeler),
          ),
          for (final k in adaylar)
            SecimSatiri(
              etiket: k.name,
              ikon: SipIcons.truck,
              secili: k.id == seciliId,
              onTap: () => Navigator.of(ctx).pop(k.id),
            ),
          SecimSatiri(
            etiket: 'Atanmamış',
            ikon: SipIcons.user,
            secili: seciliId == kAtanmamisKurye,
            onTap: () => Navigator.of(ctx).pop(kAtanmamisKurye),
          ),
        ],
      ),
    );
