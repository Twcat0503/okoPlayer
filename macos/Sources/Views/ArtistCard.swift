// View component: artist_card
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `artist_card` component.
struct AppView_artist_card: View {
    let artist: App_Artist
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .center, spacing: 8.0) {
            SwiftUI.Button(action: {
                bernEngine.enjiOpenArtist(artist.id, from: bernWindow)
            }) {
                BernImage(url: (artist.picture).url, label: nil, width: nil, height: nil, fit: .cover, aspect: 1.0, decodeMax: 282.0)
                .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 500.0, style: .continuous))
            }
            .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonCard))
            .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(artist.name)))
            .bernControl("artist_card.open_artist", role: "button", label: BernText.text(artist.name), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiOpenArtist(artist.id, from: bernWindow) }))
            SwiftUI.Text(verbatim: BernText.text(artist.name))
            .bernFont(style: "callout")
            .lineLimit(1)
            .truncationMode(.tail)
            SwiftUI.Text(verbatim: BernText.text(artist.detail))
            .bernFont(style: "caption")
            .lineLimit(1)
            .truncationMode(.tail)
            .foregroundStyle(.secondary)
        }
        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
    }
}

