import Vision
import CoreImage

// Runs VNDetectHumanBodyPoseRequest on each frame and returns structured pose data.
actor PoseDetector {

    struct FramePose {
        let timestamp: TimeInterval            // seconds into the video
        let joints: [VNHumanBodyPoseObservation.JointName: CGPoint]  // normalized 0–1, origin bottom-left
        let bodyConfidence: Float              // average confidence across key joints
    }

    private static let keyJoints: [VNHumanBodyPoseObservation.JointName] = [
        .rightWrist, .leftWrist,
        .rightElbow, .leftElbow,
        .rightShoulder, .leftShoulder,
        .rightHip, .leftHip,
        .nose
    ]

    func detectPoses(
        in frames: [FrameExtractor.Frame],
        onProgress: @escaping @Sendable (Double) -> Void
    ) async -> [FramePose] {
        var poses: [FramePose] = []
        poses.reserveCapacity(frames.count)

        for (index, frame) in frames.enumerated() {
            onProgress(Double(index + 1) / Double(frames.count))

            if let pose = detect(in: frame) {
                poses.append(pose)
            }
        }
        return poses
    }

    private func detect(in frame: FrameExtractor.Frame) -> FramePose? {
        let request = VNDetectHumanBodyPoseRequest()
        let handler = VNImageRequestHandler(cgImage: frame.image, options: [:])

        do {
            try handler.perform([request])
        } catch {
            return nil
        }

        guard let observation = request.results?.first else { return nil }

        var joints: [VNHumanBodyPoseObservation.JointName: CGPoint] = [:]
        var confidenceSum: Float = 0
        var confidenceCount = 0

        for joint in Self.keyJoints {
            guard let point = try? observation.recognizedPoint(joint),
                  point.confidence > AppConfig.Processing.visionConfidenceThreshold else { continue }
            joints[joint] = CGPoint(x: point.x, y: point.y)
            confidenceSum += point.confidence
            confidenceCount += 1
        }

        guard !joints.isEmpty else { return nil }

        let bodyConfidence = confidenceCount > 0 ? confidenceSum / Float(confidenceCount) : 0
        return FramePose(
            timestamp: frame.time.seconds,
            joints: joints,
            bodyConfidence: bodyConfidence
        )
    }
}
