import AVFoundation
import PhotosUI
import SwiftUI

struct UploadView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var selectedEventType: EventType = .free100
    @State private var selectedPool: PoolLength = .meters25    // local — never writes to AppState
    @State private var selectedItem: PhotosPickerItem?
    @State private var processing = VideoProcessingState()

    // Vision pipeline state
    @State private var isAnalyzing = false
    @State private var analyzeProgress: Double = 0
    @State private var analyzeStatus = ""
    @State private var analyzeError: String?

    var body: some View {
        NavigationStack {
            ZStack {
                DesignTokens.Colors.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: DesignTokens.Spacing.lg) {
                        videoPickerZone

                        if processing.isProcessing || processing.processedVideoURL != nil {
                            processingCard
                        }

                        distanceSelector

                        poolSelector

                        analyzeButton
                    }
                    .padding(.top, DesignTokens.Spacing.md)
                }
            }
            .navigationTitle("New Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        processing.reset()
                        dismiss()
                    }
                    .foregroundStyle(DesignTokens.Colors.textSecondary)
                    .disabled(isAnalyzing)
                }
            }
            .alert("Video Error", isPresented: Binding(
                get: { processing.errorMessage != nil },
                set: { if !$0 { processing.reset() } }
            )) {
                Button("OK") { processing.reset() }
            } message: {
                Text(processing.errorMessage ?? "")
            }
            .alert("Analysis Failed", isPresented: Binding(
                get: { analyzeError != nil },
                set: { if !$0 { analyzeError = nil } }
            )) {
                Button("OK") { analyzeError = nil }
            } message: {
                Text(analyzeError ?? "")
            }
        }
        .onAppear {
            selectedPool = appState.preferredPoolLength
        }
        .onChange(of: selectedItem) { _, item in
            guard let item else { return }
            Task { await processing.process(item: item) }
        }
    }

    // MARK: - Subviews

    private var videoPickerZone: some View {
        PhotosPicker(
            selection: $selectedItem,
            matching: .videos,
            photoLibrary: .shared()
        ) {
            GlassPanel(padding: DesignTokens.Spacing.xl) {
                VStack(spacing: DesignTokens.Spacing.md) {
                    if let thumbnail = processing.thumbnail {
                        Image(uiImage: thumbnail)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 120)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                    } else {
                        Image(systemName: "video.badge.plus")
                            .font(.system(size: 48))
                            .foregroundStyle(DesignTokens.Colors.accent)
                    }

                    Text(processing.processedVideoURL != nil ? "Tap to change video" : "Select Race Video")
                        .font(DesignTokens.Typography.title3)
                        .foregroundStyle(DesignTokens.Colors.textPrimary)

                    Text("20 seconds – 5 minutes · Portrait or landscape")
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(DesignTokens.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, DesignTokens.Spacing.md)
        }
        .buttonStyle(.plain)
        .disabled(processing.isProcessing || isAnalyzing)
    }

    private var processingCard: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                HStack {
                    Text(cardTitle)
                        .sectionLabel()
                    Spacer()
                    if let duration = processing.videoDuration, !isAnalyzing {
                        Text(formatDuration(duration))
                            .font(DesignTokens.Typography.caption)
                            .foregroundStyle(DesignTokens.Colors.textSecondary)
                    }
                }

                if processing.isProcessing {
                    VStack(spacing: DesignTokens.Spacing.xs) {
                        ProgressView(value: processing.progress)
                            .tint(DesignTokens.Colors.accent)
                        Text("Compressing video…")
                            .font(DesignTokens.Typography.caption)
                            .foregroundStyle(DesignTokens.Colors.textSecondary)
                    }
                } else if isAnalyzing {
                    VStack(spacing: DesignTokens.Spacing.xs) {
                        ProgressView(value: analyzeProgress)
                            .tint(DesignTokens.Colors.accent)
                        Text(analyzeStatus)
                            .font(DesignTokens.Typography.caption)
                            .foregroundStyle(DesignTokens.Colors.textSecondary)
                    }
                } else {
                    HStack(spacing: DesignTokens.Spacing.xs) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(DesignTokens.Colors.success)
                        Text("Video ready for analysis")
                            .font(DesignTokens.Typography.subheadline)
                            .foregroundStyle(DesignTokens.Colors.textSecondary)
                    }
                }
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
    }

    private var cardTitle: String {
        if processing.isProcessing { return "Processing" }
        if isAnalyzing { return "Analyzing" }
        return "Ready"
    }

    private var distanceSelector: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                Text("Distance")
                    .sectionLabel()

                HStack(spacing: DesignTokens.Spacing.xs) {
                    ForEach(EventType.allCases) { event in
                        Button {
                            selectedEventType = event
                        } label: {
                            Text(event.rawValue)
                                .font(DesignTokens.Typography.caption)
                                .foregroundStyle(selectedEventType == event ? .white : DesignTokens.Colors.textSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, DesignTokens.Spacing.xs)
                                .background(selectedEventType == event ? DesignTokens.Colors.accent : DesignTokens.Colors.surfaceElevated)
                                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                        }
                    }
                }
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
        .disabled(isAnalyzing)
    }

    private var poolSelector: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                HStack {
                    Text("Pool")
                        .sectionLabel()
                    Spacer()
                    Text("Doesn't change your default")
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(DesignTokens.Colors.textTertiary)
                }

                HStack(spacing: DesignTokens.Spacing.xs) {
                    ForEach(PoolLength.allCases) { pool in
                        Button {
                            selectedPool = pool
                        } label: {
                            VStack(spacing: 2) {
                                Text(pool.displayName)
                                    .font(DesignTokens.Typography.headline)
                                Text(pool.fullName.split(separator: "·").last.map(String.init)?.trimmingCharacters(in: .whitespaces) ?? "")
                                    .font(DesignTokens.Typography.caption)
                            }
                            .foregroundStyle(selectedPool == pool ? .white : DesignTokens.Colors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, DesignTokens.Spacing.sm)
                            .background(selectedPool == pool ? DesignTokens.Colors.accent : DesignTokens.Colors.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                        }
                    }
                }
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
        .disabled(isAnalyzing)
    }

    private var analyzeButton: some View {
        PrimaryButton(
            title: isAnalyzing ? "Analyzing…" : "Analyze Race",
            action: { Task { await startAnalysis() } },
            isLoading: isAnalyzing || processing.isProcessing
        )
        .padding(.horizontal, DesignTokens.Spacing.md)
        .disabled(processing.processedVideoURL == nil || processing.isProcessing || isAnalyzing)
        .opacity(processing.processedVideoURL == nil ? 0.4 : 1)
    }

    // MARK: - Analysis

    @MainActor
    private func startAnalysis() async {
        guard let videoURL = processing.processedVideoURL else { return }

        isAnalyzing = true
        analyzeProgress = 0
        analyzeStatus = "Starting…"

        let pipeline = VisionPipeline()
        do {
            let metrics = try await pipeline.run(
                videoURL: videoURL,
                poolLength: selectedPool,
                eventType: selectedEventType
            ) { [self] progress, status in
                Task { @MainActor in
                    self.analyzeProgress = progress
                    self.analyzeStatus = status
                }
            }

            let analysis = Analysis(
                eventType: selectedEventType,
                poolLength: selectedPool,
                videoURL: videoURL.absoluteString,
                durationSeconds: processing.videoDuration,
                metrics: metrics
            )
            appState.addAnalysis(analysis)
            processing.reset()
            dismiss()

        } catch {
            isAnalyzing = false
            analyzeError = error.localizedDescription
        }
    }

    private func formatDuration(_ seconds: TimeInterval) -> String {
        let m = Int(seconds) / 60
        let s = Int(seconds) % 60
        return m > 0 ? "\(m)m \(s)s" : "\(s)s"
    }
}
