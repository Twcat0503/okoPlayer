// View component: playback_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `playback_settings` component.
struct AppView_playback_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ZStack(alignment: .center) {
            SwiftUI.ScrollView(.vertical) {
                SwiftUI.Group {
                    SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.0.content"))
                        .bernFont(style: "large_title")
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("playback_settings.0.0.0.1.0.0.0.0.0.title"), systemImage: "waveform")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.1.0.0.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_quality }, set: { newValue in bernEngine.enjiSetQuality(newValue, from: bernWindow) })) {
                                        SwiftUI.ForEach(App_Quality.allCases, id: \.self) { option in
                                            SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                        }
                                    } label: {
                                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.1.0.0.3.label"))
                                    }
                                    .labelsHidden()
                                    .pickerStyle(.menu).tint(nil as SwiftUI.Color?)
                                    .labelsHidden()
                                    .bernControl("playback_settings.quality", role: "picker", label: BernText.string("playback_settings.0.0.0.1.0.0.3.label"), actions: BernControlActions(select: { name in guard let value = App_Quality(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetQuality(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_quality.bernName }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("playback_settings.0.0.0.1.0.2.0.0.0.title"), systemImage: "moon")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.1.0.2.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    if bernEngine.module_enji_sleepTimerActive {
                                        SwiftUI.ZStack(alignment: .center) {
                                            if bernEngine.module_enji_sleepTimerEndOfTrack {
                                                SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.1.0.2.3.if0.0.0.if0.0.content"))
                                                .bernFont(style: "subheadline")
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                            } else {
                                                SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_sleepTimerCountdown))
                                                .bernFont(style: "subheadline")
                                                .bold(true)
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                            }
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackTint))
                                    } else {
                                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.1.0.2.3.else.0.content"))
                                        .bernFont()
                                        .lineLimit(1)
                                        .truncationMode(.tail)
                                        .foregroundStyle(.secondary)
                                    }
                                    BernPopoverButton(label: BernText.string("playback_settings.0.0.0.1.0.2.4.label"), systemImage: "chevron.up.chevron.down", presented: SwiftUI.Binding(get: { session_MainDraft.sleepTimerSettingsOpen }, set: { session_MainDraft.sleepTimerSettingsOpen = $0 }), target: "playback_settings.settings_sleep_timer", windowTheme: false, style: nil, iconSize: 13.0, triggerStyle: .circle(diameter: 28.0, plain: true)) {
                                        AppView_sleep_timer_popover()
                                    }
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("playback_settings.0.0.0.1.0.4.0.0.0.title"), systemImage: "info.circle")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.1.0.4.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_showFormat }, set: { newValue in bernEngine.enjiSetShowFormat(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.1.0.4.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("playback_settings.show_format", role: "switch", label: BernText.string("playback_settings.0.0.0.1.0.4.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetShowFormat(newValue, from: bernWindow) }, value: { bernEngine.module_enji_showFormat ? "true" : "false" }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("playback_settings.0.0.0.1.0.6.0.0.0.title"), systemImage: "chart.bar")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.1.0.6.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_showPlays }, set: { newValue in bernEngine.enjiSetShowPlays(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.1.0.6.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("playback_settings.play_counts", role: "switch", label: BernText.string("playback_settings.0.0.0.1.0.6.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetShowPlays(newValue, from: bernWindow) }, value: { bernEngine.module_enji_showPlays ? "true" : "false" }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                        SwiftUI.ZStack(alignment: .center) {
                            AppView_loudness_settings()
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                        if bernEngine.module_enji_usbAvailable {
                            SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                SwiftUI.ZStack(alignment: .center) {
                                    SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                SwiftUI.ZStack(alignment: .center) {
                                                    SwiftUI.Label(BernText.string("playback_settings.0.0.0.3.if0.0.0.0.0.0.0.0.title"), systemImage: "hifispeaker")
                                                    .labelStyle(.iconOnly)
                                                    .font(.system(size: 15.0))
                                                }
                                                .modifier(BernSurface(style: BernStyles.stackQuiet))
                                            }
                                            .frame(width: 22.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.3.if0.0.0.0.0.1.content"))
                                                .bernFont()
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_usbExclusive }, set: { newValue in bernEngine.enjiSetUsbExclusive(newValue, from: bernWindow) })) {
                                                SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.3.if0.0.0.0.0.3.label"))
                                            }
                                            .labelsHidden()
                                            .bernAccentTint()
                                            .toggleStyle(.switch)
                                            .bernControl("playback_settings.usb_exclusive", role: "switch", label: BernText.string("playback_settings.0.0.0.3.if0.0.0.0.0.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetUsbExclusive(newValue, from: bernWindow) }, value: { bernEngine.module_enji_usbExclusive ? "true" : "false" }))
                                        }
                                        .padding(.horizontal, 16.0)
                                        .padding(.vertical, 10.0)
                                        if bernEngine.module_enji_usbExclusive {
                                            SwiftUI.VStack(alignment: .leading) {
                                                if (bernEngine.module_enji_usbFormat) != ("") {
                                                    SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_usbFormat))
                                                    .bernFont(style: "caption")
                                                    .foregroundStyle(.secondary)
                                                } else if bernEngine.module_enji_usbRefused {
                                                    SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.3.if0.0.0.0.1.if0.0.0.if1.0.content"))
                                                    .bernFont(style: "caption")
                                                    .foregroundStyle(.secondary)
                                                } else if !(bernEngine.module_enji_usbPlugged) {
                                                    SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.3.if0.0.0.0.1.if0.0.0.if2.0.content"))
                                                    .bernFont(style: "caption")
                                                    .foregroundStyle(.secondary)
                                                }
                                            }
                                            .padding(.horizontal, 16.0)
                                            .padding(.vertical, 8.0)
                                        }
                                    }
                                }
                                .modifier(BernSurface(style: BernStyles.stackCard))
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.3.if0.0.1.0.content"))
                                    .bernFont(style: "caption")
                                    .foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 16.0)
                            }
                        }
                        if bernEngine.module_enji_netease {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.VStack(alignment: .center) {
                                            SwiftUI.ZStack(alignment: .center) {
                                                SwiftUI.Label(BernText.string("playback_settings.0.0.0.4.if0.0.0.0.0.0.0.title"), systemImage: "clock.arrow.circlepath")
                                                .labelStyle(.iconOnly)
                                                .font(.system(size: 15.0))
                                            }
                                            .modifier(BernSurface(style: BernStyles.stackQuiet))
                                        }
                                        .frame(width: 22.0, height: nil, alignment: .top)
                                        SwiftUI.Group {
                                            SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.4.if0.0.0.0.1.content"))
                                            .bernFont()
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_reportListening }, set: { newValue in bernEngine.enjiSetReportListening(newValue, from: bernWindow) })) {
                                            SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.4.if0.0.0.0.3.label"))
                                        }
                                        .labelsHidden()
                                        .bernAccentTint()
                                        .toggleStyle(.switch)
                                        .bernControl("playback_settings.report_listening", role: "switch", label: BernText.string("playback_settings.0.0.0.4.if0.0.0.0.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetReportListening(newValue, from: bernWindow) }, value: { bernEngine.module_enji_reportListening ? "true" : "false" }))
                                    }
                                    .padding(.horizontal, 16.0)
                                    .padding(.vertical, 10.0)
                                    SwiftUI.VStack(alignment: .leading) {
                                        SwiftUI.Divider()
                                    }
                                    .padding(.horizontal, 16.0)
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.VStack(alignment: .center) {
                                            SwiftUI.ZStack(alignment: .center) {
                                                SwiftUI.Label(BernText.string("playback_settings.0.0.0.4.if0.0.0.2.0.0.0.title"), systemImage: "dot.radiowaves.left.and.right")
                                                .labelStyle(.iconOnly)
                                                .font(.system(size: 15.0))
                                            }
                                            .modifier(BernSurface(style: BernStyles.stackQuiet))
                                        }
                                        .frame(width: 22.0, height: nil, alignment: .top)
                                        SwiftUI.Group {
                                            SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.4.if0.0.0.2.1.content"))
                                            .bernFont()
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_fmOnStart }, set: { newValue in bernEngine.enjiSetFmOnStart(newValue, from: bernWindow) })) {
                                            SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.4.if0.0.0.2.3.label"))
                                        }
                                        .labelsHidden()
                                        .bernAccentTint()
                                        .toggleStyle(.switch)
                                        .bernControl("playback_settings.fm_on_start", role: "switch", label: BernText.string("playback_settings.0.0.0.4.if0.0.0.2.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetFmOnStart(newValue, from: bernWindow) }, value: { bernEngine.module_enji_fmOnStart ? "true" : "false" }))
                                    }
                                    .padding(.horizontal, 16.0)
                                    .padding(.vertical, 10.0)
                                    SwiftUI.VStack(alignment: .leading) {
                                        SwiftUI.Divider()
                                    }
                                    .padding(.horizontal, 16.0)
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.VStack(alignment: .center) {
                                            SwiftUI.ZStack(alignment: .center) {
                                                SwiftUI.Label(BernText.string("playback_settings.0.0.0.4.if0.0.0.4.0.0.0.title"), systemImage: "globe")
                                                .labelStyle(.iconOnly)
                                                .font(.system(size: 15.0))
                                            }
                                            .modifier(BernSurface(style: BernStyles.stackQuiet))
                                        }
                                        .frame(width: 22.0, height: nil, alignment: .top)
                                        SwiftUI.Group {
                                            SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.4.if0.0.0.4.1.content"))
                                            .bernFont()
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_realIpEnabled }, set: { newValue in bernEngine.enjiSetRealIpEnabled(newValue, from: bernWindow) })) {
                                            SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.4.if0.0.0.4.3.label"))
                                        }
                                        .labelsHidden()
                                        .bernAccentTint()
                                        .toggleStyle(.switch)
                                        .bernControl("playback_settings.real_ip_enabled", role: "switch", label: BernText.string("playback_settings.0.0.0.4.if0.0.0.4.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetRealIpEnabled(newValue, from: bernWindow) }, value: { bernEngine.module_enji_realIpEnabled ? "true" : "false" }))
                                    }
                                    .padding(.horizontal, 16.0)
                                    .padding(.vertical, 10.0)
                                    if bernEngine.module_enji_realIpEnabled {
                                        SwiftUI.VStack(alignment: .leading) {
                                            SwiftUI.Divider()
                                        }
                                        .padding(.horizontal, 16.0)
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                SwiftUI.ZStack(alignment: .center) {
                                                    SwiftUI.Label(BernText.string("playback_settings.0.0.0.4.if0.0.0.5.if0.1.0.0.0.title"), systemImage: "server.rack")
                                                    .labelStyle(.iconOnly)
                                                    .font(.system(size: 15.0))
                                                }
                                                .modifier(BernSurface(style: BernStyles.stackQuiet))
                                            }
                                            .frame(width: 22.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.4.if0.0.0.5.if0.1.1.content"))
                                                .bernFont()
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            SwiftUI.VStack(alignment: .leading) {
                                                SwiftUI.TextField(text: SwiftUI.Binding(get: { session_MainDraft.realIp }, set: { session_MainDraft.realIp = $0 }), prompt: SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.4.if0.0.0.5.if0.1.3.0.prompt"))) {
                                                    SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.4.if0.0.0.5.if0.1.3.0.label"))
                                                }
                                                .labelsHidden()
                                                .onSubmit { bernEngine.enjiSetRealIp(session_MainDraft.realIp, from: bernWindow) }
                                                .modifier(BernComposerFocus())
                                                .bernControl("playback_settings.real_ip", role: "text_input", label: BernText.string("playback_settings.0.0.0.4.if0.0.0.5.if0.1.3.0.label"), actions: BernControlActions(edit: { session_MainDraft.realIp = $0 }, submit: { bernEngine.enjiSetRealIp(session_MainDraft.realIp, from: bernWindow) }, value: { session_MainDraft.realIp }))
                                            }
                                            .frame(width: 160.0, height: nil, alignment: .topLeading)
                                            SwiftUI.Button(action: {
                                                bernEngine.enjiSetRealIp(session_MainDraft.realIp, from: bernWindow)
                                            }) {
                                                SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.4.if0.0.0.5.if0.1.4.label"))
                                            }
                                            .bernCapsuleControl(height: 32.0, prominent: false)
                                            .bernControl("playback_settings.apply_real_ip", role: "button", label: BernText.string("playback_settings.0.0.0.4.if0.0.0.5.if0.1.4.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSetRealIp(session_MainDraft.realIp, from: bernWindow) }))
                                        }
                                        .padding(.horizontal, 16.0)
                                        .padding(.vertical, 10.0)
                                    }
                                }
                            }
                            .modifier(BernSurface(style: BernStyles.stackCard))
                        }
                        if bernEngine.module_enji_desktop {
                            SwiftUI.ZStack(alignment: .center) {
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("playback_settings.0.0.0.5.if0.0.0.0.0.0.title"), systemImage: "xmark.circle")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.5.if0.0.0.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_onClose }, set: { newValue in bernEngine.enjiSetOnClose(newValue, from: bernWindow) })) {
                                        SwiftUI.ForEach(App_CloseAction.allCases, id: \.self) { option in
                                            SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                        }
                                    } label: {
                                        SwiftUI.Text(verbatim: BernText.string("playback_settings.0.0.0.5.if0.0.0.3.label"))
                                    }
                                    .labelsHidden()
                                    .pickerStyle(.menu).tint(nil as SwiftUI.Color?)
                                    .labelsHidden()
                                    .bernControl("playback_settings.on_close", role: "picker", label: BernText.string("playback_settings.0.0.0.5.if0.0.0.3.label"), actions: BernControlActions(select: { name in guard let value = App_CloseAction(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetOnClose(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_onClose.bernName }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                            .modifier(BernSurface(style: BernStyles.stackCard))
                        }
                    }
                    .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                    .padding(.vertical, Double(((bernWindow.compact) ? (Int64(12)) : (Int64(24)))))
                }
                .bernScrollRestoreContent()
            }
            .bernScrollRestore("settings:playback", axis: .vertical, hasPosition: false)
            .onChange(of: bernEngine.module_enji_realIp, initial: true) { session_MainDraft.realIp = bernEngine.module_enji_realIp }
        }
    }
}

