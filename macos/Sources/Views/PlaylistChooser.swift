// View component: playlist_chooser
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `playlist_chooser` component.
struct AppView_playlist_chooser: View {
    let song: App_Song
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernModal(id: "0.else.0", width: 380.0, height: nil) {
            SwiftUI.VStack(alignment: .leading, spacing: 14.0) {
                SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                    SwiftUI.Text(verbatim: BernText.string("playlist_chooser.0.else.0.0.0.0.content"))
                    .bernFont(style: "title3")
                    .bold(true)
                    SwiftUI.Text(verbatim: BernText.text(song.name))
                    .bernFont(style: "subheadline")
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .foregroundStyle(.secondary)
                }
                SwiftUI.VStack(alignment: .leading) {
                    BernMacAdaptiveScrollView(showsIndicators: true, lazy: ((bernEngine.module_enji_mine).count) > 80) {
                        BernScrollColumn(alignment: .leading, spacing: 2.0, lazy: ((bernEngine.module_enji_mine).count) > 80) {
                            SwiftUI.ForEach(bernEngine.module_enji_mine, id: \.id) { list in
                                SwiftUI.Group {
                                    if list.owned {
                                        SwiftUI.Button(action: {
                                            bernEngine.enjiAddToPlaylist(list.id, from: bernWindow)
                                        }) {
                                            BernRow(alignment: .center, spacing: 12.0) {
                                                BernImage(url: (list.cover).url, label: nil, width: 44.0, height: 44.0, fit: .cover, aspect: nil, oneSize: true)
                                                .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 6.0, style: .continuous))
                                                SwiftUI.Group {
                                                    SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                        SwiftUI.Text(verbatim: BernText.text(list.name))
                                                        .bernFont()
                                                        .lineLimit(1)
                                                        .truncationMode(.tail)
                                                        SwiftUI.Text(verbatim: BernText.text(list.detail))
                                                        .bernFont(style: "caption")
                                                        .lineLimit(1)
                                                        .truncationMode(.tail)
                                                        .foregroundStyle(.secondary)
                                                    }
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                            }
                                            .padding(.horizontal, 8.0)
                                            .padding(.vertical, 6.0)
                                        }
                                        .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                                        .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(list.name)))
                                        .bernControl("playlist_chooser.choose_list", role: "button", label: BernText.text(list.name), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiAddToPlaylist(list.id, from: bernWindow) }))
                                    }
                                }
                                .bernItemKey(list.id)
                            }
                        }
                    }
                }
                .frame(width: nil, height: 320.0, alignment: .topLeading)
                BernRow(alignment: .center) {
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                    SwiftUI.Button(action: {
                        bernEngine.enjiCancelChoosing(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("playlist_chooser.0.else.0.0.2.1.label"))
                    }
                    .bernButtonLook(.secondary)
                    .bernControl("playlist_chooser.cancel_choosing", role: "button", label: BernText.string("playlist_chooser.0.else.0.0.2.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCancelChoosing(from: bernWindow) }))
                }
            }
            .padding(22.0)
            BernKeyShortcut(shortcut: SwiftUI.KeyboardShortcut(.escape, modifiers: []), enabled: true) { bernEngine.enjiCancelChoosing(from: bernWindow) }
        } presentation: { modal in
            AnyView(modal
            )
        }
    }
}

