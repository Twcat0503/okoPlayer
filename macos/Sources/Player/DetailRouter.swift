import SwiftUI

/// The detail column: what the engine has opened, else the window's screen or page.
struct DetailRouter: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route
    @Environment(App_MainDraft.self) private var main
    @Environment(\.openSettings) private var openSettings

    private var navigator: Navigator {
        Navigator(engine: engine, window: window, shell: shell, route: route)
    }

    var body: some View {
        ZStack {
            if navigator.showsDetail {
                detail
            } else {
                switch navigator.screen {
                case .daily: DailyPage()
                case .downloads: DownloadsPage()
                case .allPicks: AllPicksPage()
                case .allSimilar: AllSimilarPage()
                case .page: page
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(\.bernInSplitDetail, true)
        .navigationTitle(tr("app.0.2.title"))
        .toolbar(removing: .title)
        .toolbar {
            if navigator.canGoBack, !main.now {
                ToolbarItem(placement: .navigation) {
                    Button(tr("oko.back"), systemImage: "chevron.left") { navigator.back() }
                        .keyboardShortcut("[", modifiers: .command)
                        .help(tr("oko.back"))
                }
            }
        }
        .onChange(of: shell.page) { previous, page in
            if page == .settings {
                openSettings()
                // Settings is a window of its own: the page behind it stays.
                shell.page = previous == .settings ? .home : previous
            }
        }
        .onChange(of: navigator.showsDetail) { _, shown in
            if !shown {
                route.forgetShelves()
            }
        }
        #if DEBUG
        .onAppear {
            if OkoSample.enabled, let shelf = OkoSample.shelf.flatMap(PlayerRoute.Shelf.init(rawValue:)) {
                navigator.open(shelf)
            }
        }
        #endif
    }

    @ViewBuilder private var detail: some View {
        switch engine.module_enji_detail {
        case .playlist:
            if let list = engine.module_enji_opened {
                PlaylistView(list: list)
                    .id(list.id)
            }
        case .album:
            if let album = engine.module_enji_album {
                OkoAlbumPage(album: album)
                    .id(album.id)
            }
        case .artist:
            if let artist = engine.module_enji_artist {
                OkoArtistPage(artist: artist)
                    .id(artist.id)
            }
        case .account:
            OkoAccountPage()
        case .user:
            if let user = engine.module_enji_user {
                OkoUserPage(user: user)
                    .id(user.id)
            }
        case .page:
            EmptyView()
        }
    }

    @ViewBuilder private var page: some View {
        switch shell.page {
        case .home, .library, .playing, .settings: HomeView()
        case .charts: OkoChartsPage()
        case .search: OkoSearchPage()
        case .local: OkoLocalPage()
        case .history: OkoHistoryPage()
        }
    }
}
