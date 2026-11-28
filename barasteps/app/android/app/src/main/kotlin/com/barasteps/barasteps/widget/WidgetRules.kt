package com.barasteps.barasteps.widget

import org.json.JSONArray
import org.json.JSONObject
import java.math.BigInteger
import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZoneOffset
import java.time.format.DateTimeFormatter
import java.time.format.DateTimeParseException
import java.util.Locale
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.roundToLong

// The Android widgets' copy of the BaraSteps rules. Mirrors
// packages/bara_widget_core_swift (same names, same results) and bara_domain's
// `streakIncludingToday` / `journeyProgress`, checked against the shared
// test_vectors in src/test. Pure JVM: no Android imports, so it unit-tests
// without a device.

/** Why a snapshot was rejected; [code] matches bara_domain's error messages. */
class SnapshotException(val code: String) : Exception(code)

/**
 * The widget snapshot, schema `v: 1`, exactly as bara_domain's `WidgetSnapshot`
 * reads and writes it. Stored as a JSON string under `bara.widgetSnapshot` in
 * the SharedPreferences file `HomeWidgetPreferences`.
 */
data class WidgetSnapshot(
    val day: LocalDate,
    val zone: String,
    val steps: Int,
    val distance: Double,
    val goal: Int,
    val streakBeforeToday: Int,
    val journeyStepsBeforeToday: Int,
    val journeyLength: Int,
    val nextStopAt: Int?,
    val nextStopName: String?,
    /** Raw pose key as written; normalise with [BaraPose.fromKey]. */
    val baraPose: String,
    /** UTC, whole seconds. */
    val updatedAt: Instant,
    /**
     * `false` for users held back from the streak (the holdout's control arm):
     * the widgets then show no streak at all. Optional in JSON; absent = true.
     */
    val streakOn: Boolean = true,
) {
    val qualifyAt: Int get() = Rules.qualifyAt(goal)

    fun toJson(): JSONObject = JSONObject()
        .put("v", SCHEMA_VERSION)
        .put("day", day.toString())
        .put("zone", zone)
        .put("steps", steps)
        .put("distance", distance)
        .put("goal", goal)
        .put("qualifyAt", qualifyAt)
        .put("streakBeforeToday", streakBeforeToday)
        .put("journeyStepsBeforeToday", journeyStepsBeforeToday)
        .put("journeyLength", journeyLength)
        .put("nextStopAt", nextStopAt ?: JSONObject.NULL)
        .put("nextStopName", nextStopName ?: JSONObject.NULL)
        .put("baraPose", baraPose)
        .put("updatedAt", UtcTimestamp.format(updatedAt))
        .put("streakOn", streakOn)

    companion object {
        const val SCHEMA_VERSION = 1
        const val PREFS = "HomeWidgetPreferences"
        const val KEY = "bara.widgetSnapshot"

        /** Throws [SnapshotException] with the bara_domain codes. */
        fun parse(text: String): WidgetSnapshot {
            val json = try {
                JSONObject(text)
            } catch (e: Exception) {
                throw SnapshotException("invalid_json")
            }
            return fromJson(json)
        }

        /** Same check order as bara_domain's `fromJson`. */
        fun fromJson(json: JSONObject): WidgetSnapshot {
            if (intOrNull(json.opt("v")) != SCHEMA_VERSION) throw SnapshotException("unsupported_version")

            fun int(key: String): Int = intOrNull(json.opt(key)) ?: throw SnapshotException("invalid_field:$key")
            fun string(key: String): String = json.opt(key) as? String ?: throw SnapshotException("invalid_field:$key")
            fun optionalInt(key: String): Int? {
                val v = json.opt(key)
                if (v == null || v == JSONObject.NULL) return null
                return intOrNull(v) ?: throw SnapshotException("invalid_field:$key")
            }
            fun optionalString(key: String): String? {
                val v = json.opt(key)
                if (v == null || v == JSONObject.NULL) return null
                return v as? String ?: throw SnapshotException("invalid_field:$key")
            }

            val goal = int("goal")
            if (goal < 1) throw SnapshotException("invalid_field:goal")
            if (int("qualifyAt") != Rules.qualifyAt(goal)) throw SnapshotException("invalid_field:qualifyAt")
            val day = parseDay(string("day")) ?: throw SnapshotException("invalid_field:day")
            val zone = string("zone")
            val steps = int("steps")
            val distance = (json.opt("distance") as? Number)?.toDouble()
                ?: throw SnapshotException("invalid_field:distance")
            val streak = int("streakBeforeToday")
            val journey = int("journeyStepsBeforeToday")
            val journeyLength = int("journeyLength")
            val nextStopAt = optionalInt("nextStopAt")
            val nextStopName = optionalString("nextStopName")
            val pose = string("baraPose")
            val updatedAt = UtcTimestamp.parse(string("updatedAt")) ?: throw SnapshotException("invalid_field:updatedAt")
            // Absent = true (snapshots written before the holdout); present must be a bool.
            val streakOn = if (!json.has("streakOn")) true else {
                json.opt("streakOn") as? Boolean ?: throw SnapshotException("invalid_field:streakOn")
            }
            return WidgetSnapshot(
                day, zone, steps, distance, goal, streak, journey, journeyLength,
                nextStopAt, nextStopName, pose, updatedAt, streakOn,
            )
        }

        /** Whole JSON numbers only (no decimals, no booleans, no strings). */
        internal fun intOrNull(v: Any?): Int? = when (v) {
            is Int -> v
            is Long -> if (v in Int.MIN_VALUE..Int.MAX_VALUE) v.toInt() else null
            is BigInteger -> if (v.bitLength() < 32) v.toInt() else null
            else -> null
        }

        private val ISO_DAY = Regex("""^\d{4}-\d{2}-\d{2}$""")

        fun parseDay(s: String): LocalDate? {
            if (!ISO_DAY.matches(s)) return null
            return try {
                LocalDate.parse(s, DateTimeFormatter.ISO_LOCAL_DATE)
            } catch (e: DateTimeParseException) {
                null
            }
        }
    }
}

