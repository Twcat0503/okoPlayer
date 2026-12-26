// View component: keys_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `keys_settings` component.
struct AppView_keys_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.0.content"))
                    .bernFont(style: "large_title")
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.1.0.0.0.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if (bernEngine.module_enji_keys.playPause) != (bernEngine.module_enji_defaultKeys.playPause) {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetShortcut(App_KeyAction.playPause, from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("keys_settings.0.0.1.0.0.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                        .labelStyle(.iconOnly)
                                    }
                                    .bernButtonLook(.flat)
                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.1.0.0.2.if0.0.label"))
                                    .bernFeedback(BernStyles.iconButton)
                                    .bernControl("keys_settings.key_play_pause_default", role: "button", label: BernText.string("keys_settings.0.0.1.0.0.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.playPause, from: bernWindow) }))
                                }
                                BernShortcutInput(current: bernEngine.module_enji_keys.playPause, label: BernText.string("keys_settings.0.0.1.0.0.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.playPause, newValue, from: bernWindow) })
                                .bernControl("keys_settings.key_play_pause", role: "shortcut_input", label: BernText.string("keys_settings.0.0.1.0.0.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.playPause, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.playPause }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            SwiftUI.VStack(alignment: .leading) {
                                SwiftUI.Divider()
                            }
                            .padding(.horizontal, 16.0)
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.1.0.2.0.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if (bernEngine.module_enji_keys.previousSong) != (bernEngine.module_enji_defaultKeys.previousSong) {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetShortcut(App_KeyAction.previousSong, from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("keys_settings.0.0.1.0.2.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                        .labelStyle(.iconOnly)
                                    }
                                    .bernButtonLook(.flat)
                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.1.0.2.2.if0.0.label"))
                                    .bernFeedback(BernStyles.iconButton)
                                    .bernControl("keys_settings.key_previous_song_default", role: "button", label: BernText.string("keys_settings.0.0.1.0.2.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.previousSong, from: bernWindow) }))
                                }
                                BernShortcutInput(current: bernEngine.module_enji_keys.previousSong, label: BernText.string("keys_settings.0.0.1.0.2.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.previousSong, newValue, from: bernWindow) })
                                .bernControl("keys_settings.key_previous_song", role: "shortcut_input", label: BernText.string("keys_settings.0.0.1.0.2.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.previousSong, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.previousSong }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            SwiftUI.VStack(alignment: .leading) {
                                SwiftUI.Divider()
                            }
                            .padding(.horizontal, 16.0)
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.1.0.4.0.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if (bernEngine.module_enji_keys.nextSong) != (bernEngine.module_enji_defaultKeys.nextSong) {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetShortcut(App_KeyAction.nextSong, from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("keys_settings.0.0.1.0.4.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                        .labelStyle(.iconOnly)
                                    }
                                    .bernButtonLook(.flat)
                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.1.0.4.2.if0.0.label"))
                                    .bernFeedback(BernStyles.iconButton)
                                    .bernControl("keys_settings.key_next_song_default", role: "button", label: BernText.string("keys_settings.0.0.1.0.4.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.nextSong, from: bernWindow) }))
                                }
                                BernShortcutInput(current: bernEngine.module_enji_keys.nextSong, label: BernText.string("keys_settings.0.0.1.0.4.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.nextSong, newValue, from: bernWindow) })
                                .bernControl("keys_settings.key_next_song", role: "shortcut_input", label: BernText.string("keys_settings.0.0.1.0.4.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.nextSong, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.nextSong }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            SwiftUI.VStack(alignment: .leading) {
                                SwiftUI.Divider()
                            }
                            .padding(.horizontal, 16.0)
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.1.0.6.0.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if (bernEngine.module_enji_keys.volumeUp) != (bernEngine.module_enji_defaultKeys.volumeUp) {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetShortcut(App_KeyAction.volumeUp, from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("keys_settings.0.0.1.0.6.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                        .labelStyle(.iconOnly)
                                    }
                                    .bernButtonLook(.flat)
                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.1.0.6.2.if0.0.label"))
                                    .bernFeedback(BernStyles.iconButton)
                                    .bernControl("keys_settings.key_volume_up_default", role: "button", label: BernText.string("keys_settings.0.0.1.0.6.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.volumeUp, from: bernWindow) }))
                                }
                                BernShortcutInput(current: bernEngine.module_enji_keys.volumeUp, label: BernText.string("keys_settings.0.0.1.0.6.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.volumeUp, newValue, from: bernWindow) })
                                .bernControl("keys_settings.key_volume_up", role: "shortcut_input", label: BernText.string("keys_settings.0.0.1.0.6.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.volumeUp, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.volumeUp }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            SwiftUI.VStack(alignment: .leading) {
                                SwiftUI.Divider()
                            }
                            .padding(.horizontal, 16.0)
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.1.0.8.0.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if (bernEngine.module_enji_keys.volumeDown) != (bernEngine.module_enji_defaultKeys.volumeDown) {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetShortcut(App_KeyAction.volumeDown, from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("keys_settings.0.0.1.0.8.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                        .labelStyle(.iconOnly)
                                    }
                                    .bernButtonLook(.flat)
                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.1.0.8.2.if0.0.label"))
                                    .bernFeedback(BernStyles.iconButton)
                                    .bernControl("keys_settings.key_volume_down_default", role: "button", label: BernText.string("keys_settings.0.0.1.0.8.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.volumeDown, from: bernWindow) }))
                                }
                                BernShortcutInput(current: bernEngine.module_enji_keys.volumeDown, label: BernText.string("keys_settings.0.0.1.0.8.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.volumeDown, newValue, from: bernWindow) })
                                .bernControl("keys_settings.key_volume_down", role: "shortcut_input", label: BernText.string("keys_settings.0.0.1.0.8.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.volumeDown, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.volumeDown }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            SwiftUI.VStack(alignment: .leading) {
                                SwiftUI.Divider()
                            }
                            .padding(.horizontal, 16.0)
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.1.0.10.0.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if (bernEngine.module_enji_keys.mute) != (bernEngine.module_enji_defaultKeys.mute) {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetShortcut(App_KeyAction.mute, from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("keys_settings.0.0.1.0.10.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                        .labelStyle(.iconOnly)
                                    }
                                    .bernButtonLook(.flat)
                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.1.0.10.2.if0.0.label"))
                                    .bernFeedback(BernStyles.iconButton)
                                    .bernControl("keys_settings.key_mute_default", role: "button", label: BernText.string("keys_settings.0.0.1.0.10.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.mute, from: bernWindow) }))
                                }
                                BernShortcutInput(current: bernEngine.module_enji_keys.mute, label: BernText.string("keys_settings.0.0.1.0.10.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.mute, newValue, from: bernWindow) })
                                .bernControl("keys_settings.key_mute", role: "shortcut_input", label: BernText.string("keys_settings.0.0.1.0.10.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.mute, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.mute }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            SwiftUI.VStack(alignment: .leading) {
                                SwiftUI.Divider()
                            }
                            .padding(.horizontal, 16.0)
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.1.0.12.0.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if (bernEngine.module_enji_keys.nextMode) != (bernEngine.module_enji_defaultKeys.nextMode) {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetShortcut(App_KeyAction.nextMode, from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("keys_settings.0.0.1.0.12.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                        .labelStyle(.iconOnly)
                                    }
                                    .bernButtonLook(.flat)
                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.1.0.12.2.if0.0.label"))
                                    .bernFeedback(BernStyles.iconButton)
                                    .bernControl("keys_settings.key_next_mode_default", role: "button", label: BernText.string("keys_settings.0.0.1.0.12.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.nextMode, from: bernWindow) }))
                                }
                                BernShortcutInput(current: bernEngine.module_enji_keys.nextMode, label: BernText.string("keys_settings.0.0.1.0.12.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.nextMode, newValue, from: bernWindow) })
                                .bernControl("keys_settings.key_next_mode", role: "shortcut_input", label: BernText.string("keys_settings.0.0.1.0.12.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.nextMode, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.nextMode }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            if bernEngine.module_enji_netease {
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 8.0) {
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.1.0.13.if0.1.0.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    if (bernEngine.module_enji_keys.toggleLike) != (bernEngine.module_enji_defaultKeys.toggleLike) {
                                        SwiftUI.Button(action: {
                                            bernEngine.enjiResetShortcut(App_KeyAction.toggleLike, from: bernWindow)
                                        }) {
                                            SwiftUI.Label(BernText.string("keys_settings.0.0.1.0.13.if0.1.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                            .labelStyle(.iconOnly)
                                        }
                                        .bernButtonLook(.flat)
                                        .bernDefaultTooltip(BernText.string("keys_settings.0.0.1.0.13.if0.1.2.if0.0.label"))
                                        .bernFeedback(BernStyles.iconButton)
                                        .bernControl("keys_settings.key_toggle_like_default", role: "button", label: BernText.string("keys_settings.0.0.1.0.13.if0.1.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.toggleLike, from: bernWindow) }))
                                    }
                                    BernShortcutInput(current: bernEngine.module_enji_keys.toggleLike, label: BernText.string("keys_settings.0.0.1.0.13.if0.1.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.toggleLike, newValue, from: bernWindow) })
                                    .bernControl("keys_settings.key_toggle_like", role: "shortcut_input", label: BernText.string("keys_settings.0.0.1.0.13.if0.1.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.toggleLike, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.toggleLike }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                        }
                    }
                    .modifier(BernSurface(style: BernStyles.stackCard))
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                            if bernEngine.module_enji_desktopLyricsSupported {
                                BernRow(alignment: .center, spacing: 8.0) {
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.2.0.0.if0.0.0.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    if (bernEngine.module_enji_keys.desktopLyrics) != (bernEngine.module_enji_defaultKeys.desktopLyrics) {
                                        SwiftUI.Button(action: {
                                            bernEngine.enjiResetShortcut(App_KeyAction.desktopLyrics, from: bernWindow)
                                        }) {
                                            SwiftUI.Label(BernText.string("keys_settings.0.0.2.0.0.if0.0.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                            .labelStyle(.iconOnly)
                                        }
                                        .bernButtonLook(.flat)
                                        .bernDefaultTooltip(BernText.string("keys_settings.0.0.2.0.0.if0.0.2.if0.0.label"))
                                        .bernFeedback(BernStyles.iconButton)
                                        .bernControl("keys_settings.key_desktop_lyrics_default", role: "button", label: BernText.string("keys_settings.0.0.2.0.0.if0.0.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.desktopLyrics, from: bernWindow) }))
                                    }
                                    BernShortcutInput(current: bernEngine.module_enji_keys.desktopLyrics, label: BernText.string("keys_settings.0.0.2.0.0.if0.0.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.desktopLyrics, newValue, from: bernWindow) })
                                    .bernControl("keys_settings.key_desktop_lyrics", role: "shortcut_input", label: BernText.string("keys_settings.0.0.2.0.0.if0.0.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.desktopLyrics, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.desktopLyrics }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                            if bernEngine.module_enji_miniWindowSupported {
                                if bernEngine.module_enji_desktopLyricsSupported {
                                    SwiftUI.VStack(alignment: .leading) {
                                        SwiftUI.Divider()
                                    }
                                    .padding(.horizontal, 16.0)
                                }
                                BernRow(alignment: .center, spacing: 8.0) {
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.2.0.1.if0.1.0.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    if (bernEngine.module_enji_keys.miniWindow) != (bernEngine.module_enji_defaultKeys.miniWindow) {
                                        SwiftUI.Button(action: {
                                            bernEngine.enjiResetShortcut(App_KeyAction.miniWindow, from: bernWindow)
                                        }) {
                                            SwiftUI.Label(BernText.string("keys_settings.0.0.2.0.1.if0.1.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                            .labelStyle(.iconOnly)
                                        }
                                        .bernButtonLook(.flat)
                                        .bernDefaultTooltip(BernText.string("keys_settings.0.0.2.0.1.if0.1.2.if0.0.label"))
                                        .bernFeedback(BernStyles.iconButton)
                                        .bernControl("keys_settings.key_mini_window_default", role: "button", label: BernText.string("keys_settings.0.0.2.0.1.if0.1.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.miniWindow, from: bernWindow) }))
                                    }
                                    BernShortcutInput(current: bernEngine.module_enji_keys.miniWindow, label: BernText.string("keys_settings.0.0.2.0.1.if0.1.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.miniWindow, newValue, from: bernWindow) })
                                    .bernControl("keys_settings.key_mini_window", role: "shortcut_input", label: BernText.string("keys_settings.0.0.2.0.1.if0.1.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.miniWindow, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.miniWindow }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                            if (bernEngine.module_enji_desktopLyricsSupported) || (bernEngine.module_enji_miniWindowSupported) {
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                            }
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.2.0.3.0.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if (bernEngine.module_enji_keys.lyricLarger) != (bernEngine.module_enji_defaultKeys.lyricLarger) {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetShortcut(App_KeyAction.lyricLarger, from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("keys_settings.0.0.2.0.3.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                        .labelStyle(.iconOnly)
                                    }
                                    .bernButtonLook(.flat)
                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.2.0.3.2.if0.0.label"))
                                    .bernFeedback(BernStyles.iconButton)
                                    .bernControl("keys_settings.key_lyric_larger_default", role: "button", label: BernText.string("keys_settings.0.0.2.0.3.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.lyricLarger, from: bernWindow) }))
                                }
                                BernShortcutInput(current: bernEngine.module_enji_keys.lyricLarger, label: BernText.string("keys_settings.0.0.2.0.3.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.lyricLarger, newValue, from: bernWindow) })
                                .bernControl("keys_settings.key_lyric_larger", role: "shortcut_input", label: BernText.string("keys_settings.0.0.2.0.3.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.lyricLarger, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.lyricLarger }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            SwiftUI.VStack(alignment: .leading) {
                                SwiftUI.Divider()
                            }
                            .padding(.horizontal, 16.0)
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.2.0.5.0.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if (bernEngine.module_enji_keys.lyricSmaller) != (bernEngine.module_enji_defaultKeys.lyricSmaller) {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetShortcut(App_KeyAction.lyricSmaller, from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("keys_settings.0.0.2.0.5.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                        .labelStyle(.iconOnly)
                                    }
                                    .bernButtonLook(.flat)
                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.2.0.5.2.if0.0.label"))
                                    .bernFeedback(BernStyles.iconButton)
                                    .bernControl("keys_settings.key_lyric_smaller_default", role: "button", label: BernText.string("keys_settings.0.0.2.0.5.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.lyricSmaller, from: bernWindow) }))
                                }
                                BernShortcutInput(current: bernEngine.module_enji_keys.lyricSmaller, label: BernText.string("keys_settings.0.0.2.0.5.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.lyricSmaller, newValue, from: bernWindow) })
                                .bernControl("keys_settings.key_lyric_smaller", role: "shortcut_input", label: BernText.string("keys_settings.0.0.2.0.5.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.lyricSmaller, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.lyricSmaller }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            SwiftUI.VStack(alignment: .leading) {
                                SwiftUI.Divider()
                            }
                            .padding(.horizontal, 16.0)
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.2.0.7.0.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if (bernEngine.module_enji_keys.lyricReset) != (bernEngine.module_enji_defaultKeys.lyricReset) {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetShortcut(App_KeyAction.lyricReset, from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("keys_settings.0.0.2.0.7.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                        .labelStyle(.iconOnly)
                                    }
                                    .bernButtonLook(.flat)
                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.2.0.7.2.if0.0.label"))
                                    .bernFeedback(BernStyles.iconButton)
                                    .bernControl("keys_settings.key_lyric_reset_default", role: "button", label: BernText.string("keys_settings.0.0.2.0.7.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetShortcut(App_KeyAction.lyricReset, from: bernWindow) }))
                                }
                                BernShortcutInput(current: bernEngine.module_enji_keys.lyricReset, label: BernText.string("keys_settings.0.0.2.0.7.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetShortcut(App_KeyAction.lyricReset, newValue, from: bernWindow) })
                                .bernControl("keys_settings.key_lyric_reset", role: "shortcut_input", label: BernText.string("keys_settings.0.0.2.0.7.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetShortcut(App_KeyAction.lyricReset, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_keys.lyricReset }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                        }
                    }
                    .modifier(BernSurface(style: BernStyles.stackCard))
                    BernRow(alignment: .center, spacing: 12.0) {
                        SwiftUI.Group {
                            SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.3.0.content"))
                            .bernFont(style: "caption")
                            .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        SwiftUI.Button(action: {
                            bernEngine.enjiResetShortcuts(from: bernWindow)
                        }) {
                            SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.3.2.label"))
                        }
                        .bernButtonLook(.secondary)
                        .disabled(!(bernEngine.module_enji_keysChanged))
                        .bernControl("keys_settings.keys_defaults", role: "button", label: BernText.string("keys_settings.0.0.3.2.label"), enabled: bernEngine.module_enji_keysChanged, actions: BernControlActions(activate: { bernEngine.enjiResetShortcuts(from: bernWindow) }))
                    }
                    .padding(.horizontal, 4.0)
                    if bernEngine.module_enji_globalShortcutsSupported {
                        SwiftUI.VStack(alignment: .leading, spacing: 12.0) {
                            SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.0.content"))
                            .bernFont(style: "title2")
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.Group {
                                            SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.1.0.0.0.content"))
                                            .bernFont()
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_globalShortcutsEnabled }, set: { newValue in bernEngine.enjiSetGlobalShortcutsEnabled(newValue, from: bernWindow) })) {
                                            SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.1.0.0.2.label"))
                                        }
                                        .labelsHidden()
                                        .bernAccentTint()
                                        .toggleStyle(.switch)
                                        .bernControl("keys_settings.global_shortcuts_enabled", role: "switch", label: BernText.string("keys_settings.0.0.4.if0.0.1.0.0.2.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetGlobalShortcutsEnabled(newValue, from: bernWindow) }, value: { bernEngine.module_enji_globalShortcutsEnabled ? "true" : "false" }))
                                    }
                                    .padding(.horizontal, 16.0)
                                    .padding(.vertical, 10.0)
                                }
                            }
                            .modifier(BernSurface(style: BernStyles.stackCard))
                            if bernEngine.module_enji_globalShortcutsEnabled {
                                SwiftUI.ZStack(alignment: .center) {
                                    SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                        BernRow(alignment: .center, spacing: 8.0) {
                                            SwiftUI.Group {
                                                SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.0.0.content"))
                                                .bernFont()
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            if (bernEngine.module_enji_globalKeys.playPause) != (bernEngine.module_enji_defaultGlobalKeys.playPause) {
                                                SwiftUI.Button(action: {
                                                    bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.playPause, from: bernWindow)
                                                }) {
                                                    SwiftUI.Label(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.0.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                                    .labelStyle(.iconOnly)
                                                }
                                                .bernButtonLook(.flat)
                                                .bernDefaultTooltip(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.0.2.if0.0.label"))
                                                .bernFeedback(BernStyles.iconButton)
                                                .bernControl("keys_settings.global_key_play_pause_default", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.0.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.playPause, from: bernWindow) }))
                                            }
                                            BernShortcutInput(current: bernEngine.module_enji_globalKeys.playPause, label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.0.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.playPause, newValue, from: bernWindow) })
                                            .bernControl("keys_settings.global_key_play_pause", role: "shortcut_input", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.0.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.playPause, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_globalKeys.playPause }))
                                        }
                                        .padding(.horizontal, 16.0)
                                        .padding(.vertical, 10.0)
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernRow(alignment: .center, spacing: 8.0) {
                                            SwiftUI.Group {
                                                SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.2.0.content"))
                                                .bernFont()
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            if (bernEngine.module_enji_globalKeys.previousSong) != (bernEngine.module_enji_defaultGlobalKeys.previousSong) {
                                                SwiftUI.Button(action: {
                                                    bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.previousSong, from: bernWindow)
                                                }) {
                                                    SwiftUI.Label(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.2.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                                    .labelStyle(.iconOnly)
                                                }
                                                .bernButtonLook(.flat)
                                                .bernDefaultTooltip(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.2.2.if0.0.label"))
                                                .bernFeedback(BernStyles.iconButton)
                                                .bernControl("keys_settings.global_key_previous_song_default", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.2.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.previousSong, from: bernWindow) }))
                                            }
                                            BernShortcutInput(current: bernEngine.module_enji_globalKeys.previousSong, label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.2.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.previousSong, newValue, from: bernWindow) })
                                            .bernControl("keys_settings.global_key_previous_song", role: "shortcut_input", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.2.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.previousSong, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_globalKeys.previousSong }))
                                        }
                                        .padding(.horizontal, 16.0)
                                        .padding(.vertical, 10.0)
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernRow(alignment: .center, spacing: 8.0) {
                                            SwiftUI.Group {
                                                SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.4.0.content"))
                                                .bernFont()
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            if (bernEngine.module_enji_globalKeys.nextSong) != (bernEngine.module_enji_defaultGlobalKeys.nextSong) {
                                                SwiftUI.Button(action: {
                                                    bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.nextSong, from: bernWindow)
                                                }) {
                                                    SwiftUI.Label(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.4.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                                    .labelStyle(.iconOnly)
                                                }
                                                .bernButtonLook(.flat)
                                                .bernDefaultTooltip(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.4.2.if0.0.label"))
                                                .bernFeedback(BernStyles.iconButton)
                                                .bernControl("keys_settings.global_key_next_song_default", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.4.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.nextSong, from: bernWindow) }))
                                            }
                                            BernShortcutInput(current: bernEngine.module_enji_globalKeys.nextSong, label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.4.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.nextSong, newValue, from: bernWindow) })
                                            .bernControl("keys_settings.global_key_next_song", role: "shortcut_input", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.4.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.nextSong, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_globalKeys.nextSong }))
                                        }
                                        .padding(.horizontal, 16.0)
                                        .padding(.vertical, 10.0)
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernRow(alignment: .center, spacing: 8.0) {
                                            SwiftUI.Group {
                                                SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.6.0.content"))
                                                .bernFont()
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            if (bernEngine.module_enji_globalKeys.volumeUp) != (bernEngine.module_enji_defaultGlobalKeys.volumeUp) {
                                                SwiftUI.Button(action: {
                                                    bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.volumeUp, from: bernWindow)
                                                }) {
                                                    SwiftUI.Label(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.6.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                                    .labelStyle(.iconOnly)
                                                }
                                                .bernButtonLook(.flat)
                                                .bernDefaultTooltip(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.6.2.if0.0.label"))
                                                .bernFeedback(BernStyles.iconButton)
                                                .bernControl("keys_settings.global_key_volume_up_default", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.6.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.volumeUp, from: bernWindow) }))
                                            }
                                            BernShortcutInput(current: bernEngine.module_enji_globalKeys.volumeUp, label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.6.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.volumeUp, newValue, from: bernWindow) })
                                            .bernControl("keys_settings.global_key_volume_up", role: "shortcut_input", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.6.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.volumeUp, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_globalKeys.volumeUp }))
                                        }
                                        .padding(.horizontal, 16.0)
                                        .padding(.vertical, 10.0)
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernRow(alignment: .center, spacing: 8.0) {
                                            SwiftUI.Group {
                                                SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.8.0.content"))
                                                .bernFont()
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            if (bernEngine.module_enji_globalKeys.volumeDown) != (bernEngine.module_enji_defaultGlobalKeys.volumeDown) {
                                                SwiftUI.Button(action: {
                                                    bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.volumeDown, from: bernWindow)
                                                }) {
                                                    SwiftUI.Label(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.8.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                                    .labelStyle(.iconOnly)
                                                }
                                                .bernButtonLook(.flat)
                                                .bernDefaultTooltip(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.8.2.if0.0.label"))
                                                .bernFeedback(BernStyles.iconButton)
                                                .bernControl("keys_settings.global_key_volume_down_default", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.8.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.volumeDown, from: bernWindow) }))
                                            }
                                            BernShortcutInput(current: bernEngine.module_enji_globalKeys.volumeDown, label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.8.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.volumeDown, newValue, from: bernWindow) })
                                            .bernControl("keys_settings.global_key_volume_down", role: "shortcut_input", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.8.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.volumeDown, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_globalKeys.volumeDown }))
                                        }
                                        .padding(.horizontal, 16.0)
                                        .padding(.vertical, 10.0)
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernRow(alignment: .center, spacing: 8.0) {
                                            SwiftUI.Group {
                                                SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.10.0.content"))
                                                .bernFont()
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            if (bernEngine.module_enji_globalKeys.mute) != (bernEngine.module_enji_defaultGlobalKeys.mute) {
                                                SwiftUI.Button(action: {
                                                    bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.mute, from: bernWindow)
                                                }) {
                                                    SwiftUI.Label(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.10.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                                    .labelStyle(.iconOnly)
                                                }
                                                .bernButtonLook(.flat)
                                                .bernDefaultTooltip(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.10.2.if0.0.label"))
                                                .bernFeedback(BernStyles.iconButton)
                                                .bernControl("keys_settings.global_key_mute_default", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.10.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.mute, from: bernWindow) }))
                                            }
                                            BernShortcutInput(current: bernEngine.module_enji_globalKeys.mute, label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.10.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.mute, newValue, from: bernWindow) })
                                            .bernControl("keys_settings.global_key_mute", role: "shortcut_input", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.10.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.mute, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_globalKeys.mute }))
                                        }
                                        .padding(.horizontal, 16.0)
                                        .padding(.vertical, 10.0)
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernRow(alignment: .center, spacing: 8.0) {
                                            SwiftUI.Group {
                                                SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.12.0.content"))
                                                .bernFont()
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            if (bernEngine.module_enji_globalKeys.nextMode) != (bernEngine.module_enji_defaultGlobalKeys.nextMode) {
                                                SwiftUI.Button(action: {
                                                    bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.nextMode, from: bernWindow)
                                                }) {
                                                    SwiftUI.Label(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.12.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                                    .labelStyle(.iconOnly)
                                                }
                                                .bernButtonLook(.flat)
                                                .bernDefaultTooltip(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.12.2.if0.0.label"))
                                                .bernFeedback(BernStyles.iconButton)
                                                .bernControl("keys_settings.global_key_next_mode_default", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.12.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.nextMode, from: bernWindow) }))
                                            }
                                            BernShortcutInput(current: bernEngine.module_enji_globalKeys.nextMode, label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.12.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.nextMode, newValue, from: bernWindow) })
                                            .bernControl("keys_settings.global_key_next_mode", role: "shortcut_input", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.12.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.nextMode, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_globalKeys.nextMode }))
                                        }
                                        .padding(.horizontal, 16.0)
                                        .padding(.vertical, 10.0)
                                        if bernEngine.module_enji_netease {
                                            SwiftUI.VStack(alignment: .leading) {
                                                SwiftUI.Divider()
                                            }
                                            .padding(.horizontal, 16.0)
                                            BernRow(alignment: .center, spacing: 8.0) {
                                                SwiftUI.Group {
                                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.13.if0.1.0.content"))
                                                    .bernFont()
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                if (bernEngine.module_enji_globalKeys.toggleLike) != (bernEngine.module_enji_defaultGlobalKeys.toggleLike) {
                                                    SwiftUI.Button(action: {
                                                        bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.toggleLike, from: bernWindow)
                                                    }) {
                                                        SwiftUI.Label(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.13.if0.1.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                                        .labelStyle(.iconOnly)
                                                    }
                                                    .bernButtonLook(.flat)
                                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.13.if0.1.2.if0.0.label"))
                                                    .bernFeedback(BernStyles.iconButton)
                                                    .bernControl("keys_settings.global_key_toggle_like_default", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.13.if0.1.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.toggleLike, from: bernWindow) }))
                                                }
                                                BernShortcutInput(current: bernEngine.module_enji_globalKeys.toggleLike, label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.13.if0.1.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.toggleLike, newValue, from: bernWindow) })
                                                .bernControl("keys_settings.global_key_toggle_like", role: "shortcut_input", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.13.if0.1.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.toggleLike, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_globalKeys.toggleLike }))
                                            }
                                            .padding(.horizontal, 16.0)
                                            .padding(.vertical, 10.0)
                                        }
                                        if bernEngine.module_enji_desktopLyricsSupported {
                                            SwiftUI.VStack(alignment: .leading) {
                                                SwiftUI.Divider()
                                            }
                                            .padding(.horizontal, 16.0)
                                            BernRow(alignment: .center, spacing: 8.0) {
                                                SwiftUI.Group {
                                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.14.if0.1.0.content"))
                                                    .bernFont()
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                if (bernEngine.module_enji_globalKeys.desktopLyrics) != (bernEngine.module_enji_defaultGlobalKeys.desktopLyrics) {
                                                    SwiftUI.Button(action: {
                                                        bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.desktopLyrics, from: bernWindow)
                                                    }) {
                                                        SwiftUI.Label(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.14.if0.1.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                                        .labelStyle(.iconOnly)
                                                    }
                                                    .bernButtonLook(.flat)
                                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.14.if0.1.2.if0.0.label"))
                                                    .bernFeedback(BernStyles.iconButton)
                                                    .bernControl("keys_settings.global_key_desktop_lyrics_default", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.14.if0.1.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.desktopLyrics, from: bernWindow) }))
                                                }
                                                BernShortcutInput(current: bernEngine.module_enji_globalKeys.desktopLyrics, label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.14.if0.1.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.desktopLyrics, newValue, from: bernWindow) })
                                                .bernControl("keys_settings.global_key_desktop_lyrics", role: "shortcut_input", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.14.if0.1.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.desktopLyrics, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_globalKeys.desktopLyrics }))
                                            }
                                            .padding(.horizontal, 16.0)
                                            .padding(.vertical, 10.0)
                                        }
                                        if bernEngine.module_enji_miniWindowSupported {
                                            SwiftUI.VStack(alignment: .leading) {
                                                SwiftUI.Divider()
                                            }
                                            .padding(.horizontal, 16.0)
                                            BernRow(alignment: .center, spacing: 8.0) {
                                                SwiftUI.Group {
                                                    SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.15.if0.1.0.content"))
                                                    .bernFont()
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                if (bernEngine.module_enji_globalKeys.miniWindow) != (bernEngine.module_enji_defaultGlobalKeys.miniWindow) {
                                                    SwiftUI.Button(action: {
                                                        bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.miniWindow, from: bernWindow)
                                                    }) {
                                                        SwiftUI.Label(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.15.if0.1.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath")
                                                        .labelStyle(.iconOnly)
                                                    }
                                                    .bernButtonLook(.flat)
                                                    .bernDefaultTooltip(BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.15.if0.1.2.if0.0.label"))
                                                    .bernFeedback(BernStyles.iconButton)
                                                    .bernControl("keys_settings.global_key_mini_window_default", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.15.if0.1.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcut(App_GlobalKeyAction.miniWindow, from: bernWindow) }))
                                                }
                                                BernShortcutInput(current: bernEngine.module_enji_globalKeys.miniWindow, label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.15.if0.1.3.label"), labelHidden: true, prompt: BernText.string("bern.shortcut.prompt"), empty: BernText.string("bern.shortcut.none"), commit: { newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.miniWindow, newValue, from: bernWindow) })
                                                .bernControl("keys_settings.global_key_mini_window", role: "shortcut_input", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.0.0.15.if0.1.3.label"), enabled: true, actions: BernControlActions(edit: { text in if let keys = BernShortcuts.normalized(text) { ({ newValue in bernEngine.enjiSetGlobalShortcut(App_GlobalKeyAction.miniWindow, newValue, from: bernWindow) })(keys) } }, value: { bernEngine.module_enji_globalKeys.miniWindow }))
                                            }
                                            .padding(.horizontal, 16.0)
                                            .padding(.vertical, 10.0)
                                        }
                                    }
                                }
                                .modifier(BernSurface(style: BernStyles.stackCard))
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.1.0.content"))
                                        .bernFont(style: "caption")
                                        .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiResetGlobalShortcuts(from: bernWindow)
                                    }) {
                                        SwiftUI.Text(verbatim: BernText.string("keys_settings.0.0.4.if0.0.2.if0.1.2.label"))
                                    }
                                    .bernButtonLook(.secondary)
                                    .disabled(!(bernEngine.module_enji_globalKeysChanged))
                                    .bernControl("keys_settings.global_keys_defaults", role: "button", label: BernText.string("keys_settings.0.0.4.if0.0.2.if0.1.2.label"), enabled: bernEngine.module_enji_globalKeysChanged, actions: BernControlActions(activate: { bernEngine.enjiResetGlobalShortcuts(from: bernWindow) }))
                                }
                                .padding(.horizontal, 4.0)
                            }
                        }
                    }
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(12)) : (Int64(24)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("settings:keys", axis: .vertical, hasPosition: false)
    }
}

