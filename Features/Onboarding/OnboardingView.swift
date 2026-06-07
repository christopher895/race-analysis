import SwiftUI

struct OnboardingView: View {
    @Environment(AppState.self) private var appState
    @State private var currentPage = 0
    @State private var selectedPool: PoolLength = .meters25

    private let cameraGuidePages = [
        CameraGuidePage(
            icon: "camera.fill",
            title: "Film Side-On",
            description: "Position your phone at the side of the pool, at deck level. The swimmer should move across the frame — not toward or away from you."
        ),
        CameraGuidePage(
            icon: "arrow.down.to.line",
            title: "Stay at Deck Level",
            description: "Keep the camera as low as possible — ideally resting on the pool deck. Higher angles miss critical stroke mechanics."
        ),
        CameraGuidePage(
            icon: "location.fill",
            title: "Film Mid-Pool",
            description: "Position yourself at the midpoint of the pool. This captures both walls and gives the app the reference points it needs."
        )
    ]

    var body: some View {
        ZStack {
            DesignTokens.Colors.navy.ignoresSafeArea()

            if currentPage < cameraGuidePages.count {
                CameraGuidePageView(
                    page: cameraGuidePages[currentPage],
                    pageIndex: currentPage,
                    totalPages: cameraGuidePages.count,
                    onNext: { currentPage += 1 }
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            } else {
                PoolCalibrationView(
                    selectedPool: $selectedPool,
                    onConfirm: { appState.completeOnboarding(poolLength: selectedPool) }
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: currentPage)
    }
}

private struct CameraGuidePage {
    let icon: String
    let title: String
    let description: String
}

private struct CameraGuidePageView: View {
    let page: CameraGuidePage
    let pageIndex: Int
    let totalPages: Int
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            Spacer()

            Image(systemName: page.icon)
                .font(.system(size: 64))
                .foregroundStyle(DesignTokens.Colors.cyan)
                .padding(DesignTokens.Spacing.xl)
                .background(DesignTokens.Colors.cyanDim)
                .clipShape(Circle())

            VStack(spacing: DesignTokens.Spacing.sm) {
                Text(page.title)
                    .font(DesignTokens.Typography.title2)
                    .foregroundStyle(DesignTokens.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(page.description)
                    .font(DesignTokens.Typography.body)
                    .foregroundStyle(DesignTokens.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            .padding(.horizontal, DesignTokens.Spacing.xl)

            Spacer()

            VStack(spacing: DesignTokens.Spacing.md) {
                HStack(spacing: DesignTokens.Spacing.xs) {
                    ForEach(0..<totalPages + 1, id: \.self) { i in
                        Circle()
                            .fill(i == pageIndex ? DesignTokens.Colors.cyan : DesignTokens.Colors.textTertiary)
                            .frame(width: i == pageIndex ? 8 : 6, height: i == pageIndex ? 8 : 6)
                            .animation(.spring(), value: pageIndex)
                    }
                }

                PrimaryButton(title: pageIndex == totalPages - 1 ? "Next: Pool Setup" : "Next") {
                    onNext()
                }
                .padding(.horizontal, DesignTokens.Spacing.lg)
            }
            .padding(.bottom, DesignTokens.Spacing.xl)
        }
    }
}

private struct PoolCalibrationView: View {
    @Binding var selectedPool: PoolLength
    let onConfirm: () -> Void

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.xl) {
            Spacer()

            Image(systemName: "rectangle.split.3x1")
                .font(.system(size: 64))
                .foregroundStyle(DesignTokens.Colors.cyan)
                .padding(DesignTokens.Spacing.xl)
                .background(DesignTokens.Colors.cyanDim)
                .clipShape(Circle())

            VStack(spacing: DesignTokens.Spacing.sm) {
                Text("Pool Size")
                    .font(DesignTokens.Typography.title2)
                    .foregroundStyle(DesignTokens.Colors.textPrimary)

                Text("Select the pool you swim in. This is used in all metric calculations — getting it wrong changes every number.")
                    .font(DesignTokens.Typography.body)
                    .foregroundStyle(DesignTokens.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, DesignTokens.Spacing.lg)
            }

            VStack(spacing: DesignTokens.Spacing.sm) {
                ForEach(PoolLength.allCases) { pool in
                    Button {
                        selectedPool = pool
                    } label: {
                        HStack {
                            Text(pool.displayName)
                                .font(DesignTokens.Typography.headline)
                                .foregroundStyle(selectedPool == pool ? DesignTokens.Colors.navy : DesignTokens.Colors.textPrimary)
                            Spacer()
                            if selectedPool == pool {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(DesignTokens.Colors.navy)
                            }
                        }
                        .padding(DesignTokens.Spacing.md)
                        .background(selectedPool == pool ? DesignTokens.Colors.cyan : DesignTokens.Colors.navySurface)
                        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.md))
                        .overlay(
                            RoundedRectangle(cornerRadius: DesignTokens.Radius.md)
                                .stroke(selectedPool == pool ? DesignTokens.Colors.cyan : DesignTokens.Colors.divider, lineWidth: 1)
                        )
                    }
                }
            }
            .padding(.horizontal, DesignTokens.Spacing.lg)

            Spacer()

            PrimaryButton(title: "Get Started") {
                onConfirm()
            }
            .padding(.horizontal, DesignTokens.Spacing.lg)
            .padding(.bottom, DesignTokens.Spacing.xl)
        }
    }
}
