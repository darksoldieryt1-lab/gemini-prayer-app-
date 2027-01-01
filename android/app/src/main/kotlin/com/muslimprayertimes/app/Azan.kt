package com.muslimprayertimes.app

import android.app.*
import android.content.*
import android.content.pm.ServiceInfo
import android.media.*
import android.os.*
import org.json.JSONArray
import org.json.JSONObject

object AzanScheduler {
    private fun prefs(c: Context) = c.getSharedPreferences("azan", Context.MODE_PRIVATE)

    private fun pending(c: Context, o: JSONObject) = PendingIntent.getBroadcast(
        c, o.getInt("id"),
        Intent(c, AzanReceiver::class.java).setAction("azan").putExtra("data", o.toString()),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)

    private fun stored(c: Context) = JSONArray(prefs(c).getString("list", "[]"))

    /** Only the next alarm of each prayer is armed; later days stay in storage. */
    fun arm(c: Context, id: Int) {
        val list = stored(c)
        val now = System.currentTimeMillis()
        var next: JSONObject? = null
        var last: JSONObject? = null
        for (i in 0 until list.length()) {
            val o = list.getJSONObject(i)
            if (o.getInt("id") != id) continue
            if (last == null || o.getLong("at") > last.getLong("at")) last = o
            if (o.getLong("at") > now && (next == null || o.getLong("at") < next.getLong("at"))) next = o
        }
        val o = next ?: last ?: return
        // Stored days used up: repeat the latest time daily
        while (o.getLong("at") <= now) o.put("at", o.getLong("at") + 86400000L)
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        if (Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()) {
            am.setAlarmClock(AlarmManager.AlarmClockInfo(o.getLong("at"), pending(c, o)), pending(c, o))
        } else {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, o.getLong("at"), pending(c, o))
        }
    }

    fun replace(c: Context, list: JSONArray) {
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (id in 101..106) am.cancel(pending(c, JSONObject().put("id", id)))
        prefs(c).edit().putString("list", list.toString()).apply()
        restore(c)
    }

    fun restore(c: Context) {
        for (id in 101..106) arm(c, id)
    }
}

class AzanReceiver : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        if (i.action == "next") {
            NextPrayer.show(c)
            return
        }
        if (i.action != "azan") {
            AzanScheduler.restore(c)
            NextPrayer.show(c)
            return
        }
        val o = JSONObject(i.getStringExtra("data") ?: return)
        // Skip alarms delivered long after their time
        if (System.currentTimeMillis() - o.getLong("at") < 10 * 60000L) {
            val s = Intent(c, AzanService::class.java)
                .putExtra("title", o.getString("title")).putExtra("body", o.getString("body"))
            if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(s) else c.startService(s)
        }
        AzanScheduler.arm(c, o.getInt("id"))
    }
}

class AzanService : Service() {
    companion object { var player: MediaPlayer? = null }

    override fun onBind(i: Intent?): IBinder? = null

    override fun onStartCommand(i: Intent?, flags: Int, startId: Int): Int {
        if (i == null || i.action == "stop") {
            stopSelf()
            return START_NOT_STICKY
        }
        val flag = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        val open = PendingIntent.getActivity(this, 1, Intent(this, MainActivity::class.java), flag)
        val stop = PendingIntent.getService(this, 2, Intent(this, AzanService::class.java).setAction("stop"), flag)
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).createNotificationChannel(
                NotificationChannel("azan_playback", "Azan", NotificationManager.IMPORTANCE_HIGH)
                    .apply { setSound(null, null) })
            Notification.Builder(this, "azan_playback")
        } else Notification.Builder(this)
        val n = builder.setSmallIcon(R.drawable.ic_mosque)
            .setContentTitle(i.getStringExtra("title"))
            .setContentText(i.getStringExtra("body"))
            .setContentIntent(open)
            .setCategory(Notification.CATEGORY_ALARM)
            .setOngoing(true)
            .addAction(Notification.Action.Builder(0, "Open App", open).build())
            .addAction(Notification.Action.Builder(0, "Stop Azan", stop).build())
            .build()
        if (Build.VERSION.SDK_INT >= 29) {
            startForeground(77, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
        } else startForeground(77, n)

        if (player == null) {
            val attrs = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build()
            val session = (getSystemService(Context.AUDIO_SERVICE) as AudioManager).generateAudioSessionId()
            player = MediaPlayer.create(this, R.raw.custom_azan, attrs, session)?.apply {
                setWakeMode(applicationContext, PowerManager.PARTIAL_WAKE_LOCK)
                setOnCompletionListener { stopSelf() }
                start()
            }
            if (player == null) stopSelf()
        }
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        player?.release()
        player = null
        super.onDestroy()
    }
}
