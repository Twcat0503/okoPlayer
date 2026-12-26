// View component: mini_cover
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `mini_cover` component.
struct AppView_mini_cover: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ZStack(alignment: .center) {
            if let song = bernEngine.module_enji_current {
                BernImage(url: (song.cover).url, label: nil, width: 38.0, height: 38.0, fit: .cover, aspect: nil, oneSize: true)
                .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 6.0, style: .continuous))
                SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                    let _ = (v0, v1)
                    BernDraw.shape(&context, "rounded", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 6.0, fill: nil, fade: nil, stroke: .role("control.border"), strokeWidth: 1.0, opacity: 1.0)
                }
                .frame(width: 38.0, height: 38.0)
                .accessibilityHidden(true)
            } else {
                SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                    let _ = (v0, v1)
                    BernDraw.shape(&context, "rounded", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 6.0, fill: .role("accent"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.14)
                    BernDraw.shape(&context, "rounded", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 6.0, fill: nil, fade: nil, stroke: .role("accent"), strokeWidth: 1.0, opacity: 0.3)
                }
                .frame(width: 38.0, height: 38.0)
                .accessibilityHidden(true)
                SwiftUI.Label(BernText.string("mini_cover.0.0.else.1.title"), systemImage: "music.note")
                .labelStyle(.iconOnly)
                .font(.system(size: 16.0))
                .foregroundStyle(BernColor.role("accent").color)
            }
        }
        .frame(width: 38.0, height: 38.0)
    }
}

