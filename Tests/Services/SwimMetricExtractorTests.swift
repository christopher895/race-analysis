import XCTest
import Vision
@testable import RaceAnalysis

final class SwimMetricExtractorTests: XCTestCase {

    // MARK: - Helpers

    private func makePose(
        timestamp: TimeInterval,
        hipX: Double,
        wristY: Double,
        noseY: Double? = nil,
        confidence: Float = 0.9
    ) -> PoseDetector.FramePose {
        var joints: [VNHumanBodyPoseObservation.JointName: CGPoint] = [
            .rightHip: CGPoint(x: hipX, y: 0.5),
            .leftHip:  CGPoint(x: hipX, y: 0.5),
            .rightWrist: CGPoint(x: hipX + 0.05, y: wristY)
        ]
        if let ny = noseY {
            joints[.nose] = CGPoint(x: hipX, y: ny)
        }
        return PoseDetector.FramePose(timestamp: timestamp, joints: joints, bodyConfidence: confidence)
    }

    // Simulate a swimmer moving left across the frame for one length
    private func singleLengthPoses(
        duration: TimeInterval = 30,
        strokesPerMinute: Double = 50,
        fps: Double = 10
    ) -> [PoseDetector.FramePose] {
        var poses: [PoseDetector.FramePose] = []
        let frameCount = Int(duration * fps)
        let strokePeriod = 60.0 / strokesPerMinute

        for i in 0..<frameCount {
            let t = Double(i) / fps
            let hipX = 0.9 - (t / duration) * 0.8   // moves from 0.9 to 0.1 (left)
            // Wrist oscillates for stroke simulation
            let wristY = 0.5 + 0.15 * sin(2 * .pi * t / strokePeriod)
            let noseY = 0.5 + 0.05 * sin(2 * .pi * t / strokePeriod + .pi / 4)
            poses.append(makePose(timestamp: t, hipX: hipX, wristY: wristY, noseY: noseY))
        }
        return poses
    }

    // MARK: - Tests

    func testExtractReturnsLengthMetrics_singleLength() {
        let poses = singleLengthPoses(duration: 25, strokesPerMinute: 50)
        let extractor = SwimMetricExtractor(poolLength: .meters25, eventType: .free50)
        let result = extractor.extract(from: poses)

        XCTAssertFalse(result.metrics.lengths.isEmpty, "Should produce at least one length")
    }

    func testDetectionQuality_sufficientPoses() {
        let poses = singleLengthPoses(duration: 25)
        let extractor = SwimMetricExtractor(poolLength: .meters25, eventType: .free50)
        let result = extractor.extract(from: poses)

        // High-confidence poses → should not be insufficient
        XCTAssertNotEqual(result.detectionQuality, .insufficient)
    }

    func testDetectionQuality_noPoses_isInsufficient() {
        let extractor = SwimMetricExtractor(poolLength: .meters25, eventType: .free50)
        let result = extractor.extract(from: [])

        XCTAssertEqual(result.detectionQuality, .insufficient)
    }

    func testDetectionQuality_allLowConfidence_isInsufficient() {
        // All poses below 0.6 threshold → 0% high-confidence → insufficient
        let poses = (0..<30).map { i in
            makePose(timestamp: Double(i) / 10, hipX: 0.5, wristY: 0.5, confidence: 0.3)
        }
        let extractor = SwimMetricExtractor(poolLength: .meters25, eventType: .free50)
        let result = extractor.extract(from: poses)

        XCTAssertEqual(result.detectionQuality, .insufficient)
    }

    func testDetectionQuality_mixedConfidence_isDegraded() {
        // ~30% high-confidence (>0.6), ~70% low → degraded
        var poses: [PoseDetector.FramePose] = []
        for i in 0..<20 {
            let conf: Float = i < 6 ? 0.9 : 0.3
            poses.append(makePose(timestamp: Double(i) / 10, hipX: 0.5, wristY: 0.5, confidence: conf))
        }
        let extractor = SwimMetricExtractor(poolLength: .meters25, eventType: .free50)
        let result = extractor.extract(from: poses)

        XCTAssertEqual(result.detectionQuality, .degraded)
    }

    func testStrokeCountIsPositive_forActiveSwimmer() {
        let poses = singleLengthPoses(duration: 30, strokesPerMinute: 50)
        let extractor = SwimMetricExtractor(poolLength: .meters25, eventType: .free50)
        let result = extractor.extract(from: poses)

        let totalStrokes = result.metrics.lengths.compactMap(\.strokeCount).reduce(0, +)
        XCTAssertGreaterThan(totalStrokes, 0, "Should detect strokes from oscillating wrist signal")
    }

    func testPoolLengthIsPreserved() {
        let poses = singleLengthPoses()
        let extractor = SwimMetricExtractor(poolLength: .meters50, eventType: .free100)
        let result = extractor.extract(from: poses)

        XCTAssertEqual(result.metrics.poolLength, .meters50)
        XCTAssertEqual(result.metrics.eventType, .free100)
    }

    func testTwoLengthSimulation_detectsMultipleLengths() {
        // Swimmer goes right for 25s, then reverses and goes left for 25s
        var poses: [PoseDetector.FramePose] = []
        let fps = 10.0
        for i in 0..<500 {
            let t = Double(i) / fps
            let hipX: Double
            if t < 25 {
                hipX = 0.1 + (t / 25) * 0.8   // move right
            } else {
                hipX = 0.9 - ((t - 25) / 25) * 0.8  // reverse left
            }
            let wristY = 0.5 + 0.15 * sin(2 * .pi * t / 1.2)
            poses.append(makePose(timestamp: t, hipX: hipX, wristY: wristY))
        }

        let extractor = SwimMetricExtractor(poolLength: .meters25, eventType: .free50)
        let result = extractor.extract(from: poses)

        XCTAssertGreaterThanOrEqual(result.metrics.lengths.count, 2,
            "Two-length swim should produce at least 2 length segments")
    }

    func testTotalTime_matchesSimulatedDuration() {
        let duration = 30.0
        let poses = singleLengthPoses(duration: duration)
        let extractor = SwimMetricExtractor(poolLength: .meters25, eventType: .free50)
        let result = extractor.extract(from: poses)

        if let total = result.metrics.totalTimeSeconds {
            XCTAssertLessThanOrEqual(abs(total - duration), 5.0,
                "Total time should be within 5s of simulated duration")
        }
    }
}
