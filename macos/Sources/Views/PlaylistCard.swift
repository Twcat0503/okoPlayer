// View component: playlist_card
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `playlist_card` component.
struct AppView_playlist_card: View {
    let list: App_Playlist
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
            if list.owned {
                SwiftUI.Button(action: {
                    bernEngine.enjiShowPlaylist(list, from: bernWindow)
                }) {
                    BernImage(url: (list.cover).url, label: nil, width: nil, height: nil, fit: .cover, aspect: 1.0)
                    .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 12.0, style: .continuous))
                }
                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonCard))
                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(list.name)))
                .bernControl("playlist_card.open_own_list", role: "button", label: BernText.text(list.name), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiShowPlaylist(list, from: bernWindow) }))
                .contextMenu {
                    SwiftUI.Button(action: { bernEngine.enjiPlayPlaylist(list.id, from: bernWindow) }) {
                        SwiftUI.Label(BernText.string("playlist_card.0.0.if0.0.1.0.label"), systemImage: "play.fill")
                    }
                    SwiftUI.Divider()
                    SwiftUI.Button(role: .destructive, action: { bernEngine.enjiAskDeletePlaylist(list.id, from: bernWindow) }) {
                        SwiftUI.Label(BernText.string("playlist_card.0.0.if0.0.1.2.label"), systemImage: "trash")
                    }
                }
                .bernControl("playlist_card.play_own_list", role: "button", label: BernText.string("playlist_card.0.0.if0.0.1.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiPlayPlaylist(list.id, from: bernWindow) }))
                .bernControl("playlist_card.delete_list", role: "button", label: BernText.string("playlist_card.0.0.if0.0.1.2.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiAskDeletePlaylist(list.id, from: bernWindow) }))
            } else {
                SwiftUI.Button(action: {
                    bernEngine.enjiShowPlaylist(list, from: bernWindow)
                }) {
                    BernImage(url: (list.cover).url, label: nil, width: nil, height: nil, fit: .cover, aspect: 1.0)
                    .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 12.0, style: .continuous))
                }
                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonCard))
                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(list.name)))
                .bernControl("playlist_card.open_list", role: "button", label: BernText.text(list.name), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiShowPlaylist(list, from: bernWindow) }))
                .contextMenu {
                    SwiftUI.Button(action: { bernEngine.enjiPlayPlaylist(list.id, from: bernWindow) }) {
                        SwiftUI.Label(BernText.string("playlist_card.0.0.else.0.1.0.label"), systemImage: "play.fill")
                    }
                }
                .bernControl("playlist_card.play_list", role: "button", label: BernText.string("playlist_card.0.0.else.0.1.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiPlayPlaylist(list.id, from: bernWindow) }))
            }
            SwiftUI.Text(verbatim: BernText.text(list.name))
            .bernFont(style: "callout")
            .lineLimit(2)
            .truncationMode(.tail)
            .fixedSize(horizontal: false, vertical: true)
            SwiftUI.Text(verbatim: BernText.text(list.detail))
            .bernFont(style: "caption")
            .lineLimit(1)
            .truncationMode(.tail)
            .foregroundStyle(.secondary)
        }
        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
    }
}

