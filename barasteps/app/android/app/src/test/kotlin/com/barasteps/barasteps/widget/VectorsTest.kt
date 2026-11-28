package com.barasteps.barasteps.widget

import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test
import java.io.File
import java.time.LocalDate

/** The shared test_vectors (bara_domain, SQL, Swift and Kotlin all run them). */
class VectorsTest {
    private val ported = setOf("widget_snapshot", "journey")
    private val notApplicable = setOf(
        "streak", "local_day", "provisional", "rewards", "records",
        // App-side streak features: notifications, the holdout and its retention readout.
        "streak_risk", "streak_nudges", "notification_budget", "experiment", "retention",
        // The holdout's measurements and the notification log behind them.
        "experiment_metrics", "notification_log",
    )

    private val dir: File = File(
        System.getProperty("bara.testVectors") ?: System.getenv("BARA_TEST_VECTORS") ?: "../../../test_vectors",
    )

    private data class VectorFile(val name: String, val suite: String, val cases: List<JSONObject>)

    private fun all(): List<VectorFile> {
        val files = dir.listFiles { f -> f.extension == "json" }?.sortedBy { it.name }.orEmpty()
        return files.map { f ->
            val json = JSONObject(f.readText())
            val cases = json.getJSONArray("cases")
            VectorFile(f.name, json.getString("suite"), (0 until cases.length()).map { cases.getJSONObject(it) })
        }
    }

    @Test
    fun everyVectorFileIsAccountedFor() {
        val files = all()
        assertTrue("no vectors in ${dir.absolutePath}", files.isNotEmpty())
        for (f in files) {
            assertTrue("${f.name}: unknown suite ${f.suite}", f.suite in ported || f.suite in notApplicable)
        }
        for (s in ported) assertTrue("no file for $s", files.any { it.suite == s })
    }

    @Test
    fun widgetSnapshotVectors() {
        var ran = 0
        for (file in all().filter { it.suite == "widget_snapshot" }) {
            for (c in file.cases) {
                val name = "${file.name}: ${c.getString("name")}"
                val input = c.getJSONObject("input").getJSONObject("snapshot")
                val expected = c.getJSONObject("expected")
                ran++
                if (expected.has("error")) {
                    try {
                        WidgetSnapshot.fromJson(input)
                        fail("$name: expected ${expected.getString("error")}")
                    } catch (e: SnapshotException) {
                        assertEquals(name, expected.getString("error"), e.code)
                    }
                    continue
                }
                val s = WidgetSnapshot.fromJson(input)
                assertEquals(name, expected.getInt("streakIncludingToday"), Rules.streakIncludingToday(s))
                assertEquals(name, expected.getInt("journeyProgress"), Rules.journeyProgress(s))
                assertEquals(name, expected.getBoolean("streakOn"), s.streakOn)
                val written = s.toJson()
                assertTrue("$name: toJson must always write streakOn", written.has("streakOn"))
                // Canonical: reading then writing gives the same JSON (only for
                // inputs that carry streakOn; legacy snapshots gain the key).
                if (input.has("streakOn")) {
                    assertTrue("$name: round trip changed the JSON: $written", jsonEqual(input, written))
                }
                assertEquals(name, s, WidgetSnapshot.parse(written.toString()))
            }
        }
        assertTrue(ran > 0)
    }

    @Test
    fun journeyVectors() {
        var ran = 0
        for (file in all().filter { it.suite == "journey" }) {
            for (c in file.cases) {
                val name = "${file.name}: ${c.getString("name")}"
                val input = c.getJSONObject("input")
                val expected = c.getJSONObject("expected")
                if (expected.has("error")) continue // catalog validation, not the widget port
                val journey = input.getJSONObject("journey")
                val wps = journey.getJSONArray("waypoints")
                val waypoints = (0 until wps.length()).map {
                    val w = wps.getJSONObject(it)
                    JourneyLite.Waypoint(w.getString("id"), w.getInt("at"), w.getString("name"))
                }
                val stepsJson = input.optJSONObject("steps") ?: JSONObject()
                val steps = stepsJson.keys().asSequence().associate { LocalDate.parse(it) to stepsJson.getInt(it) }
                val p = JourneyLite.progress(
                    journey.getInt("length"), waypoints,
                    LocalDate.parse(input.getString("startDay")), LocalDate.parse(input.getString("today")), steps,
                )
                ran++
                assertEquals(name, expected.getInt("rawSteps"), p.rawSteps)
                assertEquals(name, expected.getInt("progress"), p.progress)
                assertEquals(name, expected.getBoolean("completed"), p.completed)
                val reached = expected.getJSONArray("reached")
                assertEquals(name, (0 until reached.length()).map { reached.getString(it) }, p.reached)
                assertEquals(name, expected.getInt("stepsToNextStop"), p.stepsToNextStop)
                val next = expected.optJSONObject("nextStop")
                if (next == null) {
                    assertNull(name, p.nextStop)
                } else {
                    assertEquals(name, next.getString("id"), p.nextStop?.id)
                    assertEquals(name, next.getInt("at"), p.nextStop?.at)
                    assertEquals(name, next.getString("name"), p.nextStop?.name)
                }
            }
        }
        assertTrue(ran > 0)
    }

    @Test
    fun badJsonIsNotASnapshot() {
        try {
            WidgetSnapshot.parse("not json")
            fail()
        } catch (e: SnapshotException) {
            assertEquals("invalid_json", e.code)
        }
        assertFalse(WidgetSnapshot.parseDay("2026-02-30") != null)
    }

    /** JSON values compared by meaning (numbers by value: 2900.0 == 2900). */
    private fun jsonEqual(a: Any?, b: Any?): Boolean = when {
        a == null || a == JSONObject.NULL -> b == null || b == JSONObject.NULL
        a is Number && b is Number -> a.toDouble() == b.toDouble()
        a is JSONObject && b is JSONObject -> {
            val keys = a.keys().asSequence().toSet()
            keys == b.keys().asSequence().toSet() && keys.all { jsonEqual(a.opt(it), b.opt(it)) }
        }
        a is JSONArray && b is JSONArray ->
            a.length() == b.length() && (0 until a.length()).all { jsonEqual(a.opt(it), b.opt(it)) }
        else -> a == b
    }
}
