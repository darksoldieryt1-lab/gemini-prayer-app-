package com.muslimprayertimes.app

import android.app.*
import android.content.*
import android.os.*
import java.text.SimpleDateFormat
import java.util.*
import org.json.JSONArray

/** Ongoing countdown to the next prayer. Android draws the timer, so nothing runs in between. */
object NextPrayer {
    fun save(c: Context, list: String) {
        c.getSharedPreferences("next_prayer", Context.MODE_PRIVATE).edit().putString("list", list).apply()
        show(c)
    }

    fun show(c: Context) {
        val list = JSONArray(
            c.getSharedPreferences("next_prayer", Context.MODE_PRIVATE).getString("list", "[]"))
        val now = System.currentTimeMillis()
        var name = ""
        var at = Long.MAX_VALUE
        // Real future times first; roll old ones forward only if none are left
        for (roll in listOf(false, true)) {
            for (i in 0 until list.length()) {
                val o = list.getJSONObject(i)
                var t = o.getLong("at")
                if (roll) while (t <= now) t += 86400000L
                if (t > now && t < at) {
                    at = t
                    name = o.getString("name")
                }
            }
            if (name.isNotEmpty()) break
        }
        if (name.isEmpty()) return

        val flag = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        val open = PendingIntent.getActivity(c, 3, Intent(c, MainActivity::class.java), flag)
        val nm = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(NotificationChannel(
                "next_prayer", "Next prayer countdown", NotificationManager.IMPORTANCE_LOW))
            Notification.Builder(c, "next_prayer")
        } else Notification.Builder(c)
        val time = SimpleDateFormat("hh:mm a", Locale.getDefault()).format(Date(at))
        // Post only when something changed: some phones count every post against a daily limit
        val prefs = c.getSharedPreferences("next_prayer", Context.MODE_PRIVATE)
        val tag = "$name|$at"
        val visible = nm.activeNotifications.any { it.id == 88 }
        if (!visible || prefs.getString("shown", null) != tag) nm.notify(88, builder.setSmallIcon(R.drawable.ic_mosque)
            .setLargeIcon(android.graphics.BitmapFactory.decodeResource(c.resources, R.mipmap.ic_launcher))
            .setColor(0xFF0F6E55.toInt())
            .setContentTitle(name)
            .setContentText("Prayer time $time")
            .setSubText("Next Prayer")
            .setWhen(at)
            .setShowWhen(true)
            .setUsesChronometer(true)
            .setChronometerCountDown(true)
            .setContentIntent(open)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .build())
        prefs.edit().putString("shown", tag).apply()

        // Wake once, when this prayer begins, to switch to the following one
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val next = PendingIntent.getBroadcast(
            c, 4, Intent(c, AzanReceiver::class.java).setAction("next"), flag)
        if (Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()) {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at + 1000, next)
        } else {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at + 1000, next)
        }
    }
}
