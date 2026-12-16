package com.sipario.app

import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.view.Gravity
import android.view.View
import android.view.ViewTreeObserver
import android.view.WindowManager

/**
 * Arayan kartını gösterir. Ekranın kilitli olup olmamasına göre iki ayrı yol vardır ve
 * bu bir tercih değil, zorunluluktur:
 *
 *  - Kilitli DEĞİLSE: `TYPE_APPLICATION_OVERLAY` penceresi. Hızlı, Activity açmaz,
 *    kullanıcının o an yaptığı işi bölmez.
 *  - Kilitliyse: tam ekran niyetli bildirim → [CallerActivity]. Overlay penceresi
 *    keyguard'ın ALTINDA kalır; çizilir, `onDraw` tetiklenir, ama kimse görmez.
 *    Sahada telefon çoğu zaman kilitli olduğu için asıl yol budur.
 *
 * Her iki yol da başarısız olursa yüksek öncelikli bildirime düşülür.
 * Flutter engine hiçbir yolda başlatılmaz.
 */
object CallerOverlay {

    private const val CHANNEL_ID = "sipario_caller"

    /** Kart ekrandayken kullanılan sessiz kanal — bkz. [ensureChannel]. */
    private const val CHANNEL_ID_SESSIZ = "sipario_caller_sessiz"

    /** Bildirim eylem düğmelerinin PendingIntent istek kodu tabanı (sıra numarası eklenir). */
    private const val EYLEM_ISTEK_KODU = 6200

    /** Bildirimin gövdesine dokunma (kartı yeniden aç) PendingIntent istek kodu. */
    private const val KART_ISTEK_KODU = 6150

    /**
     * Kart dokunulmadan kapanmaz; bu yalnız unutulan kartlara karşı emniyet süresi.
     * Saha geri bildirimi: 12 sn'lik otomatik kapanma, adres konuşma sırasında lazımken
     * kartı erken kaçırıyordu. Rakip uygulama da kapat'a basılmadan kapanmıyor.
     */
    private const val SAFETY_DISMISS_MS = 120_000L
    private const val TAG = "SiparioOverlay"

    /** Yanıt/kapanış anında kartı yeniden gösterebilmek için son çağrının bilgisi. */
    @Volatile private var lastCustomer: CustomerLookup.Customer? = null
    @Volatile private var lastPhone: String? = null

    /**
     * Son çağrının YÖNÜ. Yeniden gösterim bunu `"in"` sabitiyle geçiyordu: bayi kendi aradığı
     * müşteride, çağrı yanıtlandığı anda "GELEN ÇAĞRI" yazan bir kart görüyordu (2026-07-27).
     */
    @Volatile private var lastYon: CagriYonu = CagriYonu.GELEN

    /** Eski bir kapatma zamanlayıcısı yeni gösterilen kartı öldürmesin diye nesil sayacı. */
    private var generation = 0

    /** Kart tam ekran açıldığında [CallerActivity] bu bildirimi kaldırır. */
    const val NOTIFICATION_ID = 6100

    // Not: tam ekran niyet GECİKTİRİLEMEZ. Sistem, Activity'yi yalnız ekran kapalı/kilitliyken
    // doğrudan açar; 600 ms beklendiğinde çağrı ekranı ekranı yakıyor, niyet o pencereyi
    // kaçırıyor ve sıradan bildirime düşüyordu (Xiaomi HyperOS'ta ölçüldü: bildirim gönderildi,
    // kart hiç açılmadı). Çağrı ekranının üstüne çıkma işi [CallerActivity]'nin sorumluluğunda.

    private val main = Handler(Looper.getMainLooper())
    private var current: View? = null

