// View component: mini_window
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `mini_window` component.
struct AppView_mini_window: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MiniDraft.self) private var session_MiniDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
            SwiftUI.ZStack(alignment: .center) {
                BernRow(alignment: .center, spacing: 0.0, fillsHeight: true) {
                    AppView_mini_cover()
                    BernRow(alignment: .center, spacing: 0.0, fillsHeight: true) {
                        if bernWindow.hovered {
                            SwiftUI.Spacer(minLength: 0)
                            .layoutValue(key: BernRowSpacer.self, value: true)
                            BernRow(alignment: .center, spacing: 10.0) {
                                SwiftUI.Button(action: {
                                    bernEngine.enjiPreviousSong(from: bernWindow)
                                }) {
                                    SwiftUI.Label(BernText.string("mini_window.0.0.0.1.0.if0.1.0.label"), systemImage: "backward.end.fill")
                                    .labelStyle(.iconOnly)
                                    .font(.system(size: 13.0))
                                }
                                .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniCtrl, square: 26.0))
                                .bernDefaultTooltip(BernText.string("mini_window.0.0.0.1.0.if0.1.0.label"))
                                .disabled(!((bernEngine.module_enji_currentId) != (Int64(0))))
                                .bernControl("mini_window.mini_win_prev", role: "button", label: BernText.string("mini_window.0.0.0.1.0.if0.1.0.label"), enabled: (bernEngine.module_enji_currentId) != (Int64(0)), actions: BernControlActions(activate: { bernEngine.enjiPreviousSong(from: bernWindow) }))
                                if bernEngine.module_enji_playing {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiToggle(from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("mini_window.0.0.0.1.0.if0.1.1.if0.0.label"), systemImage: "pause.fill")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 13.0))
                                    }
                                    .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniPlayRing, square: 30.0))
                                    .bernDefaultTooltip(BernText.string("mini_window.0.0.0.1.0.if0.1.1.if0.0.label"))
                                    .bernControl("mini_window.mini_win_pause", role: "button", label: BernText.string("mini_window.0.0.0.1.0.if0.1.1.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggle(from: bernWindow) }))
                                } else {
                                    SwiftUI.Button(action: {
                                        bernEngine.enjiToggle(from: bernWindow)
                                    }) {
                                        SwiftUI.Label(BernText.string("mini_window.0.0.0.1.0.if0.1.1.else.0.label"), systemImage: "play.fill")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 13.0))
                                    }
                                    .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniPlayRing, square: 30.0))
                                    .bernDefaultTooltip(BernText.string("mini_window.0.0.0.1.0.if0.1.1.else.0.label"))
                                    .disabled(!((bernEngine.module_enji_currentId) != (Int64(0))))
                                    .bernControl("mini_window.mini_win_play", role: "button", label: BernText.string("mini_window.0.0.0.1.0.if0.1.1.else.0.label"), enabled: (bernEngine.module_enji_currentId) != (Int64(0)), actions: BernControlActions(activate: { bernEngine.enjiToggle(from: bernWindow) }))
                                }
                                SwiftUI.Button(action: {
                                    bernEngine.enjiNextSong(from: bernWindow)
                                }) {
                                    SwiftUI.Label(BernText.string("mini_window.0.0.0.1.0.if0.1.2.label"), systemImage: "forward.end.fill")
                                    .labelStyle(.iconOnly)
                                    .font(.system(size: 13.0))
                                }
                                .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniCtrl, square: 26.0))
                                .bernDefaultTooltip(BernText.string("mini_window.0.0.0.1.0.if0.1.2.label"))
                                .disabled(!((bernEngine.module_enji_currentId) != (Int64(0))))
                                .bernControl("mini_window.mini_win_next", role: "button", label: BernText.string("mini_window.0.0.0.1.0.if0.1.2.label"), enabled: (bernEngine.module_enji_currentId) != (Int64(0)), actions: BernControlActions(activate: { bernEngine.enjiNextSong(from: bernWindow) }))
                            }
                            SwiftUI.Spacer(minLength: 0)
                            .layoutValue(key: BernRowSpacer.self, value: true)
                        } else {
                            BernMarquee(duration: Double(bernEngine.module_enji_miniLyricDuration), phase: 0.0, paused: !(bernEngine.module_enji_playing), opacity: 1.0, mode: .overflow, align: .center, resetKey: String(describing: bernEngine.module_enji_miniLyricKey)) {
                                SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_miniLyricText))
                                .bernFont(style: "body", size: Double(bernEngine.module_enji_miniLyricSize), family: bernEngine.module_enji_lyricFont)
                                .bold(true)
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .bernTextEffect(bernEngine.module_enji_miniLyricEffectName)
                                .opacity(min(max(Double(bernEngine.module_enji_miniLyricOpacity), 0), 1))
                            }
                        }
                    }
                    .padding(.horizontal, 8.0)
                    .frame(width: nil, height: 48.0, alignment: .leading)
                    BernRow(alignment: .center, spacing: 4.0) {
                        SwiftUI.ZStack(alignment: .center) {
                            if bernEngine.module_enji_currentLiked {
                                SwiftUI.Button(action: {
                                    bernEngine.enjiToggleLike(from: bernWindow)
                                }) {
                                    SwiftUI.Label(BernText.string("mini_window.0.0.0.2.0.0.if0.0.label"), systemImage: "heart.fill")
                                    .labelStyle(.iconOnly)
                                    .font(.system(size: 13.0))
                                }
                                .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtnOn, square: 26.0))
                                .bernDefaultTooltip(BernText.string("mini_window.0.0.0.2.0.0.if0.0.label"))
                                .disabled(!(((bernEngine.module_enji_login) == (App_Login.`in`)) && ((bernEngine.module_enji_currentId) > (Int64(0)))))
                                .bernControl("mini_window.mini_win_unlike", role: "button", label: BernText.string("mini_window.0.0.0.2.0.0.if0.0.label"), enabled: ((bernEngine.module_enji_login) == (App_Login.`in`)) && ((bernEngine.module_enji_currentId) > (Int64(0))), actions: BernControlActions(activate: { bernEngine.enjiToggleLike(from: bernWindow) }))
                                .bernNudge(bernEngine.module_enji_currentLiked, motion: BernMotion(period: 0.42, damping: 0.42))
                            } else {
                                SwiftUI.Button(action: {
                                    bernEngine.enjiToggleLike(from: bernWindow)
                                }) {
                                    SwiftUI.Label(BernText.string("mini_window.0.0.0.2.0.0.else.0.label"), systemImage: "heart")
                                    .labelStyle(.iconOnly)
                                    .font(.system(size: 13.0))
                                }
                                .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtn, square: 26.0))
                                .bernDefaultTooltip(BernText.string("mini_window.0.0.0.2.0.0.else.0.label"))
                                .disabled(!(((bernEngine.module_enji_login) == (App_Login.`in`)) && ((bernEngine.module_enji_currentId) > (Int64(0)))))
                                .bernControl("mini_window.mini_win_like", role: "button", label: BernText.string("mini_window.0.0.0.2.0.0.else.0.label"), enabled: ((bernEngine.module_enji_login) == (App_Login.`in`)) && ((bernEngine.module_enji_currentId) > (Int64(0))), actions: BernControlActions(activate: { bernEngine.enjiToggleLike(from: bernWindow) }))
                            }
                        }
                        .frame(width: 26.0, height: 26.0)
                        .opacity(min(max(Double(((((bernEngine.module_enji_login) == (App_Login.`in`)) && ((bernEngine.module_enji_currentId) > (Int64(0)))) ? (Double(1.0)) : (Double(0.38)))), 0), 1))
                        AppView_mini_volume_button()
                        if bernEngine.module_enji_miniPlaylistOpen {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.Button(action: {
                                    bernEngine.enjiToggleMiniPlaylist(from: bernWindow)
                                }) {
                                    SwiftUI.Label(BernText.string("mini_window.0.0.0.2.2.if0.0.0.label"), systemImage: "list.bullet")
                                    .labelStyle(.iconOnly)
                                    .font(.system(size: 13.0))
                                }
                                .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtnOn, square: 26.0))
                                .bernDefaultTooltip(BernText.string("mini_window.0.0.0.2.2.if0.0.0.label"))
                                .bernControl("mini_window.mini_win_playlist_on", role: "button", label: BernText.string("mini_window.0.0.0.2.2.if0.0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMiniPlaylist(from: bernWindow) }))
                            }
                            .frame(width: 26.0, height: 26.0)
                            .modifier(BernSurface(style: BernStyles.stackMiniBtnActive))
                        } else {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.Button(action: {
                                    bernEngine.enjiToggleMiniPlaylist(from: bernWindow)
                                }) {
                                    SwiftUI.Label(BernText.string("mini_window.0.0.0.2.2.else.0.0.label"), systemImage: "list.bullet")
                                    .labelStyle(.iconOnly)
                                    .font(.system(size: 13.0))
                                }
                                .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniBtn, square: 26.0))
                                .bernDefaultTooltip(BernText.string("mini_window.0.0.0.2.2.else.0.0.label"))
                                .bernControl("mini_window.mini_win_playlist", role: "button", label: BernText.string("mini_window.0.0.0.2.2.else.0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiToggleMiniPlaylist(from: bernWindow) }))
                            }
                            .frame(width: 26.0, height: 26.0)
                        }
                        SwiftUI.VStack(alignment: .center, spacing: 2.0) {
                            SwiftUI.Button(action: {
                                bernEngine.enjiCloseMiniWindow(from: bernWindow)
                            }) {
                                SwiftUI.Label(BernText.string("mini_window.0.0.0.2.3.0.label"), systemImage: "xmark")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 10.0))
                            }
                            .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniCloseBtn, square: 18.0))
                            .bernDefaultTooltip(BernText.string("mini_window.0.0.0.2.3.0.label"))
                            .bernControl("mini_window.mini_win_close", role: "button", label: BernText.string("mini_window.0.0.0.2.3.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCloseMiniWindow(from: bernWindow) }))
                            SwiftUI.Button(action: {
                                bernEngine.enjiRestoreFromMini(from: bernWindow)
                            }) {
                                SwiftUI.Label(BernText.string("mini_window.0.0.0.2.3.1.label"), systemImage: "square")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 10.0))
                            }
                            .buttonStyle(BernButtonStyle(style: BernStyles.iconButtonMiniWinBtn, square: 18.0))
                            .bernDefaultTooltip(BernText.string("mini_window.0.0.0.2.3.1.label"))
                            .bernControl("mini_window.mini_win_restore", role: "button", label: BernText.string("mini_window.0.0.0.2.3.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiRestoreFromMini(from: bernWindow) }))
                        }
                        .padding(.horizontal, 2.0)
                    }
                }
                .padding(.horizontal, 5.0)
                .frame(width: nil, height: 48.0, alignment: .leading)
            }
            .frame(width: nil, height: 48.0)
            if bernEngine.module_enji_miniVolumeOpen {
                AppView_mini_volume_strip()
            }
            if bernEngine.module_enji_miniPlaylistOpen {
                AppView_mini_playlist_drawer()
            }
        }
        .background {
            BernWatch(value: bernEngine.module_enji_miniPlaylistScrollTick) { session_MiniDraft.queuePos = bernEngine.module_enji_queueAt }
        }
        .transformEnvironment(\.bernReduceMotion) { $0 = $0 || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) }
    }
}

