import SwiftUI

/// Wrapper keying a song row by its index in its source list (never `song.id`,
/// because local tracks can share `id == 0`).
struct TrackItem: Identifiable {
    let song: App_Song
    var id: Int64 { song.index }
}

/// Native macOS `Table` for song lists with alternating row backgrounds,
/// keyboard selection, double-click playback, and inline context menus.
struct SongTable: View {
    let songs: [App_Song]
    let source: App_Source
    var showCover: Bool = true
    var showAlbum: Bool = true
    var removable: Bool = false
    /// Every song of the liked list is liked; elsewhere the engine only says so for the playing one.
    var allLiked: Bool = false
    /// The engine's key for how far the list was scrolled; empty keeps nothing.
    var scrollKey: String = ""
    /// Takes a song off the list from its menu, such as out of the history.
    var onRemove: ((App_Song) -> Void)? = nil
    /// The row to select and bring into view each time `locateTick` changes.
    var locateIndex: Int64 = 0
    var locateTick: Int64 = 0

    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selection: Int64?
    @State private var hover = RowHover()
    /// The height the floating player bar takes from the bottom of the list.
    @State private var barInset: CGFloat = 0

    private var items: [TrackItem] {
        songs.map { TrackItem(song: $0) }
    }

    var body: some View {
        let rows = items
        ScrollViewReader { proxy in
            table(rows)
                .onChange(of: locateTick) {
                    let row = locateIndex, anchor = UnitPoint(x: 0.5, y: 0.35)
                    selection = row
                    withAnimation(reduceMotion ? nil : .smooth) {
                        proxy.scrollTo(row, anchor: anchor)
                    }
                    // Rows not yet drawn only have estimated heights, so the first pass can land short.
                    Task {
                        try? await Task.sleep(for: .milliseconds(500))
                        proxy.scrollTo(row, anchor: anchor)
                    }
                }
        }
        .bernScrollRestore(scrollKey, axis: .vertical, hasPosition: false)
        // Rows run on behind the floating player bar, and the last one scrolls clear of it.
        .ignoresSafeArea(.container, edges: .bottom)
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.bottom } action: { barInset = $0 }
    }

    private func table(_ rows: [TrackItem]) -> some View {
        Table(rows, selection: $selection) {
            TableColumn("") { item in
                // The probe has to sit in a cell to find the table's scroll view.
                cell(SongLikedCell(song: item.song, allLiked: allLiked))
                    .background { ScrollBottomRoom(height: barInset) }
                    .bernScrollRestoreContent()
            }
            .width(24)

            TableColumn(tr("oko.column.song")) { item in
                cell(SongTitleCell(song: item.song, source: source, showCover: showCover, hover: hover))
            }
            .width(min: 220, ideal: 340)

            TableColumn(tr("oko.column.artist")) { item in
                Text(verbatim: BernText.text(item.song.artists))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .opacity(isDimmed(item.song) ? 0.45 : 1)
            }
            .width(min: 100, ideal: 160)

            if showAlbum {
                TableColumn(tr("song_header.0.if0.0.0.3.0.content")) { item in
                    Text(verbatim: BernText.text(item.song.album))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .opacity(isDimmed(item.song) ? 0.45 : 1)
                }
                .width(min: 100, ideal: 160)
            }

            if engine.module_enji_showPlays {
                TableColumn(tr("song_header.0.if0.0.0.4.if0.0.0.content")) { item in
                    Text(verbatim: item.song.plays > 0 ? item.song.plays.formatted() : "")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .width(56)
                .alignment(.trailing)
            }

            TableColumn(tr("song_header.0.if0.0.0.5.0.content")) { item in
                Text(verbatim: item.song.duration)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .opacity(isDimmed(item.song) ? 0.45 : 1)
            }
            .width(56)
            .alignment(.trailing)

            TableColumn("") { item in
                cell(Menu {
                    menu(item.song)
                } label: {
                    Label(tr("playlist_actions.0.6.if0.0.label"), systemImage: "ellipsis")
                        .labelStyle(.iconOnly)
                        .foregroundStyle(.secondary)
                        .frame(width: 24, height: 24)
                        .contentShape(.rect)
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .menuIndicator(.hidden))
            }
            .width(28)
        }
        .tableStyle(.inset(alternatesRowBackgrounds: true))
        .scrollContentBackground(.hidden)
        .contextMenu(forSelectionType: Int64.self) { ids in
            if let idx = ids.first, let item = rows.first(where: { $0.id == idx }) {
                cell(menu(item.song))
            }
        } primaryAction: { ids in
            guard let idx = ids.first,
                  let item = rows.first(where: { $0.id == idx }),
                  !isDimmed(item.song)
            else { return }
            engine.enjiPlay(source, item.song.index, from: window)
        }
    }

    /// Cells made while the table scrolls do not inherit the objects of the environment;
    /// its menus are given them too rather than relying on it.
    private func cell(_ content: some View) -> some View {
        content
            .environment(engine)
            .environment(window)
    }

    private func menu(_ song: App_Song) -> SongMenu {
        SongMenu(song: song, source: source, index: song.index, removable: removable,
                 onRemove: onRemove.map { remove in { remove(song) } })
    }

    private func isDimmed(_ song: App_Song) -> Bool {
        song.unavailable && song.file.isEmpty
    }
}

/// The row under the pointer. One for the whole table, because a cell can miss
/// the pointer leaving it, and two rows would then offer to play.
@MainActor
@Observable
private final class RowHover {
    var row: Int64?
}

/// Ends the rows and the scroller of the enclosing scroll view above the player bar.
/// `Table` takes no content margins, so the room goes to its AppKit scroll view.
private struct ScrollBottomRoom: NSViewRepresentable {
    let height: CGFloat

    func makeNSView(context: Context) -> Probe { Probe() }

    func updateNSView(_ view: Probe, context: Context) {
        view.height = height
        view.apply()
    }

    final class Probe: NSView {
        var height: CGFloat = 0

        override func hitTest(_ point: NSPoint) -> NSView? { nil }
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            apply()
        }

        func apply() {
            guard let scroll = enclosingScrollView, scroll.additionalSafeAreaInsets.bottom != height else { return }
            // Not during the layout pass that asked for it.
            DispatchQueue.main.async { [height] in scroll.additionalSafeAreaInsets.bottom = height }
        }
    }
}

