// View component: lyric_line_content
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `lyric_line_content` component.
struct AppView_lyric_line_content: View {
    let line: App_LyricLine
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        if (false) || ((bernEngine.module_enji_lyricAlign) == (App_LyricAlign.leading)) {
            SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                if ((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam)) {
                    if line.current {
                        SwiftUI.Text(verbatim: BernText.text(line.text))
                        .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), family: bernEngine.module_enji_lyricFont)
                        .bold(true)
                        .multilineTextAlignment(.leading)
                    } else {
                        SwiftUI.Text(verbatim: BernText.text(line.text))
                        .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther))), family: bernEngine.module_enji_lyricFont)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(.secondary)
                    }
                } else if line.current {
                    AppView_lyric_current_text(line: line)
                } else {
                    BernRubyText(text: BernText.text(line.text), ruby: ((bernEngine.module_enji_showFurigana) ? (line.ruby) : ("")), size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther))), style: "title2", weight: "regular", bold: false, color: Color.primary, lineHeight: nil, lines: nil, mark: nil, lit: { -1 }, path: { "" }, clock: { 0 }, since: { 0 }, fontFamily: bernEngine.module_enji_lyricFont, align: .leading) {
                        SwiftUI.Text(verbatim: BernText.text(line.text))
                        .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther))), family: bernEngine.module_enji_lyricFont)
                        .bold(false)
                        .multilineTextAlignment(.leading)
                    }
                    .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(false), AnyHashable(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther)))])
                }
                if (line.translated) && (bernEngine.module_enji_showTranslation) {
                    SwiftUI.Text(verbatim: BernText.text(line.translation))
                    .bernFont(style: "body", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactTr) : (((line.current) ? (bernEngine.module_enji_lyricMetrics.desktopTrCurrent) : (bernEngine.module_enji_lyricMetrics.desktopTrOther))))), family: bernEngine.module_enji_lyricFont)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.secondary)
                    .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactTr) : (((line.current) ? (bernEngine.module_enji_lyricMetrics.desktopTrCurrent) : (bernEngine.module_enji_lyricMetrics.desktopTrOther)))))])
                }
            }
            .padding(.horizontal, Double(Int64(14)))
            .padding(.vertical, Double(bernEngine.module_enji_lyricMetrics.paddingY))
            .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(((((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) ? (Double(0.0)) : (line.blur))), AnyHashable(Int64(14)), AnyHashable(bernEngine.module_enji_lyricMetrics.paddingY)])
            .bernBlur(Double(((((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) ? (Double(0.0)) : (line.blur))), corner: 0)
            .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: Double(((((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) ? (Double(0.0)) : (line.blur))))
        } else if (bernEngine.module_enji_lyricAlign) == (App_LyricAlign.center) {
            SwiftUI.VStack(alignment: .center, spacing: 4.0) {
                if ((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam)) {
                    if line.current {
                        SwiftUI.Text(verbatim: BernText.text(line.text))
                        .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), family: bernEngine.module_enji_lyricFont)
                        .bold(true)
                        .multilineTextAlignment(.center)
                    } else {
                        SwiftUI.Text(verbatim: BernText.text(line.text))
                        .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther))), family: bernEngine.module_enji_lyricFont)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                    }
                } else if line.current {
                    AppView_lyric_current_text(line: line)
                } else {
                    BernRubyText(text: BernText.text(line.text), ruby: ((bernEngine.module_enji_showFurigana) ? (line.ruby) : ("")), size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther))), style: "title2", weight: "regular", bold: false, color: Color.primary, lineHeight: nil, lines: nil, mark: nil, lit: { -1 }, path: { "" }, clock: { 0 }, since: { 0 }, fontFamily: bernEngine.module_enji_lyricFont, align: .center) {
                        SwiftUI.Text(verbatim: BernText.text(line.text))
                        .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther))), family: bernEngine.module_enji_lyricFont)
                        .bold(false)
                        .multilineTextAlignment(.center)
                    }
                    .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(false), AnyHashable(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther)))])
                }
                if (line.translated) && (bernEngine.module_enji_showTranslation) {
                    SwiftUI.Text(verbatim: BernText.text(line.translation))
                    .bernFont(style: "body", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactTr) : (((line.current) ? (bernEngine.module_enji_lyricMetrics.desktopTrCurrent) : (bernEngine.module_enji_lyricMetrics.desktopTrOther))))), family: bernEngine.module_enji_lyricFont)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactTr) : (((line.current) ? (bernEngine.module_enji_lyricMetrics.desktopTrCurrent) : (bernEngine.module_enji_lyricMetrics.desktopTrOther)))))])
                }
            }
            .padding(.horizontal, 14.0)
            .padding(.vertical, Double(bernEngine.module_enji_lyricMetrics.paddingY))
            .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(((((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) ? (Double(0.0)) : (line.blur))), AnyHashable(bernEngine.module_enji_lyricMetrics.paddingY)])
            .bernBlur(Double(((((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) ? (Double(0.0)) : (line.blur))), corner: 0)
            .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: Double(((((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) ? (Double(0.0)) : (line.blur))))
        } else {
            SwiftUI.VStack(alignment: .trailing, spacing: 4.0) {
                if ((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam)) {
                    if line.current {
                        SwiftUI.Text(verbatim: BernText.text(line.text))
                        .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), family: bernEngine.module_enji_lyricFont)
                        .bold(true)
                        .multilineTextAlignment(.trailing)
                    } else {
                        SwiftUI.Text(verbatim: BernText.text(line.text))
                        .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther))), family: bernEngine.module_enji_lyricFont)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.secondary)
                    }
                } else if line.current {
                    AppView_lyric_current_text(line: line)
                } else {
                    BernRubyText(text: BernText.text(line.text), ruby: ((bernEngine.module_enji_showFurigana) ? (line.ruby) : ("")), size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther))), style: "title2", weight: "regular", bold: false, color: Color.primary, lineHeight: nil, lines: nil, mark: nil, lit: { -1 }, path: { "" }, clock: { 0 }, since: { 0 }, fontFamily: bernEngine.module_enji_lyricFont, align: .trailing) {
                        SwiftUI.Text(verbatim: BernText.text(line.text))
                        .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther))), family: bernEngine.module_enji_lyricFont)
                        .bold(false)
                        .multilineTextAlignment(.trailing)
                    }
                    .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(false), AnyHashable(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactOther) : (bernEngine.module_enji_lyricMetrics.desktopOther)))])
                }
                if (line.translated) && (bernEngine.module_enji_showTranslation) {
                    SwiftUI.Text(verbatim: BernText.text(line.translation))
                    .bernFont(style: "body", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactTr) : (((line.current) ? (bernEngine.module_enji_lyricMetrics.desktopTrCurrent) : (bernEngine.module_enji_lyricMetrics.desktopTrOther))))), family: bernEngine.module_enji_lyricFont)
                    .multilineTextAlignment(.trailing)
                    .foregroundStyle(.secondary)
                    .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactTr) : (((line.current) ? (bernEngine.module_enji_lyricMetrics.desktopTrCurrent) : (bernEngine.module_enji_lyricMetrics.desktopTrOther)))))])
                }
            }
            .padding(.horizontal, 14.0)
            .padding(.vertical, Double(bernEngine.module_enji_lyricMetrics.paddingY))
            .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(((((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) ? (Double(0.0)) : (line.blur))), AnyHashable(bernEngine.module_enji_lyricMetrics.paddingY)])
            .bernBlur(Double(((((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) ? (Double(0.0)) : (line.blur))), corner: 0)
            .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: Double(((((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) ? (Double(0.0)) : (line.blur))))
        }
    }
}

