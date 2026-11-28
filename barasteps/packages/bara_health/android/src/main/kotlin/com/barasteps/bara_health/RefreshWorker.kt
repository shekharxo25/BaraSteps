package com.barasteps.bara_health

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import androidx.work.workDataOf
import java.util.concurrent.TimeUnit

/**
 * Periodic (15-minute minimum) background refresh: reads today's total in
 * Kotlin, writes the widget snapshot and broadcasts to the Glance receiver.
 * Runs without a Flutter engine.
 */
class RefreshWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result {
        val stride = inputData.getDouble(KEY_STRIDE, DEFAULT_STRIDE)
        val delta = inputData.getInt(KEY_DELTA, SnapshotPatch.DEFAULT_STEP_DELTA)
        return try {
            val today = HealthReader(applicationContext).today(stride)
            val outcome = if (today.source == TotalsSource.NONE) {
                SnapshotStore.Outcome(written = false, reloaded = false)
            } else {
                SnapshotStore.applyTotals(applicationContext, today.day, today.steps, today.distanceMeters, delta)
            }
            BackgroundEvents.publish(
                BackgroundRefreshEvent(
                    atEpochMs = System.currentTimeMillis(),
                    today = today,
                    snapshotWritten = outcome.written,
                    widgetsReloaded = outcome.reloaded,
                    healthLocked = false,
                ),
            )
            Result.success()
        } catch (e: Exception) {
            Log.w(HealthReader.TAG, "Background refresh failed; keeping last snapshot", e)
            Result.success() // Periodic work: just wait for the next run.
        }
    }

    companion object {
        private const val UNIQUE_NAME = "bara_health_refresh"
        private const val KEY_STRIDE = "stride"
        private const val KEY_DELTA = "delta"
        const val DEFAULT_STRIDE = 0.75

        fun schedule(context: Context, strideMeters: Double, stepDelta: Int) {
            val request = PeriodicWorkRequestBuilder<RefreshWorker>(15, TimeUnit.MINUTES)
                .setInputData(workDataOf(KEY_STRIDE to strideMeters, KEY_DELTA to stepDelta))
                .build()
            WorkManager.getInstance(context)
                .enqueueUniquePeriodicWork(UNIQUE_NAME, ExistingPeriodicWorkPolicy.UPDATE, request)
        }
    }
}

/** Forwards background refreshes to Dart while a plugin instance is attached. */
internal object BackgroundEvents {
    private val main = Handler(Looper.getMainLooper())

    @Volatile
    var listener: ((BackgroundRefreshEvent) -> Unit)? = null

    fun publish(event: BackgroundRefreshEvent) {
        val l = listener ?: return
        main.post { l(event) }
    }
}
