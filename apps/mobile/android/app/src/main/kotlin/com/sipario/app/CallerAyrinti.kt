package com.sipario.app

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteException
import android.util.Log
import org.json.JSONObject
import java.io.File
import java.time.Instant
import java.time.ZoneOffset
import java.time.format.DateTimeFormatter

/**
 * Yerli çağrı kartının ZENGİN BÖLÜMLERİ (dilim 10, prototip CallScreen): açık sipariş ve
 * kuryesi, her zamanki sipariş, son hesap hareketleri, bugün kaçıncı araması, kara liste.
 *
 * Dart `lib/screens/cagri/cagri_ayrinti.dart` ile AYNI kurallar (iki kart aynı müşteride aynı
 * şeyi söylemeli): açık sipariş teslim/iptal dışındaki en yeni sipariştir; her zamanki son
 * TESLİM EDİLMİŞ siparişin satıştaki kalemleridir (pasif/silinmiş ürün atlanır, özel fiyat
 * uygulanır); hareketler en yeni üç defter kaydıdır.
 *
 * BÜTÇE: her sorgu dizinlidir (`idx_orders_customer_occurred`, `idx_order_lines_order`,
 * `idx_ledger_customer_occurred`, `idx_call_logs_last10`). Okuma [CustomerLookup.find] ile
 * AYNI bağlantıda yapılır, ikinci açılış yoktur.
 *
 * ÇÖKMEZ: her parça kendi try'ındadır; bir sorgu patlarsa o bölüm boş kalır, arayan tanıma
 * asla kaybedilmez. KVKK: log yalnız arıza türünü yazar.
 */
object CallerAyrinti {

    private const val TAG = "SiparioAyrinti"

    data class AcikSiparis(
        val kod: Long?,
        val ozet: String,
        val tutarKurus: Long,
        val occurredAt: String,
        /** Kuryeye verilmişse kuryenin adı; null = henüz kuryeye verilmedi. */
        val kuryeAdi: String?,
        val kuryeTelefonu: String?,
        /** Sipariş bu telefonu kullanan kişide (kurye kendi siparişine bakıyor). */
        val sizde: Boolean,
    ) {
        val kuryeAranabilir: Boolean get() = !sizde && !kuryeTelefonu.isNullOrBlank()
    }

    data class Kalem(val ad: String, val adet: Long, val birimKurus: Long, val ozelFiyat: Boolean) {
        val toplamKurus: Long get() = birimKurus * adet
    }

    data class Hareket(
        val tarih: String,
        val etiket: String,
        val tutarKurus: Long,
        val borc: Boolean,
        /** `payment_type` (nakit · kart · havale · veresiye); yoksa null. */
        val odemeTuru: String? = null,
    ) {
        /** Prototip `PAY[..].label`; türü yoksa "ödeme" ("23 Kas · Havale"). Dart aynası. */
        val odemeEtiketi: String get() = when (odemeTuru) {
            "nakit" -> "Nakit"
            "kart" -> "Kart"
            "havale" -> "Havale"
            "veresiye" -> "Veresiye"
            else -> "ödeme"
        }
    }

    data class Ayrinti(
        val acikSiparis: AcikSiparis? = null,
        val herZamanki: List<Kalem> = emptyList(),
        val hareketler: List<Hareket> = emptyList(),
        val sonOdeme: Hareket? = null,
        /** Bu numaradan bugün kayda geçmiş gelen arama (çalan çağrı henüz kayıtta değildir). */
        val oncekiArama: Int = 0,
        val karaListede: Boolean = false,
    ) {
        val herZamankiToplamKurus: Long get() = herZamanki.sumOf { it.toplamKurus }
        val bosMu: Boolean
            get() = acikSiparis == null && herZamanki.isEmpty() && hareketler.isEmpty() &&
                oncekiArama == 0 && !karaListede
    }

    /**
     * Kartın görebileceği veri — Dart `RolYetkileri`nin aynası, [YETKI_DOSYA] düz metninden.
     * Dosya yoksa yetkiye bağlı bölümler ÇİZİLMEZ: kişinin göremeyeceği veriyi göstermektense
     * eksik göstermek yeğdir (dosya ilk girişte yazılır).
     */
    data class Yetki(
        val defter: Boolean,
        val siparis: Boolean,
        val benimId: String?,
        /** Kayıtsız numarada "Kişisel numara, bir daha gösterme" (patron). */
        val muaf: Boolean = false,
    )

