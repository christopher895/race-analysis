import SwiftUI

struct ConfidenceBadge: View {
    let level: ConfidenceLevel

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: level.systemIcon)
                .font(.system(size: 10, weight: .semibold))
            Text(level.displayText)
                .font(DesignTokens.Typography.caption)
        }
        .foregroundStyle(level.color)
        .padding(.horizontal, DesignTokens.Spacing.xs)
        .padding(.vertical, 3)
        .background(level.color.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.sm))
    }
}
