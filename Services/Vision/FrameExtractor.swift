import AVFoundation
import CoreImage

// Extracts video frames at a configurable rate using AVAssetImageGenerator.
actor FrameExtractor {

    struct Frame {
        let time: CMTime
        let image: CGImage
    }

    func extract(
        from asset: AVAsset,
        fps: Double = AppConfig.Processing.frameExtractionFPS,
        onProgress: @escaping @Sendable (Double) -> Void
    ) async throws -> [Frame] {
        let duration = try await asset.load(.duration)
        let totalSeconds = duration.seconds
        guard totalSeconds > 0 else { return [] }

        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.requestedTimeToleranceBefore = CMTime(value: 1, timescale: CMTimeScale(fps * 2))
        generator.requestedTimeToleranceAfter  = CMTime(value: 1, timescale: CMTimeScale(fps * 2))

        // Build the list of timestamps to sample
        let stride = 1.0 / fps
        var times: [NSValue] = []
        var t = 0.0
        while t < totalSeconds {
            times.append(NSValue(time: CMTime(seconds: t, preferredTimescale: 600)))
            t += stride
        }

        var frames: [Frame] = []
        frames.reserveCapacity(times.count)
        var processed = 0

        for await result in generator.images(for: times.map { $0.timeValue }) {
            processed += 1
            onProgress(Double(processed) / Double(times.count))

            switch result {
            case .success(let requestedTime, let image, _):
                frames.append(Frame(time: requestedTime, image: image))
            case .failure:
                break  // skip unreadable frames
            }
        }

        return frames.sorted { $0.time < $1.time }
    }
}

extension CMTime: @retroactive Comparable {
    public static func < (lhs: CMTime, rhs: CMTime) -> Bool {
        CMTimeCompare(lhs, rhs) < 0
    }
}
