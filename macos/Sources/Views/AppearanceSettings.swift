// View component: appearance_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `appearance_settings` component.
struct AppView_appearance_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                    SwiftUI.Text(verbatim: BernText.string("appearance_settings.0.0.0.content"))
                    .bernFont(style: "large_title")
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                            BernRow(alignment: .center, spacing: 12.0) {
                                SwiftUI.VStack(alignment: .center) {
                                    SwiftUI.ZStack(alignment: .center) {
                                        SwiftUI.Label(BernText.string("appearance_settings.0.0.1.0.0.0.0.0.title"), systemImage: "paintpalette")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("appearance_settings.0.0.1.0.0.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_appearance }, set: { newValue in bernEngine.enjiSetAppearance(newValue, from: bernWindow) })) {
                                    SwiftUI.ForEach(App_Appearance.allCases, id: \.self) { option in
                                        SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                                    }
                                } label: {
                                    SwiftUI.Text(verbatim: BernText.string("appearance_settings.0.0.1.0.0.3.label"))
                                }
                                .labelsHidden()
                                .pickerStyle(.segmented).tint(SwiftUI.Color.secondary)
                                .labelsHidden()
                                .bernControl("appearance_settings.appearance", role: "picker", label: BernText.string("appearance_settings.0.0.1.0.0.3.label"), actions: BernControlActions(select: { name in guard let value = App_Appearance(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetAppearance(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_appearance.bernName }))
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
                                        SwiftUI.Label(BernText.string("appearance_settings.0.0.1.0.6.0.0.0.title"), systemImage: "speedometer")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("appearance_settings.0.0.1.0.6.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { ((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam)) }, set: { newValue in bernEngine.enjiSetLowPower(newValue, from: bernWindow) })) {
                                    SwiftUI.Text(verbatim: BernText.string("appearance_settings.0.0.1.0.6.3.label"))
                                }
                                .labelsHidden()
                                .bernAccentTint()
                                .toggleStyle(.switch)
                                .bernControl("appearance_settings.low_power", role: "switch", label: BernText.string("appearance_settings.0.0.1.0.6.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetLowPower(newValue, from: bernWindow) }, value: { ((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam)) ? "true" : "false" }))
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
                                        SwiftUI.Label(BernText.string("appearance_settings.0.0.1.0.8.0.0.0.title"), systemImage: "globe")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("appearance_settings.0.0.1.0.8.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Picker(selection: SwiftUI.Binding(get: { BernLanguage.shared.selection }, set: { BernLanguage.shared.select($0) })) {
                                    SwiftUI.Text(verbatim: BernText.string("bern.language.system")).tag("system")
                                    SwiftUI.ForEach(BernLanguage.shared.supported, id: \.self) { language in
                                        SwiftUI.Text(verbatim: BernLanguage.autonym(language)).tag(language)
                                    }
                                } label: {
                                    SwiftUI.Text(verbatim: BernText.string("appearance_settings.0.0.1.0.8.3.label"))
                                }
                                .labelsHidden()
                                .pickerStyle(.menu).tint(nil as SwiftUI.Color?)
                                .bernControl("appearance_settings.language", role: "picker", label: BernText.string("appearance_settings.0.0.1.0.8.3.label"), actions: BernControlActions(select: { BernLanguage.shared.select($0) }, value: { BernLanguage.shared.current }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                        }
                    }
                    .modifier(BernSurface(style: BernStyles.stackCard))
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(12)) : (Int64(24)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("settings:appearance", axis: .vertical, hasPosition: false)
    }
}

