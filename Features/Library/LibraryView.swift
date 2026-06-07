import SwiftUI

struct LibraryView: View {
    @Environment(AppState.self) private var appState
    @State private var showUpload = false
    @State private var analysisToDelete: Analysis?

    var body: some View {
        NavigationStack {
            ZStack {
                DesignTokens.Colors.background.ignoresSafeArea()

                if appState.analyses.isEmpty {
                    EmptyLibraryView(onUpload: { showUpload = true })
                } else {
                    ScrollView {
                        LazyVStack(spacing: DesignTokens.Spacing.sm) {
                            ForEach(appState.analyses) { analysis in
                                NavigationLink {
                                    ResultsPlaceholderView(analysis: analysis)
                                } label: {
                                    AnalysisRowView(analysis: analysis)
                                }
                                .contextMenu {
                                    Button(role: .destructive) {
                                        analysisToDelete = analysis
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, DesignTokens.Spacing.md)
                        .padding(.top, DesignTokens.Spacing.sm)
                    }
                }
            }
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showUpload = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(DesignTokens.Colors.accent)
                    }
                }
            }
            .sheet(isPresented: $showUpload) {
                UploadView()
            }
            .confirmationDialog(
                "Delete this analysis?",
                isPresented: Binding(get: { analysisToDelete != nil }, set: { if !$0 { analysisToDelete = nil } }),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let id = analysisToDelete?.id {
                        appState.removeAnalysis(id: id)
                    }
                    analysisToDelete = nil
                }
            } message: {
                Text("This cannot be undone.")
            }
        }
    }
}

private struct EmptyLibraryView: View {
    let onUpload: () -> Void

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.lg) {
            Image(systemName: "film.stack")
                .font(.system(size: 56))
                .foregroundStyle(DesignTokens.Colors.textTertiary)

            VStack(spacing: DesignTokens.Spacing.xs) {
                Text("No analyses yet")
                    .font(DesignTokens.Typography.title3)
                    .foregroundStyle(DesignTokens.Colors.textPrimary)

                Text("Upload a race video to get your first breakdown.")
                    .font(DesignTokens.Typography.subheadline)
                    .foregroundStyle(DesignTokens.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            PrimaryButton(title: "Upload Video") { onUpload() }
                .padding(.horizontal, DesignTokens.Spacing.xxl)
        }
        .padding(DesignTokens.Spacing.xl)
    }
}

private struct AnalysisRowView: View {
    let analysis: Analysis

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()

    var body: some View {
        GlassPanel(padding: DesignTokens.Spacing.md) {
            HStack(spacing: DesignTokens.Spacing.md) {
                RoundedRectangle(cornerRadius: DesignTokens.Radius.sm)
                    .fill(DesignTokens.Colors.surfaceElevated)
                    .frame(width: 64, height: 48)
                    .overlay(
                        Image(systemName: "play.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(DesignTokens.Colors.textTertiary)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(analysis.eventType.rawValue)
                        .font(DesignTokens.Typography.headline)
                        .foregroundStyle(DesignTokens.Colors.textPrimary)

                    Text(Self.dateFormatter.string(from: analysis.createdAt))
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(DesignTokens.Colors.textSecondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(analysis.metrics?.topLineMetric ?? "–")
                        .font(DesignTokens.Typography.metricTiny)
                        .foregroundStyle(DesignTokens.Colors.accent)

                    Text(analysis.poolLength.displayName)
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(DesignTokens.Colors.textTertiary)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(DesignTokens.Colors.textTertiary)
            }
        }
    }
}

private struct ResultsPlaceholderView: View {
    let analysis: Analysis

    var body: some View {
        ZStack {
            DesignTokens.Colors.background.ignoresSafeArea()
            VStack {
                Text(analysis.eventType.rawValue)
                    .font(DesignTokens.Typography.title2)
                    .foregroundStyle(DesignTokens.Colors.textPrimary)
                Text("Results screen — Phase 6")
                    .font(DesignTokens.Typography.subheadline)
                    .foregroundStyle(DesignTokens.Colors.textSecondary)
            }
        }
        .navigationTitle("Results")
        .navigationBarTitleDisplayMode(.inline)
    }
}
