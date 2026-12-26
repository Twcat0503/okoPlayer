// View component: sign_in
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `sign_in` component.
struct AppView_sign_in: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernModal(id: "0.else.0", width: Double(((bernWindow.tv) ? (Int64(720)) : (((bernWindow.short) ? (Int64(640)) : (Int64(380)))))), height: nil) {
            SwiftUI.ZStack(alignment: .topTrailing) {
                if (bernWindow.short) && (!(bernWindow.tv)) {
                    BernRow(alignment: .center, spacing: 28.0) {
                        AppView_sign_in_picture()
                        SwiftUI.VStack(alignment: .leading, spacing: 16.0) {
                            BernImage(name: "assets/mark.png", label: BernText.string("sign_in.0.else.0.0.0.if0.0.1.0.label"), width: 36.0, height: 36.0, fit: .contain, aspect: nil, oneSize: true)
                            SwiftUI.Text(verbatim: BernText.string("sign_in.0.else.0.0.0.if0.0.1.1.content"))
                            .bernFont(style: "title3")
                            .bold(true)
                            AppView_sign_in_steps()
                        }
                    }
                    .padding(.horizontal, 28.0)
                    .padding(.vertical, 24.0)
                } else {
                    BernRow(alignment: .center) {
                        SwiftUI.Spacer(minLength: 0)
                        .layoutValue(key: BernRowSpacer.self, value: true)
                        SwiftUI.VStack(alignment: .center, spacing: 20.0) {
                            BernImage(name: "assets/mark.png", label: BernText.string("sign_in.0.else.0.0.0.else.0.1.0.label"), width: 44.0, height: 44.0, fit: .contain, aspect: nil, oneSize: true)
                            SwiftUI.Text(verbatim: BernText.string("sign_in.0.else.0.0.0.else.0.1.1.content"))
                            .bernFont(style: "title2")
                            .bold(true)
                            AppView_sign_in_code()
                        }
                        SwiftUI.Spacer(minLength: 0)
                        .layoutValue(key: BernRowSpacer.self, value: true)
                    }
                    .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(20)) : (Int64(32)))))
                    .padding(.vertical, 32.0)
                }
                SwiftUI.VStack(alignment: .leading) {
                    SwiftUI.Button(action: {
                        bernEngine.enjiCancelSignIn(from: bernWindow)
                    }) {
                        SwiftUI.Label(BernText.string("sign_in.0.else.0.0.1.0.label"), systemImage: "xmark")
                        .labelStyle(.iconOnly)
                    }
                    .bernButtonLook(.flat)
                    .bernDefaultTooltip(BernText.string("sign_in.0.else.0.0.1.0.label"))
                    .bernFeedback(BernStyles.iconButton)
                    .bernControl("sign_in.close_sign_in", role: "button", label: BernText.string("sign_in.0.else.0.0.1.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCancelSignIn(from: bernWindow) }))
                }
                .padding(14.0)
                BernKeyShortcut(shortcut: SwiftUI.KeyboardShortcut(.escape, modifiers: []), enabled: true) { bernEngine.enjiCancelSignIn(from: bernWindow) }
            }
        } presentation: { modal in
            AnyView(modal
            )
        }
    }
}

