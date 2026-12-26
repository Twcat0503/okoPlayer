// View component: artist_actions
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `artist_actions` component.
struct AppView_artist_actions: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernRow(alignment: .center, spacing: 10.0) {
            if bernWindow.tv {
                SwiftUI.Button(action: {
                    bernEngine.enjiPlay(App_Source.artist, Int64(0), from: bernWindow)
                }) {
                    SwiftUI.HStack(spacing: 6) {
                        SwiftUI.Image(systemName: "play.fill").frame(width: 16, height: 16).accessibilityHidden(true)
                        SwiftUI.Text(verbatim: BernText.string("artist_actions.0.else.0.0.if0.0.label"))
                    }
                }
                .bernCapsuleControl(height: 36.0, prominent: true)
                .bernDefaultFocus()
                .disabled(!(!(bernEngine.module_enji_artistLoading)))
                .bernControl("artist_actions.tv_play_artist", role: "button", label: BernText.string("artist_actions.0.else.0.0.if0.0.label"), enabled: !(bernEngine.module_enji_artistLoading), actions: BernControlActions(activate: { bernEngine.enjiPlay(App_Source.artist, Int64(0), from: bernWindow) }))
            } else {
                SwiftUI.Button(action: {
                    bernEngine.enjiPlay(App_Source.artist, Int64(0), from: bernWindow)
                }) {
                    SwiftUI.HStack(spacing: 6) {
                        SwiftUI.Image(systemName: "play.fill").frame(width: 16, height: 16).accessibilityHidden(true)
                        SwiftUI.Text(verbatim: BernText.string("artist_actions.0.else.0.0.else.0.label"))
                    }
                }
                .bernCapsuleControl(height: 36.0, prominent: true)
                .disabled(!(!(bernEngine.module_enji_artistLoading)))
                .bernControl("artist_actions.play_artist", role: "button", label: BernText.string("artist_actions.0.else.0.0.else.0.label"), enabled: !(bernEngine.module_enji_artistLoading), actions: BernControlActions(activate: { bernEngine.enjiPlay(App_Source.artist, Int64(0), from: bernWindow) }))
            }
            SwiftUI.Button(action: {
                bernEngine.enjiShuffle(App_Source.artist, from: bernWindow)
            }) {
                SwiftUI.HStack(spacing: 6) {
                    SwiftUI.Image(systemName: "shuffle").frame(width: 16, height: 16).accessibilityHidden(true)
                    SwiftUI.Text(verbatim: BernText.string("artist_actions.0.else.0.1.label"))
                }
            }
            .bernCapsuleControl(height: 36.0, prominent: false)
            .disabled(!(!(bernEngine.module_enji_artistLoading)))
            .bernControl("artist_actions.shuffle_artist", role: "button", label: BernText.string("artist_actions.0.else.0.1.label"), enabled: !(bernEngine.module_enji_artistLoading), actions: BernControlActions(activate: { bernEngine.enjiShuffle(App_Source.artist, from: bernWindow) }))
        }
    }
}

