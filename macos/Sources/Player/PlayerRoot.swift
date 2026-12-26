import SwiftUI

/// Root of the main window: sidebar, pages, player bar, the playing page, dialogs and toasts.
struct PlayerRoot: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(App_MainDraft.self) private var main
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var route = PlayerRoute()

    var body: some View {
        ZStack {
            NavigationSplitView {
                SidebarView()
                    .toolbar(removing: main.now ? .sidebarToggle : nil)
                    .navigationSplitViewColumnWidth(min: 224, ideal: 228, max: 300)
            } detail: {
                DetailRouter()
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        FloatingPlayerBar()
                            .frame(maxWidth: 800)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 14)
                            .frame(maxWidth: .infinity)
                    }
                    // The glass of the capsule is the only separation: no edge band under it.
                    .scrollEdgeEffectHidden(true, for: .bottom)
            }
            .disabled(main.now)
            .accessibilityHidden(main.now)
            if main.now {
                NowPlayingView()
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
                    .zIndex(1)
            }
            DialogLayer()
                .zIndex(2)
            ToastLayer()
                .zIndex(3)
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.9), value: main.now)
        .toolbarBackgroundVisibility(main.now ? .hidden : .automatic, for: .windowToolbar)
        .background { EngineWatchers() }
        .environment(route)
        #if DEBUG
        .onAppear {
            if OkoSample.enabled {
                OkoSample.show(shell: shell, main: main)
            }
        }
        #endif
    }
}

/// Side effects the window owes the engine, whatever page shows.
private struct EngineWatchers: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(App_MainDraft.self) private var main

    var body: some View {
        ZStack {
            BernWatch(value: engine.module_enji_fmOpened) { main.now = engine.module_enji_fmOpened > 0 }
            // After the line above: the settings win over a playing page it brings back.
            BernWatch(value: settingsWanted) { showSettings() }
            BernWatch(value: shell.page) { engine.enjiPageChanged(shell.page == .library, from: window) }
            BernWatch(value: PageAvailability(engine: engine, page: shell.page)) { leaveMissingPage() }
            if main.barQueueOpen {
                BernWatch(value: true) { engine.enjiEnsureQueueCovers(from: window) }
            }
        }
    }

    private var settingsWanted: Bool {
        _ = BernHost.shared.windowRevision
        return SettingsRequest.shared.pending && BernHost.shared.windows["main"] === window
    }

    private func showSettings() {
        guard settingsWanted else { return }
        SettingsRequest.shared.pending = false
        main.now = false
        shell.page = .settings
    }

    /// A page whose module is off, or that this interface has no screen for, gives way to one that exists.
    private func leaveMissingPage() {
        let missing = switch shell.page {
        case .home: !(engine.module_modules_recommend && engine.module_recommend_available)
        case .charts: !(engine.module_modules_charts && engine.module_charts_available)
        case .search: !engine.module_modules_search
        case .library, .playing: true
        case .local, .history, .settings: false
        }
        guard missing else { return }
        let home = engine.module_modules_recommend && engine.module_recommend_available
        shell.page = home ? .home : .local
    }
}

private struct PageAvailability: Equatable {
    let page: App_Page
    let modules: [Bool]

    @MainActor
    init(engine: BernEngine, page: App_Page) {
        self.page = page
        modules = [
            engine.module_modules_recommend && engine.module_recommend_available,
            engine.module_modules_charts && engine.module_charts_available,
            engine.module_modules_search,
        ]
    }
}

private struct DialogLayer: View {
    @Environment(BernEngine.self) private var engine

    var body: some View {
        ZStack {
            if engine.module_enji_login != .out, engine.module_enji_login != .in {
                AppView_sign_in()
            }
            if let song = engine.module_enji_adding {
                AppView_playlist_chooser(song: song)
            }
            if engine.module_enji_naming {
                AppView_naming_dialog()
            }
            if engine.module_enji_profileEditOpen {
                AppView_profile_edit_dialog()
            }
            if engine.module_enji_playlistEditOpen {
                AppView_playlist_edit_dialog()
            }
            if engine.module_enji_togetherOpen {
                AppView_together_dialog()
            }
            if engine.module_enji_reportUrl != "" {
                AppView_report_dialog()
            }
            if let list = engine.module_enji_deleting {
                AppView_delete_dialog(list: list)
            }
            if engine.module_enji_deleteDownloadOpen {
                AppView_delete_download_dialog()
            }
            if let song = engine.module_enji_matching {
                AppView_match_dialog(song: song)
            }
        }
    }
}

private struct ToastLayer: View {
    @Environment(BernEngine.self) private var engine

    var body: some View {
        VStack {
            Spacer()
            if engine.module_enji_hasNotice {
                toast(BernText.text(engine.module_enji_notice), "checkmark.circle.fill", engine.module_enji_noticeKey)
            }
            if engine.module_enji_hasError {
                toast(BernText.text(engine.module_enji_error), nil, engine.module_enji_errorKey)
            }
            if let notice = engine.module_enji_shortcutNotice {
                toast(BernText.text(notice), nil, engine.module_enji_shortcutNoticeKey)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 92)
        .allowsHitTesting(false)
    }

    private func toast(_ text: String, _ symbol: String?, _ key: Int64) -> some View {
        BernToast(text: text, systemImage: symbol, key: AnyHashable(key), duration: 3, motion: BernMotion(period: 0.5, damping: 0.62))
    }
}