/** `YYYY-MM-DDTHH:MM:SSZ` timestamps (whole seconds, UTC). */
object UtcTimestamp {
    private val PATTERN =
        Regex("""^(\d{4}-\d{2}-\d{2})[T ](\d{2}):(\d{2}):(\d{2})(\.\d+)?(Z|[+-]\d{2}:?\d{2})$""")

    /** A time without a zone is rejected (Dart's `isUtc` check); fractions are dropped. */
    fun parse(s: String): Instant? {
        val m = PATTERN.matchEntire(s) ?: return null
        val day = WidgetSnapshot.parseDay(m.groupValues[1]) ?: return null
        val h = m.groupValues[2].toInt()
        val mi = m.groupValues[3].toInt()
        val sec = m.groupValues[4].toInt()
        if (h > 23 || mi > 59 || sec > 59) return null
        val zone = m.groupValues[6]
        val offsetSeconds = if (zone == "Z") 0 else {
            val digits = zone.substring(1).replace(":", "")
            val oh = digits.substring(0, 2).toInt()
            val om = digits.substring(2, 4).toInt()
            if (oh > 23 || om > 59) return null
            (if (zone[0] == '-') -1 else 1) * (oh * 3600 + om * 60)
        }
        val epoch = day.toEpochDay() * 86_400 + h * 3600 + mi * 60 + sec - offsetSeconds
        return Instant.ofEpochSecond(epoch)
    }

    fun format(i: Instant): String =
        DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss'Z'").withZone(ZoneOffset.UTC).format(i)
}

object Rules {
    /** `ceil(goal / 2)`. */
    fun qualifyAt(goal: Int): Int = (goal + 1) / 2

    /** `streakBeforeToday + (steps >= qualifyAt ? 1 : 0)`. */
    fun streakIncludingToday(s: WidgetSnapshot): Int = s.streakBeforeToday + if (s.steps >= s.qualifyAt) 1 else 0

    /** `min(journeyStepsBeforeToday + steps, journeyLength)`. */
    fun journeyProgress(s: WidgetSnapshot): Int {
        val total = s.journeyStepsBeforeToday + s.steps
        return if (total < s.journeyLength) total else s.journeyLength
    }

    fun goalFraction(s: WidgetSnapshot): Double =
        if (s.goal <= 0) 0.0 else (s.steps.toDouble() / s.goal).coerceIn(0.0, 1.0)

    fun journeyFraction(s: WidgetSnapshot): Double =
        if (s.journeyLength <= 0) 0.0 else (journeyProgress(s).toDouble() / s.journeyLength).coerceIn(0.0, 1.0)

