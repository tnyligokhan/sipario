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
 * Çağrı ekranının ÜST KISMI ve ALT DÜĞMELERİ — prototip `CallScreen`
 * (docs/tasarim/sipario-v2.html). Flutter karşılığı `cagri_karti_baslik.dart` +
 * `cagri_karti_govde.dart`; iki yüzey aynı sırayı, aynı sözcükleri ve aynı ölçüleri taşır.
 *
 * Zemin temadan bağımsız koyu mürekkeptir ([Ekran.ZEMIN]); üstündeki her şey beyazın
 * opaklığıdır (prototip `text-white/60`, `bg-white/[.07]`). Kutular [CallerEkranKutulari]'nda.
 */
internal object CallerCardViews {

    private const val TAG = "SiparioCardViews"

    /** Prototipin beyaz opaklıkları — Dart `CagriRenk` aynası. */
    object Ekran {
        const val ZEMIN = 0xFF181715.toInt()
        const val YAZI = 0xFFFFFFFF.toInt()
        const val YAZI80 = 0xCCFFFFFF.toInt()
        const val YAZI60 = 0x99FFFFFF.toInt()
        const val YAZI55 = 0x8CFFFFFF.toInt()
        const val YAZI50 = 0x80FFFFFF.toInt()
        const val YAZI45 = 0x73FFFFFF.toInt()
        const val YAZI40 = 0x66FFFFFF.toInt()
        const val KUTU = 0x12FFFFFF
        const val CAM = 0x1AFFFFFF
        const val AYRAC = 0x0FFFFFFF
        const val HAREKET_AYRAC = 0x12FFFFFF
    }

