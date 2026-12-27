// View component: delete_dialog
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `delete_dialog` component.
struct AppView_delete_dialog: View {
    let list: App_Playlist
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernModal(id: "0.else.0", width: 360.0, height: nil) {
            SwiftUI.VStack(alignment: .leading, spacing: 16.0) {
                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                    SwiftUI.Text(verbatim: BernText.format("delete_dialog.0.else.0.0.0.0.content", ["name": BernText.arg(list.name)]))
                    .bernFont(style: "title3")
                    .bold(true)
                    SwiftUI.Text(verbatim: BernText.string("delete_dialog.0.else.0.0.0.1.content"))
                    .bernFont(style: "subheadline")
                    .foregroundStyle(.secondary)
                }
                BernRow(alignment: .center, spacing: 12.0) {
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                    SwiftUI.Button(action: {
                        bernEngine.enjiCancelDelete(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("delete_dialog.0.else.0.0.1.1.label"))
                    }
                    .bernButtonLook(.secondary)
                    .bernControl("delete_dialog.cancel_delete", role: "button", label: BernText.string("delete_dialog.0.else.0.0.1.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCancelDelete(from: bernWindow) }))
                    SwiftUI.Button(role: .destructive, action: {
                        bernEngine.enjiConfirmDelete(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("delete_dialog.0.else.0.0.1.2.label"))
                    }
                    .bernButtonLook(.prominent)
                    .bernControl("delete_dialog.confirm_delete", role: "button", label: BernText.string("delete_dialog.0.else.0.0.1.2.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiConfirmDelete(from: bernWindow) }))
                }
            }
            .padding(24.0)
            BernKeyShortcut(shortcut: SwiftUI.KeyboardShortcut(.escape, modifiers: []), enabled: true) { bernEngine.enjiCancelDelete(from: bernWindow) }
        } presentation: { modal in
            AnyView(modal
            )
        }
    }
}

