// View component: sleep_timer_popover
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `sleep_timer_popover` component.
struct AppView_sleep_timer_popover: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
            if bernEngine.module_enji_sleepTimerActive {
                BernRow(alignment: .center, spacing: 8.0) {
                    SwiftUI.ZStack(alignment: .center) {
                        if bernEngine.module_enji_sleepTimerEndOfTrack {
                            SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.0.if0.0.0.0.if0.0.content"))
                            .bernFont(style: "subheadline")
                            .bold(true)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        } else {
                            SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_sleepTimerCountdown))
                            .bernFont(style: "headline")
                            .bold(true)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        }
                    }
                    .modifier(BernSurface(style: BernStyles.stackTint))
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                    SwiftUI.Button(action: {
                        bernEngine.enjiClearSleepTimer(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.0.if0.0.2.label"))
                    }
                    .bernButtonLook(.flat)
                    .bernControl("sleep_timer_popover.sleep_timer_off", role: "button", label: BernText.string("sleep_timer_popover.0.0.if0.0.2.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiClearSleepTimer(from: bernWindow) }))
                }
                .padding(.horizontal, 6.0)
                .padding(.vertical, 2.0)
                SwiftUI.Divider()
            }
            SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                SwiftUI.Button(action: {
                    bernEngine.enjiSetSleepTimer(Int64(15), from: bernWindow)
                }) {
                    BernRow(alignment: .center, spacing: 8.0) {
                        SwiftUI.Group {
                            SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.1.0.0.0.content"))
                            .bernFont()
                            .lineLimit(1)
                            .truncationMode(.tail)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if ((bernEngine.module_enji_sleepTimerActive) && (!(bernEngine.module_enji_sleepTimerEndOfTrack))) && ((bernEngine.module_enji_sleepTimerMinutes) == (Int64(15))) {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.Label(BernText.string("sleep_timer_popover.0.1.0.0.2.if0.0.0.title"), systemImage: "checkmark")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 13.0))
                            }
                            .modifier(BernSurface(style: BernStyles.stackTint))
                        }
                    }
                    .padding(.horizontal, 8.0)
                    .padding(.vertical, 6.0)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.1.0.label")))
                .bernControl("sleep_timer_popover.sleep_timer_15", role: "button", label: BernText.string("sleep_timer_popover.0.1.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSetSleepTimer(Int64(15), from: bernWindow) }))
                SwiftUI.Button(action: {
                    bernEngine.enjiSetSleepTimer(Int64(30), from: bernWindow)
                }) {
                    BernRow(alignment: .center, spacing: 8.0) {
                        SwiftUI.Group {
                            SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.1.1.0.0.content"))
                            .bernFont()
                            .lineLimit(1)
                            .truncationMode(.tail)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if ((bernEngine.module_enji_sleepTimerActive) && (!(bernEngine.module_enji_sleepTimerEndOfTrack))) && ((bernEngine.module_enji_sleepTimerMinutes) == (Int64(30))) {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.Label(BernText.string("sleep_timer_popover.0.1.1.0.2.if0.0.0.title"), systemImage: "checkmark")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 13.0))
                            }
                            .modifier(BernSurface(style: BernStyles.stackTint))
                        }
                    }
                    .padding(.horizontal, 8.0)
                    .padding(.vertical, 6.0)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.1.1.label")))
                .bernControl("sleep_timer_popover.sleep_timer_30", role: "button", label: BernText.string("sleep_timer_popover.0.1.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSetSleepTimer(Int64(30), from: bernWindow) }))
                SwiftUI.Button(action: {
                    bernEngine.enjiSetSleepTimer(Int64(45), from: bernWindow)
                }) {
                    BernRow(alignment: .center, spacing: 8.0) {
                        SwiftUI.Group {
                            SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.1.2.0.0.content"))
                            .bernFont()
                            .lineLimit(1)
                            .truncationMode(.tail)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if ((bernEngine.module_enji_sleepTimerActive) && (!(bernEngine.module_enji_sleepTimerEndOfTrack))) && ((bernEngine.module_enji_sleepTimerMinutes) == (Int64(45))) {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.Label(BernText.string("sleep_timer_popover.0.1.2.0.2.if0.0.0.title"), systemImage: "checkmark")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 13.0))
                            }
                            .modifier(BernSurface(style: BernStyles.stackTint))
                        }
                    }
                    .padding(.horizontal, 8.0)
                    .padding(.vertical, 6.0)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.1.2.label")))
                .bernControl("sleep_timer_popover.sleep_timer_45", role: "button", label: BernText.string("sleep_timer_popover.0.1.2.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSetSleepTimer(Int64(45), from: bernWindow) }))
                SwiftUI.Button(action: {
                    bernEngine.enjiSetSleepTimer(Int64(60), from: bernWindow)
                }) {
                    BernRow(alignment: .center, spacing: 8.0) {
                        SwiftUI.Group {
                            SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.1.3.0.0.content"))
                            .bernFont()
                            .lineLimit(1)
                            .truncationMode(.tail)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if ((bernEngine.module_enji_sleepTimerActive) && (!(bernEngine.module_enji_sleepTimerEndOfTrack))) && ((bernEngine.module_enji_sleepTimerMinutes) == (Int64(60))) {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.Label(BernText.string("sleep_timer_popover.0.1.3.0.2.if0.0.0.title"), systemImage: "checkmark")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 13.0))
                            }
                            .modifier(BernSurface(style: BernStyles.stackTint))
                        }
                    }
                    .padding(.horizontal, 8.0)
                    .padding(.vertical, 6.0)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.1.3.label")))
                .bernControl("sleep_timer_popover.sleep_timer_60", role: "button", label: BernText.string("sleep_timer_popover.0.1.3.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSetSleepTimer(Int64(60), from: bernWindow) }))
                SwiftUI.Button(action: {
                    bernEngine.enjiSetSleepTimerEndOfTrack(from: bernWindow)
                }) {
                    BernRow(alignment: .center, spacing: 8.0) {
                        SwiftUI.Group {
                            SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.1.4.0.0.content"))
                            .bernFont()
                            .lineLimit(1)
                            .truncationMode(.tail)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if (bernEngine.module_enji_sleepTimerActive) && (bernEngine.module_enji_sleepTimerEndOfTrack) {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.Label(BernText.string("sleep_timer_popover.0.1.4.0.2.if0.0.0.title"), systemImage: "checkmark")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 13.0))
                            }
                            .modifier(BernSurface(style: BernStyles.stackTint))
                        }
                    }
                    .padding(.horizontal, 8.0)
                    .padding(.vertical, 6.0)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.1.4.label")))
                .bernControl("sleep_timer_popover.sleep_timer_end_of_track", role: "button", label: BernText.string("sleep_timer_popover.0.1.4.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSetSleepTimerEndOfTrack(from: bernWindow) }))
            }
            SwiftUI.Divider()
            BernRow(alignment: .center, spacing: 8.0) {
                SwiftUI.TextField(text: SwiftUI.Binding(get: { session_MainDraft.sleepTimerCustom }, set: { session_MainDraft.sleepTimerCustom = $0 }), prompt: SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.3.0.prompt"))) {
                    SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.3.0.label"))
                }
                .labelsHidden()
                .onSubmit { bernEngine.enjiSetSleepTimerCustom(session_MainDraft.sleepTimerCustom, from: bernWindow); session_MainDraft.sleepTimerCustom = ""; bernEndEditing() }
                .modifier(BernComposerFocus())
                .bernControl("sleep_timer_popover.sleep_timer_minutes", role: "text_input", label: BernText.string("sleep_timer_popover.0.3.0.label"), actions: BernControlActions(edit: { session_MainDraft.sleepTimerCustom = $0 }, submit: { bernEngine.enjiSetSleepTimerCustom(session_MainDraft.sleepTimerCustom, from: bernWindow); session_MainDraft.sleepTimerCustom = ""; bernEndEditing() }, value: { session_MainDraft.sleepTimerCustom }))
                SwiftUI.Button(action: {
                    bernEngine.enjiSetSleepTimerCustom(session_MainDraft.sleepTimerCustom, from: bernWindow); session_MainDraft.sleepTimerCustom = ""; bernEndEditing()
                }) {
                    SwiftUI.Text(verbatim: BernText.string("sleep_timer_popover.0.3.1.label"))
                }
                .bernButtonLook(.secondary)
                .disabled(!((session_MainDraft.sleepTimerCustom) != ("")))
                .bernControl("sleep_timer_popover.sleep_timer_apply", role: "button", label: BernText.string("sleep_timer_popover.0.3.1.label"), enabled: (session_MainDraft.sleepTimerCustom) != (""), actions: BernControlActions(activate: { bernEngine.enjiSetSleepTimerCustom(session_MainDraft.sleepTimerCustom, from: bernWindow); session_MainDraft.sleepTimerCustom = ""; bernEndEditing() }))
            }
        }
        .padding(12.0)
        .frame(width: 248.0, height: nil, alignment: .topLeading)
    }
}

