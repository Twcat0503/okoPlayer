// Window: mini
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Root of the `mini` window.
struct BernWindow2: View {
    @State private var context = BernWindowContext(kind: 2, kindID: "mini", isSettings: false, sessions: [App_MiniDraft()])
    @Environment(BernEngine.self) private var bernEngine
    @Environment(\.bernInert) private var bernInert
    private var bernWindow: BernWindowContext { context }
    private var session_MiniDraft: App_MiniDraft { context.session(App_MiniDraft.self) }

    var body: some View {
        BernWindowRoot(context: context) {
            BernSearchPaletteHost {
                if (!(bernWindow.tv)) && (true) {
                    AppView_mini_window()
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .modifier(BernWindowBehavior(context: context, unified: false, borderless: true, idleAfter: nil, immersive: false, idleEnabled: true, landscape: nil, minWidth: 304.0, minHeight: 48.0, maxWidth: 640.0, resizable: .horizontal, dynamicHeight: Double(bernEngine.module_enji_miniHeight), alwaysOnTop: true, skipTaskbar: true, backdrop: bernEngine.module_enji_miniBackdrop, appearance: bernEngine.module_enji_miniAppearance, persistFrame: true, hoverLeaveDelay: 0.14))
        .background {
            SwiftUI.ZStack {
                BernAttachedHost3(hostContext: context)
                BernAttachedHost4(hostContext: context)
            }
        }
        .modifier(BernThemeChoice(accent: BernAccents.color((App_Accent.enji).bernName), appearance: (bernEngine.module_enji_appearance).bernName, palette: "", fontFamily: bernEngine.module_enji_uiFont))
        .environment(context.session(App_MiniDraft.self))
        .frame(minWidth: 304.0)
    }
}

