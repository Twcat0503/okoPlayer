// View component: report_dialog
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `report_dialog` component.
struct AppView_report_dialog: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernModal(id: "0", width: 430.0, height: 720.0) {
            SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                BernRow(alignment: .center) {
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                    SwiftUI.Button(action: {
                        bernEngine.enjiCloseReport(from: bernWindow)
                    }) {
                        SwiftUI.Label(BernText.string("report_dialog.0.0.0.1.label"), systemImage: "xmark")
                        .labelStyle(.iconOnly)
                    }
                    .bernButtonLook(.flat)
                    .bernDefaultTooltip(BernText.string("report_dialog.0.0.0.1.label"))
                    .bernFeedback(BernStyles.iconButton)
                    .bernControl("report_dialog.close_report", role: "button", label: BernText.string("report_dialog.0.0.0.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCloseReport(from: bernWindow) }))
                }
                .padding(8.0)
                BernWebPage(url: BernText.text(bernEngine.module_enji_reportUrl), cookiesFile: BernText.text(bernEngine.module_enji_cookieFile), cookieDomain: BernText.text(bernEngine.module_enji_cookieDomain), userAgent: BernText.text(bernEngine.module_enji_reportAgent), contentMode: .mobile, closeOn: BernText.text(bernEngine.module_enji_reportClose), label: BernText.string("report_dialog.0.0.1.label")) { bernEngine.enjiCloseReport(from: bernWindow) }
            }
            BernKeyShortcut(shortcut: SwiftUI.KeyboardShortcut(.escape, modifiers: []), enabled: true) { bernEngine.enjiCloseReport(from: bernWindow) }
        } presentation: { modal in
            AnyView(modal
            )
        }
    }
}