    /** See the Swift `Rules.rolledOver`: a fresh day as bara_health's writers roll it. */
    fun rolledOver(s: WidgetSnapshot, today: LocalDate): WidgetSnapshot {
        if (!today.isAfter(s.day)) return s
        return s.copy(
            day = today,
            steps = 0,
            distance = 0.0,
            streakBeforeToday = s.streakBeforeToday + if (s.steps >= s.qualifyAt) 1 else 0,
            journeyStepsBeforeToday = s.journeyStepsBeforeToday + if (s.journeyLength > 0) s.steps else 0,
            baraPose = BaraPose.RESTING.key,
        )
    }
}

/** First write, new day, >= 50 steps, crossing half-goal / goal / a stop, or a pose change. */
object ReloadPolicy {
    const val DEFAULT_STEP_DELTA = 50

    fun shouldReload(previous: WidgetSnapshot?, next: WidgetSnapshot, stepDelta: Int = DEFAULT_STEP_DELTA): Boolean {
        if (previous == null) return true
        if (previous.day != next.day) return true
        val before = previous.steps
        val after = next.steps
        if (abs(after - before) >= stepDelta) return true
        fun crossed(t: Int) = (before < t) != (after < t)
        if (crossed(next.qualifyAt) || crossed(next.goal)) return true
        next.nextStopAt?.let { stop ->
            val was = previous.journeyStepsBeforeToday + before
            val now = next.journeyStepsBeforeToday + after
            if ((was < stop) != (now < stop)) return true
        }
        if (previous.streakOn != next.streakOn) return true
        return previous.baraPose != next.baraPose
    }
}

/** Number formatting shared with iOS (no platform formatters). */
data class NumberStyle(val grouping: String = ",", val decimal: String = ".") {
    fun steps(n: Int): String {
        val digits = abs(n.toLong()).toString()
        val out = StringBuilder()
        digits.forEachIndexed { i, ch ->
            if (i > 0 && (digits.length - i) % 3 == 0) out.append(grouping)
            out.append(ch)
        }
        return if (n < 0) "-$out" else out.toString()
    }

    /** `4380` -> `4.4k` (half-up to 100 steps, `.0` dropped). */
    fun shortSteps(n: Int): String {
        if (n < 1000) return steps(max(n, 0))
        val tenths = (n + 50) / 100
        val whole = tenths / 10
        val frac = tenths % 10
        return if (frac == 0) "${whole}k" else "$whole$decimal${frac}k"
    }

    fun kilometres(metres: Double): String {
        val hundredths = (max(metres, 0.0) / 10).roundToLong()
        return "${hundredths / 100}$decimal${(hundredths % 100).toString().padStart(2, '0')}"
    }

    companion object {
        fun of(locale: Locale): NumberStyle {
            val s = java.text.DecimalFormatSymbols.getInstance(locale)
            return NumberStyle(s.groupingSeparator.toString(), s.decimalSeparator.toString())
        }
    }
}

sealed class StopLine {
    data class Ahead(val name: String?, val stepsLeft: Int) : StopLine()
    data class Reached(val name: String?) : StopLine()
    object JourneyComplete : StopLine()
    object NoJourney : StopLine()

    val isReached: Boolean get() = this is Reached

    fun text(f: NumberStyle = NumberStyle()): String = when (this) {
        is Ahead -> "${name ?: "Next stop"} in ${f.steps(stepsLeft)}"
        is Reached -> name?.let { "You reached $it" } ?: "You reached a stop"
        JourneyComplete -> "Journey complete"
        NoJourney -> "Pick your next journey"
    }

    fun cardTitle(): String = when (this) {
        is Ahead -> name?.let { "Next stop: $it" } ?: "Next stop"
        is Reached -> name?.let { "Postcard from $it" } ?: "A postcard is waiting"
        JourneyComplete -> "Journey complete"
        NoJourney -> "Pick your next journey"
    }

    fun cardSubtitle(f: NumberStyle = NumberStyle()): String = when (this) {
        is Ahead -> {
            val minutes = (stepsLeft / 100.0).roundToInt()
            "${f.steps(stepsLeft)} steps, about $minutes ${if (minutes == 1) "minute" else "minutes"}"
        }
        is Reached -> "Open BaraSteps to collect it"
        JourneyComplete -> "Pick the next one in BaraSteps"
        NoJourney -> "Open BaraSteps to choose one"
    }

