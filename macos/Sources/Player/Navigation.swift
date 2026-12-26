import SwiftUI

/// Screens the engine has no page for, kept per window.
@MainActor
@Observable
final class PlayerRoute {
    enum Screen {
        case page, daily, downloads
    }

    private var chosen = Screen.page
    private var home = App_Page.home

    /// The screen shown over `page`; a screen only belongs to the page it was opened on.
    func screen(on page: App_Page) -> Screen {
        page == home ? chosen : .page
    }

    func show(_ screen: Screen, on page: App_Page) {
        chosen = screen
        home = page
    }
}

/// Moves a window between pages, keeping the engine's detail stack in step.
@MainActor
struct Navigator {
    let engine: BernEngine
    let window: BernWindowContext
    let shell: App_ShellDraft
    let route: PlayerRoute

    var showsDetail: Bool {
        engine.module_enji_detail != .page
            && !engine.module_enji_detailDefaultLibrary
            && !engine.module_enji_libraryPageActive
    }

    var screen: PlayerRoute.Screen {
        route.screen(on: shell.page)
    }

    var canGoBack: Bool {
        showsDetail || screen == .daily
    }

    func open(_ page: App_Page, screen: PlayerRoute.Screen = .page) {
        route.show(screen, on: page)
        if shell.page != page {
            // The page watcher tells the engine, which closes any detail.
            shell.page = page
        } else if showsDetail {
            engine.enjiClosePlaylist(from: window)
        }
    }

    func openPlaylist(_ list: App_Playlist) {
        if showsDetail {
            if engine.module_enji_detail == .playlist, engine.module_enji_opened?.id == list.id { return }
            engine.enjiClosePlaylist(from: window)
        }
        engine.enjiShowPlaylist(list, from: window)
    }

    func back() {
        if showsDetail {
            engine.enjiBack(from: window)
        } else {
            route.show(.page, on: shell.page)
        }
    }
}

/// Starts heart mode, which the engine only offers as a step of the play mode cycle.
@MainActor
enum HeartMode {
    /// Whether the queue holds a song NetEase can pick from.
    static func canStart(_ engine: BernEngine) -> Bool {
        !engine.module_enji_fm && engine.module_enji_queue.contains { $0.id > 0 }
    }

    static func start(_ engine: BernEngine, from window: BernWindowContext) {
        // The settings switch lets heart mode join the cycle.
        if !engine.module_enji_heartMode {
            engine.enjiSetHeartMode(true, from: window)
        }
        let steps = switch engine.module_enji_mode {
        case .repeatAll: 3
        case .repeatOne: 2
        case .shuffle: 1
        case .heart: 0
        }
        for _ in 0..<steps {
            engine.enjiNextMode(from: window)
        }
    }
}
