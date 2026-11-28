package com.barasteps.bara_health

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.util.Log
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.HealthConnectFeatures
import androidx.health.connect.client.aggregate.AggregateMetric
import androidx.health.connect.client.aggregate.AggregationResult
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.request.AggregateGroupByDurationRequest
import androidx.health.connect.client.request.AggregateGroupByPeriodRequest
import androidx.health.connect.client.request.AggregateRequest
import androidx.health.connect.client.time.TimeRangeFilter
import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import java.time.Period

/**
 * Health Connect reads (aggregates, which deduplicate sources) with the
 * step-counter fallback. Read-only: this class never writes.
 */
internal class HealthReader(private val context: Context) {
    private val stepCounter = StepCounterSource(context)

    val sdkStatus: Int
        get() = HealthConnectClient.getSdkStatus(context, PROVIDER)

    val isAvailable: Boolean
        get() = sdkStatus == HealthConnectClient.SDK_AVAILABLE

    private val client: HealthConnectClient by lazy { HealthConnectClient.getOrCreate(context) }

    val stepCounterAvailable: Boolean get() = stepCounter.isAvailable

    fun backgroundReadSupported(): Boolean =
        isAvailable && client.features.getFeatureStatus(
            HealthConnectFeatures.FEATURE_READ_HEALTH_DATA_IN_BACKGROUND,
        ) == HealthConnectFeatures.FEATURE_STATUS_AVAILABLE

    /** The Health Connect permissions we ask for (background only if supported). */
    fun wantedPermissions(): Set<String> = buildSet {
        add(PERMISSION_STEPS)
        add(PERMISSION_DISTANCE)
        if (backgroundReadSupported()) add(PERMISSION_BACKGROUND)
    }

    suspend fun grantedPermissions(): Set<String> =
        if (isAvailable) client.permissionController.getGrantedPermissions() else emptySet()

    /**
     * Today's totals. Uses Health Connect when it is available and steps are
     * granted; otherwise the step-counter sensor; otherwise zeros.
     */
    suspend fun today(strideMeters: Double): DayTotals {
        val date = Days.today()
        val day = Days.format(date)
        val granted = safeGranted()
        if (PERMISSION_STEPS in granted) {
            try {
                val result = aggregate(Days.startOf(date), Instant.now(), granted)
                return totals(day, result, granted, strideMeters)
            } catch (e: SecurityException) {
                // Background read not granted while the app is in the background.
                Log.i(TAG, "Health Connect read refused, using step counter: ${e.message}")
            } catch (e: Exception) {
                Log.w(TAG, "Health Connect read failed, using step counter", e)
            }
        }
        val counted = stepCounter.todaySteps(day)
        return if (counted != null) {
            dayTotals(day, counted, counted * strideMeters, estimated = true, TotalsSource.STEP_COUNTER)
        } else {
            dayTotals(day, 0, 0.0, estimated = true, TotalsSource.NONE)
        }
    }

    /** Inclusive day range, oldest first, one entry per day. */
    suspend fun daily(from: LocalDate, to: LocalDate, strideMeters: Double): List<DayTotals> {
        val days = generateSequence(from) { it.plusDays(1) }.takeWhile { !it.isAfter(to) }.toList()
        val granted = safeGranted()
        if (PERMISSION_STEPS !in granted) {
            val today = Days.today()
            return days.map { date ->
                if (date == today) today(strideMeters)
                else dayTotals(Days.format(date), 0, 0.0, estimated = true, TotalsSource.NONE)
            }
        }
        val groups = client.aggregateGroupByPeriod(
            AggregateGroupByPeriodRequest(
                metrics = metrics(granted),
                timeRangeFilter = TimeRangeFilter.between(from.atStartOfDay(), to.plusDays(1).atStartOfDay()),
                timeRangeSlicer = Period.ofDays(1),
            ),
        )
        val byDay = groups.associateBy { it.startTime.toLocalDate() }
        return days.map { date ->
            val result = byDay[date]?.result
            if (result == null) {
                dayTotals(Days.format(date), 0, 0.0, estimated = false, TotalsSource.HEALTH_STORE)
            } else {
                totals(Days.format(date), result, granted, strideMeters)
            }
        }
    }

