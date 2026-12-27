import SwiftUI

/// Unified layout, spacing, corner radius, breakpoint, and grid tokens
/// synthesized from Apple HIG macOS (Liquid Glass), Material 3 canonical layouts,
/// Fluent 2 (4pt base grid), IBM Carbon (2–64pt scale), Atlassian spacing tokens,
/// and Ant Design's 24-column proportional grid.
enum OkoLayout {
    /// Strict 4pt base spacing scale with 2pt micro-step.
    enum Space {
        static let xxxs: CGFloat = 2
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        static let xxxl: CGFloat = 48
        static let huge: CGFloat = 64
    }

    /// Continuous corner radii on the 4pt/2pt scale.
    enum Radius {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 6
        static let md: CGFloat = 8
        static let lg: CGFloat = 12
        static let xl: CGFloat = 16
    }

    /// Detail-pane adaptive width breakpoints (Material 3 canonical layouts).
    enum Breakpoint {
        case compact    // < 640pt
        case medium     // 640..<920pt
        case expanded   // >= 920pt

        static func of(width: CGFloat) -> Breakpoint {
            if width < 640 { return .compact }
            if width < 920 { return .medium }
            return .expanded
        }
    }

    /// Ant Design 24-column proportional grid mapping.
    enum Grid {
        /// 4 columns (6 cols each) on medium/expanded, 2×2 (12 cols each) on compact.
        static func featureColumns(for width: CGFloat) -> Int {
            switch Breakpoint.of(width: width) {
            case .compact: 2
            case .medium, .expanded: 4
            }
        }

        /// Single-row shelf item counts: 6 (4 cols), 4 (6 cols), 3 (8 cols).
        static func shelfColumns(for width: CGFloat) -> Int {
            switch Breakpoint.of(width: width) {
            case .compact: 3
            case .medium: 4
            case .expanded: 6
            }
        }

        /// Compact song grid columns: 2 (12 cols) on medium/expanded, 1 (24 cols) on compact.
        static func songColumns(for width: CGFloat) -> Int {
            switch Breakpoint.of(width: width) {
            case .compact: 1
            case .medium, .expanded: 2
            }
        }

        static let tileMinWidth: CGFloat = 152
        static let tileMaxWidth: CGFloat = 208
        static let avatarMinWidth: CGFloat = 128
        static let avatarMaxWidth: CGFloat = 168
    }

    // Semantic layout constants
    static let pageHorizontal: CGFloat = Space.xl       // 24pt
    static let pageHorizontalCompact: CGFloat = Space.md // 16pt
    static let pageTop: CGFloat = Space.xs              // 8pt
    /// Below the last thing on a page. The bar's own room is the safe area `PlayerRoot` insets, never padding.
    static let pageBottom: CGFloat = Space.sm           // 12pt
    /// Lifts what floats over the window, such as toasts, clear of the player bar.
    static let playerBarClearance: CGFloat = 96
    static let sectionGap: CGFloat = Space.xl           // 24pt
    static let sectionHeaderGap: CGFloat = Space.sm     // 12pt
    static let gridGutter: CGFloat = Space.md           // 16pt
    static let heroCover: CGFloat = 152
    static let accountAvatar: CGFloat = 120
    static let dialogPadding: CGFloat = Space.xl        // 24pt
    static let sidebarMin: CGFloat = 220
    static let sidebarIdeal: CGFloat = 224
    static let sidebarMax: CGFloat = 288
    static let settingsWidth: CGFloat = 640
    static let settingsHeight: CGFloat = 520

    static func horizontalMargin(for width: CGFloat) -> CGFloat {
        Breakpoint.of(width: width) == .compact ? pageHorizontalCompact : pageHorizontal
    }
}

/// Section header with optional secondary note and trailing "Show All N ›" button.
struct ShelfHeader: View {
    let title: String
    var note: String = ""
    var count: Int? = nil
    var seeAllAction: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: OkoLayout.Space.sm) {
            Text(verbatim: title)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            if !note.isEmpty {
                Text(verbatim: note)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: OkoLayout.Space.xs)
            if let seeAllAction {
                Button(action: seeAllAction) {
                    HStack(spacing: OkoLayout.Space.xxs) {
                        if let count {
                            Text(verbatim: BernText.format("oko.seeAll", ["n": BernText.arg(Int64(count))]))
                        } else {
                            Text(verbatim: tr("oko.seeAll.plain"))
                        }
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                    }
                }
                .buttonStyle(.borderless)
                .foregroundStyle(Color.okoAccent)
            }
        }
    }
}

/// Renders a single adaptive row of items without using GeometryReader inside a ScrollView.
struct AdaptiveShelfRow<Item: Identifiable, Content: View>: View {
    let items: [Item]
    let width: CGFloat
    @ViewBuilder var content: (Item) -> Content

