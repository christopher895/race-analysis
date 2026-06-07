import XCTest
@testable import RaceAnalysis

final class SwimMetricsTests: XCTestCase {

    private func makeLengths(_ splits: [Double?], strokes: [Int?]) -> [LengthMetrics] {
        zip(splits, strokes).enumerated().map { idx, pair in
            LengthMetrics(id: idx + 1, splitSeconds: pair.0, strokeCount: pair.1)
        }
    }

    func test_totalTime_sumsAllSplits() {
        let metrics = SwimMetrics(
            eventType: .free100,
            poolLength: .meters25,
            lengths: makeLengths([13.5, 14.2, 14.8, 15.3], strokes: [18, 19, 20, 21]),
            fifteenMTimeSeconds: 6.8,
            fifteenMConfidence: .medium,
            breakoutDistanceM: 4.5,
            breakoutConfidence: .medium
        )
        XCTAssertEqual(metrics.totalTimeSeconds!, 13.5 + 14.2 + 14.8 + 15.3, accuracy: 0.001)
    }

    func test_totalTime_nilWhenNoSplits() {
        let metrics = SwimMetrics(
            eventType: .free50,
            poolLength: .meters25,
            lengths: makeLengths([nil, nil], strokes: [nil, nil]),
            fifteenMTimeSeconds: nil,
            fifteenMConfidence: .unavailable,
            breakoutDistanceM: nil,
            breakoutConfidence: .unavailable
        )
        XCTAssertNil(metrics.totalTimeSeconds)
    }

    func test_avgStrokeRateSPM_averagesAllLengths() {
        let lengths = makeLengths([14.0, 14.0], strokes: [14, 14])
        let metrics = SwimMetrics(
            eventType: .free50,
            poolLength: .meters25,
            lengths: lengths,
            fifteenMTimeSeconds: nil,
            fifteenMConfidence: .unavailable,
            breakoutDistanceM: nil,
            breakoutConfidence: .unavailable
        )
        let expectedRate = (14.0 / 14.0) * 60.0
        XCTAssertEqual(metrics.avgStrokeRateSPM!, expectedRate, accuracy: 0.01)
    }

    func test_dropOff_lastMinusFirst() {
        let metrics = SwimMetrics(
            eventType: .free50,
            poolLength: .meters25,
            lengths: makeLengths([13.5, 15.0], strokes: [18, 20]),
            fifteenMTimeSeconds: nil,
            fifteenMConfidence: .unavailable,
            breakoutDistanceM: nil,
            breakoutConfidence: .unavailable
        )
        XCTAssertEqual(metrics.dropOffSeconds!, 15.0 - 13.5, accuracy: 0.001)
    }

    func test_avgDistancePerStroke_25mPool() {
        let lengths = makeLengths([14.0, 15.0], strokes: [20, 20])
        let metrics = SwimMetrics(
            eventType: .free50,
            poolLength: .meters25,
            lengths: lengths,
            fifteenMTimeSeconds: nil,
            fifteenMConfidence: .unavailable,
            breakoutDistanceM: nil,
            breakoutConfidence: .unavailable
        )
        XCTAssertEqual(metrics.avgDistancePerStroke()!, 25.0 / 20.0, accuracy: 0.001)
    }

    func test_topLineMetric_showsTotalTime() {
        let metrics = SwimMetrics(
            eventType: .free50,
            poolLength: .meters25,
            lengths: makeLengths([25.4, 26.1], strokes: [18, 19]),
            fifteenMTimeSeconds: nil,
            fifteenMConfidence: .unavailable,
            breakoutDistanceM: nil,
            breakoutConfidence: .unavailable
        )
        XCTAssertEqual(metrics.topLineMetric, "51.5s")
    }
}
