import SwiftUI

/// The detail column: what the engine has opened, else the window's screen or page.
struct DetailRouter: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route
    @Environment(App_MainDraft.self) private var main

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
                AppView_album_page(album: album, active: true)
            }
        case .artist:
            if let artist = engine.module_enji_artist {
                AppView_artist_page(artist: artist, active: true)
            }
        case .account:
            AppView_account_page(active: true)
        case .user:
            if let user = engine.module_enji_user {
                AppView_user_page(user: user, active: true)
            }
        case .page:
            EmptyView()
        }
    }

    @ViewBuilder private var page: some View {
        switch shell.page {
        case .home, .library, .playing: HomeView()
        case .charts: AppView_charts_page()
        case .search: AppView_search_page()
        case .local: AppView_local_page()
        case .history: AppView_history_page()
        case .settings: AppView_settings_page()
        }
    }
}
