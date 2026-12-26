// View component: mini_volume_button
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `mini_volume_button` component.
struct AppView_mini_volume_button: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ZStack(alignment: .center) {
            if bernEngine.module_enji_miniVolumeOpen {
                SwiftUI.ZStack(alignment: .center) {
                    if (bernEngine.module_enji_volume) < (Double(1.0)) {
                        SwiftUI.Button(action: {
                            bernEngine.enjiToggleMiniVolume(from: bernWindow)
                        }) {
                            SwiftUI.Label(BernText.string("mini_volume_button.0.0.if0.0.0.if0.0.label"), systemImage: "speaker.slash.fill")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 13.0))
                        }
                        .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtnOn, square: 26.0))
                        .bernDefaultTooltip(BernText.string("mini_volume_button.0.0.if0.0.0.if0.0.label"))
                        .bernControl("mini_volume_button.mini_win_vol_on_muted", role: "button", label: BernText.string("mini_volume_button.0.0.if0.0.0.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMiniVolume(from: bernWindow) }))
                    } else if (bernEngine.module_enji_volume) < (Double(50.0)) {
                        SwiftUI.Button(action: {
                            bernEngine.enjiToggleMiniVolume(from: bernWindow)
                        }) {
                            SwiftUI.Label(BernText.string("mini_volume_button.0.0.if0.0.0.if1.0.label"), systemImage: "speaker.fill")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 13.0))
                        }
                        .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtnOn, square: 26.0))
                        .bernDefaultTooltip(BernText.string("mini_volume_button.0.0.if0.0.0.if1.0.label"))
                        .bernControl("mini_volume_button.mini_win_vol_on_low", role: "button", label: BernText.string("mini_volume_button.0.0.if0.0.0.if1.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMiniVolume(from: bernWindow) }))
                    } else {
                        SwiftUI.Button(action: {
                            bernEngine.enjiToggleMiniVolume(from: bernWindow)
                        }) {
                            SwiftUI.Label(BernText.string("mini_volume_button.0.0.if0.0.0.else.0.label"), systemImage: "speaker.wave.2")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 13.0))
                        }
                        .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtnOn, square: 26.0))
                        .bernDefaultTooltip(BernText.string("mini_volume_button.0.0.if0.0.0.else.0.label"))
                        .bernControl("mini_volume_button.mini_win_vol_on_high", role: "button", label: BernText.string("mini_volume_button.0.0.if0.0.0.else.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMiniVolume(from: bernWindow) }))
                    }
                }
                .frame(width: 26.0, height: 26.0)
                .modifier(BernSurface(style: BernStyles.stackMiniBtnActive))
            } else if (bernEngine.module_enji_volume) < (Double(1.0)) {
                SwiftUI.Button(action: {
                    bernEngine.enjiToggleMiniVolume(from: bernWindow)
                }) {
                    SwiftUI.Label(BernText.string("mini_volume_button.0.0.if1.0.label"), systemImage: "speaker.slash.fill")
                    .labelStyle(.iconOnly)
                    .font(.system(size: 13.0))
                }
                .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtn, square: 26.0))
                .bernDefaultTooltip(BernText.string("mini_volume_button.0.0.if1.0.label"))
                .bernControl("mini_volume_button.mini_win_vol_muted", role: "button", label: BernText.string("mini_volume_button.0.0.if1.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMiniVolume(from: bernWindow) }))
            } else if (bernEngine.module_enji_volume) < (Double(50.0)) {
                SwiftUI.Button(action: {
                    bernEngine.enjiToggleMiniVolume(from: bernWindow)
                }) {
                    SwiftUI.Label(BernText.string("mini_volume_button.0.0.if2.0.label"), systemImage: "speaker.fill")
                    .labelStyle(.iconOnly)
                    .font(.system(size: 13.0))
                }
                .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtn, square: 26.0))
                .bernDefaultTooltip(BernText.string("mini_volume_button.0.0.if2.0.label"))
                .bernControl("mini_volume_button.mini_win_vol_low", role: "button", label: BernText.string("mini_volume_button.0.0.if2.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMiniVolume(from: bernWindow) }))
            } else {
                SwiftUI.Button(action: {
                    bernEngine.enjiToggleMiniVolume(from: bernWindow)
                }) {
                    SwiftUI.Label(BernText.string("mini_volume_button.0.0.else.0.label"), systemImage: "speaker.wave.2")
                    .labelStyle(.iconOnly)
                    .font(.system(size: 13.0))
                }
                .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtn, square: 26.0))
                .bernDefaultTooltip(BernText.string("mini_volume_button.0.0.else.0.label"))
                .bernControl("mini_volume_button.mini_win_vol_high", role: "button", label: BernText.string("mini_volume_button.0.0.else.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMiniVolume(from: bernWindow) }))
            }
        }
        .frame(width: 26.0, height: 26.0)
        .modifier(BernPointerEvents(doubleTap: nil, wheelUp: { bernEngine.enjiStepVolume(true, from: bernWindow) }, wheelDown: { bernEngine.enjiStepVolume(false, from: bernWindow) }, hover: nil, hoverDelay: 0.0, shaped: true))
    }
}

