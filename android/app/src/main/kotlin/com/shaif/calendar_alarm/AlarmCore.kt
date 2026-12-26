package com.shaif.calendar_alarm

import android.Manifest
import android.app.*
import android.content.*
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Build
import android.os.IBinder
import android.provider.Settings
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import org.json.JSONObject
import java.util.Calendar

private const val PREFS = "calendar_alarm_local"
private const val KEY = "state"
private const val ACTIVE_ALARM = "active_alarm_id"
private const val ACTIVE_TOKEN = "active_alarm_token"
private const val NOTICE_CHANNEL = "evening_notice_v1"
private const val ALARM_CHANNEL = "due_alarm_v1"
private const val SOUND_CHANNEL = "alarm_playback_v1"

object AlarmCore {
    fun state(ctx: Context): JSONObject = try { JSONObject(ctx.getSharedPreferences(PREFS, 0).getString(KEY, "{}") ?: "{}") } catch (_: Exception) { JSONObject() }
    fun showEventTitleOnLockScreen(ctx: Context) = state(ctx).optBoolean("showEventTitleOnLockScreen", false)
    fun setLockScreenPrivacy(ctx: Context, enabled: Boolean) {
        val updated = state(ctx).put("showEventTitleOnLockScreen", enabled)
        check(ctx.getSharedPreferences(PREFS, 0).edit().putString(KEY, updated.toString()).commit()) { "Unable to save lock-screen setting" }
        refreshVisibleNotifications(ctx)
    }
    fun markActiveAlarm(ctx: Context, id: String) {
        ctx.getSharedPreferences(PREFS, 0).edit()
            .putString(ACTIVE_ALARM, id)
            .putString(ACTIVE_TOKEN, java.util.UUID.randomUUID().toString()).apply()
    }
    fun clearActiveAlarm(ctx: Context) {
        ctx.getSharedPreferences(PREFS, 0).edit().remove(ACTIVE_ALARM).remove(ACTIVE_TOKEN).apply()
    }
    private fun activeToken(ctx: Context): String? = ctx.getSharedPreferences(PREFS, 0).getString(ACTIVE_TOKEN, null)
    fun isActiveAlarm(ctx: Context, id: String, token: String?): Boolean =
        !token.isNullOrEmpty() && token == activeToken(ctx) &&
            ctx.getSharedPreferences(PREFS, 0).getString(ACTIVE_ALARM, null) == id &&
            find(ctx, id)?.let { it.isNull("completedAt") || it.optString("completedAt").isEmpty() } == true
    fun save(ctx: Context, raw: String) { JSONObject(raw); cancelExisting(ctx); ctx.getSharedPreferences(PREFS, 0).edit().putString(KEY, raw).apply(); schedule(ctx) }
    private fun alarmManager(ctx: Context) = ctx.getSystemService(AlarmManager::class.java)
    private fun code(id: String, kind: Int) = (id.hashCode() and 0x3FFFFFFF) * 2 + kind
    private fun intent(ctx: Context, id: String, kind: Int): PendingIntent {
        val i = Intent(ctx, AlarmReceiver::class.java).setAction(if (kind == 0) "NOTICE" else "DUE").putExtra("id", id)
        return PendingIntent.getBroadcast(ctx, code(id, kind), i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }
    private fun cancelExisting(ctx: Context) {
        val list = state(ctx).optJSONArray("events") ?: return
        for (i in 0 until list.length()) {
            val id = list.optJSONObject(i)?.optString("id") ?: continue
            alarmManager(ctx).cancel(intent(ctx, id, 0)); alarmManager(ctx).cancel(intent(ctx, id, 1)); clear(ctx, id)
        }
    }
    fun channels(ctx: Context) {
        val manager = ctx.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(NotificationChannel(NOTICE_CHANNEL, "Silent day-before notices", NotificationManager.IMPORTANCE_LOW).apply { setSound(null, null); enableVibration(false); description = "Quiet notice one evening before the event" })
        manager.createNotificationChannel(NotificationChannel(ALARM_CHANNEL, "Due alarms", NotificationManager.IMPORTANCE_HIGH).apply { setSound(null, null); enableVibration(false); lockscreenVisibility = Notification.VISIBILITY_PUBLIC })
        manager.createNotificationChannel(NotificationChannel(SOUND_CHANNEL, "Alarm playback", NotificationManager.IMPORTANCE_LOW).apply { setSound(null, null); enableVibration(false) })
    }
    fun schedule(ctx: Context) {
        channels(ctx)
        val j = state(ctx)
        val array = j.optJSONArray("events") ?: return
        val am = alarmManager(ctx)
        val now = System.currentTimeMillis()
        for (n in 0 until array.length()) {
            val e = array.optJSONObject(n) ?: continue
            val id = e.optString("id")
            if (id.isEmpty()) continue
            val notice = intent(ctx, id, 0)
            val due = intent(ctx, id, 1)
            am.cancel(notice); am.cancel(due)
            if (!e.isNull("completedAt") && e.optString("completedAt").isNotEmpty()) { clear(ctx, id); continue }
            val dueMs = parse(e.optString("due")) ?: continue
            val cal = Calendar.getInstance().apply { timeInMillis = dueMs; add(Calendar.DAY_OF_MONTH, -1); set(Calendar.HOUR_OF_DAY, j.optInt("eveningHour", 18)); set(Calendar.MINUTE, j.optInt("eveningMinute", 0)); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0) }
            if (cal.timeInMillis > now) setExact(ctx, am, cal.timeInMillis, notice)
            val snooze = parse(e.optString("snoozeUntil"))
            val dueTrigger = if (snooze != null && snooze > now) snooze else dueMs
            if (dueTrigger > now) setExact(ctx, am, dueTrigger, due)
        }
    }
    private fun setExact(ctx: Context, am: AlarmManager, at: Long, pi: PendingIntent) {
        try { if (Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()) am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi) else am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi) } catch (_: SecurityException) { am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi) }
    }
    fun parse(value: String): Long? = try { java.time.LocalDateTime.parse(value).atZone(java.time.ZoneId.systemDefault()).toInstant().toEpochMilli() } catch (_: Exception) { null }
    fun find(ctx: Context, id: String): JSONObject? { val list = state(ctx).optJSONArray("events") ?: return null; for (i in 0 until list.length()) { val e = list.optJSONObject(i); if (e?.optString("id") == id) return e }; return null }
    fun clear(ctx: Context, id: String) { val nm = ctx.getSystemService(NotificationManager::class.java); nm.cancel(code(id, 0)); nm.cancel(code(id, 1)); }
    private data class NoticeText(val noticeTitle: String, val noticeBody: String, val alarmTitle: String, val alarmBody: String)
    private fun noticeText(ctx: Context): NoticeText = when (state(ctx).optString("language", "English")) {
        "Roman Hindi" -> NoticeText("Calendar reminder", "Kal ek event hai. Dekhne ke liye tap karein.", "Calendar alarm", "Ab ek event ka samay hai.")
        "हिन्दी" -> NoticeText("कैलेंडर रिमाइंडर", "कल एक इवेंट है। देखने के लिए टैप करें।", "कैलेंडर अलार्म", "अब एक इवेंट का समय है।")
        "اردو" -> NoticeText("کیلنڈر یاد دہانی", "کل ایک ایونٹ ہے۔ دیکھنے کے لیے ٹیپ کریں۔", "کیلنڈر الارم", "اب ایک ایونٹ کا وقت ہے۔")
        "العربية" -> NoticeText("تذكير التقويم", "يوجد حدث غدًا. اضغط لعرضه.", "منبه التقويم", "حان موعد حدث الآن.")
        else -> NoticeText("Calendar reminder", "An event is due tomorrow. Tap to view.", "Calendar alarm", "An event is due now.")
    }
    fun refreshVisibleNotifications(ctx: Context) {
        val manager = ctx.getSystemService(NotificationManager::class.java)
        val active = manager.activeNotifications.map { it.id }.toSet()
        val events = state(ctx).optJSONArray("events") ?: return
        for (i in 0 until events.length()) {
            val id = events.optJSONObject(i)?.optString("id") ?: continue
            if (code(id, 0) in active) showNotice(ctx, id)
            if (code(id, 1) in active) {
                try { manager.notify(code(id, 1), dueNotification(ctx, id, false)) } catch (_: SecurityException) { }
            }
            if (51001 in active && isActiveAlarm(ctx, id, activeToken(ctx))) {
                try { manager.notify(51001, dueNotification(ctx, id, false)) } catch (_: SecurityException) { }
            }
        }
    }
    fun showNotice(ctx: Context, id: String) {
        val e = find(ctx, id) ?: return
        if (!e.isNull("completedAt") && e.optString("completedAt").isNotEmpty()) return
        channels(ctx)
        val open = PendingIntent.getActivity(ctx, code(id, 0), Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val text = noticeText(ctx)
        val title = if (showEventTitleOnLockScreen(ctx)) "Tomorrow: ${e.optString("title")}" else text.noticeTitle
        val notification = NotificationCompat.Builder(ctx, NOTICE_CHANNEL).setSmallIcon(com.shaif.calendar_alarm.R.drawable.ic_launcher_calendar).setContentTitle(title).setContentText(text.noticeBody).setVisibility(NotificationCompat.VISIBILITY_PUBLIC).setContentIntent(open).setAutoCancel(false).setOngoing(true).setPriority(NotificationCompat.PRIORITY_LOW).build()
        try { NotificationManagerCompat.from(ctx).notify(code(id, 0), notification) } catch (_: SecurityException) { }
    }
    fun dueNotification(ctx: Context, id: String, fullScreen: Boolean = true): Notification {
        val e = find(ctx, id)
        val openIntent = Intent(ctx, MainActivity::class.java).putExtra("alarm_id", id).putExtra("alarm_token", activeToken(ctx)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        val open = PendingIntent.getActivity(ctx, code(id, 1), openIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val text = noticeText(ctx)
        val title = if (showEventTitleOnLockScreen(ctx)) "${text.alarmTitle} · ${e?.optString("title") ?: "Event"}" else text.alarmTitle
        val builder = NotificationCompat.Builder(ctx, ALARM_CHANNEL).setSmallIcon(com.shaif.calendar_alarm.R.drawable.ic_launcher_calendar).setContentTitle(title).setContentText(text.alarmBody).setCategory(NotificationCompat.CATEGORY_ALARM).setPriority(NotificationCompat.PRIORITY_MAX).setVisibility(NotificationCompat.VISIBILITY_PUBLIC).setContentIntent(open).setOngoing(true)
        if (fullScreen) builder.setFullScreenIntent(open, true)
        return builder.build()
    }
    fun soundResource(ctx: Context, value: String): Int = when (value) { "Bell" -> R.raw.bell; "Gentle" -> R.raw.gentle; "Digital" -> R.raw.digital; else -> R.raw.classic }
}

class AlarmReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getStringExtra("id") ?: return
        val e = AlarmCore.find(context, id) ?: return
        if (!e.isNull("completedAt") && e.optString("completedAt").isNotEmpty()) return
        if (intent.action == "NOTICE") AlarmCore.showNotice(context, id)
        else {
            AlarmCore.markActiveAlarm(context, id)
            AlarmCore.clear(context, id)
            try { androidx.core.content.ContextCompat.startForegroundService(context, Intent(context, AlarmSoundService::class.java).putExtra("id", id)) }
            catch (_: Exception) { try { NotificationManagerCompat.from(context).notify((id.hashCode() and 0x3FFFFFFF) * 2 + 1, AlarmCore.dueNotification(context, id)) } catch (_: SecurityException) { } }
        }
    }
}

class SystemReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED -> {
                AlarmCore.clearActiveAlarm(context)
                AlarmCore.schedule(context)
                AlarmCore.refreshVisibleNotifications(context)
            }
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_TIME_CHANGED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED -> {
                AlarmCore.schedule(context)
                AlarmCore.refreshVisibleNotifications(context)
            }
        }
    }
}

class AlarmSoundService : Service() {
    private var player: MediaPlayer? = null
    override fun onBind(intent: Intent?): IBinder? = null
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val id = intent?.getStringExtra("id") ?: return START_NOT_STICKY
        AlarmCore.channels(this)
        startForeground(51001, AlarmCore.dueNotification(this, id))
        player?.release()
        try {
            val sound = AlarmCore.find(this, id)?.optString("sound") ?: "Classic"
            val uri = android.net.Uri.parse("android.resource://$packageName/${AlarmCore.soundResource(this, sound)}")
            player = MediaPlayer().apply { setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build()); setDataSource(this@AlarmSoundService, uri); isLooping = true; prepare(); start() }
        } catch (_: Exception) { }
        return START_NOT_STICKY
    }
    override fun onDestroy() { player?.stop(); player?.release(); player = null; super.onDestroy() }
}
