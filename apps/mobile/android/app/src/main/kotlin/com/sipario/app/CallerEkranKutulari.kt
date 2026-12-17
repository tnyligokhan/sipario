package com.sipario.app

import android.content.Context
import android.content.Intent
import android.graphics.drawable.GradientDrawable
import android.net.Uri
import android.util.Log
import android.view.Gravity
import android.view.View
import android.widget.LinearLayout
import android.widget.ScrollView
import com.sipario.app.CallerCardViews.dikey
import com.sipario.app.CallerCardViews.hapZemin
import com.sipario.app.CallerTema.dp
import com.sipario.app.CallerTema.ikon
import com.sipario.app.CallerTema.para
import com.sipario.app.CallerTema.satirParams
import com.sipario.app.CallerTema.yazi
import java.time.Instant
import java.time.format.DateTimeParseException

/**
 * Çağrı kartının BİLGİ KUTUSU — prototip `CallScreen`. Flutter karşılığı
 * `cagri_karti_ayrinti.dart`.
 *
 * Sipariş kutusu tektir: açık sipariş varsa tereyağı kutu, yoksa her zamanki sipariş tek
 * satırda kâğıt zemin kutuda. Favori ürün varsa altında "Favori ürünleri" kutusu durur.
 * Kutu 22 dp köşe, 14 dp iç boşluk.
 */
internal object CallerEkranKutulari {

    private const val TAG = "SiparioEkranKutu"

    /** Bilgi alanının ekran boyuna oranla azami boyu (bkz. [sinirliAlan]). */
    private const val AZAMI_ORAN = 0.5f

