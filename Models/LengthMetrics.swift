struct LengthMetrics: Codable, Identifiable {
    let id: Int
    let splitSeconds: Double?
    let strokeCount: Int?

    var id_: Int { id }

    func computedDistancePerStroke(poolLength: PoolLength) -> Double? {
        guard let count = strokeCount, count > 0 else { return nil }
        return poolLength.meters / Double(count)
    }

    var computedStrokeRateSPM: Double? {
        guard let split = splitSeconds, let count = strokeCount, split > 0 else { return nil }
        return (Double(count) / split) * 60.0
    }

    func dropOff(from previous: LengthMetrics) -> Double? {
        guard let thisSplit = splitSeconds, let prevSplit = previous.splitSeconds else { return nil }
        return thisSplit - prevSplit
    }

    enum CodingKeys: String, CodingKey {
        case id, splitSeconds, strokeCount
    }
}
