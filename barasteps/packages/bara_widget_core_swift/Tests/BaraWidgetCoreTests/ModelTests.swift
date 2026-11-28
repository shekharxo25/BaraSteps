import Foundation
import XCTest

@testable import BaraWidgetCore

final class ModelTests: XCTestCase {
  let copy = WidgetCopy()
  let en = Locale(identifier: "en_GB")

  func model(_ s: WidgetSnapshot?, _ when: String) -> WidgetModel {
    WidgetModel.make(snapshot: s, at: at(when), calendar: london, locale: en)
  }

  // MARK: Time of day

  func testPhases() {
    XCTAssertEqual(DayPhase.at(at("2026-11-27T07:29:00Z"), calendar: london), .night)
    XCTAssertEqual(DayPhase.at(at("2026-11-27T07:30:00Z"), calendar: london), .morning)
    XCTAssertEqual(DayPhase.at(at("2026-11-27T12:40:00Z"), calendar: london), .midday)
    XCTAssertEqual(DayPhase.at(at("2026-11-27T17:10:00Z"), calendar: london), .golden)
    XCTAssertEqual(DayPhase.at(at("2026-11-27T21:30:00Z"), calendar: london), .night)
    XCTAssertEqual(DayPhase.at(at("2026-11-27T00:00:00Z"), calendar: london), .night)
  }

  func testEntryScheduleCoversTheNextDay() {
    let dates = EntrySchedule.dates(from: at("2026-11-27T12:40:00Z"), calendar: london)
    XCTAssertEqual(
      dates.map(UTCTimestamp.format),
      [
        "2026-11-27T12:40:00Z", "2026-11-27T17:00:00Z", "2026-11-27T21:30:00Z",
        "2026-11-28T00:00:00Z", "2026-11-28T07:30:00Z", "2026-11-28T12:00:00Z",
      ])
  }

  func testEntryScheduleAcrossSpringForward() {
    // New York, 8 March 2026: clocks jump from 02:00 to 03:00.
    var ny = Calendar(identifier: .gregorian)
    ny.timeZone = TimeZone(identifier: "America/New_York")!
    let dates = EntrySchedule.dates(from: at("2026-03-08T06:00:00Z"), calendar: ny)  // 01:00 EST
    XCTAssertEqual(
      dates.map(UTCTimestamp.format),
      [
        "2026-03-08T06:00:00Z", "2026-03-08T11:30:00Z", "2026-03-08T16:00:00Z",
        "2026-03-08T21:00:00Z", "2026-03-09T01:30:00Z", "2026-03-09T04:00:00Z",
      ])
  }

  // MARK: The design's four entries (W1/W2/W3 boards)

  func testMorningEntry() {
    let m = model(midday(steps: 1240, pose: "resting", updatedAt: "2026-11-27T07:20:00Z"), "2026-11-27T07:30:00Z")
    XCTAssertEqual(m.pose, .waking)
    XCTAssertEqual(m.light, .morning)
    XCTAssertEqual(m.streak, 12)
    XCTAssertFalse(m.qualifies)
    // Neutral progress, never streak-loss pressure on the always-on Lock Screen.
    XCTAssertEqual(copy.rectangularLine(m), "2,760 to today\u{2019}s walk")
    XCTAssertTrue(copy.homeLabel(m).hasPrefix("BaraSteps. 1,240 of 8,000 steps today. 12-day streak, 2,760 steps to today\u{2019}s walk."))
    XCTAssertFalse(copy.homeLabel(m).contains("keeps"))
  }

  func testMiddayEntryMatchesTheSpecLabels() {
    let m = model(midday(), "2026-11-27T12:40:00Z")
    XCTAssertEqual(m.state, .ready)
    XCTAssertEqual(m.pose, .walking)
    XCTAssertEqual(m.light, .midday)
    XCTAssertEqual(m.streak, 13)
    XCTAssertNil(m.staleLabel)
    XCTAssertEqual(copy.homeLabel(m), "BaraSteps. 4,380 of 8,000 steps today. 13-day streak. Lantern Bath in 3,520.")
    XCTAssertEqual(copy.circularLabel(m), "4,380 steps, 55 percent of your goal.")
    XCTAssertEqual(copy.rectangularLabel(m), "4,380 steps. 13-day streak.")
    XCTAssertEqual(copy.inlineLabel(m), "4,380 steps, 13-day streak.")
    XCTAssertEqual(copy.shortSteps(m), "4.4k")
    XCTAssertEqual(copy.wideCaption(m), "of 8,000 steps today")
    XCTAssertEqual(copy.smallCaption(m), "of 8,000")
    XCTAssertEqual(copy.inlineLine(m), "4,380 steps, 13-day streak")
    XCTAssertEqual(copy.rectangularLine(m), "13-day streak")
  }

  func testGoalEntry() {
    let m = model(midday(steps: 8120, pose: "goal_reached", updatedAt: "2026-11-27T17:05:00Z"), "2026-11-27T17:10:00Z")
    XCTAssertEqual(m.pose, .goal)
    XCTAssertEqual(m.light, .golden)
    XCTAssertEqual(m.goalFraction, 1)
    XCTAssertTrue(m.stopLine.isReached)
    XCTAssertEqual(copy.stopLine(m), "You reached Lantern Bath")
    XCTAssertEqual(copy.circularLabel(m), "8,120 steps, 102 percent of your goal.")
  }