    private fun kutu(context: Context, zemin: Int) = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        background = GradientDrawable().apply {
            cornerRadius = dp(context, 22).toFloat()
            setColor(zemin)
        }
        layoutParams = satirParams(context, ust = 16)
    }

    private fun agirlikli() = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)

    /** "Açık siparişi var" — tereyağı kutu: ne, ne kadar, ne zamandır, kimde, "Kuryeyi ara". */
    fun acikSiparis(context: Context, p: CallerTema.Palet, s: CallerAyrinti.AcikSiparis): View {
        val k = kutu(context, p.butter).apply {
            val ic = dp(context, 14)
            setPadding(ic, ic, ic, ic)
        }
        val ink = p.butterInk
        val soluk = (0x99 shl 24) or (ink and 0x00FFFFFF)
        val ust = LinearLayout(context).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
        ust.addView(yazi(context, "Açık siparişi var", 12.5f, ink, agirlik = 700, tekSatir = true).apply { layoutParams = agirlikli() })
        val yas = gecenSure(s.occurredAt)
        val sag = listOfNotNull(s.kod?.let { "#$it" }, yas.takeIf { it.isNotEmpty() }).joinToString(" · ")
        if (sag.isNotEmpty()) ust.addView(yazi(context, sag, 12.5f, soluk, agirlik = 700, tabular = true, tekSatir = true))
        k.addView(ust)

        val orta = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = satirParams(context, ust = 8)
        }
        orta.addView(
            yazi(context, s.ozet.ifEmpty { "Sipariş" }, 15f, ink, agirlik = 800, tekSatir = true).apply {
                layoutParams = agirlikli()
                setPadding(0, 0, dp(context, 12), 0)
            }
        )
        orta.addView(yazi(context, para(s.tutarKurus), 15f, ink, agirlik = 800, baslik = true, tabular = true))
        k.addView(orta)

        val alt = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(context, 36))
                .apply { topMargin = dp(context, 8) }
        }
        val kuryede = s.kuryeAdi != null || s.sizde
        alt.addView(ikon(context, if (kuryede) R.drawable.sip_ic_moped else R.drawable.sip_ic_hourglass, 15, ink))
        val kimde = when {
            s.sizde -> "Sizde"
            s.kuryeAdi != null -> "${s.kuryeAdi} götürüyor"
            else -> "Henüz kuryeye verilmedi"
        }
        alt.addView(
            yazi(context, kimde, 13f, ink, agirlik = 600, tekSatir = true).apply {
                layoutParams = agirlikli()
                setPadding(dp(context, 6), 0, dp(context, 8), 0)
            }
        )
        val tel = s.kuryeTelefonu
        if (s.kuryeAranabilir && tel != null) alt.addView(kuryeyiAra(context, p, tel))
        k.addView(alt)
        return k
    }

    private fun kuryeyiAra(context: Context, p: CallerTema.Palet, tel: String): View = LinearLayout(context).apply {
        orientation = LinearLayout.HORIZONTAL
        gravity = Gravity.CENTER_VERTICAL
        background = hapZemin(context, p.hero)
        setPadding(dp(context, 14), 0, dp(context, 14), 0)
        layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, dp(context, 36))
        isClickable = true
        contentDescription = "Kuryeyi ara"
        addView(ikon(context, R.drawable.sip_ic_phone, 14, CallerCardViews.BEYAZ))
        addView(yazi(context, "Kuryeyi ara", 12.5f, CallerCardViews.BEYAZ, agirlik = 700, tekSatir = true).apply { setPadding(dp(context, 6), 0, 0, 0) })
        setOnClickListener {
            runCatching {
                context.startActivity(
                    Intent(Intent.ACTION_DIAL, Uri.parse("tel:${tel.filter { it.isDigit() || it == '+' }}"))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
            }.onFailure { Log.w(TAG, "arama ekrani acilamadi: ${it.javaClass.simpleName}") }
            CallerOverlay.kapat(context)
        }
    }

    /** Prototip `elapsed`: "30 dk" · "1 sa 5 dk" (Dart `cagriGecenSure` aynası). */
    private fun gecenSure(iso: String): String = try {
        val dk = java.time.Duration.between(Instant.parse(iso), Instant.now()).toMinutes().coerceAtLeast(0)
        if (dk < 60) "$dk dk" else "${dk / 60} sa ${dk % 60} dk"
    } catch (e: DateTimeParseException) {
        ""
    }

    /**
     * "Her zamanki siparişi" — son teslim edilen siparişin kalemleri tek satırda ("2 × Damacana,
     * 1 × Tüp") ve güncel (müşteriye özel dahil) toplamı. Yoksa null.
     */
    fun herZamanki(context: Context, p: CallerTema.Palet, a: CallerAyrinti.Ayrinti): View? {
        if (a.herZamanki.isEmpty()) return null
        val k = kutu(context, p.bg).apply {
            setPadding(dp(context, 14), dp(context, 12), dp(context, 14), dp(context, 12))
        }
        k.addView(yazi(context, "Her zamanki siparişi", 12f, p.muted, agirlik = 600, tekSatir = true))
        val satir = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = satirParams(context, ust = 2)
        }
        val kalemler = a.herZamanki.joinToString(", ") { "${it.adet} × ${it.ad}" }
        satir.addView(
            yazi(context, kalemler, 14.5f, p.ink, agirlik = 700, tekSatir = true).apply {
                layoutParams = agirlikli()
                setPadding(0, 0, dp(context, 12), 0)
            }
        )
        satir.addView(yazi(context, para(a.herZamankiToplamKurus), 14.5f, p.ink, agirlik = 800, baslik = true, tabular = true))
        k.addView(satir)
        return k
    }

    /** "Favori ürünleri" — ürün adları, en çok iki satır (Dart `CagriFavoriKutusu`). Yoksa null. */
    fun favoriler(context: Context, p: CallerTema.Palet, a: CallerAyrinti.Ayrinti): View? {
        if (a.favoriler.isEmpty()) return null
        val k = kutu(context, p.bg).apply {
            setPadding(dp(context, 14), dp(context, 12), dp(context, 14), dp(context, 12))
        }
        val baslik = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        baslik.addView(ikon(context, R.drawable.sip_ic_star, 13, p.muted))
        baslik.addView(
            yazi(context, "Favori ürünleri", 12f, p.muted, agirlik = 600, tekSatir = true).apply {
                setPadding(dp(context, 6), 0, 0, 0)
            }
        )
        k.addView(baslik)
        k.addView(
            yazi(context, a.favoriler.joinToString(", "), 14.5f, p.ink, agirlik = 700, satirlar = 2).apply {
                layoutParams = satirParams(context, ust = 2)
            }
        )
        return k
    }

    /**
     * Ad ile düğmeler arasındaki bilgiyi taşıyan KAYDIRILABİLİR alan; boyu ekranın en fazla
     * [AZAMI_ORAN]'ı kadar.
     *
     * NEDEN SINIR: kart çağrı ekranının ORTASINA yerleşir; altta telefonun kendi Cevapla/Reddet
     * düğmeleri, üstte sistemin çağrı bildirimi durur. Bugünkü sade kartta içerik bu sınıra
     * yaklaşmaz; sınır büyük yazı tipinde kartın o düğmeleri örtmemesi içindir. Başlık ve
     * düğmeler sabit kalır, aradaki bilgi kaydırılır.
     */
    fun sinirliAlan(context: Context): Pair<ScrollView, LinearLayout> {
        val azami = (context.resources.displayMetrics.heightPixels * AZAMI_ORAN).toInt()
        val icerik = dikey(context)
        val kaydirma = object : ScrollView(context) {
            override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
                super.onMeasure(widthMeasureSpec, MeasureSpec.makeMeasureSpec(azami, MeasureSpec.AT_MOST))
            }
        }.apply {
            isVerticalScrollBarEnabled = false
            overScrollMode = View.OVER_SCROLL_NEVER
            // Boş alana dokunmak kartı KAPATMAZ: kökün tıklaması kapatmadır, yalnız kapat
            // düğmesinden tetiklenir.
            isClickable = true
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply { topMargin = dp(context, 12) }
            addView(icerik)
        }
        return kaydirma to icerik
    }
}
