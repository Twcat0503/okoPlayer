// View component: user_top_songs_section
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `user_top_songs_section` component.
struct AppView_user_top_songs_section: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 10.0) {
            SwiftUI.Text(verbatim: BernText.string("user_top_songs_section.0.0.else.0.content"))
            .bernFont(style: "title3")
            .bold(true)
            SwiftUI.ZStack(alignment: .center) {
                BernScrollColumn(alignment: .leading, spacing: 0.0, lazy: ((bernEngine.module_enji_userTopSongs).count) > 80) {
                    SwiftUI.ForEach(bernEngine.module_enji_userTopSongs, id: \.index) { song in
                        SwiftUI.Group {
                            SwiftUI.Button(action: {
                                bernEngine.enjiPlay(App_Source.userTop, song.index, from: bernWindow)
                            }) {
                                AppView_top_song_line(song: song)
                            }
                            .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                            .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(song.name)))
                            .bernControl("user_top_songs_section.user_top_song", role: "button", label: BernText.text(song.name), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiPlay(App_Source.userTop, song.index, from: bernWindow) }))
                            .contextMenu {
                                SwiftUI.Button(action: { bernEngine.enjiCopyText(App_CopyKind.songName, song.name, from: bernWindow) }) {
                                    SwiftUI.Label(BernText.string("user_top_songs_section.0.1.0.0.0.else.0.1.0.label"), systemImage: "square.on.square")
                                }
                                .disabled(!((song.name) != ("")))
                                SwiftUI.Button(action: { bernEngine.enjiCopyText(App_CopyKind.artistName, song.artists, from: bernWindow) }) {
                                    SwiftUI.Label(BernText.string("user_top_songs_section.0.1.0.0.0.else.0.1.1.label"), systemImage: "square.on.square")
                                }
                                .disabled(!((song.artists) != ("")))
                            }
                            .bernControl("user_top_songs_section.user_top_song_copy_name", role: "button", label: BernText.string("user_top_songs_section.0.1.0.0.0.else.0.1.0.label"), enabled: (song.name) != (""), actions: BernControlActions(activate: { bernEngine.enjiCopyText(App_CopyKind.songName, song.name, from: bernWindow) }))
                            .bernControl("user_top_songs_section.user_top_song_copy_artist", role: "button", label: BernText.string("user_top_songs_section.0.1.0.0.0.else.0.1.1.label"), enabled: (song.artists) != (""), actions: BernControlActions(activate: { bernEngine.enjiCopyText(App_CopyKind.artistName, song.artists, from: bernWindow) }))
                        }
                        .bernItemKey(song.index)
                    }
                }
            }
            .modifier(BernSurface(style: BernStyles.stackCard))
        }
    }
}

