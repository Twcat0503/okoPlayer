// View component: naming_dialog
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `naming_dialog` component.
struct AppView_naming_dialog: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernModal(id: "0.else.0", width: 360.0, height: nil) {
            SwiftUI.VStack(alignment: .leading, spacing: 16.0) {
                SwiftUI.Text(verbatim: BernText.string("naming_dialog.0.else.0.0.0.content"))
                .bernFont(style: "title3")
                .bold(true)
                SwiftUI.TextField(text: SwiftUI.Binding(get: { session_MainDraft.newName }, set: { session_MainDraft.newName = $0 }), prompt: SwiftUI.Text(verbatim: BernText.string("naming_dialog.0.else.0.0.1.prompt"))) {
                    SwiftUI.Text(verbatim: BernText.string("naming_dialog.0.else.0.0.1.label"))
                }
                .labelsHidden()
                .onSubmit { bernEngine.enjiCreatePlaylist(session_MainDraft.newName, from: bernWindow); session_MainDraft.newName = ""; bernEndEditing() }
                .modifier(BernComposerFocus())
                .bernControl("naming_dialog.new_name", role: "text_input", label: BernText.string("naming_dialog.0.else.0.0.1.label"), actions: BernControlActions(edit: { session_MainDraft.newName = $0 }, submit: { bernEngine.enjiCreatePlaylist(session_MainDraft.newName, from: bernWindow); session_MainDraft.newName = ""; bernEndEditing() }, value: { session_MainDraft.newName }))
                BernRow(alignment: .center, spacing: 12.0) {
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                    SwiftUI.Button(action: {
                        bernEngine.enjiCancelNaming(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("naming_dialog.0.else.0.0.2.1.label"))
                    }
                    .bernButtonLook(.secondary)
                    .bernControl("naming_dialog.cancel_naming", role: "button", label: BernText.string("naming_dialog.0.else.0.0.2.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCancelNaming(from: bernWindow) }))
                    SwiftUI.Button(action: {
                        bernEngine.enjiCreatePlaylist(session_MainDraft.newName, from: bernWindow); session_MainDraft.newName = ""; bernEndEditing()
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("naming_dialog.0.else.0.0.2.2.label"))
                    }
                    .bernButtonLook(.prominent)
                    .disabled(!((session_MainDraft.newName) != ("")))
                    .bernControl("naming_dialog.create_playlist", role: "button", label: BernText.string("naming_dialog.0.else.0.0.2.2.label"), enabled: (session_MainDraft.newName) != (""), actions: BernControlActions(activate: { bernEngine.enjiCreatePlaylist(session_MainDraft.newName, from: bernWindow); session_MainDraft.newName = ""; bernEndEditing() }))
                }
            }
            .padding(24.0)
            BernKeyShortcut(shortcut: SwiftUI.KeyboardShortcut(.escape, modifiers: []), enabled: true) { bernEngine.enjiCancelNaming(from: bernWindow) }
        } presentation: { modal in
            AnyView(modal
            )
        }
    }
}

