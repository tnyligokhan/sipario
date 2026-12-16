package com.sipario.app

import android.content.Context
import android.content.Intent
import android.database.sqlite.SQLiteException
import android.graphics.drawable.GradientDrawable
import android.util.Log
import android.view.View
import android.widget.LinearLayout
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeParseException
import java.time.temporal.ChronoUnit
import java.util.Locale

/**
 * Arayan kartının İSKELETİ. Tek yerde tanımlı; hem kilitsiz ekrandaki overlay penceresi
 * ([CallerOverlay]) hem de kilit ekranındaki tam ekran [CallerActivity] bunu kullanır.
 *
 * Tamamen programatik: XML şişirme ve Flutter engine YOK — çağrı anında soğuk başlangıç
 * bütçesi 1 saniyedir (DECISIONS Faz 0). Görsel yükleme, ağ çağrısı, bakiye toplama yapılmaz.
 *
 * GÖRÜNÜM prototip `CallScreen`tir (docs/tasarim/sipario-v2.html): koyu mürekkep zemin, beyaz
 * yazı; üstte nabızlı tereyağı nokta + "Gelen arama" + kapat, ad (30 sp) ve "#no telefon",
 * açık sipariş (tereyağı kutu), adres, bakiye ikilisi, her zamanki sipariş, hesap hareketleri;
 * altta "Aynısını gönder", "Farklı sipariş"/"Sipariş aç", "Müşteri kartı". Kayıtsız numarada
 * büyük numara, "Sipariş aç ve kaydet", "Yalnız müşteri olarak kaydet", "Kişisel numara…".
 * Flutter karşılığı `lib/screens/cagri/cagri_karti.dart`; ikisi aynı sırayı taşır.
 *
 * Prototipten TEK sapma boyuttur: prototip ekranı doldurur, telefonda kart çağrı ekranının
 * ortasında durur ve bilgi kısmı kaydırılır — telefonun Cevapla/Reddet düğmeleri örtülmesin.
 *
 * Dosyalar (500 satır sınırı):
 *  - [CallerTema]          renk aynası + tema tercihi + font + biçimleme
 *  - [CallerCardViews]     üst şerit, ad/numara, haplar, alt düğmeler
 *  - [CallerEkranKutulari] açık sipariş, adres, bakiye ikilisi, her zamanki, hareketler
 *  - burası               iskelet, muaf kontrolü ve dışarıya açık API
 *
 * Kapatma DAVRANIŞI çağıran taraftadır (overlay/Activity kök görünüme listener koyar);
 * kapat düğmesi o listener'a delege eder — API değişmedi.
 */
object CallerCard {

    private const val TAG = "SiparioCard"

    /** Kart eylemleri uygulamayı bu ekstralarla açar; karşılayan taraf [MainActivity]'dir. */
    const val EXTRA_EYLEM = "sipario_cagri_eylem"
    const val EXTRA_NUMARA = "sipario_cagri_numara"

    /** Kartın ve bildirimin ortak eylemi. [kod] Dart tarafındaki `CagriEylemi` ile eşleşir. */
    data class Eylem(val etiket: String, val kod: String, val ikonId: Int)