    /** `kKartYetkiDosyaAdi` aynası (lib/screens/cagri/kart_yetki_dosyasi.dart). */
    const val YETKI_DOSYA = "sipario_kart_yetki.txt"

    fun yetkiOku(context: Context): Yetki {
        val kapali = Yetki(defter = false, siparis = false, benimId = null)
        val dizin = context.getDatabasePath(CustomerLookup.DB_NAME).parentFile ?: return kapali
        val dosya = File(dizin, YETKI_DOSYA)
        val satirlar = runCatching {
            if (!dosya.exists()) null else dosya.readLines()
        }.getOrElse {
            Log.w(TAG, "kart yetkisi okunamadi: ${it.javaClass.simpleName}")
            null
        } ?: return kapali
        val alan = satirlar.mapNotNull { s ->
            val i = s.indexOf('=')
            if (i <= 0) null else s.substring(0, i).trim() to s.substring(i + 1).trim()
        }.toMap()
        return Yetki(
            defter = alan["defter"] == "1",
            siparis = alan["siparis"] == "1",
            benimId = alan["benim"]?.takeIf { it.isNotEmpty() },
            muaf = alan["muaf"] == "1",
        )
    }

    /** Kayıtlı müşterinin bütün bölümleri. */
    fun oku(db: SQLiteDatabase, last10: String, musteriId: String, yetki: Yetki): Ayrinti =
        Ayrinti(
            acikSiparis = guvenli("acik") { acikSiparis(db, musteriId, yetki.benimId) },
            herZamanki = if (yetki.siparis) guvenli("her zamanki") { herZamanki(db, musteriId) } ?: emptyList() else emptyList(),
            hareketler = if (yetki.defter) guvenli("hareket") { hareketler(db, musteriId, odeme = false, adet = 3) } ?: emptyList() else emptyList(),
            sonOdeme = if (yetki.defter) guvenli("odeme") { hareketler(db, musteriId, odeme = true, adet = 1).firstOrNull() } else null,
            oncekiArama = guvenli("arama") { bugunkuArama(db, last10) } ?: 0,
            // Ayrı sorgu: kolon eski şemada yoksa yalnız rozet düşer, müşteri tanıma düşmez.
            karaListede = guvenli("kara liste") {
                db.rawQuery("SELECT blacklisted_at FROM customers WHERE id = ? LIMIT 1", arrayOf(musteriId))
                    .use { c -> c.moveToFirst() && !c.isNull(0) }
            } ?: false,
        )

    /** Kayıtsız numara: yalnız bugünkü arama sayısı. Bağlantıyı kendisi açar ve kapatır. */
    fun kayitsiz(context: Context, rawPhone: String): Ayrinti {
        val anahtar = CustomerLookup.last10(rawPhone)
        if (anahtar.length < 10) return Ayrinti()
        val dosya = context.getDatabasePath(CustomerLookup.DB_NAME)
        if (!dosya.exists()) return Ayrinti()
        val db = CustomerLookup.openForRead(dosya.absolutePath) ?: return Ayrinti()
        return try {
            Ayrinti(oncekiArama = guvenli("arama") { bugunkuArama(db, anahtar) } ?: 0)
        } finally {
            db.close()
        }
    }

    private inline fun <T> guvenli(parca: String, blok: () -> T?): T? = try {
        blok()
    } catch (e: SQLiteException) {
        Log.w(TAG, "$parca okunamadi: ${e.javaClass.simpleName}")
        null
    }