    companion object {
        fun of(s: WidgetSnapshot): StopLine {
            val progress = Rules.journeyProgress(s)
            val stop = s.nextStopAt
            return when {
                s.journeyLength <= 0 -> NoJourney
                stop != null && stop <= s.journeyLength && progress >= stop -> Reached(s.nextStopName)
                stop != null && stop <= s.journeyLength -> Ahead(s.nextStopName, stop - progress)
                progress >= s.journeyLength -> JourneyComplete
                else -> Ahead(null, s.journeyLength - progress)
            }
        }
    }
}

/** The six poses with art (`R.drawable.bara_<key>`). */
enum class BaraPose(val key: String) {
    WAKING("waking"), WALKING("walking"), GOAL("goal"), SLEEPING("sleeping"), RESTING("resting"),
    ENCOURAGING("encouraging");

    companion object {
        fun fromKey(key: String): BaraPose = when (key.lowercase(Locale.ROOT).replace("_", "")) {
            "waking", "morning", "stretching" -> WAKING
            "walking", "running", "exploring", "walk" -> WALKING
            "goal", "goalreached", "celebrating" -> GOAL
            "sleeping", "night", "sleepy" -> SLEEPING
            "encouraging", "thinking" -> ENCOURAGING
            else -> RESTING
        }
    }
}

enum class DayPhase(val startMinutes: Int) {
    MORNING(7 * 60 + 30), MIDDAY(12 * 60), GOLDEN(17 * 60), NIGHT(21 * 60 + 30);

    companion object {
        fun at(instant: Instant, zone: ZoneId): DayPhase {
            val t = instant.atZone(zone).toLocalTime()
            val m = t.hour * 60 + t.minute
            return when {
                m >= NIGHT.startMinutes || m < MORNING.startMinutes -> NIGHT
                m >= GOLDEN.startMinutes -> GOLDEN
                m >= MIDDAY.startMinutes -> MIDDAY
                else -> MORNING
            }
        }
    }
}

enum class SceneLight { MORNING, MIDDAY, GOLDEN, NIGHT }

object Appearance {
    fun pose(s: WidgetSnapshot, phase: DayPhase): BaraPose {
        val written = BaraPose.fromKey(s.baraPose)
        if (written == BaraPose.WALKING) return BaraPose.WALKING
        if (phase == DayPhase.NIGHT) return BaraPose.SLEEPING
        if (s.steps >= s.goal) return BaraPose.GOAL
        if (phase == DayPhase.MORNING) return BaraPose.WAKING
        return when (written) {
            BaraPose.WAKING, BaraPose.SLEEPING, BaraPose.GOAL -> BaraPose.RESTING
            else -> written
        }
    }

    fun light(s: WidgetSnapshot, phase: DayPhase): SceneLight = when {
        phase == DayPhase.NIGHT -> SceneLight.NIGHT
        s.steps >= s.goal -> SceneLight.GOLDEN
        phase == DayPhase.MORNING -> SceneLight.MORNING
        phase == DayPhase.MIDDAY -> SceneLight.MIDDAY
        else -> SceneLight.GOLDEN
    }
}

