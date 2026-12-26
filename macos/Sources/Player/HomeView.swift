import SwiftUI

struct HomeView: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text(verbatim: tr("oko.home"))
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                forYou
                RecentShelf()
                picks
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
        }
        .bernScrollRestoreContent()
        .bernScrollRestore("recommend", axis: .vertical, hasPosition: false)
        .onAppear {
            engine.enjiEnsureOnline(from: window)
            engine.enjiEnsureHistory(from: window)
        }
    }

    private var forYou: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: tr("oko.home.forYou"))
            if signedIn {
                HStack(alignment: .top, spacing: 16) {
                    DailyCard()
                    FmCard()
                    HeartCard()
                    if let first = engine.module_recommend_picks.first {
                        PickCard(list: first)
                    } else {
                        Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                    }
                }
            } else {
                SignInPrompt()
            }
        }
    }

    private var signedIn: Bool { engine.module_enji_login == .in }

    @ViewBuilder private var picks: some View {
        // Signed in, the first pick is one of the cards above.
        let rest = engine.module_recommend_picks.dropFirst(signedIn ? 1 : 0)
        if !rest.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(title: tr("oko.home.picks"))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150, maximum: 220), spacing: 16, alignment: .top)], alignment: .leading, spacing: 20) {
                    ForEach(rest, id: \.id) { list in
                        PlaylistTile(list: list)
                    }
                }
            }
        } else if engine.module_recommend_loading {
            ProgressView(tr("bern.query.loading"))
                .frame(maxWidth: .infinity)
        } else if engine.module_recommend_picks.isEmpty {
            ContentUnavailableView {
                Label(tr("oko.home.empty"), systemImage: "music.note.list")
            } actions: {
                Button(tr("oko.retry")) { engine.recommendRefresh(from: window) }
            }
        }
    }
}

struct SectionTitle: View {
    let title: String
    var action: (() -> Void)?

    var body: some View {
        if let action {
            Button(action: action) {
                HStack(spacing: 4) {
                    Text(verbatim: title).font(.title2.bold())
                    Image(systemName: "chevron.right")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)
        } else {
            Text(verbatim: title)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
        }
    }
}

/// The latest plays, each song once.
private struct RecentShelf: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route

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

    var body: some View {
        let songs = recent
        if !songs.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(title: tr("oko.recent")) {
                    Navigator(engine: engine, window: window, shell: shell, route: route).open(.history)
                }
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: 16) {
                        ForEach(songs, id: \.key) { played in
                            tile(played)
                        }
                    }
                }
                .scrollIndicators(.never)
                .frame(height: 196)
            }
        }
    }

    private func tile(_ played: App_Played) -> some View {
        // The history source counts by the entry's key.
        Button {
            engine.enjiPlay(.history, played.key, from: window)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                CoverView(url: played.song.cover.url, side: 154, corner: 10)
                Text(verbatim: BernText.text(played.song.name)).lineLimit(1)
                Text(verbatim: BernText.text(played.song.artists))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(width: 154, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .contextMenu {
            SongMenu(song: played.song, source: .history, index: played.key, removable: false)
            Divider()
            Button(tr("history_row.0.else.0.1.8.label"), systemImage: "trash", role: .destructive) {
                engine.enjiRemoveHistory(played.key, from: window)
            }
        }
    }
}

struct PlaylistTile: View {
    let list: App_Playlist
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route

    var body: some View {
        Button {
            Navigator(engine: engine, window: window, shell: shell, route: route).openPlaylist(list)
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                CoverView(url: list.cover.url, corner: 10)
                Text(verbatim: BernText.text(list.name)).lineLimit(2)
                Text(verbatim: BernText.text(list.detail))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(tr("playlist_card.0.0.if0.0.1.0.label"), systemImage: "play.fill") {
                engine.enjiPlayPlaylist(list.id, from: window)
            }
        }
    }
}
