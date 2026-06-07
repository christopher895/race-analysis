import SwiftUI

struct GlassPanel<Content: View>: View {
    let content: Content
    var padding: CGFloat = DesignTokens.Spacing.md

    init(padding: CGFloat = DesignTokens.Spacing.md, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(DesignTokens.Colors.navySurface)
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.lg)
                    .stroke(DesignTokens.Colors.divider, lineWidth: 1)
            )
    }
}
