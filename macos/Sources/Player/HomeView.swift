import SwiftUI

struct HomeView: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route
    @State private var width: CGFloat = 1024

    private var signedIn: Bool { engine.module_enji_login == .in }

    private var navigator: Navigator {
        Navigator(engine: engine, window: window, shell: shell, route: route)
    }

    private var recent: [App_Played] {
        var seen = Set<String>()
        var latest: [App_Played] = []
        for played in engine.module_enji_history {
            let song = played.song
            if seen.insert(song.id > 0 ? String(song.id) : song.file).inserted {
                latest.append(played)
                if latest.count == 20 { break }
            }
        }
        return latest
    }

    private var similarSeeds: [Int64] {
        var ids: [Int64] = []
        if engine.module_enji_currentId > 0 {
            ids.append(engine.module_enji_currentId)
        }
        for played in engine.module_enji_history where played.song.id > 0 {
            if !ids.contains(played.song.id) {
                ids.append(played.song.id)
                if ids.count >= 5 { break }
            }
        }
        return ids
    }

    /// Whatever makes the engine's similar songs stale or gone.
    private struct SimilarRequest: Equatable {
        let signedIn: Bool
        let account: Int64
        let netease: Bool
        let seeds: [Int64]
    }

    private var similarRequest: SimilarRequest {
        SimilarRequest(
            signedIn: signedIn,
            account: engine.module_enji_accounts.first(where: \.active)?.uid ?? 0,
            netease: engine.module_enji_netease,
            seeds: similarSeeds
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OkoLayout.sectionGap) {
                Text(verbatim: tr("oko.home"))
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                forYou
                recentSection
                similarSection
                picksSection
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)
            .padding(.bottom, OkoLayout.pageBottom)
            .bernScrollRestoreContent()
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .bernScrollRestore("recommend", axis: .vertical, hasPosition: false)
        .onAppear {
            engine.enjiEnsureOnline(from: window)
            engine.enjiEnsureHistory(from: window)
        }
        // The engine ignores seeds it already has songs for, so coming back reloads nothing.
        .task(id: similarRequest) {
            let request = similarRequest
            guard request.signedIn, request.netease, !request.seeds.isEmpty else { return }
            engine.okoLoadSimilar(request.seeds, from: window)
        }
    }

    private var forYou: some View {
        VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
            ShelfHeader(title: tr("oko.home.forYou"))
            if signedIn {
                if OkoLayout.Grid.featureColumns(for: width) == 2 {
                    VStack(spacing: OkoLayout.gridGutter) {
                        HStack(alignment: .top, spacing: OkoLayout.gridGutter) {
                            DailyCard()
                            RadarCard()
                        }
                        HStack(alignment: .top, spacing: OkoLayout.gridGutter) {
                            FmCard()
                            HeartCard()
                        }
                    }
                } else {
                    HStack(alignment: .top, spacing: OkoLayout.gridGutter) {
                        DailyCard()
                        RadarCard()
                        FmCard()
                        HeartCard()
                    }
                }
            } else {
                SignInPrompt()
            }
        }
    }

    @ViewBuilder private var recentSection: some View {
        let items = recent
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
                ShelfHeader(title: tr("oko.recent"), count: items.count) {
                    navigator.open(.history)
                }
                AdaptiveShelfRow(items: items.map { PlayedItem(played: $0) }, width: width) { item in
                    MediaTile(
                        coverURL: item.played.song.cover.url,
                        title: BernText.text(item.played.song.name),
                        subtitle: BernText.text(item.played.song.artists)
                    ) {
                        engine.enjiPlay(.history, item.played.key, from: window)
                    }
                    .contextMenu {
                        SongMenu(song: item.played.song, source: .history, index: item.played.key, removable: false)
                        Divider()
                        Button(tr("history_row.0.else.0.1.8.label"), systemImage: "trash", role: .destructive) {
                            engine.enjiRemoveHistory(item.played.key, from: window)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder private var similarSection: some View {
        let songs = engine.module_oko_similar
        if signedIn, !songs.isEmpty || engine.module_oko_similarLoading {
            VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
                ShelfHeader(
                    title: tr("oko.home.similar"),
                    note: tr("oko.home.similarNote"),
                    count: songs.isEmpty ? nil : songs.count
                ) {
                    navigator.open(.home, screen: .allSimilar)
                }
                if songs.isEmpty {
                    ProgressView(tr("bern.query.loading"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, OkoLayout.Space.md)
                } else {
                    AdaptiveShelfRow(items: songs.map { TrackItem(song: $0) }, width: width) { item in
                        MediaTile(
                            coverURL: item.song.cover.url,
                            title: BernText.text(item.song.name),
                            subtitle: BernText.text(item.song.artists)
                        ) {
                            engine.enjiPlay(.similar, item.song.index, from: window)
                        }
                        .contextMenu {
                            SongMenu(song: item.song, source: .similar, index: item.song.index, removable: false)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder private var picksSection: some View {
        let picks = engine.module_recommend_picks
        if !picks.isEmpty {
            VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
                ShelfHeader(title: tr("oko.home.picks"), count: picks.count) {
                    navigator.open(.home, screen: .allPicks)
                }
                AdaptiveShelfRow(items: picks.map { PlaylistItem(list: $0) }, width: width) { item in
                    PlaylistTile(list: item.list)
                }
            }
        } else if engine.module_recommend_loading {
            ProgressView(tr("bern.query.loading"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, OkoLayout.Space.lg)
        } else {
            ContentUnavailableView {
                Label(tr("oko.home.empty"), systemImage: "music.note.list")
            } actions: {
                Button(tr("oko.retry")) { engine.recommendRefresh(from: window) }
            }
        }
    }
}

struct PlayedItem: Identifiable {
    let played: App_Played
    var id: Int64 { played.key }
}

struct PlaylistItem: Identifiable {
    let list: App_Playlist
    var id: Int64 { list.id }
}

struct PlaylistTile: View {
    let list: App_Playlist
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route

    var body: some View {
        MediaTile(
            coverURL: list.cover.url,
            title: BernText.text(list.name),
            subtitle: BernText.text(list.detail)
        ) {
            Navigator(engine: engine, window: window, shell: shell, route: route).openPlaylist(list)
        }
        .contextMenu {
            Button(tr("playlist_card.0.0.if0.0.1.0.label"), systemImage: "play.fill") {
                engine.enjiPlayPlaylist(list.id, from: window)
            }
        }
    }
}

/// Full adaptive grid of recommended playlists with a refresh button.
struct AllPicksPage: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @State private var width: CGFloat = 1024

    var body: some View {
        let picks = engine.module_recommend_picks
        ScrollView {
            VStack(alignment: .leading, spacing: OkoLayout.Space.lg) {
                HStack(alignment: .firstTextBaseline, spacing: OkoLayout.Space.sm) {
                    Text(verbatim: tr("oko.home.picks"))
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text(verbatim: BernText.format("oko.count.items", ["n": BernText.arg(Int64(picks.count))]))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button(tr("oko.refreshPicks"), systemImage: "arrow.clockwise") {
                        engine.recommendRefresh(from: window)
                    }
                    .okoGlassButton()
                    .disabled(engine.module_recommend_loading)
                }

                if picks.isEmpty, engine.module_recommend_loading {
                    ProgressView(tr("bern.query.loading"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, OkoLayout.Space.xxl)
                } else {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: OkoLayout.Grid.tileMinWidth, maximum: OkoLayout.Grid.tileMaxWidth), spacing: OkoLayout.gridGutter, alignment: .top)],
                        alignment: .leading,
                        spacing: OkoLayout.Space.lg
                    ) {
                        ForEach(picks, id: \.id) { list in
                            PlaylistTile(list: list)
                        }
                    }
                }
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)
            .padding(.bottom, OkoLayout.pageBottom)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }
}

/// Full native table of songs similar to recently played tracks.
struct AllSimilarPage: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @State private var width: CGFloat = 1024

    var body: some View {
        let songs = engine.module_oko_similar
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            HStack(alignment: .firstTextBaseline, spacing: OkoLayout.Space.sm) {
                Text(verbatim: tr("oko.home.similar"))
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text(verbatim: tr("oko.home.similarNote"))
                    .foregroundStyle(.secondary)
                Spacer()
                if !songs.isEmpty {
                    GlassEffectContainer {
                        HStack(spacing: OkoLayout.Space.sm) {
                            Button(tr("oko.play"), systemImage: "play.fill") {
                                engine.enjiPlay(.similar, 0, from: window)
                            }
                            .buttonStyle(.glassProminent)
                            .tint(.okoFill)
                            Button(tr("playlist_actions.0.1.label"), systemImage: "shuffle") {
                                engine.enjiShuffle(.similar, from: window)
                            }
                            .okoGlassButton()
                        }
                    }
                }
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)

            if songs.isEmpty, engine.module_oko_similarLoading {
                ProgressView(tr("bern.query.loading"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if songs.isEmpty {
                ContentUnavailableView(tr("oko.list.empty"), systemImage: "music.note.list")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                SongTable(songs: songs, source: .similar)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }
}
