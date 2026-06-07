import SwiftUI

struct MetricCard: View {
    let label: String
    let value: String?
    let unit: String
    let confidence: ConfidenceLevel

    var body: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                HStack {
                    Text(label)
                        .font(DesignTokens.Typography.caption)
                        .foregroundStyle(DesignTokens.Colors.textSecondary)
                        .textCase(.uppercase)
                        .tracking(0.5)
                    Spacer()
                    ConfidenceBadge(level: confidence)
                }

                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    if let value {
                        Text(value)
                            .font(DesignTokens.Typography.metricSmall)
                            .foregroundStyle(DesignTokens.Colors.textPrimary)
                    } else {
                        Text("–")
                            .font(DesignTokens.Typography.metricSmall)
                            .foregroundStyle(DesignTokens.Colors.textTertiary)
                    }
                    if value != nil {
                        Text(unit)
                            .font(DesignTokens.Typography.caption)
                            .foregroundStyle(DesignTokens.Colors.textSecondary)
                    }
                }
            }
        }
    }
}
