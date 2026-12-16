package com.sipario.app

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteException
import android.util.Log

/**
 * Arayan tanımanın veri yolu. Drift'in yazdığı SQLite dosyasını doğrudan açar.
 *
 * Buradaki her satır 1 saniyelik bütçeye karşı yazıldı:
 *  - Flutter engine başlatılmaz (soğuk başlangıç 1-2 sn alır, bütçeyi tek başına yer).
 *  - Ağ çağrısı yoktur.
 *  - Sorgu `phone_last10` indeksinden tek okumadır; JOIN yalnız birincil anahtar üzerinden.
 *  - Bakiye toplanmaz, okuma-modeli önbellek sütunundan okunur (kaynak defterdir).
 */
object CustomerLookup {

    const val DB_NAME = "sipario.db"
    private const val TAG = "SiparioLookup"

    data class Customer(
        val name: String,
        val address: String?,
        val balanceKurus: Long,
        val note: String?,
        /** `customers.code`; prototipte adın altında `#1297`. */
        val kod: Long? = null,
        /** Birincil adresin ilçesi (`customer_addresses.region`). */
        val ilce: String? = null,
        /** Birincil adresin konumu kayıtlı mı. */
        val konumVar: Boolean = false,
        /** Müşterinin EN SON siparişi; hiç siparişi yoksa null (kartta satır çizilmez). */
        val sonSiparis: SonSiparis? = null,
        /** Zengin bölümler (dilim 10); okunamazsa boş, kart eski hâliyle çizilir. */
        val ayrinti: CallerAyrinti.Ayrinti = CallerAyrinti.Ayrinti(),
    )

    /**
     * Kartta gösterilen son sipariş özeti (2026-07-27 saha bulgusu: arayan tanınıyordu ama
     * kartta siparişinin ne durumda olduğu HİÇ yazmıyordu — bayi "geldi mi, yolda mı" sorusuna
     * telefonda cevap veremiyordu).
     *
     * Sipariş KALEMLERİ bilerek çekilmez: `order_lines` üzerinde `order_id` indeksi YOKTUR ve
     * çağrı anındaki bütçe 1 saniyedir. Bayinin telefonda ihtiyaç duyduğu bilgi durum ve
     * zamandır; kalem dökümü kartın "Sipariş Oluştur"/"Defteri Aç" düğmesinin arkasındadır.
     */
    data class SonSiparis(
        /** `open` | `delivered` | `cancelled` (orders.status önbelleği). */
        val durum: String,
        /** Kuryeye atanmış mı — `open` sipariş atanmışsa "Yolda"dır. */
        val kuryede: Boolean,
        /** ISO8601; gösterime [CallerCard.sonSiparisSatiri] çevirir. */
        val occurredAt: String,
        /** `orders.code`; prototipin "#1043 · teslim edildi" satırı. */
        val kod: Long? = null,
    )

    /**
     * Türkiye'de aynı numara +905321234567 / 05321234567 / 5321234567 biçimlerinde gelir.
     * Son 10 hane bu üç biçimde de aynıdır ve ülke içinde tekildir; eşleştirmeyi buna dayandırıyoruz.
     * Gizli/bilinmeyen numaralarda handle boş gelir — çağıran tarafın bunu ayırt etmesi gerekir.
     */
    fun last10(raw: String): String {
        val digits = raw.filter(Char::isDigit)
        return if (digits.length >= 10) digits.takeLast(10) else digits
    }

