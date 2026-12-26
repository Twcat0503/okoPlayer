// View component: turntable_art
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `turntable_art` component.
struct AppView_turntable_art: View {
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ZStack(alignment: .center) {
            SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                let _ = (v0, v1)
                BernDraw.shape(&context, "rounded", CGRect(x: 26.0, y: 16.0, width: 168.0, height: 128.0), corner: 20.0, fill: .role("surface.raised"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 1.0)
                BernDraw.shape(&context, "rounded", CGRect(x: 26.0, y: 16.0, width: 168.0, height: 128.0), corner: 20.0, fill: nil, fade: nil, stroke: .role("control.border"), strokeWidth: 1.0, opacity: 1.0)
                BernDraw.shape(&context, "ellipse", CGRect(x: 162.0, y: 28.0, width: 18.0, height: 18.0), corner: 8.0, fill: .role("fill.strong"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 1.0)
                BernDraw.shape(&context, "capsule", CGRect(x: 168.0, y: 38.0, width: 6.0, height: 72.0), corner: 8.0, fill: .role("text.secondary"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.55)
                BernDraw.shape(&context, "rounded", CGRect(x: 163.0, y: 104.0, width: 16.0, height: 20.0), corner: 4.0, fill: .role("text.secondary"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.7)
            }
            .frame(width: 220.0, height: 160.0)
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isImage)
            .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("turntable_art.0.0.label")))
            SwiftUI.ZStack(alignment: .center) {
                SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                    let _ = (v0, v1)
                    BernDraw.shape(&context, "ellipse", CGRect(x: 40.0, y: 26.0, width: 108.0, height: 108.0), corner: 8.0, fill: .role("text.primary"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.92)
                    BernDraw.shape(&context, "ellipse", CGRect(x: 51.0, y: 37.0, width: 86.0, height: 86.0), corner: 8.0, fill: nil, fade: nil, stroke: .role("surface.canvas"), strokeWidth: 1.0, opacity: 0.16)
                    BernDraw.shape(&context, "ellipse", CGRect(x: 62.0, y: 48.0, width: 64.0, height: 64.0), corner: 8.0, fill: nil, fade: nil, stroke: .role("surface.canvas"), strokeWidth: 1.0, opacity: 0.12)
                    BernDraw.shape(&context, "ellipse", CGRect(x: 78.0, y: 64.0, width: 32.0, height: 32.0), corner: 8.0, fill: .role("accent"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 1.0)
                    BernDraw.shape(&context, "ellipse", CGRect(x: 91.0, y: 77.0, width: 6.0, height: 6.0), corner: 8.0, fill: .role("surface.canvas"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 1.0)
                }
                .frame(width: 220.0, height: 160.0)
                .accessibilityHidden(true)
            }
            .environment(\.colorScheme, .light)
            .background(BernAppearanceRegion(dark: false))
        }
    }
}

