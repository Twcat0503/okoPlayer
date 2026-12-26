// Window: mini_info
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Root of the `mini_info` window.
struct BernWindow4: View {
    let context: BernWindowContext
    @Environment(BernEngine.self) private var bernEngine
    @Environment(\.bernInert) private var bernInert
    private var bernWindow: BernWindowContext { context }

    var body: some View {
        BernWindowRoot(context: context) {
            BernSearchPaletteHost {
                if (!(bernWindow.tv)) && (true) {
                    AppView_mini_info_strip()
                }
            }
        }
        .modifier(BernThemeChoice(accent: BernAccents.color((App_Accent.enji).bernName), appearance: (bernEngine.module_enji_appearance).bernName, palette: "", fontFamily: bernEngine.module_enji_uiFont))
    }
}

/// Hosts the attached `mini_info` strip panel on its parent window.
struct BernAttachedHost4: View {
    let hostContext: BernWindowContext
    @State private var context = BernWindowContext(kind: 4, kindID: "mini_info", isSettings: false, isAttached: true, sessions: [])
    @Environment(BernEngine.self) private var bernEngine
    private var bernWindow: BernWindowContext { hostContext }

    var body: some View {
        BernAttachedPanelBridge(hostContext: hostContext, attachedContext: context, edge: .bottom, gap: 3.0, inset: 2.0, explicitHeight: 26.0, minHeight: nil, passThrough: true, noActivate: true, shown: ((bernWindow.hovered) && (!(bernEngine.module_enji_miniVolumeOpen))) && (!(bernEngine.module_enji_miniPlaylistOpen)), backdrop: bernEngine.module_enji_miniBackdrop, appearance: bernEngine.module_enji_miniAppearance) {
            BernWindow4(context: context)
                .environment(BernEngine.shared)
        }
        .frame(width: 0, height: 0)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

