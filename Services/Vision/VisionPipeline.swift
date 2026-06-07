import AVFoundation
import Foundation

// Orchestrates the full on-device analysis pipeline:
// Video → frames → poses → swim metrics
// All processing is on-device; no network calls.
actor VisionPipeline {

    enum PipelineError: LocalizedError {
        case insufficientDetection
        case noFramesExtracted
        case videoLoadFailed

        var errorDescription: String? {
            switch self {
            case .insufficientDetection:
                return "Couldn't detect a swimmer in enough frames. Make sure the camera was positioned side-on at deck level."
            case .noFramesExtracted:
                return "Couldn't read frames from the video. The file may be corrupted."
            case .videoLoadFailed:
                return "Could not load the video for analysis."
            }
        }
    }

    func run(
        videoURL: URL,
        poolLength: PoolLength,
        eventType: EventType,
        onProgress: @escaping @Sendable (Double, String) -> Void  // (0–1, status label)
    ) async throws -> SwimMetrics {
        let asset = AVURLAsset(url: videoURL)

        // Phase A: Extract frames (0–30%)
        onProgress(0, "Extracting frames…")
        let frameExtractor = FrameExtractor()
        let frames = try await frameExtractor.extract(from: asset) { p in
            onProgress(p * 0.30, "Extracting frames…")
        }
        guard !frames.isEmpty else { throw PipelineError.noFramesExtracted }

        // Phase B: Run pose detection (30–75%)
        onProgress(0.30, "Detecting swimmer…")
        let poseDetector = PoseDetector()
        let poses = await poseDetector.detectPoses(in: frames) { p in
            onProgress(0.30 + p * 0.45, "Detecting swimmer…")
        }

        // Phase C: Extract swim metrics (75–100%)
        onProgress(0.75, "Computing metrics…")
        let extractor = SwimMetricExtractor(poolLength: poolLength, eventType: eventType)
        let result = extractor.extract(from: poses)

        guard result.detectionQuality != .insufficient else {
            throw PipelineError.insufficientDetection
        }

        onProgress(1.0, "Done")
        return result.metrics
    }
}
