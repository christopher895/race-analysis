struct SwimMetrics: Codable {
    let eventType: EventType
    let poolLength: PoolLength
    let lengths: [LengthMetrics]

    let fifteenMTimeSeconds: Double?
    let fifteenMConfidence: ConfidenceLevel

    let breakoutDistanceM: Double?
    let breakoutConfidence: ConfidenceLevel

    var totalTimeSeconds: Double? {
        let splits = lengths.compactMap(\.splitSeconds)
        guard !splits.isEmpty else { return nil }
        return splits.reduce(0, +)
    }

    var avgStrokeRateSPM: Double? {
        let rates = lengths.compactMap(\.computedStrokeRateSPM)
        guard !rates.isEmpty else { return nil }
        return rates.reduce(0, +) / Double(rates.count)
    }

    func avgDistancePerStroke() -> Double? {
        let dps = lengths.compactMap { $0.computedDistancePerStroke(poolLength: poolLength) }
        guard !dps.isEmpty else { return nil }
        return dps.reduce(0, +) / Double(dps.count)
    }

    var dropOffSeconds: Double? {
        guard lengths.count >= 2,
              let first = lengths.first?.splitSeconds,
              let last = lengths.last?.splitSeconds
        else { return nil }
        return last - first
    }

    var topLineMetric: String {
        if let total = totalTimeSeconds {
            return String(format: "%.1fs", total)
        }
        if let rate = avgStrokeRateSPM {
            return String(format: "%.0f spm", rate)
        }
        return "–"
    }
}
