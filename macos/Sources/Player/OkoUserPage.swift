import SwiftUI

/// Native macOS User profile page matching `OkoAccountPage`.
struct OkoUserPage: View {
    let user: App_User
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route
    @State private var width: CGFloat = 1024

    private var navigator: Navigator {
        Navigator(engine: engine, window: window, shell: shell, route: route)
    }

    var body: some View {
        Group {
            if engine.module_enji_userLoading, user.nickname.isEmpty {
                ProgressView(tr("bern.query.loading"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                switch navigator.shelf {
                case .userSongs:
                    SongShelfScreen(
                        title: tr("user_top_songs_section.0.0.else.0.content"),
                        songs: engine.module_enji_userTopSongs,
                        source: .userTop,
                        scrollKey: shelfScrollKey(engine.module_enji_userScrollKey, .userSongs),
                        width: width
                    )
                case .userCreated:
                    playlists(tr("oko.section.created"), engine.module_enji_userCreatedPlaylists, .userCreated)
                case .userCollected:
                    playlists(tr("oko.section.collected"), engine.module_enji_userSubscribedPlaylists, .userCollected)
                default:
                    overview
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }

    private func playlists(_ title: String, _ lists: [App_Playlist], _ shelf: PlayerRoute.Shelf) -> some View {
        TileShelfScreen(
            title: title,
            count: lists.count,
            scrollKey: shelfScrollKey(engine.module_enji_userScrollKey, shelf),
            width: width
        ) {
            ForEach(lists, id: \.id) { list in
                PushedPlaylistTile(list: list)
            }
        }
    }

    private var overview: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OkoLayout.sectionGap) {
                header
                if !engine.module_enji_userError.isEmpty {
                    Label(BernText.text(engine.module_enji_userError), systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.secondary)
                }
                if engine.module_enji_userLoading {
                    ProgressView(tr("bern.query.loading"))
                        .frame(maxWidth: .infinity)
                }
                if engine.module_enji_userHasTopSongs {
                    VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
                        ShelfHeader(
                            title: tr("user_top_songs_section.0.0.else.0.content"),
                            count: engine.module_enji_userTopSongs.count,
                            seeAllAction: engine.module_enji_userTopSongs.count > 6 ? { navigator.open(.userSongs) } : nil
                        )
                        CompactSongGrid(songs: engine.module_enji_userTopSongs, source: .userTop, width: width)
                    }
                }
                if engine.module_enji_userHasCreatedPlaylists {
                    PlaylistShelf(title: tr("oko.section.created"), lists: engine.module_enji_userCreatedPlaylists, width: width) {
                        navigator.open(.userCreated)
                    }
                }
                if engine.module_enji_userHasSubscribedPlaylists {
                    PlaylistShelf(title: tr("oko.section.collected"), lists: engine.module_enji_userSubscribedPlaylists, width: width) {
                        navigator.open(.userCollected)
                    }
                }
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)
            .padding(.bottom, OkoLayout.pageBottom)
            .bernScrollRestoreContent()
        }
        .bernScrollRestore(engine.module_enji_userScrollKey, axis: .vertical, hasPosition: false)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: OkoLayout.Space.lg) {
            CoverView(url: user.avatar.url, side: OkoLayout.accountAvatar, corner: OkoLayout.accountAvatar / 2)
            VStack(alignment: .leading, spacing: OkoLayout.Space.xs) {
                Text(verbatim: BernText.text(user.nickname))
                    .font(.largeTitle.bold())
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                if !facts.isEmpty {
                    Text(verbatim: facts)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                if !user.signature.isEmpty {
                    Text(verbatim: BernText.text(user.signature))
                        .font(.callout)
                        .lineLimit(3)
                        .help(user.signature)
                }
            }
            Spacer(minLength: 0)
        }
    }

    /// Level, follows, followers, songs listened to and years, as far as they are known.
    private var facts: String {
        var facts: [String] = []
        if engine.module_enji_userLevel > 0 {
            facts.append(BernText.format("user_page.0.0.else.0.1.else.0.1.0.1.if0.0.0.0.content", ["level": BernText.arg(engine.module_enji_userLevel)]))
        }
        for (key, value) in [
            ("user_page.0.0.else.0.1.else.0.1.1.if0.0.0.content", engine.module_enji_userFollows),
            ("user_page.0.0.else.0.1.else.0.1.1.if0.0.1.content", engine.module_enji_userFolloweds),
            ("user_page.0.0.else.0.1.else.0.1.1.if0.0.2.if0.0.content", engine.module_enji_userListenSongs),
            ("user_page.0.0.else.0.1.else.0.1.1.if0.0.3.if0.0.content", engine.module_enji_userYears),
        ] where !value.isEmpty {
            facts.append(BernText.format(key, ["n": BernText.arg(value)]))
        }
        return facts.joined(separator: "・")
    }
}
