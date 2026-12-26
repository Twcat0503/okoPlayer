// View component: local_music_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `local_music_settings` component.
struct AppView_local_music_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                    SwiftUI.Text(verbatim: BernText.string("local_music_settings.0.0.1.content"))
                    .bernFont(style: "large_title")
                    if (((bernEngine.module_enji_phoneFolder) == ("")) && (!(bernWindow.tv))) && (true) {
                        BernFlow(gap: 10.0) {
                            SwiftUI.Button(action: {
                                BernFiles.pick("folder", then: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) })
                            }) {
                                SwiftUI.HStack(spacing: 6) {
                                    SwiftUI.Image(systemName: "plus").frame(width: 16, height: 16).accessibilityHidden(true)
                                    SwiftUI.Text(verbatim: BernText.string("local_music_settings.0.0.2.if0.0.0.label"))
                                }
                            }
                            .bernCapsuleControl(height: 32.0, prominent: false)
                            .bernControl("local_music_settings.settings_add_folder", role: "button", label: BernText.string("local_music_settings.0.0.2.if0.0.0.label"), enabled: true, actions: BernControlActions(activate: { BernFiles.pick("folder", then: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) }) }, value: { session_MainDraft.folder.url }, setFile: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) }, fileKinds: "folder"))
                            if (bernEngine.module_enji_desktop) || (bernEngine.module_enji_android) {
                                SwiftUI.Button(action: {
                                    bernEngine.enjiAutoScanLocal(from: bernWindow)
                                }) {
                                    SwiftUI.HStack(spacing: 6) {
                                        SwiftUI.Image(systemName: "magnifyingglass").frame(width: 16, height: 16).accessibilityHidden(true)
                                        SwiftUI.Text(verbatim: BernText.string("local_music_settings.0.0.2.if0.0.1.if0.0.label"))
                                    }
                                }
                                .bernCapsuleControl(height: 32.0, prominent: false)
                                .bernControl("local_music_settings.settings_auto_scan", role: "button", label: BernText.string("local_music_settings.0.0.2.if0.0.1.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiAutoScanLocal(from: bernWindow) }))
                            }
                            if bernEngine.module_enji_hasFolders {
                                SwiftUI.Button(action: {
                                    bernEngine.enjiRescan(from: bernWindow)
                                }) {
                                    SwiftUI.HStack(spacing: 6) {
                                        SwiftUI.Image(systemName: "arrow.clockwise").frame(width: 16, height: 16).accessibilityHidden(true)
                                        SwiftUI.Text(verbatim: BernText.string("local_music_settings.0.0.2.if0.0.2.if0.0.label"))
                                    }
                                }
                                .bernCapsuleControl(height: 32.0, prominent: false)
                                .bernControl("local_music_settings.settings_rescan", role: "button", label: BernText.string("local_music_settings.0.0.2.if0.0.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiRescan(from: bernWindow) }))
                            }
                        }
                    }
                    if (bernEngine.module_enji_phoneFolder) != ("") {
                        SwiftUI.ZStack(alignment: .center) {
                            BernRow(alignment: .center, spacing: 12.0) {
                                SwiftUI.VStack(alignment: .center) {
                                    SwiftUI.ZStack(alignment: .center) {
                                        SwiftUI.Label(BernText.string("local_music_settings.0.0.3.if0.0.0.0.0.0.title"), systemImage: "folder")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("local_music_settings.0.0.3.if0.0.0.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Text(verbatim: BernText.format("local_music_settings.0.0.3.if0.0.0.3.content", ["count": BernText.arg(bernEngine.module_enji_localCount)]))
                                .bernFont()
                                .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 12.0)
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                    } else if bernEngine.module_enji_hasFolders {
                        SwiftUI.ZStack(alignment: .center) {
                            BernScrollColumn(alignment: .leading, spacing: 0.0, lazy: ((bernEngine.module_enji_folders).count) > 80) {
                                SwiftUI.ForEach(bernEngine.module_enji_folders, id: \.key) { folder in
                                    SwiftUI.Group {
                                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                            BernRow(alignment: .center, spacing: 12.0) {
                                                SwiftUI.VStack(alignment: .center) {
                                                    SwiftUI.ZStack(alignment: .center) {
                                                        SwiftUI.Label(BernText.text(folder.name), systemImage: "folder")
                                                        .labelStyle(.iconOnly)
                                                        .font(.system(size: 15.0))
                                                    }
                                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                                }
                                                .frame(width: 22.0, height: nil, alignment: .top)
                                                SwiftUI.Group {
                                                    SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                        SwiftUI.Text(verbatim: BernText.text(folder.name))
                                                        .bernFont()
                                                        .lineLimit(1)
                                                        .truncationMode(.tail)
                                                        if (folder.path) != ("") {
                                                            SwiftUI.Text(verbatim: BernText.text(folder.path))
                                                            .bernFont(style: "caption")
                                                            .lineLimit(1)
                                                            .truncationMode(.tail)
                                                            .foregroundStyle(.secondary)
                                                        }
                                                    }
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                SwiftUI.Text(verbatim: BernText.format("local_music_settings.0.0.3.if1.0.0.0.0.0.3.content", ["count": BernText.arg(folder.count)]))
                                                .bernFont()
                                                .foregroundStyle(.secondary)
                                                SwiftUI.Button(action: {
                                                    bernEngine.enjiRemoveFolder(folder.key, from: bernWindow)
                                                }) {
                                                    SwiftUI.Label(BernText.string("local_music_settings.0.0.3.if1.0.0.0.0.0.4.label"), systemImage: "xmark")
                                                    .labelStyle(.iconOnly)
                                                }
                                                .bernButtonLook(.flat)
                                                .bernDefaultTooltip(BernText.string("local_music_settings.0.0.3.if1.0.0.0.0.0.4.label"))
                                                .bernFeedback(BernStyles.iconButton)
                                                .bernControl("local_music_settings.remove_folder", role: "button", label: BernText.string("local_music_settings.0.0.3.if1.0.0.0.0.0.4.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiRemoveFolder(folder.key, from: bernWindow) }))
                                            }
                                            .padding(.horizontal, 16.0)
                                            .padding(.vertical, 12.0)
                                            SwiftUI.VStack(alignment: .leading) {
                                                SwiftUI.Divider()
                                            }
                                            .padding(.horizontal, 16.0)
                                        }
                                    }
                                    .bernItemKey(folder.key)
                                }
                            }
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                    }
                }
                .background {
                    BernWatch(value: true) { bernEngine.enjiEnsureLocal(true, from: bernWindow) }
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(12)) : (Int64(24)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("settings:local_music", axis: .vertical, hasPosition: false)
    }
}

