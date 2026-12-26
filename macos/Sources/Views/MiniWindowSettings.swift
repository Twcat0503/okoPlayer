// View component: mini_window_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `mini_window_settings` component.
struct AppView_mini_window_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                    SwiftUI.Text(verbatim: BernText.string("mini_window_settings.0.0.0.content"))
                    .bernFont(style: "large_title")
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                            BernRow(alignment: .center, spacing: 12.0) {
                                SwiftUI.VStack(alignment: .center) {
                                    SwiftUI.ZStack(alignment: .center) {
                                        SwiftUI.Label(BernText.string("mini_window_settings.0.0.1.0.0.0.0.0.title"), systemImage: "pip.enter")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("mini_window_settings.0.0.1.0.0.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_miniWindow }, set: { newValue in bernEngine.enjiSetMiniWindow(newValue, from: bernWindow) })) {
                                    SwiftUI.Text(verbatim: BernText.string("mini_window_settings.0.0.1.0.0.3.label"))
                                }
                                .labelsHidden()
                                .bernAccentTint()
                                .toggleStyle(.switch)
                                .bernControl("mini_window_settings.mini_window_shown", role: "switch", label: BernText.string("mini_window_settings.0.0.1.0.0.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetMiniWindow(newValue, from: bernWindow) }, value: { bernEngine.module_enji_miniWindow ? "true" : "false" }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            if bernEngine.module_oko_mistSupported {
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(tr("oko.floating.miniSize"), systemImage: "arrow.up.left.and.arrow.down.right")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: tr("oko.floating.miniSize"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_oko_miniSize }, set: { newValue in bernEngine.okoSetMiniSize(newValue, from: bernWindow) })) {
                                        SwiftUI.ForEach(App_MiniSize.allCases, id: \.self) { option in
                                            SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                        }
                                    } label: {
                                        SwiftUI.Text(verbatim: tr("oko.floating.miniSize"))
                                    }
                                    .labelsHidden()
                                    .pickerStyle(.segmented).tint(SwiftUI.Color.secondary)
                                    .bernControl("mini_window_settings.mini_size", role: "picker", label: tr("oko.floating.miniSize"), actions: BernControlActions(select: { name in guard let value = App_MiniSize(bernName: name) else { return false }; bernEngine.okoSetMiniSize(value, from: bernWindow); return true }, value: { bernEngine.module_oko_miniSize.bernName }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                            if !bernEngine.module_oko_mistSupported {
                            SwiftUI.VStack(alignment: .leading) {
                                SwiftUI.Divider()
                            }
                            .padding(.horizontal, 16.0)
                            BernRow(alignment: .center, spacing: 12.0) {
                                SwiftUI.VStack(alignment: .center) {
                                    SwiftUI.ZStack(alignment: .center) {
                                        SwiftUI.Label(BernText.string("mini_window_settings.0.0.1.0.2.0.0.0.title"), systemImage: "sparkles")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("mini_window_settings.0.0.1.0.2.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_miniWindowBlur }, set: { newValue in bernEngine.enjiSetMiniWindowBlur(newValue, from: bernWindow) })) {
                                    SwiftUI.Text(verbatim: BernText.string("mini_window_settings.0.0.1.0.2.3.label"))
                                }
                                .labelsHidden()
                                .bernAccentTint()
                                .toggleStyle(.switch)
                                .bernControl("mini_window_settings.mini_window_blur", role: "switch", label: BernText.string("mini_window_settings.0.0.1.0.2.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetMiniWindowBlur(newValue, from: bernWindow) }, value: { bernEngine.module_enji_miniWindowBlur ? "true" : "false" }))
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
                                        SwiftUI.Label(BernText.string("mini_window_settings.0.0.1.0.4.0.0.0.title"), systemImage: "paintpalette")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("mini_window_settings.0.0.1.0.4.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_miniWindowTheme }, set: { newValue in bernEngine.enjiSetMiniWindowTheme(newValue, from: bernWindow) })) {
                                    SwiftUI.ForEach(App_MiniWindowTheme.allCases, id: \.self) { option in
                                        SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                    }
                                } label: {
                                    SwiftUI.Text(verbatim: BernText.string("mini_window_settings.0.0.1.0.4.3.label"))
                                }
                                .labelsHidden()
                                .pickerStyle(.segmented).tint(SwiftUI.Color.secondary)
                                .labelsHidden()
                                .bernControl("mini_window_settings.mini_window_theme", role: "picker", label: BernText.string("mini_window_settings.0.0.1.0.4.3.label"), actions: BernControlActions(select: { name in guard let value = App_MiniWindowTheme(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetMiniWindowTheme(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_miniWindowTheme.bernName }))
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
                                        SwiftUI.Label(BernText.string("mini_window_settings.0.0.1.0.6.0.0.0.title"), systemImage: "captions.bubble")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("mini_window_settings.0.0.1.0.6.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_miniWindowLyricEffect }, set: { newValue in bernEngine.enjiSetMiniWindowLyricEffect(newValue, from: bernWindow) })) {
                                    SwiftUI.ForEach(App_DesktopLyricEffect.allCases, id: \.self) { option in
                                        SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                    }
                                } label: {
                                    SwiftUI.Text(verbatim: BernText.string("mini_window_settings.0.0.1.0.6.3.label"))
                                }
                                .labelsHidden()
                                .pickerStyle(.menu).tint(nil as SwiftUI.Color?)
                                .labelsHidden()
                                .bernControl("mini_window_settings.mini_window_lyric_effect", role: "picker", label: BernText.string("mini_window_settings.0.0.1.0.6.3.label"), actions: BernControlActions(select: { name in guard let value = App_DesktopLyricEffect(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetMiniWindowLyricEffect(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_miniWindowLyricEffect.bernName }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            }
                        }
                    }
                    .modifier(BernSurface(style: BernStyles.stackCard))
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(12)) : (Int64(24)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("settings:mini_window", axis: .vertical, hasPosition: false)
    }
}

