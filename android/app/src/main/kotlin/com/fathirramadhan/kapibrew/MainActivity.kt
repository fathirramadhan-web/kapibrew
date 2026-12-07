package com.fathirramadhan.kapibrew

import android.Manifest
import android.app.AlarmManager
import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.os.Process
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import android.util.Base64
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "com.fathirramadhan.kapibrew/native"
    private val bgExecutor = Executors.newSingleThreadExecutor()

    override fun onDestroy() {
        bgExecutor.shutdownNow()
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        NotificationHelper.ensureChannels(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getPermissionsStatus" -> {
                        result.success(
                            mapOf(
                                "usageAccess" to hasUsageAccess(),
                                "overlay" to Settings.canDrawOverlays(this),
                                "notifications" to hasNotificationPermission(),
                                "exactAlarm" to hasExactAlarmPermission()
                            )
                        )
                    }
                    "openUsageAccessSettings" -> {
                        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        startActivity(intent)
                        result.success(true)
                    }
                    "openOverlaySettings" -> {
                        val intent = Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:$packageName")
                        ).apply {
                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        }
                        startActivity(intent)
                        result.success(true)
                    }
                    "openAlarmSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            val intent = Intent(
                                Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                                Uri.parse("package:$packageName")
                            ).apply {
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                            }
                            startActivity(intent)
                        }
                        result.success(true)
                    }
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                7001
                            )
                        }
                        result.success(true)
                    }
                    "getInstalledApps" -> {
                        bgExecutor.execute {
                            val apps = try {
                                loadLaunchableApps()
                            } catch (_: Exception) {
                                emptyList()
                            }
                            runOnUiThread {
                                result.success(apps)
                            }
                        }
                    }
                    "setKeepScreenOn" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        runOnUiThread {
                            if (enabled) {
                                window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                            } else {
                                window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                            }
                        }
                        result.success(true)
                    }
                    "triggerHaptic" -> {
                        val kind = call.argument<String>("kind") ?: "light"
                        vibrate(kind)
                        result.success(true)
                    }
                    "startDeepFocus" -> {
                        val allowed = call.argument<List<String>>("allowedPackages") ?: emptyList()
                        val endEpochMs = call.argument<Number>("endEpochMs")?.toLong() ?: 0L
                        if (hasUsageAccess() && Settings.canDrawOverlays(this)) {
                            val svc = Intent(this, DeepFocusService::class.java).apply {
                                putStringArrayListExtra(
                                    DeepFocusService.EXTRA_ALLOWED,
                                    ArrayList(allowed)
                                )
                                putExtra(DeepFocusService.EXTRA_END_MS, endEpochMs)
                            }
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                startForegroundService(svc)
                            } else {
                                startService(svc)
                            }
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    "stopDeepFocus" -> {
                        stopService(Intent(this, DeepFocusService::class.java))
                        result.success(true)
                    }
                    "scheduleTimerNotification" -> {
                        val kind = call.argument<String>("kind") ?: "focus"
                        val triggerAtMs = (call.argument<Number>("triggerAtMs")?.toLong())
                            ?: (System.currentTimeMillis() + 60000L)
                        val title = call.argument<String>("title") ?: "Kapibrew"
                        val body = call.argument<String>("body") ?: "Timer finished!"
                        val reqCode = if (kind == "break") 3002 else 3001
                        TimerAlarmReceiver.scheduleExact(
                            this,
                            reqCode,
                            kind,
                            triggerAtMs,
                            title,
                            body
                        )
                        result.success(true)
                    }
                    "cancelTimerNotification" -> {
                        val kind = call.argument<String>("kind") ?: "focus"
                        val reqCode = if (kind == "break") 3002 else 3001
                        TimerAlarmReceiver.cancel(this, reqCode)
                        result.success(true)
                    }
                    "scheduleDailyReminder" -> {
                        val hour = call.argument<Int>("hour") ?: 8
                        val minute = call.argument<Int>("minute") ?: 30
                        val title = call.argument<String>("title") ?: "Time to focus with Kapi!"
                        val body = call.argument<String>("body") ?: "Open your studio and brew a fresh batch."
                        TimerAlarmReceiver.scheduleNextDaily(this, hour, minute, title, body)
                        result.success(true)
                    }
                    "cancelDailyReminder" -> {
                        TimerAlarmReceiver.cancel(this, 3003)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun hasUsageAccess(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun hasNotificationPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
    }

    private fun hasExactAlarmPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
            am.canScheduleExactAlarms()
        } else {
            true
        }
    }

    private fun vibrate(kind: String) {
        val duration = if (kind == "heavy") 55L else 18L
        val amp = if (kind == "heavy") 190 else 85
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val vm = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            vm.defaultVibrator.vibrate(VibrationEffect.createOneShot(duration, amp))
        } else {
            @Suppress("DEPRECATION")
            val vib = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vib.vibrate(VibrationEffect.createOneShot(duration, amp))
            } else {
                @Suppress("DEPRECATION")
                vib.vibrate(duration)
            }
        }
    }

    private fun loadLaunchableApps(): List<Map<String, String>> {
        val pm = packageManager
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val resolved = pm.queryIntentActivities(intent, 0)
        val seen = HashSet<String>()
        val items = ArrayList<Map<String, String>>()

        for (ri in resolved) {
            val pkg = ri.activityInfo?.packageName ?: continue
            if (pkg == packageName || !seen.add(pkg)) continue
            val appInfo = ri.activityInfo.applicationInfo
            val isSystem = (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0 &&
                (appInfo.flags and ApplicationInfo.FLAG_UPDATED_SYSTEM_APP) == 0
            if (isSystem && !pkg.contains("youtube") && !pkg.contains("chrome") && !pkg.contains("music")) {
                continue
            }
            val label = ri.loadLabel(pm)?.toString() ?: pkg
            val iconB64 = try {
                drawableToBase64(ri.loadIcon(pm))
            } catch (_: Exception) {
                ""
            }
            items.add(
                mapOf(
                    "packageName" to pkg,
                    "label" to label,
                    "iconBase64" to iconB64
                )
            )
        }
        items.sortBy { it["label"]?.lowercase() ?: "" }
        return items
    }

    private fun drawableToBase64(drawable: Drawable): String {
        val bmp = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, 64, 64, true)
        } else {
            val b = Bitmap.createBitmap(64, 64, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(b)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            b
        }
        val baos = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.PNG, 85, baos)
        return Base64.encodeToString(baos.toByteArray(), Base64.NO_WRAP)
    }
}
