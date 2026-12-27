// View component: sign_in_steps
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `sign_in_steps` component.
struct AppView_sign_in_steps: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
            if (bernEngine.module_enji_savesCode) && (true) {
                SwiftUI.VStack(alignment: .center, spacing: 10.0) {
                    if bernEngine.module_enji_codeSaved {
                        SwiftUI.Button(action: {
                            bernEngine.enjiSaveSignInCode(from: bernWindow)
                        }) {
                            SwiftUI.HStack(spacing: 6) {
                                SwiftUI.Image(systemName: "checkmark.circle").frame(width: 16, height: 16).accessibilityHidden(true)
                                SwiftUI.Text(verbatim: BernText.string("sign_in_steps.0.0.if0.0.0.if0.0.label"))
                            }
                        }
                        .bernCapsuleControl(height: 40.0, prominent: false)
                        .disabled(!(false))
                        .bernControl("sign_in_steps.code_saved", role: "button", label: BernText.string("sign_in_steps.0.0.if0.0.0.if0.0.label"), enabled: false, actions: BernControlActions(activate: { bernEngine.enjiSaveSignInCode(from: bernWindow) }))
                    } else {
                        SwiftUI.Button(action: {
                            bernEngine.enjiSaveSignInCode(from: bernWindow)
                        }) {
                            SwiftUI.HStack(spacing: 6) {
                                SwiftUI.Image(systemName: "arrow.down.circle").frame(width: 16, height: 16).accessibilityHidden(true)
                                SwiftUI.Text(verbatim: BernText.string("sign_in_steps.0.0.if0.0.0.else.0.label"))
                            }
                        }
                        .bernCapsuleControl(height: 40.0, prominent: true)
                        .disabled(!((bernEngine.module_enji_login) == (App_Login.waiting)))
                        .bernControl("sign_in_steps.save_code", role: "button", label: BernText.string("sign_in_steps.0.0.if0.0.0.else.0.label"), enabled: (bernEngine.module_enji_login) == (App_Login.waiting), actions: BernControlActions(activate: { bernEngine.enjiSaveSignInCode(from: bernWindow) }))
                    }
                    if (bernEngine.module_enji_saveError) != ("") {
                        SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_saveError))
                        .bernFont(style: "footnote")
                        .lineLimit(2)
                        .truncationMode(.tail)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(BernColor.role("status.error").color)
                    }
                    SwiftUI.Text(verbatim: BernText.string("sign_in_steps.0.0.if0.0.2.content"))
                    .bernFont(style: "footnote")
                    .lineLimit(2)
                    .truncationMode(.tail)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)
                }
            } else {
                SwiftUI.HStack(spacing: 16.0) {
                    SwiftUI.Label(BernText.string("sign_in_steps.0.0.else.0.1.title"), systemImage: "iphone")
                    .bernFont(style: "caption")
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    SwiftUI.Label(BernText.string("sign_in_steps.0.0.else.0.2.title"), systemImage: "qrcode.viewfinder")
                    .bernFont(style: "caption")
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    SwiftUI.Label(BernText.string("sign_in_steps.0.0.else.0.3.title"), systemImage: "checkmark.circle")
                    .bernFont(style: "caption")
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                }
            }
        }
    }
}

