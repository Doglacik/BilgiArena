package com.doglacik.quizvion

import android.Manifest
import android.app.Activity
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.net.Uri
import java.util.Calendar
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private val channel = "com.doglacik.quizvion/backup"
    private val writeRequest = 8101
    private val readRequest = 8102
    private var pending: MethodChannel.Result? = null
    private var exportText: String? = null
    private val maxBytes = 1024 * 1024
    private var reminderPending: MethodChannel.Result? = null
    private var reminderHour = 20
    private var reminderMinute = 0

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Rename the existing notification channel without replacing its ID or settings.
        try { ArenaReminder.refreshChannelName(this) } catch (_: Exception) { }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.doglacik.quizvion/links")
            .setMethodCallHandler { call, result ->
                try {
                    val value = call.argument<String>("value") ?: ""
                    when (call.method) {
                        "open" -> {
                            val uri = Uri.parse(value)
                            if (uri.scheme !in listOf("https", "mailto")) {
                                result.success(false)
                                return@setMethodCallHandler
                            }
                            startActivity(Intent(if (uri.scheme == "mailto") Intent.ACTION_SENDTO else Intent.ACTION_VIEW, uri))
                            result.success(true)
                        }
                        "share" -> {
                            val intent = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_TEXT, value)
                            }
                            startActivity(Intent.createChooser(intent, "Quizvion’u paylaş"))
                            result.success(true)
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) { result.success(false) }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.doglacik.quizvion/reminder")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "status" -> {
                            val prefs = ArenaReminder.prefs(this)
                            result.success(mapOf("enabled" to (prefs.getBoolean("enabled", false) && ArenaReminder.allowed(this)),
                                "hour" to prefs.getInt("hour", 20), "minute" to prefs.getInt("minute", 0)))
                        }
                        "test" -> result.success(ArenaReminder.notify(this, true))
                        "set" -> {
                            val enable = call.argument<Boolean>("enabled") ?: false
                            val hour = call.argument<Int>("hour") ?: 20
                            val minute = call.argument<Int>("minute") ?: 0
                            require(hour in 0..23 && minute in 0..59)
                            if (enable && Build.VERSION.SDK_INT >= 33 &&
                                checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                                if (reminderPending != null) {
                                    result.error("BUSY", "İzin isteği sürüyor.", null)
                                } else {
                                    reminderPending = result
                                    reminderHour = hour
                                    reminderMinute = minute
                                    requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 8103)
                                }
                            } else {
                                result.success(ArenaReminder.set(this, enable, hour, minute))
                            }
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    reminderPending = null
                    result.error("REMINDER_FAILED", e.message, null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                if (call.method != "exportBackup" && call.method != "pickBackup") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pending != null) {
                    result.error("BUSY", "Başka bir dosya işlemi sürüyor.", null)
                    return@setMethodCallHandler
                }
                try {
                    if (call.method == "exportBackup") {
                        val text = call.argument<String>("json")
                        val name = call.argument<String>("name") ?: "Quizvion-yedek.json"
                        if (text == null || text.toByteArray(Charsets.UTF_8).size > maxBytes) {
                            result.error("INVALID", "Yedek verisi geçersiz.", null)
                            return@setMethodCallHandler
                        }
                        pending = result
                        exportText = text
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/json"
                            putExtra(Intent.EXTRA_TITLE, name)
                        }
                        startActivityForResult(intent, writeRequest)
                    } else {
                        pending = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/json","text/plain","application/octet-stream"))
                        }
                        startActivityForResult(intent, readRequest)
                    }
                } catch (e: Exception) {
                    pending = null
                    exportText = null
                    result.error("PICKER_FAILED", e.message, null)
                }
            }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != 8103) return
        val callback = reminderPending ?: return
        reminderPending = null
        try {
            callback.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED &&
                ArenaReminder.set(this, true, reminderHour, reminderMinute))
        } catch (e: Exception) {
            callback.error("REMINDER_FAILED", e.message, null)
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != writeRequest && requestCode != readRequest) return
        val callback = pending ?: return
        pending = null
        val text = exportText
        exportText = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.success(null)
            return
        }
        try {
            if (requestCode == writeRequest) {
                val payload = text ?: throw IllegalStateException("Yedek verisi bulunamadı.")
                contentResolver.openOutputStream(uri, "wt")?.use {
                    it.write(payload.toByteArray(Charsets.UTF_8))
                    it.flush()
                } ?: throw IllegalStateException("Dosya açılamadı.")
                callback.success(true)
            } else {
                val bytes = contentResolver.openInputStream(uri)?.use { input ->
                    val buffer = ByteArray(8192)
                    val output = ByteArrayOutputStream()
                    var read = input.read(buffer)
                    while (read != -1) {
                        if (output.size() + read > maxBytes) throw IllegalArgumentException("Yedek dosyası çok büyük.")
                        output.write(buffer, 0, read)
                        read = input.read(buffer)
                    }
                    output.toByteArray()
                } ?: throw IllegalStateException("Dosya okunamadı.")
                callback.success(bytes.toString(Charsets.UTF_8))
            }
        } catch (e: Exception) {
            callback.error("FILE_ERROR", e.message, null)
        }
    }
}

