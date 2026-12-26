// View component: account_top
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `account_top` component.
struct AppView_account_top: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
            BernRow(alignment: .center, spacing: 12.0) {
                SwiftUI.Group {
                    SwiftUI.Text(verbatim: BernText.string("account_top.0.0.else.0.0.content"))
                    .bernFont(style: "footnote")
                    .bold(true)
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_topRange }, set: { newValue in bernEngine.enjiSetTopRange(newValue, from: bernWindow) })) {
                    SwiftUI.ForEach(App_TopRange.allCases, id: \.self) { option in
                        SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                    }
                } label: {
                    SwiftUI.Text(verbatim: BernText.string("account_top.0.0.else.0.2.label"))
                }
                .labelsHidden()
                .pickerStyle(.segmented).tint(SwiftUI.Color.secondary)
                .labelsHidden()
                .bernControl("account_top.top_range", role: "picker", label: BernText.string("account_top.0.0.else.0.2.label"), actions: BernControlActions(select: { name in guard let value = App_TopRange(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetTopRange(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_topRange.bernName }))
            }
            .padding(.horizontal, 16.0)
            SwiftUI.ZStack(alignment: .center) {
                BernScrollColumn(alignment: .leading, spacing: 0.0, lazy: ((bernEngine.module_enji_topSongs).count) > 80) {
                    SwiftUI.ForEach(bernEngine.module_enji_topSongs, id: \.id) { song in
                        SwiftUI.Group {
                            SwiftUI.Button(action: {
                                bernEngine.enjiPlay(App_Source.top, song.index, from: bernWindow)
                            }) {
                                AppView_top_song_line(song: song)
                            }
                            .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                            .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(song.name)))
                            .bernControl("account_top.top_song", role: "button", label: BernText.text(song.name), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiPlay(App_Source.top, song.index, from: bernWindow) }))
                            .contextMenu {
                                SwiftUI.Button(action: { bernEngine.enjiCopyText(App_CopyKind.songName, song.name, from: bernWindow) }) {
                                    SwiftUI.Label(BernText.string("account_top.0.1.0.0.0.else.0.1.0.label"), systemImage: "square.on.square")
                                }
                                .disabled(!((song.name) != ("")))
                                SwiftUI.Button(action: { bernEngine.enjiCopyText(App_CopyKind.artistName, song.artists, from: bernWindow) }) {
                                    SwiftUI.Label(BernText.string("account_top.0.1.0.0.0.else.0.1.1.label"), systemImage: "square.on.square")
                                }
                                .disabled(!((song.artists) != ("")))
                            }
                            .bernControl("account_top.top_song_copy_name", role: "button", label: BernText.string("account_top.0.1.0.0.0.else.0.1.0.label"), enabled: (song.name) != (""), actions: BernControlActions(activate: { bernEngine.enjiCopyText(App_CopyKind.songName, song.name, from: bernWindow) }))
                            .bernControl("account_top.top_song_copy_artist", role: "button", label: BernText.string("account_top.0.1.0.0.0.else.0.1.1.label"), enabled: (song.artists) != (""), actions: BernControlActions(activate: { bernEngine.enjiCopyText(App_CopyKind.artistName, song.artists, from: bernWindow) }))
                        }
                        .bernItemKey(song.id)
                    }
                }
            }
            .modifier(BernSurface(style: BernStyles.stackCard))
        }
    }
}

