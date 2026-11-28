package com.barasteps.bara_health

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import androidx.core.content.ContextCompat
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withTimeoutOrNull
import kotlin.coroutines.resume

/**
 * Fallback when Health Connect is missing or denied: TYPE_STEP_COUNTER counts
 * steps since boot, so we keep per-day snapshots in SharedPreferences.
 * Steps taken before the first reading of a day are not attributed to it.
 */
internal class StepCounterSource(private val context: Context) {
    private val sensorManager = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val prefs = context.getSharedPreferences("bara_health_step_counter", Context.MODE_PRIVATE)

    val isAvailable: Boolean
        get() = sensorManager.getDefaultSensor(Sensor.TYPE_STEP_COUNTER) != null

    val hasPermission: Boolean
        get() = ContextCompat.checkSelfPermission(context, Manifest.permission.ACTIVITY_RECOGNITION) ==
            PackageManager.PERMISSION_GRANTED

    /** Today's steps, or null when the sensor can't be read. */
    suspend fun todaySteps(day: String): Long? {
        if (!isAvailable || !hasPermission) return null
        val counter = readCounterOnce() ?: return null
        return record(day, counter)
    }

    @Synchronized
    fun record(day: String, counter: Long): Long {
        val storedDay = prefs.getString("day", null)
        var baseline = prefs.getLong("baseline", counter)
        var carried = prefs.getLong("carried", 0)
        val last = prefs.getLong("last", counter)
        if (storedDay != day) {
            baseline = counter
            carried = 0
        } else if (counter < last) {
            // Reboot: the counter restarted from zero.
            carried += last - baseline
            baseline = 0
        }
        prefs.edit()
            .putString("day", day)
            .putLong("baseline", baseline)
            .putLong("carried", carried)
            .putLong("last", counter)
            .apply()
        return carried + (counter - baseline)
    }

    private suspend fun readCounterOnce(): Long? = withTimeoutOrNull(3_000) {
        suspendCancellableCoroutine { cont ->
            val sensor = sensorManager.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
            val listener = object : SensorEventListener {
                override fun onSensorChanged(event: SensorEvent) {
                    sensorManager.unregisterListener(this)
                    if (cont.isActive) cont.resume(event.values[0].toLong())
                }

                override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
            }
            sensorManager.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_NORMAL)
            cont.invokeOnCancellation { sensorManager.unregisterListener(listener) }
        }
    }
}
