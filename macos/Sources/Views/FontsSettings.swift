// View component: fonts_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `fonts_settings` component.
struct AppView_fonts_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                    SwiftUI.Text(verbatim: BernText.string("fonts_settings.0.0.1.content"))
                    .bernFont(style: "large_title")
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                            if bernWindow.compact {
                                SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.VStack(alignment: .center) {
                                            SwiftUI.ZStack(alignment: .center) {
                                                SwiftUI.Label(BernText.string("fonts_settings.0.0.2.0.0.if0.0.0.0.0.0.title"), systemImage: "textformat")
                                                .labelStyle(.iconOnly)
                                                .font(.system(size: 15.0))
                                            }
                                            .modifier(BernSurface(style: BernStyles.stackQuiet))
                                        }
                                        .frame(width: 22.0, height: nil, alignment: .top)
                                        SwiftUI.Text(verbatim: BernText.string("fonts_settings.0.0.2.0.0.if0.0.0.1.content"))
                                        .bernFont()
                                    }
                                    BernComboBox(selection: SwiftUI.Binding(get: { bernEngine.module_enji_uiFont }, set: { newValue in bernEngine.enjiSetUiFont(newValue, from: bernWindow) }), label: BernText.string("fonts_settings.0.0.2.0.0.if0.0.1.label"), labelHidden: true, prompt: BernText.string("fonts_settings.0.0.2.0.0.if0.0.1.prompt"), options: (bernEngine.module_enji_fontOptions).map { item in (item.label, item.family) }, capsule: false, height: nil)
                                    .bernControl("fonts_settings.ui_font_compact", role: "picker", label: BernText.string("fonts_settings.0.0.2.0.0.if0.0.1.label"), actions: BernControlActions(select: { name in guard (bernEngine.module_enji_fontOptions).contains(where: { $0.family == name }) else { return false }; ({ newValue in bernEngine.enjiSetUiFont(newValue, from: bernWindow) })(name); return true }, value: { bernEngine.module_enji_uiFont }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 12.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.VStack(alignment: .center) {
                                            SwiftUI.ZStack(alignment: .center) {
                                                SwiftUI.Label(BernText.string("fonts_settings.0.0.2.0.0.if0.2.0.0.0.0.title"), systemImage: "quote.bubble")
                                                .labelStyle(.iconOnly)
                                                .font(.system(size: 15.0))
                                            }
                                            .modifier(BernSurface(style: BernStyles.stackQuiet))
                                        }
                                        .frame(width: 22.0, height: nil, alignment: .top)
                                        SwiftUI.Text(verbatim: BernText.string("fonts_settings.0.0.2.0.0.if0.2.0.1.content"))
                                        .bernFont()
                                    }
                                    BernComboBox(selection: SwiftUI.Binding(get: { bernEngine.module_enji_lyricFont }, set: { newValue in bernEngine.enjiSetLyricFont(newValue, from: bernWindow) }), label: BernText.string("fonts_settings.0.0.2.0.0.if0.2.1.label"), labelHidden: true, prompt: BernText.string("fonts_settings.0.0.2.0.0.if0.2.1.prompt"), options: (bernEngine.module_enji_fontOptions).map { item in (item.label, item.family) }, capsule: false, height: nil)
                                    .bernControl("fonts_settings.lyric_font_compact", role: "picker", label: BernText.string("fonts_settings.0.0.2.0.0.if0.2.1.label"), actions: BernControlActions(select: { name in guard (bernEngine.module_enji_fontOptions).contains(where: { $0.family == name }) else { return false }; ({ newValue in bernEngine.enjiSetLyricFont(newValue, from: bernWindow) })(name); return true }, value: { bernEngine.module_enji_lyricFont }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 12.0)
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.VStack(alignment: .center) {
                                            SwiftUI.ZStack(alignment: .center) {
                                                SwiftUI.Label(BernText.string("fonts_settings.0.0.2.0.0.if0.4.0.0.0.0.title"), systemImage: "music.note")
                                                .labelStyle(.iconOnly)
                                                .font(.system(size: 15.0))
                                            }
                                            .modifier(BernSurface(style: BernStyles.stackQuiet))
                                        }
                                        .frame(width: 22.0, height: nil, alignment: .top)
                                        SwiftUI.Text(verbatim: BernText.string("fonts_settings.0.0.2.0.0.if0.4.0.1.content"))
                                        .bernFont()
                                    }
                                    BernComboBox(selection: SwiftUI.Binding(get: { bernEngine.module_enji_trackFont }, set: { newValue in bernEngine.enjiSetTrackFont(newValue, from: bernWindow) }), label: BernText.string("fonts_settings.0.0.2.0.0.if0.4.1.label"), labelHidden: true, prompt: BernText.string("fonts_settings.0.0.2.0.0.if0.4.1.prompt"), options: (bernEngine.module_enji_fontOptions).map { item in (item.label, item.family) }, capsule: false, height: nil)
                                    .bernControl("fonts_settings.track_font_compact", role: "picker", label: BernText.string("fonts_settings.0.0.2.0.0.if0.4.1.label"), actions: BernControlActions(select: { name in guard (bernEngine.module_enji_fontOptions).contains(where: { $0.family == name }) else { return false }; ({ newValue in bernEngine.enjiSetTrackFont(newValue, from: bernWindow) })(name); return true }, value: { bernEngine.module_enji_trackFont }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 12.0)
                            } else {
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("fonts_settings.0.0.2.0.0.else.0.0.0.0.title"), systemImage: "textformat")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("fonts_settings.0.0.2.0.0.else.0.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.VStack(alignment: .leading) {
                                        BernComboBox(selection: SwiftUI.Binding(get: { bernEngine.module_enji_uiFont }, set: { newValue in bernEngine.enjiSetUiFont(newValue, from: bernWindow) }), label: BernText.string("fonts_settings.0.0.2.0.0.else.0.3.0.label"), labelHidden: true, prompt: BernText.string("fonts_settings.0.0.2.0.0.else.0.3.0.prompt"), options: (bernEngine.module_enji_fontOptions).map { item in (item.label, item.family) }, capsule: false, height: nil)
                                        .bernControl("fonts_settings.ui_font", role: "picker", label: BernText.string("fonts_settings.0.0.2.0.0.else.0.3.0.label"), actions: BernControlActions(select: { name in guard (bernEngine.module_enji_fontOptions).contains(where: { $0.family == name }) else { return false }; ({ newValue in bernEngine.enjiSetUiFont(newValue, from: bernWindow) })(name); return true }, value: { bernEngine.module_enji_uiFont }))
                                    }
                                    .frame(width: 240.0, height: nil, alignment: .topLeading)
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
                                            SwiftUI.Label(BernText.string("fonts_settings.0.0.2.0.0.else.2.0.0.0.title"), systemImage: "quote.bubble")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("fonts_settings.0.0.2.0.0.else.2.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.VStack(alignment: .leading) {
                                        BernComboBox(selection: SwiftUI.Binding(get: { bernEngine.module_enji_lyricFont }, set: { newValue in bernEngine.enjiSetLyricFont(newValue, from: bernWindow) }), label: BernText.string("fonts_settings.0.0.2.0.0.else.2.3.0.label"), labelHidden: true, prompt: BernText.string("fonts_settings.0.0.2.0.0.else.2.3.0.prompt"), options: (bernEngine.module_enji_fontOptions).map { item in (item.label, item.family) }, capsule: false, height: nil)
                                        .bernControl("fonts_settings.lyric_font", role: "picker", label: BernText.string("fonts_settings.0.0.2.0.0.else.2.3.0.label"), actions: BernControlActions(select: { name in guard (bernEngine.module_enji_fontOptions).contains(where: { $0.family == name }) else { return false }; ({ newValue in bernEngine.enjiSetLyricFont(newValue, from: bernWindow) })(name); return true }, value: { bernEngine.module_enji_lyricFont }))
                                    }
                                    .frame(width: 240.0, height: nil, alignment: .topLeading)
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
                                            SwiftUI.Label(BernText.string("fonts_settings.0.0.2.0.0.else.4.0.0.0.title"), systemImage: "music.note")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("fonts_settings.0.0.2.0.0.else.4.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.VStack(alignment: .leading) {
                                        BernComboBox(selection: SwiftUI.Binding(get: { bernEngine.module_enji_trackFont }, set: { newValue in bernEngine.enjiSetTrackFont(newValue, from: bernWindow) }), label: BernText.string("fonts_settings.0.0.2.0.0.else.4.3.0.label"), labelHidden: true, prompt: BernText.string("fonts_settings.0.0.2.0.0.else.4.3.0.prompt"), options: (bernEngine.module_enji_fontOptions).map { item in (item.label, item.family) }, capsule: false, height: nil)
                                        .bernControl("fonts_settings.track_font", role: "picker", label: BernText.string("fonts_settings.0.0.2.0.0.else.4.3.0.label"), actions: BernControlActions(select: { name in guard (bernEngine.module_enji_fontOptions).contains(where: { $0.family == name }) else { return false }; ({ newValue in bernEngine.enjiSetTrackFont(newValue, from: bernWindow) })(name); return true }, value: { bernEngine.module_enji_trackFont }))
                                    }
                                    .frame(width: 240.0, height: nil, alignment: .topLeading)
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                        }
                    }
                    .modifier(BernSurface(style: BernStyles.stackCard))
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.LazyVStack(alignment: .leading, spacing: 0.0) {
                            BernRow(alignment: .center, spacing: 12.0) {
                                SwiftUI.VStack(alignment: .center) {
                                    SwiftUI.ZStack(alignment: .center) {
                                        SwiftUI.Label(BernText.string("fonts_settings.0.0.3.0.0.0.0.0.title"), systemImage: "doc")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("fonts_settings.0.0.3.0.0.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Button(action: {
                                    BernFiles.pick(".ttf .otf .ttc", then: { url in session_MainDraft.fontFile = App_MediaSource(url: url.absoluteString); bernEngine.enjiImportFont(session_MainDraft.fontFile, from: bernWindow) })
                                }) {
                                    SwiftUI.HStack(spacing: 6) {
                                        SwiftUI.Image(systemName: "plus").frame(width: 16, height: 16).accessibilityHidden(true)
                                        SwiftUI.Text(verbatim: BernText.string("fonts_settings.0.0.3.0.0.3.label"))
                                    }
                                }
                                .bernCapsuleControl(height: 32.0, prominent: false)
                                .bernControl("fonts_settings.import_font", role: "button", label: BernText.string("fonts_settings.0.0.3.0.0.3.label"), enabled: true, actions: BernControlActions(activate: { BernFiles.pick(".ttf .otf .ttc", then: { url in session_MainDraft.fontFile = App_MediaSource(url: url.absoluteString); bernEngine.enjiImportFont(session_MainDraft.fontFile, from: bernWindow) }) }, value: { session_MainDraft.fontFile.url }, setFile: { url in session_MainDraft.fontFile = App_MediaSource(url: url.absoluteString); bernEngine.enjiImportFont(session_MainDraft.fontFile, from: bernWindow) }, fileKinds: ".ttf .otf .ttc"))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            if bernEngine.module_enji_hasCustomFonts {
                                SwiftUI.ForEach(bernEngine.module_enji_customFonts, id: \.file) { font in
                                    SwiftUI.Group {
                                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                                            SwiftUI.VStack(alignment: .leading) {
                                                SwiftUI.Divider()
                                            }
                                            .padding(.horizontal, 16.0)
                                            BernRow(alignment: .center, spacing: 12.0) {
                                                SwiftUI.Group {
                                                    SwiftUI.Text(verbatim: BernText.text(font.family))
                                                    .bernFont(family: font.family)
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                SwiftUI.Button(action: {
                                                    bernEngine.enjiRemoveCustomFont(font.file, from: bernWindow)
                                                }) {
                                                    SwiftUI.Label(BernText.string("fonts_settings.0.0.3.0.1.if0.0.0.1.2.label"), systemImage: "trash")
                                                    .labelStyle(.iconOnly)
                                                }
                                                .bernButtonLook(.flat)
                                                .bernDefaultTooltip(BernText.string("fonts_settings.0.0.3.0.1.if0.0.0.1.2.label"))
                                                .bernFeedback(BernStyles.iconButton)
                                                .bernControl("fonts_settings.remove_custom_font", role: "button", label: BernText.string("fonts_settings.0.0.3.0.1.if0.0.0.1.2.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiRemoveCustomFont(font.file, from: bernWindow) }))
                                            }
                                            .padding(.horizontal, 16.0)
                                            .padding(.vertical, 10.0)
                                        }
                                    }
                                    .bernItemKey(font.file)
                                }
                            }
                        }
                    }
                    .modifier(BernSurface(style: BernStyles.stackCard))
                }
                .background {
                    BernWatch(value: true) { bernEngine.enjiEnsureFonts(from: bernWindow) }
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(12)) : (Int64(24)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("settings:fonts", axis: .vertical, hasPosition: false)
    }
}

