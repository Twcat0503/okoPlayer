// View component: mini_info_strip
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `mini_info_strip` component.
struct AppView_mini_info_strip: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernLayers(alignment: .center, height: 26.0, fillsWidth: true) {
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
            BernRow(alignment: .center, spacing: 4.0) {
                SwiftUI.Spacer(minLength: 0)
                .layoutValue(key: BernRowSpacer.self, value: true)
                if let song = bernEngine.module_enji_current {
                    SwiftUI.Text(verbatim: BernText.text(song.name))
                    .bernFont(style: "body", size: 12.0, family: bernEngine.module_enji_trackFont)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    if (song.artists) != ("") {
                        SwiftUI.Text(verbatim: BernText.format("mini_info_strip.0.1.1.then.1.if0.0.content", ["artists": BernText.arg(song.artists)]))
                        .bernFont(style: "body", size: 12.0, family: bernEngine.module_enji_trackFont)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .foregroundStyle(.secondary)
                    }
                } else {
                    SwiftUI.Text(verbatim: BernText.string("mini_info_strip.0.1.1.else.0.content"))
                    .bernFont(style: "body", size: 12.0)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .foregroundStyle(.tertiary)
                }
                SwiftUI.Spacer(minLength: 0)
                .layoutValue(key: BernRowSpacer.self, value: true)
            }
            .padding(.horizontal, 12.0)
        }
        .frame(width: nil, height: 26.0)
    }
}