    fun show(
        context: Context,
        customer: CustomerLookup.Customer?,
        phone: String,
        t0: Long,
        simulated: Boolean,
        yon: CagriYonu = CagriYonu.GELEN,
    ) {
        val app = context.applicationContext
        val locked = (app.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager).isKeyguardLocked

        lastCustomer = customer
        lastPhone = phone
        lastYon = yon

        main.post {
            val shown = if (locked) {
                // İki yol BİRDEN denenir, çünkü kilitli ekranda kabuklar ikiye ayrılıyor:
                //  - Samsung tarzı: çağrı bildirimle gelir, keyguard örtülmez → kartı
                //    tam ekran Activity gösterir; overlay keyguard altında kalır, zararsız.
                //  - MIUI tarzı: tam ekran çağrı ekranı keyguard'ı örter ve Activity'mizin
                //    üstüne biner → keyguard örtüldüğü anda SAW overlay'i çağrı ekranının
                //    ÜSTÜNDE görünür olur (MIUI'nin "Kilit ekranında göster" izni tam bunu açar).
                // Overlay burada ölçüm YAZMAZ; yazsaydı tek çağrı iki kayıt üretirdi.
                val fsi = showFullScreen(app, customer, phone, t0, simulated, yon)
                if (Settings.canDrawOverlays(app)) {
                    showOverlay(app, customer, phone, t0, simulated, yon, locked = true, record = false)
                }
                fsi
            } else {
                Settings.canDrawOverlays(app) &&
                    showOverlay(app, customer, phone, t0, simulated, yon, locked = false, record = true)
            }
            // BİLDİRİM HER ZAMAN ÇIKAR (2026-07-27 saha isteği: "hem kart hem bildirim aynı
            // anda gelmeli"). Eskiden yalnız kart gösterilemediğinde çıkıyordu.
            //
            // `kartVar` bilgisi iki şeyi belirler:
            //  • KANAL: kart ekrandayken bildirim SESSİZ kanaldan düşer (heads-up yok) — yoksa
            //    heads-up kartın üstüne biner ve bayi kartı göremez, bu bir gerileme olurdu.
            //    Kart yoksa bildirim tek yüzeydir ve yüksek öncelikli kanaldan heads-up çıkar.
            //  • ÖLÇÜM: gecikme kaydı yalnız bildirim TEK yüzeyken yazılır. Aksi hâlde tek çağrı
            //    iki ölçüm üretir ve go/no-go sayacı şişerdi (DECISIONS'taki overlay kuralının
            //    aynısı).
            showNotification(app, customer, phone, t0, simulated, locked, yon, kartVar = shown)
        }
    }

    /**
     * Son gösterilen kartı yeniden gösterir — [CallSessionWatcher] yanıt ve kapanış
     * anlarında çağırır. Ölçüm YAZILMAZ: bu bir tanıma değil, aynı çağrının devamı.
     *
     * Kilitliyken YOL AYRIMI kritik ve sahada kanıtlandı:
     *  - Overlay, keyguard örtülü olsa bile MIUI'de ASLA üste çizilmiyor (kilit açılınca
     *    ortaya çıkıyordu). Kilitliyken overlay KULLANILMAZ.
     *  - En son başlayan showWhenLocked Activity en üstte çizilir. Çağrı ekranından SONRA
     *    başlarsak onun üstüne çıkarız — rakip uygulamanın yanıt anında yaptığı tam bu.
     */
    fun reshow(context: Context, yon: CagriYonu? = null, numara: String? = null) {
        // [numara] yalnız bildirimden gelen yeniden gösterimde doludur. Süreç çağrıdan sonra
        // ölmüş olabilir (bildirim gölgede yaşamaya devam eder, statik alanlar ölür); numara
        // bildirimin kendi niyetinde taşındığı için kart o durumda da açılabilir.
        val app = context.applicationContext
        val phone = numara ?: lastPhone ?: return
        // Numara elimizdekiyle aynıysa müşteri de elimizdedir; farklıysa (süreç ölmüş, alanlar
        // boşalmış) yeniden aranır. Arama uygulama bağlamıyla yapılır — çağıran, kendisi ölmek
        // üzere olan ince bir Activity olabilir.
        val customer = if (phone == lastPhone) lastCustomer else CustomerLookup.find(app, phone)
        lastPhone = phone
        lastCustomer = customer
        // Cevapsıza dönen çağrıda yön DEĞİŞİR; verilmezse çağrının kendi yönü korunur.
        val etkinYon = yon ?: lastYon
        lastYon = etkinYon
        val locked = (app.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager).isKeyguardLocked
        main.post {
            if (locked) {
                val i = Intent(app, CallerActivity::class.java)
                    .addFlags(
                        Intent.FLAG_ACTIVITY_NEW_TASK or
                            Intent.FLAG_ACTIVITY_SINGLE_TOP or
                            Intent.FLAG_ACTIVITY_CLEAR_TOP
                    )
                    .putExtra(CallerActivity.EXTRA_PHONE, phone)
                    .putExtra(CallerActivity.EXTRA_DIRECTION, etkinYon.kuyrukKodu)
                    .putExtra(CallerActivity.EXTRA_RECORD, false)
                // Arka plandan başlatma muafiyeti: SYSTEM_ALERT_WINDOW iznimiz var.
                runCatching { app.startActivity(i) }
                    .onFailure { Log.w(TAG, "yeniden gosterim reddedildi: ${it.javaClass.simpleName}") }
            } else {
                if (!Settings.canDrawOverlays(app)) return@post
                showOverlay(app, customer, phone, System.nanoTime(), simulated = false, yon = etkinYon, locked = false, record = false)
            }
        }
    }