    private fun acikSiparis(db: SQLiteDatabase, musteriId: String, benimId: String?): AcikSiparis? {
        val satir = db.rawQuery(
            """
            SELECT id, code, total_kurus, occurred_at, assigned_user_id
            FROM orders
            WHERE customer_id = ? AND deleted_at IS NULL AND status NOT IN ('delivered', 'cancelled')
            ORDER BY occurred_at DESC, id DESC
            LIMIT 1
            """.trimIndent(),
            arrayOf(musteriId),
        ).use { c ->
            if (!c.moveToFirst()) return null
            arrayOf(
                c.getString(0),
                if (c.isNull(1)) null else c.getLong(1).toString(),
                c.getLong(2).toString(),
                c.getString(3) ?: "",
                if (c.isNull(4)) null else c.getString(4),
            )
        }
        val siparisId = satir[0]!!
        val kurye = satir[4]
        val sizde = kurye != null && kurye == benimId
        var kuryeAdi: String? = null
        var kuryeTel: String? = null
        if (kurye != null && !sizde) {
            db.rawQuery("SELECT name, phone FROM users WHERE id = ? LIMIT 1", arrayOf(kurye)).use { c ->
                if (c.moveToFirst()) {
                    kuryeAdi = c.getString(0)
                    kuryeTel = if (c.isNull(1)) null else c.getString(1)
                }
            }
            // Kurye aynada yoksa (henüz inmemiş) yine kuryede sayılır; ad uydurulmaz.
            if (kuryeAdi.isNullOrBlank()) kuryeAdi = "Kurye"
        }
        val ozet = mutableListOf<String>()
        db.rawQuery(
            """
            SELECT product_name, qty, product_id, is_custom FROM order_lines
            WHERE order_id = ? AND deleted_at IS NULL ORDER BY id
            """.trimIndent(),
            arrayOf(siparisId),
        ).use { c ->
            while (c.moveToNext()) {
                val ad = c.getString(0) ?: continue
                val ozel = c.isNull(2) || c.getInt(3) != 0
                ozet.add(if (ozel) ad else "${c.getLong(1)} × $ad")
            }
        }
        return AcikSiparis(
            kod = satir[1]?.toLong(),
            ozet = ozet.joinToString(", "),
            tutarKurus = satir[2]!!.toLong(),
            occurredAt = satir[3]!!,
            kuryeAdi = kuryeAdi,
            kuryeTelefonu = kuryeTel,
            sizde = sizde,
        )
    }

    private fun herZamanki(db: SQLiteDatabase, musteriId: String): List<Kalem> {
        val siparisId = db.rawQuery(
            """
            SELECT id FROM orders
            WHERE customer_id = ? AND deleted_at IS NULL AND status = 'delivered'
            ORDER BY occurred_at DESC, id DESC
            LIMIT 1
            """.trimIndent(),
            arrayOf(musteriId),
        ).use { c -> if (c.moveToFirst()) c.getString(0) else null } ?: return emptyList()

        val fiyatlar = db.rawQuery(
            "SELECT product_prices_json FROM customers WHERE id = ? LIMIT 1",
            arrayOf(musteriId),
        ).use { c -> if (c.moveToFirst() && !c.isNull(0)) ozelFiyatlar(c.getString(0)) else emptyMap() }

        val kalemler = mutableListOf<Kalem>()
        // LEFT JOIN: serbest kalemin ürünü yoktur ve satırdaki ad/fiyatla gelir. Ürünlü kalemde
        // ürün pasif ya da silinmişse kalem ATLANIR (Dart `siparis_tekrari.dart` kuralı).
        db.rawQuery(
            """
            SELECT l.product_id, l.product_name, l.qty, l.unit_price_kurus,
                   p.id, p.name, p.unit_price_kurus
            FROM order_lines l
            LEFT JOIN products p ON p.id = l.product_id AND p.is_active = 1 AND p.deleted_at IS NULL
            WHERE l.order_id = ? AND l.deleted_at IS NULL
            ORDER BY l.id
            """.trimIndent(),
            arrayOf(siparisId),
        ).use { c ->
            while (c.moveToNext()) {
                val adet = c.getLong(2)
                if (c.isNull(0)) {
                    kalemler.add(Kalem(c.getString(1) ?: continue, adet, c.getLong(3), ozelFiyat = false))
                    continue
                }
                if (c.isNull(4)) continue
                val urunId = c.getString(4)
                val katalog = c.getLong(6)
                val birim = fiyatlar[urunId] ?: katalog
                kalemler.add(Kalem(c.getString(5) ?: continue, adet, birim, ozelFiyat = birim != katalog))
            }
        }
        return kalemler
    }