/** Everything a widget draws, computed from the snapshot (Swift `WidgetModel`). */
data class WidgetModel(
    val connected: Boolean,
    val day: LocalDate,
    val steps: Int,
    val goal: Int,
    val qualifyAt: Int,
    val streak: Int,
    /** False in the holdout's control arm: no streak chip, no streak in the label. */
    val streakOn: Boolean,
    val goalFraction: Double,
    val journeyFraction: Double,
    val hasJourney: Boolean,
    val stopLine: StopLine,
    /** Where the next stop sits on the trail (0..1), or null. */
    val stopMark: Double?,
    val pose: BaraPose,
    val light: SceneLight,
    val phase: DayPhase,
    val staleLabel: String?,
) {
    val qualifies: Boolean get() = steps >= qualifyAt
    val stepsToKeepStreak: Int get() = max(qualifyAt - steps, 0)
    val goalPercent: Int
        get() {
            if (goal <= 0) return 0
            val p = (steps * 100.0 / goal).roundToInt()
            return if (steps < goal) min(p, 99) else p
        }

    companion object {
        val STALE_AFTER: Duration = Duration.ofHours(2)

        fun make(
            snapshot: WidgetSnapshot?,
            now: Instant,
            zone: ZoneId,
            locale: Locale = Locale.getDefault(),
            is24Hour: Boolean = true,
        ): WidgetModel {
            val phase = DayPhase.at(now, zone)
            val today = now.atZone(zone).toLocalDate()
            if (snapshot == null) {
                return WidgetModel(
                    connected = false, day = today, steps = 0, goal = 0, qualifyAt = 0, streak = 0,
                    streakOn = false,
                    goalFraction = 0.0, journeyFraction = 0.0, hasJourney = false, stopLine = StopLine.NoJourney,
                    stopMark = null,
                    pose = if (phase == DayPhase.NIGHT) BaraPose.SLEEPING else BaraPose.ENCOURAGING,
                    light = when (phase) {
                        DayPhase.NIGHT -> SceneLight.NIGHT
                        DayPhase.MORNING -> SceneLight.MORNING
                        else -> SceneLight.MIDDAY
                    },
                    phase = phase, staleLabel = null,
                )
            }
            val s = Rules.rolledOver(snapshot, today)
            val rolled = s.day != snapshot.day
            val gapDays = java.time.temporal.ChronoUnit.DAYS.between(snapshot.day, today)
            val stale = if (rolled) gapDays >= 2 else Duration.between(snapshot.updatedAt, now) > STALE_AFTER
            val stopLine = StopLine.of(s)
            val stop = s.nextStopAt
            return WidgetModel(
                connected = true,
                day = s.day,
                steps = s.steps,
                goal = s.goal,
                qualifyAt = s.qualifyAt,
                streak = Rules.streakIncludingToday(s),
                streakOn = s.streakOn,
                goalFraction = Rules.goalFraction(s),
                journeyFraction = Rules.journeyFraction(s),
                hasJourney = s.journeyLength > 0,
                stopLine = stopLine,
                stopMark = if (s.journeyLength > 0 && stop != null && !stopLine.isReached) {
                    (stop.toDouble() / s.journeyLength).coerceIn(0.0, 1.0)
                } else null,
                pose = Appearance.pose(s, phase),
                light = Appearance.light(s, phase),
                phase = phase,
                staleLabel = if (stale) updatedLabel(snapshot.updatedAt, now, zone, locale, is24Hour) else null,
            )
        }

        /** "Updated 9:12" (same day) or "Updated 25 Nov". */
        fun updatedLabel(updatedAt: Instant, now: Instant, zone: ZoneId, locale: Locale, is24Hour: Boolean): String {
            val sameDay = updatedAt.atZone(zone).toLocalDate() == now.atZone(zone).toLocalDate()
            val pattern = when {
                !sameDay -> "d MMM"
                is24Hour -> "HH:mm"
                else -> "h:mm a"
            }
            return "Updated " + DateTimeFormatter.ofPattern(pattern, locale).withZone(zone).format(updatedAt)
        }
    }
}

/** Widget copy and the TalkBack label (W5). */
class WidgetCopy(val numbers: NumberStyle = NumberStyle(), val healthName: String = "Health Connect") {
    val notConnectedTitle: String get() = "Tap to connect $healthName"

    fun steps(m: WidgetModel) = numbers.steps(m.steps)
    fun smallCaption(m: WidgetModel) = m.staleLabel ?: "of ${numbers.steps(m.goal)}"
    fun wideCaption(m: WidgetModel) = m.staleLabel ?: "of ${numbers.steps(m.goal)} steps today"
    fun stopLine(m: WidgetModel) = m.stopLine.text(numbers)

    /**
     * "BaraSteps. 4,380 of 8,000 steps today. 13-day streak. Lantern Bath in 3,520."
     * Without the streak (holdout control arm): "BaraSteps. 4,380 of 8,000 steps today. Lantern Bath in 3,520."
     */
    fun homeLabel(m: WidgetModel): String {
        if (!m.connected) return "BaraSteps. $notConnectedTitle."
        val parts = mutableListOf("BaraSteps", "${numbers.steps(m.steps)} of ${numbers.steps(m.goal)} steps today")
        var streak = if (m.streakOn && m.streak > 0) "${m.streak}-day streak" else ""
        if (m.streakOn && !m.qualifies) {
            // Neutral progress, never streak-loss pressure (same as iOS).
            val n = numbers.steps(m.stepsToKeepStreak)
            val keep = if (m.streak > 0) "$n steps to today’s walk" else "$n more steps starts a streak"
            streak = if (streak.isEmpty()) keep else "$streak, $keep"
        }
        parts += streak
        parts += m.stopLine.text(numbers)
        m.staleLabel?.let { parts += it }
        return parts.filter { it.isNotEmpty() }.joinToString(". ") + "."
    }
}