    // --- Kilitli ekran yolu: tam ekran niyetli bildirim ---

    /**
     * Bildirimi gönderir; sistem kilit ekranında [CallerActivity]'yi doğrudan açar.
     * Ölçüm kaydını Activity'nin kendisi yazar (kart gerçekten çizildiğinde), burada değil —
     * bildirimin gönderilmiş olması kartın görüldüğü anlamına gelmez.
     */
    private fun showFullScreen(
        context: Context,
        customer: CustomerLookup.Customer?,
        phone: String,
        t0: Long,
        simulated: Boolean,
        yon: CagriYonu,
    ): Boolean {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        // Android 14+: bu izin yalnız arama ve alarm uygulamalarına otomatik verilir.
        // Yoksa bildirim tam ekran açılmaz, sıradan bir bildirime düşer.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE && !nm.canUseFullScreenIntent()) {
            Log.w(TAG, "tam ekran niyet izni yok, kilit ekraninda kart gosterilemez")
            return false
        }

        // Tam ekran niyet taşıyıcısı YÜKSEK öncelikli kanaldan gider: sistem Activity'yi ancak
        // yüksek önemli bir bildirimin tam ekran niyetiyle açar. Sessiz kanal buradaki işi
        // yapamaz — kilit ekranı yolu tamamen ölürdü.
        ensureChannel(nm, kartVar = false)

        val intent = Intent(context, CallerActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_NO_USER_ACTION)
            .putExtra(CallerActivity.EXTRA_PHONE, phone)
            .putExtra(CallerActivity.EXTRA_T0, t0)
            .putExtra(CallerActivity.EXTRA_SIMULATED, simulated)
            .putExtra(CallerActivity.EXTRA_DIRECTION, yon.kuyrukKodu)

        val pi = PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val notification = buildNotification(context, customer, phone, yon)
            .setFullScreenIntent(pi, true)
            .build()

