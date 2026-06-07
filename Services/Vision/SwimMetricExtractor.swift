import Vision
import Foundation

// Pure Swift metric computation — no Vision or AVFoundation dependencies at call sites.
// Takes FramePose array, returns SwimMetrics. Fully unit-testable with synthetic data.
struct SwimMetricExtractor {

    struct Result {
        let metrics: SwimMetrics
        let detectionQuality: DetectionQuality
    }

    enum DetectionQuality {
        case good           // >60% of frames had a detected swimmer
        case degraded       // 20–60% detection rate
        case insufficient   // <20% — results unreliable, surface error to user
    }

    let poolLength: PoolLength
    let eventType: EventType

    func extract(from poses: [PoseDetector.FramePose]) -> Result {
        let quality = detectionQuality(poses: poses)

        let turns = detectTurns(in: poses)
        let lengths = buildLengths(poses: poses, turns: turns)
        let strokeEvents = detectStrokes(in: poses, lengths: lengths)
        let fifteenMTime = detectFifteenMeterTime(in: poses, turns: turns)
        let breakoutDistance = detectBreakoutDistance(in: poses, turns: turns)

        let lengthMetrics = zip(lengths, lengths.indices).map { (length, idx) -> LengthMetrics in
            let strokes = strokeEvents.filter { $0.timestamp >= length.start && $0.timestamp <= length.end }
            let strokeCount = strokes.count
            let split = length.end - length.start

            return LengthMetrics(
                id: idx + 1,
                splitSeconds: split > 0 ? split : nil,
                strokeCount: strokeCount > 0 ? strokeCount : nil
            )
        }

        let swimMetrics = SwimMetrics(
            eventType: eventType,
            poolLength: poolLength,
            lengths: lengthMetrics,
            fifteenMTimeSeconds: fifteenMTime,
            fifteenMConfidence: fifteenMTime != nil ? .medium : .unavailable,
            breakoutDistanceM: breakoutDistance,
            breakoutConfidence: breakoutDistance != nil ? .medium : .unavailable
        )

        return Result(metrics: swimMetrics, detectionQuality: quality)
    }

    // MARK: - Detection Quality

    private func detectionQuality(poses: [PoseDetector.FramePose]) -> DetectionQuality {
        guard !poses.isEmpty else { return .insufficient }
        // We don't have total frame count here, so use pose confidence as proxy
        let highConfidenceCount = poses.filter { $0.bodyConfidence > 0.6 }.count
        let ratio = Double(highConfidenceCount) / Double(poses.count)
        if ratio > 0.6 { return .good }
        if ratio > 0.2 { return .degraded }
        return .insufficient
    }

    // MARK: - Turn Detection

    // Turns are detected when the swimmer's centroid X reverses direction near screen edges.
    // Returns timestamps of each detected turn (wall touch).
    private func detectTurns(in poses: [PoseDetector.FramePose]) -> [TimeInterval] {
        let centroids = poses.compactMap { pose -> (time: TimeInterval, x: Double)? in
            guard let x = hipCentroidX(from: pose.joints) else { return nil }
            return (pose.timestamp, x)
        }
        guard centroids.count > 10 else { return [] }

        var turns: [TimeInterval] = []
        let smoothed = smooth(values: centroids.map { $0.x }, window: 5)

        var prevDirection: Double = 0
        var minTurnGap = 2.0  // minimum seconds between detected turns

        for i in 1..<smoothed.count {
            let direction = smoothed[i] - smoothed[i - 1]
            if abs(direction) < 0.002 { continue }  // ignore micro-movements

            if prevDirection != 0 && direction * prevDirection < 0 {
                // Direction reversed
                let time = centroids[i].time
                if turns.isEmpty || time - turns.last! > minTurnGap {
                    turns.append(time)
                }
            }
            prevDirection = direction
        }
        return turns
    }

    // MARK: - Length Segmentation

    private struct LengthInterval {
        let start: TimeInterval
        let end: TimeInterval
    }

    private func buildLengths(poses: [PoseDetector.FramePose], turns: [TimeInterval]) -> [LengthInterval] {
        guard let firstTime = poses.first?.timestamp,
              let lastTime = poses.last?.timestamp else { return [] }

        var boundaries = [firstTime] + turns + [lastTime]
        boundaries.sort()

        var lengths: [LengthInterval] = []
        for i in 0..<boundaries.count - 1 {
            let gap = boundaries[i + 1] - boundaries[i]
            if gap > 1.5 {  // ignore sub-1.5s segments (noise)
                lengths.append(LengthInterval(start: boundaries[i], end: boundaries[i + 1]))
            }
        }
        return lengths
    }

    // MARK: - Stroke Detection

    private struct StrokeEvent {
        let timestamp: TimeInterval
    }

    // Strokes are counted by detecting wrist Y-axis entry events (hand entering water).
    // A stroke entry = wrist descends past the estimated waterline while within the pool area.
    private func detectStrokes(in poses: [PoseDetector.FramePose], lengths: [LengthInterval]) -> [StrokeEvent] {
        var events: [StrokeEvent] = []

        for length in lengths {
            let segment = poses.filter { $0.timestamp >= length.start && $0.timestamp <= length.end }
            events += detectStrokesInSegment(segment)
        }
        return events
    }

