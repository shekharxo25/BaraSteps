package com.barasteps.bara_health

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

/**
 * Foreground service (type `health`) that counts steps during a live walk
 * with the step-counter sensor. Its ongoing notification doubles as the
 * Android stand-in for the iOS Live Activity.
 */
class LiveWalkService : Service(), SensorEventListener {
    private lateinit var sensorManager: SensorManager
    private var baselineCounter: Long? = null
    private var startedAt = 0L
    private var stride = RefreshWorker.DEFAULT_STRIDE
    private var title = ""
    private var text = ""
    private var baseSteps = 0L
    private var baseDistance = 0.0
    private var lastSnapshotWrite = 0L
    private val main = Handler(Looper.getMainLooper())
    private val ticker = object : Runnable {
        override fun run() {
            LiveWalkBus.current?.let { publish(it.steps) }
            main.postDelayed(this, 1_000)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (LiveWalkBus.current != null) return START_NOT_STICKY // already walking
        stride = intent?.getDoubleExtra(EXTRA_STRIDE, stride) ?: stride
        title = intent?.getStringExtra(EXTRA_TITLE).orEmpty()
        text = intent?.getStringExtra(EXTRA_TEXT).orEmpty()
        startedAt = System.currentTimeMillis()

        ServiceCompat.startForeground(
            this,
            NOTIFICATION_ID,
            notification(0),
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                ServiceInfo.FOREGROUND_SERVICE_TYPE_HEALTH
            } else {
                0
            },
        )

        // Today's steps before the walk, so the widget keeps counting up.
        SnapshotStore.read(this)?.takeIf { it.optString("day") == Days.format(Days.today()) }?.let {
            baseSteps = it.optLong("steps")
            baseDistance = it.optDouble("distance", 0.0)
        }

        sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
        sensorManager.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)?.let {
            sensorManager.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
        }
        publish(0)
        main.postDelayed(ticker, 1_000)
        return START_NOT_STICKY
    }

    override fun onSensorChanged(event: SensorEvent) {
        val counter = event.values[0].toLong()
        val base = baselineCounter ?: counter.also { baselineCounter = it }
        publish((counter - base).coerceAtLeast(0))
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    private fun publish(steps: Long) {
        val now = System.currentTimeMillis()
        val sample = LiveWalkSample(
            startedAtEpochMs = startedAt,
            elapsedMs = now - startedAt,
            steps = steps,
            distanceMeters = steps * stride,
            distanceEstimated = true,
        )
        val changed = LiveWalkBus.current?.steps != steps
        LiveWalkBus.update(sample)
        if (changed) {
            getSystemService(NotificationManager::class.java).notify(NOTIFICATION_ID, notification(steps))
        }
        // The live walk is one of the snapshot writers (plan 5c); throttle it.
        if (changed && now - lastSnapshotWrite >= SNAPSHOT_INTERVAL_MS) {
            lastSnapshotWrite = now
            SnapshotStore.applyTotals(
                this,
                Days.format(Days.today()),
                baseSteps + steps,
                baseDistance + steps * stride,
                SnapshotPatch.DEFAULT_STEP_DELTA,
            )
        }
    }

    override fun onDestroy() {
        main.removeCallbacks(ticker)
        if (::sensorManager.isInitialized) sensorManager.unregisterListener(this)
        LiveWalkBus.current?.let {
            SnapshotStore.applyTotals(
                this,
                Days.format(Days.today()),
                baseSteps + it.steps,
                baseDistance + it.distanceMeters,
                SnapshotPatch.DEFAULT_STEP_DELTA,
            )
        }
        LiveWalkBus.finish()
        super.onDestroy()
    }

    private fun notification(steps: Long): Notification {
        val manager = getSystemService(NotificationManager::class.java)
        if (manager.getNotificationChannel(CHANNEL_ID) == null) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    getString(R.string.bara_health_walk_channel),
                    NotificationManager.IMPORTANCE_LOW,
                ),
            )
        }
        val launch = packageManager.getLaunchIntentForPackage(packageName)?.let {
            PendingIntent.getActivity(this, 0, it, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        }
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle(title)
            .setContentText(if (steps > 0) "$text · $steps" else text)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setUsesChronometer(true)
            .setWhen(startedAt)
            .setShowWhen(true)
            .setCategory(NotificationCompat.CATEGORY_WORKOUT)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .setContentIntent(launch)
            .build()
    }

    companion object {
        private const val CHANNEL_ID = "bara_live_walk"
        private const val NOTIFICATION_ID = 0xBA7A
        private const val EXTRA_STRIDE = "stride"
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_TEXT = "text"
        private const val SNAPSHOT_INTERVAL_MS = 30_000L

        fun start(context: Context, options: LiveWalkOptions) {
            val intent = Intent(context, LiveWalkService::class.java)
                .putExtra(EXTRA_STRIDE, options.strideMeters)
                .putExtra(EXTRA_TITLE, options.notificationTitle)
                .putExtra(EXTRA_TEXT, options.notificationText)
            ContextCompat.startForegroundService(context, intent)
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, LiveWalkService::class.java))
        }
    }
}

/** Shares live-walk samples with the plugin (same process). */
internal object LiveWalkBus {
    @Volatile
    var current: LiveWalkSample? = null
        private set

    @Volatile
    var listener: ((LiveWalkSample) -> Unit)? = null

    fun update(sample: LiveWalkSample) {
        current = sample
        listener?.invoke(sample)
    }

    fun finish(): LiveWalkSample? = current.also { current = null }
}
