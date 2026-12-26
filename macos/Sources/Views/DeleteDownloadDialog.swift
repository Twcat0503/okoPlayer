// View component: delete_download_dialog
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `delete_download_dialog` component.
struct AppView_delete_download_dialog: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernModal(id: "0.else.0", width: 360.0, height: nil) {
            SwiftUI.VStack(alignment: .leading, spacing: 16.0) {
                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                    SwiftUI.Text(verbatim: BernText.string("delete_download_dialog.0.else.0.0.0.0.content"))
                    .bernFont(style: "title3")
                    .bold(true)
                    SwiftUI.Text(verbatim: BernText.format("delete_download_dialog.0.else.0.0.0.1.content", ["title": BernText.arg(bernEngine.module_enji_deleteDownloadTitle)]))
                    .bernFont(style: "subheadline")
                    .foregroundStyle(.secondary)
                }
                BernRow(alignment: .center, spacing: 10.0) {
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                    SwiftUI.Button(action: {
                        bernEngine.enjiCancelDeleteDownload(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("delete_download_dialog.0.else.0.0.1.1.label"))
                    }
                    .bernButtonLook(.secondary)
                    .bernControl("delete_download_dialog.cancel_delete_download", role: "button", label: BernText.string("delete_download_dialog.0.else.0.0.1.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCancelDeleteDownload(from: bernWindow) }))
                    SwiftUI.Button(role: .destructive, action: {
                        bernEngine.enjiConfirmDeleteDownload(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("delete_download_dialog.0.else.0.0.1.2.label"))
                    }
                    .bernButtonLook(.prominent)
                    .bernControl("delete_download_dialog.confirm_delete_download", role: "button", label: BernText.string("delete_download_dialog.0.else.0.0.1.2.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiConfirmDeleteDownload(from: bernWindow) }))
                }
            }
            .padding(22.0)
            BernKeyShortcut(shortcut: SwiftUI.KeyboardShortcut(.escape, modifiers: []), enabled: true) { bernEngine.enjiCancelDeleteDownload(from: bernWindow) }
        } presentation: { modal in
            AnyView(modal
            )
        }
    }
}