    private func detectStrokesInSegment(_ segment: [PoseDetector.FramePose]) -> [StrokeEvent] {
        guard segment.count > 3 else { return [] }

        // Collect wrist Y series (we use the higher of left/right wrist as the active hand)
        let wristSeries: [(time: TimeInterval, y: Double)] = segment.compactMap { pose in
            let rWrist = pose.joints[.rightWrist]?.y
            let lWrist = pose.joints[.leftWrist]?.y
            let y: Double?
            switch (rWrist, lWrist) {
            case let (r?, l?): y = max(r, l)  // take the higher (more vertical) wrist
            case let (r?, nil): y = r
            case let (nil, l?): y = l
            default: y = nil
            }
            return y.map { (pose.timestamp, $0) }
        }
        guard wristSeries.count > 3 else { return [] }

        // Smooth the signal
        let smoothed = smooth(values: wristSeries.map { $0.y }, window: 3)

        // Count peaks (local maxima) — each peak = hand above water before entry
        var strokes: [StrokeEvent] = []
        let minGap = 0.3  // minimum time between strokes (prevents double-counting)

        for i in 1..<smoothed.count - 1 {
            if smoothed[i] > smoothed[i - 1] && smoothed[i] > smoothed[i + 1] {
                let time = wristSeries[i].time
                if strokes.isEmpty || time - strokes.last!.timestamp > minGap {
                    strokes.append(StrokeEvent(timestamp: time))
                }
            }
        }
        return strokes
    }

    // MARK: - 15m Time Detection

    // Estimates when the swimmer crosses the 15m mark after the start.
    // The 15m line is (poolLength - 15) / poolLength from the start wall in normalized X.
    private func detectFifteenMeterTime(in poses: [PoseDetector.FramePose], turns: [TimeInterval]) -> TimeInterval? {
        guard let firstPose = poses.first,
              let lastTurn = turns.first else { return nil }

        // Only look at the first length (start to first turn)
        let firstLength = poses.filter { $0.timestamp < lastTurn }
        guard firstLength.count > 5 else { return nil }

        let centroids = firstLength.compactMap { pose -> (time: TimeInterval, x: Double)? in
            guard let x = hipCentroidX(from: pose.joints) else { return nil }
            return (pose.timestamp, x)
        }
        guard let startX = centroids.first?.x,
              let endX = centroids.last?.x else { return nil }

        // Determine swim direction
        let swimsLeft = endX < startX
        let threshold15m = swimsLeft
            ? startX - (startX - endX) * (15.0 / poolLength.meters)
            : startX + (endX - startX) * (15.0 / poolLength.meters)

        for c in centroids {
            let crossed = swimsLeft ? c.x <= threshold15m : c.x >= threshold15m
            if crossed {
                return c.time - firstPose.timestamp
            }
        }
        return nil
    }

    // MARK: - Breakout Distance

    // Estimates breakout distance after the start by finding when the nose
    // first appears at or above the estimated waterline after the turn.
    private func detectBreakoutDistance(in poses: [PoseDetector.FramePose], turns: [TimeInterval]) -> Double? {
        guard let firstTurn = turns.first else { return nil }

        // Look at frames after start up to first turn
        let startSegment = poses.filter { $0.timestamp < firstTurn }
        guard startSegment.count > 5 else { return nil }

        let noseYValues = startSegment.compactMap { pose -> (time: TimeInterval, y: Double)? in
            guard let y = pose.joints[.nose]?.y else { return nil }
            return (pose.timestamp, Double(y))
        }
        guard noseYValues.count > 3 else { return nil }

        // Estimate waterline: median nose Y when swimming (submerged = lower Y values)
        let medianNoseY = median(noseYValues.map { $0.y })

        // Find first frame where nose rises significantly above median (surfacing)
        let surfaceThreshold = medianNoseY + 0.05
        for (index, entry) in noseYValues.enumerated() where entry.y > surfaceThreshold {
            if index < 2 { continue }  // skip first few frames (likely the start)

            // Estimate horizontal distance traveled from centroid positions
            let centroids = startSegment.prefix(index).compactMap { hipCentroidX(from: $0.joints) }
            guard let startX = centroids.first, let currentX = centroids.last else { continue }
            let normalizedDistance = abs(currentX - startX)
            return normalizedDistance * poolLength.meters
        }
        return nil
    }

    // MARK: - Helpers

    private func hipCentroidX(from joints: [VNHumanBodyPoseObservation.JointName: CGPoint]) -> Double? {
        let rHip = joints[.rightHip].map { Double($0.x) }
        let lHip = joints[.leftHip].map { Double($0.x) }
        switch (rHip, lHip) {
        case let (r?, l?): return (r + l) / 2.0
        case let (r?, nil): return r
        case let (nil, l?): return l
        default: return nil
        }
    }

    // Simple moving average
    private func smooth(values: [Double], window: Int) -> [Double] {
        guard values.count >= window else { return values }
        return values.indices.map { i in
            let lo = max(0, i - window / 2)
            let hi = min(values.count - 1, i + window / 2)
            let slice = values[lo...hi]
            return slice.reduce(0, +) / Double(slice.count)
        }
    }

    private func median(_ values: [Double]) -> Double {
        let sorted = values.sorted()
        let mid = sorted.count / 2
        return sorted.count % 2 == 0
            ? (sorted[mid - 1] + sorted[mid]) / 2
            : sorted[mid]
    }
}
