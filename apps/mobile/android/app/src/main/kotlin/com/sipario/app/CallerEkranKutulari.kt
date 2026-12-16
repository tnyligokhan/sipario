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
import android.widget.TextView
import com.sipario.app.CallerCardViews.Ekran
import com.sipario.app.CallerCardViews.dikey
import com.sipario.app.CallerCardViews.hapZemin
import com.sipario.app.CallerTema.dp
import com.sipario.app.CallerTema.ikon
import com.sipario.app.CallerTema.para
import com.sipario.app.CallerTema.satirParams
import com.sipario.app.CallerTema.yazi
import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeParseException
import java.util.Locale

/**
 * Çağrı ekranının BİLGİ KUTULARI — prototip `CallScreen`. Flutter karşılığı
 * `cagri_karti_ayrinti.dart` + `cagri_karti_govde.dart`.
 *
 * Kutu: 22 dp köşe, %7 beyaz zemin, 16 dp iç boşluk; etiket 11.5 sp kalın, beyaz %45, büyük
 * harf. Sıra: açık sipariş (tereyağı) → adres → bakiye ikilisi → her zamanki → hareketler.
 */
internal object CallerEkranKutulari {

    private const val TAG = "SiparioEkranKutu"
    private const val KALEM_SINIRI = 3
    private const val AZAMI_ORAN = 0.36f

