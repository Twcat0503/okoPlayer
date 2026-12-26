// View component: lyric_current_text
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `lyric_current_text` component.
struct AppView_lyric_current_text: View {
    let line: App_LyricLine
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        if (false) || ((bernEngine.module_enji_lyricAlign) == (App_LyricAlign.leading)) {
            BernRubyText(text: BernText.text(line.text), ruby: ((bernEngine.module_enji_showFurigana) ? (line.ruby) : ("")), size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), style: "title2", weight: "regular", bold: true, color: Color.primary, lineHeight: nil, lines: nil, mark: nil, lit: { Double(bernEngine.module_enji_lyricLit) }, path: { BernText.text(line.wordPath) }, clock: { Double(bernEngine.module_enji_lyricClock) }, since: { Double(bernEngine.module_enji_lyricSince) }, fontFamily: bernEngine.module_enji_lyricFont, align: .leading) {
                BernLitText(text: BernText.text(line.text), lit: { Double(bernEngine.module_enji_lyricLit) }, path: { BernText.text(line.wordPath) }, clock: { Double(bernEngine.module_enji_lyricClock) }, since: { Double(bernEngine.module_enji_lyricSince) })
                .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), family: bernEngine.module_enji_lyricFont)
                .bold(true)
                .multilineTextAlignment(.leading)
            }
            .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(true), AnyHashable(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), AnyHashable(bernEngine.module_enji_lyricLit), AnyHashable(bernEngine.module_enji_lyricClock), AnyHashable(bernEngine.module_enji_lyricSince)])
        } else if (bernEngine.module_enji_lyricAlign) == (App_LyricAlign.center) {
            BernRubyText(text: BernText.text(line.text), ruby: ((bernEngine.module_enji_showFurigana) ? (line.ruby) : ("")), size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), style: "title2", weight: "regular", bold: true, color: Color.primary, lineHeight: nil, lines: nil, mark: nil, lit: { Double(bernEngine.module_enji_lyricLit) }, path: { BernText.text(line.wordPath) }, clock: { Double(bernEngine.module_enji_lyricClock) }, since: { Double(bernEngine.module_enji_lyricSince) }, fontFamily: bernEngine.module_enji_lyricFont, align: .center) {
                BernLitText(text: BernText.text(line.text), lit: { Double(bernEngine.module_enji_lyricLit) }, path: { BernText.text(line.wordPath) }, clock: { Double(bernEngine.module_enji_lyricClock) }, since: { Double(bernEngine.module_enji_lyricSince) })
                .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), family: bernEngine.module_enji_lyricFont)
                .bold(true)
                .multilineTextAlignment(.center)
            }
            .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(true), AnyHashable(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), AnyHashable(bernEngine.module_enji_lyricLit), AnyHashable(bernEngine.module_enji_lyricClock), AnyHashable(bernEngine.module_enji_lyricSince)])
        } else {
            BernRubyText(text: BernText.text(line.text), ruby: ((bernEngine.module_enji_showFurigana) ? (line.ruby) : ("")), size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), style: "title2", weight: "regular", bold: true, color: Color.primary, lineHeight: nil, lines: nil, mark: nil, lit: { Double(bernEngine.module_enji_lyricLit) }, path: { BernText.text(line.wordPath) }, clock: { Double(bernEngine.module_enji_lyricClock) }, since: { Double(bernEngine.module_enji_lyricSince) }, fontFamily: bernEngine.module_enji_lyricFont, align: .trailing) {
                BernLitText(text: BernText.text(line.text), lit: { Double(bernEngine.module_enji_lyricLit) }, path: { BernText.text(line.wordPath) }, clock: { Double(bernEngine.module_enji_lyricClock) }, since: { Double(bernEngine.module_enji_lyricSince) })
                .bernFont(style: "title2", size: Double(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), family: bernEngine.module_enji_lyricFont)
                .bold(true)
                .multilineTextAlignment(.trailing)
            }
            .animation(BernMotion(period: 0.45, damping: 1.0).animation, value: [AnyHashable(true), AnyHashable(((bernWindow.compact) ? (bernEngine.module_enji_lyricMetrics.compactCurrent) : (bernEngine.module_enji_lyricMetrics.desktopCurrent))), AnyHashable(bernEngine.module_enji_lyricLit), AnyHashable(bernEngine.module_enji_lyricClock), AnyHashable(bernEngine.module_enji_lyricSince)])
        }
    }
}

