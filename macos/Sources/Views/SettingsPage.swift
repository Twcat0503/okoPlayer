// View component: settings_page
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `settings_page` component.
struct AppView_settings_page: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.NavigationStack(path: SwiftUI.Binding(get: { session_MainDraft.settingsPath }, set: { session_MainDraft.settingsPath = $0 })) {
            SwiftUI.Group {
                SwiftUI.ScrollView(.vertical) {
                    SwiftUI.Group {
                        SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                            SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.0.content"))
                            .bernFont(style: "large_title")
                            if bernEngine.module_enji_netease {
                                SwiftUI.ZStack(alignment: .center) {
                                    AppView_settings_account_entry()
                                }
                                .modifier(BernSurface(style: BernStyles.stackCard))
                            }
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                    BernNavLink(value: App_SettingsRoute.playback) {
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                SwiftUI.ZStack(alignment: .center) {
                                                    SwiftUI.Label(BernText.string("settings_page.0.else.0.0.0.2.0.0.0.0.0.0.title"), systemImage: "headphones")
                                                    .labelStyle(.iconOnly)
                                                    .font(.system(size: 15.0))
                                                }
                                                .modifier(BernSurface(style: BernStyles.stackQuiet))
                                            }
                                            .frame(width: 22.0, height: nil, alignment: .top)
                                            SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.2.0.0.0.1.content"))
                                            .bernFont()
                                        }
                                    }
                                    .bernControl("settings_page.settings_playback", role: "link", label: BernText.string("settings_page.0.else.0.0.0.2.0.0.0.0.0.0.title"), actions: BernControlActions(activate: { session_MainDraft.settingsPath = session_MainDraft.settingsPath + [App_SettingsRoute.playback] }))
                                    SwiftUI.VStack(alignment: .leading) {
                                        SwiftUI.Divider()
                                    }
                                    .padding(.horizontal, 16.0)
                                    BernNavLink(value: App_SettingsRoute.lyrics) {
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                SwiftUI.ZStack(alignment: .center) {
                                                    SwiftUI.Label(BernText.string("settings_page.0.else.0.0.0.2.0.2.0.0.0.0.title"), systemImage: "quote.bubble")
                                                    .labelStyle(.iconOnly)
                                                    .font(.system(size: 15.0))
                                                }
                                                .modifier(BernSurface(style: BernStyles.stackQuiet))
                                            }
                                            .frame(width: 22.0, height: nil, alignment: .top)
                                            SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.2.0.2.0.1.content"))
                                            .bernFont()
                                        }
                                    }
                                    .bernControl("settings_page.settings_lyrics", role: "link", label: BernText.string("settings_page.0.else.0.0.0.2.0.2.0.0.0.0.title"), actions: BernControlActions(activate: { session_MainDraft.settingsPath = session_MainDraft.settingsPath + [App_SettingsRoute.lyrics] }))
                                    if (bernEngine.module_enji_desktopLyricsSupported) || (bernEngine.module_enji_desktopStyleSupported) {
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernNavLink(value: App_SettingsRoute.desktopLyrics) {
                                            BernRow(alignment: .center, spacing: 12.0) {
                                                SwiftUI.VStack(alignment: .center) {
                                                    SwiftUI.ZStack(alignment: .center) {
                                                        SwiftUI.Label(BernText.string("settings_page.0.else.0.0.0.2.0.3.if0.1.0.0.0.0.title"), systemImage: "captions.bubble")
                                                        .labelStyle(.iconOnly)
                                                        .font(.system(size: 15.0))
                                                    }
                                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                                }
                                                .frame(width: 22.0, height: nil, alignment: .top)
                                                SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.2.0.3.if0.1.0.1.content"))
                                                .bernFont()
                                            }
                                        }
                                        .bernControl("settings_page.settings_desktop_lyrics", role: "link", label: BernText.string("settings_page.0.else.0.0.0.2.0.3.if0.1.0.0.0.0.title"), actions: BernControlActions(activate: { session_MainDraft.settingsPath = session_MainDraft.settingsPath + [App_SettingsRoute.desktopLyrics] }))
                                    }
                                    if !(bernWindow.tv) {
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernNavLink(value: App_SettingsRoute.localMusic) {
                                            BernRow(alignment: .center, spacing: 12.0) {
                                                SwiftUI.VStack(alignment: .center) {
                                                    SwiftUI.ZStack(alignment: .center) {
                                                        SwiftUI.Label(BernText.string("settings_page.0.else.0.0.0.2.0.4.if0.1.0.0.0.0.title"), systemImage: "folder")
                                                        .labelStyle(.iconOnly)
                                                        .font(.system(size: 15.0))
                                                    }
                                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                                }
                                                .frame(width: 22.0, height: nil, alignment: .top)
                                                SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.2.0.4.if0.1.0.1.content"))
                                                .bernFont()
                                            }
                                        }
                                        .bernControl("settings_page.settings_local_music", role: "link", label: BernText.string("settings_page.0.else.0.0.0.2.0.4.if0.1.0.0.0.0.title"), actions: BernControlActions(activate: { session_MainDraft.settingsPath = session_MainDraft.settingsPath + [App_SettingsRoute.localMusic] }))
                                    }
                                    SwiftUI.VStack(alignment: .leading) {
                                        SwiftUI.Divider()
                                    }
                                    .padding(.horizontal, 16.0)
                                    BernNavLink(value: App_SettingsRoute.appearance) {
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                SwiftUI.ZStack(alignment: .center) {
                                                    SwiftUI.Label(BernText.string("settings_page.0.else.0.0.0.2.0.6.0.0.0.0.title"), systemImage: "paintpalette")
                                                    .labelStyle(.iconOnly)
                                                    .font(.system(size: 15.0))
                                                }
                                                .modifier(BernSurface(style: BernStyles.stackQuiet))
                                            }
                                            .frame(width: 22.0, height: nil, alignment: .top)
                                            SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.2.0.6.0.1.content"))
                                            .bernFont()
                                        }
                                    }
                                    .bernControl("settings_page.settings_appearance", role: "link", label: BernText.string("settings_page.0.else.0.0.0.2.0.6.0.0.0.0.title"), actions: BernControlActions(activate: { session_MainDraft.settingsPath = session_MainDraft.settingsPath + [App_SettingsRoute.appearance] }))
                                    if (bernEngine.module_enji_fontsAvailable) && (!(bernWindow.tv)) {
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernNavLink(value: App_SettingsRoute.fonts) {
                                            BernRow(alignment: .center, spacing: 12.0) {
                                                SwiftUI.VStack(alignment: .center) {
                                                    SwiftUI.ZStack(alignment: .center) {
                                                        SwiftUI.Label(BernText.string("settings_page.0.else.0.0.0.2.0.7.if0.1.0.0.0.0.title"), systemImage: "textformat")
                                                        .labelStyle(.iconOnly)
                                                        .font(.system(size: 15.0))
                                                    }
                                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                                }
                                                .frame(width: 22.0, height: nil, alignment: .top)
                                                SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.2.0.7.if0.1.0.1.content"))
                                                .bernFont()
                                            }
                                        }
                                        .bernControl("settings_page.settings_fonts", role: "link", label: BernText.string("settings_page.0.else.0.0.0.2.0.7.if0.1.0.0.0.0.title"), actions: BernControlActions(activate: { session_MainDraft.settingsPath = session_MainDraft.settingsPath + [App_SettingsRoute.fonts] }))
                                    }
                                    if bernEngine.module_enji_miniWindowSupported {
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernNavLink(value: App_SettingsRoute.miniWindow) {
                                            BernRow(alignment: .center, spacing: 12.0) {
                                                SwiftUI.VStack(alignment: .center) {
                                                    SwiftUI.ZStack(alignment: .center) {
                                                        SwiftUI.Label(BernText.string("settings_page.0.else.0.0.0.2.0.8.if0.1.0.0.0.0.title"), systemImage: "pip.enter")
                                                        .labelStyle(.iconOnly)
                                                        .font(.system(size: 15.0))
                                                    }
                                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                                }
                                                .frame(width: 22.0, height: nil, alignment: .top)
                                                SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.2.0.8.if0.1.0.1.content"))
                                                .bernFont()
                                            }
                                        }
                                        .bernControl("settings_page.settings_mini_window", role: "link", label: BernText.string("settings_page.0.else.0.0.0.2.0.8.if0.1.0.0.0.0.title"), actions: BernControlActions(activate: { session_MainDraft.settingsPath = session_MainDraft.settingsPath + [App_SettingsRoute.miniWindow] }))
                                    }
                                    if (bernWindow.keyboard) && (!(bernWindow.tv)) {
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernNavLink(value: App_SettingsRoute.keys) {
                                            BernRow(alignment: .center, spacing: 12.0) {
                                                SwiftUI.VStack(alignment: .center) {
                                                    SwiftUI.ZStack(alignment: .center) {
                                                        SwiftUI.Label(BernText.string("settings_page.0.else.0.0.0.2.0.9.if0.1.0.0.0.0.title"), systemImage: "keyboard")
                                                        .labelStyle(.iconOnly)
                                                        .font(.system(size: 15.0))
                                                    }
                                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                                }
                                                .frame(width: 22.0, height: nil, alignment: .top)
                                                SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.2.0.9.if0.1.0.1.content"))
                                                .bernFont()
                                            }
                                        }
                                        .bernControl("settings_page.settings_keys", role: "link", label: BernText.string("settings_page.0.else.0.0.0.2.0.9.if0.1.0.0.0.0.title"), actions: BernControlActions(activate: { session_MainDraft.settingsPath = session_MainDraft.settingsPath + [App_SettingsRoute.keys] }))
                                    }
                                }
                            }
                            .modifier(BernSurface(style: BernStyles.stackCard))
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                    BernNavLink(value: App_SettingsRoute.features) {
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                SwiftUI.ZStack(alignment: .center) {
                                                    SwiftUI.Label(BernText.string("settings_page.0.else.0.0.0.3.0.0.0.0.0.0.title"), systemImage: "switch.2")
                                                    .labelStyle(.iconOnly)
                                                    .font(.system(size: 15.0))
                                                }
                                                .modifier(BernSurface(style: BernStyles.stackQuiet))
                                            }
                                            .frame(width: 22.0, height: nil, alignment: .top)
                                            SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.3.0.0.0.1.content"))
                                            .bernFont()
                                        }
                                    }
                                    .bernControl("settings_page.settings_features", role: "link", label: BernText.string("settings_page.0.else.0.0.0.3.0.0.0.0.0.0.title"), actions: BernControlActions(activate: { session_MainDraft.settingsPath = session_MainDraft.settingsPath + [App_SettingsRoute.features] }))
                                    SwiftUI.VStack(alignment: .leading) {
                                        SwiftUI.Divider()
                                    }
                                    .padding(.horizontal, 16.0)
                                    BernNavLink(value: App_SettingsRoute.runtimeLogs) {
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                SwiftUI.ZStack(alignment: .center) {
                                                    SwiftUI.Label(BernText.string("settings_page.0.else.0.0.0.3.0.5.0.0.0.0.title"), systemImage: "list.bullet.rectangle")
                                                    .labelStyle(.iconOnly)
                                                    .font(.system(size: 15.0))
                                                }
                                                .modifier(BernSurface(style: BernStyles.stackQuiet))
                                            }
                                            .frame(width: 22.0, height: nil, alignment: .top)
                                            SwiftUI.Text(verbatim: BernText.string("settings_page.0.else.0.0.0.3.0.5.0.1.content"))
                                            .bernFont()
                                        }
                                    }
                                    .bernControl("settings_page.settings_runtime_logs", role: "link", label: BernText.string("settings_page.0.else.0.0.0.3.0.5.0.0.0.0.title"), actions: BernControlActions(activate: { session_MainDraft.settingsPath = session_MainDraft.settingsPath + [App_SettingsRoute.runtimeLogs] }))
                                }
                            }
                            .modifier(BernSurface(style: BernStyles.stackCard))
                            SwiftUI.ZStack(alignment: .center) {
                                AppView_settings_identity()
                            }
                            .modifier(BernSurface(style: BernStyles.stackCard))
                        }
                        .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                        .padding(.vertical, Double(((bernWindow.compact) ? (Int64(12)) : (Int64(24)))))
                    }
                    .bernScrollRestoreContent()
                }
                .bernScrollRestore("settings", axis: .vertical, hasPosition: false)
            }
            .navigationDestination(for: App_SettingsRoute.self) { route in
                BernDetailContent {
                    switch route {
                        case .playback:
                            AppView_playback_settings()
                        case .lyrics:
                            AppView_lyrics_settings()
                        case .desktopLyrics:
                            AppView_desktop_lyrics_settings()
                        case .localMusic:
                            if !(bernWindow.tv) {
                                AppView_local_music_settings()
                            }
                        case .appearance:
                            AppView_appearance_settings()
                        case .fonts:
                            if !(bernWindow.tv) {
                                AppView_fonts_settings()
                            }
                        case .miniWindow:
                            AppView_mini_window_settings()
                        case .keys:
                            if (bernWindow.keyboard) && (!(bernWindow.tv)) {
                                AppView_keys_settings()
                            }
                        case .features:
                            AppView_optional_settings()
                        case .plugins, .webUi:
                            SwiftUI.EmptyView()
                        case .runtimeLogs:
                            AppView_runtime_logs_settings()
                    }
                }
            }
        }
        .bernControl("settings_page.settings_navigation", role: "navigation", label: "", actions: BernControlActions(back: { guard !session_MainDraft.settingsPath.isEmpty else { return false }; session_MainDraft.settingsPath.removeLast(); return true }, value: { String(session_MainDraft.settingsPath.count) }))
    }
}

