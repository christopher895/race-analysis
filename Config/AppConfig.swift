import Foundation

enum AppConfig {
    enum API {
        static let openAIModel = "gpt-4o-mini"
        static let feedbackMaxWords = 120
        static let feedbackRetryLimit = 2
        static let minMetricsForFeedback = 3
    }

    enum Storage {
        static let maxVideoLengthSeconds: Double = 300
        static let minVideoLengthSeconds: Double = 20
        static let targetVideoHeight = 1080
        static let maxStoragePerUserMB = 500
    }

    enum Paywall {
        static let freeAnalysesPerMonth = 3
        static let proMonthlyPrice = "$12/month"
        static let proAnnualPrice = "$89/year"
        static let trialDays = 7
    }

    enum Processing {
        static let frameExtractionFPS: Double = 10
        static let maxProcessingSeconds: Double = 45
        static let visionConfidenceThreshold: Float = 0.5
    }
}