/** The 4x3 widget's week. Side-car JSON `bara.widgetWeek` written by the app. */
data class WidgetWeek(val weekStart: LocalDate, val steps: List<Int>) {
    companion object {
        const val KEY = "bara.widgetWeek"

        fun parse(text: String?): WidgetWeek? {
            if (text == null) return null
            return try {
                val j = JSONObject(text)
                if (WidgetSnapshot.intOrNull(j.opt("v")) != 1) return null
                val start = WidgetSnapshot.parseDay(j.getString("weekStart")) ?: return null
                if (start.dayOfWeek != java.time.DayOfWeek.MONDAY) return null
                val arr: JSONArray = j.getJSONArray("steps")
                if (arr.length() != 7) return null
                WidgetWeek(start, (0 until 7).map { WidgetSnapshot.intOrNull(arr.get(it)) ?: return null })
            } catch (e: Exception) {
                null
            }
        }
    }
}

data class WeekBar(val label: String, val fraction: Double, val kind: Kind) {
    enum class Kind { PAST, PAST_GOAL, TODAY, FUTURE }
}

object WeekStrip {
    const val MIN_FRACTION = 0.06
    private val LETTERS = listOf("M", "T", "W", "T", "F", "S", "S")

    fun bars(week: WidgetWeek?, today: LocalDate, todaySteps: Int, goal: Int): List<WeekBar> {
        val monday = today.minusDays((today.dayOfWeek.value - 1).toLong())
        val scale = max(goal * 1.25, 1.0)
        val sameWeek = week?.weekStart == monday
        return (0 until 7).map { i ->
            val day = monday.plusDays(i.toLong())
            val isToday = day == today
            val future = day.isAfter(today)
            val value = when {
                isToday -> todaySteps
                sameWeek && !future -> week!!.steps[i]
                else -> 0
            }
            val kind = when {
                isToday -> WeekBar.Kind.TODAY
                future -> WeekBar.Kind.FUTURE
                value >= goal -> WeekBar.Kind.PAST_GOAL
                else -> WeekBar.Kind.PAST
            }
            val fraction = if (future) MIN_FRACTION else max(min(value / scale, 1.0), MIN_FRACTION)
            WeekBar(LETTERS[i], fraction, kind)
        }
    }

    fun goalDaysLine(week: WidgetWeek?, today: LocalDate, todaySteps: Int, goal: Int): String {
        val monday = today.minusDays((today.dayOfWeek.value - 1).toLong())
        var count = if (todaySteps >= goal) 1 else 0
        if (week != null && week.weekStart == monday) {
            for (i in 0 until 7) if (monday.plusDays(i.toLong()).isBefore(today) && week.steps[i] >= goal) count++
        }
        return "$count goal ${if (count == 1) "day" else "days"}"
    }
}

/** Port of bara_domain `computeJourneyProgress`, checked against test_vectors/journey.json. */
object JourneyLite {
    data class Waypoint(val id: String, val at: Int, val name: String)
    data class Progress(
        val rawSteps: Int,
        val progress: Int,
        val completed: Boolean,
        val reached: List<String>,
        val nextStop: Waypoint?,
        val stepsToNextStop: Int,
    )

    fun progress(length: Int, waypoints: List<Waypoint>, startDay: LocalDate, today: LocalDate, steps: Map<LocalDate, Int>): Progress {
        var raw = 0
        for ((day, n) in steps) if (!day.isBefore(startDay) && !day.isAfter(today)) raw += n
        val progress = if (raw < length) raw else length
        val sorted = waypoints.sortedWith(compareBy<Waypoint> { it.at }.thenBy { it.id })
        val reached = sorted.filter { it.at <= progress }
        val next = sorted.drop(reached.size).firstOrNull()
        return Progress(raw, progress, progress >= length, reached.map { it.id }, next, next?.let { it.at - progress } ?: 0)
    }
}
