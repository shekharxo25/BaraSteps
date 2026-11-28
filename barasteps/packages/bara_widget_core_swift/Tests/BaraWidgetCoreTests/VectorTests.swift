import Foundation
import XCTest

@testable import BaraWidgetCore

final class VectorTests: XCTestCase {
  /// Every vector file names a known suite, and every suite this port runs
  /// has at least one file.
  func testEveryVectorFileIsAccountedFor() throws {
    let files = try Vectors.all()
    XCTAssertFalse(files.isEmpty, "no vectors found in \(Vectors.directory.path)")
    for f in files {
      XCTAssertTrue(
        Vectors.portedSuites.contains(f.suite) || Vectors.notApplicableSuites.contains(f.suite),
        "\(f.name): unknown suite \(f.suite); port it or mark it not applicable")
    }
    for suite in Vectors.portedSuites {
      XCTAssertTrue(files.contains { $0.suite == suite }, "no file for suite \(suite)")
    }
  }

  func testWidgetSnapshotVectors() throws {
    var ran = 0
    for file in try Vectors.files(suite: "widget_snapshot") {
      for c in file.cases {
        let name = "\(file.name): \(c["name"] as? String ?? "?")"
        let input = try XCTUnwrap((c["input"] as? [String: Any])?["snapshot"], name)
        let expected = try XCTUnwrap(c["expected"] as? [String: Any], name)
        let data = try JSONSerialization.data(withJSONObject: input)
        ran += 1

        if let error = expected["error"] as? String {
          XCTAssertThrowsError(try WidgetSnapshot.decode(data), name) { e in
            XCTAssertEqual((e as? SnapshotError)?.code, error, name)
          }
          continue
        }

        let snapshot: WidgetSnapshot
        do {
          snapshot = try WidgetSnapshot.decode(data)
        } catch {
          XCTFail("\(name): \(error)")
          continue
        }
        XCTAssertEqual(
          Rules.streakIncludingToday(snapshot), (expected["streakIncludingToday"] as? NSNumber)?.intValue, name)
        XCTAssertEqual(Rules.journeyProgress(snapshot), (expected["journeyProgress"] as? NSNumber)?.intValue, name)
        XCTAssertEqual(snapshot.streakOn, expected["streakOn"] as? Bool, name)

        // Valid snapshots that include streakOn are canonical: reading then
        // writing gives the same JSON. A legacy one (no streakOn) gains the key.
        let written = try JSONSerialization.jsonObject(with: snapshot.encoded())
        if (input as? [String: Any])?["streakOn"] != nil {
          XCTAssertTrue(jsonEqual(written, input), "\(name): round trip changed the JSON:\n\(written)")
        } else {
          XCTAssertEqual((written as? [String: Any])?["streakOn"] as? Bool, true, name)
        }
        XCTAssertEqual(try WidgetSnapshot.decode(snapshot.encoded()), snapshot, name)
      }
    }
    XCTAssertGreaterThan(ran, 0)
  }

  func testJourneyVectors() throws {
    var ran = 0
    for file in try Vectors.files(suite: "journey") {
      for c in file.cases {
        let name = "\(file.name): \(c["name"] as? String ?? "?")"
        let input = try XCTUnwrap(c["input"] as? [String: Any], name)
        let expected = try XCTUnwrap(c["expected"] as? [String: Any], name)
        // Cases that expect construction errors belong to the catalog
        // validator, not the widget port.
        if expected["error"] != nil { continue }
        let journey = try XCTUnwrap(input["journey"] as? [String: Any], name)
        let waypoints = try XCTUnwrap(journey["waypoints"] as? [[String: Any]], name).map {
          JourneyLite.Waypoint(
            id: $0["id"] as! String, at: ($0["at"] as! NSNumber).intValue, name: $0["name"] as! String)
        }
        var steps: [CalendarDay: Int] = [:]
        for (k, v) in (input["steps"] as? [String: Any]) ?? [:] {
          steps[try XCTUnwrap(CalendarDay(iso: k), name)] = (v as! NSNumber).intValue
        }
        let p = JourneyLite.progress(
          length: (journey["length"] as! NSNumber).intValue, waypoints: waypoints,
          startDay: try XCTUnwrap(CalendarDay(iso: input["startDay"] as! String)),
          today: try XCTUnwrap(CalendarDay(iso: input["today"] as! String)), steps: steps)
        ran += 1
        XCTAssertEqual(p.rawSteps, (expected["rawSteps"] as? NSNumber)?.intValue, name)
        XCTAssertEqual(p.progress, (expected["progress"] as? NSNumber)?.intValue, name)
        XCTAssertEqual(p.completed, expected["completed"] as? Bool, name)
        XCTAssertEqual(p.reached, expected["reached"] as? [String], name)
        XCTAssertEqual(p.stepsToNextStop, (expected["stepsToNextStop"] as? NSNumber)?.intValue, name)
        if let next = expected["nextStop"] as? [String: Any] {
          XCTAssertEqual(p.nextStop?.id, next["id"] as? String, name)
          XCTAssertEqual(p.nextStop?.at, (next["at"] as? NSNumber)?.intValue, name)
          XCTAssertEqual(p.nextStop?.name, next["name"] as? String, name)
        } else {
          XCTAssertNil(p.nextStop, name)
        }
      }
    }
    XCTAssertGreaterThan(ran, 0)
  }
}
