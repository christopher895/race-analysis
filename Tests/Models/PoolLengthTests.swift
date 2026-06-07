import XCTest
@testable import RaceAnalysis

final class PoolLengthTests: XCTestCase {

    func test_meters25_isExact() {
        XCTAssertEqual(PoolLength.meters25.meters, 25.0)
    }

    func test_yards25_convertsToMeters() {
        XCTAssertEqual(PoolLength.yards25.meters, 22.86, accuracy: 0.001)
    }

    func test_meters50_isExact() {
        XCTAssertEqual(PoolLength.meters50.meters, 50.0)
    }

    func test_allCasesHaveRawValues() {
        for pool in PoolLength.allCases {
            XCTAssertFalse(pool.rawValue.isEmpty)
        }
    }

    func test_rawValueRoundTrip() {
        for pool in PoolLength.allCases {
            XCTAssertEqual(PoolLength(rawValue: pool.rawValue), pool)
        }
    }
}
