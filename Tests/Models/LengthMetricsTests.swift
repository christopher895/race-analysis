import XCTest
@testable import RaceAnalysis

final class LengthMetricsTests: XCTestCase {

    func test_distancePerStroke_25m_18strokes() {
        let length = LengthMetrics(id: 1, splitSeconds: 14.2, strokeCount: 18)
        let dps = length.computedDistancePerStroke(poolLength: .meters25)
        XCTAssertEqual(dps!, 25.0 / 18.0, accuracy: 0.001)
    }

    func test_distancePerStroke_50m_30strokes() {
        let length = LengthMetrics(id: 1, splitSeconds: 28.0, strokeCount: 30)
        let dps = length.computedDistancePerStroke(poolLength: .meters50)
        XCTAssertEqual(dps!, 50.0 / 30.0, accuracy: 0.001)
    }

    func test_distancePerStroke_nilWhenNoStrokeCount() {
        let length = LengthMetrics(id: 1, splitSeconds: 14.2, strokeCount: nil)
        XCTAssertNil(length.computedDistancePerStroke(poolLength: .meters25))
    }

    func test_distancePerStroke_nilWhenZeroStrokes() {
        let length = LengthMetrics(id: 1, splitSeconds: 14.2, strokeCount: 0)
        XCTAssertNil(length.computedDistancePerStroke(poolLength: .meters25))
    }

    func test_strokeRateSPM_derivedFromCountAndSplit() {
        // 18 strokes in 14.2 seconds = (18/14.2)*60 ≈ 76.06 spm
        let length = LengthMetrics(id: 1, splitSeconds: 14.2, strokeCount: 18)
        let rate = length.computedStrokeRateSPM
        XCTAssertNotNil(rate)
        XCTAssertEqual(rate!, (18.0 / 14.2) * 60.0, accuracy: 0.01)
    }

    func test_strokeRateSPM_nilWhenNoSplit() {
        let length = LengthMetrics(id: 1, splitSeconds: nil, strokeCount: 18)
        XCTAssertNil(length.computedStrokeRateSPM)
    }

    func test_strokeRateSPM_nilWhenNoStrokeCount() {
        let length = LengthMetrics(id: 1, splitSeconds: 14.2, strokeCount: nil)
        XCTAssertNil(length.computedStrokeRateSPM)
    }

    func test_dropOff_positiveWhenSlowingDown() {
        let first  = LengthMetrics(id: 1, splitSeconds: 13.5, strokeCount: 18)
        let second = LengthMetrics(id: 2, splitSeconds: 15.1, strokeCount: 20)
        let dropOff = second.dropOff(from: first)
        XCTAssertEqual(dropOff!, 15.1 - 13.5, accuracy: 0.001)
    }

    func test_dropOff_negativeWhenGettingFaster() {
        let first  = LengthMetrics(id: 1, splitSeconds: 15.0, strokeCount: 20)
        let second = LengthMetrics(id: 2, splitSeconds: 13.5, strokeCount: 18)
        let dropOff = second.dropOff(from: first)
        XCTAssertLessThan(dropOff!, 0)
    }

    func test_dropOff_nilWhenMissingData() {
        let first  = LengthMetrics(id: 1, splitSeconds: nil,  strokeCount: 18)
        let second = LengthMetrics(id: 2, splitSeconds: 15.1, strokeCount: 20)
        XCTAssertNil(second.dropOff(from: first))
    }
}