  func testNightEntrySleepsEvenAfterTheGoal() {
    let m = model(midday(steps: 8640, pose: "goalReached", updatedAt: "2026-11-27T21:00:00Z"), "2026-11-27T21:30:00Z")
    XCTAssertEqual(m.pose, .sleeping)
    XCTAssertEqual(m.light, .night)
  }

  func testWalkInProgressShowsWalkingAtNight() {
    let m = model(midday(pose: "walking", updatedAt: "2026-11-27T21:40:00Z"), "2026-11-27T21:45:00Z")
    XCTAssertEqual(m.pose, .walking)
  }

  // MARK: States (W5)

  func testNotConnected() {
    let m = model(nil, "2026-11-27T12:40:00Z")
    XCTAssertEqual(m.state, .notConnected)
    XCTAssertEqual(m.pose, .encouraging)
    XCTAssertEqual(copy.homeLabel(m), "BaraSteps. Tap to connect Apple Health.")
    XCTAssertEqual(WidgetCopy(healthName: "Health Connect").notConnectedTitle, "Tap to connect Health Connect")
  }

  func testStaleAfterTwoHours() {
    let s = midday(updatedAt: "2026-11-27T09:12:00Z")
    XCTAssertNil(model(s, "2026-11-27T11:12:00Z").staleLabel)
    let m = model(s, "2026-11-27T12:40:00Z")
    XCTAssertEqual(m.staleLabel, "Updated 09:12")
    XCTAssertEqual(copy.wideCaption(m), "Updated 09:12")
    XCTAssertTrue(copy.homeLabel(m).hasSuffix("Updated 09:12."))
  }

  func testJustAfterMidnightIsAFreshDay() {
    let m = model(midday(steps: 9000, updatedAt: "2026-11-27T21:00:00Z"), "2026-11-28T00:00:00Z")
    XCTAssertEqual(m.day.iso, "2026-11-28")
    XCTAssertEqual(m.steps, 0)
    XCTAssertEqual(m.streak, 13)  // shown as before today
    XCTAssertNil(m.staleLabel)
    XCTAssertEqual(m.pose, .sleeping)
    let morning = model(midday(steps: 9000, updatedAt: "2026-11-27T21:00:00Z"), "2026-11-28T07:30:00Z")
    XCTAssertEqual(morning.pose, .waking)
  }

  func testOldSnapshotSaysWhenItWasUpdated() {
    let m = model(midday(updatedAt: "2026-11-25T18:00:00Z", day: "2026-11-25"), "2026-11-27T12:40:00Z")
    XCTAssertEqual(m.steps, 0)
    XCTAssertEqual(m.staleLabel, "Updated 25 Nov")
  }

  func testNoStreakYetIsGentle() {
    var s = midday(steps: 1000)
    s.streakBeforeToday = 0
    let m = model(s, "2026-11-27T12:40:00Z")
    XCTAssertEqual(copy.rectangularLine(m), "3,000 more starts a streak")
    XCTAssertEqual(copy.inlineLine(m), "1,000 steps")
    XCTAssertEqual(
      copy.homeLabel(m), "BaraSteps. 1,000 of 8,000 steps today. 3,000 more steps starts a streak. Lantern Bath in 6,900.")
  }

  func testStreakOffShowsNoStreak() {
    var s = midday()
    s.streakOn = false
    let m = model(s, "2026-11-27T12:40:00Z")
    XCTAssertFalse(m.streakOn)
    XCTAssertFalse(m.showsStreak)
    XCTAssertEqual(copy.homeLabel(m), "BaraSteps. 4,380 of 8,000 steps today. Lantern Bath in 3,520.")
    XCTAssertEqual(copy.rectangularLabel(m), "4,380 steps.")
    XCTAssertEqual(copy.inlineLabel(m), "4,380 steps.")
    XCTAssertEqual(copy.inlineLine(m), "4,380 steps")
    XCTAssertEqual(copy.rectangularLine(m), "3,620 to today\u{2019}s goal")
    XCTAssertEqual(copy.circularLabel(m), "4,380 steps, 55 percent of your goal.")
    var reached = midday(steps: 8120, updatedAt: "2026-11-27T17:05:00Z")
    reached.streakOn = false
    XCTAssertEqual(copy.rectangularLine(model(reached, "2026-11-27T17:10:00Z")), "Today\u{2019}s goal reached")
    // Rolled over to the next day, the streak stays off.
    XCTAssertFalse(model(s, "2026-11-28T08:00:00Z").streakOn)
    // The default (and the treatment arm) shows it.
    XCTAssertTrue(model(midday(), "2026-11-27T12:40:00Z").showsStreak)
    XCTAssertFalse(model(nil, "2026-11-27T12:40:00Z").showsStreak)
  }

  func testGoalPercentNeverRoundsUpToAFullGoal() {
    let m = model(midday(steps: 7990), "2026-11-27T12:40:00Z")
    XCTAssertEqual(m.goalPercent, 99)
  }

