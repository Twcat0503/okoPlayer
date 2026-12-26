// View component: user_card
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `user_card` component.
struct AppView_user_card: View {
    let user: App_User
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .center, spacing: 8.0) {
            SwiftUI.Button(action: {
                bernEngine.enjiOpenUser(user.id, from: bernWindow)
            }) {
                BernImage(url: (user.avatar).url, label: nil, width: nil, height: nil, fit: .cover, aspect: 1.0, decodeMax: 282.0)
                .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 500.0, style: .continuous))
            }
            .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonCard))
            .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(user.nickname)))
            .bernControl("user_card.open_user", role: "button", label: BernText.text(user.nickname), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiOpenUser(user.id, from: bernWindow) }))
            SwiftUI.Text(verbatim: BernText.text(user.nickname))
            .bernFont(style: "callout")
            .lineLimit(1)
            .truncationMode(.tail)
            SwiftUI.Text(verbatim: BernText.text(user.signature))
            .bernFont(style: "caption")
            .lineLimit(1)
            .truncationMode(.tail)
            .foregroundStyle(.secondary)
        }
        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
    }
}

