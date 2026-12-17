package com.sipario.app

import android.animation.ObjectAnimator
import android.animation.ValueAnimator
import android.content.Context
import android.graphics.drawable.GradientDrawable
import android.util.Log
import android.view.Gravity
import android.view.View
import android.widget.LinearLayout
import com.sipario.app.CallerTema.dp
import com.sipario.app.CallerTema.ikon
import com.sipario.app.CallerTema.para
import com.sipario.app.CallerTema.satirParams
import com.sipario.app.CallerTema.yazi

/**
 * Çağrı kartının ÜST KISMI ve DÜĞMELERİ — prototip `CallScreen`
 * (docs/tasarim/sipario-v2.html). Flutter karşılığı `cagri_karti_baslik.dart` +
 * `cagri_karti_govde.dart`; iki yüzey aynı sırayı, aynı sözcükleri ve aynı ölçüleri taşır.
 *
 * Kart beyazdır (temada `surface`), yazılar mürekkep ve sönük gri; tek ana düğme siyahtır
 * (temada `accent`). Bilgi kutusu [CallerEkranKutulari]'nda.
 */
internal object CallerCardViews {

    private const val TAG = "SiparioCardViews"

    /** "Kuryeyi ara" gibi koyu zemin üstündeki yazı. */
    const val BEYAZ = 0xFFFFFFFF.toInt()

