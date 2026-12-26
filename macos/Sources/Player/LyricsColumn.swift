import SwiftUI

/// Lyrics that follow the song, and stay put while scrolled by hand.
struct LyricsColumn: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_MainDraft.self) private var main

    var body: some View {
        content
            .onAppear { engine.enjiEnsureLyrics(from: window) }
            .onChange(of: engine.module_enji_scrollTick, initial: true) { main.line = engine.module_enji_scrollTo }
            .onChange(of: engine.module_enji_currentId, initial: true) { main.browsing = false }
    }

    @ViewBuilder private var content: some View {
        if engine.module_enji_hasLyrics {
            ScrollView {
                LazyVStack(alignment: alignment, spacing: 4) {
                    ForEach(engine.module_enji_lyrics, id: \.key) { line in
                        LyricRow(line: line)
                            .bernScrollItem(line.key)
                    }
                    Color.clear.frame(height: 400)
                }
                .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
                .padding(.vertical, 88)
                .scrollTargetLayout()
                .coordinateSpace(.named(bernScrollContentOriginSpace))
                .bernScrollBrowsingContent()
            }
            .bernScrollPosition(Binding(get: { main.line }, set: { main.line = $0 }), anchor: UnitPoint(x: 0.5, y: 0.35), motion: BernMotion(period: 0.45, damping: 1))
            .bernScrollBrowsing(Binding(get: { main.browsing }, set: { main.browsing = $0 }))
            .scrollIndicators(.never)
            .onChange(of: main.browsing, initial: true) { engine.enjiBrowseLyrics(main.browsing, from: window) }
        } else if engine.module_enji_buffering {
            ProgressView(tr("bern.query.loading"))
        } else {
            ContentUnavailableView(tr("lyrics.0.else.0.0.1.0.content"), systemImage: "quote.bubble")
        }
    }

    private var alignment: HorizontalAlignment {
        switch engine.module_enji_lyricAlign {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }
}

/// A line to click to seek; the engine's line view draws the words and translation.
private struct LyricRow: View {
    let line: App_LyricLine
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        Button {
            engine.enjiSeekLine(line.key, from: window)
        } label: {
            AppView_lyric_line_content(line: line)
                .opacity(line.current || engine.module_enji_browsing ? 1 : 0.5)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(line.current ? .isSelected : [])
        .contextMenu {
            Button(tr("lyric_line_button.0.if0.0.1.0.label"), systemImage: "square.on.square") {
                engine.enjiCopyText(.lyricText, line.text, from: window)
            }
            .disabled(line.text.isEmpty)
            if line.translated, !line.translation.isEmpty {
                Button(tr("lyric_line_button.0.if0.0.1.1.label"), systemImage: "square.on.square") {
                    engine.enjiCopyText(.lyricTranslation, line.translation, from: window)
                }
            }
        }
    }
}
