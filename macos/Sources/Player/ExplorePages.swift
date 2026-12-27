import SwiftUI

/// Adaptive grid of tiles, for a full list of albums, playlists or people.
struct TileGrid<Content: View>: View {
    var minWidth = OkoLayout.Grid.tileMinWidth
    var maxWidth = OkoLayout.Grid.tileMaxWidth
    @ViewBuilder var content: Content

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: minWidth, maximum: maxWidth), spacing: OkoLayout.gridGutter, alignment: .top)],
            alignment: .leading,
            spacing: OkoLayout.Space.lg
        ) {
            content
        }
    }
}

/// Large title and count of a shelf opened as its own screen.
struct ShelfScreenHeader<Accessory: View>: View {
    let title: String
    let count: String
    @ViewBuilder var accessory: Accessory

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: OkoLayout.Space.sm) {
            Text(verbatim: title)
                .font(.largeTitle.bold())
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
            Text(verbatim: count)
                .font(.callout)
                .foregroundStyle(.secondary)
            Spacer(minLength: OkoLayout.Space.xs)
            accessory
        }
    }
}

/// Every song of a shelf.
struct SongShelfScreen<Accessory: View>: View {
    let title: String
    let songs: [App_Song]
    let source: App_Source
    let scrollKey: String
    let width: CGFloat
    @ViewBuilder var accessory: Accessory

    var body: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            ShelfScreenHeader(title: title, count: BernText.format("oko.floating.queueCount", ["count": BernText.arg(Int64(songs.count))])) {
                accessory
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)
            SongTable(songs: songs, source: source, scrollKey: scrollKey)
        }
    }
}

extension SongShelfScreen where Accessory == EmptyView {
    init(title: String, songs: [App_Song], source: App_Source, scrollKey: String, width: CGFloat) {
        self.init(title: title, songs: songs, source: source, scrollKey: scrollKey, width: width) { EmptyView() }
    }
}

/// Every album or playlist of a shelf.
struct TileShelfScreen<Content: View>: View {
    let title: String
    let count: Int
    let scrollKey: String
    let width: CGFloat
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
                ShelfScreenHeader(title: title, count: BernText.format("oko.count.items", ["n": BernText.arg(Int64(count))])) {
                    EmptyView()
                }
                TileGrid { content }
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)
            .padding(.bottom, OkoLayout.pageBottom)
            .bernScrollRestoreContent()
        }
        .bernScrollRestore(scrollKey, axis: .vertical, hasPosition: false)
    }
}

/// A playlist opened on top of the detail showing it, so Back returns there.
struct PushedPlaylistTile: View {
    let list: App_Playlist
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        MediaTile(coverURL: list.cover.url, title: BernText.text(list.name), subtitle: BernText.text(list.detail)) {
            engine.enjiShowPlaylist(list, from: window)
        }
    }
}

/// One shelf of a person's playlists on their own or another's page.
struct PlaylistShelf: View {
    let title: String
    let lists: [App_Playlist]
    let width: CGFloat
    let showAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
            ShelfHeader(
                title: title,
                count: lists.count,
                seeAllAction: lists.count > OkoLayout.Grid.shelfColumns(for: width) ? showAll : nil
            )
            AdaptiveShelfRow(items: lists.map { PlaylistItem(list: $0) }, width: width) { item in
                PushedPlaylistTile(list: item.list)
            }
        }
    }
}

/// Keeps a sub-screen's offset apart from the page it came from.
func shelfScrollKey(_ page: String, _ shelf: PlayerRoute.Shelf) -> String {
    page.isEmpty ? "" : "\(page):\(shelf.rawValue)"
}
