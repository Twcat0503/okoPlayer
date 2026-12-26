// View component: sleeve_art
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `sleeve_art` component.
struct AppView_sleeve_art: View {
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ZStack(alignment: .center) {
            SwiftUI.ZStack(alignment: .center) {
                SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                    let _ = (v0, v1)
                    BernDraw.shape(&context, "ellipse", CGRect(x: 92.0, y: 26.0, width: 108.0, height: 108.0), corner: 8.0, fill: .role("text.primary"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.92)
                    BernDraw.shape(&context, "ellipse", CGRect(x: 103.0, y: 37.0, width: 86.0, height: 86.0), corner: 8.0, fill: nil, fade: nil, stroke: .role("surface.canvas"), strokeWidth: 1.0, opacity: 0.16)
                    BernDraw.shape(&context, "ellipse", CGRect(x: 114.0, y: 48.0, width: 64.0, height: 64.0), corner: 8.0, fill: nil, fade: nil, stroke: .role("surface.canvas"), strokeWidth: 1.0, opacity: 0.12)
                    BernDraw.shape(&context, "ellipse", CGRect(x: 130.0, y: 64.0, width: 32.0, height: 32.0), corner: 8.0, fill: .role("accent"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 1.0)
                    BernDraw.shape(&context, "ellipse", CGRect(x: 143.0, y: 77.0, width: 6.0, height: 6.0), corner: 8.0, fill: .role("surface.canvas"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 1.0)
                }
                .frame(width: 220.0, height: 160.0)
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isImage)
                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("sleeve_art.0.0.0.label")))
            }
            .environment(\.colorScheme, .light)
            .background(BernAppearanceRegion(dark: false))
            SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                let _ = (v0, v1)
                BernDraw.shape(&context, "rounded", CGRect(x: 28.0, y: 22.0, width: 116.0, height: 116.0), corner: 16.0, fill: .role("accent"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 1.0)
                BernDraw.shape(&context, "rounded", CGRect(x: 28.0, y: 22.0, width: 116.0, height: 116.0), corner: 16.0, fill: .role("on_accent"), fade: "down", stroke: nil, strokeWidth: 1.0, opacity: 0.18)
                BernDraw.shape(&context, "capsule", CGRect(x: 44.0, y: 104.0, width: 54.0, height: 7.0), corner: 8.0, fill: .role("on_accent"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.8)
                BernDraw.shape(&context, "capsule", CGRect(x: 44.0, y: 117.0, width: 34.0, height: 7.0), corner: 8.0, fill: .role("on_accent"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.5)
            }
            .frame(width: 220.0, height: 160.0)
            .accessibilityHidden(true)
        }
    }
}

