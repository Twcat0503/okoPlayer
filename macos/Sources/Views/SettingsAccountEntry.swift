// View component: settings_account_entry
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `settings_account_entry` component.
struct AppView_settings_account_entry: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        if (bernEngine.module_enji_login) == (App_Login.`in`) {
            SwiftUI.Button(action: {
                bernEngine.enjiOpenAccount(from: bernWindow)
            }) {
                BernRow(alignment: .center, spacing: 14.0) {
                    BernImage(url: (bernEngine.module_enji_avatar).url, label: nil, width: 52.0, height: 52.0, fit: .cover, aspect: nil, oneSize: true)
                    .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 26.0, style: .continuous))
                    SwiftUI.Group {
                        SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                            SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_nickname))
                            .bernFont(style: "title3")
                            .bold(true)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            SwiftUI.Text(verbatim: BernText.string("settings_account_entry.0.if0.0.0.1.1.content"))
                            .bernFont(style: "caption")
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.Label(BernText.string("settings_account_entry.0.if0.0.0.3.0.title"), systemImage: "chevron.right")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 13.0))
                    }
                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                }
                .padding(16.0)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
            .accessibilityLabel(SwiftUI.Text(verbatim: BernText.format("settings_account_entry.0.if0.0.label", ["name": BernText.arg(bernEngine.module_enji_nickname)])))
            .bernControl("settings_account_entry.open_account", role: "button", label: BernText.format("settings_account_entry.0.if0.0.label", ["name": BernText.arg(bernEngine.module_enji_nickname)]), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiOpenAccount(from: bernWindow) }))
        } else {
            BernRow(alignment: .center, spacing: 14.0) {
                BernImage(name: "assets/mark.png", label: BernText.string("settings_account_entry.0.else.0.0.label"), width: 44.0, height: 44.0, fit: .contain, aspect: nil, oneSize: true)
                SwiftUI.Group {
                    SwiftUI.Text(verbatim: BernText.string("settings_account_entry.0.else.0.1.content"))
                    .bernFont(style: "headline")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SwiftUI.Button(action: {
                    bernEngine.enjiSignIn(from: bernWindow)
                }) {
                    SwiftUI.HStack(spacing: 6) {
                        SwiftUI.Image(systemName: "qrcode").frame(width: 16, height: 16).accessibilityHidden(true)
                        SwiftUI.Text(verbatim: BernText.string("settings_account_entry.0.else.0.3.label"))
                    }
                }
                .bernCapsuleControl(height: 32.0, prominent: true)
                .bernControl("settings_account_entry.settings_sign_in", role: "button", label: BernText.string("settings_account_entry.0.else.0.3.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSignIn(from: bernWindow) }))
            }
            .padding(16.0)
        }
    }
}