    /** Prototip `top`: nokta + "Gelen arama" + kapat. Cevapsızda nokta mercan ve nabızsız. */
    fun ustSerit(context: Context, p: CallerTema.Palet, kok: View, yon: CagriYonu): View {
        val satir = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(context, 20), dp(context, 8), dp(context, 20), dp(context, 8))
            // Nabız halkası satırın dışına taşar; boş alana dokunmak kartı kapatmaz.
            clipChildren = false
            clipToPadding = false
            isClickable = true
        }
        val cevapsiz = yon == CagriYonu.CEVAPSIZ
        satir.addView(nokta(context, if (cevapsiz) p.danger else p.butter, nabiz = !cevapsiz))
        satir.addView(
            yazi(context, yon.etiket, 13f, Ekran.YAZI60, agirlik = 600, tekSatir = true).apply {
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                setPadding(dp(context, 8), 0, 0, 0)
            }
        )
        satir.addView(
            ikon(context, R.drawable.sip_ic_x, 18, Ekran.YAZI).apply {
                background = daire(Ekran.CAM)
                layoutParams = LinearLayout.LayoutParams(dp(context, 40), dp(context, 40))
                setPadding(dp(context, 11), dp(context, 11), dp(context, 11), dp(context, 11))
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

    /** Kayıtlı müşteri: 30 sp ad, "#no telefon", kara liste ve bugünkü arama hapları. */
    fun kimBlok(
        context: Context,
        p: CallerTema.Palet,
        customer: CustomerLookup.Customer,
        phone: String,
    ): View {
        val kutu = dikey(context)
        kutu.addView(
            yazi(context, customer.name, 32f, Ekran.YAZI, agirlik = 800, baslik = true, harfAralik = -0.035f, satirlar = 2)
        )
        val satir = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = satirParams(context, ust = 4)
        }
        customer.kod?.let {
            satir.addView(
                yazi(context, "#$it", 14.5f, Ekran.YAZI40, agirlik = 600, tabular = true).apply {
                    setPadding(0, 0, dp(context, 8), 0)
                }
            )
        }
        satir.addView(yazi(context, CallerCard.formatPhone(phone), 14.5f, Ekran.YAZI60, agirlik = 600, tabular = true, tekSatir = true))
        kutu.addView(satir)
        haplar(context, p, customer.ayrinti, karaListe = true)?.let { kutu.addView(it) }
        return kutu
    }

    /** Kayıtsız numara (prototip `!c` dalı): 32 sp numara + "Bu numara defterinizde yok". */
    fun kayitsizBlok(context: Context, p: CallerTema.Palet, phone: String, ayrinti: CallerAyrinti.Ayrinti): View {
        val kutu = dikey(context).apply { setPadding(0, dp(context, 16), 0, 0) }
        kutu.addView(
            yazi(context, CallerCard.formatPhone(phone), 32f, Ekran.YAZI, agirlik = 800, baslik = true, tabular = true, harfAralik = -0.035f, tekSatir = true)
        )
        kutu.addView(
            yazi(context, "Bu numara defterinizde yok", 15f, Ekran.YAZI60, agirlik = 600).apply {
                layoutParams = satirParams(context, ust = 6)
            }
        )
        haplar(context, p, ayrinti, karaListe = false)?.let { kutu.addView(it) }
        return kutu
    }

    /**
     * Kara liste (mercan) ve "Bugün N. araması" (cam). Çalan çağrı henüz kayıtta değildir;
     * N = bugün kayda geçmiş gelen arama + 1. İkisi de yoksa null.
     */
    private fun haplar(context: Context, p: CallerTema.Palet, a: CallerAyrinti.Ayrinti, karaListe: Boolean): View? {
        val kara = karaListe && a.karaListede
        val kacinci = a.oncekiArama + 1
        if (!kara && kacinci < 2) return null
        val satir = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutParams = satirParams(context, ust = 12)
        }
        if (kara) satir.addView(hap(context, R.drawable.sip_ic_user_x, "Kara listede", p.danger))
        if (kacinci >= 2) {
            satir.addView(
                hap(context, R.drawable.sip_ic_phone_incoming, "Bugün $kacinci. araması", Ekran.CAM).apply {
                    (layoutParams as LinearLayout.LayoutParams).marginStart = if (kara) dp(context, 8) else 0
                }
            )
        }
        return satir
    }

    private fun hap(context: Context, ikonId: Int, metin: String, zemin: Int): View =
        LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            background = hapZemin(context, zemin)
            setPadding(dp(context, 12), 0, dp(context, 12), 0)
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, dp(context, 32))
            addView(ikon(context, ikonId, 13, Ekran.YAZI))
            addView(
                yazi(context, metin, 12.5f, Ekran.YAZI, agirlik = 700, tabular = true, tekSatir = true)
                    .apply { setPadding(dp(context, 6), 0, 0, 0) }
            )
        }

    // ── Alt düğme şeridi ─────────────────────────────────────────────────────────────────────

    /**
     * Prototipin alt şeridi. Kayıtlı: "Aynısını gönder ₺X" (her zamanki varsa), "Farklı
     * sipariş"/"Sipariş aç", "Müşteri kartı". Kayıtsız: "Sipariş aç ve kaydet", "Yalnız müşteri
     * olarak kaydet", "Kişisel numara, bir daha gösterme" (yalnız patron).
     */
    fun eylemler(
        context: Context,
        p: CallerTema.Palet,
        customer: CustomerLookup.Customer?,
        phone: String,
        yetki: CallerAyrinti.Yetki,
    ): View {
        val kutu = dikey(context).apply {
            setPadding(dp(context, 20), dp(context, 12), dp(context, 20), dp(context, 32))
        }
        // Üst ayraç çizgisi (prototip `border-t border-white/[.06]`).
        val sarmal = dikey(context).apply { isClickable = true }
        sarmal.addView(View(context).apply {
            setBackgroundColor(Ekran.AYRAC)
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(context, 1))
        })
        sarmal.addView(kutu)

        if (customer == null) {
            kutu.addView(dugme(context, p, "Sipariş aç ve kaydet", R.drawable.sip_ic_clipboard_plus, sari = true, yukseklik = 64, eylem = "yeni_siparis", phone = phone))
            kutu.addView(dugme(context, p, "Yalnız müşteri olarak kaydet", R.drawable.sip_ic_user_plus, sari = false, yukseklik = 48, eylem = "kaydet", phone = phone, ust = 10))
            if (yetki.muaf) {
                kutu.addView(
                    yazi(context, "Kişisel numara, bir daha gösterme", 13.5f, Ekran.YAZI55, agirlik = 600, tekSatir = true).apply {
                        gravity = Gravity.CENTER
                        layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(context, 44))
                        isClickable = true
                        setOnClickListener { eylemiAc(context, "muaf", phone) }
                    }
                )
            }
            return sarmal
        }

        val herZamanki = customer.ayrinti.herZamanki.isNotEmpty()
        if (herZamanki) kutu.addView(aynisiniGonder(context, p, customer.ayrinti.herZamankiToplamKurus, phone))
        val satir = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutParams = satirParams(context, ust = if (herZamanki) 10 else 0)
        }
        satir.addView(
            dugme(context, p, if (herZamanki) "Farklı sipariş" else "Sipariş aç", R.drawable.sip_ic_clipboard_plus, sari = !herZamanki, yukseklik = 48, eylem = "siparis", phone = phone).apply {
                layoutParams = LinearLayout.LayoutParams(0, dp(context, 48), 1f)
            }
        )
        satir.addView(
            dugme(context, p, "Müşteri kartı", R.drawable.sip_ic_id_card, sari = false, yukseklik = 48, eylem = "defter", phone = phone).apply {
                layoutParams = LinearLayout.LayoutParams(0, dp(context, 48), 1f).apply { marginStart = dp(context, 10) }
            }
        )
        kutu.addView(satir)
        return sarmal
    }

    /** "Aynısını gönder" — 64 dp tereyağı hap, sağda tutar ve mürekkep daire içinde tekrar ikonu. */
    private fun aynisiniGonder(context: Context, p: CallerTema.Palet, toplam: Long, phone: String): View =
        LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            background = hapZemin(context, p.butter)
            setPadding(dp(context, 24), 0, dp(context, 10), 0)
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(context, 64))
            isClickable = true
            contentDescription = "Aynısını gönder"
            setOnClickListener { eylemiAc(context, "tekrar", phone) }
            addView(
                yazi(context, "Aynısını gönder", 16f, p.butterInk, agirlik = 800, tekSatir = true).apply {
                    layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                }
            )
            addView(yazi(context, para(toplam), 15f, p.butterInk, agirlik = 800, baslik = true, tabular = true))
            addView(
                ikon(context, R.drawable.sip_ic_repeat, 19, p.butter).apply {
                    background = daire(Ekran.ZEMIN)
                    layoutParams = LinearLayout.LayoutParams(dp(context, 44), dp(context, 44)).apply { marginStart = dp(context, 12) }
                    setPadding(dp(context, 12), dp(context, 12), dp(context, 12), dp(context, 12))
                }
            )
        }

    /** Prototip `Pill`: tereyağı (birincil) ya da cam (ikincil); `md` 48 dp, `lg h-16` 64 dp, yazı 600. */
    private fun dugme(
        context: Context,
        p: CallerTema.Palet,
        etiket: String,
        ikonId: Int,
        sari: Boolean,
        yukseklik: Int,
        eylem: String,
        phone: String,
        ust: Int = 0,
    ): View {
        val renk = if (sari) p.butterInk else Ekran.YAZI
        return LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            background = hapZemin(context, if (sari) p.butter else Ekran.CAM)
            setPadding(dp(context, 12), 0, dp(context, 12), 0)
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(context, yukseklik))
                .apply { topMargin = dp(context, ust) }
            isClickable = true
            contentDescription = etiket
            setOnClickListener { eylemiAc(context, eylem, phone) }
            addView(ikon(context, ikonId, 17, renk))
            // tekSatir: düğme yüksekliği sabit; büyük yazı tipinde ikinci satıra taşıp kırpılmasın.
            addView(
                yazi(context, etiket, if (yukseklik >= 60) 16f else 14.5f, renk, agirlik = 600, tekSatir = true)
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
