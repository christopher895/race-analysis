import XCTest
@testable import RaceAnalysis

final class ConfidenceLevelTests: XCTestCase {

    func test_high_isUsable() {
        XCTAssertTrue(ConfidenceLevel.high.isUsable)
    }

    func test_medium_isUsable() {
        XCTAssertTrue(ConfidenceLevel.medium.isUsable)
    }

    func test_low_isUsable() {
        XCTAssertTrue(ConfidenceLevel.low.isUsable)
    }

    func test_unavailable_isNotUsable() {
        XCTAssertFalse(ConfidenceLevel.unavailable.isUsable)
    }

    func test_displayText_isNonEmpty() {
        for level in ConfidenceLevel.allCases {
            XCTAssertFalse(level.displayText.isEmpty)
        }
    }

    func test_codable_roundTrip() throws {
        for level in ConfidenceLevel.allCases {
            let data = try JSONEncoder().encode(level)
            let decoded = try JSONDecoder().decode(ConfidenceLevel.self, from: data)
            XCTAssertEqual(decoded, level)
        }
    }
}
