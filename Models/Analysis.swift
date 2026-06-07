import Foundation

struct Analysis: Identifiable, Codable {
    let id: UUID
    let createdAt: Date
    var eventType: EventType
    var poolLength: PoolLength
    var videoURL: String?
    var thumbnailURL: String?
    var durationSeconds: Double?
    var metrics: SwimMetrics?
    var feedbackCard: String?
    var isFeedbackFlagged: Bool

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        eventType: EventType,
        poolLength: PoolLength,
        videoURL: String? = nil,
        thumbnailURL: String? = nil,
        durationSeconds: Double? = nil,
        metrics: SwimMetrics? = nil,
        feedbackCard: String? = nil,
        isFeedbackFlagged: Bool = false
    ) {
        self.id = id
        self.createdAt = createdAt
        self.eventType = eventType
        self.poolLength = poolLength
        self.videoURL = videoURL
        self.thumbnailURL = thumbnailURL
        self.durationSeconds = durationSeconds
        self.metrics = metrics
        self.feedbackCard = feedbackCard
        self.isFeedbackFlagged = isFeedbackFlagged
    }
}