        return try {
            nm.notify(NOTIFICATION_ID, notification)
            Log.i(TAG, "tam ekran niyet gonderildi (kilitli ekran)")
            true
        } catch (e: SecurityException) {
            Log.e(TAG, "bildirim gonderilemedi: POST_NOTIFICATIONS reddedilmis")
            false
        }
    }

    // --- Kilitsiz ekran yolu: overlay penceresi ---

    private fun showOverlay(
        context: Context,
        customer: CustomerLookup.Customer?,
        phone: String,
        t0: Long,
        simulated: Boolean,
        yon: CagriYonu,
        locked: Boolean,
        record: Boolean,
    ): Boolean {
        val wm = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        dismiss(wm)
        // Keyguard arkasında bekleyen kart Activity'si varsa kapat — kilit açılınca
        // overlay ile üst üste iki kart çıkmasın.
        CallerActivity.active?.finish()

        val card = CallerCard.build(context, customer, phone, yon)

        val params = WindowManager.LayoutParams(
            // MATCH_PARENT DEĞİL: kart ekran kenarına dayanıyordu (saha bildirimi 2026-07-27).
            // Pencere iki yandan 16dp dar; yan şeritlerde hiç görünüm olmadığı için oradaki
            // dokunuşlar alttaki çağrı ekranına düşmeye devam eder.
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            // NOT_FOCUSABLE: ses/geri tuşlarını biz yutmayız. LAYOUT_IN_SCREEN: zemin durum
            // çubuğunun arkasına uzanır, içerik kökün iç boşluğuyla aşağı iner.
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            android.graphics.PixelFormat.TRANSLUCENT,
        ).apply {
            // TAM EKRAN (prototip CallScreen `inset-0`, kullanıcı kararı 2026-12-16).
            gravity = Gravity.TOP or Gravity.START
        }

        return try {
            wm.addView(card, params)
            Log.i(TAG, if (locked) "pencere eklendi (kilitli, sessiz)" else "pencere eklendi (kilitsiz ekran)")
            current = card

            if (record) {
                val observer = card.viewTreeObserver
                observer.addOnDrawListener(object : ViewTreeObserver.OnDrawListener {
                    private var recorded = false
                    override fun onDraw() {
                        if (recorded) return
                        recorded = true
                        val ms = (System.nanoTime() - t0) / 1_000_000
                        card.post {
                            @Suppress("DEPRECATION")
                            card.viewTreeObserver.removeOnDrawListener(this)
                        }
                        LatencyLog.record(context, ms, customer != null, simulated, "overlay", locked, yon.olcumKodu)
                    }
                })
            }

            card.setOnClickListener { dismiss(wm) }
            val gen = ++generation
            main.postDelayed({ if (generation == gen) dismiss(wm) }, SAFETY_DISMISS_MS)
            true
        } catch (e: WindowManager.BadTokenException) {
            // İzin çalışma anında geri alınmış olabilir (bazı OEM'ler yapıyor).
            false
        } catch (e: SecurityException) {
            false
        }
    }

    /**
     * Kartı HER YOLDAN kapatır: overlay penceresi, kilit ekranındaki [CallerActivity] ve
     * bildirim. Karttaki bir eylem düğmesi uygulamayı açtığında çağrılır.
     *
     * Eylem tek başına kartı kapatMIYORDU: bayi "Sipariş Oluştur"a dokunduğunda uygulama
     * açılıyor ama kart üstünde asılı kalıyordu (cihazda görüldü, 2026-07-26).
     *
     * [lastPhone] de TEMİZLENİR — yoksa çağrı yanıtlandığında [CallSessionWatcher] kartı
     * yeniden gösterir ve bayinin az önce açtığı ekranın üstüne biner. Bayi eylemini seçti;
     * o çağrı için kartın işi bitmiştir.
     */
    fun kapat(context: Context) {
        val app = context.applicationContext
        lastPhone = null
        lastCustomer = null
        main.post {
            dismiss(app.getSystemService(Context.WINDOW_SERVICE) as WindowManager)
            CallerActivity.active?.finish()
            (app.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                .cancel(NOTIFICATION_ID)
            // Bekleyen emniyet zamanlayıcısı bundan sonra gösterilecek bir kartı kapatmasın.
            generation++
        }
    }

    private fun dismiss(wm: WindowManager) {
        current?.let {
            try {
                wm.removeView(it)
            } catch (_: IllegalArgumentException) {
                // Zaten kaldırılmış.
            }
        }
        current = null
    }

    // --- Son çare: yüksek öncelikli bildirim ---

    private fun showNotification(
        context: Context,
        customer: CustomerLookup.Customer?,
        phone: String,
        t0: Long,
        simulated: Boolean,
        locked: Boolean,
        yon: CagriYonu,
        kartVar: Boolean,
    ) {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        ensureChannel(nm, kartVar)
        try {
            nm.notify(
                NOTIFICATION_ID,
                buildNotification(context, customer, phone, yon, kartVar).build(),
            )
            // Kart zaten gösterildiyse ölçüm ORADA yazıldı; burada ikinci kez yazmak tek çağrıyı
            // iki kayda böler ve go/no-go sayacını şişirir.
            if (!kartVar) {
                val ms = (System.nanoTime() - t0) / 1_000_000
                LatencyLog.record(context, ms, customer != null, simulated, "notification", locked, yon.olcumKodu)
            }
        } catch (_: SecurityException) {
            if (!kartVar) {
                LatencyLog.record(context, -1, customer != null, simulated, "failed", locked, yon.olcumKodu)
            }
        }
    }

    private fun buildNotification(
        context: Context,
        customer: CustomerLookup.Customer?,
        phone: String,
        yon: CagriYonu,
        kartVar: Boolean = false,
    ): Notification.Builder {
        val title = customer?.name ?: "Kayıtlı olmayan numara"
        val body = customer
            ?.let { "${it.address.orEmpty()}  ·  ${CallerCard.balanceLine(it.balanceKurus)}" }
            ?: phone

        // Kart çağrı ekranının altında kalırsa bilginin tamamını taşıyan tek yer bu
        // bildirim olur; o yüzden genişletilmiş hali kartla aynı içeriği verir —
        // son sipariş satırı dahil (kartta olan burada da olmalı).
        val big = customer?.let {
            buildString {
                it.address?.takeIf(String::isNotBlank)?.let { a -> appendLine(a) }
                appendLine(CallerCard.balanceLine(it.balanceKurus))
                it.sonSiparis?.let { s -> appendLine(CallerCard.sonSiparisSatiri(s)) }
                it.note?.takeIf(String::isNotBlank)?.let { n -> appendLine(n) }
            }.trimEnd()
        } ?: phone

        val builder = Notification.Builder(context, if (kartVar) CHANNEL_ID_SESSIZ else CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_sipario)
            .setContentTitle(title)
            .setContentText(body)
            // Yön bildirimde de görünür: kart çağrı ekranının altında kaldığında bayinin
            // "bu benim aradığım numara mı" sorusuna cevap veren tek yüzey burasıdır.
            .setSubText(yon.kisaEtiket)
            .setStyle(Notification.BigTextStyle().bigText(big))
            .setCategory(Notification.CATEGORY_CALL)
            // Kilit ekranında içerik gizlenmesin: kart çağrı ekranının altında kalırsa
            // müşteriyi ve borcu gösteren tek yer bu bildirim olur.
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            // BİLDİRİME DOKUNMAK KARTI GERİ GETİRİR (2026-09-15 saha isteği). Kart dokunulunca
            // kapanıyor ama çağrı sürerken adres/borç yeniden lazım olabiliyordu; o ana kadar
            // bildirimin gövdesine dokunmak HİÇBİR ŞEY yapmıyordu (contentIntent yoktu).
            //
            // `autoCancel` KAPALI: açık olsaydı ilk dokunuşta bildirim de silinir ve kart bir
            // daha geri getirilemezdi — istenen tam tersi, kart istendiği kadar açılıp kapanır.
            // Bildirimi [kapat] temizler (bayi bir eylem seçtiğinde) ya da bayi kendisi kaydırır.
            .setAutoCancel(false)
            .setContentIntent(
                PendingIntent.getActivity(
                    context,
                    KART_ISTEK_KODU,
                    // Numara ve yön niyette TAŞINIR: süreç ölmüş olsa bile kart açılabilsin.
                    Intent(context, KartiAcActivity::class.java)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                        .putExtra(KartiAcActivity.EXTRA_PHONE, phone)
                        .putExtra(KartiAcActivity.EXTRA_DIRECTION, yon.kuyrukKodu),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
            )

        // ÇİFT SES/TİTREŞİM YOK: telefon zaten ÇALIYOR. Sessizlik KANAL üzerinden sağlanıyor
        // (bkz. [ensureChannel]) — Android 8+'da ses ve titreşim kanalın işidir, bildirim
        // düzeyinde `setSound(null)` yok sayılır. Çerçevenin `Notification.Builder`ında
        // `setSilent` YOKTUR (o `NotificationCompat`ın API'si; derleyici doğruladı), bu yüzden
        // tek doğru yol iki ayrı kanal.

        // EYLEM DÜĞMELERİ — kartla AYNI listeden ([CallerCard.eylemListesi]) ve AYNI köprüden
        // ([CallerCard.eylemNiyeti]). Bildirimden basılan düğme, karttan basılmış gibi davranır.
        //
        // requestCode SIRA NUMARASI: `PendingIntent` eşitliği ekstraları saymaz (`filterEquals`),
        // yani aynı requestCode ile kurulan iki eylem tek bir PendingIntent'e çöker ve iki düğme
        // de aynı işi yapardı. Sıra numarası bunu ayırır.
        CallerCard.eylemListesi(customer).forEachIndexed { sira, e ->
            val pi = PendingIntent.getActivity(
                context,
                EYLEM_ISTEK_KODU + sira,
                CallerCard.eylemNiyeti(context, e.kod, phone),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            builder.addAction(Notification.Action.Builder(null, e.etiket, pi).build())
        }
        return builder
    }

    /**
     * İKİ KANAL, çünkü kanal önemi OLUŞTURULDUKTAN SONRA değiştirilemez (Android 8+; sonrası
     * kullanıcının ayarıdır). Kart varken/yokken farklı davranış gerektiği için tek kanalla
     * çözülemezdi:
     *  • [CHANNEL_ID] — yüksek önem. Kart HİÇ gösterilemediğinde bildirim tek yüzeydir;
     *    heads-up olarak öne çıkması gerekir.
     *  • [CHANNEL_ID_SESSIZ] — düşük önem, ses ve titreşim kapalı. Kart ekrandayken bildirim
     *    yalnız gölgede birikir; heads-up olsaydı kartın üstünü örter ve bayi kartı göremezdi.
     * Bayi ikisini sistem ayarlarından ayrı ayrı kısabilir — adları da bu yüzden ayrıştırıldı.
     */
    private fun ensureChannel(nm: NotificationManager, kartVar: Boolean) {
        if (kartVar) {
            if (nm.getNotificationChannel(CHANNEL_ID_SESSIZ) != null) return
            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID_SESSIZ,
                    "Arayan bilgisi (sessiz)",
                    NotificationManager.IMPORTANCE_LOW,
                ).apply {
                    description = "Kart ekrandayken aynı bilgiyi taşıyan sessiz bildirim"
                    setShowBadge(false)
                    setSound(null, null)
                    enableVibration(false)
                }
            )
            return
        }
        if (nm.getNotificationChannel(CHANNEL_ID) != null) return
        nm.createNotificationChannel(
            NotificationChannel(CHANNEL_ID, "Gelen arama", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Arayan müşteri bilgisi"
                setShowBadge(false)
            }
        )
    }
}
