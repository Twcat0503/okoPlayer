// View component: runtime_log_row
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `runtime_log_row` component.
struct AppView_runtime_log_row: View {
    let entry: App_RuntimeLogEntry
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
            BernRow(alignment: .center, spacing: 8.0) {
                switch entry.level {
                    case .error:
                        BernBadge(content: BernText.text(entry.levelLabel), tone: "error", systemImage: nil)
                    case .warn:
                        BernBadge(content: BernText.text(entry.levelLabel), tone: "warning", systemImage: nil)
                    case .info:
                        BernBadge(content: BernText.text(entry.levelLabel), tone: "accent", systemImage: nil)
                    case .debug:
                        BernBadge(content: BernText.text(entry.levelLabel), tone: "neutral", systemImage: nil)
                    case .trace:
                        BernBadge(content: BernText.text(entry.levelLabel), tone: "neutral", systemImage: nil)
                }
                SwiftUI.Text(verbatim: BernText.text(entry.time))
                .bernFont(style: "code", monospaced: true)
                .lineLimit(1)
                .truncationMode(.tail)
                .foregroundStyle(.tertiary)
                .bernSelectable()
                SwiftUI.Text(verbatim: BernText.text(entry.source))
                .bernFont(style: "code", monospaced: true)
                .lineLimit(1)
                .truncationMode(.tail)
                .foregroundStyle(.tertiary)
                .bernSelectable()
                SwiftUI.Group {
                    SwiftUI.Text(verbatim: BernText.text(entry.target))
                    .bernFont(style: "code", monospaced: true)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .foregroundStyle(.secondary)
                    .bernSelectable()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if (!(bernWindow.tv)) && (true) {
                    SwiftUI.Button(action: {
                        bernEngine.enjiCopyRuntimeLogLine(entry.rawLine, from: bernWindow)
                    }) {
                        SwiftUI.Label(BernText.string("runtime_log_row.0.0.5.if0.0.label"), systemImage: "square.on.square")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 12.0))
                    }
                    .bernCircleControl(diameter: 24.0, prominent: false, plain: true)
                    .bernDefaultTooltip(BernText.string("runtime_log_row.0.0.5.if0.0.label"))
                    .bernFeedback(BernStyles.iconButton)
                    .bernControl("runtime_log_row.copy_runtime_log_line", role: "button", label: BernText.string("runtime_log_row.0.0.5.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCopyRuntimeLogLine(entry.rawLine, from: bernWindow) }))
                }
            }
            switch entry.level {
                case .error:
                    SwiftUI.Text(verbatim: BernText.text(entry.message))
                    .bernFont(style: "code", monospaced: true)
                    .foregroundStyle(BernColor.role("status.error").color)
                    .bernSelectable()
                case .warn:
                    SwiftUI.Text(verbatim: BernText.text(entry.message))
                    .bernFont(style: "code", monospaced: true)
                    .foregroundStyle(BernColor.role("status.warning").color)
                    .bernSelectable()
                case .info:
                    SwiftUI.Text(verbatim: BernText.text(entry.message))
                    .bernFont(style: "code", monospaced: true)
                    .bernSelectable()
                case .debug:
                    SwiftUI.Text(verbatim: BernText.text(entry.message))
                    .bernFont(style: "code", monospaced: true)
                    .foregroundStyle(.secondary)
                    .bernSelectable()
                case .trace:
                    SwiftUI.Text(verbatim: BernText.text(entry.message))
                    .bernFont(style: "code", monospaced: true)
                    .foregroundStyle(.secondary)
                    .bernSelectable()
            }
            SwiftUI.Divider()
        }
        .padding(.vertical, 6.0)
    }
}

