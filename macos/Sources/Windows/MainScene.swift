// Window: main
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Root of the `main` window.
struct BernWindow0: View {
    @State private var context = BernWindowContext(kind: 0, kindID: "main", isSettings: false, sessions: [App_ShellDraft(), App_MainDraft(), App_SearchDraft()])
    @Environment(BernEngine.self) private var bernEngine
    @Environment(\.bernInert) private var bernInert
    private var bernWindow: BernWindowContext { context }
    private var session_ShellDraft: App_ShellDraft { context.session(App_ShellDraft.self) }
    private var session_MainDraft: App_MainDraft { context.session(App_MainDraft.self) }
    private var session_SearchDraft: App_SearchDraft { context.session(App_SearchDraft.self) }

    var body: some View {
        BernWindowRoot(context: context) {
            BernSearchPaletteHost {
                PlayerRoot()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .modifier(BernWindowBehavior(context: context, unified: true, idleAfter: nil, immersive: false, idleEnabled: true, landscape: nil, minWidth: 960.0, minHeight: 700.0))
        .modifier(BernThemeChoice(accent: BernAccents.color((App_Accent.enji).bernName), appearance: (bernEngine.module_enji_appearance).bernName, palette: "", fontFamily: bernEngine.module_enji_uiFont))
        .environment(context.session(App_ShellDraft.self))
        .environment(context.session(App_MainDraft.self))
        .environment(context.session(App_SearchDraft.self))
        .frame(minWidth: 960.0, minHeight: 700.0)
    }
}