    /**
     * Eylemlerin TEK KAYNAĞI — hem kart düğmeleri hem bildirim düğmeleri buradan üretilir.
     *
     * NEDEN TEK LİSTE (2026-07-27, bildirim düğmeleri eklenirken): iki yüzey iki ayrı listeden
     * beslenseydi, bir eylem eklendiğinde ya da etiketi değiştiğinde biri sessizce geride
     * kalırdı. Bayi kartta gördüğü düğmeyi bildirimde bulamazsa bu bir hata olarak döner.
     *
     * VARYANT (prototip CallScreen): kayıtlıda "Aynısını gönder" (her zamanki varsa),
     * "Farklı sipariş"/"Sipariş aç", "Müşteri kartı"; kayıtsızda "Sipariş aç ve kaydet" ve
     * "Yalnız müşteri olarak kaydet". "Kişisel numara…" yalnız kartta (patron yetkisiyle).
     *
     * Liste EN FAZLA 3 eleman döner; Android bildirimde en çok 3 düğme gösterir (bazı
     * kabuklarda daha az), yani hepsi sığar ve seçme/eleme kuralına gerek kalmaz.
     *
     * "AYNISINI TEKRARLA" (dilim 10, prototip CallScreen): müşterinin her zamanki siparişi
     * okunabildiyse BİRİNCİL eylemdir — telefonda en sık söylenen cümle "her zamankinden".
     * Uygulama taslağı formda açar, bayi onaylamadan sipariş yazılmaz (DECISIONS 2026-12-10).
     */
    fun eylemListesi(customer: CustomerLookup.Customer?): List<Eylem> =
        if (customer != null) {
            val herZamanki = customer.ayrinti.herZamanki.isNotEmpty()
            listOfNotNull(
                if (!herZamanki) null else Eylem("Aynısını gönder", "tekrar", R.drawable.sip_ic_repeat),
                Eylem(if (herZamanki) "Farklı sipariş" else "Sipariş aç", "siparis", R.drawable.sip_ic_clipboard_plus),
                Eylem("Müşteri kartı", "defter", R.drawable.sip_ic_id_card),
            )
        } else {
            listOf(
                Eylem("Sipariş aç ve kaydet", "yeni_siparis", R.drawable.sip_ic_clipboard_plus),
                Eylem("Yalnız müşteri olarak kaydet", "kaydet", R.drawable.sip_ic_user_plus),
            )
        }

    /**
     * Eylemi uygulamaya taşıyan niyet — KÖPRÜNÜN TEK YERİ.
     *
     * Kart düğmesi de bildirim düğmesi de bunu kullanır; ikinci bir transfer yolu YOKTUR
     * (DECISIONS: "native taraf eylemi BEKLETİR, itmez" — karşılayan `MainActivity.bekleyen`,
     * Dart'a `sipario/cagri` kanalından geçer). İki ayrı niyet kurulsaydı iki yol zamanla
     * sessizce ayrışırdı.
     */
    fun eylemNiyeti(context: Context, eylem: String, phone: String): Intent =
        Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .putExtra(EXTRA_EYLEM, eylem)
            .putExtra(EXTRA_NUMARA, phone)

    fun build(
        context: Context,
        customer: CustomerLookup.Customer?,
        phone: String,
        yon: CagriYonu = CagriYonu.GELEN,
    ): View {
        CallerTema.fontlariYukle(context)
        val p = CallerTema.palet(context)
        val yetki = CallerAyrinti.yetkiOku(context)

        // YAN BOŞLUK BURADA DEĞİL, PENCEREDEDİR (2026-07-27 saha bulgusu): `WindowManager.addView`
        // görünümün layoutParams'ını kendi params'ıyla değiştirir, kenar payı sessizce düşer.
        // Boşluk pencere genişliğinden gelir — bkz. [kartGenisligi].
        val kok = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            background = GradientDrawable().apply {
                cornerRadius = dp(context, 28).toFloat()
                setColor(CallerCardViews.Ekran.ZEMIN)
            }
            elevation = dp(context, 14).toFloat()
        }

        kok.addView(CallerCardViews.ustSerit(context, p, kok, yon))

