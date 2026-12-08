package com.example.siaheh

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import org.json.JSONArray
import org.json.JSONObject

object ObligationReminderScheduler {
    private const val PREFS_NAME = "siaheh_reminders"
    private const val KEY_REMINDERS_JSON = "reminders_json"

    fun syncReminders(context: Context, rawList: List<Map<String, Any?>>) {
        cancelExistingAlarms(context)

        val jsonArray = JSONArray()
        for (item in rawList) {
            val id = item["id"] as? String ?: continue
            val title = item["title"] as? String ?: continue
            val body = item["body"] as? String ?: continue
            val triggerAtMs = (item["triggerAtMs"] as? Number)?.toLong() ?: continue
            jsonArray.put(
                JSONObject().apply {
                    put("id", id)
                    put("title", title)
                    put("body", body)
                    put("triggerAtMs", triggerAtMs)
                },
            )
        }

        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_REMINDERS_JSON, jsonArray.toString())
            .apply()

        scheduleFromJsonArray(context, jsonArray)
    }

    fun rescheduleAllFromPrefs(context: Context) {
        val raw = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_REMINDERS_JSON, null) ?: return
        try {
            val array = JSONArray(raw)
            scheduleFromJsonArray(context, array)
        } catch (_: Throwable) {
        }
    }

    private fun cancelExistingAlarms(context: Context) {
        val raw = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_REMINDERS_JSON, null) ?: return
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        try {
            val array = JSONArray(raw)
            for (i in 0 until array.length()) {
                val obj = array.optJSONObject(i) ?: continue
                val id = obj.optString("id")
                if (id.isEmpty()) continue
                val pending = buildPendingIntent(
                    context = context,
                    requestCode = id.hashCode(),
                    title = obj.optString("title"),
                    body = obj.optString("body"),
                    create = PendingIntent.FLAG_NO_CREATE,
                )
                if (pending != null) {
                    alarmManager.cancel(pending)
                    pending.cancel()
                }
            }
        } catch (_: Throwable) {
        }
    }

    private fun scheduleFromJsonArray(context: Context, array: JSONArray) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val now = System.currentTimeMillis()

        for (i in 0 until array.length()) {
            val obj = array.optJSONObject(i) ?: continue
            val id = obj.optString("id")
            val title = obj.optString("title")
            val body = obj.optString("body")
            val triggerAtMs = obj.optLong("triggerAtMs", 0L)
            if (id.isEmpty() || triggerAtMs <= now) continue

            val pending = buildPendingIntent(
                context = context,
                requestCode = id.hashCode(),
                title = title,
                body = body,
                create = PendingIntent.FLAG_UPDATE_CURRENT,
            ) ?: continue

            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAtMs,
                pending,
            )
        }
    }

    private fun buildPendingIntent(
        context: Context,
        requestCode: Int,
        title: String,
        body: String,
        create: Int,
    ): PendingIntent? {
        val intent = Intent(context, ObligationReminderReceiver::class.java).apply {
            action = "com.example.siaheh.ACTION_OBLIGATION_REMINDER"
            putExtra(ObligationReminderReceiver.EXTRA_NOTIFICATION_ID, requestCode)
            putExtra(ObligationReminderReceiver.EXTRA_TITLE, title)
            putExtra(ObligationReminderReceiver.EXTRA_BODY, body)
        }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            create or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