    private fun kutu(context: Context, zemin: Int = Ekran.KUTU, ust: Int = 12) = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        background = GradientDrawable().apply {
            cornerRadius = dp(context, 22).toFloat()
            setColor(zemin)
        }
        val ic = dp(context, 16)
        setPadding(ic, ic, ic, ic)
        layoutParams = satirParams(context, ust = ust)
    }

    private fun etiket(context: Context, metin: String, renk: Int = Ekran.YAZI45): TextView =
        yazi(context, metin.uppercase(Locale.forLanguageTag("tr")), 11.5f, renk, agirlik = 700, harfAralik = 0.08f, tekSatir = true)

    private fun agirlikli() = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)

    /** "Açık siparişi var" — tereyağı kutu: ne, ne kadar, ne zamandır, kimde, "Kuryeyi ara". */
    fun acikSiparis(context: Context, p: CallerTema.Palet, s: CallerAyrinti.AcikSiparis): View {
        val k = kutu(context, zemin = p.butter)
        val ink = p.butterInk
        val soluk = (0x99 shl 24) or (ink and 0x00FFFFFF)
        val ust = LinearLayout(context).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
        ust.addView(etiket(context, "Açık siparişi var", soluk).apply { layoutParams = agirlikli() })
        val yas = CallerCard.siparisZamanMetni(s.occurredAt, acik = true)
        val sag = listOfNotNull(s.kod?.let { "#$it" }, yas.takeIf { it.isNotEmpty() }).joinToString(" · ")
        if (sag.isNotEmpty()) ust.addView(yazi(context, sag, 12.5f, ink, agirlik = 700, tabular = true, tekSatir = true))
        k.addView(ust)

        val orta = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = satirParams(context, ust = 10)
        }
        orta.addView(
            yazi(context, s.ozet.ifEmpty { "Sipariş" }, 16f, ink, agirlik = 800, tekSatir = true).apply {
                layoutParams = agirlikli()
                setPadding(0, 0, dp(context, 12), 0)
            }
        )
        orta.addView(yazi(context, para(s.tutarKurus), 16f, ink, agirlik = 800, baslik = true, tabular = true))
        k.addView(orta)

        val alt = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = satirParams(context, ust = 10)
        }
        val kuryede = s.kuryeAdi != null || s.sizde
        alt.addView(ikon(context, if (kuryede) R.drawable.sip_ic_moped else R.drawable.sip_ic_hourglass, 15, ink))
        val kimde = when {
            s.sizde -> "Sizde"
            s.kuryeAdi != null -> "${s.kuryeAdi} götürüyor"
            else -> "Henüz kuryeye verilmedi"
        }
        alt.addView(
            yazi(context, kimde, 13.5f, ink, agirlik = 700, tekSatir = true).apply {
                layoutParams = agirlikli()
                setPadding(dp(context, 6), 0, dp(context, 8), 0)
            }
        )
        val tel = s.kuryeTelefonu
        if (s.kuryeAranabilir && tel != null) alt.addView(kuryeyiAra(context, tel))
        k.addView(alt)
        return k
    }

    private fun kuryeyiAra(context: Context, tel: String): View = LinearLayout(context).apply {
        orientation = LinearLayout.HORIZONTAL
        gravity = Gravity.CENTER_VERTICAL
        background = hapZemin(context, Ekran.ZEMIN)
        setPadding(dp(context, 14), 0, dp(context, 14), 0)
        layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, dp(context, 36))
        isClickable = true
        contentDescription = "Kuryeyi ara"
        addView(ikon(context, R.drawable.sip_ic_phone, 14, Ekran.YAZI))
        addView(yazi(context, "Kuryeyi ara", 12.5f, Ekran.YAZI, agirlik = 700, tekSatir = true).apply { setPadding(dp(context, 6), 0, 0, 0) })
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

    /** Adres kutusu: adres + ilçe, müşteri notu (tereyağı), konum durumu. */
    fun adres(context: Context, p: CallerTema.Palet, c: CustomerLookup.Customer): View {
        val k = kutu(context)
        k.addView(etiket(context, "Adres"))
        val adres = c.address?.trim().orEmpty().ifEmpty { "Adres girilmemiş" }
        val ilce = c.ilce?.trim().orEmpty()
        k.addView(
            yazi(context, adres, 15.5f, Ekran.YAZI, agirlik = 700, satirlar = 3).apply {
                if (ilce.isNotEmpty()) {
                    val sb = android.text.SpannableStringBuilder(adres)
                    val bas = sb.length
                    sb.append(", ").append(ilce)
                    sb.setSpan(android.text.style.ForegroundColorSpan(Ekran.YAZI55), bas, sb.length, 0)
                    text = sb
                }
                layoutParams = satirParams(context, ust = 6)
            }
        )
        val not = c.note?.trim().orEmpty()
        if (not.isNotEmpty()) {
            val satir = LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                layoutParams = satirParams(context, ust = 8)
            }
            satir.addView(ikon(context, R.drawable.sip_ic_sticky_note, 15, p.butter).apply {
                (layoutParams as LinearLayout.LayoutParams).topMargin = dp(context, 2)
            })
            satir.addView(
                yazi(context, not, 13.5f, p.butter, agirlik = 600, satirlar = 2).apply {
                    layoutParams = agirlikli()
                    setPadding(dp(context, 6), 0, 0, 0)
                }
            )
            k.addView(satir)
        }
        val konum = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            layoutParams = satirParams(context, ust = 10)
        }
        konum.addView(ikon(context, if (c.konumVar) R.drawable.sip_ic_map_pin_check else R.drawable.sip_ic_map_pin_off, 13, Ekran.YAZI50))
        konum.addView(
            yazi(context, if (c.konumVar) "Konum kayıtlı" else "Konum alınmamış", 12.5f, Ekran.YAZI50, agirlik = 600, tekSatir = true)
                .apply { setPadding(dp(context, 6), 0, 0, 0) }
        )
        k.addView(konum)
        return k
    }

    /**
     * Bakiye + ikinci kutu. Açık sipariş varken ikinci kutu "Son ödeme"dir (siparişi sarı kutu
     * anlatıyor), yoksa "Son sipariş" (prototip).
     */
    fun bakiyeIkilisi(context: Context, p: CallerTema.Palet, c: CustomerLookup.Customer): View {
        val satir = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutParams = satirParams(context, ust = 12)
        }
        val bal = c.balanceKurus
        satir.addView(
            hucre(
                context, "Bakiye",
                when { bal > 0 -> para(bal); bal < 0 -> para(-bal); else -> "Temiz" },
                when { bal > 0 -> "borcu var"; bal < 0 -> "alacağı var"; else -> "borcu yok" },
                if (bal > 0) p.danger else Ekran.YAZI,
            )
        )
        val ikinci = if (c.ayrinti.acikSiparis != null) {
            val o = c.ayrinti.sonOdeme
            hucre(
                context, "Son ödeme",
                o?.let { para(it.tutarKurus) } ?: "—",
                o?.let { "${it.tarih} · ${it.etiket.lowercase(Locale.forLanguageTag("tr"))}" } ?: "Kayıtlı ödeme yok",
            )
        } else {
            val s = c.sonSiparis
            if (s == null) {
                hucre(context, "Son sipariş", "—", "Siparişi yok")
            } else {
                val durum = when (s.durum) { "delivered" -> "teslim edildi"; "cancelled" -> "iptal edildi"; else -> "açık" }
                hucre(context, "Son sipariş", sonSiparisZamani(s.occurredAt), listOfNotNull(s.kod?.let { "#$it" }, durum).joinToString(" · "))
            }
        }
        satir.addView(ikinci.apply { (layoutParams as LinearLayout.LayoutParams).marginStart = dp(context, 12) })
        return satir
    }

    /** Bugünse "Bugün 10:24", değilse [CallerCard.saatMetni] ("Dün" · "Per" · "02.07"). */
    private fun sonSiparisZamani(iso: String): String = try {
        val yerel = Instant.parse(iso).atZone(ZoneId.systemDefault())
        val saat = String.format(Locale.US, "%02d:%02d", yerel.hour, yerel.minute)
        if (yerel.toLocalDate() == java.time.LocalDate.now()) "Bugün $saat" else CallerCard.saatMetni(iso)
    } catch (e: DateTimeParseException) {
        "—"
    }

    private fun hucre(context: Context, baslik: String, deger: String, alt: String, degerRengi: Int = Ekran.YAZI): View =
        kutu(context, ust = 0).apply {
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.MATCH_PARENT, 1f)
            addView(etiket(context, baslik))
            addView(
                yazi(context, deger, 20f, degerRengi, agirlik = 800, baslik = true, tabular = true, tekSatir = true)
                    .apply { layoutParams = satirParams(context, ust = 6) }
            )
            addView(
                yazi(context, alt, 12f, Ekran.YAZI50, agirlik = 600, tekSatir = true)
                    .apply { layoutParams = satirParams(context, ust = 2) }
            )
        }

    /** "Her zamanki siparişi" — son teslim edilen siparişin kalemleri, özel fiyat hapıyla. */
    fun herZamanki(context: Context, p: CallerTema.Palet, a: CallerAyrinti.Ayrinti): View? {
        if (a.herZamanki.isEmpty()) return null
        val k = kutu(context)
        val ust = LinearLayout(context).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
        ust.addView(etiket(context, "Her zamanki siparişi").apply { layoutParams = agirlikli() })
        ust.addView(yazi(context, para(a.herZamankiToplamKurus), 15f, Ekran.YAZI, agirlik = 800, baslik = true, tabular = true))
        k.addView(ust)
        a.herZamanki.take(KALEM_SINIRI).forEachIndexed { i, kalem ->
            val satir = LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                layoutParams = satirParams(context, ust = if (i == 0) 8 else 6)
            }
            satir.addView(
                yazi(context, "${kalem.adet}×", 14.5f, Ekran.YAZI55, agirlik = 700, tabular = true).apply {
                    layoutParams = LinearLayout.LayoutParams(dp(context, 32), LinearLayout.LayoutParams.WRAP_CONTENT)
                }
            )
            satir.addView(yazi(context, kalem.ad, 14.5f, Ekran.YAZI, agirlik = 600, tekSatir = true).apply { layoutParams = agirlikli() })
            if (kalem.ozelFiyat) {
                satir.addView(
                    yazi(context, "Özel fiyat", 11f, p.butter, agirlik = 700, tekSatir = true).apply {
                        gravity = Gravity.CENTER
                        background = hapZemin(context, (0x33 shl 24) or (p.butter and 0x00FFFFFF))
                        setPadding(dp(context, 8), 0, dp(context, 8), 0)
                        layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, dp(context, 24))
                            .apply { marginStart = dp(context, 8) }
                    }
                )
            }
            satir.addView(
                yazi(context, para(kalem.birimKurus), 14.5f, Ekran.YAZI80, agirlik = 700, baslik = true, tabular = true)
                    .apply { setPadding(dp(context, 10), 0, 0, 0) }
            )
            k.addView(satir)
        }
        val kalan = a.herZamanki.size - KALEM_SINIRI
        if (kalan > 0) {
            k.addView(yazi(context, "$kalan kalem daha", 12.5f, Ekran.YAZI50, agirlik = 600).apply { layoutParams = satirParams(context, ust = 6) })
        }
        return k
    }

    /** "Hesap hareketleri" — son üç hareket, aralarında ince ayraç. */
    fun hareketler(context: Context, p: CallerTema.Palet, a: CallerAyrinti.Ayrinti): View? {
        if (a.hareketler.isEmpty()) return null
        val k = kutu(context)
        k.addView(etiket(context, "Hesap hareketleri"))
        a.hareketler.forEachIndexed { i, h ->
            if (i > 0) {
                k.addView(View(context).apply {
                    setBackgroundColor(Ekran.HAREKET_AYRAC)
                    layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(context, 1))
                })
            }
            val satir = LinearLayout(context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                val d = dp(context, 8)
                setPadding(0, d, 0, d)
            }
            satir.addView(
                yazi(context, h.tarih, 13.5f, Ekran.YAZI50, agirlik = 600, tabular = true, tekSatir = true).apply {
                    layoutParams = LinearLayout.LayoutParams(dp(context, 68), LinearLayout.LayoutParams.WRAP_CONTENT)
                }
            )
            satir.addView(yazi(context, h.etiket, 13.5f, Ekran.YAZI, agirlik = 600, tekSatir = true).apply { layoutParams = agirlikli() })
            satir.addView(
                yazi(context, (if (h.borc) "+" else "−") + para(h.tutarKurus), 13.5f, if (h.borc) p.danger else Ekran.YAZI, agirlik = 700, baslik = true, tabular = true)
                    .apply { setPadding(dp(context, 12), 0, 0, 0) }
            )
            k.addView(satir)
        }
        return k
    }

    /**
     * Bilgi bölümlerini taşıyan KAYDIRILABİLİR alan; boyu ekranın en fazla [AZAMI_ORAN]'ı kadar.
     *
     * NEDEN SINIR: kart çağrı ekranının ORTASINA yerleşir; altta telefonun kendi Cevapla/Reddet
     * düğmeleri, üstte sistemin çağrı bildirimi durur. Prototip ekranı tam doldurur, ama
     * telefonda o düğmeleri örtmek aramayı açılamaz kılar. Başlık ve alt düğmeler sabit kalır,
     * aradaki bilgi kaydırılır.
     */
    fun sinirliAlan(context: Context): Pair<ScrollView, LinearLayout> {
        val azami = (context.resources.displayMetrics.heightPixels * AZAMI_ORAN).toInt()
        val icerik = dikey(context).apply { setPadding(dp(context, 20), 0, dp(context, 20), dp(context, 14)) }
        val kaydirma = object : ScrollView(context) {
            override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
                super.onMeasure(widthMeasureSpec, MeasureSpec.makeMeasureSpec(azami, MeasureSpec.AT_MOST))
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
}
