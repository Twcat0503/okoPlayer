// View component: lyrics_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `lyrics_settings` component.
struct AppView_lyrics_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                    SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.0.content"))
                    .bernFont(style: "large_title")
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                            if (!(bernWindow.tv)) && (true) {
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("lyrics_settings.0.0.1.0.0.if0.0.0.0.0.title"), systemImage: "textformat.size")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.0.if0.0.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    if bernWindow.compact {
                                        SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_lyricSize }, set: { newValue in bernEngine.enjiSetLyricSize(newValue, from: bernWindow) })) {
                                            SwiftUI.ForEach(App_LyricSize.allCases, id: \.self) { option in
                                                SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                            }
                                        } label: {
                                            SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.0.if0.0.3.if0.0.label"))
                                        }
                                        .labelsHidden()
                                        .pickerStyle(.menu).tint(nil as SwiftUI.Color?)
                                        .labelsHidden()
                                        .bernControl("lyrics_settings.settings_lyric_size_compact", role: "picker", label: BernText.string("lyrics_settings.0.0.1.0.0.if0.0.3.if0.0.label"), actions: BernControlActions(select: { name in guard let value = App_LyricSize(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetLyricSize(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_lyricSize.bernName }))
                                    } else {
                                        SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_lyricSize }, set: { newValue in bernEngine.enjiSetLyricSize(newValue, from: bernWindow) })) {
                                            SwiftUI.ForEach(App_LyricSize.allCases, id: \.self) { option in
                                                SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                            }
                                        } label: {
                                            SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.0.if0.0.3.else.0.label"))
                                        }
                                        .labelsHidden()
                                        .pickerStyle(.segmented).tint(SwiftUI.Color.secondary)
                                        .labelsHidden()
                                        .bernControl("lyrics_settings.settings_lyric_size", role: "picker", label: BernText.string("lyrics_settings.0.0.1.0.0.if0.0.3.else.0.label"), actions: BernControlActions(select: { name in guard let value = App_LyricSize(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetLyricSize(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_lyricSize.bernName }))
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
                                            SwiftUI.Label(BernText.string("lyrics_settings.0.0.1.0.0.if0.2.0.0.0.title"), systemImage: "textformat")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.0.if0.2.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_lyricAlign }, set: { newValue in bernEngine.enjiSetLyricAlign(newValue, from: bernWindow) })) {
                                        SwiftUI.ForEach(App_LyricAlign.allCases, id: \.self) { option in
                                            SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                        }
                                    } label: {
                                        SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.0.if0.2.3.label"))
                                    }
                                    .labelsHidden()
                                    .pickerStyle(.segmented).tint(SwiftUI.Color.secondary)
                                    .labelsHidden()
                                    .bernControl("lyrics_settings.settings_lyric_align", role: "picker", label: BernText.string("lyrics_settings.0.0.1.0.0.if0.2.3.label"), actions: BernControlActions(select: { name in guard let value = App_LyricAlign(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetLyricAlign(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_lyricAlign.bernName }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                            }
                            BernRow(alignment: .center, spacing: 12.0) {
                                SwiftUI.VStack(alignment: .center) {
                                    SwiftUI.ZStack(alignment: .center) {
                                        SwiftUI.Label(BernText.string("lyrics_settings.0.0.1.0.1.0.0.0.title"), systemImage: "globe")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.1.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_showTranslation }, set: { newValue in bernEngine.enjiSetShowTranslation(newValue, from: bernWindow) })) {
                                    SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.1.3.label"))
                                }
                                .labelsHidden()
                                .bernAccentTint()
                                .toggleStyle(.switch)
                                .bernControl("lyrics_settings.translation", role: "switch", label: BernText.string("lyrics_settings.0.0.1.0.1.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetShowTranslation(newValue, from: bernWindow) }, value: { bernEngine.module_enji_showTranslation ? "true" : "false" }))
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
                                        SwiftUI.Label(BernText.string("lyrics_settings.0.0.1.0.3.0.0.0.title"), systemImage: "character.phonetic")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.3.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_showFurigana }, set: { newValue in bernEngine.enjiSetShowFurigana(newValue, from: bernWindow) })) {
                                    SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.3.3.label"))
                                }
                                .labelsHidden()
                                .bernAccentTint()
                                .toggleStyle(.switch)
                                .bernControl("lyrics_settings.furigana", role: "switch", label: BernText.string("lyrics_settings.0.0.1.0.3.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetShowFurigana(newValue, from: bernWindow) }, value: { bernEngine.module_enji_showFurigana ? "true" : "false" }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            if (bernEngine.module_enji_phone) && (!(bernWindow.tv)) {
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("lyrics_settings.0.0.1.0.4.if0.1.0.0.0.title"), systemImage: "quote.bubble")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.4.if0.1.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_coverLyrics }, set: { newValue in bernEngine.enjiSetCoverLyrics(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.1.0.4.if0.1.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("lyrics_settings.cover_lyrics", role: "switch", label: BernText.string("lyrics_settings.0.0.1.0.4.if0.1.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetCoverLyrics(newValue, from: bernWindow) }, value: { bernEngine.module_enji_coverLyrics ? "true" : "false" }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                        }
                    }
                    .modifier(BernSurface(style: BernStyles.stackCard))
                    if bernEngine.module_enji_netease {
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("lyrics_settings.0.0.2.if0.0.0.0.0.0.0.title"), systemImage: "quote.bubble")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.2.if0.0.0.0.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_onlineInfo }, set: { newValue in bernEngine.enjiSetOnlineInfo(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.2.if0.0.0.0.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("lyrics_settings.online_info", role: "switch", label: BernText.string("lyrics_settings.0.0.2.if0.0.0.0.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetOnlineInfo(newValue, from: bernWindow) }, value: { bernEngine.module_enji_onlineInfo ? "true" : "false" }))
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
                                            SwiftUI.Label(BernText.string("lyrics_settings.0.0.2.if0.0.0.2.0.0.0.title"), systemImage: "text.bubble")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.2.if0.0.0.2.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_wordLyrics }, set: { newValue in bernEngine.enjiSetWordLyrics(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.2.if0.0.0.2.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("lyrics_settings.word_lyrics", role: "switch", label: BernText.string("lyrics_settings.0.0.2.if0.0.0.2.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetWordLyrics(newValue, from: bernWindow) }, value: { bernEngine.module_enji_wordLyrics ? "true" : "false" }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                    }
                    if bernEngine.module_enji_windows {
                        SwiftUI.ZStack(alignment: .center) {
                            BernRow(alignment: .center, spacing: 12.0) {
                                SwiftUI.VStack(alignment: .center) {
                                    SwiftUI.ZStack(alignment: .center) {
                                        SwiftUI.Label(BernText.string("lyrics_settings.0.0.3.if0.0.0.0.0.0.title"), systemImage: "speaker.wave.2")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.3.if0.0.0.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_speakerLyrics }, set: { newValue in bernEngine.enjiSetSpeakerLyrics(newValue, from: bernWindow) })) {
                                    SwiftUI.Text(verbatim: BernText.string("lyrics_settings.0.0.3.if0.0.0.3.label"))
                                }
                                .labelsHidden()
                                .bernAccentTint()
                                .toggleStyle(.switch)
                                .bernControl("lyrics_settings.speaker_lyrics", role: "switch", label: BernText.string("lyrics_settings.0.0.3.if0.0.0.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetSpeakerLyrics(newValue, from: bernWindow) }, value: { bernEngine.module_enji_speakerLyrics ? "true" : "false" }))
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
        .bernScrollRestore("settings:lyrics", axis: .vertical, hasPosition: false)
    }
}

