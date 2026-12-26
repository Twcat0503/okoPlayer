// View component: mini_lyric_strip
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `mini_lyric_strip` component.
struct AppView_mini_lyric_strip: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernLayers(alignment: .center, height: 28.0, fillsWidth: true) {
            if bernEngine.module_enji_miniWindowBlur {
                SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                    let _ = (v0, v1)
                    BernDraw.shape(&context, "rounded", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 6.0, fill: .role("surface.panel"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.8)
                    BernDraw.shape(&context, "rounded", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 6.0, fill: nil, fade: nil, stroke: .role("control.border"), strokeWidth: 1.0, opacity: 1.0)
                }
                .frame(width: nil, height: nil).frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityHidden(true)
                .bernFillsLayers()
            } else {
                SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                    let _ = (v0, v1)
                    BernDraw.shape(&context, "rounded", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 6.0, fill: .role("surface.panel"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.98)
                    BernDraw.shape(&context, "rounded", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 6.0, fill: nil, fade: nil, stroke: .role("control.border"), strokeWidth: 1.0, opacity: 1.0)
                }
                .frame(width: nil, height: nil).frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityHidden(true)
                .bernFillsLayers()
            }
            BernRow(alignment: .center) {
                BernMarquee(duration: Double(bernEngine.module_enji_miniLyricDuration), phase: 0.0, paused: !(bernEngine.module_enji_playing), opacity: 1.0, mode: .overflow, align: .center, resetKey: String(describing: bernEngine.module_enji_miniLyricKey)) {
                    SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_miniLyricText))
                    .bernFont(style: "body", size: Double(bernEngine.module_enji_miniLyricSize), family: bernEngine.module_enji_lyricFont)
                    .bold(true)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .bernTextEffect(bernEngine.module_enji_miniLyricEffectName)
                    .opacity(min(max(Double(bernEngine.module_enji_miniLyricOpacity), 0), 1))
                }
            }
            .padding(.horizontal, 12.0)
        }
        .frame(width: nil, height: 28.0)
    }
}

