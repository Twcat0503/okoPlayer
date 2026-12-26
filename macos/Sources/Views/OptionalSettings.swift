// View component: optional_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `optional_settings` component.
struct AppView_optional_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                    SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.0.content"))
                    .bernFont(style: "large_title")
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                            BernRow(alignment: .center, spacing: 12.0) {
                                SwiftUI.VStack(alignment: .center) {
                                    SwiftUI.ZStack(alignment: .center) {
                                        SwiftUI.Label(BernText.string("optional_settings.0.0.1.0.0.0.0.0.title"), systemImage: "music.note.list")
                                        .labelStyle(.iconOnly)
                                        .font(.system(size: 15.0))
                                    }
                                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                                }
                                .frame(width: 22.0, height: nil, alignment: .top)
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.0.1.content"))
                                    .bernFont()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_netease }, set: { newValue in bernEngine.enjiSetNetease(newValue, from: bernWindow) })) {
                                    SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.0.3.label"))
                                }
                                .labelsHidden()
                                .bernAccentTint()
                                .toggleStyle(.switch)
                                .bernControl("optional_settings.netease", role: "switch", label: BernText.string("optional_settings.0.0.1.0.0.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetNetease(newValue, from: bernWindow) }, value: { bernEngine.module_enji_netease ? "true" : "false" }))
                            }
                            .padding(.horizontal, 16.0)
                            .padding(.vertical, 10.0)
                            if bernEngine.module_enji_netease {
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Divider()
                                }
                                .padding(.horizontal, 16.0)
                                BernRow(alignment: .center, spacing: 12.0) {
                                    SwiftUI.VStack(alignment: .center) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.Label(BernText.string("optional_settings.0.0.1.0.1.if0.1.0.0.0.title"), systemImage: "heart")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.1.if0.1.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_heartMode }, set: { newValue in bernEngine.enjiSetHeartMode(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.1.if0.1.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("optional_settings.heart_mode", role: "switch", label: BernText.string("optional_settings.0.0.1.0.1.if0.1.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetHeartMode(newValue, from: bernWindow) }, value: { bernEngine.module_enji_heartMode ? "true" : "false" }))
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
                                            SwiftUI.Label(BernText.string("optional_settings.0.0.1.0.1.if0.3.0.0.0.title"), systemImage: "headphones")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.1.if0.3.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_together }, set: { newValue in bernEngine.enjiSetTogether(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.1.if0.3.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("optional_settings.together", role: "switch", label: BernText.string("optional_settings.0.0.1.0.1.if0.3.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetTogether(newValue, from: bernWindow) }, value: { bernEngine.module_enji_together ? "true" : "false" }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                                if !(bernWindow.tv) {
                                    SwiftUI.VStack(alignment: .leading) {
                                        SwiftUI.Divider()
                                    }
                                    .padding(.horizontal, 16.0)
                                    BernRow(alignment: .center, spacing: 12.0) {
                                        SwiftUI.VStack(alignment: .center) {
                                            SwiftUI.ZStack(alignment: .center) {
                                                SwiftUI.Label(BernText.string("optional_settings.0.0.1.0.1.if0.4.if0.1.0.0.0.title"), systemImage: "calendar")
                                                .labelStyle(.iconOnly)
                                                .font(.system(size: 15.0))
                                            }
                                            .modifier(BernSurface(style: BernStyles.stackQuiet))
                                        }
                                        .frame(width: 22.0, height: nil, alignment: .top)
                                        SwiftUI.Group {
                                            SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.1.if0.4.if0.1.1.content"))
                                            .bernFont()
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_annualReport }, set: { newValue in bernEngine.enjiSetAnnualReport(newValue, from: bernWindow) })) {
                                            SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.1.if0.4.if0.1.3.label"))
                                        }
                                        .labelsHidden()
                                        .bernAccentTint()
                                        .toggleStyle(.switch)
                                        .bernControl("optional_settings.annual_report", role: "switch", label: BernText.string("optional_settings.0.0.1.0.1.if0.4.if0.1.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetAnnualReport(newValue, from: bernWindow) }, value: { bernEngine.module_enji_annualReport ? "true" : "false" }))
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
                                            SwiftUI.Label(BernText.string("optional_settings.0.0.1.0.1.if0.6.0.0.0.title"), systemImage: "text.bubble")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.1.if0.6.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_commentsEnabled }, set: { newValue in bernEngine.enjiSetCommentsEnabled(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.1.if0.6.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("optional_settings.comments_enabled", role: "switch", label: BernText.string("optional_settings.0.0.1.0.1.if0.6.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetCommentsEnabled(newValue, from: bernWindow) }, value: { bernEngine.module_enji_commentsEnabled ? "true" : "false" }))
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
                                            SwiftUI.Label(BernText.string("optional_settings.0.0.1.0.1.if0.8.0.0.0.title"), systemImage: "info.circle")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 15.0))
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                                    }
                                    .frame(width: 22.0, height: nil, alignment: .top)
                                    SwiftUI.Group {
                                        SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.1.if0.8.1.content"))
                                        .bernFont()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_detailsEnabled }, set: { newValue in bernEngine.enjiSetDetailsEnabled(newValue, from: bernWindow) })) {
                                        SwiftUI.Text(verbatim: BernText.string("optional_settings.0.0.1.0.1.if0.8.3.label"))
                                    }
                                    .labelsHidden()
                                    .bernAccentTint()
                                    .toggleStyle(.switch)
                                    .bernControl("optional_settings.details_enabled", role: "switch", label: BernText.string("optional_settings.0.0.1.0.1.if0.8.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetDetailsEnabled(newValue, from: bernWindow) }, value: { bernEngine.module_enji_detailsEnabled ? "true" : "false" }))
                                }
                                .padding(.horizontal, 16.0)
                                .padding(.vertical, 10.0)
                            }
                            AppView_module_switches()
                        }
                    }
                    .modifier(BernSurface(style: BernStyles.stackCard))
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(12)) : (Int64(24)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("settings:features", axis: .vertical, hasPosition: false)
    }
}

