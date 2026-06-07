import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @State private var showDeleteConfirmation = false
    @State private var showSignOutConfirmation = false

    var body: some View {
        NavigationStack {
            ZStack {
                DesignTokens.Colors.navy.ignoresSafeArea()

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
                    .fill(DesignTokens.Colors.cyanDim)
                    .frame(width: 56, height: 56)
                    .overlay(
                        Image(systemName: "person.fill")
                            .foregroundStyle(DesignTokens.Colors.cyan)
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
                        .foregroundStyle(status == .pro ? DesignTokens.Colors.navy : DesignTokens.Colors.textSecondary)
                        .padding(.horizontal, DesignTokens.Spacing.xs)
                        .padding(.vertical, 4)
                        .background(status == .pro ? DesignTokens.Colors.cyan : DesignTokens.Colors.navySecondary)
                        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
                }
            }
        }
    }

    private var poolSection: some View {
        @Bindable var appStateBindable = appState
        return GlassPanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) {
                Text("Pool Length")
                    .font(DesignTokens.Typography.caption)
                    .foregroundStyle(DesignTokens.Colors.textSecondary)
                    .textCase(.uppercase)
                    .tracking(0.5)

                Picker("Pool Length", selection: $appStateBindable.preferredPoolLength) {
                    ForEach(PoolLength.allCases) { pool in
                        Text(pool.displayName).tag(pool)
                    }
                }
                .pickerStyle(.segmented)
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
                        .foregroundStyle(DesignTokens.Colors.cyan)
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
                Divider().background(DesignTokens.Colors.divider)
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
                .foregroundStyle(DesignTokens.Colors.cyan)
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
