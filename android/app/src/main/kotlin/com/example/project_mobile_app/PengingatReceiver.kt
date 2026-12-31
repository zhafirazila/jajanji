package com.example.project_mobile_app

import android.app.*
import android.content.*
import android.os.Build
import java.util.Calendar

class PengingatReceiver : BroadcastReceiver() {
    companion object {
        private const val CHANNEL = "jajanji_harian"
        private const val ACTION = "com.example.project_mobile_app.CATAT"
        private const val ID = 701
        fun prefs(c: Context) = c.getSharedPreferences(CHANNEL, Context.MODE_PRIVATE)
        private fun manager(c: Context) = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        fun boleh(c: Context): Boolean {
            val n = manager(c)
            if (Build.VERSION.SDK_INT >= 26) {
                n.createNotificationChannel(NotificationChannel(CHANNEL, "Pengingat harian", NotificationManager.IMPORTANCE_DEFAULT))
                if (n.getNotificationChannel(CHANNEL)?.importance == NotificationManager.IMPORTANCE_NONE) return false
            }
            return Build.VERSION.SDK_INT < 24 || n.areNotificationsEnabled()
        }

        // Satu alarm untuk jam lokal berikutnya. Jadwal baru mengganti alarm lama.
        fun jadwal(c: Context, menit: Int) {
            val alarm = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(c, PengingatReceiver::class.java).setAction(ACTION)
            val pi = PendingIntent.getBroadcast(c, ID, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
            if (menit < 0) {
                alarm.cancel(pi)
                manager(c).cancel(ID)
            } else {
                require(menit < 1440)
                val waktu = Calendar.getInstance().apply {
                    set(Calendar.HOUR_OF_DAY, menit / 60)
                    set(Calendar.MINUTE, menit % 60)
                    set(Calendar.SECOND, 0)
                    set(Calendar.MILLISECOND, 0)
                    if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_YEAR, 1)
                }
                alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, waktu.timeInMillis, pi)
            }
            prefs(c).edit().putInt("menit", menit).putBoolean("ditawari", true).apply()
        }
    }

    override fun onReceive(c: Context, intent: Intent) {
        val menit = prefs(c).getInt("menit", -1)
        if (menit < 0) return
        if (!boleh(c)) {
            jadwal(c, -1)
            return
        }
        jadwal(c, menit)
        if (intent.action != ACTION) return
        val buka = Intent(c, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val tap = PendingIntent.getActivity(c, ID, buka, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        @Suppress("DEPRECATION")
        val b = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(c, CHANNEL) else Notification.Builder(c)
        val notif = b.setSmallIcon(R.drawable.ic_catat).setContentTitle("Jajanji")
            .setContentText("Ada pengeluaran hari ini? Ketuk untuk membuka Jajanji.")
            .setContentIntent(tap).setAutoCancel(true).build()
        try {
            manager(c).notify(ID, notif)
        } catch (_: SecurityException) {
            jadwal(c, -1)
        }
    }
}
