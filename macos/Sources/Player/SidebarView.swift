import SwiftUI

private enum SidebarItem: Hashable {
    case search, home, charts, history, downloads, local
    case playlist(Int64)
    case album(Int64)
}

struct SidebarView: View {
    static let collectedExpandedKey = "oko.sidebar.collectedExpanded"

    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route

    private var navigator: Navigator {
        Navigator(engine: engine, window: window, shell: shell, route: route)
    }

    @Environment(\.openSettings) private var openSettings
    @AppStorage(SidebarView.collectedExpandedKey) private var collectedExpanded = true

    var body: some View {
        // The list ends where the account row starts, so that no row shows through it.
        VStack(spacing: 0) {
            List(selection: Binding(get: { selection }, set: { if let item = $0 { select(item) } })) {
                Section {
                    if engine.module_modules_search {
                        row(tr("desktop_shell.0.0.1.Pages.2.if0.0.label"), "magnifyingglass", .search)
                    }
                    if engine.module_modules_recommend, engine.module_recommend_available {
                        row(tr("oko.home"), "house", .home)
                    }
                    if engine.module_modules_charts, engine.module_charts_available {
                        row(tr("desktop_shell.0.0.1.Pages.1.if0.0.if0.0.label"), "chart.bar", .charts)
                    }
                    if engine.module_enji_netease {
                        fmRow
                    }
                }
                Section(tr("oko.section.library")) {
                    if engine.module_enji_netease, let liked = engine.module_enji_likedList {
                        row(tr("oko.liked"), "heart", .playlist(liked.id))
                            .contextMenu { playButton(liked.id) }
                    }
                    row(tr("oko.recent"), "clock", .history)
                    row(tr("oko.downloads"), "arrow.down.to.line", .downloads)
                    row(tr("desktop_shell.0.0.2.label"), "folder", .local)
                }
                if engine.module_enji_netease, engine.module_enji_login == .in {
                    Section {
                        ForEach(engine.module_enji_created, id: \.id) { list in
                            playlistRow(list)
                        }
                    } header: {
                        HStack {
                            Text(verbatim: tr("oko.section.created"))
                            Spacer()
                            IconButton(title: tr("library_page.0.0.1.2.if0.0.label"), systemImage: "plus", size: 11) {
                                engine.enjiBeginNaming(from: window)
                            }
                            // In line with the account menu below.
                            .padding(.trailing, OkoLayout.Space.xs)
                        }
                        .contextMenu { newPlaylistButton }
                    }
                    if engine.module_enji_hasCollected {
                        Section(isExpanded: $collectedExpanded) {
                            ForEach(engine.module_enji_collected, id: \.id) { list in
                                playlistRow(list)
                            }
                        } header: {
                            Text(verbatim: tr("oko.section.collected"))
                        }
                    }
                    if engine.module_enji_hasCollectedAlbums {
                        Section(tr("oko.section.albums")) {
                            ForEach(engine.module_enji_collectedAlbums, id: \.id) { album in
                                coverRow(album.name, album.cover.url)
                                    .tag(SidebarItem.album(album.id))
                            }
                        }
                    }
                }
            }
            .listStyle(.sidebar)
            .tint(.okoAccent)
            Divider()
            if engine.module_enji_netease {
                AccountRow()
            } else {
                HStack {
                    Spacer()
                    IconButton(title: tr("desktop_shell.0.0.5.label"), systemImage: "gearshape") { openSettings() }
                }
                .padding(OkoLayout.Space.sm)
            }
        }
        .onAppear { engine.enjiEnsurePlaylists(from: window) }
    }

    /// What the engine shows right now, so that going back moves the highlight too.
    private var selection: SidebarItem? {
        if navigator.showsDetail {
            switch engine.module_enji_detail {
            case .playlist: return engine.module_enji_opened.map { .playlist($0.id) }
            case .album: return engine.module_enji_album.map { .album($0.id) }
            case .artist, .account, .user, .page: return nil
            }
        }
        switch navigator.screen {
        case .daily, .allPicks, .allSimilar: return .home
        case .downloads: return .downloads
        case .page: break
        }
        switch shell.page {
        case .search: return .search
        case .home: return .home
        case .charts: return .charts
        case .history: return .history
        case .local: return .local
        case .library, .settings, .playing: return nil
        }
    }

