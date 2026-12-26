// View component: module_switches
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `module_switches` component.
struct AppView_module_switches: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
            if bernEngine.module_enji_netease {
                SwiftUI.VStack(alignment: .leading) {
                    SwiftUI.Divider()
                }
                .padding(.horizontal, 16.0)
                BernRow(alignment: .center, spacing: 12.0) {
                    SwiftUI.VStack(alignment: .center) {
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.Label(BernText.string("module_switches.0.else.0.0.if0.1.0.0.0.title"), systemImage: "sparkles")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 15.0))
                        }
                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                    }
                    .frame(width: 22.0, height: nil, alignment: .top)
                    SwiftUI.Group {
                        SwiftUI.Text(verbatim: BernText.string("module_switches.0.else.0.0.if0.1.1.content"))
                        .bernFont()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_modules_recommend }, set: { newValue in bernEngine.setModule("recommend", newValue, from: bernWindow) })) {
                        SwiftUI.Text(verbatim: BernText.string("module_switches.0.else.0.0.if0.1.3.label"))
                    }
                    .labelsHidden()
                    .bernAccentTint()
                    .toggleStyle(.switch)
                    .bernControl("module_switches.module_recommend", role: "switch", label: BernText.string("module_switches.0.else.0.0.if0.1.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.setModule("recommend", newValue, from: bernWindow) }, value: { bernEngine.module_modules_recommend ? "true" : "false" }))
                }
                .padding(.horizontal, 16.0)
                .padding(.vertical, 10.0)
            }
            if bernEngine.module_enji_netease {
                SwiftUI.VStack(alignment: .leading) {
                    SwiftUI.Divider()
                }
                .padding(.horizontal, 16.0)
                BernRow(alignment: .center, spacing: 12.0) {
                    SwiftUI.VStack(alignment: .center) {
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.Label(BernText.string("module_switches.0.else.0.1.if0.1.0.0.0.title"), systemImage: "chart.bar")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 15.0))
                        }
                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                    }
                    .frame(width: 22.0, height: nil, alignment: .top)
                    SwiftUI.Group {
                        SwiftUI.Text(verbatim: BernText.string("module_switches.0.else.0.1.if0.1.1.content"))
                        .bernFont()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_modules_charts }, set: { newValue in bernEngine.setModule("charts", newValue, from: bernWindow) })) {
                        SwiftUI.Text(verbatim: BernText.string("module_switches.0.else.0.1.if0.1.3.label"))
                    }
                    .labelsHidden()
                    .bernAccentTint()
                    .toggleStyle(.switch)
                    .bernControl("module_switches.module_charts", role: "switch", label: BernText.string("module_switches.0.else.0.1.if0.1.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.setModule("charts", newValue, from: bernWindow) }, value: { bernEngine.module_modules_charts ? "true" : "false" }))
                }
                .padding(.horizontal, 16.0)
                .padding(.vertical, 10.0)
            }
            SwiftUI.VStack(alignment: .leading) {
                SwiftUI.Divider()
            }
            .padding(.horizontal, 16.0)
            BernRow(alignment: .center, spacing: 12.0) {
                SwiftUI.VStack(alignment: .center) {
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.Label(BernText.string("module_switches.0.else.0.3.0.0.0.title"), systemImage: "magnifyingglass")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 15.0))
                    }
                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                }
                .frame(width: 22.0, height: nil, alignment: .top)
                SwiftUI.Group {
                    SwiftUI.Text(verbatim: BernText.string("module_switches.0.else.0.3.1.content"))
                    .bernFont()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_modules_search }, set: { newValue in bernEngine.setModule("search", newValue, from: bernWindow) })) {
                    SwiftUI.Text(verbatim: BernText.string("module_switches.0.else.0.3.3.label"))
                }
                .labelsHidden()
                .bernAccentTint()
                .toggleStyle(.switch)
                .bernControl("module_switches.module_search", role: "switch", label: BernText.string("module_switches.0.else.0.3.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.setModule("search", newValue, from: bernWindow) }, value: { bernEngine.module_modules_search ? "true" : "false" }))
            }
            .padding(.horizontal, 16.0)
            .padding(.vertical, 10.0)
            if (bernEngine.module_modules_search) && (bernEngine.module_enji_netease) {
                SwiftUI.VStack(alignment: .leading) {
                    SwiftUI.Divider()
                }
                .padding(.horizontal, 16.0)
                BernRow(alignment: .center, spacing: 12.0) {
                    SwiftUI.VStack(alignment: .center) {
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.Label(BernText.string("module_switches.0.else.0.4.if0.1.0.0.0.title"), systemImage: "list.bullet")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 15.0))
                        }
                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                    }
                    .frame(width: 22.0, height: nil, alignment: .top)
                    SwiftUI.Group {
                        SwiftUI.Text(verbatim: BernText.string("module_switches.0.else.0.4.if0.1.1.content"))
                        .bernFont()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_hotSearch }, set: { newValue in bernEngine.enjiSetHotSearch(newValue, from: bernWindow) })) {
                        SwiftUI.Text(verbatim: BernText.string("module_switches.0.else.0.4.if0.1.3.label"))
                    }
                    .labelsHidden()
                    .bernAccentTint()
                    .toggleStyle(.switch)
                    .bernControl("module_switches.hot_search", role: "switch", label: BernText.string("module_switches.0.else.0.4.if0.1.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetHotSearch(newValue, from: bernWindow) }, value: { bernEngine.module_enji_hotSearch ? "true" : "false" }))
                }
                .padding(.horizontal, 16.0)
                .padding(.vertical, 10.0)
            }
        }
    }
}

