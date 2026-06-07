import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var isLoading: Bool = false
    var isDestructive: Bool = false

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(DesignTokens.Typography.headline)
                    .foregroundStyle(isDestructive ? DesignTokens.Colors.error : DesignTokens.Colors.navy)
                    .opacity(isLoading ? 0 : 1)

                if isLoading {
                    ProgressView()
                        .tint(DesignTokens.Colors.navy)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(isDestructive ? DesignTokens.Colors.error.opacity(0.15) : DesignTokens.Colors.cyan)
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.md))
        }
        .disabled(isLoading)
    }
}

struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(DesignTokens.Typography.headline)
                .foregroundStyle(DesignTokens.Colors.cyan)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(DesignTokens.Colors.cyanDim)
                .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.md))
                .overlay(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.md)
                        .stroke(DesignTokens.Colors.cyan.opacity(0.3), lineWidth: 1)
                )
        }
    }
}
