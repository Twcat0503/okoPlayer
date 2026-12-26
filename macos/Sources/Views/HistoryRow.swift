// View component: history_row
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `history_row` component.
struct AppView_history_row: View {
    let played: App_Played
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.Button(action: {
            bernEngine.enjiPlay(App_Source.history, played.key, from: bernWindow)
        }) {
            AppView_history_line(played: played)
        }
        .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
        .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(played.song.name)))
        .bernControl("history_row.played_song", role: "button", label: BernText.text(played.song.name), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiPlay(App_Source.history, played.key, from: bernWindow) }))
        .contextMenu {
            SwiftUI.Button(action: { bernEngine.enjiPlayNext(App_Source.history, played.key, from: bernWindow) }) {
                SwiftUI.Label(BernText.string("history_row.0.else.0.1.0.label"), systemImage: "forward.fill")
            }
            SwiftUI.Button(action: { bernEngine.enjiAddToQueue(App_Source.history, played.key, from: bernWindow) }) {
                SwiftUI.Label(BernText.string("history_row.0.else.0.1.1.label"), systemImage: "list.bullet")
            }
            SwiftUI.Button(action: { bernEngine.enjiChoosePlaylist(App_Source.history, played.key, from: bernWindow) }) {
                SwiftUI.Label(BernText.string("history_row.0.else.0.1.2.label"), systemImage: "plus")
            }
            .disabled(!(((played.song.id) > (Int64(0))) && ((bernEngine.module_enji_login) == (App_Login.`in`))))
            SwiftUI.Button(action: { bernEngine.enjiOpenArtist(played.song.artistId, from: bernWindow) }) {
                SwiftUI.Label(BernText.string("history_row.0.else.0.1.3.label"), systemImage: "person.crop.circle")
            }
            .disabled(!((played.song.artistId) > (Int64(0))))
            SwiftUI.Button(action: { bernEngine.enjiOpenAlbum(played.song.albumId, from: bernWindow) }) {
                SwiftUI.Label(BernText.string("history_row.0.else.0.1.4.label"), systemImage: "square.grid.2x2")
            }
            .disabled(!((played.song.albumId) > (Int64(0))))
            SwiftUI.Button(action: { bernEngine.enjiCopyText(App_CopyKind.songName, played.song.name, from: bernWindow) }) {
                SwiftUI.Label(BernText.string("history_row.0.else.0.1.5.label"), systemImage: "square.on.square")
            }
            .disabled(!((played.song.name) != ("")))
            SwiftUI.Button(action: { bernEngine.enjiCopyText(App_CopyKind.artistName, played.song.artists, from: bernWindow) }) {
                SwiftUI.Label(BernText.string("history_row.0.else.0.1.6.label"), systemImage: "square.on.square")
            }
            .disabled(!((played.song.artists) != ("")))
            SwiftUI.Divider()
            SwiftUI.Button(role: .destructive, action: { bernEngine.enjiRemoveHistory(played.key, from: bernWindow) }) {
                SwiftUI.Label(BernText.string("history_row.0.else.0.1.8.label"), systemImage: "trash")
            }
        }
        .bernControl("history_row.history_next", role: "button", label: BernText.string("history_row.0.else.0.1.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiPlayNext(App_Source.history, played.key, from: bernWindow) }))
        .bernControl("history_row.history_queue", role: "button", label: BernText.string("history_row.0.else.0.1.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiAddToQueue(App_Source.history, played.key, from: bernWindow) }))
        .bernControl("history_row.history_add", role: "button", label: BernText.string("history_row.0.else.0.1.2.label"), enabled: ((played.song.id) > (Int64(0))) && ((bernEngine.module_enji_login) == (App_Login.`in`)), actions: BernControlActions(activate: { bernEngine.enjiChoosePlaylist(App_Source.history, played.key, from: bernWindow) }))
        .bernControl("history_row.history_artist", role: "button", label: BernText.string("history_row.0.else.0.1.3.label"), enabled: (played.song.artistId) > (Int64(0)), actions: BernControlActions(activate: { bernEngine.enjiOpenArtist(played.song.artistId, from: bernWindow) }))
        .bernControl("history_row.history_album", role: "button", label: BernText.string("history_row.0.else.0.1.4.label"), enabled: (played.song.albumId) > (Int64(0)), actions: BernControlActions(activate: { bernEngine.enjiOpenAlbum(played.song.albumId, from: bernWindow) }))
        .bernControl("history_row.history_copy_name", role: "button", label: BernText.string("history_row.0.else.0.1.5.label"), enabled: (played.song.name) != (""), actions: BernControlActions(activate: { bernEngine.enjiCopyText(App_CopyKind.songName, played.song.name, from: bernWindow) }))
        .bernControl("history_row.history_copy_artist", role: "button", label: BernText.string("history_row.0.else.0.1.6.label"), enabled: (played.song.artists) != (""), actions: BernControlActions(activate: { bernEngine.enjiCopyText(App_CopyKind.artistName, played.song.artists, from: bernWindow) }))
        .bernControl("history_row.history_remove", role: "button", label: BernText.string("history_row.0.else.0.1.8.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiRemoveHistory(played.key, from: bernWindow) }))
    }
}

