import XCTest
@testable import RaceAnalysis

final class EventTypeTests: XCTestCase {

    func test_free50_hasTwoLengths_in25mPool() {
        XCTAssertEqual(EventType.free50.lengthCount, 2)
    }

    func test_free100_hasFourLengths_in25mPool() {
        XCTAssertEqual(EventType.free100.lengthCount, 4)
    }

    func test_free200_hasEightLengths_in25mPool() {
        XCTAssertEqual(EventType.free200.lengthCount, 8)
    }

    func test_rawValues_matchDisplayNames() {
        XCTAssertEqual(EventType.free50.rawValue, "50 Free")
        XCTAssertEqual(EventType.free100.rawValue, "100 Free")
        XCTAssertEqual(EventType.free200.rawValue, "200 Free")
    }

    func test_expectedDurationRanges_areReasonable() {
        XCTAssertTrue(EventType.free50.expectedDurationRange.contains(25))
        XCTAssertTrue(EventType.free100.expectedDurationRange.contains(60))
        XCTAssertTrue(EventType.free200.expectedDurationRange.contains(120))
    }

    func test_rawValueRoundTrip() {
        for event in EventType.allCases {
            XCTAssertEqual(EventType(rawValue: event.rawValue), event)
        }
    }
}