    private func select(_ item: SidebarItem) {
        switch item {
        case .search: navigator.open(.search)
        case .home: navigator.open(.home)
        case .charts: navigator.open(.charts)
        case .history: navigator.open(.history)
        case .downloads: navigator.open(.local, screen: .downloads)
        case .local: navigator.open(.local)
        case .playlist(let id):
            let lists = [engine.module_enji_likedList].compactMap { $0 } + engine.module_enji_created + engine.module_enji_collected
            if let list = lists.first(where: { $0.id == id }) {
                navigator.openPlaylist(list)
            }
        case .album(let id):
            if navigator.showsDetail {
                engine.enjiClosePlaylist(from: window)
            }
            engine.enjiOpenAlbum(id, from: window)
        }
    }

    private func row(_ title: String, _ symbol: String, _ item: SidebarItem) -> some View {
        Label(title, systemImage: symbol)
            .listItemTint(.okoAccent)
            .tag(item)
    }

    /// Personal FM starts playing instead of opening a page, so it is a button, not a selection.
    private var fmRow: some View {
        Button {
            engine.enjiPlayFm(from: window)
        } label: {
            HStack {
                Label {
                    Text(verbatim: tr("oko.fm"))
                } icon: {
                    Image(systemName: "dot.radiowaves.left.and.right").foregroundStyle(Color.okoAccent)
                }
                Spacer()
                if engine.module_enji_fm {
                    Image(systemName: "speaker.wave.2.fill")
                        .foregroundStyle(Color.okoAccent)
                        .accessibilityLabel(tr("oko.playingNow"))
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .selectionDisabled()
    }

    private func coverRow(_ name: String, _ url: String) -> some View {
        HStack(spacing: OkoLayout.Space.xs) {
            CoverView(url: url, side: 20, corner: OkoLayout.Radius.xs)
            Text(verbatim: BernText.text(name)).lineLimit(1)
        }
    }

    private func playlistRow(_ list: App_Playlist) -> some View {
        coverRow(list.name, list.cover.url)
            .tag(SidebarItem.playlist(list.id))
            .contextMenu {
                playButton(list.id)
                if list.owned {
                    newPlaylistButton
                    Divider()
                    Button(tr("playlist_card.0.0.if0.0.1.2.label"), systemImage: "trash", role: .destructive) {
                        engine.enjiAskDeletePlaylist(list.id, from: window)
                    }
                }
            }
    }

    private func playButton(_ id: Int64) -> some View {
        Button(tr("playlist_card.0.0.if0.0.1.0.label"), systemImage: "play.fill") {
            engine.enjiPlayPlaylist(id, from: window)
        }
    }

    private var newPlaylistButton: some View {
        Button(tr("library_page.0.0.1.2.if0.0.label"), systemImage: "plus") {
            engine.enjiBeginNaming(from: window)
        }
    }
}

private struct AccountRow: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(PlayerRoute.self) private var route
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        HStack(spacing: OkoLayout.Space.xs) {
            if engine.module_enji_login == .in {
                Button(action: openAccount) {
                    HStack(spacing: OkoLayout.Space.xs) {
                        CoverView(url: engine.module_enji_avatar.url, side: 28, corner: 14)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(verbatim: engine.module_enji_nickname).font(.callout.weight(.semibold))
                            Text(verbatim: tr("oko.service")).font(.caption).foregroundStyle(.secondary)
                        }
                        .lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .help(tr("oko.account.page"))
                Menu {
                    Button(tr("oko.account.page"), systemImage: "person.crop.circle", action: openAccount)
                    settingsButton
                    Divider()
                    Button(tr("account.0.if0.0.1.label"), systemImage: "rectangle.portrait.and.arrow.right") {
                        engine.enjiSignOut(from: window)
                    }
                } label: {
                    Label(tr("oko.account.menu"), systemImage: "ellipsis")
                        .labelStyle(.iconOnly)
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .menuIndicator(.hidden)
                .fixedSize()
                .help(tr("oko.account.menu"))
            } else {
                Button {
                    engine.enjiSignIn(from: window)
                } label: {
                    Label(tr("account.0.else.0.label"), systemImage: "person.crop.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassProminent)
                .tint(.okoFill)
                settingsButton.labelStyle(.iconOnly).okoGlassButton()
            }
        }
        .padding(OkoLayout.Space.sm)
    }

    /// The account page itself, also from one of its lists.
    private func openAccount() {
        route.closeShelf(for: "account")
        engine.enjiOpenAccount(from: window)
    }

    private var settingsButton: some View {
        Button(tr("desktop_shell.0.0.5.label"), systemImage: "gearshape") {
            openSettings()
        }
        .help(tr("desktop_shell.0.0.5.label"))
    }
}
