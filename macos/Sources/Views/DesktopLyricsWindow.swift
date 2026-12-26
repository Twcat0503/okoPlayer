// View component: desktop_lyrics_window
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `desktop_lyrics_window` component.
struct AppView_desktop_lyrics_window: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ZStack(alignment: .center) {
            SwiftUI.Form {
                AppView_desktop_lyric_type()
            }
            .formStyle(.grouped)
            .environment(\.bernInForm, true)
            .bernScrollContentBackgroundHidden()
        }
        .transformEnvironment(\.bernReduceMotion) { $0 = $0 || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) }
    }
}

