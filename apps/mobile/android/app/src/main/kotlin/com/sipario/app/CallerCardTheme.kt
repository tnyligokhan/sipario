package com.sipario.app

import android.content.Context
import android.content.res.Configuration
import android.graphics.Typeface
import android.util.Log
import android.util.TypedValue
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import java.io.File

/**
 * Çağrı kartının TASARIM KATMANI: renk aynası, tema seçimi, fontlar ve çizim yardımcıları.
 * Görünümün kendisi [CallerCard] (iskelet) ve [CallerCardViews] (parçalar) içindedir.
 *
 * Ayrı dosya olmasının sebebi 500 satır sınırı değil yalnız; bu dosya `DESIGN_SYSTEM.md` ile
 * ELLE senkron tutulan tek yerdir — bir jeton değişince bakılacak dosya budur.
 */
internal object CallerTema {

    private const val TAG = "SiparioCardTema"
    private const val FONT_KOK = "flutter_assets/assets/fonts"

    // ── Renk token'ları — lib/theme/tokens.dart AYNASI ──────────────────────────────────────
    // Native taraf Dart okuyamaz; değerler ELLE senkron tutulur. tokens.dart'ta bir jeton
    // değişirse BURADA da değişmeli (tek senkron noktası bu blok).
    internal class Palet(
        /** Ekran zemini (prototip `paper`): kart içindeki "Her zamanki" kutusu. */
        val bg: Int,
        val surface: Int,
        val surface2: Int,
        val ink: Int,
        val ink2: Int,
        val muted: Int,
        /** En sönük metin (prototip `faint`): müşteri numarası "#1001". */
        val faint: Int,
        /** Koyu mürekkep blok: "Kuryeyi ara" düğmesinin zemini. */
        val hero: Int,
        val accent: Int,
        val accentInk: Int,
        val accentSoft: Int,
        val danger: Int,
        val dangerSoft: Int,
        val ok: Int,
        val okSoft: Int,
        val warn: Int,
        val warnSoft: Int,
        val butter: Int,
        val butterInk: Int,
        /** Dolu kırmızı rozetin üstündeki yazı (`SipTokens.durumInk`). */
        val durumInk: Int,
    )

    /**
     * `SipTokens.acik` — yeni arayüzün kâğıt/mürekkep/tereyağı kimliği (dilim 0). Mor vurgu
     * kalktı: `accent` açık temada MÜREKKEPTİR (siyah düğme), koyu temada tereyağı.
     */
    private val ACIK = Palet(
        bg = 0xFFF6F3ED.toInt(),
        surface = 0xFFFFFFFF.toInt(),
        surface2 = 0xFFF0EDE7.toInt(),
        ink = 0xFF181715.toInt(),
        ink2 = 0xFF4A463F.toInt(),
        muted = 0xFF767066.toInt(),
        faint = 0xFFA8A297.toInt(),
        hero = 0xFF181715.toInt(),
        accent = 0xFF181715.toInt(),
        accentInk = 0xFFFFFFFF.toInt(),
        accentSoft = 0xFFFBEFC6.toInt(),
        danger = 0xFFE25246.toInt(),
        dangerSoft = 0xFFFADED8.toInt(),
        ok = 0xFF1C8C58.toInt(),
        okSoft = 0xFFE2F1E8.toInt(),
        warn = 0xFF9A6A08.toInt(),
        warnSoft = 0xFFFBEFC6.toInt(),
        butter = 0xFFF7D56E.toInt(),
        butterInk = 0xFF181715.toInt(),
        durumInk = 0xFFFFFFFF.toInt(),
    )

