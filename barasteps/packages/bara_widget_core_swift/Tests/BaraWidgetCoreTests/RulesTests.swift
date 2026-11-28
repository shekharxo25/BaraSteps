import Foundation
import XCTest

@testable import BaraWidgetCore

/// The design's midday example (Widget.dc.html entry 1): 4,380 of 8,000,
/// streak 12 before today, journey 12,100 of 25,000, next stop Lantern Bath.
func midday(
  steps: Int = 4380, pose: String = "walking", updatedAt: String = "2026-11-27T12:30:00Z",
  day: String = "2026-11-27"
) -> WidgetSnapshot {
  WidgetSnapshot(
    day: CalendarDay(iso: day)!, zone: "Europe/London", steps: steps, distance: 3100, goal: 8000,
    streakBeforeToday: 12, journeyStepsBeforeToday: 12100, journeyLength: 25000,
    nextStopAt: 20000, nextStopName: "Lantern Bath", baraPose: pose,
    updatedAt: UTCTimestamp.parse(updatedAt)!)
}

let london: Calendar = {
  var c = Calendar(identifier: .gregorian)
  c.timeZone = TimeZone(identifier: "Europe/London")!
  return c
}()

func at(_ iso: String) -> Date { UTCTimestamp.parse(iso)! }

final class RulesTests: XCTestCase {
  let f = NumberStyle()

  func testQualifyAtRoundsUp() {
    XCTAssertEqual(Rules.qualifyAt(goal: 8000), 4000)
    XCTAssertEqual(Rules.qualifyAt(goal: 7001), 3501)
    XCTAssertEqual(Rules.qualifyAt(goal: 1), 1)
  }

  func testStepFormatting() {
    XCTAssertEqual(f.steps(0), "0")
    XCTAssertEqual(f.steps(999), "999")
    XCTAssertEqual(f.steps(4380), "4,380")
    XCTAssertEqual(f.steps(1_234_567), "1,234,567")
    XCTAssertEqual(NumberStyle(groupingSeparator: ".", decimalSeparator: ",").steps(4380), "4.380")
  }

  func testShortSteps() {
    XCTAssertEqual(f.shortSteps(0), "0")
    XCTAssertEqual(f.shortSteps(999), "999")
    XCTAssertEqual(f.shortSteps(1000), "1k")
    XCTAssertEqual(f.shortSteps(4380), "4.4k")
    XCTAssertEqual(f.shortSteps(6420), "6.4k")
    XCTAssertEqual(f.shortSteps(8640), "8.6k")
    XCTAssertEqual(f.shortSteps(9950), "10k")
    XCTAssertEqual(f.shortSteps(12000), "12k")
    XCTAssertEqual(f.shortSteps(12345), "12.3k")
    XCTAssertEqual(NumberStyle(groupingSeparator: ".", decimalSeparator: ",").shortSteps(4380), "4,4k")
  }

  func testKilometres() {
    XCTAssertEqual(f.kilometres(1490), "1.49")
    XCTAssertEqual(f.kilometres(1494.9), "1.49")
    XCTAssertEqual(f.kilometres(1495), "1.50")
    XCTAssertEqual(f.kilometres(0), "0.00")
    XCTAssertEqual(f.kilometres(12_000), "12.00")
  }

  func testSpokenDuration() {
    XCTAssertEqual(SpokenText.duration(seconds: 1124), "18 minutes 44 seconds")
    XCTAssertEqual(SpokenText.duration(seconds: 61), "1 minute 1 second")
    XCTAssertEqual(SpokenText.duration(seconds: 9), "9 seconds")
    XCTAssertEqual(SpokenText.duration(seconds: 3600), "1 hour 0 minutes 0 seconds")
  }

  func testStopLine() {
    XCTAssertEqual(StopLine(midday()).text(f), "Lantern Bath in 3,520")
    XCTAssertEqual(StopLine(midday(steps: 8120)).text(f), "You reached Lantern Bath")
    var done = midday(steps: 13000)
    done.nextStopAt = nil
    done.nextStopName = nil
    XCTAssertEqual(StopLine(done).text(f), "Journey complete")
    var none = midday()
    none.journeyLength = 0
    XCTAssertEqual(StopLine(none), .noJourney)
    var noStopLeft = midday()
    noStopLeft.nextStopAt = nil
    XCTAssertEqual(StopLine(noStopLeft).text(f), "Next stop in 8,520")
    XCTAssertEqual(StopLine(midday()).cardTitle(), "Next stop: Lantern Bath")
    XCTAssertEqual(StopLine(midday()).cardSubtitle(f), "3,520 steps, about 35 minutes")
    XCTAssertEqual(StopLine(midday(steps: 8120)).cardTitle(), "Postcard from Lantern Bath")
  }