/// The heart of a row, only where the engine knows the song is liked or lets it be changed.
private struct SongLikedCell: View {
    let song: App_Song
    let allLiked: Bool
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        let current = song.id != 0 && song.id == engine.module_enji_currentId
        ZStack {
            // Keeps the cell, and what is attached to it, when there is no heart.
            Color.clear.frame(width: 24, height: 1)
            if current, engine.module_enji_login == .in, song.id > 0 {
                IconButton(
                    title: tr(engine.module_enji_currentLiked ? "like_button.0.if0.0.if1.0.label" : "like_button.0.if0.0.else.0.label"),
                    systemImage: engine.module_enji_currentLiked ? "heart.fill" : "heart",
                    size: 12, tint: .okoAccent
                ) {
                    engine.enjiToggleLike(from: window)
                }
            } else if allLiked {
                Image(systemName: "heart.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.okoAccent)
                    .accessibilityLabel(tr("oko.column.liked"))
            }
        }
        .frame(width: 24)
    }
}

/// Cover or number, which plays the row on hover, then the song's name.
private struct SongTitleCell: View {
    let song: App_Song
    let source: App_Source
    let showCover: Bool
    let hover: RowHover
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let current = song.id != 0 && song.id == engine.module_enji_currentId
        let playing = current && engine.module_enji_playing
        let dimmed = song.unavailable && song.file.isEmpty
        HStack(spacing: OkoLayout.Space.sm) {
            playButton(current: current, playing: playing, dimmed: dimmed)
            Text(verbatim: BernText.text(song.name))
                .fontWeight(current ? .semibold : .regular)
                .foregroundStyle(current ? Color.okoAccent : .primary)
                .lineLimit(1)
            if song.downloaded {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .accessibilityLabel(tr("oko.downloads"))
            }
            if current {
                Image(systemName: "speaker.wave.2.fill")
                    .symbolEffect(.variableColor.iterative, options: .repeating, isActive: playing && !reduceMotion)
                    .font(.caption)
                    .foregroundStyle(Color.okoAccent)
                    .accessibilityLabel(tr("oko.playingNow"))
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, OkoLayout.Space.xxxs)
        .contentShape(.rect)
        .onHover { inside in
            if inside {
                hover.row = song.index
            } else if hover.row == song.index {
                hover.row = nil
            }
        }
        .opacity(dimmed ? 0.45 : 1)
    }