    /** `SipTokens.koyuTema` — nötr-sıcak kömür zemin, vurgu tereyağı. */
    private val KOYU = Palet(
        bg = 0xFF161513.toInt(),
        surface = 0xFF22201D.toInt(),
        surface2 = 0xFF2D2A26.toInt(),
        ink = 0xFFE4E1DC.toInt(),
        ink2 = 0xFFC2BFB9.toInt(),
        muted = 0xFF96938D.toInt(),
        faint = 0xFF6F6A61.toInt(),
        hero = 0xFF0E0D0C.toInt(),
        accent = 0xFFF7D56E.toInt(),
        accentInk = 0xFF181715.toInt(),
        accentSoft = 0xFF3A3220.toInt(),
        danger = 0xFFEE8A7F.toInt(),
        dangerSoft = 0xFF4A2622.toInt(),
        ok = 0xFF6CC496.toInt(),
        okSoft = 0xFF1B3427.toInt(),
        warn = 0xFFE9C35E.toInt(),
        warnSoft = 0xFF3A3220.toInt(),
        butter = 0xFFF7D56E.toInt(),
        butterInk = 0xFF181715.toInt(),
        durumInk = 0xFF16151E.toInt(),
    )

    fun palet(context: Context): Palet = if (koyuTemaMi(context)) KOYU else ACIK

    // ── Tema tercihi ────────────────────────────────────────────────────────────────────────

    /**
     * Tema tercihini `lib/theme/tema_deposu.dart` ile AYNI yerden okur: sqflite'in veritabanı
     * dizinindeki [TEMA_DOSYA] düz metin dosyası, içeriği `acik` | `koyu`.
     *
     * Neden SharedPreferences değil: Dart tarafı bilerek paket eklemedi, tercihi bu dosyaya
     * yazıyor — native taraf başka bir yere bakarsa koyu tema kullanan bayiye BEYAZ kart çıkar.
     * Dosya yoksa/okunamazsa AÇIK tema (tasarımın varsayılanı, Dart tarafıyla aynı düşüş).
     */
    private fun koyuTemaMi(context: Context): Boolean {
        val dizin = context.getDatabasePath(CustomerLookup.DB_NAME).parentFile ?: return false
        val dosya = File(dizin, TEMA_DOSYA)
        val deger = runCatching {
            if (!dosya.exists()) null else dosya.readText().trim().lowercase()
        }.getOrElse {
            Log.w(TAG, "tema tercihi okunamadi: ${it.javaClass.simpleName}")
            null
        } ?: return false

        return when (deger) {
            "koyu" -> true
            "acik" -> false
            // Dart tarafı bugün yalnız iki değer yazıyor; "sistem" eklenirse cihazın gece
            // kipine uyalım ki native taraf sessizce açık temada donup kalmasın.
            "sistem", "system" -> sistemKoyuMu(context)
            else -> false
        }
    }

    /** `kTemaDosyaAdi` aynası (lib/theme/tema_deposu.dart). */
    const val TEMA_DOSYA = "sipario_tema.txt"

