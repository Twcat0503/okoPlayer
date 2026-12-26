// View component: album_actions
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `album_actions` component.
struct AppView_album_actions: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernRow(alignment: .center, spacing: 10.0) {
            if bernWindow.tv {
                SwiftUI.Button(action: {
                    bernEngine.enjiPlay(App_Source.album, Int64(0), from: bernWindow)
                }) {
                    SwiftUI.HStack(spacing: 6) {
                        SwiftUI.Image(systemName: "play.fill").frame(width: 16, height: 16).accessibilityHidden(true)
                        SwiftUI.Text(verbatim: BernText.string("album_actions.0.else.0.0.if0.0.label"))
                    }
                }
                .bernCapsuleControl(height: 36.0, prominent: true)
                .bernDefaultFocus()
                .disabled(!(!(bernEngine.module_enji_albumLoading)))
                .bernControl("album_actions.tv_play_album", role: "button", label: BernText.string("album_actions.0.else.0.0.if0.0.label"), enabled: !(bernEngine.module_enji_albumLoading), actions: BernControlActions(activate: { bernEngine.enjiPlay(App_Source.album, Int64(0), from: bernWindow) }))
            } else {
                SwiftUI.Button(action: {
                    bernEngine.enjiPlay(App_Source.album, Int64(0), from: bernWindow)
                }) {
                    SwiftUI.HStack(spacing: 6) {
                        SwiftUI.Image(systemName: "play.fill").frame(width: 16, height: 16).accessibilityHidden(true)
                        SwiftUI.Text(verbatim: BernText.string("album_actions.0.else.0.0.else.0.label"))
                    }
                }
                .bernCapsuleControl(height: 36.0, prominent: true)
                .disabled(!(!(bernEngine.module_enji_albumLoading)))
                .bernControl("album_actions.play_album", role: "button", label: BernText.string("album_actions.0.else.0.0.else.0.label"), enabled: !(bernEngine.module_enji_albumLoading), actions: BernControlActions(activate: { bernEngine.enjiPlay(App_Source.album, Int64(0), from: bernWindow) }))
            }
            SwiftUI.Button(action: {
                bernEngine.enjiShuffle(App_Source.album, from: bernWindow)
            }) {
                SwiftUI.HStack(spacing: 6) {
                    SwiftUI.Image(systemName: "shuffle").frame(width: 16, height: 16).accessibilityHidden(true)
                    SwiftUI.Text(verbatim: BernText.string("album_actions.0.else.0.1.label"))
                }
            }
            .bernCapsuleControl(height: 36.0, prominent: false)
            .disabled(!(!(bernEngine.module_enji_albumLoading)))
            .bernControl("album_actions.shuffle_album", role: "button", label: BernText.string("album_actions.0.else.0.1.label"), enabled: !(bernEngine.module_enji_albumLoading), actions: BernControlActions(activate: { bernEngine.enjiShuffle(App_Source.album, from: bernWindow) }))
        }
    }
}

