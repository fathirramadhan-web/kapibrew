package com.fathirramadhan.kapibrew

import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar

class TimerAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val kind = intent.getStringExtra("kind") ?: "focus"
        val title = intent.getStringExtra("title") ?: "Kapibrew"
        val body = intent.getStringExtra("body") ?: "Your timer has finished!"
        val notifyId = when (kind) {
            "break" -> 2002
            "daily" -> 2003
            else -> 2001
        }
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.notify(notifyId, NotificationHelper.buildAlertNotification(context, title, body))

        if (kind == "daily") {
            val hour = intent.getIntExtra("hour", 8)
            val minute = intent.getIntExtra("minute", 30)
            scheduleNextDaily(context, hour, minute, title, body)
        }
    }

    companion object {
        fun scheduleExact(
            context: Context,
            requestCode: Int,
            kind: String,
            triggerAtMs: Long,
            title: String,
            body: String,
            hour: Int = 8,
            minute: Int = 30
        ) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val i = Intent(context, TimerAlarmReceiver::class.java).apply {
                putExtra("kind", kind)
                putExtra("title", title)
                putExtra("body", body)
                putExtra("hour", hour)
                putExtra("minute", minute)
            }
            val pi = PendingIntent.getBroadcast(
                context,
                requestCode,
                i,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                if (am.canScheduleExactAlarms()) {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pi)
                } else {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pi)
                }
            } else {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMs, pi)
            }
        }

        fun cancel(context: Context, requestCode: Int) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val i = Intent(context, TimerAlarmReceiver::class.java)
            val pi = PendingIntent.getBroadcast(
                context,
                requestCode,
                i,
                PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
            )
            if (pi != null) {
                am.cancel(pi)
            }
        }

        fun scheduleNextDaily(
            context: Context,
            hour: Int,
            minute: Int,
            title: String,
            body: String
        ) {
            val cal = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, hour)
                set(Calendar.MINUTE, minute)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                if (timeInMillis <= System.currentTimeMillis()) {
                    add(Calendar.DAY_OF_YEAR, 1)
                }
            }
            scheduleExact(context, 3003, "daily", cal.timeInMillis, title, body, hour, minute)
        }
    }
}