    private fun sistemKoyuMu(context: Context): Boolean =
        (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
            Configuration.UI_MODE_NIGHT_YES

    // ── Fontlar ─────────────────────────────────────────────────────────────────────────────
    // Yeni arayüzün TEK ailesi Plus Jakarta Sans'tır (`sipFontAile`, pubspec). DEĞİŞKEN font;
    // ağırlık API 28+'ta `Typeface.create(tf, w, false)` ile verilir. Eskiden Sora + Hanken
    // Grotesk yükleniyordu; o dosyalar arayüz geçişinde kalktı ve kart SESSİZCE sistem fontuna
    // düşüyordu. Asset okunamazsa yine sistem fontu — kart HİÇBİR durumda çizimsiz kalmaz.
    private var fontlarDenendi = false
    private var aileTemel: Typeface? = null
    private val agirlikCache = HashMap<String, Typeface>()

    fun fontlariYukle(context: Context) {
        if (fontlarDenendi) return
        fontlarDenendi = true
        aileTemel = runCatching {
            Typeface.createFromAsset(context.assets, "$FONT_KOK/PlusJakartaSans.ttf")
        }.getOrNull()
        if (aileTemel == null) {
            Log.w(TAG, "font asset'i okunamadi, sistem fontuna dusuluyor")
        }
    }

    /** [baslik] yalnız önbellek anahtarını ayırır; tek aile olduğu için ikisi aynı yüzü kullanır. */
    private fun font(baslik: Boolean, agirlik: Int): Typeface? {
        val temel = aileTemel ?: return null
        if (android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.P) return temel
        val anahtar = "${if (baslik) "d" else "b"}$agirlik"
        agirlikCache[anahtar]?.let { return it }
        val olusan = runCatching { Typeface.create(temel, agirlik, false) }.getOrNull() ?: temel
        agirlikCache[anahtar] = olusan
        return olusan
    }

    // ── Çizim yardımcıları ──────────────────────────────────────────────────────────────────

    fun yazi(
        context: Context,
        metin: String,
        sp: Float,
        renk: Int,
        agirlik: Int = 400,
        baslik: Boolean = false,
        tabular: Boolean = false,
        harfAralik: Float = 0f,
        tekSatir: Boolean = false,
        satirlar: Int = 0,
    ) = TextView(context).apply {
        text = metin
        setTextColor(renk)
        setTextSize(TypedValue.COMPLEX_UNIT_SP, sp)
        val yuz = font(baslik, agirlik)
        if (yuz != null) {
            typeface = yuz
        } else if (agirlik >= 600) {
            setTypeface(typeface, Typeface.BOLD)
        }
        if (harfAralik != 0f) letterSpacing = harfAralik
        if (tabular) fontFeatureSettings = "tnum"
        if (tekSatir) {
            isSingleLine = true
            ellipsize = android.text.TextUtils.TruncateAt.END
        } else if (satirlar > 0) {
            maxLines = satirlar
            ellipsize = android.text.TextUtils.TruncateAt.END
        }
    }

    fun ikon(context: Context, id: Int, boyutDp: Int, renk: Int) = ImageView(context).apply {
        setImageResource(id)
        setColorFilter(renk)
        layoutParams = LinearLayout.LayoutParams(dp(context, boyutDp), dp(context, boyutDp))
    }

    fun satirParams(context: Context, ust: Int) = LinearLayout.LayoutParams(
        LinearLayout.LayoutParams.MATCH_PARENT,
        LinearLayout.LayoutParams.WRAP_CONTENT,
    ).apply { setMargins(0, dp(context, ust), 0, 0) }

    fun dp(context: Context, value: Int): Int =
        (value * context.resources.displayMetrics.density).toInt()

    // ── Biçimleme ───────────────────────────────────────────────────────────────────────────

    /**
     * `sipPara()` aynası (yeni arayüz, prototip `fmt`): simge ÖNDE, binlik ayracı nokta, kuruş
     * sıfırsa yazılmaz — "₺1.234", "₺1.234,50". Kuruş hiçbir zaman yuvarlanmaz.
     */
    fun para(kurus: Long): String {
        val mutlak = kotlin.math.abs(kurus)
        val tam = (mutlak / 100).toString()
        val kalan = mutlak % 100
        val binlikli = StringBuilder()
        for ((i, ch) in tam.withIndex()) {
            if (i > 0 && (tam.length - i) % 3 == 0) binlikli.append('.')
            binlikli.append(ch)
        }
        val kurusKismi = if (kalan == 0L) "" else "," + kalan.toString().padStart(2, '0')
        return (if (kurus < 0) "−" else "") + "₺$binlikli$kurusKismi"
    }

    /** `SipAvatar.basHarfler()` aynası — ilk iki sözcüğün baş harfleri. */
    fun basHarfler(ad: String): String {
        val parcalar = ad.trim().split(Regex("\\s+")).filter { it.isNotEmpty() }
        val a = parcalar.getOrNull(0)?.firstOrNull()?.toString().orEmpty()
        val b = parcalar.getOrNull(1)?.firstOrNull()?.toString().orEmpty()
        return (a + b).uppercase()
    }
}