    /**
     * Prototip `head`: nokta + "Gelen arama" (+ kayıtlıda " · numara") + 36 dp kapat.
     * Cevapsızda nokta mercan ve nabızsız.
     */
    fun ustSerit(context: Context, p: CallerTema.Palet, kok: View, yon: CagriYonu, numara: String?): View {
        val satir = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            // Nabız halkası satırın dışına taşar; boş alana dokunmak kartı kapatmaz.
            clipChildren = false
            clipToPadding = false
            isClickable = true
        }
        val cevapsiz = yon == CagriYonu.CEVAPSIZ
        satir.addView(nokta(context, if (cevapsiz) p.danger else p.butter, nabiz = !cevapsiz))
        val metin = if (numara == null) yon.etiket else "${yon.etiket} · ${CallerCard.formatPhone(numara)}"
        satir.addView(
            yazi(context, metin, 12.5f, p.muted, agirlik = 600, tabular = true, tekSatir = true).apply {
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                setPadding(dp(context, 8), 0, dp(context, 8), 0)
            }
        )
        satir.addView(
            ikon(context, R.drawable.sip_ic_x, 16, p.ink).apply {
                background = daire(p.surface2)
                layoutParams = LinearLayout.LayoutParams(dp(context, 36), dp(context, 36))
                setPadding(dp(context, 10), dp(context, 10), dp(context, 10), dp(context, 10))
                contentDescription = "Kapat"
                // Kapatma mantığı çağıranda; düğme yalnız kökün listener'ını tetikler.
                setOnClickListener { kok.performClick() }
            }
        )
        return satir
    }

    /**
     * Prototip `a-pulse` nokta (8 dp): halka `0 → 22px` genişler, tereyağı %55 → %0, 1.6 sn
     * ease-out, sonsuz. Nabız işlevseldir: çağrının sürdüğünü söyler. Animatör görünümden
     * ayrılınca durur — kaldırılmış pencereyi canlı tutmasın.
     */
    private fun nokta(context: Context, renk: Int, nabiz: Boolean): View {
        val boy = dp(context, 8)
        val kutu = android.widget.FrameLayout(context).apply {
            layoutParams = LinearLayout.LayoutParams(boy, boy)
            clipChildren = false
            clipToPadding = false
        }
        val hale = View(context).apply {
            background = daire(renk)
            alpha = 0f
            layoutParams = android.widget.FrameLayout.LayoutParams(boy, boy)
        }
        kutu.addView(hale)
        kutu.addView(View(context).apply {
            background = daire(renk)
            layoutParams = android.widget.FrameLayout.LayoutParams(boy, boy)
        })
        if (!nabiz) return kutu
        // 8 dp nokta + iki yanda 22 dp halka = 52 dp çap → ölçek 6.5.
        val olcek = (8f + 2 * 22f) / 8f
        val animator = ObjectAnimator.ofPropertyValuesHolder(
            hale,
            android.animation.PropertyValuesHolder.ofFloat(View.SCALE_X, 1f, olcek),
            android.animation.PropertyValuesHolder.ofFloat(View.SCALE_Y, 1f, olcek),
            android.animation.PropertyValuesHolder.ofFloat(View.ALPHA, 0.55f, 0f),
        ).apply {
            duration = 1600
            interpolator = android.view.animation.DecelerateInterpolator()
            repeatCount = ValueAnimator.INFINITE
        }
        kutu.addOnAttachStateChangeListener(object : View.OnAttachStateChangeListener {
            override fun onViewAttachedToWindow(x: View) = animator.start()
            override fun onViewDetachedFromWindow(x: View) = animator.cancel()
        })
        return kutu
    }

    /** Kayıtlı müşteri: 24 sp ad, tek satır "#no adres, ilçe", etiketler. */
    fun kimBlok(context: Context, p: CallerTema.Palet, customer: CustomerLookup.Customer): View {
        val kutu = dikey(context)
        kutu.addView(
            yazi(context, customer.name, 24f, p.ink, agirlik = 800, baslik = true, harfAralik = -0.03f, tekSatir = true)
        )
        val adres = customer.address?.trim().orEmpty().ifEmpty { "Adres girilmemiş" }
        val ilce = customer.ilce?.trim().orEmpty()
        val yer = if (ilce.isEmpty()) adres else "$adres, $ilce"
        val no = customer.kod?.let { "#$it " }.orEmpty()
        kutu.addView(
            yazi(context, no + yer, 13.5f, p.muted, agirlik = 600, tekSatir = true).apply {
                if (no.isNotEmpty()) {
                    val sb = android.text.SpannableStringBuilder(no + yer)
                    sb.setSpan(android.text.style.ForegroundColorSpan(p.faint), 0, no.length, 0)
                    text = sb
                }
                layoutParams = satirParams(context, ust = 2)
            }
        )
        kutu.addView(etiketler(context, p, customer))
        return kutu
    }

    /**
     * Kara liste (dolu mercan), borç (mercan %10) ya da "Borcu yok" (nötr), "Bugün N. araması"
     * (nötr) tek satırda; müşteri notu (tereyağı %45) uzun olabildiği için kendi satırında.
     * Çalan çağrı henüz kayıtta değildir: N = bugün kayda geçmiş gelen arama + 1.
     */
    private fun etiketler(context: Context, p: CallerTema.Palet, c: CustomerLookup.Customer): View {
        val a = c.ayrinti
        val kutu = dikey(context).apply { layoutParams = satirParams(context, ust = 10) }
        val satir = LinearLayout(context).apply { orientation = LinearLayout.HORIZONTAL }
        fun ekle(v: View) {
            if (satir.childCount > 0) (v.layoutParams as LinearLayout.LayoutParams).marginStart = dp(context, 6)
            satir.addView(v)
        }
        if (a.karaListede) ekle(etiket(context, "Kara listede", p.danger, p.durumInk, R.drawable.sip_ic_user_x))
        val bal = c.balanceKurus
        ekle(
            etiket(
                context,
                when { bal > 0 -> "${para(bal)} borcu var"; bal < 0 -> "${para(-bal)} alacağı var"; else -> "Borcu yok" },
                if (bal > 0) (0x1A shl 24) or (p.danger and 0x00FFFFFF) else p.surface2,
                if (bal > 0) p.danger else p.muted,
            )
        )
        val kacinci = a.oncekiArama + 1
        if (kacinci >= 2) ekle(etiket(context, "Bugün $kacinci. araması", p.surface2, p.muted, R.drawable.sip_ic_phone_incoming))
        kutu.addView(satir)
        val not = c.note?.trim().orEmpty()
        if (not.isNotEmpty()) {
            kutu.addView(
                etiket(context, not, (0x73 shl 24) or (p.butter and 0x00FFFFFF), p.ink, R.drawable.sip_ic_sticky_note, agirlik = 600)
                    .apply { (layoutParams as LinearLayout.LayoutParams).topMargin = dp(context, 6) }
            )
        }
        return kutu
    }

    /** 28 dp etiket (prototip `h-7 px-2.5 rounded-full text-[12px] font-bold`). */
    private fun etiket(context: Context, metin: String, zemin: Int, renk: Int, ikonId: Int? = null, agirlik: Int = 700): View =
        LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            background = hapZemin(context, zemin)
            setPadding(dp(context, 10), 0, dp(context, 10), 0)
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, dp(context, 28))
            if (ikonId != null) addView(ikon(context, ikonId, 13, renk))
            addView(
                yazi(context, metin, 12f, renk, agirlik = agirlik, tabular = true, tekSatir = true)
                    .apply { if (ikonId != null) setPadding(dp(context, 4), 0, 0, 0) }
            )
        }

    /** Kayıtsız numara (prototip `!c` dalı): 26 sp numara + "Bu numara defterinizde yok". */
    fun kayitsizBlok(context: Context, p: CallerTema.Palet, phone: String, ayrinti: CallerAyrinti.Ayrinti): View {
        val kutu = dikey(context)
        kutu.addView(
            yazi(context, CallerCard.formatPhone(phone), 26f, p.ink, agirlik = 800, baslik = true, tabular = true, harfAralik = -0.03f, tekSatir = true)
        )
        val kacinci = ayrinti.oncekiArama + 1
        val ek = if (kacinci >= 2) " · bugün $kacinci. araması" else ""
        kutu.addView(
            yazi(context, "Bu numara defterinizde yok$ek", 13.5f, p.muted, agirlik = 600, satirlar = 2).apply {
                if (ek.isNotEmpty()) {
                    val sb = android.text.SpannableStringBuilder(text)
                    sb.setSpan(android.text.style.ForegroundColorSpan(p.ink), sb.length - ek.length + 3, sb.length, 0)
                    text = sb
                }
                layoutParams = satirParams(context, ust = 4)
            }
        )
        return kutu
    }

    // ── Düğmeler ─────────────────────────────────────────────────────────────────────────────

    /**
     * Prototipin düğmeleri; kart içinde bilgi kutusunun altında durur (alt şerit yok).
     * Kayıtlı: açık sipariş varsa "Siparişi gör" + "Müşteri kartı"; her zamanki varsa
     * "Aynısını gönder ₺X", altında "Farklı sipariş" + "Müşteri kartı"; yoksa "Sipariş aç" +
     * "Müşteri kartı". Kayıtsız: "Sipariş aç ve kaydet", "Yalnız müşteri olarak kaydet",
     * "Kişisel numara, bir daha gösterme" (yalnız patron).
     */
    fun eylemler(
        context: Context,
        p: CallerTema.Palet,
        customer: CustomerLookup.Customer?,
        phone: String,
        yetki: CallerAyrinti.Yetki,
    ): View {
        val kutu = dikey(context).apply {
            layoutParams = satirParams(context, ust = 16)
            isClickable = true
        }
        if (customer == null) {
            kutu.addView(dugme(context, p, "Sipariş aç ve kaydet", R.drawable.sip_ic_clipboard_plus, ana = true, yukseklik = 56, eylem = "yeni_siparis", phone = phone))
            kutu.addView(dugme(context, p, "Yalnız müşteri olarak kaydet", R.drawable.sip_ic_user_plus, ana = false, yukseklik = 48, eylem = "kaydet", phone = phone, ust = 8))
            if (yetki.muaf) {
                kutu.addView(
                    yazi(context, "Kişisel numara, bir daha gösterme", 13f, p.muted, agirlik = 600, tekSatir = true).apply {
                        gravity = Gravity.CENTER
                        layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(context, 44))
                        isClickable = true
                        setOnClickListener { eylemiAc(context, "muaf", phone) }
                    }
                )
            }
            return kutu
        }

        val a = customer.ayrinti
        val musteri = dugme(context, p, "Müşteri kartı", R.drawable.sip_ic_id_card, ana = false, yukseklik = 48, eylem = "defter", phone = phone)
        if (a.acikSiparis != null) {
            kutu.addView(ikili(context, dugme(context, p, "Siparişi gör", R.drawable.sip_ic_receipt_text, ana = true, yukseklik = 48, eylem = "siparis_gor", phone = phone), musteri))
            return kutu
        }
        val herZamanki = a.herZamanki.isNotEmpty()
        if (herZamanki) kutu.addView(aynisiniGonder(context, p, a.herZamankiToplamKurus, phone))
        val siparis = dugme(context, p, if (herZamanki) "Farklı sipariş" else "Sipariş aç", R.drawable.sip_ic_clipboard_plus, ana = !herZamanki, yukseklik = 48, eylem = "siparis", phone = phone)
        kutu.addView(ikili(context, siparis, musteri).apply { if (herZamanki) (layoutParams as LinearLayout.LayoutParams).topMargin = dp(context, 8) })
        return kutu
    }

    /** Yan yana iki eşit düğme, aralarında 8 dp. */
    private fun ikili(context: Context, sol: View, sag: View): LinearLayout =
        LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutParams = satirParams(context, ust = 0)
            addView(sol.apply { layoutParams = LinearLayout.LayoutParams(0, dp(context, 48), 1f) })
            addView(sag.apply { layoutParams = LinearLayout.LayoutParams(0, dp(context, 48), 1f).apply { marginStart = dp(context, 8) } })
        }

    /** "Aynısını gönder" — 56 dp ana hap, sağda tutar ve tereyağı daire içinde tekrar ikonu. */
    private fun aynisiniGonder(context: Context, p: CallerTema.Palet, toplam: Long, phone: String): View =
        LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            background = hapZemin(context, p.accent)
            setPadding(dp(context, 20), 0, dp(context, 8), 0)
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(context, 56))
            isClickable = true
            contentDescription = "Aynısını gönder"
            setOnClickListener { eylemiAc(context, "tekrar", phone) }
            addView(
                yazi(context, "Aynısını gönder", 15.5f, p.accentInk, agirlik = 700, tekSatir = true).apply {
                    layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                }
            )
            addView(yazi(context, para(toplam), 14.5f, p.accentInk, agirlik = 800, baslik = true, tabular = true))
            // Koyu temada düğmenin kendisi tereyağıdır; daire o zaman mürekkebe döner (Dart aynası).
            val koyu = p.accent == p.butter
            addView(
                ikon(context, R.drawable.sip_ic_repeat, 18, if (koyu) p.butter else p.butterInk).apply {
                    background = daire(if (koyu) p.butterInk else p.butter)
                    layoutParams = LinearLayout.LayoutParams(dp(context, 40), dp(context, 40)).apply { marginStart = dp(context, 12) }
                    setPadding(dp(context, 11), dp(context, 11), dp(context, 11), dp(context, 11))
                }
            )
        }

    /** Prototip `Pill`: ana (siyah, temada `accent`) ya da ikincil (`ghost`, `surface2`); yazı 600. */
    private fun dugme(
        context: Context,
        p: CallerTema.Palet,
        etiket: String,
        ikonId: Int,
        ana: Boolean,
        yukseklik: Int,
        eylem: String,
        phone: String,
        ust: Int = 0,
    ): View {
        val renk = if (ana) p.accentInk else p.ink
        return LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            background = hapZemin(context, if (ana) p.accent else p.surface2)
            setPadding(dp(context, 12), 0, dp(context, 12), 0)
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(context, yukseklik))
                .apply { topMargin = dp(context, ust) }
            isClickable = true
            contentDescription = etiket
            setOnClickListener { eylemiAc(context, eylem, phone) }
            addView(ikon(context, ikonId, 17, renk))
            // tekSatir: düğme yüksekliği sabit; büyük yazı tipinde ikinci satıra taşıp kırpılmasın.
            addView(
                yazi(context, etiket, if (yukseklik >= 56) 15.5f else 14.5f, renk, agirlik = 600, tekSatir = true)
                    .apply { setPadding(dp(context, 8), 0, 0, 0) }
            )
        }
    }

    /**
     * Eylemi uygulamaya devreder ve KARTI KAPATIR. İkisi bir arada olmak zorunda: kart açık
     * kalırsa bayi açtığı ekranı kartın altında görür, kapanıp eylem iletilmezse dokunuş boşa
     * gider (2026-07-26). Eylemi MainActivity karşılar; motor yaşamıyorsa BEKLETİLİR.
     */
    fun eylemiAc(context: Context, eylem: String, phone: String) {
        // Niyet [CallerCard.eylemNiyeti]'nden — bildirim düğmesiyle BİREBİR aynı köprü.
        runCatching { context.startActivity(CallerCard.eylemNiyeti(context, eylem, phone)) }
            .onFailure { Log.w(TAG, "eylem acilamadi: ${it.javaClass.simpleName}") }
        CallerOverlay.kapat(context)
    }

    // ── Küçük yardımcılar ───────────────────────────────────────────────────────────────────

    fun dikey(context: Context) = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        layoutParams = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        )
    }

    fun daire(renk: Int) = GradientDrawable().apply {
        shape = GradientDrawable.OVAL
        setColor(renk)
    }

    fun hapZemin(context: Context, renk: Int) = GradientDrawable().apply {
        cornerRadius = dp(context, 999).toFloat()
        setColor(renk)
    }
}