        // Bilgi SINIRLI kaydırma alanında: kart uzayıp telefonun Cevapla/Reddet düğmelerini
        // örtmesin (gerekçe [CallerEkranKutulari.sinirliAlan]).
        val (alan, icerik) = CallerEkranKutulari.sinirliAlan(context)
        if (customer != null) {
            val a = customer.ayrinti
            icerik.addView(CallerCardViews.kimBlok(context, p, customer, phone))
            a.acikSiparis?.let { icerik.addView(CallerEkranKutulari.acikSiparis(context, p, it)) }
            icerik.addView(CallerEkranKutulari.adres(context, p, customer))
            icerik.addView(CallerEkranKutulari.bakiyeIkilisi(context, p, customer))
            CallerEkranKutulari.herZamanki(context, p, a)?.let { icerik.addView(it) }
            CallerEkranKutulari.hareketler(context, p, a)?.let { icerik.addView(it) }
        } else {
            icerik.addView(CallerCardViews.kayitsizBlok(context, p, phone, CallerAyrinti.kayitsiz(context, phone)))
        }
        kok.addView(alan)
        kok.addView(CallerCardViews.eylemler(context, p, customer, phone, yetki))
        return kok
    }

    // ═══════════════════════════════════════════════════════════════════════════════════════
    // Kartın penceresi
    // ═══════════════════════════════════════════════════════════════════════════════════════

    /**
     * Kartın iki yanındaki boşluk. Tasarımın kendi ölçüsü: `.cagri-overlay { padding: 0 16px }`
     * (`design_handoff_sipario/_cozulmus/_sayfa.html:774`); kartın kendisi o kabın içinde
     * `width: 100%`tür. Flutter kartı da aynı değeri `SipSpace.x3` ile uyguluyor.
     */
    const val YAN_BOSLUK_DP = 16

    /**
     * Kart penceresinin genişliği — ekran eksi iki yandan [YAN_BOSLUK_DP].
     *
     * Boşluğu KART yerine PENCERE veriyor olmamızın sebebi: yan şeritlerde hiç görünüm olmuyor,
     * dolayısıyla oradaki dokunuşlar alttaki çağrı ekranına düşmeye devam ediyor (kilitli yolda
     * `FLAG_NOT_TOUCH_MODAL` + `setFinishOnTouchOutside(false)` sözleşmesi bozulmasın). Şeffaf
     * dolgulu bir sarmalayıcı görünüm koysaydık o şeritler dokunuşu yutardı.
     *
     * Alt sınır yalnız EMNİYETTİR (tasarım ölçüsü değil): `widthPixels` beklenmedik bir bağlamda
     * 0 dönerse kart negatif genişlikle hiç çizilmesin.
     */
    fun kartGenisligi(context: Context): Int {
        val ekran = context.resources.displayMetrics.widthPixels
        return (ekran - 2 * dp(context, YAN_BOSLUK_DP)).coerceAtLeast(dp(context, 240))
    }

    // ═══════════════════════════════════════════════════════════════════════════════════════
    // Muaf numara kontrolü
    // ═══════════════════════════════════════════════════════════════════════════════════════

    /**
     * Numara muaf listesindeyse kart HİÇ gösterilmemelidir (s-uygulama.jsx kuralı).
     * Kurye kendi hattından aradığında bayiye kart çıkmasın diye var.
     *
     * Eşleşme son 10 hane üzerinden; `customer_phones` ile aynı kural. Bağlantı
     * [CustomerLookup.openForRead] ile açılır — WAL kurtarma düşüşü tek yerde tanımlı olsun.
     *
     * HATA DURUMUNDA `false` DÖNER (tablo yoksa, DB açılamıyorsa): kartı susturmak yerine
     * göstermeyi seçiyoruz — arayan tanıma ürünün kendisi, muaf listesi yalnız bir rahatlık.
     * Bu yüzden sorgudan önce `sqlite_master` ile tablonun varlığı da denetlenir: eski şemalı
     * bir cihazda "no such table" istisnası atmaktansa sessizce muaf-değil demek daha ucuz.
     */
    fun muafMi(context: Context, rawPhone: String): Boolean {
        val anahtar = CustomerLookup.last10(rawPhone)
        if (anahtar.length < 10) return false

        val dosya = context.getDatabasePath(CustomerLookup.DB_NAME)
        if (!dosya.exists()) return false

        val db = CustomerLookup.openForRead(dosya.absolutePath) ?: return false
        return try {
            if (!tabloVarMi(db)) {
                Log.i(TAG, "exempt_numbers tablosu yok, muaf kontrolu atlandi")
                return false
            }
            db.rawQuery(
                "SELECT 1 FROM exempt_numbers WHERE phone_last10 = ? AND deleted_at IS NULL LIMIT 1",
                arrayOf(anahtar),
            ).use { imlec -> imlec.moveToFirst() }
        } catch (e: SQLiteException) {
            Log.w(TAG, "muaf sorgusu basarisiz: ${e.javaClass.simpleName}")
            false
        } finally {
            db.close()
        }
    }

    private fun tabloVarMi(db: android.database.sqlite.SQLiteDatabase): Boolean =
        db.rawQuery(
            "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'exempt_numbers' LIMIT 1",
            null,
        ).use { it.moveToFirst() }

    // ═══════════════════════════════════════════════════════════════════════════════════════
    // Dışarıya açık biçimleme (CallerOverlay bildirim metnini bunlarla kurar)
    // ═══════════════════════════════════════════════════════════════════════════════════════

    /**
     * "Son sipariş: Hazırlanıyor · 23 dk önce" — kartın son sipariş satırı ve bildirimin
     * aynı satırı.
     *
     * Bayi telefonda "siparişim nerede" sorusuna kartı okuyarak cevap verir; durum bu yüzden
     * sipariş dökümünden ÖNCE gelir. Sözcükler cümle içinde okunacak biçimde uzun tutuldu
     * (liste rozetindeki "Açık/Teslim/İptal" kısaltmaları kartta anlamı taşımıyordu).
     *
     * Satırın sonu AÇIK siparişte yaştır, kapanmışta saattir — [siparisZamanMetni].
     */
    fun sonSiparisSatiri(s: CustomerLookup.SonSiparis): String {
        val zaman = siparisZamanMetni(s.occurredAt, siparisAcikMi(s.durum))
        val durum = siparisDurumEtiketi(s)
        return if (zaman.isEmpty()) "Son sipariş: $durum" else "Son sipariş: $durum · $zaman"
    }

    /**
     * `orders.status` + kurye ataması → bayinin telefonda söyleyeceği sözcük.
     * "Yolda", `open` bir siparişin kuryeye ATANMIŞ olmasıdır (DECISIONS: `assigned_user_id`
     * bir önbellektir, kaynağı atama olaylarıdır).
     */
    private fun siparisDurumEtiketi(s: CustomerLookup.SonSiparis): String = when (s.durum) {
        "delivered" -> "Teslim edildi"
        "cancelled" -> "İptal edildi"
        else -> if (s.kuryede) "Yolda" else "Hazırlanıyor"
    }

    /**
     * Sipariş hâlâ bekliyor mu ("Hazırlanıyor"/"Yolda"). Kapanmış durumların dışında kalan her
     * şey açıktır — tanınmayan `status` değeri de. Dart `siparisAcikMi` aynası.
     */
    fun siparisAcikMi(durum: String): Boolean = durum != "delivered" && durum != "cancelled"

    /**
     * Son sipariş satırının zaman parçası. AÇIK siparişte mutlak saat değil YAŞ yazar
     * ("23 dk önce"), kapanmış siparişte [saatMetni] davranışı aynen sürer.
     *
     * Kullanıcı isteği (2026-07-30): kart "Son sipariş: Hazırlanıyor · 10:24" yazıyordu; bayi
     * telefonda "ne zamandır bekliyor" sorusuna cevap verirken saati zihninden çıkarmak
     * zorunda kalıyordu. Açık siparişin sorusu SÜREDİR, saat değil. Teslim/iptal edilmiş
     * siparişte soru yeniden "ne zamandı"ya döner — orada saat kalır.
     *
     * Sözcükler sipariş listesindeki bekleme süresiyle (Dart `order_queries.gecenSure`:
     * "12 dk" · "1 sa 5 dk") AYNI, sonuna " önce" eklenmiştir; 1 dakikadan yeni sipariş
     * "az önce"dir ("0 dk önce" siparişin henüz girilmediğini düşündürürdü). 24 saati geçen
     * açık siparişte dakika gürültüdür, orada [saatMetni] devralır (Dün · gün adı · gün.ay).
     *
     * İLERİ tarihli damga (cihaz saati geri alınmış) "az önce" sayılır — "−3 dk önce" yazmak
     * veriye güveni sarsar; [saatMetni]'nin negatif gün farkındaki duruşunun aynısı.
     *
     * Dart `cagriSiparisZamanMetni` ile AYNI kurallar (iki kart aynı çağrıda aynı metni
     * yazmalı). Metin çizim anında DONAR: kart saniyeler yaşar, sayacı ilerletmek için
     * zamanlayıcı kurmak 1 saniyelik açılış bütçesine yazılacak bir maliyet olurdu.
     */
    fun siparisZamanMetni(iso: String, acik: Boolean, simdi: Instant = Instant.now()): String {
        val bugun = simdi.atZone(ZoneId.systemDefault()).toLocalDate()
        if (!acik) return saatMetni(iso, bugun)
        val an = try {
            Instant.parse(iso)
        } catch (e: DateTimeParseException) {
            return ""
        }
        val dakika = ChronoUnit.MINUTES.between(an, simdi)
        return when {
            dakika < 1L -> "az önce"
            dakika < 60L -> "$dakika dk önce"
            dakika < 24L * 60L -> {
                val saat = dakika / 60L
                val dk = dakika % 60L
                if (dk == 0L) "$saat sa önce" else "$saat sa $dk dk önce"
            }
            else -> saatMetni(iso, bugun)
        }
    }

    /**
     * ISO8601 UTC → "10:24" · "Dün" · "Per" · "02.07". Dart `cagriSaatMetni` ile AYNI kurallar
     * (iki kart aynı çağrıda aynı metni yazmalı). Okunamayan zaman boş döner; kart o zaman
     * yalnız durumu yazar, " · " ayracı asılı kalmaz.
     *
     * AÇIK siparişte satır bunu değil [siparisZamanMetni]'ni yazar (yaş).
     */
    fun saatMetni(iso: String, bugun: LocalDate = LocalDate.now()): String = try {
        val yerel = Instant.parse(iso).atZone(ZoneId.systemDefault())
        val gun = yerel.toLocalDate()
        val fark = ChronoUnit.DAYS.between(gun, bugun)
        val saat = String.format(Locale.US, "%02d:%02d", yerel.hour, yerel.minute)
        when {
            // İleri tarihli kayıt (cihaz saati geri alınmış) saat gibi gösterilir — Dart tarafı
            // da öyle yapar; "-3 gün" saçmalığından en az yanıltıcı olan bu.
            fark <= 0L -> saat
            fark == 1L -> "Dün"
            fark < 7L -> gunAdlari[gun.dayOfWeek.value - 1]
            else -> String.format(Locale.US, "%02d.%02d", gun.dayOfMonth, gun.monthValue)
        }
    } catch (e: DateTimeParseException) {
        ""
    }

    private val gunAdlari = listOf("Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz")

    /** Pozitif bakiye müşterinin borcudur (veresiye); negatif bakiye onun alacağıdır. */
    fun balanceLine(kurus: Long): String = when {
        kurus > 0 -> "Borç: ${CallerTema.para(kurus)}"
        kurus < 0 -> "Alacak: ${CallerTema.para(-kurus)}"
        else -> "Bakiye temiz"
    }

    /** "05327710863" → "0532 771 08 63" (yalnız gösterim; eşleşme phone_last10 ile). */
    fun formatPhone(raw: String): String {
        val haneler = raw.filter(Char::isDigit)
        // Yabancı numara son 10 haneye indirgenmez: Dart `sipTelefon` ile aynı kural.
        if (raw.trimStart().startsWith("+") && !haneler.startsWith("90")) return "+$haneler"
        val yerel = when {
            haneler.length == 12 && haneler.startsWith("90") -> "0" + haneler.drop(2)
            haneler.length == 10 -> "0$haneler"
            haneler.length == 11 && haneler.startsWith("0") -> haneler
            else -> return raw
        }
        return "${yerel.substring(0, 4)} ${yerel.substring(4, 7)} " +
            "${yerel.substring(7, 9)} ${yerel.substring(9, 11)}"
    }

    fun dp(context: Context, value: Int): Int = CallerTema.dp(context, value)
}
