import SwiftUI

/// Native macOS Search page paired with the window toolbar `.searchable` field.
struct OkoSearchPage: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_SearchDraft.self) private var draft
    @Environment(PlayerRoute.self) private var route
    @State private var width: CGFloat = 1024
    @FocusState private var searchFocused: Bool

    private typealias Segment = PlayerRoute.SearchSegment

    private var showingHome: Bool {
        draft.query.isEmpty || (engine.module_search_searched.isEmpty && !engine.module_search_searching)
    }

    private var segment: Segment {
        if route.searchSegment == .local, !engine.module_search_hasLocalResults { return .all }
        return route.searchSegment
    }

    private var segments: [Segment] {
        Segment.allCases.filter { $0 != .local || engine.module_search_hasLocalResults }
    }

    var body: some View {
        @Bindable var draft = draft
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            if showingHome {
                searchHome
            } else if engine.module_search_netease {
                picker
                results
            } else if engine.module_search_hasLocalResults {
                SongTable(songs: engine.module_search_localResults, source: .localResults, scrollKey: scrollKey("local"))
            } else {
                nothingFound
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .searchable(text: $draft.query, placement: .toolbar, prompt: tr("search_page.0.else.0.0.1.prompt"))
        .searchFocused($searchFocused)
        .onSubmit(of: .search) {
            engine.searchSearch(draft.query, from: window)
        }
        .onAppear {
            #if DEBUG
            // Sample mode has no engine to take the query from.
            if OkoSample.enabled {
                draft.showSample(query: engine.module_search_searched)
            }
            #endif
            engine.searchEnsureHot(from: window)
            engine.enjiEnsureLocal(false, from: window)
            engine.enjiEnsureOnline(from: window)
            prepare()
            // Coming back to results must not pull the keys away from them.
            if showingHome {
                // The toolbar field is not there yet while the page appears.
                DispatchQueue.main.async { searchFocused = true }
            }
        }
        .onChange(of: engine.module_search_searchTick) {
            draft.query = engine.module_search_searched
            prepare()
        }
        .onChange(of: engine.module_search_netease) {
            prepare()
        }
    }

    /// Asks NetEase for what the segment shows. The engine only starts a lookup
    /// that has not run for this search, so asking again costs nothing.
    private func prepare() {
        if route.searchSegmentTick != engine.module_search_searchTick {
            route.searchSegmentTick = engine.module_search_searchTick
            route.searchSegment = .all
        }
        #if DEBUG
        if OkoSample.enabled, let sample = OkoSample.segment.flatMap(Segment.init(rawValue:)) {
            route.searchSegment = sample
        }
        #endif
        guard engine.module_search_netease, !engine.module_search_searched.isEmpty else { return }
        switch segment {
        case .all:
            // Songs last: the engine reports loading and failure for the current kind.
            for kind in [App_SearchKind.albums, .artists, .playlists, .songs] {
                engine.searchSetKind(kind, from: window)
            }
        case .local:
            break
        default:
            if let kind = kind(of: segment) {
                engine.searchSetKind(kind, from: window)
            }
        }
    }

    private func kind(of segment: Segment) -> App_SearchKind? {
        switch segment {
        case .songs: .songs
        case .albums: .albums
        case .artists: .artists
        case .playlists: .playlists
        case .users: .users
        case .all, .local: nil
        }
    }

    private func label(_ segment: Segment) -> String {
        switch segment {
        case .all: tr("oko.search.all")
        case .songs: tr("oko.column.song")
        case .local: tr("search_results.0.arm0.0.0.0.if0.0.0.content")
        default: kind(of: segment)?.bernLabel ?? ""
        }
    }

    /// The engine's key names the current kind, so it is empty until that is the one shown.
    private func scrollKey(_ place: String) -> String {
        guard engine.module_search_searchTick > 0 else { return "" }
        return "search:\(engine.module_search_searchTick):\(place)"
    }

    private var picker: some View {
        Picker(tr("search_kinds.0.if0.0.else.0.0.0.label"), selection: Binding(
            get: { segment },
            set: {
                route.searchSegment = $0
                prepare()
            }
        )) {
            ForEach(segments, id: \.self) { segment in
                Text(verbatim: label(segment)).tag(segment)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
        .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
        .padding(.top, OkoLayout.pageTop)
    }

    private var nothingFound: some View {
        ContentUnavailableView(
            BernText.format("search_body.0.if2.0.1.1.content", ["text": BernText.arg(engine.module_search_searched)]),
            systemImage: "magnifyingglass"
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var loading: some View {
        ProgressView(tr("bern.query.loading"))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var retryButton: some View {
        Button(tr("retry_search.0.else.0.1.0.label")) { engine.searchRetry(from: window) }
    }

    @ViewBuilder private var results: some View {
        switch segment {
        case .all:
            overview
        case .local:
            SongTable(songs: engine.module_search_localResults, source: .localResults, scrollKey: scrollKey("local"))
        default:
            single(segment)
        }
    }

    @ViewBuilder private func single(_ segment: Segment) -> some View {
        let count = switch segment {
        case .songs: engine.module_search_results.count
        case .albums: engine.module_search_albumResults.count
        case .artists: engine.module_search_artistResults.count
        case .playlists: engine.module_search_playlistResults.count
        case .users: engine.module_search_userResults.count
        case .all, .local: 0
        }
        // Loading and failure are the current kind's, which trails the picker by a beat.
        if engine.module_search_kind != kind(of: segment) {
            loading
        } else if engine.module_search_searchFailed {
            ContentUnavailableView {
                Label(tr("oko.search.failed"), systemImage: "exclamationmark.triangle")
            } actions: {
                retryButton
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if count == 0 {
            if engine.module_search_searching {
                loading
            } else {
                nothingFound
            }
        } else if segment == .songs {
            SongTable(songs: engine.module_search_results, source: .search, scrollKey: engine.module_search_resultsScrollKey)
        } else {
            grid(segment)
        }
    }

    private func grid(_ segment: Segment) -> some View {
        let people = segment == .artists || segment == .users
        return ScrollView {
            TileGrid(
                minWidth: people ? OkoLayout.Grid.avatarMinWidth : OkoLayout.Grid.tileMinWidth,
                maxWidth: people ? OkoLayout.Grid.avatarMaxWidth : OkoLayout.Grid.tileMaxWidth
            ) {
                switch segment {
                case .albums:
                    ForEach(engine.module_search_albumResults, id: \.id) { albumTile($0) }
                case .artists:
                    ForEach(engine.module_search_artistResults, id: \.id) { artistTile($0) }
                case .playlists:
                    ForEach(engine.module_search_playlistResults, id: \.id) { PlaylistTile(list: $0) }
                case .users:
                    ForEach(engine.module_search_userResults, id: \.id) { user in
                        MediaTile(coverURL: user.avatar.url, title: BernText.text(user.nickname), circular: true) {
                            engine.enjiOpenUser(user.id, from: window)
                        }
                    }
                case .all, .songs, .local:
                    EmptyView()
                }
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.Space.xs)
            .padding(.bottom, OkoLayout.pageBottom)
            .bernScrollRestoreContent()
        }
        .bernScrollRestore(engine.module_search_resultsScrollKey, axis: .vertical, hasPosition: false)
    }

    private func albumTile(_ album: App_Album) -> some View {
        MediaTile(coverURL: album.cover.url, title: BernText.text(album.name), subtitle: BernText.text(album.detail)) {
            engine.enjiOpenAlbum(album.id, from: window)
        }
    }

    private func artistTile(_ artist: App_Artist) -> some View {
        MediaTile(coverURL: artist.picture.url, title: BernText.text(artist.name), circular: true) {
            engine.enjiOpenArtist(artist.id, from: window)
        }
    }

    private var overview: some View {
        let empty = engine.module_search_results.isEmpty
            && engine.module_search_albumResults.isEmpty
            && engine.module_search_artistResults.isEmpty
            && engine.module_search_playlistResults.isEmpty
            && !engine.module_search_hasLocalResults
        return Group {
            if empty, engine.module_search_searching {
                loading
            } else if empty, !engine.module_search_searchFailed {
                nothingFound
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: OkoLayout.sectionGap) {
                        if engine.module_search_searchFailed {
                            HStack(spacing: OkoLayout.Space.sm) {
                                Label(tr("oko.search.failed"), systemImage: "exclamationmark.triangle")
                                    .foregroundStyle(.secondary)
                                retryButton
                            }
                        } else if engine.module_search_searching {
                            ProgressView(tr("bern.query.loading"))
                                .frame(maxWidth: .infinity)
                        }
                        shelves
                    }
                    .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
                    .padding(.top, OkoLayout.Space.xs)
                    .padding(.bottom, OkoLayout.pageBottom)
                    .bernScrollRestoreContent()
                }
                .bernScrollRestore(scrollKey("all"), axis: .vertical, hasPosition: false)
            }
        }
    }

    @ViewBuilder private var shelves: some View {
        let columns = OkoLayout.Grid.shelfColumns(for: width)
        if !engine.module_search_results.isEmpty {
            shelf(.songs, count: engine.module_search_results.count, shown: 6) {
                CompactSongGrid(songs: engine.module_search_results, source: .search, width: width)
            }
        }
        if !engine.module_search_artistResults.isEmpty {
            shelf(.artists, count: engine.module_search_artistResults.count, shown: columns) {
                AdaptiveShelfRow(items: engine.module_search_artistResults.map { ArtistItem(artist: $0) }, width: width) { item in
                    artistTile(item.artist)
                }
            }
        }
        if !engine.module_search_albumResults.isEmpty {
            shelf(.albums, count: engine.module_search_albumResults.count, shown: columns) {
                AdaptiveShelfRow(items: engine.module_search_albumResults.map { AlbumItem(album: $0) }, width: width) { item in
                    albumTile(item.album)
                }
            }
        }
        if !engine.module_search_playlistResults.isEmpty {
            shelf(.playlists, count: engine.module_search_playlistResults.count, shown: columns) {
                AdaptiveShelfRow(items: engine.module_search_playlistResults.map { PlaylistItem(list: $0) }, width: width) { item in
                    PlaylistTile(list: item.list)
                }
            }
        }
        if engine.module_search_hasLocalResults {
            shelf(.local, count: engine.module_search_localResults.count, shown: 6) {
                CompactSongGrid(songs: engine.module_search_localResults, source: .localResults, width: width)
            }
        }
    }

    private func shelf<Content: View>(_ segment: Segment, count: Int, shown: Int, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
            ShelfHeader(
                title: label(segment),
                count: count,
                seeAllAction: count > shown ? {
                    route.searchSegment = segment
                    prepare()
                } : nil
            )
            content()
        }
    }

    private var searchHome: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OkoLayout.sectionGap) {
                Text(verbatim: tr("search_page.0.else.0.0.0.content"))
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)

                if engine.module_search_hasRecent {
                    VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
                        HStack {
                            Text(verbatim: tr("search_home.0.else.0.0.0.if0.0.0.0.content"))
                                .font(.title2.bold())
                            Spacer()
                            IconButton(title: tr("search_home.0.else.0.0.0.if0.0.0.2.label"), systemImage: "trash") {
                                engine.searchClearRecent(from: window)
                            }
                        }
                        BernFlow(gap: OkoLayout.Space.xs) {
                            ForEach(engine.module_search_recent, id: \.key) { item in
                                Button(BernText.text(item.word)) {
                                    draft.query = item.word
                                    engine.searchSearch(item.word, from: window)
                                }
                                .okoGlassButton()
                            }
                        }
                    }
                }

                if engine.module_search_netease, engine.module_enji_hotSearch, engine.module_search_hasHot {
                    VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
                        Text(verbatim: tr("search_home.0.else.0.0.1.if0.0.0.content"))
                            .font(.title2.bold())
                        let cols = OkoLayout.Grid.songColumns(for: width)
                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: OkoLayout.gridGutter, alignment: .leading), count: cols),
                            alignment: .leading,
                            spacing: OkoLayout.Space.xs
                        ) {
                            ForEach(engine.module_search_hot, id: \.key) { word in
                                Button {
                                    draft.query = word.word
                                    engine.searchSearch(word.word, from: window)
                                } label: {
                                    HStack(spacing: OkoLayout.Space.sm) {
                                        Text(verbatim: "\(word.rank)")
                                            .font(.headline)
                                            .monospacedDigit()
                                            .foregroundStyle(word.top ? Color.okoAccent : .secondary)
                                            .frame(width: 24, alignment: .trailing)
                                        VStack(alignment: .leading, spacing: OkoLayout.Space.xxxs) {
                                            Text(verbatim: BernText.text(word.word))
                                                .fontWeight(word.top ? .semibold : .regular)
                                                .lineLimit(1)
                                            if !word.note.isEmpty {
                                                Text(verbatim: BernText.text(word.note))
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                                    .lineLimit(1)
                                            }
                                        }
                                        Spacer(minLength: 0)
                                    }
                                    .padding(.horizontal, OkoLayout.Space.xs)
                                    .padding(.vertical, OkoLayout.Space.xs)
                                    .contentShape(.rect)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)
            .padding(.bottom, OkoLayout.pageBottom)
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("search:home", axis: .vertical, hasPosition: false)
    }
}

private struct ArtistItem: Identifiable {
    let artist: App_Artist
    var id: Int64 { artist.id }
}
