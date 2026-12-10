package com.example.siaheh

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import org.json.JSONArray
import org.json.JSONObject

class QuickAddExpenseActivity : Activity() {
    companion object {
        const val EXTRA_CATEGORY = "extra_category"
    }

    private var selectedCategory = "خوراک"
    private var isDark = true

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val prefs = getSharedPreferences(SiahehHomeWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean(SiahehHomeWidgetProvider.KEY_IS_PRO, false)) {
            Toast.makeText(
                this,
                "ثبت سریع از ویجت مخصوص سیاهه پرو است",
                Toast.LENGTH_SHORT,
            ).show()
            startActivity(
                Intent(this, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                },
            )
            finish()
            return
        }

        setContentView(R.layout.activity_quick_add_expense)

        selectedCategory = intent.getStringExtra(EXTRA_CATEGORY) ?: "خوراک"
        isDark = SiahehHomeWidgetProvider.isDarkTheme(this)

        val scrim = findViewById<android.view.View>(R.id.quick_add_scrim)
        val card = findViewById<LinearLayout>(R.id.quick_add_card)
        val header = findViewById<TextView>(R.id.quick_add_title_header)
        val closeBtn = findViewById<TextView>(R.id.quick_add_close_btn)
        val amountInput = findViewById<EditText>(R.id.quick_add_amount_input)
        val noteInput = findViewById<EditText>(R.id.quick_add_note_input)
        val submitBtn = findViewById<TextView>(R.id.quick_add_submit_btn)

        val chipFood = findViewById<TextView>(R.id.quick_cat_food)
        val chipTransport = findViewById<TextView>(R.id.quick_cat_transport)
        val chipShopping = findViewById<TextView>(R.id.quick_cat_shopping)
        val chipBills = findViewById<TextView>(R.id.quick_cat_bills)

        val chipMap = listOf(
            chipFood to "خوراک",
            chipTransport to "حمل‌ونقل",
            chipShopping to "خرید",
            chipBills to "قبض و خدمات",
        )

        val primaryText = Color.parseColor(if (isDark) "#FFFFFF" else "#0B0B0C")
        val hintColor = Color.parseColor(if (isDark) "#71717A" else "#52525B")
        val inputBg = if (isDark) R.drawable.widget_input_dark else R.drawable.widget_input_light
        val chipNormalBg = if (isDark) R.drawable.widget_chip_dark else R.drawable.widget_chip_light

        card.setBackgroundResource(
            if (isDark) R.drawable.widget_bg_dark else R.drawable.widget_bg_light,
        )
        header.setTextColor(primaryText)
        closeBtn.setBackgroundResource(chipNormalBg)
        closeBtn.setTextColor(primaryText)
        amountInput.setBackgroundResource(inputBg)
        amountInput.setTextColor(primaryText)
        amountInput.setHintTextColor(hintColor)
        noteInput.setBackgroundResource(inputBg)
        noteInput.setTextColor(primaryText)
        noteInput.setHintTextColor(hintColor)

        fun renderChips() {
            for ((view, catId) in chipMap) {
                val active = catId == selectedCategory
                view.setBackgroundResource(
                    if (active) R.drawable.widget_pill_lime else chipNormalBg,
                )
                view.setTextColor(
                    if (active) Color.parseColor("#0B0B0C") else primaryText,
                )
            }
        }

        renderChips()

        for ((view, catId) in chipMap) {
            view.setOnClickListener {
                selectedCategory = catId
                renderChips()
            }
        }

        scrim.setOnClickListener { finish() }
        closeBtn.setOnClickListener { finish() }

        submitBtn.setOnClickListener {
            val toman = parseDigits(amountInput.text.toString())
            if (toman == null || toman <= 0L) {
                Toast.makeText(this, "مبلغ معتبر به تومان وارد کنید", Toast.LENGTH_SHORT).show()
                return@setOnClickListener
            }

            val amountRial = toman * 10L
            val title = noteInput.text.toString().trim().ifEmpty { selectedCategory }
            saveQuickExpense(amountRial = amountRial, title = title, categoryId = selectedCategory)
            Toast.makeText(this, "هزینه با موفقیت ثبت شد", Toast.LENGTH_SHORT).show()
            finish()
        }

        amountInput.requestFocus()
    }

    private fun parseDigits(raw: String): Long? {
        val sb = StringBuilder()
        for (c in raw) {
            when (c) {
                in '0'..'9' -> sb.append(c)
                in '۰'..'۹' -> sb.append(('0'.code + (c.code - '۰'.code)).toChar())
                in '٠'..'٩' -> sb.append(('0'.code + (c.code - '٠'.code)).toChar())
            }
        }
        if (sb.isEmpty()) return null
        return sb.toString().toLongOrNull()
    }

    private fun saveQuickExpense(amountRial: Long, title: String, categoryId: String) {
        val prefs = getSharedPreferences(SiahehHomeWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(SiahehHomeWidgetProvider.KEY_PENDING_QUICK_EXPENSES, "[]") ?: "[]"
        val array = try {
            JSONArray(raw)
        } catch (_: Throwable) {
            JSONArray()
        }

        val nowMs = System.currentTimeMillis()
        array.put(
            JSONObject().apply {
                put("id", "widget_${nowMs}_${array.length()}")
                put("amountRial", amountRial)
                put("title", title)
                put("categoryId", categoryId)
                put("occurredAtMs", nowMs)
            },
        )

        prefs.edit()
            .putString(SiahehHomeWidgetProvider.KEY_PENDING_QUICK_EXPENSES, array.toString())
            .apply()

        SiahehHomeWidgetProvider.updateAllWidgets(this)
    }
}
