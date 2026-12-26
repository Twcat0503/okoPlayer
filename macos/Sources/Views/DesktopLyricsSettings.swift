// View component: desktop_lyrics_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `desktop_lyrics_settings` component.
struct AppView_desktop_lyrics_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                    SwiftUI.Text(verbatim: BernText.string("desktop_lyrics_settings.0.0.0.content"))
                    .bernFont(style: "large_title")
                    if bernEngine.module_enji_desktopLyricsSupported {
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("desktop_lyrics_settings.0.0.1.if0.0.0.0.0.0.0.title"), systemImage: "captions.bubble")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("desktop_lyrics_settings.0.0.1.if0.0.0.0.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_desktopLyrics }, set: { newValue in bernEngine.enjiSetDesktopLyrics(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("desktop_lyrics_settings.0.0.1.if0.0.0.0.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("desktop_lyrics_settings.desktop_lyrics", role: "switch", label: BernText.string("desktop_lyrics_settings.0.0.1.if0.0.0.0.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetDesktopLyrics(newValue, from: bernWindow) }, value: { bernEngine.module_enji_desktopLyrics ? "true" : "false" }))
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
                                            SwiftUI.Label(BernText.string("desktop_lyrics_settings.0.0.1.if0.0.0.2.0.0.0.title"), systemImage: "lock")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("desktop_lyrics_settings.0.0.1.if0.0.0.2.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_desktopLyricsLocked }, set: { newValue in bernEngine.enjiSetDesktopLyricsLocked(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("desktop_lyrics_settings.0.0.1.if0.0.0.2.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("desktop_lyrics_settings.desktop_lyrics_locked", role: "switch", label: BernText.string("desktop_lyrics_settings.0.0.1.if0.0.0.2.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetDesktopLyricsLocked(newValue, from: bernWindow) }, value: { bernEngine.module_enji_desktopLyricsLocked ? "true" : "false" }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                    }
                    if bernEngine.module_oko_mistSupported {
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                    SwiftUI.Text(verbatim: BernText.format("oko.floating.primarySize", ["size": BernText.arg(bernEngine.module_enji_desktopStyle.primarySize)]))
                                    .bernFont()
                                    BernControlledSlider(value: bernEngine.module_enji_desktopStyle.primarySize, minimum: 10.0, maximum: 72.0, step: 1.0, label: tr("oko.floating.size"), labelHidden: true, continuous: true, commit: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.primarySize, newValue, from: bernWindow) })
                                    .bernControl("desktop_lyrics_settings.floating_primary_size", role: "slider", label: tr("oko.floating.size"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.primarySize, newValue, from: bernWindow) }, value: { BernText.text(bernEngine.module_enji_desktopStyle.primarySize) }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 12.0)
                                SwiftUI.VStack(alignment: .leading) { SwiftUI.Divider() }.padding(.horizontal, 16.0)
                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                    SwiftUI.Text(verbatim: BernText.format("oko.floating.secondarySize", ["size": BernText.arg(bernEngine.module_enji_desktopStyle.secondarySize)]))
                                    .bernFont()
                                    BernControlledSlider(value: bernEngine.module_enji_desktopStyle.secondarySize, minimum: 10.0, maximum: 72.0, step: 1.0, label: tr("oko.floating.size"), labelHidden: true, continuous: true, commit: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.secondarySize, newValue, from: bernWindow) })
                                    .bernControl("desktop_lyrics_settings.floating_secondary_size", role: "slider", label: tr("oko.floating.size"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.secondarySize, newValue, from: bernWindow) }, value: { BernText.text(bernEngine.module_enji_desktopStyle.secondarySize) }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 12.0)
                                SwiftUI.VStack(alignment: .leading) { SwiftUI.Divider() }.padding(.horizontal, 16.0)
                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                    SwiftUI.Text(verbatim: BernText.format("oko.floating.densityValue", ["value": BernText.arg(bernEngine.module_oko_lyricDensity)]))
                                    .bernFont()
                                    BernControlledSlider(value: bernEngine.module_oko_lyricDensity, minimum: 0.0, maximum: 100.0, step: 1.0, label: tr("oko.floating.density"), labelHidden: true, continuous: true, commit: { newValue in bernEngine.okoSetLyricDensity(newValue, from: bernWindow) })
                                    .bernControl("desktop_lyrics_settings.floating_density", role: "slider", label: tr("oko.floating.density"), actions: BernControlActions(setNumber: { newValue in bernEngine.okoSetLyricDensity(newValue, from: bernWindow) }, value: { BernText.text(bernEngine.module_oko_lyricDensity) }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 12.0)
                                SwiftUI.VStack(alignment: .leading) { SwiftUI.Divider() }.padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: tr("oko.floating.secondLine"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_oko_lyricSecondLine }, set: { newValue in bernEngine.okoSetLyricSecondLine(newValue, from: bernWindow) })) {
                                        SwiftUI.ForEach(App_LyricSecondLine.allCases, id: \.self) { option in
                                            SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                        }
                                    } label: {
                                        SwiftUI.Text(verbatim: tr("oko.floating.secondLine"))
                                    }
                                    .labelsHidden()
                                    .pickerStyle(.segmented).tint(SwiftUI.Color.secondary)
                                    .bernControl("desktop_lyrics_settings.floating_second_line", role: "picker", label: tr("oko.floating.secondLine"), actions: BernControlActions(select: { name in guard let value = App_LyricSecondLine(bernName: name) else { return false }; bernEngine.okoSetLyricSecondLine(value, from: bernWindow); return true }, value: { bernEngine.module_oko_lyricSecondLine.bernName }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                                SwiftUI.VStack(alignment: .leading) { SwiftUI.Divider() }.padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: tr("oko.floating.byWord"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_oko_lyricByWord }, set: { newValue in bernEngine.okoSetLyricByWord(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: tr("oko.floating.byWord"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("desktop_lyrics_settings.floating_by_word", role: "switch", label: tr("oko.floating.byWord"), actions: BernControlActions(setBool: { newValue in bernEngine.okoSetLyricByWord(newValue, from: bernWindow) }, value: { bernEngine.module_oko_lyricByWord ? "true" : "false" }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                                SwiftUI.VStack(alignment: .leading) { SwiftUI.Divider() }.padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: tr("oko.floating.breaks"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_oko_lyricBreaks }, set: { newValue in bernEngine.okoSetLyricBreaks(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: tr("oko.floating.breaks"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("desktop_lyrics_settings.floating_breaks", role: "switch", label: tr("oko.floating.breaks"), actions: BernControlActions(setBool: { newValue in bernEngine.okoSetLyricBreaks(newValue, from: bernWindow) }, value: { bernEngine.module_oko_lyricBreaks ? "true" : "false" }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                        SwiftUI.Text(verbatim: tr("oko.floating.customLook"))
                                        .bernFont()
                                        SwiftUI.Text(verbatim: tr("oko.floating.customLookNote"))
                                        .bernFont(style: "caption")
                                        .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_oko_lyricOwnLook }, set: { newValue in bernEngine.okoSetLyricOwnLook(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: tr("oko.floating.customLook"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("desktop_lyrics_settings.floating_own_look", role: "switch", label: tr("oko.floating.customLook"), actions: BernControlActions(setBool: { newValue in bernEngine.okoSetLyricOwnLook(newValue, from: bernWindow) }, value: { bernEngine.module_oko_lyricOwnLook ? "true" : "false" }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                                if bernEngine.module_oko_lyricOwnLook {
                                    SwiftUI.VStack(alignment: .leading) { SwiftUI.Divider() }.padding(.horizontal, 16.0)
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.Group {
                                            SwiftUI.Text(verbatim: tr("oko.floating.primaryColor"))
                                            .bernFont()
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        BernControlledColorPicker(value: Double(bernEngine.module_enji_desktopStyle.primaryRgb), label: tr("oko.floating.primaryColor"), labelHidden: true, commit: { newValue in bernEngine.enjiSetDesktopLyricColor(true, Int64(newValue.rounded()), from: bernWindow) })
                                        .bernControl("desktop_lyrics_settings.floating_primary_color", role: "color_picker", label: tr("oko.floating.primaryColor"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricColor(true, Int64(newValue.rounded()), from: bernWindow) }, value: { BernText.text(Double(bernEngine.module_enji_desktopStyle.primaryRgb)) }))
                                    }
                                    .padding(.horizontal, 16.0)
                                    .padding(.vertical, 10.0)
                                    SwiftUI.VStack(alignment: .leading) { SwiftUI.Divider() }.padding(.horizontal, 16.0)
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.Group {
                                            SwiftUI.Text(verbatim: tr("oko.floating.secondaryColor"))
                                            .bernFont()
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        BernControlledColorPicker(value: Double(bernEngine.module_enji_desktopStyle.secondaryRgb), label: tr("oko.floating.secondaryColor"), labelHidden: true, commit: { newValue in bernEngine.enjiSetDesktopLyricColor(false, Int64(newValue.rounded()), from: bernWindow) })
                                        .bernControl("desktop_lyrics_settings.floating_secondary_color", role: "color_picker", label: tr("oko.floating.secondaryColor"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricColor(false, Int64(newValue.rounded()), from: bernWindow) }, value: { BernText.text(Double(bernEngine.module_enji_desktopStyle.secondaryRgb)) }))
                                    }
                                    .padding(.horizontal, 16.0)
                                    .padding(.vertical, 10.0)
                                    SwiftUI.VStack(alignment: .leading) { SwiftUI.Divider() }.padding(.horizontal, 16.0)
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.Group {
                                            SwiftUI.Text(verbatim: tr("oko.floating.effect"))
                                            .bernFont()
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_desktopStyle.effect }, set: { newValue in bernEngine.enjiSetDesktopLyricEffect(newValue, from: bernWindow) })) {
                                            SwiftUI.ForEach(App_DesktopLyricEffect.allCases, id: \.self) { option in
                                                SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                            }
                                        } label: {
                                            SwiftUI.Text(verbatim: tr("oko.floating.effect"))
                                        }
                                        .labelsHidden()
                                        .pickerStyle(.menu).tint(nil as SwiftUI.Color?)
                                        .bernControl("desktop_lyrics_settings.floating_effect", role: "picker", label: tr("oko.floating.effect"), actions: BernControlActions(select: { name in guard let value = App_DesktopLyricEffect(bernName: name) else { return false }; bernEngine.enjiSetDesktopLyricEffect(value, from: bernWindow); return true }, value: { bernEngine.module_enji_desktopStyle.effect.bernName }))
                                    }
                                    .padding(.horizontal, 16.0)
                                    .padding(.vertical, 10.0)
                                }
                            }
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                    }
                    if ((!(bernWindow.tv)) && (true)) && (bernEngine.module_enji_desktopStyleSupported) {
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                    SwiftUI.Text(verbatim: BernText.format("desktop_lyrics_settings.0.0.2.if0.0.0.0.0.content", ["size": BernText.arg(bernEngine.module_enji_desktopStyle.primarySize)]))
                                    .bernFont()
                                    BernControlledSlider(value: bernEngine.module_enji_desktopStyle.primarySize, minimum: 10.0, maximum: 72.0, step: 1.0, label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.0.1.label"), labelHidden: true, continuous: true, commit: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.primarySize, newValue, from: bernWindow) })
                                    .bernControl("desktop_lyrics_settings.desktop_primary_size", role: "slider", label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.0.1.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.primarySize, newValue, from: bernWindow) }, value: { BernText.text(bernEngine.module_enji_desktopStyle.primarySize) }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 12.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.2.0.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    BernControlledColorPicker(value: Double(bernEngine.module_enji_desktopStyle.primaryRgb), label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.2.2.label"), labelHidden: true, commit: { newValue in bernEngine.enjiSetDesktopLyricColor(true, Int64(newValue.rounded()), from: bernWindow) })
                                    .bernControl("desktop_lyrics_settings.desktop_primary_color", role: "color_picker", label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.2.2.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricColor(true, Int64(newValue.rounded()), from: bernWindow) }, value: { BernText.text(Double(bernEngine.module_enji_desktopStyle.primaryRgb)) }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                    SwiftUI.Text(verbatim: BernText.format("desktop_lyrics_settings.0.0.2.if0.0.0.4.0.content", ["size": BernText.arg(bernEngine.module_enji_desktopStyle.secondarySize)]))
                                    .bernFont()
                                    BernControlledSlider(value: bernEngine.module_enji_desktopStyle.secondarySize, minimum: 10.0, maximum: 72.0, step: 1.0, label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.4.1.label"), labelHidden: true, continuous: true, commit: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.secondarySize, newValue, from: bernWindow) })
                                    .bernControl("desktop_lyrics_settings.desktop_secondary_size", role: "slider", label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.4.1.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.secondarySize, newValue, from: bernWindow) }, value: { BernText.text(bernEngine.module_enji_desktopStyle.secondarySize) }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 12.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.6.0.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    BernControlledColorPicker(value: Double(bernEngine.module_enji_desktopStyle.secondaryRgb), label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.6.2.label"), labelHidden: true, commit: { newValue in bernEngine.enjiSetDesktopLyricColor(false, Int64(newValue.rounded()), from: bernWindow) })
                                    .bernControl("desktop_lyrics_settings.desktop_secondary_color", role: "color_picker", label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.6.2.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricColor(false, Int64(newValue.rounded()), from: bernWindow) }, value: { BernText.text(Double(bernEngine.module_enji_desktopStyle.secondaryRgb)) }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                    SwiftUI.Text(verbatim: BernText.format("desktop_lyrics_settings.0.0.2.if0.0.0.8.0.content", ["value": BernText.arg(bernEngine.module_enji_desktopStyle.opacity)]))
                                    .bernFont()
                                    BernControlledSlider(value: bernEngine.module_enji_desktopStyle.opacity, minimum: 0.0, maximum: 100.0, step: 1.0, label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.8.1.label"), labelHidden: true, continuous: true, commit: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.opacity, newValue, from: bernWindow) })
                                    .bernControl("desktop_lyrics_settings.desktop_opacity", role: "slider", label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.8.1.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.opacity, newValue, from: bernWindow) }, value: { BernText.text(bernEngine.module_enji_desktopStyle.opacity) }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 12.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.10.0.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_desktopStyle.effect }, set: { newValue in bernEngine.enjiSetDesktopLyricEffect(newValue, from: bernWindow) })) {
                                        SwiftUI.ForEach(App_DesktopLyricEffect.allCases, id: \.self) { option in
                                            SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                        }
                                    } label: {
                                        SwiftUI.Text(verbatim: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.10.2.label"))
                                    }
                                    .labelsHidden()
                                    .pickerStyle(.menu).tint(nil as SwiftUI.Color?)
                                    .labelsHidden()
                                    .bernControl("desktop_lyrics_settings.desktop_lyric_effect", role: "picker", label: BernText.string("desktop_lyrics_settings.0.0.2.if0.0.0.10.2.label"), actions: BernControlActions(select: { name in guard let value = App_DesktopLyricEffect(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetDesktopLyricEffect(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_desktopStyle.effect.bernName }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                        }
                        .modifier(BernSurface(style: BernStyles.stackCard))
                    }
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(12)) : (Int64(24)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("settings:desktop_lyrics", axis: .vertical, hasPosition: false)
    }
}