// Device-local, inexact daily alarm: no exact-alarm permission required.
object ArenaReminder {
    private const val CHANNEL = "quizvion_daily"
    private const val ACTION = "com.doglacik.quizvion.DAILY_REMINDER"
    fun prefs(context: Context) = context.getSharedPreferences("arena_reminder", Context.MODE_PRIVATE)
    fun refreshChannelName(context: Context) {
        if (Build.VERSION.SDK_INT >= 26) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val existing = manager.getNotificationChannel(CHANNEL) ?: return
            existing.name = "Günün Yarışması"
            manager.createNotificationChannel(existing)
        }
    }
    fun allowed(context: Context): Boolean {
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return false
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 24 && !manager.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT >= 26 &&
            manager.getNotificationChannel(CHANNEL)?.importance == NotificationManager.IMPORTANCE_NONE) return false
        return true
    }
    private fun alarmIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(context, 8104,
        Intent(context, ArenaReminderReceiver::class.java).setAction(ACTION),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)

    fun set(context: Context, enabled: Boolean, hour: Int, minute: Int): Boolean {
        if (enabled && !allowed(context)) return false
        prefs(context).edit().putBoolean("enabled", enabled).putInt("hour", hour).putInt("minute", minute).apply()
        schedule(context)
        return true
    }
    fun schedule(context: Context) {
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = alarmIntent(context)
        manager.cancel(intent)
        val prefs = prefs(context)
        if (!prefs.getBoolean("enabled", false) || !allowed(context)) return
        val next = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, prefs.getInt("hour", 20))
            set(Calendar.MINUTE, prefs.getInt("minute", 0))
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_YEAR, 1)
        }
        if (Build.VERSION.SDK_INT >= 23) manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next.timeInMillis, intent)
        else manager.set(AlarmManager.RTC_WAKEUP, next.timeInMillis, intent)
    }
    @Suppress("DEPRECATION")
    fun notify(context: Context, test: Boolean = false): Boolean {
        if (!allowed(context)) return false
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(NotificationChannel(CHANNEL, "Günün Yarışması", NotificationManager.IMPORTANCE_DEFAULT))
        }
        val open = PendingIntent.getActivity(context, 8105, Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, CHANNEL) else Notification.Builder(context)
        val notification = builder.setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(if (test) "Quizvion test bildirimi" else "Günün yarışması seni bekliyor!")
            .setContentText(if (test) "Hatırlatma bildirimleri çalışıyor." else "Bugünün yarışmasını çöz, XP ve jeton kazan.")
            .setContentIntent(open).setAutoCancel(true).build()
        manager.notify(if (test) 8107 else 8106, notification)
        return true
    }
    fun isAlarm(intent: Intent) = intent.action == ACTION
}

class ArenaReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (ArenaReminder.isAlarm(intent) && ArenaReminder.prefs(context).getBoolean("enabled", false)) {
            try { ArenaReminder.notify(context) } catch (_: Exception) { }
        }
        try { ArenaReminder.schedule(context) } catch (_: Exception) { }
    }
}