    var body: some View {
        let count = OkoLayout.Grid.shelfColumns(for: width)
        let shown = Array(items.prefix(count))
        HStack(alignment: .top, spacing: OkoLayout.gridGutter) {
            ForEach(shown) { item in
                content(item)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if shown.count < count {
                ForEach(0..<(count - shown.count), id: \.self) { _ in
                    Color.clear
                        .frame(maxWidth: .infinity, maxHeight: 1)
                }
            }
        }
    }
}

/// Square or circular artwork tile with 1-line title and optional caption subtitle.
struct MediaTile: View {
    let coverURL: String
    let title: String
    var subtitle: String = ""
    var circular: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: circular ? .center : .leading, spacing: OkoLayout.Space.xxxs) {
                GeometryReader { geo in
                    CoverView(
                        url: coverURL,
                        side: geo.size.width,
                        corner: circular ? geo.size.width / 2 : OkoLayout.Radius.md
                    )
                }
                .aspectRatio(1, contentMode: .fit)
                .padding(.bottom, OkoLayout.Space.xxs)

                Text(verbatim: title)
                    .font(.callout)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .multilineTextAlignment(circular ? .center : .leading)

                if !subtitle.isEmpty {
                    Text(verbatim: subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .multilineTextAlignment(circular ? .center : .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: circular ? .center : .leading)
            .contentShape(.rect)
        }
        .buttonStyle(TileButtonStyle())
    }
}

/// Artwork tiles and cards: a highlight around them under the pointer, dimmed while pressed.
struct TileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Tile(configuration: configuration)
    }

    private struct Tile: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var isEnabled
        @State private var hovered = false

        var body: some View {
            configuration.label
                .opacity(!isEnabled ? 0.5 : configuration.isPressed ? 0.75 : 1)
                .background {
                    RoundedRectangle(cornerRadius: OkoLayout.Radius.xl, style: .continuous)
                        .fill(.fill.tertiary)
                        .padding(-OkoLayout.Space.xs)
                        .opacity(hovered && isEnabled ? 1 : 0)
                }
                .onHover { hovered = $0 }
        }
    }
}

extension View {
    /// Neutral translucent Liquid Glass button without inheriting the window's accent tint.
    func okoGlassButton() -> some View {
        buttonStyle(.glass).tint(nil as Color?)
    }
}

/// Compact 2-column × 3-row song grid (or 1-column × 6-row on compact width).
struct CompactSongGrid: View {
    let songs: [App_Song]
    let source: App_Source
    let width: CGFloat
    var maxRowsPerColumn: Int = 3

    var body: some View {
        let cols = OkoLayout.Grid.songColumns(for: width)
        let rowsPerCol = cols == 1 ? maxRowsPerColumn * 2 : maxRowsPerColumn
        let visible = Array(songs.prefix(cols * rowsPerCol))

        HStack(alignment: .top, spacing: OkoLayout.Space.xl) {
            ForEach(0..<cols, id: \.self) { col in
                let start = col * rowsPerCol
                let end = min(start + rowsPerCol, visible.count)
                if start < end {
                    let slice = Array(visible[start..<end])
                    VStack(spacing: 0) {
                        ForEach(Array(slice.enumerated()), id: \.element.index) { offset, song in
                            CompactSongRow(song: song, source: source)
                            if offset < slice.count - 1 {
                                Divider()
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                }
            }
        }
    }
}

private struct CompactSongRow: View {
    let song: App_Song
    let source: App_Source
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let current = song.id != 0 && song.id == engine.module_enji_currentId
        let dimmed = song.unavailable && song.file.isEmpty
        return HStack(spacing: OkoLayout.Space.sm) {
            Button {
                engine.enjiPlay(source, song.index, from: window)
            } label: {
                HStack(spacing: OkoLayout.Space.sm) {
                    CoverView(url: song.cover.url, side: 36, corner: OkoLayout.Radius.sm)
                    VStack(alignment: .leading, spacing: OkoLayout.Space.xxxs) {
                        Text(verbatim: BernText.text(song.name))
                            .font(.callout.weight(current ? .semibold : .regular))
                            .foregroundStyle(current ? Color.okoAccent : .primary)
                            .lineLimit(1)
                        let meta = song.album.isEmpty
                            ? BernText.text(song.artists)
                            : "\(BernText.text(song.artists))・\(BernText.text(song.album))"
                        Text(verbatim: meta)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: OkoLayout.Space.xs)
                    if current {
                        Image(systemName: "speaker.wave.2.fill")
                            .symbolEffect(.variableColor.iterative, options: .repeating,
                                          isActive: engine.module_enji_playing && !reduceMotion)
                            .font(.caption)
                            .foregroundStyle(Color.okoAccent)
                            .accessibilityLabel(tr("oko.playingNow"))
                    }
                    Text(verbatim: song.duration)
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(dimmed)

            Menu {
                SongMenu(song: song, source: source, index: song.index, removable: false)
            } label: {
                Label(tr("playlist_actions.0.6.if0.0.label"), systemImage: "ellipsis")
                    .labelStyle(.iconOnly)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(width: 24, height: 24)
                    .contentShape(.rect)
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
        }
        .opacity(dimmed ? 0.4 : 1)
        .padding(.vertical, OkoLayout.Space.xxs)
        .contextMenu {
            SongMenu(song: song, source: source, index: song.index, removable: false)
        }
    }
}
