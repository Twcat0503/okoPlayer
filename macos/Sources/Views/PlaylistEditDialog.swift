// View component: playlist_edit_dialog
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `playlist_edit_dialog` component.
struct AppView_playlist_edit_dialog: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernModal(id: "0", width: 440.0, height: nil) {
            SwiftUI.VStack(alignment: .leading, spacing: 16.0) {
                SwiftUI.Text(verbatim: BernText.string("playlist_edit_dialog.0.0.0.content"))
                .bernFont(style: "title3")
                .bold(true)
                if let list = bernEngine.module_enji_opened {
                    BernRow(alignment: .center, spacing: 16.0) {
                        BernImage(url: (list.cover).url, label: nil, width: 72.0, height: 72.0, fit: .cover, aspect: nil, oneSize: true)
                        .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 10.0, style: .continuous))
                        SwiftUI.Group {
                            SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                SwiftUI.Button(action: {
                                    BernFiles.pick(".webp .gif .png .jpg .jpeg", then: { url in session_MainDraft.coverFile = App_MediaSource(url: url.absoluteString); bernEngine.enjiUploadPlaylistCover(session_MainDraft.coverFile, from: bernWindow) })
                                }) {
                                    SwiftUI.HStack(spacing: 6) {
                                        SwiftUI.Image(systemName: "photo").frame(width: 16, height: 16).accessibilityHidden(true)
                                        SwiftUI.Text(verbatim: BernText.string("playlist_edit_dialog.0.0.1.then.0.1.0.label"))
                                    }
                                }
                                .bernCapsuleControl(height: 32.0, prominent: false)
                                .disabled(!(!(bernEngine.module_enji_playlistEditBusy)))
                                .bernControl("playlist_edit_dialog.pick_playlist_cover", role: "button", label: BernText.string("playlist_edit_dialog.0.0.1.then.0.1.0.label"), enabled: !(bernEngine.module_enji_playlistEditBusy), actions: BernControlActions(activate: { BernFiles.pick(".webp .gif .png .jpg .jpeg", then: { url in session_MainDraft.coverFile = App_MediaSource(url: url.absoluteString); bernEngine.enjiUploadPlaylistCover(session_MainDraft.coverFile, from: bernWindow) }) }, value: { session_MainDraft.coverFile.url }, setFile: { url in session_MainDraft.coverFile = App_MediaSource(url: url.absoluteString); bernEngine.enjiUploadPlaylistCover(session_MainDraft.coverFile, from: bernWindow) }, fileKinds: ".webp .gif .png .jpg .jpeg"))
                                if bernEngine.module_enji_playlistEditBusy {
                                    BernRow(alignment: .center, spacing: 8.0) {
                                        SwiftUI.ProgressView()
                                        .bernAccentTint()
                                        if (bernEngine.module_enji_playlistEditNotice) != ("") {
                                            SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_playlistEditNotice))
                                            .bernFont(style: "caption")
                                            .lineLimit(1)
                                            .truncationMode(.tail)
                                            .foregroundStyle(.secondary)
                                        }
                                    }
                                } else if (bernEngine.module_enji_playlistEditNotice) != ("") {
                                    SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_playlistEditNotice))
                                    .bernFont(style: "caption")
                                    .lineLimit(2)
                                    .truncationMode(.tail)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                    SwiftUI.Text(verbatim: BernText.string("playlist_edit_dialog.0.0.2.0.content"))
                    .bernFont(style: "caption")
                    .foregroundStyle(.secondary)
                    SwiftUI.TextField(text: SwiftUI.Binding(get: { session_MainDraft.editPlaylistName }, set: { session_MainDraft.editPlaylistName = $0 }), prompt: SwiftUI.Text(verbatim: BernText.string("playlist_edit_dialog.0.0.2.1.prompt"))) {
                        SwiftUI.Text(verbatim: BernText.string("playlist_edit_dialog.0.0.2.1.label"))
                    }
                    .labelsHidden()
                    .modifier(BernComposerFocus())
                    .bernControl("playlist_edit_dialog.edit_playlist_name", role: "text_input", label: BernText.string("playlist_edit_dialog.0.0.2.1.label"), actions: BernControlActions(edit: { session_MainDraft.editPlaylistName = $0 }, value: { session_MainDraft.editPlaylistName }))
                }
                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                    SwiftUI.Text(verbatim: BernText.string("playlist_edit_dialog.0.0.3.0.content"))
                    .bernFont(style: "caption")
                    .foregroundStyle(.secondary)
                    SwiftUI.TextField(text: SwiftUI.Binding(get: { session_MainDraft.editPlaylistDesc }, set: { session_MainDraft.editPlaylistDesc = $0 }), prompt: SwiftUI.Text(verbatim: BernText.string("playlist_edit_dialog.0.0.3.1.prompt")), axis: .vertical) {
                        SwiftUI.Text(verbatim: BernText.string("playlist_edit_dialog.0.0.3.1.label"))
                    }
                    .lineLimit(3...8)
                    .labelsHidden()
                    .modifier(BernComposerFocus())
                    .bernControl("playlist_edit_dialog.edit_playlist_desc", role: "text_input", label: BernText.string("playlist_edit_dialog.0.0.3.1.label"), actions: BernControlActions(edit: { session_MainDraft.editPlaylistDesc = $0 }, value: { session_MainDraft.editPlaylistDesc }))
                }
                BernRow(alignment: .center, spacing: 12.0) {
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                    SwiftUI.Button(action: {
                        bernEngine.enjiCancelEditPlaylist(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("playlist_edit_dialog.0.0.4.1.label"))
                    }
                    .bernButtonLook(.secondary)
                    .disabled(!(!(bernEngine.module_enji_playlistEditBusy)))
                    .bernControl("playlist_edit_dialog.cancel_edit_playlist", role: "button", label: BernText.string("playlist_edit_dialog.0.0.4.1.label"), enabled: !(bernEngine.module_enji_playlistEditBusy), actions: BernControlActions(activate: { bernEngine.enjiCancelEditPlaylist(from: bernWindow) }))
                    SwiftUI.Button(action: {
                        bernEngine.enjiUpdatePlaylistInfo(session_MainDraft.editPlaylistName, session_MainDraft.editPlaylistDesc, from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("playlist_edit_dialog.0.0.4.2.label"))
                    }
                    .bernButtonLook(.prominent)
                    .disabled(!(((session_MainDraft.editPlaylistName) != ("")) && (!(bernEngine.module_enji_playlistEditBusy))))
                    .bernControl("playlist_edit_dialog.save_playlist_info", role: "button", label: BernText.string("playlist_edit_dialog.0.0.4.2.label"), enabled: ((session_MainDraft.editPlaylistName) != ("")) && (!(bernEngine.module_enji_playlistEditBusy)), actions: BernControlActions(activate: { bernEngine.enjiUpdatePlaylistInfo(session_MainDraft.editPlaylistName, session_MainDraft.editPlaylistDesc, from: bernWindow) }))
                }
            }
            .background {
                if let list = bernEngine.module_enji_opened {
                    BernWatch(value: bernEngine.module_enji_playlistEditOpen) { session_MainDraft.editPlaylistName = list.name }
                }
            }
            .padding(24.0)
            .onChange(of: bernEngine.module_enji_playlistEditOpen, initial: true) { session_MainDraft.editPlaylistDesc = bernEngine.module_enji_openedDescription }
            BernKeyShortcut(shortcut: SwiftUI.KeyboardShortcut(.escape, modifiers: []), enabled: true) { bernEngine.enjiCancelEditPlaylist(from: bernWindow) }
        } presentation: { modal in
            AnyView(modal
            )
        }
    }
}

