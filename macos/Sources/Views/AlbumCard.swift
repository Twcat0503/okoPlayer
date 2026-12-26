// View component: album_card
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `album_card` component.
struct AppView_album_card: View {
    let album: App_Album
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
            SwiftUI.Button(action: {
                bernEngine.enjiOpenAlbum(album.id, from: bernWindow)
            }) {
                BernImage(url: (album.cover).url, label: nil, width: nil, height: nil, fit: .cover, aspect: 1.0, decodeMax: 342.0)
                .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 12.0, style: .continuous))
            }
            .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonCard))
            .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(album.name)))
            .bernControl("album_card.open_album", role: "button", label: BernText.text(album.name), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiOpenAlbum(album.id, from: bernWindow) }))
            SwiftUI.Text(verbatim: BernText.text(album.name))
            .bernFont(style: "callout")
            .lineLimit(2)
            .truncationMode(.tail)
            .fixedSize(horizontal: false, vertical: true)
            SwiftUI.Text(verbatim: BernText.text(album.detail))
            .bernFont(style: "caption")
            .lineLimit(1)
            .truncationMode(.tail)
            .foregroundStyle(.secondary)
        }
        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
    }
}