  func testReloadThresholds() {
    let base = midday(steps: 1000)
    XCTAssertTrue(ReloadPolicy.shouldReload(previous: nil, next: base))
    XCTAssertFalse(ReloadPolicy.shouldReload(previous: base, next: midday(steps: 1049)))
    XCTAssertTrue(ReloadPolicy.shouldReload(previous: base, next: midday(steps: 1050)))
    // Crossing the half-goal (4,000) or the goal (8,000) by a few steps.
    XCTAssertTrue(ReloadPolicy.shouldReload(previous: midday(steps: 3990), next: midday(steps: 4000)))
    XCTAssertTrue(ReloadPolicy.shouldReload(previous: midday(steps: 7990), next: midday(steps: 8001)))
    // Crossing the stop at 20,000 journey steps (12,100 before today).
    XCTAssertTrue(ReloadPolicy.shouldReload(previous: midday(steps: 7880), next: midday(steps: 7900)))
    XCTAssertFalse(ReloadPolicy.shouldReload(previous: midday(steps: 7850), next: midday(steps: 7870)))
    // A new day or a pose change.
    XCTAssertTrue(ReloadPolicy.shouldReload(previous: base, next: midday(steps: 1000, day: "2026-11-28")))
    XCTAssertTrue(ReloadPolicy.shouldReload(previous: base, next: midday(steps: 1000, pose: "resting")))
    // The streak switched off (or back on) by the holdout.
    var off = base
    off.streakOn = false
    XCTAssertTrue(ReloadPolicy.shouldReload(previous: base, next: off))
  }

  func testRolloverToTheNextDay() {
    let s = midday(steps: 9000)
    let next = Rules.rolledOver(s, to: CalendarDay(iso: "2026-11-28")!)
    XCTAssertEqual(next.steps, 0)
    XCTAssertEqual(next.distance, 0)
    XCTAssertEqual(next.streakBeforeToday, 13)  // yesterday qualified
    XCTAssertEqual(next.journeyStepsBeforeToday, 21100)
    XCTAssertEqual(Rules.streakIncludingToday(next), 13)
    // A day that didn't qualify leaves the streak for the app (cozy days).
    XCTAssertEqual(Rules.rolledOver(midday(steps: 100), to: CalendarDay(iso: "2026-11-28")!).streakBeforeToday, 12)
    // Same day or an earlier day: unchanged.
    XCTAssertEqual(Rules.rolledOver(s, to: s.day), s)
    XCTAssertEqual(Rules.rolledOver(s, to: CalendarDay(iso: "2026-11-26")!), s)
    // No journey: journey steps stay put.
    var noJourney = s
    noJourney.journeyLength = 0
    noJourney.journeyStepsBeforeToday = 0
    XCTAssertEqual(Rules.rolledOver(noJourney, to: CalendarDay(iso: "2026-11-28")!).journeyStepsBeforeToday, 0)
    // The holdout flag carries over.
    var off = s
    off.streakOn = false
    XCTAssertFalse(Rules.rolledOver(off, to: CalendarDay(iso: "2026-11-28")!).streakOn)
    XCTAssertTrue(Rules.rolledOver(s, to: CalendarDay(iso: "2026-11-28")!).streakOn)
  }

  func testCalendarDay() {
    XCTAssertNil(CalendarDay(iso: "2026-02-30"))
    XCTAssertNil(CalendarDay(iso: "2026-2-03"))
    XCTAssertNotNil(CalendarDay(iso: "2028-02-29"))
    XCTAssertNil(CalendarDay(iso: "2100-02-29"))
    let d = CalendarDay(iso: "2026-11-27")!  // a Friday
    XCTAssertEqual(d.weekdayIndex, 4)
    XCTAssertEqual(d.weekStart.iso, "2026-11-23")
    XCTAssertEqual(d.adding(days: 5).iso, "2026-12-02")
    XCTAssertEqual(CalendarDay(epochDay: d.epochDay), d)
    XCTAssertEqual(CalendarDay(iso: "1970-01-01")!.epochDay, 0)
  }

  func testTimestamps() {
    XCTAssertEqual(UTCTimestamp.format(at("2026-11-26T14:03:00Z")), "2026-11-26T14:03:00Z")
    XCTAssertEqual(at("2026-11-26T14:03:00.999Z"), at("2026-11-26T14:03:00Z"))
    XCTAssertEqual(at("2026-11-26T15:03:00+01:00"), at("2026-11-26T14:03:00Z"))
    XCTAssertNil(UTCTimestamp.parse("2026-11-26T14:03:00"))
    XCTAssertNil(UTCTimestamp.parse("yesterday"))
  }
}