    fun find(context: Context, rawPhone: String): Customer? {
        val key = last10(rawPhone)
        if (key.length < 10) return null

        val file = context.getDatabasePath(DB_NAME)
        if (!file.exists()) {
            Log.w(TAG, "veritabani yok, ilk kurulum tamamlanmamis olabilir")
            return null
        }

        val db = openForRead(file.absolutePath) ?: return null
        try {
            // ADRES `customer_addresses`'ten okunur (2026-07-22 SAHA BULGUSU): Faz 2 adresi ayrı
            // tabloya taşıdı; taze kurulumda customers.address kolonu HİÇ YOKTUR — eski `c.address`
            // sorgusu "no such column" ile patlayıp HER aramada null dönüyordu (kart hep "kayıtsız").
            // Alt sorgu birincil (yoksa ilk) arşivsiz adresi seçer; arşivli müşteri/telefon eşleşmez.
            db.rawQuery(
                """
                SELECT c.name, a.address_text, c.balance_kurus, c.note, c.id, c.code,
                       a.region, a.lat, a.lng
                FROM customer_phones p
                JOIN customers c ON c.id = p.customer_id
                LEFT JOIN customer_addresses a ON a.id = (
                    SELECT a2.id FROM customer_addresses a2
                    WHERE a2.customer_id = c.id AND a2.deleted_at IS NULL
                    ORDER BY a2.is_primary DESC LIMIT 1)
                WHERE p.phone_last10 = ? AND p.deleted_at IS NULL AND c.deleted_at IS NULL
                LIMIT 1
                """.trimIndent(),
                arrayOf(key)
            ).use { cursor ->
                if (!cursor.moveToFirst()) return null
                val musteriId = cursor.getString(4)
                return Customer(
                    name = cursor.getString(0),
                    address = if (cursor.isNull(1)) null else cursor.getString(1),
                    balanceKurus = cursor.getLong(2),
                    note = if (cursor.isNull(3)) null else cursor.getString(3),
                    kod = if (cursor.isNull(5)) null else cursor.getLong(5),
                    ilce = if (cursor.isNull(6)) null else cursor.getString(6),
                    konumVar = !cursor.isNull(7) && !cursor.isNull(8),
                    sonSiparis = sonSiparis(db, musteriId),
                    ayrinti = CallerAyrinti.oku(db, key, musteriId, CallerAyrinti.yetkiOku(context)),
                )
            }
        } catch (e: SQLiteException) {
            Log.e(TAG, "sorgu basarisiz: ${e.javaClass.simpleName}")
            return null
        } finally {
            db.close()
        }
    }

    /**
     * Müşterinin son siparişi — tek satır. Sıralama `(occurred_at DESC, id DESC)`, yani Dart
     * tarafındaki `cagri_cozumleyici._sonHareket` ile AYNI anahtar: iki yüzey aynı siparişi
     * göstersin.
     *
     * Tablo yoksa (eski şemalı cihaz) sessizce null döner — kartın geri kalanı çizilmeye
     * devam eder; arayan tanıma son sipariş satırı yüzünden ASLA kaybedilmez.
     */
    private fun sonSiparis(db: SQLiteDatabase, customerId: String): SonSiparis? = try {
        db.rawQuery(
            """
            SELECT status, assigned_user_id, occurred_at, code
            FROM orders
            WHERE customer_id = ? AND deleted_at IS NULL
            ORDER BY occurred_at DESC, id DESC
            LIMIT 1
            """.trimIndent(),
            arrayOf(customerId),
        ).use { imlec ->
            if (!imlec.moveToFirst()) null
            else SonSiparis(
                durum = imlec.getString(0) ?: "open",
                kuryede = !imlec.isNull(1),
                occurredAt = imlec.getString(2) ?: "",
                kod = if (imlec.isNull(3)) null else imlec.getLong(3),
            )
        }
    } catch (e: SQLiteException) {
        Log.w(TAG, "son siparis sorgusu basarisiz: ${e.javaClass.simpleName}")
        null
    }

    /**
     * Drift WAL modunda çalışır. Salt-okunur açış, -wal dosyası kurtarma gerektirdiğinde
     * "attempt to write a readonly database" ile patlayabilir; bu durumda okuma-yazma açıp
     * yalnız okuruz. Yazma yolu hiçbir zaman buradan geçmez.
     *
     * `internal`: [CallerCard.muafMi] de aynı düşüş zincirini kullanır — çağrı anında iki ayrı
     * açış kalıbı taşımak, birinin WAL kurtarma düşüşünü unutması demek olurdu.
     */
    internal fun openForRead(path: String): SQLiteDatabase? {
        try {
            return SQLiteDatabase.openDatabase(path, null, SQLiteDatabase.OPEN_READONLY)
        } catch (e: SQLiteException) {
            Log.w(TAG, "salt-okunur acilis basarisiz, okuma-yazma deneniyor")
        }
        return try {
            SQLiteDatabase.openDatabase(path, null, SQLiteDatabase.OPEN_READWRITE)
        } catch (e: SQLiteException) {
            Log.e(TAG, "veritabani acilamadi: ${e.javaClass.simpleName}")
            null
        }
    }
}
