// View component: mini_volume_strip
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `mini_volume_strip` component.
struct AppView_mini_volume_strip: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
            SwiftUI.Divider()
            BernLayers(alignment: .center, height: 33.0, fillsWidth: true) {
                SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                    let _ = (v0, v1)
                    BernDraw.shape(&context, "rect", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 8.0, fill: .role("fill.subtle"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.45)
                }
                .frame(width: nil, height: nil).frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityHidden(true)
                .bernFillsLayers()
                BernRow(alignment: .center, spacing: 8.0, fillsHeight: true) {
                    if (bernEngine.module_enji_volume) < (Double(1.0)) {
                        SwiftUI.Button(action: {
                            bernEngine.enjiToggleMute(from: bernWindow)
                        }) {
                            SwiftUI.Label(BernText.string("mini_volume_strip.0.1.1.0.if0.0.label"), systemImage: "speaker.slash.fill")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 13.0))
                        }
                        .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtn, square: 26.0))
                        .bernDefaultTooltip(BernText.string("mini_volume_strip.0.1.1.0.if0.0.label"))
                        .bernControl("mini_volume_strip.mini_win_unmute", role: "button", label: BernText.string("mini_volume_strip.0.1.1.0.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMute(from: bernWindow) }))
                    } else if (bernEngine.module_enji_volume) < (Double(50.0)) {
                        SwiftUI.Button(action: {
                            bernEngine.enjiToggleMute(from: bernWindow)
                        }) {
                            SwiftUI.Label(BernText.string("mini_volume_strip.0.1.1.0.if1.0.label"), systemImage: "speaker.fill")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 13.0))
                        }
                        .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtn, square: 26.0))
                        .bernDefaultTooltip(BernText.string("mini_volume_strip.0.1.1.0.if1.0.label"))
                        .bernControl("mini_volume_strip.mini_win_mute_low", role: "button", label: BernText.string("mini_volume_strip.0.1.1.0.if1.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMute(from: bernWindow) }))
                    } else {
                        SwiftUI.Button(action: {
                            bernEngine.enjiToggleMute(from: bernWindow)
                        }) {
                            SwiftUI.Label(BernText.string("mini_volume_strip.0.1.1.0.else.0.label"), systemImage: "speaker.wave.2")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 13.0))
                        }
                        .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtn, square: 26.0))
                        .bernDefaultTooltip(BernText.string("mini_volume_strip.0.1.1.0.else.0.label"))
                        .bernControl("mini_volume_strip.mini_win_mute_high", role: "button", label: BernText.string("mini_volume_strip.0.1.1.0.else.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMute(from: bernWindow) }))
                    }
                    BernControlledSlider(value: bernEngine.module_enji_volume, minimum: 0.0, maximum: 100.0, step: 1.0, label: BernText.string("mini_volume_strip.0.1.1.1.label"), labelHidden: true, continuous: true, commit: { newValue in bernEngine.enjiSetVolume(newValue, from: bernWindow) })
                    .bernControl("mini_volume_strip.mini_win_volume_slider", role: "slider", label: BernText.string("mini_volume_strip.0.1.1.1.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetVolume(newValue, from: bernWindow) }, value: { BernText.text(bernEngine.module_enji_volume) }))
                    SwiftUI.VStack(alignment: .trailing) {
                        SwiftUI.Text(verbatim: BernText.format("mini_volume_strip.0.1.1.2.0.content", ["value": BernText.arg(bernEngine.module_enji_volume)]))
                        .bernFont(style: "body", size: 11.0)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .foregroundStyle(.secondary)
                    }
                    .frame(width: 34.0, height: nil, alignment: .topTrailing)
                }
                .padding(.horizontal, 12.0)
                .frame(width: nil, height: 33.0, alignment: .leading)
            }
            .frame(width: nil, height: 33.0)
            .modifier(BernPointerEvents(doubleTap: nil, wheelUp: { bernEngine.enjiStepVolume(true, from: bernWindow) }, wheelDown: { bernEngine.enjiStepVolume(false, from: bernWindow) }, hover: nil, hoverDelay: 0.0, shaped: true))
        }
        .frame(width: nil, height: 34.0, alignment: .topLeading)
    }
}

