// View component: album_singer
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `album_singer` component.
struct AppView_album_singer: View {
    let album: App_Album
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        if (bernEngine.module_enji_albumArtist) != ("") {
            SwiftUI.Button(action: {
                bernEngine.enjiOpenArtist(album.artistId, from: bernWindow)
            }) {
                SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_albumArtist))
            }
            .bernButtonLook(.flat)
            .disabled(!((album.artistId) > (Int64(0))))
            .bernControl("album_singer.album_singer", role: "button", label: BernText.text(bernEngine.module_enji_albumArtist), enabled: (album.artistId) > (Int64(0)), actions: BernControlActions(activate: { bernEngine.enjiOpenArtist(album.artistId, from: bernWindow) }))
        }
    }
}

