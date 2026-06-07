import SwiftUI

struct UploadView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var selectedEventType: EventType = .free100
    @State private var isImporting = false

    var body: some View {
        NavigationStack {
            ZStack {
                DesignTokens.Colors.navy.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: DesignTokens.Spacing.lg) {
                        uploadZone

                        eventTypeSelector

                        poolLengthInfo

                        PrimaryButton(title: "Select Video from Library") {
                            isImporting = true
                        }
                        .padding(.horizontal, DesignTokens.Spacing.md)
                    }
                    .padding(.top, DesignTokens.Spacing.md)
                }
            }
            .navigationTitle("New Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(DesignTokens.Colors.textSecondary)
                }
            }
        }
    }

    private var uploadZone: some View {
        GlassPanel(padding: DesignTokens.Spacing.xl) {
            VStack(spacing: DesignTokens.Spacing.md) {
                Image(systemName: "video.badge.plus")
                    .font(.system(size: 48))
                    .foregroundStyle(DesignTokens.Colors.cyan)

                Text("Import Race Video")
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

    private var eventTypeSelector: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                Text("Event")
                    .font(DesignTokens.Typography.caption)
                    .foregroundStyle(DesignTokens.Colors.textSecondary)
                    .textCase(.uppercase)
                    .tracking(0.5)

                HStack(spacing: DesignTokens.Spacing.xs) {
                    ForEach(EventType.allCases) { event in
                        Button {
                            selectedEventType = event
                        } label: {
                            Text(event.rawValue)
                                .font(DesignTokens.Typography.caption)
                                .foregroundStyle(selectedEventType == event ? DesignTokens.Colors.navy : DesignTokens.Colors.textSecondary)
                                .padding(.horizontal, DesignTokens.Spacing.sm)
                                .padding(.vertical, DesignTokens.Spacing.xs)
                                .background(selectedEventType == event ? DesignTokens.Colors.cyan : DesignTokens.Colors.navySecondary)
                                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                        }
                    }
                }
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
    }

    private var poolLengthInfo: some View {
        GlassPanel {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(DesignTokens.Colors.success)
                Text("Pool: \(appState.preferredPoolLength.displayName)")
                    .font(DesignTokens.Typography.subheadline)
                    .foregroundStyle(DesignTokens.Colors.textSecondary)
                Spacer()
                NavigationLink {
                    SettingsView()
                } label: {
                    Text("Change")
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(DesignTokens.Colors.cyan)
                }
            }
        }
        .padding(.horizontal, DesignTokens.Spacing.md)
    }
}