    /** `MusteriFiyatlari.coz` aynası: bozuk metin boş listeye düşer. */
    private fun ozelFiyatlar(json: String?): Map<String, Long> {
        if (json.isNullOrBlank()) return emptyMap()
        return runCatching {
            val o = JSONObject(json)
            buildMap {
                for (k in o.keys()) {
                    val v = o.opt(k)
                    if (v is Int && v >= 0) put(k, v.toLong())
                    if (v is Long && v >= 0) put(k, v)
                }
            }
        }.getOrDefault(emptyMap())
    }

    private fun hareketler(db: SQLiteDatabase, musteriId: String, odeme: Boolean, adet: Int): List<Hareket> {
        val sart = if (odeme) "AND entry_type = 'payment'" else ""
        return db.rawQuery(
            """
            SELECT occurred_at, entry_type, amount_kurus, note, payment_type FROM ledger_entries
            WHERE customer_id = ? $sart
            ORDER BY occurred_at DESC, id DESC
            LIMIT $adet
            """.trimIndent(),
            arrayOf(musteriId),
        ).use { c ->
            val liste = mutableListOf<Hareket>()
            while (c.moveToNext()) {
                val tutar = c.getLong(2)
                val not = if (c.isNull(3)) null else c.getString(3)?.trim()
                liste.add(
                    Hareket(
                        tarih = gunAy(c.getString(0) ?: ""),
                        etiket = if (!not.isNullOrEmpty()) not else hareketEtiketi(c.getString(1) ?: ""),
                        tutarKurus = kotlin.math.abs(tutar),
                        // Defter işaretlidir: artı borç yazar, eksi (tahsilat, alacak) borcu düşer.
                        borc = tutar > 0,
                        odemeTuru = if (c.isNull(4)) null else c.getString(4),
                    )
                )
            }
            liste
        }
    }

    /** Dart `cagriHareketEtiketi` aynası. */
    fun hareketEtiketi(tur: String): String = when (tur) {
        "payment" -> "Tahsilat"
        "credit" -> "Alacak"
        "correction" -> "Düzeltme"
        else -> "Borç"
    }

    private val aylar = listOf("Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara")

    /** Prototip `day`: bugünse "Bugün", değilse "25 Kas" (Dart `cagriGunMetni` aynası). */
    private fun gunAy(iso: String): String = runCatching {
        val an = Instant.parse(iso).atZone(java.time.ZoneId.systemDefault()).toLocalDate()
        if (an == java.time.LocalDate.now()) "Bugün" else "${an.dayOfMonth} ${aylar[an.monthValue - 1]}"
    }.getOrDefault("")

    /**
     * Bugün (Türkiye günü, sunucu saatiyle düzeltilmiş) bu numaradan kayda geçen gelen arama.
     * Dart `_bugunkuArama` aynası; gün sınırı `tr_gun.dart` kuralı (sabit +03:00).
     */
    private fun bugunkuArama(db: SQLiteDatabase, last10: String): Int {
        val fark = runCatching {
            db.rawQuery("SELECT server_time_offset_ms FROM sync_meta LIMIT 1", null)
                .use { c -> if (c.moveToFirst()) c.getLong(0) else 0L }
        }.getOrDefault(0L)
        val tr = Instant.now().plusMillis(fark).atOffset(ZoneOffset.ofHours(3)).toLocalDate()
        val gunBasi = tr.atStartOfDay().toInstant(ZoneOffset.ofHours(3))
        val esik = ISO.format(gunBasi)
        return db.rawQuery(
            """
            SELECT COUNT(*) FROM call_logs
            WHERE phone_last10 = ? AND deleted_at IS NULL
              AND direction NOT IN ('giden', 'out', 'outgoing')
              AND occurred_at >= ?
            """.trimIndent(),
            arrayOf(last10, esik),
        ).use { c -> if (c.moveToFirst()) c.getInt(0) else 0 }
    }

    /** Dart `toIso8601String()` biçimi (milisaniyeli, Z sonlu) — metin karşılaştırması tutsun. */
    private val ISO: DateTimeFormatter =
        DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'").withZone(ZoneOffset.UTC)
}
