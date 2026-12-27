import SwiftUI

/// Lyrics that follow the song, and stay put while scrolled by hand.
struct LyricsColumn: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_MainDraft.self) private var main

    private static let anchor = UnitPoint(x: 0.5, y: 0.35)
    private static let motion = BernMotion(period: 0.45, damping: 1)

    /// Where the lines last were in the visible part. Not observed: only a
    /// change of their height reads it.
    private final class Placement {
        var lines: [Int64: CGRect] = [:]
        var height: CGFloat = 0
    }

    private struct LineEdge: Hashable {
        let line: Int64
        let edge: VerticalEdge
    }

    @State private var placement = Placement()

    var body: some View {
        content
            .onAppear { engine.enjiEnsureLyrics(from: window) }
            .onChange(of: engine.module_enji_scrollTick, initial: true) { main.line = engine.module_enji_scrollTo }
            .onChange(of: engine.module_enji_currentId, initial: true) { main.browsing = false }
    }

    @ViewBuilder private var content: some View {
        if engine.module_enji_hasLyrics {
            lines
        } else if engine.module_enji_buffering {
            ProgressView(tr("bern.query.loading"))
        } else {
            ContentUnavailableView(tr("lyrics.0.else.0.0.1.0.content"), systemImage: "quote.bubble")
        }
    }

    private var lines: some View {
        // Inside the modifiers below: around them, the reader keeps the page from opening at the current line.
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: alignment, spacing: 4) {
                    ForEach(engine.module_enji_lyrics, id: \.key) { line in
                        LyricRow(line: line)
                            .bernScrollItem(line.key)
                            .background(alignment: .top) { Color.clear.frame(height: 0).id(LineEdge(line: line.key, edge: .top)) }
                            .background(alignment: .bottom) { Color.clear.frame(height: 0).id(LineEdge(line: line.key, edge: .bottom)) }
                            .onGeometryChange(for: CGRect.self) { $0.frame(in: .scrollView) } action: { placement.lines[line.key] = $0 }
                    }
                    Color.clear.frame(height: 400)
                }
                .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
                .padding(.vertical, 88)
                .scrollTargetLayout()
                .coordinateSpace(.named(bernScrollContentOriginSpace))
                .bernScrollBrowsingContent()
            }
            .onChange(of: engine.module_enji_showTranslation) { hold(.top, with: proxy) }
            .onChange(of: engine.module_enji_showFurigana) { hold(.bottom, with: proxy) }
        }
        .bernScrollTo(engine.module_enji_scrollTo, key: engine.module_enji_lyricSize, anchor: Self.anchor, motion: Self.motion, hasItems: true)
        .bernScrollPosition(Binding(get: { main.line }, set: { main.line = $0 }), anchor: Self.anchor, motion: Self.motion)
        .bernScrollBrowsing(Binding(get: { main.browsing }, set: { main.browsing = $0 }))
        .scrollIndicators(.never)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { placement.height = $0 }
        .onChange(of: main.browsing, initial: true) { engine.enjiBrowseLyrics(main.browsing, from: window) }
    }

    /// Keeps the words being read in place, in the same frame, while the lines
    /// change height: a translation comes below them, furigana above.
    private func hold(_ edge: VerticalEdge, with proxy: ScrollViewProxy) {
        let line = main.browsing ? main.line : engine.module_enji_scrollTo
        guard placement.height > 0, let frame = placement.lines[line], frame.maxY > 0, frame.minY < placement.height else { return }
        let place = edge == .top ? frame.minY : frame.maxY
        proxy.scrollTo(LineEdge(line: line, edge: edge), anchor: UnitPoint(x: 0.5, y: place / placement.height))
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
