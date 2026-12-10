package com.example.siaheh

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Color
import android.os.Build
import android.widget.RemoteViews

class SiahehHomeWidgetProvider : AppWidgetProvider() {
    companion object {
        const val PREFS_NAME = "siaheh_widget_prefs"
        const val KEY_BALANCE = "totalBalanceLabel"
        const val KEY_MONTH_EXPENSE = "monthExpenseLabel"
        const val KEY_SAFE_TO_SPEND = "safeToSpendLabel"
        const val KEY_MONTH_LABEL = "monthLabel"
        const val KEY_THEME_MODE = "themeMode"
        const val KEY_HIDE_AMOUNTS = "hideAmounts"
        const val KEY_IS_PRO = "isPro"
        const val KEY_PENDING_QUICK_EXPENSES = "pending_quick_expenses"

        fun isDarkTheme(context: Context): Boolean {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            return when (prefs.getString(KEY_THEME_MODE, "system")) {
                "dark" -> true
                "light" -> false
                else -> {
                    val mask = context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
                    mask == Configuration.UI_MODE_NIGHT_YES
                }
            }
        }

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(
                ComponentName(context, SiahehHomeWidgetProvider::class.java),
            )
            if (ids.isEmpty()) return
            for (appWidgetId in ids) {
                updateSingleWidget(context, manager, appWidgetId)
            }
        }

        fun requestPinWidget(context: Context): Boolean {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
            val manager = AppWidgetManager.getInstance(context) ?: return false
            if (!manager.isRequestPinAppWidgetSupported) return false
            val provider = ComponentName(context, SiahehHomeWidgetProvider::class.java)
            return manager.requestPinAppWidget(provider, null, null)
        }

        private fun updateSingleWidget(
            context: Context,
            manager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val isPro = prefs.getBoolean(KEY_IS_PRO, false)
            val hideAmounts = prefs.getBoolean(KEY_HIDE_AMOUNTS, false)
            val balance = if (hideAmounts) {
                "••••••"
            } else {
                prefs.getString(KEY_BALANCE, "۰ تومان") ?: "۰ تومان"
            }
            val expense = if (hideAmounts) {
                "••••"
            } else {
                prefs.getString(KEY_MONTH_EXPENSE, "۰ تومان") ?: "۰ تومان"
            }
            val safeToSpend = if (!isPro) {
                "ثبت سریع ویجت مخصوص سیاهه پرو است"
            } else if (hideAmounts) {
                "پول آزاد: ••••"
            } else {
                prefs.getString(KEY_SAFE_TO_SPEND, "سیاهه آماده است") ?: "سیاهه آماده است"
            }
            val monthLabel = prefs.getString(KEY_MONTH_LABEL, "") ?: ""
            val headerTitle = if (monthLabel.isNotEmpty()) "سیاهه • $monthLabel" else "سیاهه"

            val dark = isDarkTheme(context)
            val views = RemoteViews(context.packageName, R.layout.siaheh_home_widget)
            views.setInt(
                R.id.widget_root,
                "setBackgroundResource",
                if (dark) R.drawable.widget_bg_dark else R.drawable.widget_bg_light,
            )

            val primaryText = Color.parseColor(if (dark) "#FFFFFF" else "#0B0B0C")
            val secondaryText = Color.parseColor(if (dark) "#A1A1AA" else "#52525B")
            val balanceText = Color.parseColor(if (dark) "#C6F432" else "#0B0B0C")
            val chipBg = if (dark) R.drawable.widget_chip_dark else R.drawable.widget_chip_light

            views.setTextViewText(R.id.widget_header_title, headerTitle)
            views.setTextColor(R.id.widget_header_title, primaryText)
            views.setTextViewText(R.id.widget_balance_value, balance)
            views.setTextColor(R.id.widget_balance_value, balanceText)
            views.setTextColor(R.id.widget_balance_caption, secondaryText)
            views.setTextViewText(R.id.widget_expense_value, expense)
            views.setTextColor(R.id.widget_expense_value, primaryText)
            views.setTextColor(R.id.widget_expense_caption, secondaryText)
            views.setTextViewText(R.id.widget_safe_to_spend, safeToSpend)
            views.setTextColor(R.id.widget_safe_to_spend, secondaryText)

            views.setInt(R.id.widget_chip_food, "setBackgroundResource", chipBg)
            views.setTextColor(R.id.widget_chip_food, primaryText)
            views.setInt(R.id.widget_chip_transport, "setBackgroundResource", chipBg)
            views.setTextColor(R.id.widget_chip_transport, primaryText)
            views.setInt(R.id.widget_chip_shopping, "setBackgroundResource", chipBg)
            views.setTextColor(R.id.widget_chip_shopping, primaryText)

            val openAppIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openAppPending = PendingIntent.getActivity(
                context,
                appWidgetId * 10 + 1,
                openAppIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_header_title, openAppPending)
            views.setOnClickPendingIntent(R.id.widget_balance_value, openAppPending)

            views.setOnClickPendingIntent(
                R.id.widget_quick_add_btn,
                if (isPro) quickAddPendingIntent(context, appWidgetId * 10 + 2, "خوراک") else openAppPending,
            )
            views.setOnClickPendingIntent(
                R.id.widget_chip_food,
                if (isPro) quickAddPendingIntent(context, appWidgetId * 10 + 3, "خوراک") else openAppPending,
            )
            views.setOnClickPendingIntent(
                R.id.widget_chip_transport,
                if (isPro) quickAddPendingIntent(context, appWidgetId * 10 + 4, "حمل‌ونقل") else openAppPending,
            )
            views.setOnClickPendingIntent(
                R.id.widget_chip_shopping,
                if (isPro) quickAddPendingIntent(context, appWidgetId * 10 + 5, "خرید") else openAppPending,
            )

            manager.updateAppWidget(appWidgetId, views)
        }

        private fun quickAddPendingIntent(
            context: Context,
            requestCode: Int,
            categoryId: String,
        ): PendingIntent {
            val intent = Intent(context, QuickAddExpenseActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(QuickAddExpenseActivity.EXTRA_CATEGORY, categoryId)
            }
            return PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            updateSingleWidget(context, appWidgetManager, appWidgetId)
        }
    }
}
