// Window: desktop_lyrics_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Root of the `desktop_lyrics_settings` window.
struct BernWindow1: View {
    @State private var context = BernWindowContext(kind: 1, kindID: "desktop_lyrics_settings", isSettings: false, sessions: [])
    @Environment(BernEngine.self) private var bernEngine
    @Environment(\.bernInert) private var bernInert
    private var bernWindow: BernWindowContext { context }

    var body: some View {
        BernWindowRoot(context: context) {
            BernSearchPaletteHost {
                AppView_desktop_lyrics_window()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }
        }
        .modifier(BernThemeChoice(accent: BernAccents.color((App_Accent.enji).bernName), appearance: (bernEngine.module_enji_appearance).bernName, palette: "", fontFamily: bernEngine.module_enji_uiFont))
    }
}

