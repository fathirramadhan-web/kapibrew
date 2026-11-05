package com.fathirramadhan.kapibrew

import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

class DeepFocusService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var allowedPackages: Set<String> = emptySet()
    private var defaultLauncherPkg: String? = null
    private var overlayView: View? = null
    private var isMonitoring = false

    private val pollRunnable = object : Runnable {
        override fun run() {
            if (!isMonitoring) return
            checkForegroundApp()
            handler.postDelayed(this, 1100)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopMonitoring()
            stopSelf()
            return START_NOT_STICKY
        }

        val list = intent?.getStringArrayListExtra(EXTRA_ALLOWED) ?: arrayListOf()
        allowedPackages = list.toSet()
        defaultLauncherPkg = resolveLauncherPackage()
        isMonitoring = true

        startForeground(
            4001,
            NotificationHelper.buildServiceNotification(
                this,
                "Kapibrew Deep Focus Active",
                "Kapi is guarding your focus studio from distracting apps."
            )
        )

        handler.removeCallbacks(pollRunnable)
        handler.post(pollRunnable)
        return START_STICKY
    }

    override fun onDestroy() {
        stopMonitoring()
        super.onDestroy()
    }

    private fun stopMonitoring() {
        isMonitoring = false
        handler.removeCallbacks(pollRunnable)
        hideOverlay()
    }

    private fun resolveLauncherPackage(): String? {
        val homeIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        val info = packageManager.resolveActivity(homeIntent, PackageManager.MATCH_DEFAULT_ONLY)
        return info?.activityInfo?.packageName
    }

    private fun checkForegroundApp() {
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val end = System.currentTimeMillis()
        val begin = end - 12000
        val events = usm.queryEvents(begin, end)
        val ev = UsageEvents.Event()
        var latestPkg: String? = null
        var latestTime = 0L

        while (events.hasNextEvent()) {
            events.getNextEvent(ev)
            @Suppress("DEPRECATION")
            val isResumed = ev.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND ||
                (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                    ev.eventType == UsageEvents.Event.ACTIVITY_RESUMED)
            if (isResumed && ev.timeStamp >= latestTime) {
                latestTime = ev.timeStamp
                latestPkg = ev.packageName
            }
        }

        val pkg = latestPkg ?: return
        val systemAllowed = setOf(
            packageName,
            "com.android.systemui",
            "com.android.settings",
            "com.android.dialer",
            "com.google.android.dialer",
            "com.android.incallui",
            "android"
        )
        if (systemAllowed.contains(pkg) || pkg == defaultLauncherPkg || allowedPackages.contains(pkg)) {
            hideOverlay()
        } else {
            showOverlay(pkg)
        }
    }

    private fun showOverlay(blockedPkg: String) {
        if (!Settings.canDrawOverlays(this)) return
        if (overlayView != null) return

        val wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            layoutType,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        )

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#EE2E3B2B"))
            setPadding(64, 64, 64, 64)
        }

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(56, 64, 56, 64)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FBF7EE"))
                cornerRadius = 56f
                setStroke(6, Color.parseColor("#5E833C"))
            }
        }

        val badge = TextView(this).apply {
            text = "DEEP FOCUS SHIELD"
            textSize = 13f
            setTypeface(null, Typeface.BOLD)
            setTextColor(Color.parseColor("#4A3428"))
            setPadding(32, 12, 32, 12)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#D8E6B8"))
                cornerRadius = 99f
            }
        }

        val title = TextView(this).apply {
            text = "Hold on, friend!"
            textSize = 24f
            setTypeface(null, Typeface.BOLD)
            setTextColor(Color.parseColor("#4A3428"))
            gravity = Gravity.CENTER
            setPadding(0, 28, 0, 14)
        }

        val body = TextView(this).apply {
            text = "Kapi is whisking matcha for your focus session.\n$blockedPkg is paused while Deep Focus is active."
            textSize = 15f
            setTextColor(Color.parseColor("#7D6353"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 36)
        }

        val btn = Button(this).apply {
            text = "Return to Kapibrew"
            textSize = 16f
            isAllCaps = false
            setTypeface(null, Typeface.BOLD)
            setTextColor(Color.parseColor("#FFFFFF"))
            setPadding(48, 28, 48, 28)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#7FA858"))
                cornerRadius = 48f
            }
            setOnClickListener {
                val returnIntent = Intent(this@DeepFocusService, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                }
                startActivity(returnIntent)
                hideOverlay()
            }
        }

        card.addView(badge)
        card.addView(title)
        card.addView(body)
        card.addView(btn)
        root.addView(card)

        overlayView = root
        wm.addView(root, params)
    }

    private fun hideOverlay() {
        val view = overlayView ?: return
        val wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        try {
            wm.removeView(view)
        } catch (_: Exception) {
        }
        overlayView = null
    }

    companion object {
        const val ACTION_STOP = "com.fathirramadhan.kapibrew.STOP_DEEP_FOCUS"
        const val EXTRA_ALLOWED = "allowed_packages"
    }
}
