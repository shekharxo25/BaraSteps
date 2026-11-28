package com.barasteps.barasteps.widget

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.util.Locale

/** Same cases as the Swift package's RulesTests/ModelTests, so both ports agree. */
class RulesTest {
    private val f = NumberStyle()
    private val london = ZoneId.of("Europe/London")
    private val copy = WidgetCopy(f)

    private fun midday(
        steps: Int = 4380,
        pose: String = "walking",
        updatedAt: String = "2026-11-27T12:30:00Z",
        day: String = "2026-11-27",
    ) = WidgetSnapshot(
        day = LocalDate.parse(day), zone = "Europe/London", steps = steps, distance = 3100.0, goal = 8000,
        streakBeforeToday = 12, journeyStepsBeforeToday = 12100, journeyLength = 25000,
        nextStopAt = 20000, nextStopName = "Lantern Bath", baraPose = pose,
        updatedAt = UtcTimestamp.parse(updatedAt)!!,
    )

    private fun at(s: String): Instant = UtcTimestamp.parse(s)!!
    private fun model(s: WidgetSnapshot?, at: String) = WidgetModel.make(s, at(at), london, Locale.UK, true)

    @Test
    fun formatting() {
        assertEquals("4,380", f.steps(4380))
        assertEquals("1,234,567", f.steps(1_234_567))
        assertEquals("999", f.shortSteps(999))
        assertEquals("1k", f.shortSteps(1000))
        assertEquals("4.4k", f.shortSteps(4380))
        assertEquals("6.4k", f.shortSteps(6420))
        assertEquals("10k", f.shortSteps(9950))
        assertEquals("12.3k", f.shortSteps(12345))
        assertEquals("1.49", f.kilometres(1490.0))
        assertEquals("1.50", f.kilometres(1495.0))
        assertEquals("4.380", NumberStyle(".", ",").steps(4380))
    }

    @Test
    fun stopLine() {
        assertEquals("Lantern Bath in 3,520", StopLine.of(midday()).text(f))
        assertEquals("You reached Lantern Bath", StopLine.of(midday(steps = 8120)).text(f))
        assertEquals("Journey complete", StopLine.of(midday(steps = 13000).copy(nextStopAt = null, nextStopName = null)).text(f))
        assertEquals(StopLine.NoJourney, StopLine.of(midday().copy(journeyLength = 0)))
        assertEquals("Next stop in 8,520", StopLine.of(midday().copy(nextStopAt = null)).text(f))
        assertEquals("3,520 steps, about 35 minutes", StopLine.of(midday()).cardSubtitle(f))
    }

    @Test
    fun reloadThresholds() {
        val base = midday(steps = 1000)
        assertTrue(ReloadPolicy.shouldReload(null, base))
        assertFalse(ReloadPolicy.shouldReload(base, midday(steps = 1049)))
        assertTrue(ReloadPolicy.shouldReload(base, midday(steps = 1050)))
        assertTrue(ReloadPolicy.shouldReload(midday(steps = 3990), midday(steps = 4000)))
        assertTrue(ReloadPolicy.shouldReload(midday(steps = 7990), midday(steps = 8001)))
        assertTrue(ReloadPolicy.shouldReload(midday(steps = 7880), midday(steps = 7900)))
        assertFalse(ReloadPolicy.shouldReload(midday(steps = 7850), midday(steps = 7870)))
        assertTrue(ReloadPolicy.shouldReload(base, midday(steps = 1000, day = "2026-11-28")))
        assertTrue(ReloadPolicy.shouldReload(base, midday(steps = 1000, pose = "resting")))
    }

    @Test
    fun rollover() {
        val next = Rules.rolledOver(midday(steps = 9000), LocalDate.parse("2026-11-28"))
        assertEquals(0, next.steps)
        assertEquals(13, next.streakBeforeToday)
        assertEquals(21100, next.journeyStepsBeforeToday)
        assertEquals(12, Rules.rolledOver(midday(steps = 100), LocalDate.parse("2026-11-28")).streakBeforeToday)
        assertEquals(midday(), Rules.rolledOver(midday(), LocalDate.parse("2026-11-26")))
    }

    @Test
    fun phases() {
        assertEquals(DayPhase.NIGHT, DayPhase.at(at("2026-11-27T07:29:00Z"), london))
        assertEquals(DayPhase.MORNING, DayPhase.at(at("2026-11-27T07:30:00Z"), london))
        assertEquals(DayPhase.MIDDAY, DayPhase.at(at("2026-11-27T12:40:00Z"), london))
        assertEquals(DayPhase.GOLDEN, DayPhase.at(at("2026-11-27T17:10:00Z"), london))
        assertEquals(DayPhase.NIGHT, DayPhase.at(at("2026-11-27T21:30:00Z"), london))
    }

    @Test
    fun theDesignsFourEntries() {
        val morning = model(midday(steps = 1240, pose = "resting", updatedAt = "2026-11-27T07:20:00Z"), "2026-11-27T07:30:00Z")
        assertEquals(BaraPose.WAKING, morning.pose)
        assertEquals(SceneLight.MORNING, morning.light)

        val m = model(midday(), "2026-11-27T12:40:00Z")
        assertEquals(BaraPose.WALKING, m.pose)
        assertEquals(13, m.streak)
        assertEquals("BaraSteps. 4,380 of 8,000 steps today. 13-day streak. Lantern Bath in 3,520.", copy.homeLabel(m))
        assertEquals("of 8,000 steps today", copy.wideCaption(m))
        assertEquals(55, m.goalPercent)
        assertEquals(0.8, m.stopMark!!, 1e-9)

        val goal = model(midday(steps = 8120, pose = "goal_reached", updatedAt = "2026-11-27T17:05:00Z"), "2026-11-27T17:10:00Z")
        assertEquals(BaraPose.GOAL, goal.pose)
        assertEquals(SceneLight.GOLDEN, goal.light)
        assertNull(goal.stopMark)

        val night = model(midday(steps = 8640, pose = "goalReached", updatedAt = "2026-11-27T21:00:00Z"), "2026-11-27T21:30:00Z")
        assertEquals(BaraPose.SLEEPING, night.pose)
        assertEquals(SceneLight.NIGHT, night.light)
    }

