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
import com.sipario.app.CallerTema.dp
import com.sipario.app.CallerTema.ikon
import com.sipario.app.CallerTema.para
import com.sipario.app.CallerTema.satirParams
import com.sipario.app.CallerTema.yazi

/**
 * Yerli çağrı kartının ZENGİN BÖLÜMLERİ (dilim 10, prototip CallScreen). Veri
 * [CallerAyrinti]'den gelir; iskeleti [CallerCard] kurar.
 *
 * Sıra prototipin sırasıdır: rozetler (kara liste, bugünkü arama) ismin altında, açık sipariş
 * sarı kutuda en üstte, sonra her zamanki sipariş ve hesap hareketleri.
 */
internal object CallerAyrintiViews {

    private const val TAG = "SiparioAyrintiViews"

    /** "Kara listede" ve "Bugün 3. araması" rozetleri; ikisi de yoksa null. */
    fun rozetler(context: Context, p: CallerTema.Palet, a: CallerAyrinti.Ayrinti): View? {
        val rozetler = buildList {
            if (a.karaListede) add(Triple("Kara listede", p.durumInk, p.danger))
            // Çalan çağrı henüz kayıtta değildir: önceden 1 arama varsa bu 2. aramasıdır.
            if (a.oncekiArama >= 1) add(Triple("Bugün ${a.oncekiArama + 1}. araması", p.ink2, p.surface2))
        }
        if (rozetler.isEmpty()) return null
        val satir = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutParams = satirParams(context, ust = 10)
        }
        rozetler.forEachIndexed { i, (metin, renk, zemin) ->
            satir.addView(
                yazi(context, metin, 12f, renk, agirlik = 700, tekSatir = true).apply {
                    background = GradientDrawable().apply {
                        cornerRadius = dp(context, 999).toFloat()
                        setColor(zemin)
                    }
                    setPadding(dp(context, 11), dp(context, 5), dp(context, 11), dp(context, 5))
                    layoutParams = LinearLayout.LayoutParams(
                        LinearLayout.LayoutParams.WRAP_CONTENT,
                        LinearLayout.LayoutParams.WRAP_CONTENT,
                    ).apply { if (i > 0) setMargins(dp(context, 6), 0, 0, 0) }
                }
            )
        }
        return satir
    }

    /** Prototip "Açık siparişi var" — sarı kutu: ne istendi, ne kadar, kimde. */
    fun acikSiparisKutusu(context: Context, p: CallerTema.Palet, s: CallerAyrinti.AcikSiparis): View {
        val kutu = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            background = GradientDrawable().apply {
                cornerRadius = dp(context, 20).toFloat()
                setColor(p.butter)
            }
            setPadding(dp(context, 15), dp(context, 13), dp(context, 15), dp(context, 13))
            layoutParams = satirParams(context, ust = 12)
        }
        val soluk = (0x99 shl 24) or (p.butterInk and 0x00FFFFFF)

        val ust = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        ust.addView(
            yazi(context, "AÇIK SİPARİŞİ VAR", 11f, soluk, agirlik = 800, harfAralik = 0.08f, tekSatir = true)
                .apply { layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f) }
        )
        val yas = CallerCard.siparisZamanMetni(s.occurredAt, acik = true)
        val sag = listOfNotNull(s.kod?.let { "#$it" }, yas.takeIf { it.isNotEmpty() }).joinToString(" · ")
        if (sag.isNotEmpty()) ust.addView(yazi(context, sag, 12.5f, p.butterInk, agirlik = 700, tabular = true, tekSatir = true))
        kutu.addView(ust)

        val orta = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = satirParams(context, ust = 6)
        }
        orta.addView(
            yazi(context, s.ozet.ifEmpty { "Sipariş" }, 15.5f, p.butterInk, agirlik = 800, tekSatir = true).apply {
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                setPadding(0, 0, dp(context, 10), 0)
            }
        )
        orta.addView(yazi(context, para(s.tutarKurus), 15.5f, p.butterInk, agirlik = 800, tabular = true))
        kutu.addView(orta)

        val alt = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = satirParams(context, ust = 8)
        }
        val kimde = when {
            s.sizde -> "Sizde"
            s.kuryeAdi != null -> "${s.kuryeAdi} götürüyor"
            else -> "Henüz kuryeye verilmedi"
        }
        alt.addView(
            yazi(context, kimde, 13.5f, p.butterInk, agirlik = 700, tekSatir = true).apply {
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
        )
        val tel = s.kuryeTelefonu
        if (s.kuryeAranabilir && tel != null) alt.addView(kuryeyiAra(context, p, tel))
        kutu.addView(alt)
        return kutu
    }

    /** "Kuryeyi ara" — telefonun arama ekranını kuryenin numarasıyla açar ve kartı kapatır. */
    private fun kuryeyiAra(context: Context, p: CallerTema.Palet, tel: String): View {
        val dugme = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            background = GradientDrawable().apply {
                cornerRadius = dp(context, 999).toFloat()
                setColor(p.butterInk)
            }
            setPadding(dp(context, 12), 0, dp(context, 14), 0)
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, dp(context, 36))
            isClickable = true
            contentDescription = "Kuryeyi ara"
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
        dugme.addView(
            ikon(context, R.drawable.sip_ic_phone, 14, p.butter).apply {
                layoutParams = LinearLayout.LayoutParams(dp(context, 14), dp(context, 14))
                    .apply { setMargins(0, 0, dp(context, 6), 0) }
            }
        )
        dugme.addView(yazi(context, "Kuryeyi ara", 12.5f, p.butter, agirlik = 700, tekSatir = true))
        return dugme
    }

    /** Prototip "Her zamanki siparişi" — son teslim edilen siparişin kalemleri, güncel fiyatla. */
    fun herZamankiKutusu(context: Context, p: CallerTema.Palet, a: CallerAyrinti.Ayrinti): View? {
        if (a.herZamanki.isEmpty()) return null
        val kutu = bolumKutusu(context, p)
        kutu.addView(baslikSatiri(context, p, "HER ZAMANKİ SİPARİŞİ", para(a.herZamankiToplamKurus)))
        val gosterilen = a.herZamanki.take(KALEM_SINIRI)
        gosterilen.forEach { k ->
            val satir = LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                layoutParams = satirParams(context, ust = 7)
            }
            satir.addView(
                yazi(context, "${k.adet}×", 13.5f, p.muted, agirlik = 700, tabular = true, tekSatir = true)
                    .apply { layoutParams = LinearLayout.LayoutParams(dp(context, 34), LinearLayout.LayoutParams.WRAP_CONTENT) }
            )
            satir.addView(
                yazi(context, k.ad, 13.5f, p.ink, agirlik = 600, tekSatir = true)
                    .apply { layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f) }
            )
            if (k.ozelFiyat) {
                satir.addView(
                    yazi(context, "Özel fiyat", 10.5f, p.butterInk, agirlik = 700, tekSatir = true).apply {
                        background = GradientDrawable().apply {
                            cornerRadius = dp(context, 999).toFloat()
                            setColor(p.accentSoft)
                        }
                        setPadding(dp(context, 8), dp(context, 2), dp(context, 8), dp(context, 2))
                        layoutParams = LinearLayout.LayoutParams(
                            LinearLayout.LayoutParams.WRAP_CONTENT,
                            LinearLayout.LayoutParams.WRAP_CONTENT,
                        ).apply { setMargins(dp(context, 6), 0, dp(context, 6), 0) }
                    }
                )
            }
            satir.addView(yazi(context, para(k.birimKurus), 13.5f, p.ink2, agirlik = 700, tabular = true))
            kutu.addView(satir)
        }
        val kalan = a.herZamanki.size - gosterilen.size
        if (kalan > 0) {
            kutu.addView(
                yazi(context, "$kalan kalem daha", 12.5f, p.muted, agirlik = 600)
                    .apply { layoutParams = satirParams(context, ust = 6) }
            )
        }
        return kutu
    }

    /** Prototip "Hesap hareketleri" — en yeni üç kayıt ve son tahsilat. */
    fun hareketlerKutusu(context: Context, p: CallerTema.Palet, a: CallerAyrinti.Ayrinti): View? {
        if (a.hareketler.isEmpty()) return null
        val kutu = bolumKutusu(context, p)
        kutu.addView(baslikSatiri(context, p, "HESAP HAREKETLERİ", null))
        a.hareketler.forEach { h ->
            val satir = LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                layoutParams = satirParams(context, ust = 7)
            }
            satir.addView(
                yazi(context, h.tarih, 12.5f, p.muted, agirlik = 600, tabular = true, tekSatir = true)
                    .apply { layoutParams = LinearLayout.LayoutParams(dp(context, 48), LinearLayout.LayoutParams.WRAP_CONTENT) }
            )
            satir.addView(
                yazi(context, h.etiket, 13.5f, p.ink, agirlik = 600, tekSatir = true)
                    .apply { layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f) }
            )
            val isaret = if (h.borc) "+" else "−"
            satir.addView(
                yazi(context, "$isaret${para(h.tutarKurus)}", 13.5f, if (h.borc) p.danger else p.ink, agirlik = 700, tabular = true)
            )
            kutu.addView(satir)
        }
        val odeme = a.sonOdeme
        if (odeme != null && odeme !in a.hareketler) {
            kutu.addView(
                yazi(context, "Son tahsilat ${para(odeme.tutarKurus)} · ${odeme.tarih}", 12.5f, p.muted, agirlik = 600, tabular = true, tekSatir = true)
                    .apply { layoutParams = satirParams(context, ust = 8) }
            )
        }
        return kutu
    }

    private fun bolumKutusu(context: Context, p: CallerTema.Palet) = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        background = GradientDrawable().apply {
            cornerRadius = dp(context, 18).toFloat()
            setColor(p.surface2)
        }
        setPadding(dp(context, 14), dp(context, 12), dp(context, 14), dp(context, 12))
        layoutParams = satirParams(context, ust = 10)
    }

    private fun baslikSatiri(context: Context, p: CallerTema.Palet, etiket: String, sag: String?): View {
        val satir = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        satir.addView(
            yazi(context, etiket, 11f, p.muted, agirlik = 800, harfAralik = 0.08f, tekSatir = true)
                .apply { layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f) }
        )
        if (sag != null) satir.addView(yazi(context, sag, 14.5f, p.ink, agirlik = 800, tabular = true))
        return satir
    }

    /**
     * Bilgi bölümlerini taşıyan KAYDIRILABİLİR alan; boyu ekranın en fazla [AZAMI_ORAN]'ı kadar.
     *
     * NEDEN SINIR: kart çağrı ekranının ORTASINA yerleşir; altta telefonun kendi Cevapla/Reddet
     * düğmeleri durur. Bölümler eklenince kart uzayıp o düğmeleri örtüyordu — başlık ve eylem
     * düğmeleri sabit kalır, aradaki bilgi kaydırılır.
     */
    fun sinirliAlan(context: Context): Pair<ScrollView, LinearLayout> {
        val azami = (context.resources.displayMetrics.heightPixels * AZAMI_ORAN).toInt()
        val icerik = LinearLayout(context).apply { orientation = LinearLayout.VERTICAL }
        val kaydirma = object : ScrollView(context) {
            override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
                super.onMeasure(
                    widthMeasureSpec,
                    MeasureSpec.makeMeasureSpec(azami, MeasureSpec.AT_MOST),
                )
            }
        }.apply {
            isVerticalScrollBarEnabled = false
            overScrollMode = View.OVER_SCROLL_NEVER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            )
            addView(icerik)
        }
        return kaydirma to icerik
    }

    private const val KALEM_SINIRI = 3
    private const val AZAMI_ORAN = 0.34f
}
