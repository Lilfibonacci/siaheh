package com.example.siaheh

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.example.siaheh.SiahehHomeWidgetProvider

class ObligationBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            ObligationReminderScheduler.rescheduleAllFromPrefs(context)
            SiahehHomeWidgetProvider.updateAllWidgets(context)
        }
    }
}
