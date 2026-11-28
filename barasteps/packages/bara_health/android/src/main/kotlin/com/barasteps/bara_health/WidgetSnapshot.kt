package com.barasteps.bara_health

import android.content.Context
import android.content.Intent
import org.json.JSONObject
import kotlin.math.abs

/**
 * Native writer's update of the widget snapshot JSON. The format is owned by
 * bara_domain (`WidgetSnapshot`, `v: 1`); this only patches the keys a
 * background writer knows and keeps every other key as the app wrote it.
 * Mirrors `SnapshotPatch` in lib/src/widget_snapshot.dart.
 */
object SnapshotPatch {
    const val SCHEMA_VERSION = 1
    const val DEFAULT_STEP_DELTA = 50
    const val POSE_RESTING = "resting"
    const val POSE_GOAL_REACHED = "goalReached"

    private val REQUIRED_INTS = listOf(
        "steps", "goal", "qualifyAt", "streakBeforeToday", "journeyStepsBeforeToday", "journeyLength",
    )

    /** Returns the patched snapshot, or null when [json] isn't a v1 snapshot we can patch. */
    fun applyTotals(json: JSONObject, day: String, zone: String, steps: Long, distance: Double, nowMs: Long): JSONObject? {
        if (json.optInt("v", -1) != SCHEMA_VERSION || json.opt("v") !is Int) return null
        val oldDay = json.opt("day") as? String ?: return null
        if (REQUIRED_INTS.any { json.opt(it) !is Number || json.opt(it) is Double }) return null

        val oldSteps = json.getLong("steps")
        val goal = json.getLong("goal")
        val next = JSONObject(json.toString())
        next.put("zone", zone)
        next.put("steps", steps)
        next.put("distance", distance)
        next.put("updatedAt", formatUpdatedAt(nowMs))

        if (day == oldDay) {
            if (steps >= goal) next.put("baraPose", POSE_GOAL_REACHED)
            return next
        }
        val fromYesterday = oldDay == Days.format(Days.parse(day).minusDays(1))
        next.put("day", day)
        if (fromYesterday) {
            // A non-qualifying day may be bridged by a cozy day; only the app
            // knows, so the streak is left alone until the app rewrites it.
            if (oldSteps >= json.getLong("qualifyAt")) {
                next.put("streakBeforeToday", json.getLong("streakBeforeToday") + 1)
            }
            if (json.getLong("journeyLength") > 0) {
                next.put("journeyStepsBeforeToday", json.getLong("journeyStepsBeforeToday") + oldSteps)
            }
        }
        next.put("baraPose", if (steps >= goal) POSE_GOAL_REACHED else POSE_RESTING)
        return next
    }

    fun shouldReload(previous: JSONObject?, next: JSONObject, stepDelta: Int = DEFAULT_STEP_DELTA): Boolean {
        if (previous == null) return true
        if (previous.optString("day") != next.optString("day")) return true
        val before = previous.optLong("steps")
        val after = next.optLong("steps")
        if (abs(after - before) >= stepDelta) return true
        fun crossed(threshold: Long) = (before < threshold) != (after < threshold)
        if (crossed(next.optLong("qualifyAt")) || crossed(next.optLong("goal"))) return true
        if (!next.isNull("nextStopAt") && next.has("nextStopAt")) {
            val stop = next.getLong("nextStopAt")
            val was = previous.optLong("journeyStepsBeforeToday") + before
            val now = next.optLong("journeyStepsBeforeToday") + after
            if ((was < stop) != (now < stop)) return true
        }
        return previous.optString("baraPose") != next.optString("baraPose")
    }

    /** `yyyy-MM-ddTHH:mm:ssZ`, UTC, whole seconds. */
    fun formatUpdatedAt(epochMs: Long): String =
        java.time.Instant.ofEpochMilli(epochMs).truncatedTo(java.time.temporal.ChronoUnit.SECONDS).toString()
}

/**
 * Reads and patches the snapshot where `home_widget` keeps it, and tells the
 * app's Glance receiver to redraw via a package-scoped broadcast.
 */
object SnapshotStore {
    const val PREFS = "HomeWidgetPreferences"
    const val KEY = "bara.widgetSnapshot"
    const val ACTION_SNAPSHOT_UPDATED = "com.barasteps.bara_health.ACTION_SNAPSHOT_UPDATED"

    data class Outcome(val written: Boolean, val reloaded: Boolean)

    fun read(context: Context): JSONObject? =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null)
            ?.let { runCatching { JSONObject(it) }.getOrNull() }

    /**
     * Merges today's totals into the stored snapshot. Writes nothing when the
     * app has never written one (only it knows goal, streak and journey).
     */
    @Synchronized
    fun applyTotals(context: Context, day: String, steps: Long, distance: Double, stepDelta: Int): Outcome {
        val previous = read(context) ?: return Outcome(written = false, reloaded = false)
        val next = SnapshotPatch.applyTotals(
            previous, day, Days.zone().id, steps, distance, System.currentTimeMillis(),
        ) ?: return Outcome(written = false, reloaded = false)
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY, next.toString()).apply()
        val reload = SnapshotPatch.shouldReload(previous, next, stepDelta)
        if (reload) {
            context.sendBroadcast(Intent(ACTION_SNAPSHOT_UPDATED).setPackage(context.packageName))
        }
        return Outcome(written = true, reloaded = reload)
    }
}