    private func playButton(current: Bool, playing: Bool, dimmed: Bool) -> some View {
        let label = tr(playing ? "player_bar.0.0.3.if0.0.label" : "player_bar.0.0.3.else.0.label")
        let symbol = playing ? "pause.fill" : "play.fill"
        let offered = hover.row == song.index && !dimmed
        return Button {
            if current {
                engine.enjiToggle(from: window)
            } else {
                engine.enjiPlay(source, song.index, from: window)
            }
        } label: {
            if showCover {
                CoverView(url: song.cover.url, side: 32, corner: OkoLayout.Radius.sm)
                    .overlay {
                        if offered {
                            Image(systemName: symbol)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(.black.opacity(0.5), in: .rect(cornerRadius: OkoLayout.Radius.sm, style: .continuous))
                        }
                    }
                    .contentShape(.rect)
            } else {
                ZStack(alignment: .trailing) {
                    Text(verbatim: "\(song.index + 1)")
                        .monospacedDigit()
                        .foregroundStyle(current ? Color.okoAccent : .secondary)
                        .opacity(offered ? 0 : 1)
                    if offered {
                        Image(systemName: symbol)
                    }
                }
                .frame(width: 24, alignment: .trailing)
                .contentShape(.rect)
            }
        }
        .buttonStyle(.plain)
        .disabled(dimmed)
        .help(label)
        .accessibilityLabel(Text(verbatim: "\(label), \(BernText.text(song.name))"))
    }
}

/// Column widths shared by the legacy header and row views if referenced.
enum TrackColumns {
    static let liked: CGFloat = 24
    static let cover: CGFloat = 32
    static let artist: CGFloat = 152
    static let album: CGFloat = 152
    static let plays: CGFloat = 56
    static let time: CGFloat = 56
    static let more: CGFloat = 28
    static let spacing: CGFloat = OkoLayout.Space.sm
}

struct TrackHeader: View {
    @Environment(BernEngine.self) private var engine

    var body: some View {
        HStack(spacing: TrackColumns.spacing) {
            Color.clear.frame(width: TrackColumns.liked, height: 1)
            Text(verbatim: tr("oko.column.song")).frame(maxWidth: .infinity, alignment: .leading)
            Text(verbatim: tr("oko.column.artist")).frame(width: TrackColumns.artist, alignment: .leading)
            Text(verbatim: tr("song_header.0.if0.0.0.3.0.content")).frame(width: TrackColumns.album, alignment: .leading)
            if engine.module_enji_showPlays {
                Text(verbatim: tr("song_header.0.if0.0.0.4.if0.0.0.content")).frame(width: TrackColumns.plays, alignment: .trailing)
            }
            Text(verbatim: tr("song_header.0.if0.0.0.5.0.content")).frame(width: TrackColumns.time, alignment: .trailing)
            Color.clear.frame(width: TrackColumns.more, height: 1)
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(.secondary)
        .padding(.horizontal, OkoLayout.Space.xs)
        .padding(.vertical, OkoLayout.Space.xxs)
    }
}

/// One song of a list; a click plays it from its source.
struct TrackRow: View {
    let song: App_Song
    let source: App_Source
    var removable = false
    /// Every song of the liked list is liked; elsewhere the engine only says so for the playing one.
    var allLiked = false
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @State private var hovered = false

