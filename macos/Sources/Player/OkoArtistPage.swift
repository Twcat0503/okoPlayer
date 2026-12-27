import SwiftUI

/// Native macOS Artist page matching `1-home-all-search-artist.png`.
struct OkoArtistPage: View {
    let artist: App_Artist
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route
    @State private var width: CGFloat = 1024
    @State private var describing = false

    private var navigator: Navigator {
        Navigator(engine: engine, window: window, shell: shell, route: route)
    }

    private var loading: Bool {
        engine.module_enji_artistLoading && artist.name.isEmpty && engine.module_enji_artistSongs.isEmpty
    }

    var body: some View {
        Group {
            if loading {
                ProgressView(tr("bern.query.loading"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                switch navigator.shelf {
                case .artistSongs:
                    SongShelfScreen(
                        title: tr("oko.artist.topSongs"),
                        songs: engine.module_enji_artistSongs,
                        source: .artist,
                        scrollKey: shelfScrollKey(engine.module_enji_artistScrollKey, .artistSongs),
                        width: width
                    )
                case .artistAlbums:
                    TileShelfScreen(
                        title: tr("oko.artist.albums"),
                        count: engine.module_enji_artistAlbums.count,
                        scrollKey: shelfScrollKey(engine.module_enji_artistScrollKey, .artistAlbums),
                        width: width
                    ) {
                        ForEach(engine.module_enji_artistAlbums, id: \.id) { album in
                            tile(album)
                        }
                    }
                default:
                    overview
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }

    private var overview: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OkoLayout.sectionGap) {
                header
                if !engine.module_enji_artistSongs.isEmpty {
                    VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
                        ShelfHeader(
                            title: tr("oko.artist.topSongs"),
                            count: engine.module_enji_artistSongs.count,
                            seeAllAction: engine.module_enji_artistSongs.count > 6 ? { navigator.open(.artistSongs) } : nil
                        )
                        CompactSongGrid(songs: engine.module_enji_artistSongs, source: .artist, width: width)
                    }
                }
                if !engine.module_enji_artistAlbums.isEmpty {
                    VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
                        ShelfHeader(
                            title: tr("oko.artist.albums"),
                            count: engine.module_enji_artistAlbums.count,
                            seeAllAction: engine.module_enji_artistAlbums.count > OkoLayout.Grid.shelfColumns(for: width)
                                ? { navigator.open(.artistAlbums) } : nil
                        )
                        AdaptiveShelfRow(items: engine.module_enji_artistAlbums.map { AlbumItem(album: $0) }, width: width) { item in
                            tile(item.album)
                        }
                    }
                }
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)
            .padding(.bottom, OkoLayout.pageBottom)
            .bernScrollRestoreContent()
        }
        .bernScrollRestore(engine.module_enji_artistScrollKey, axis: .vertical, hasPosition: false)
    }

    private func tile(_ album: App_Album) -> some View {
        MediaTile(coverURL: album.cover.url, title: BernText.text(album.name), subtitle: BernText.text(album.detail)) {
            engine.enjiOpenAlbum(album.id, from: window)
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: OkoLayout.Space.lg) {
            CoverView(url: artist.picture.url, side: OkoLayout.heroCover, corner: OkoLayout.heroCover / 2)
                .shadow(color: .black.opacity(0.16), radius: 12, y: 6)
            VStack(alignment: .leading, spacing: OkoLayout.Space.xs) {
                Text(verbatim: BernText.text(artist.name))
                    .font(.largeTitle.bold())
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                if !artist.detail.isEmpty {
                    Text(verbatim: BernText.text(artist.detail))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                if !engine.module_enji_artistDescription.isEmpty {
                    description
                }
                GlassEffectContainer {
                    HStack(spacing: OkoLayout.Space.sm) {
                        Button(tr("oko.play"), systemImage: "play.fill") {
                            engine.enjiPlay(.artist, 0, from: window)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(.okoFill)
                        Button(tr("playlist_actions.0.1.label"), systemImage: "shuffle") {
                            engine.enjiShuffle(.artist, from: window)
                        }
                        .okoGlassButton()
                    }
                    .controlSize(.large)
                    .disabled(engine.module_enji_artistLoading || engine.module_enji_artistSongs.isEmpty)
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var description: some View {
        let text = BernText.text(engine.module_enji_artistDescription)
        return HStack(alignment: .lastTextBaseline, spacing: OkoLayout.Space.xs) {
            Text(verbatim: text)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            // Short texts fit the two lines and need no way to see the rest.
            if text.count > 60 || text.contains("\n") {
                Button(tr("playlist_actions.0.6.if0.0.label")) { describing = true }
                    .buttonStyle(.borderless)
                    .font(.callout)
                    .foregroundStyle(Color.okoAccent)
                    .popover(isPresented: $describing, arrowEdge: .bottom) {
                        ScrollView {
                            Text(verbatim: text)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(OkoLayout.Space.md)
                        }
                        .frame(width: 400, height: 280)
                    }
            }
        }
        .frame(maxWidth: 640, alignment: .leading)
    }
}

struct AlbumItem: Identifiable {
    let album: App_Album
    var id: Int64 { album.id }
}