    /** Hourly step buckets for [date]; empty when Health Connect can't be read. */
    suspend fun hourly(date: LocalDate): List<HourBucket> {
        val granted = safeGranted()
        if (PERMISSION_STEPS !in granted) return emptyList()
        val start = Days.startOf(date)
        val end = Days.endOf(date)
        val groups = client.aggregateGroupByDuration(
            AggregateGroupByDurationRequest(
                metrics = setOf(StepsRecord.COUNT_TOTAL),
                timeRangeFilter = TimeRangeFilter.between(start, end),
                timeRangeSlicer = Duration.ofHours(1),
            ),
        )
        val byStart = groups.associate { it.startTime to (it.result[StepsRecord.COUNT_TOTAL] ?: 0L) }
        // Real hours between two instants: 23 or 25 on DST days.
        return generateSequence(start) { it.plus(Duration.ofHours(1)) }
            .takeWhile { it.isBefore(end) }
            .map { HourBucket(startEpochMs = it.toEpochMilli(), steps = byStart[it] ?: 0L) }
            .toList()
    }

    fun installIntent(): Intent =
        Intent(Intent.ACTION_VIEW).apply {
            setPackage("com.android.vending")
            data = Uri.parse("market://details?id=$PROVIDER&url=healthconnect%3A%2F%2Fonboarding")
            putExtra("overlay", true)
            putExtra("callerId", context.packageName)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }

    fun settingsIntent(): Intent =
        Intent(HealthConnectClient.ACTION_HEALTH_CONNECT_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    private suspend fun safeGranted(): Set<String> = try {
        grantedPermissions()
    } catch (e: Exception) {
        Log.w(TAG, "Could not read granted permissions", e)
        emptySet()
    }

    private fun metrics(granted: Set<String>): Set<AggregateMetric<*>> = buildSet {
        add(StepsRecord.COUNT_TOTAL)
        // Asking for a metric without its permission throws SecurityException.
        if (PERMISSION_DISTANCE in granted) add(DistanceRecord.DISTANCE_TOTAL)
    }

    private suspend fun aggregate(start: Instant, end: Instant, granted: Set<String>): AggregationResult =
        client.aggregate(AggregateRequest(metrics(granted), TimeRangeFilter.between(start, end)))

    private fun totals(day: String, result: AggregationResult, granted: Set<String>, stride: Double): DayTotals {
        val steps = result[StepsRecord.COUNT_TOTAL] ?: 0L
        val meters = if (PERMISSION_DISTANCE in granted) result[DistanceRecord.DISTANCE_TOTAL]?.inMeters else null
        // Plan: distance is steps × stride until Health Connect has a value.
        return if (meters != null && meters > 0.0) {
            dayTotals(day, steps, meters, estimated = false, TotalsSource.HEALTH_STORE)
        } else {
            dayTotals(day, steps, steps * stride, estimated = steps > 0, TotalsSource.HEALTH_STORE)
        }
    }

    private fun dayTotals(day: String, steps: Long, meters: Double, estimated: Boolean, source: TotalsSource) =
        DayTotals(
            day = day,
            timeZone = Days.zone().id,
            steps = steps,
            distanceMeters = meters,
            distanceEstimated = estimated,
            source = source,
            suspectedDenied = false,
        )

    companion object {
        const val TAG = "BaraHealth"
        const val PROVIDER = "com.google.android.apps.healthdata"
        val PERMISSION_STEPS = HealthPermission.getReadPermission(StepsRecord::class)
        val PERMISSION_DISTANCE = HealthPermission.getReadPermission(DistanceRecord::class)
        const val PERMISSION_BACKGROUND = HealthPermission.PERMISSION_READ_HEALTH_DATA_IN_BACKGROUND
    }
}