    var body: some View {
        let current = song.id != 0 && song.id == engine.module_enji_currentId
        let dimmed = song.unavailable && song.file.isEmpty
        HStack(spacing: TrackColumns.spacing) {
            likedMark(current: current)
            Button {
                engine.enjiPlay(source, song.index, from: window)
            } label: {
                HStack(spacing: TrackColumns.spacing) {
                    CoverView(url: song.cover.url, side: TrackColumns.cover, corner: OkoLayout.Radius.sm)
                    Text(verbatim: BernText.text(song.name))
                        .fontWeight(current ? .semibold : .regular)
                        .foregroundStyle(current ? Color.okoAccent : .primary)
                    if song.downloaded {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .accessibilityLabel(tr("oko.downloads"))
                    }
                    Spacer(minLength: 0)
                    if current {
                        Image(systemName: "speaker.wave.2.fill")
                            .foregroundStyle(Color.okoAccent)
                            .accessibilityLabel(tr("oko.playingNow"))
                    }
                    Group {
                        Text(verbatim: BernText.text(song.artists)).frame(width: TrackColumns.artist, alignment: .leading)
                        Text(verbatim: BernText.text(song.album)).frame(width: TrackColumns.album, alignment: .leading)
                        if engine.module_enji_showPlays {
                            Text(verbatim: song.plays > 0 ? song.plays.formatted() : "")
                                .frame(width: TrackColumns.plays, alignment: .trailing)
                        }
                        Text(verbatim: song.duration)
                            .monospacedDigit()
                            .frame(width: TrackColumns.time, alignment: .trailing)
                    }
                    .foregroundStyle(.secondary)
                }
                .lineLimit(1)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(dimmed)
            Menu {
                SongMenu(song: song, source: source, index: song.index, removable: removable)
            } label: {
                Label(tr("playlist_actions.0.6.if0.0.label"), systemImage: "ellipsis")
                    .labelStyle(.iconOnly)
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .foregroundStyle(.secondary)
            .frame(width: TrackColumns.more)
        }
        .opacity(dimmed ? 0.45 : 1)
        .padding(.horizontal, OkoLayout.Space.xs)
        .padding(.vertical, OkoLayout.Space.xxs)
        .background(background(current: current), in: .rect(cornerRadius: OkoLayout.Radius.md, style: .continuous))
        .onHover { hovered = $0 }
        .contextMenu { SongMenu(song: song, source: source, index: song.index, removable: removable) }
    }

    private func background(current: Bool) -> AnyShapeStyle {
        if hovered { return AnyShapeStyle(.fill.tertiary) }
        if current || song.index.isMultiple(of: 2) { return AnyShapeStyle(.fill.quaternary) }
        return AnyShapeStyle(.clear)
    }

    @ViewBuilder private func likedMark(current: Bool) -> some View {
        if current, engine.module_enji_login == .in, song.id > 0 {
            IconButton(
                title: tr(engine.module_enji_currentLiked ? "like_button.0.if0.0.if1.0.label" : "like_button.0.if0.0.else.0.label"),
                systemImage: engine.module_enji_currentLiked ? "heart.fill" : "heart",
                size: 12, tint: .okoAccent
            ) {
                engine.enjiToggleLike(from: window)
            }
            .frame(width: TrackColumns.liked)
        } else {
            Image(systemName: "heart.fill")
                .font(.system(size: 12))
                .foregroundStyle(Color.okoAccent)
                .opacity(allLiked ? 1 : 0)
                .frame(width: TrackColumns.liked)
                .accessibilityHidden(!allLiked)
                .accessibilityLabel(tr("oko.column.liked"))
        }
    }
}

/// What can be done with a song of a list.
struct SongMenu: View {
    let song: App_Song
    let source: App_Source
    let index: Int64
    let removable: Bool
    var onRemove: (() -> Void)? = nil
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        Button(tr("song_row.0.else.0.1.0.label"), systemImage: "forward.fill") {
            engine.enjiPlayNext(source, index, from: window)
        }
        Button(tr("song_row.0.else.0.1.1.label"), systemImage: "list.bullet") {
            engine.enjiAddToQueue(source, index, from: window)
        }
        if engine.module_enji_netease {
            Button(tr("song_row.0.else.0.1.2.label"), systemImage: "plus") {
                engine.enjiChoosePlaylist(source, index, from: window)
            }
            .disabled(song.id <= 0 || engine.module_enji_login != .in)
            Button(tr("song_row.0.else.0.1.3.label"), systemImage: "person.crop.circle") {
                engine.enjiOpenArtist(song.artistId, from: window)
            }
            .disabled(song.artistId <= 0)
            Button(tr("song_row.0.else.0.1.4.label"), systemImage: "square.grid.2x2") {
                engine.enjiOpenAlbum(song.albumId, from: window)
            }
            .disabled(song.albumId <= 0)
            if song.file.isEmpty {
                Button(tr("song_row.0.else.0.1.5.label"), systemImage: "arrow.down.circle") {
                    engine.enjiDownload(source, index, from: window)
                }
                .disabled(song.id <= 0 || song.unavailable)
            }
        }
        Button(tr("song_row.0.else.0.1.6.label"), systemImage: "square.on.square") {
            engine.enjiCopyText(.songName, song.name, from: window)
        }
        .disabled(song.name.isEmpty)
        Button(tr("song_row.0.else.0.1.7.label"), systemImage: "square.on.square") {
            engine.enjiCopyText(.artistName, song.artists, from: window)
        }
        .disabled(song.artists.isEmpty)
        if !song.file.isEmpty {
            Divider()
            if engine.module_enji_netease, !removable {
                Button(tr("song_row.0.if3.0.1.8.label"), systemImage: "link") {
                    engine.enjiBeginMatching(source, index, from: window)
                }
            }
            if song.downloaded {
                Button(tr("song_row.0.if3.0.1.9.label"), systemImage: "trash", role: .destructive) {
                    engine.enjiAskDeleteDownload(song.file, song.name, from: window)
                }
            }
        }
        if removable {
            Divider()
            Button(tr("song_row.0.if2.0.1.9.label"), systemImage: "trash", role: .destructive) {
                engine.enjiRemoveFromPlaylist(index, from: window)
            }
        }
        if let onRemove {
            Divider()
            Button(tr("history_row.0.else.0.1.8.label"), systemImage: "trash", role: .destructive, action: onRemove)
        }
    }
}