  func testPoseKeysFromEveryWriter() {
    XCTAssertEqual(BaraPose(snapshotKey: "goalReached"), .goal)
    XCTAssertEqual(BaraPose(snapshotKey: "goal_reached"), .goal)
    XCTAssertEqual(BaraPose(snapshotKey: "morning"), .waking)
    XCTAssertEqual(BaraPose(snapshotKey: "resting"), .resting)
    XCTAssertEqual(BaraPose(snapshotKey: "something-new"), .resting)
    XCTAssertEqual(BaraPose.goal.imageName, "bara_goal")
  }

  // MARK: Large widget week

  func testWeekStrip() {
    let today = CalendarDay(iso: "2026-11-26")!  // Thursday
    let week = WidgetWeek(weekStart: CalendarDay(iso: "2026-11-23")!, steps: [9120, 7400, 8650, 0, 0, 0, 0])
    let bars = WeekStrip.bars(week: week, today: today, todaySteps: 4380, goal: 8000)
    XCTAssertEqual(bars.map(\.label), ["M", "T", "W", "T", "F", "S", "S"])
    XCTAssertEqual(bars.map(\.kind), [.pastGoal, .past, .pastGoal, .today, .future, .future, .future])
    XCTAssertEqual(bars[0].fraction, 0.912, accuracy: 0.0001)
    XCTAssertEqual(bars[4].fraction, WeekStrip.minimumFraction)
    XCTAssertEqual(WeekStrip.goalDaysLine(week: week, today: today, todaySteps: 4380, goal: 8000), "2 goal days")
    XCTAssertEqual(WeekStrip.goalDaysLine(week: nil, today: today, todaySteps: 8120, goal: 8000), "1 goal day")
    // A side-car from last week is ignored.
    let old = WidgetWeek(weekStart: CalendarDay(iso: "2026-11-16")!, steps: [9000, 9000, 9000, 9000, 9000, 9000, 9000])
    XCTAssertEqual(WeekStrip.bars(week: old, today: today, todaySteps: 0, goal: 8000)[0].kind, .past)
    XCTAssertNotNil(WidgetWeek.decode(Data(#"{"v":1,"weekStart":"2026-11-23","steps":[1,2,3,4,5,6,7]}"#.utf8)))
    XCTAssertNil(WidgetWeek.decode(Data(#"{"v":1,"weekStart":"2026-11-24","steps":[1,2,3,4,5,6,7]}"#.utf8)))
  }

  // MARK: Store

  func testStoreReadsTheJSONString() throws {
    let suite = "bara.test.\(UUID().uuidString)"
    let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    let store = SnapshotStore(defaults: defaults)
    XCTAssertNil(store.snapshot())
    let json = String(decoding: try midday().encoded(), as: UTF8.self)
    defaults.set(json, forKey: SnapshotStore.snapshotKey)
    XCTAssertEqual(store.snapshot(), midday())
    defaults.set(#"{"v":2}"#, forKey: SnapshotStore.snapshotKey)
    XCTAssertNil(store.snapshot())
    XCTAssertNil(SnapshotStore(defaults: nil).snapshot())
  }

  // MARK: Live Activity

  func testWalkTimerPausesAndResumes() {
    let start = at("2026-11-27T09:00:00Z")
    var w = WalkState(timerStart: start, steps: 2014, distanceMetres: 1490, todaySteps: 4380, goal: 8000)
    XCTAssertEqual(w.elapsed(at: at("2026-11-27T09:18:44Z")), 1124)
    w = w.paused(at: at("2026-11-27T09:18:44Z"))
    XCTAssertTrue(w.isPaused)
    XCTAssertEqual(w.elapsed(at: at("2026-11-27T10:00:00Z")), 1124)
    w = w.resumed(at: at("2026-11-27T10:00:00Z"))
    XCTAssertEqual(w.elapsed(at: at("2026-11-27T10:00:10Z")), 1134)
    XCTAssertEqual(WalkState.clock(1124), "18:44")
    XCTAssertEqual(WalkState.clock(3725), "1:02:05")
    XCTAssertEqual(
      copy.liveActivityLabel(elapsedSeconds: 1124, steps: 2014, metres: 1490, paused: false),
      "Walking with Bara, 18 minutes 44 seconds, 2,014 steps, 1.49 kilometres.")
    XCTAssertEqual(copy.liveActivityGoalLine(todaySteps: 4380, goal: 8000), "3,620 steps to today\u{2019}s goal")
    XCTAssertEqual(copy.liveActivityGoalLine(todaySteps: 8000, goal: 8000), "Today\u{2019}s goal reached")
  }

  func testWalkCommandRoundTrip() {
    let r = WalkCommand.Record(command: .pause, at: at("2026-11-27T09:18:44Z"))
    XCTAssertEqual(WalkCommand.encode(r), "pause@2026-11-27T09:18:44Z")
    XCTAssertEqual(WalkCommand.decode(WalkCommand.encode(r)), r)
    XCTAssertNil(WalkCommand.decode("dance@2026-11-27T09:18:44Z"))
  }
}