    @Test
    fun states() {
        val none = model(null, "2026-11-27T12:40:00Z")
        assertFalse(none.connected)
        assertEquals("BaraSteps. Tap to connect Health Connect.", copy.homeLabel(none))

        val s = midday(updatedAt = "2026-11-27T09:12:00Z")
        assertNull(model(s, "2026-11-27T11:12:00Z").staleLabel)
        assertEquals("Updated 09:12", model(s, "2026-11-27T12:40:00Z").staleLabel)

        val fresh = model(midday(steps = 9000, updatedAt = "2026-11-27T21:00:00Z"), "2026-11-28T00:00:00Z")
        assertEquals(0, fresh.steps)
        assertEquals(13, fresh.streak)
        assertNull(fresh.staleLabel)

        val old = model(midday(updatedAt = "2026-11-25T18:00:00Z", day = "2026-11-25"), "2026-11-27T12:40:00Z")
        assertEquals("Updated 25 Nov", old.staleLabel)

        val noStreak = model(midday(steps = 1000).copy(streakBeforeToday = 0), "2026-11-27T12:40:00Z")
        assertEquals(
            "BaraSteps. 1,000 of 8,000 steps today. 3,000 more steps starts a streak. Lantern Bath in 6,900.",
            copy.homeLabel(noStreak),
        )
        // Before today counts: neutral progress, never streak-loss pressure.
        val open = model(midday(steps = 1000), "2026-11-27T12:40:00Z")
        assertEquals(
            "BaraSteps. 1,000 of 8,000 steps today. 12-day streak, 3,000 steps to today’s walk. Lantern Bath in 6,900.",
            copy.homeLabel(open),
        )
        assertEquals(99, model(midday(steps = 7990), "2026-11-27T12:40:00Z").goalPercent)
    }

    @Test
    fun holdoutControlArmShowsNoStreak() {
        val off = model(midday().copy(streakOn = false), "2026-11-27T12:40:00Z")
        assertFalse(off.streakOn)
        assertEquals("BaraSteps. 4,380 of 8,000 steps today. Lantern Bath in 3,520.", copy.homeLabel(off))
        val offNotQualified = model(midday(steps = 1000).copy(streakOn = false), "2026-11-27T12:40:00Z")
        assertEquals("BaraSteps. 1,000 of 8,000 steps today. Lantern Bath in 6,900.", copy.homeLabel(offNotQualified))
        assertTrue(model(midday(), "2026-11-27T12:40:00Z").streakOn)
        // Rolling over keeps the arm; switching arms redraws the widget.
        assertFalse(Rules.rolledOver(midday().copy(streakOn = false), LocalDate.parse("2026-11-28")).streakOn)
        assertTrue(ReloadPolicy.shouldReload(midday(), midday().copy(streakOn = false)))
    }

    @Test
    fun weekStrip() {
        val today = LocalDate.parse("2026-11-26")
        val week = WidgetWeek(LocalDate.parse("2026-11-23"), listOf(9120, 7400, 8650, 0, 0, 0, 0))
        val bars = WeekStrip.bars(week, today, 4380, 8000)
        assertEquals(listOf("M", "T", "W", "T", "F", "S", "S"), bars.map { it.label })
        assertEquals(
            listOf(WeekBar.Kind.PAST_GOAL, WeekBar.Kind.PAST, WeekBar.Kind.PAST_GOAL, WeekBar.Kind.TODAY, WeekBar.Kind.FUTURE, WeekBar.Kind.FUTURE, WeekBar.Kind.FUTURE),
            bars.map { it.kind },
        )
        assertEquals(0.912, bars[0].fraction, 1e-4)
        assertEquals("2 goal days", WeekStrip.goalDaysLine(week, today, 4380, 8000))
        assertEquals("1 goal day", WeekStrip.goalDaysLine(null, today, 8120, 8000))
        assertEquals(week, WidgetWeek.parse("""{"v":1,"weekStart":"2026-11-23","steps":[9120,7400,8650,0,0,0,0]}"""))
        assertNull(WidgetWeek.parse("""{"v":1,"weekStart":"2026-11-24","steps":[1,2,3,4,5,6,7]}"""))
    }

    @Test
    fun poseKeysFromEveryWriter() {
        assertEquals(BaraPose.GOAL, BaraPose.fromKey("goalReached"))
        assertEquals(BaraPose.GOAL, BaraPose.fromKey("goal_reached"))
        assertEquals(BaraPose.WAKING, BaraPose.fromKey("morning"))
        assertEquals(BaraPose.RESTING, BaraPose.fromKey("something-new"))
    }

    @Test
    fun tokensKeepCaramelOutOfText() {
        // Caramel is a fill only; the generated Ink object must not contain it.
        val inkValues = BaraTokens.Ink::class.java.declaredFields
            .filter { it.type == java.lang.Long.TYPE }
            .map { it.isAccessible = true; it.getLong(null) }
        assertTrue(inkValues.isNotEmpty())
        assertFalse(inkValues.contains(BaraTokens.Brand.caramel))
    }
}
