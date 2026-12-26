// View component: runtime_logs_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `runtime_logs_settings` component.
struct AppView_runtime_logs_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
            SwiftUI.VStack(alignment: .leading, spacing: 12.0) {
                if bernWindow.compact {
                    SwiftUI.VStack(alignment: .leading, spacing: 10.0) {
                        SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.if0.0.0.content"))
                        .bernFont(style: "large_title")
                        BernFlow(gap: 8.0) {
                            if (!(bernWindow.tv)) && (true) {
                                SwiftUI.Button(action: {
                                    bernEngine.enjiCopyRuntimeLogs(bernEngine.module_enji_runtimeLogLevel, session_MainDraft.logKeyword, Int64(500), from: bernWindow)
                                }) {
                                    SwiftUI.HStack(spacing: 6) {
                                        SwiftUI.Image(systemName: "square.on.square").frame(width: 16, height: 16).accessibilityHidden(true)
                                        SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.if0.0.1.0.if0.0.label"))
                                    }
                                }
                                .bernCapsuleControl(height: 32.0, prominent: false)
                                .bernControl("runtime_logs_settings.copy_runtime_logs_compact", role: "button", label: BernText.string("runtime_logs_settings.0.0.0.if0.0.1.0.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCopyRuntimeLogs(bernEngine.module_enji_runtimeLogLevel, session_MainDraft.logKeyword, Int64(500), from: bernWindow) }))
                                SwiftUI.Button(action: {
                                    BernFiles.save(".log .txt", suggestedName: BernText.string("runtime_logs_settings.0.0.0.if0.0.1.0.if0.1.suggested_name"), then: { url in session_MainDraft.logExportPath = url.isFileURL ? url.path : url.absoluteString; bernEngine.enjiExportRuntimeLogs(session_MainDraft.logExportPath, bernEngine.module_enji_runtimeLogLevel, session_MainDraft.logKeyword, Int64(500), from: bernWindow) })
                                }) {
                                    SwiftUI.HStack(spacing: 6) {
                                        SwiftUI.Image(systemName: "square.and.arrow.up").frame(width: 16, height: 16).accessibilityHidden(true)
                                        SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.if0.0.1.0.if0.1.label"))
                                    }
                                }
                                .bernCapsuleControl(height: 32.0, prominent: false)
                                .bernControl("runtime_logs_settings.export_runtime_logs_compact", role: "button", label: BernText.string("runtime_logs_settings.0.0.0.if0.0.1.0.if0.1.label"), enabled: true, actions: BernControlActions(activate: { BernFiles.save(".log .txt", suggestedName: BernText.string("runtime_logs_settings.0.0.0.if0.0.1.0.if0.1.suggested_name"), then: { url in session_MainDraft.logExportPath = url.isFileURL ? url.path : url.absoluteString; bernEngine.enjiExportRuntimeLogs(session_MainDraft.logExportPath, bernEngine.module_enji_runtimeLogLevel, session_MainDraft.logKeyword, Int64(500), from: bernWindow) }) }, value: { session_MainDraft.logExportPath }, setFile: { url in session_MainDraft.logExportPath = url.isFileURL ? url.path : url.absoluteString; bernEngine.enjiExportRuntimeLogs(session_MainDraft.logExportPath, bernEngine.module_enji_runtimeLogLevel, session_MainDraft.logKeyword, Int64(500), from: bernWindow) }, fileKinds: ".log .txt"))
                            }
                            SwiftUI.Button(role: .destructive, action: {
                                bernEngine.enjiClearRuntimeLogs(from: bernWindow)
                            }) {
                                SwiftUI.HStack(spacing: 6) {
                                    SwiftUI.Image(systemName: "trash").frame(width: 16, height: 16).accessibilityHidden(true)
                                    SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.if0.0.1.1.label"))
                                }
                            }
                            .bernCapsuleControl(height: 32.0, prominent: false)
                            .bernControl("runtime_logs_settings.clear_runtime_logs_compact", role: "button", label: BernText.string("runtime_logs_settings.0.0.0.if0.0.1.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiClearRuntimeLogs(from: bernWindow) }))
                        }
                    }
                    SwiftUI.TextField(text: SwiftUI.Binding(get: { session_MainDraft.logKeyword }, set: { session_MainDraft.logKeyword = $0 }), prompt: SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.if0.1.prompt"))) {
                        SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.if0.1.label"))
                    }
                    .labelsHidden()
                    .modifier(BernComposerFocus())
                    .bernControl("runtime_logs_settings.runtime_log_keyword_compact", role: "text_input", label: BernText.string("runtime_logs_settings.0.0.0.if0.1.label"), actions: BernControlActions(edit: { session_MainDraft.logKeyword = $0 }, value: { session_MainDraft.logKeyword }))
                    BernRow(alignment: .center, spacing: 12.0) {
                        SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_runtimeLogLevel }, set: { newValue in bernEngine.enjiSetRuntimeLogLevel(newValue, from: bernWindow) })) {
                            SwiftUI.ForEach(App_RuntimeLogLevel.allCases, id: \.self) { option in
                                SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                            }
                        } label: {
                            SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.if0.2.0.label"))
                        }
                        .labelsHidden()
                        .pickerStyle(.menu).tint(nil as SwiftUI.Color?)
                        .labelsHidden()
                        .bernControl("runtime_logs_settings.runtime_log_level_compact", role: "picker", label: BernText.string("runtime_logs_settings.0.0.0.if0.2.0.label"), actions: BernControlActions(select: { name in guard let value = App_RuntimeLogLevel(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetRuntimeLogLevel(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_runtimeLogLevel.bernName }))
                        SwiftUI.Spacer(minLength: 0)
                        .layoutValue(key: BernRowSpacer.self, value: true)
                        SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { session_MainDraft.logAutoScroll }, set: { newValue in session_MainDraft.logAutoScroll = newValue;  })) {
                            SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.if0.2.2.label"))
                        }
                        .bernAccentTint()
                        .toggleStyle(.switch)
                        .bernControl("runtime_logs_settings.runtime_log_auto_scroll_compact", role: "switch", label: BernText.string("runtime_logs_settings.0.0.0.if0.2.2.label"), actions: BernControlActions(setBool: { newValue in session_MainDraft.logAutoScroll = newValue;  }, value: { session_MainDraft.logAutoScroll ? "true" : "false" }))
                    }
                } else {
                    BernRow(alignment: .center, spacing: 12.0) {
                        SwiftUI.Group {
                            SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.else.0.0.content"))
                            .bernFont(style: "large_title")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if (!(bernWindow.tv)) && (true) {
                            SwiftUI.Button(action: {
                                bernEngine.enjiCopyRuntimeLogs(bernEngine.module_enji_runtimeLogLevel, session_MainDraft.logKeyword, Int64(500), from: bernWindow)
                            }) {
                                SwiftUI.HStack(spacing: 6) {
                                    SwiftUI.Image(systemName: "square.on.square").frame(width: 16, height: 16).accessibilityHidden(true)
                                    SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.else.0.2.if0.0.label"))
                                }
                            }
                            .bernCapsuleControl(height: 32.0, prominent: false)
                            .bernControl("runtime_logs_settings.copy_runtime_logs", role: "button", label: BernText.string("runtime_logs_settings.0.0.0.else.0.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCopyRuntimeLogs(bernEngine.module_enji_runtimeLogLevel, session_MainDraft.logKeyword, Int64(500), from: bernWindow) }))
                            SwiftUI.Button(action: {
                                BernFiles.save(".log .txt", suggestedName: BernText.string("runtime_logs_settings.0.0.0.else.0.2.if0.1.suggested_name"), then: { url in session_MainDraft.logExportPath = url.isFileURL ? url.path : url.absoluteString; bernEngine.enjiExportRuntimeLogs(session_MainDraft.logExportPath, bernEngine.module_enji_runtimeLogLevel, session_MainDraft.logKeyword, Int64(500), from: bernWindow) })
                            }) {
                                SwiftUI.HStack(spacing: 6) {
                                    SwiftUI.Image(systemName: "square.and.arrow.up").frame(width: 16, height: 16).accessibilityHidden(true)
                                    SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.else.0.2.if0.1.label"))
                                }
                            }
                            .bernCapsuleControl(height: 32.0, prominent: false)
                            .bernControl("runtime_logs_settings.export_runtime_logs", role: "button", label: BernText.string("runtime_logs_settings.0.0.0.else.0.2.if0.1.label"), enabled: true, actions: BernControlActions(activate: { BernFiles.save(".log .txt", suggestedName: BernText.string("runtime_logs_settings.0.0.0.else.0.2.if0.1.suggested_name"), then: { url in session_MainDraft.logExportPath = url.isFileURL ? url.path : url.absoluteString; bernEngine.enjiExportRuntimeLogs(session_MainDraft.logExportPath, bernEngine.module_enji_runtimeLogLevel, session_MainDraft.logKeyword, Int64(500), from: bernWindow) }) }, value: { session_MainDraft.logExportPath }, setFile: { url in session_MainDraft.logExportPath = url.isFileURL ? url.path : url.absoluteString; bernEngine.enjiExportRuntimeLogs(session_MainDraft.logExportPath, bernEngine.module_enji_runtimeLogLevel, session_MainDraft.logKeyword, Int64(500), from: bernWindow) }, fileKinds: ".log .txt"))
                        }
                        SwiftUI.Button(role: .destructive, action: {
                            bernEngine.enjiClearRuntimeLogs(from: bernWindow)
                        }) {
                            SwiftUI.HStack(spacing: 6) {
                                SwiftUI.Image(systemName: "trash").frame(width: 16, height: 16).accessibilityHidden(true)
                                SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.else.0.3.label"))
                            }
                        }
                        .bernCapsuleControl(height: 32.0, prominent: false)
                        .bernControl("runtime_logs_settings.clear_runtime_logs", role: "button", label: BernText.string("runtime_logs_settings.0.0.0.else.0.3.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiClearRuntimeLogs(from: bernWindow) }))
                    }
                    BernRow(alignment: .center, spacing: 12.0) {
                        SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_runtimeLogLevel }, set: { newValue in bernEngine.enjiSetRuntimeLogLevel(newValue, from: bernWindow) })) {
                            SwiftUI.ForEach(App_RuntimeLogLevel.allCases, id: \.self) { option in
                                SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                            }
                        } label: {
                            SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.else.1.0.label"))
                        }
                        .labelsHidden()
                        .pickerStyle(.menu).tint(nil as SwiftUI.Color?)
                        .labelsHidden()
                        .bernControl("runtime_logs_settings.runtime_log_level", role: "picker", label: BernText.string("runtime_logs_settings.0.0.0.else.1.0.label"), actions: BernControlActions(select: { name in guard let value = App_RuntimeLogLevel(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetRuntimeLogLevel(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_runtimeLogLevel.bernName }))
                        SwiftUI.TextField(text: SwiftUI.Binding(get: { session_MainDraft.logKeyword }, set: { session_MainDraft.logKeyword = $0 }), prompt: SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.else.1.1.prompt"))) {
                            SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.else.1.1.label"))
                        }
                        .labelsHidden()
                        .modifier(BernComposerFocus())
                        .bernControl("runtime_logs_settings.runtime_log_keyword", role: "text_input", label: BernText.string("runtime_logs_settings.0.0.0.else.1.1.label"), actions: BernControlActions(edit: { session_MainDraft.logKeyword = $0 }, value: { session_MainDraft.logKeyword }))
                        SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { session_MainDraft.logAutoScroll }, set: { newValue in session_MainDraft.logAutoScroll = newValue;  })) {
                            SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.0.0.else.1.2.label"))
                        }
                        .bernAccentTint()
                        .toggleStyle(.switch)
                        .bernControl("runtime_logs_settings.runtime_log_auto_scroll", role: "switch", label: BernText.string("runtime_logs_settings.0.0.0.else.1.2.label"), actions: BernControlActions(setBool: { newValue in session_MainDraft.logAutoScroll = newValue;  }, value: { session_MainDraft.logAutoScroll ? "true" : "false" }))
                    }
                }
            }
            .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
            .padding(.vertical, Double(((bernWindow.compact) ? (Int64(12)) : (Int64(20)))))
            SwiftUI.Divider()
            BernQueryScope(App_RuntimeLogSnapshot.self, query: 192, target: "runtime_logs_settings.runtime_log_results", params: { var writer = BernWriter(); (bernEngine.module_enji_runtimeLogLevel).encode(bern: &writer); (session_MainDraft.logKeyword).encode(bern: &writer); (Int64(500)).encode(bern: &writer); return writer.bytes }(), presented: true, count: nil) { __bernPhase, __bernRetry in
                BernQueryView(phase: __bernPhase, retry: __bernRetry,
                    loading: BernText.string("runtime_logs_settings.0.2.loading"), empty: nil, emptyIcon: "tray", failed: BernText.string("runtime_logs_settings.0.2.failed"),
                    shown: { (data: App_RuntimeLogSnapshot) -> App_RuntimeLogSnapshot? in data }
                ) { snapshot in
                    if snapshot.hasEntries {
                        SwiftUI.ScrollView(.vertical) {
                            SwiftUI.Group {
                                SwiftUI.LazyVStack(alignment: .leading, spacing: 4.0) {
                                    if (snapshot.dropped) > (Int64(0)) {
                                        SwiftUI.Text(verbatim: BernText.format("runtime_logs_settings.0.2.0.if0.0.0.0.if0.0.content", ["count": BernText.arg(snapshot.dropped)]))
                                        .bernFont(style: "caption")
                                        .foregroundStyle(.tertiary)
                                    }
                                    SwiftUI.ForEach(snapshot.entries, id: \.seq) { entry in
                                        SwiftUI.Group {
                                            AppView_runtime_log_row(entry: entry)
                                        }
                                        .bernItemKey(entry.seq)
                                        .bernScrollItem(entry.seq)
                                    }
                                }
                                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                                .padding(.vertical, 12.0)
                            }
                        }
                        .bernScrollTo(snapshot.latestSeq, key: ((session_MainDraft.logAutoScroll) ? (snapshot.latestSeq) : (Int64(0))), anchor: UnitPoint(x: 0.5, y: 1.0), motion: BernMotion(period: 0.45, damping: 1.0), hasItems: false)
                        .bernOpenAt(UnitPoint(x: 0, y: 1.0))
                    } else {
                        SwiftUI.VStack(alignment: .center) {
                            SwiftUI.Text(verbatim: BernText.string("runtime_logs_settings.0.2.0.else.0.0.content"))
                            .bernFont()
                            .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(16)) : (Int64(32)))))
                        .padding(.vertical, 36.0)
                    }
                }
            }
        }
    }
}

