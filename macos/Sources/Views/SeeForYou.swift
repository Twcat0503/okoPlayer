// View component: see_for_you
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `see_for_you` component.
struct AppView_see_for_you: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_ShellDraft.self) private var session_ShellDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        if bernEngine.module_recommend_available {
            SwiftUI.Button(action: {
                session_ShellDraft.page = App_Page.home
            }) {
                SwiftUI.HStack(spacing: 6) {
                    SwiftUI.Image(systemName: "sparkles").frame(width: 16, height: 16).accessibilityHidden(true)
                    SwiftUI.Text(verbatim: BernText.string("see_for_you.0.if0.0.label"))
                }
            }
            .bernCapsuleControl(height: 40.0, prominent: false)
            .bernControl("see_for_you.go_for_you", role: "button", label: BernText.string("see_for_you.0.if0.0.label"), enabled: true, actions: BernControlActions(activate: { session_ShellDraft.page = App_Page.home }))
        }
    }
}

