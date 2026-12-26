// View component: local_page
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `local_page` component.
struct AppView_local_page: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                    BernRow(alignment: .center, spacing: 12.0) {
                        SwiftUI.Group {
                            SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.2.0.0.content"))
                                .bernFont(style: "large_title")
                                if (bernEngine.module_enji_hasLocal) && ((bernEngine.module_enji_localHours) > (Int64(0))) {
                                    SwiftUI.Text(verbatim: BernText.format("local_page.0.else.0.0.2.0.1.if0.0.content", ["count": BernText.arg(bernEngine.module_enji_localCount), "hours": BernText.arg(bernEngine.module_enji_localHours), "minutes": BernText.arg(bernEngine.module_enji_localMinutes)]))
                                    .bernFont(style: "subheadline")
                                    .foregroundStyle(.secondary)
                                } else if bernEngine.module_enji_hasLocal {
                                    SwiftUI.Text(verbatim: BernText.format("local_page.0.else.0.0.2.0.1.if1.0.content", ["count": BernText.arg(bernEngine.module_enji_localCount), "minutes": BernText.arg(bernEngine.module_enji_localMinutes)]))
                                    .bernFont(style: "subheadline")
                                    .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if (bernEngine.module_enji_scanning) && ((bernEngine.module_enji_scanTotal) > (Int64(0))) {
                            SwiftUI.ProgressView {
                                SwiftUI.Text(verbatim: BernText.format("local_page.0.else.0.0.2.2.if0.0.label", ["done": BernText.arg(bernEngine.module_enji_scanDone), "total": BernText.arg(bernEngine.module_enji_scanTotal)]))
                            }
                            .bernAccentTint()
                        } else if bernEngine.module_enji_scanning {
                            SwiftUI.ProgressView {
                                SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.2.2.if1.0.label"))
                            }
                            .bernAccentTint()
                        } else if bernEngine.module_enji_autoMatching {
                            SwiftUI.ProgressView {
                                SwiftUI.Text(verbatim: BernText.format("local_page.0.else.0.0.2.2.if2.0.label", ["done": BernText.arg(bernEngine.module_enji_matchDone), "total": BernText.arg(bernEngine.module_enji_matchTotal)]))
                            }
                            .bernAccentTint()
                        }
                    }
                    .padding(.horizontal, 8.0)
                    .padding(.vertical, 12.0)
                    if bernEngine.module_enji_hasDownloads {
                        BernScrollColumn(alignment: .leading, spacing: 6.0, lazy: ((bernEngine.module_enji_downloads).count) > 80) {
                            SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.3.if0.0.0.content"))
                            .bernFont(style: "footnote")
                            .bold(true)
                            .foregroundStyle(.secondary)
                            SwiftUI.ForEach(bernEngine.module_enji_downloads, id: \.id) { download in
                                SwiftUI.Group {
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.Group {
                                            SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                SwiftUI.Text(verbatim: BernText.text(download.name))
                                                .bernFont()
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                SwiftUI.Text(verbatim: BernText.text(download.artists))
                                                .bernFont(style: "caption")
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                .foregroundStyle(.secondary)
                                            }
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.ProgressView(value: min(max(Double(download.progress), 0), 1.0), total: 1.0) {
                                                SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.3.if0.0.1.0.2.0.label"))
                                            }
                                            .bernAccentTint()
                                        }
                                        .frame(width: Double(((bernWindow.compact) ? (Int64(96)) : (Int64(200)))), height: nil, alignment: .topLeading)
                                    }
                                    .padding(.vertical, 4.0)
                                }
                                .bernItemKey(download.id)
                            }
                        }
                        .padding(.horizontal, 8.0)
                        .padding(.vertical, 8.0)
                    }
                    if bernEngine.module_enji_hasLocal {
                        SwiftUI.VStack(alignment: .leading) {
                            BernFlow(gap: 10.0) {
                                SwiftUI.Button(action: {
                                    bernEngine.enjiPlay(App_Source.local, Int64(0), from: bernWindow)
                                }) {
                                    SwiftUI.HStack(spacing: 6) {
                                        SwiftUI.Image(systemName: "play.fill").frame(width: 16, height: 16).accessibilityHidden(true)
                                        SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if0.0.0.0.label"))
                                    }
                                }
                                .bernCapsuleControl(height: 36.0, prominent: true)
                                .bernControl("local_page.play_local", role: "button", label: BernText.string("local_page.0.else.0.0.4.if0.0.0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiPlay(App_Source.local, Int64(0), from: bernWindow) }))
                                if ((bernEngine.module_enji_phoneFolder) == ("")) && (!(bernWindow.tv)) {
                                    SwiftUI.Button(action: {
                                        BernFiles.pick("folder", then: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) })
                                    }) {
                                        SwiftUI.HStack(spacing: 6) {
                                            SwiftUI.Image(systemName: "plus").frame(width: 16, height: 16).accessibilityHidden(true)
                                            SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if0.0.0.1.if0.0.label"))
                                        }
                                    }
                                    .bernCapsuleControl(height: 36.0, prominent: false)
                                    .bernControl("local_page.add_folder", role: "button", label: BernText.string("local_page.0.else.0.0.4.if0.0.0.1.if0.0.label"), enabled: true, actions: BernControlActions(activate: { BernFiles.pick("folder", then: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) }) }, value: { session_MainDraft.folder.url }, setFile: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) }, fileKinds: "folder"))
                                    if (bernEngine.module_enji_desktop) || (bernEngine.module_enji_android) {
                                        SwiftUI.Button(action: {
                                            bernEngine.enjiAutoScanLocal(from: bernWindow)
                                        }) {
                                            SwiftUI.HStack(spacing: 6) {
                                                SwiftUI.Image(systemName: "magnifyingglass").frame(width: 16, height: 16).accessibilityHidden(true)
                                                SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if0.0.0.1.if0.1.if0.0.label"))
                                            }
                                        }
                                        .bernCapsuleControl(height: 36.0, prominent: false)
                                        .bernControl("local_page.auto_scan_local", role: "button", label: BernText.string("local_page.0.else.0.0.4.if0.0.0.1.if0.1.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiAutoScanLocal(from: bernWindow) }))
                                    }
                                }
                                SwiftUI.Menu {
                                    SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_order }, set: { newValue in bernEngine.enjiSetOrder(newValue, from: bernWindow) })) {
                                        SwiftUI.ForEach(App_SongOrder.allCases, id: \.self) { option in
                                            SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                        }
                                    } label: {
                                        SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if0.0.0.2.label"))
                                    }
                                    .labelsHidden()
                                    .pickerStyle(.inline)
                                    .labelsHidden()
                                } label: {
                                    SwiftUI.Text(verbatim: bernEngine.module_enji_order.bernLabel)
                                }
                                .menuStyle(.borderlessButton)
                                .bernCapsuleControl(height: 36.0)
                                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if0.0.0.2.label")))
                                .bernControl("local_page.local_order", role: "picker", label: BernText.string("local_page.0.else.0.0.4.if0.0.0.2.label"), actions: BernControlActions(select: { name in guard let value = App_SongOrder(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetOrder(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_order.bernName }))
                                AppView_reverse_order_button()
                                SwiftUI.Button(action: {
                                    bernEngine.enjiRescan(from: bernWindow)
                                }) {
                                    SwiftUI.Label(BernText.string("local_page.0.else.0.0.4.if0.0.0.4.label"), systemImage: "arrow.clockwise")
                                    .labelStyle(.iconOnly)
                                    .font(.system(size: 16.0))
                                }
                                .bernButtonLook(.flat)
                                .bernDefaultTooltip(BernText.string("local_page.0.else.0.0.4.if0.0.0.4.label"))
                                .bernFeedback(BernStyles.iconButton)
                                .bernControl("local_page.rescan", role: "button", label: BernText.string("local_page.0.else.0.0.4.if0.0.0.4.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiRescan(from: bernWindow) }))
                            }
                        }
                        .padding(.horizontal, 8.0)
                        .padding(.vertical, 8.0)
                        TrackHeader()
                        BernScrollColumn(alignment: .leading, spacing: 2.0, lazy: ((bernEngine.module_enji_local).count) > 80) {
                            SwiftUI.ForEach(bernEngine.module_enji_local, id: \.id) { song in
                                SwiftUI.Group {
                                    TrackRow(song: song, source: App_Source.local, removable: false)
                                }
                                .bernItemKey(song.id)
                            }
                        }
                    } else if !(bernEngine.module_enji_scanning) {
                        BernRow(alignment: .center) {
                            SwiftUI.Spacer(minLength: 0)
                            .layoutValue(key: BernRowSpacer.self, value: true)
                            SwiftUI.VStack(alignment: .center, spacing: 20.0) {
                                AppView_sleeve_art()
                                SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if1.0.1.1.content"))
                                .bernFont(style: "title2")
                                .bold(true)
                                if (bernEngine.module_enji_phoneFolder) != ("") {
                                    SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if1.0.1.2.if0.0.content"))
                                    .bernFont(style: "subheadline")
                                    .foregroundStyle(.secondary)
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiRescan(from: bernWindow)
                                    }) {
                                        SwiftUI.HStack(spacing: 6) {
                                            SwiftUI.Image(systemName: "arrow.clockwise").frame(width: 16, height: 16).accessibilityHidden(true)
                                            SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if1.0.1.2.if0.1.label"))
                                        }
                                    }
                                    .bernCapsuleControl(height: 40.0, prominent: true)
                                    .bernControl("local_page.rescan_phone", role: "button", label: BernText.string("local_page.0.else.0.0.4.if1.0.1.2.if0.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiRescan(from: bernWindow) }))
                                } else if ((bernEngine.module_enji_desktop) || (bernEngine.module_enji_android)) && (!(bernWindow.tv)) {
                                    BernFlow(gap: 10.0, align: 0.5) {
                                        SwiftUI.Button(action: {
                                            bernEngine.enjiAutoScanLocal(from: bernWindow)
                                        }) {
                                            SwiftUI.HStack(spacing: 6) {
                                                SwiftUI.Image(systemName: "magnifyingglass").frame(width: 16, height: 16).accessibilityHidden(true)
                                                SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if1.0.1.2.if1.0.0.label"))
                                            }
                                        }
                                        .bernCapsuleControl(height: 40.0, prominent: true)
                                        .bernControl("local_page.auto_scan_first", role: "button", label: BernText.string("local_page.0.else.0.0.4.if1.0.1.2.if1.0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiAutoScanLocal(from: bernWindow) }))
                                        SwiftUI.Button(action: {
                                            BernFiles.pick("folder", then: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) })
                                        }) {
                                            SwiftUI.HStack(spacing: 6) {
                                                SwiftUI.Image(systemName: "folder").frame(width: 16, height: 16).accessibilityHidden(true)
                                                SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if1.0.1.2.if1.0.1.label"))
                                            }
                                        }
                                        .bernCapsuleControl(height: 40.0, prominent: false)
                                        .bernControl("local_page.add_first_folder", role: "button", label: BernText.string("local_page.0.else.0.0.4.if1.0.1.2.if1.0.1.label"), enabled: true, actions: BernControlActions(activate: { BernFiles.pick("folder", then: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) }) }, value: { session_MainDraft.folder.url }, setFile: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) }, fileKinds: "folder"))
                                    }
                                } else {
                                    SwiftUI.Button(action: {
                                        BernFiles.pick("folder", then: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) })
                                    }) {
                                        SwiftUI.HStack(spacing: 6) {
                                            SwiftUI.Image(systemName: "folder").frame(width: 16, height: 16).accessibilityHidden(true)
                                            SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if1.0.1.2.else.0.label"))
                                        }
                                    }
                                    .bernCapsuleControl(height: 40.0, prominent: true)
                                    .bernControl("local_page.choose_first_folder", role: "button", label: BernText.string("local_page.0.else.0.0.4.if1.0.1.2.else.0.label"), enabled: true, actions: BernControlActions(activate: { BernFiles.pick("folder", then: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) }) }, value: { session_MainDraft.folder.url }, setFile: { url in session_MainDraft.folder = App_MediaSource(url: url.absoluteString); bernEngine.enjiAddFolder(session_MainDraft.folder, from: bernWindow) }, fileKinds: "folder"))
                                }
                                SwiftUI.Text(verbatim: BernText.string("local_page.0.else.0.0.4.if1.0.1.3.content"))
                                .bernFont(style: "caption")
                                .foregroundStyle(.tertiary)
                            }
                            .padding(.vertical, 64.0)
                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                            SwiftUI.Spacer(minLength: 0)
                            .layoutValue(key: BernRowSpacer.self, value: true)
                        }
                    }
                }
                .background {
                    BernWatch(value: true) { bernEngine.enjiEnsureLocal(true, from: bernWindow) }
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(8)) : (Int64(24)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(4)) : (Int64(20)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("local", axis: .vertical, hasPosition: false)
    }
}

