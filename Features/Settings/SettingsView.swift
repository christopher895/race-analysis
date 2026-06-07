import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @State private var showDeleteConfirmation = false
    @State private var showSignOutConfirmation = false

    var body: some View {
        NavigationStack {
            ZStack {
                DesignTokens.Colors.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: DesignTokens.Spacing.lg) {
                        profileSection
                        poolSection
                        subscriptionSection
                        legalSection
                        accountActionsSection
                    }
                    .padding(DesignTokens.Spacing.md)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var profileSection: some View {
        GlassPanel {
            HStack(spacing: DesignTokens.Spacing.md) {
                Circle()
                    .fill(DesignTokens.Colors.accentDim)
                    .frame(width: 56, height: 56)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundStyle(DesignTokens.Colors.accent)
                            .font(.system(size: 24))
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(appState.currentUser?.displayName ?? "Swimmer")
                        .font(DesignTokens.Typography.headline)
                        .foregroundStyle(DesignTokens.Colors.textPrimary)
                    Text(appState.currentUser?.email ?? "Sign in to sync your analyses")
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(DesignTokens.Colors.textSecondary)
                }

                Spacer()

                if let status = appState.currentUser?.subscriptionStatus {
                    Text(status.displayName)
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(status == .pro ? .white : DesignTokens.Colors.textSecondary)
                        .padding(.horizontal, DesignTokens.Spacing.xs)
                        .padding(.vertical, 4)
                        .background(status == .pro ? DesignTokens.Colors.accent : DesignTokens.Colors.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                }
            }
        }
    }

    private var poolSection: some View {
        @Bindable var appStateBindable = appState
        return GlassPanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                Text("Default Pool")
                    .sectionLabel()

                HStack(spacing: DesignTokens.Spacing.xs) {
                    ForEach(PoolLength.allCases) { pool in
                        Button {
                            appStateBindable.preferredPoolLength = pool
                        } label: {
                            VStack(spacing: 2) {
                                Text(pool.displayName)
                                    .font(DesignTokens.Typography.headline)
                                Text(pool.fullName.split(separator: "·").last.map(String.init)?.trimmingCharacters(in: .whitespaces) ?? "")
                                    .font(DesignTokens.Typography.caption)
                            }
                            .foregroundStyle(appStateBindable.preferredPoolLength == pool ? .white : DesignTokens.Colors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, DesignTokens.Spacing.sm)
                            .background(appStateBindable.preferredPoolLength == pool ? DesignTokens.Colors.accent : DesignTokens.Colors.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                        }
                    }
                }
            }
        }
    }

    private var subscriptionSection: some View {
        GlassPanel {
            VStack(spacing: DesignTokens.Spacing.sm) {
                HStack {
                    Text("Subscription")
                        .font(DesignTokens.Typography.headline)
                        .foregroundStyle(DesignTokens.Colors.textPrimary)
                    Spacer()
                }

                HStack {
                    Text("Manage in iOS Settings")
                        .font(DesignTokens.Typography.subheadline)
                        .foregroundStyle(DesignTokens.Colors.textSecondary)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 12))
                        .foregroundStyle(DesignTokens.Colors.accent)
                }
                .onTapGesture {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }
        }
    }

    private var legalSection: some View {
        GlassPanel {
            VStack(spacing: DesignTokens.Spacing.sm) {
                SettingsRow(icon: "doc.text", title: "Privacy Policy")
                Divider().background(DesignTokens.Colors.border)
                SettingsRow(icon: "doc.plaintext", title: "Terms of Service")
            }
        }
    }

    private var accountActionsSection: some View {
        VStack(spacing: DesignTokens.Spacing.sm) {
            SecondaryButton(title: "Sign Out") {
                showSignOutConfirmation = true
            }

            Button {
                showDeleteConfirmation = true
            } label: {
                Text("Delete Account")
                    .font(DesignTokens.Typography.subheadline)
                    .foregroundStyle(DesignTokens.Colors.error)
            }
        }
        .confirmationDialog("Sign out?", isPresented: $showSignOutConfirmation, titleVisibility: .visible) {
            Button("Sign Out", role: .destructive) {
                appState.currentUser = nil
                UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
                appState.hasCompletedOnboarding = false
            }
        }
        .confirmationDialog(
            "Delete your account?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Account", role: .destructive) {}
        } message: {
            Text("All your analyses and data will be permanently deleted. This cannot be undone.")
        }
    }
}

private struct SettingsRow: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.sm) {
            Image(systemName: icon)
                .foregroundStyle(DesignTokens.Colors.accent)
                .frame(width: 20)
            Text(title)
                .font(DesignTokens.Typography.subheadline)
                .foregroundStyle(DesignTokens.Colors.textPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(DesignTokens.Colors.textTertiary)
        }
    }
}
