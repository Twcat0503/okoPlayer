// Application entry point and scenes
// Ejected from Bern — edit freely.

import AppKit
import Observation
import SwiftUI

/// The window the menu bar's items act on: the primary window, whose
/// drafts they read and write, or fresh drafts while it is closed.
@MainActor
enum BernMenuBarWindow {
    static let closed = BernWindowContext(kind: 0, kindID: "main", isSettings: false, sessions: [App_ShellDraft(), App_MainDraft(), App_SearchDraft()])
    static var primary: BernWindowContext {
        _ = BernHost.shared.windowRevision
        return BernHost.shared.windows["main"] ?? closed
    }
}

// MARK: - Menu bar

/// The `MenuBar`: menus of the application's own and items in the
/// system's.
@MainActor
struct BernMenuBar: Commands {
    var body: some Commands {
        SwiftUI.CommandMenu(SwiftUI.Text(verbatim: BernText.string("app.0.0.0.label"))) { BernMenu0() }
    }
}

/// The items of the menu bar's menu 1.
struct BernMenu0: View {
    private var bernEngine: BernEngine { BernEngine.shared }
    private var bernWindow: BernWindowContext { BernMenuBarWindow.primary }
    private var session_ShellDraft: App_ShellDraft { bernWindow.session(App_ShellDraft.self) }
    private var session_MainDraft: App_MainDraft { bernWindow.session(App_MainDraft.self) }
    private var session_SearchDraft: App_SearchDraft { bernWindow.session(App_SearchDraft.self) }

    var body: some View {
        let _ = BernMenuItems.register("menu_bar.menu_toggle", label: BernText.string("app.0.0.0.0.label"), enabled: true, shortcut: BernShortcuts.keyboard(bernEngine.module_enji_keys.playPause)) { bernEngine.enjiToggle(from: bernWindow) }
        SwiftUI.Button(action: {
            bernEngine.enjiToggle(from: bernWindow)
        }) {
            SwiftUI.Text(verbatim: BernText.string("app.0.0.0.0.label"))
        }
        .keyboardShortcut(BernShortcuts.keyboard(bernEngine.module_enji_keys.playPause))
        let _ = BernMenuItems.register("menu_bar.menu_previous", label: BernText.string("app.0.0.0.1.label"), enabled: true, shortcut: BernShortcuts.keyboard(bernEngine.module_enji_keys.previousSong)) { bernEngine.enjiPreviousSong(from: bernWindow) }
        SwiftUI.Button(action: {
            bernEngine.enjiPreviousSong(from: bernWindow)
        }) {
            SwiftUI.Text(verbatim: BernText.string("app.0.0.0.1.label"))
        }
        .keyboardShortcut(BernShortcuts.keyboard(bernEngine.module_enji_keys.previousSong))
        let _ = BernMenuItems.register("menu_bar.menu_next", label: BernText.string("app.0.0.0.2.label"), enabled: true, shortcut: BernShortcuts.keyboard(bernEngine.module_enji_keys.nextSong)) { bernEngine.enjiNextSong(from: bernWindow) }
        SwiftUI.Button(action: {
            bernEngine.enjiNextSong(from: bernWindow)
        }) {
            SwiftUI.Text(verbatim: BernText.string("app.0.0.0.2.label"))
        }
        .keyboardShortcut(BernShortcuts.keyboard(bernEngine.module_enji_keys.nextSong))
        SwiftUI.Divider()
        let _ = BernMenuItems.register("menu_bar.menu_volume_up", label: BernText.string("app.0.0.0.4.label"), enabled: true, shortcut: BernShortcuts.keyboard(bernEngine.module_enji_keys.volumeUp)) { bernEngine.enjiStepVolume(true, from: bernWindow) }
        SwiftUI.Button(action: {
            bernEngine.enjiStepVolume(true, from: bernWindow)
        }) {
            SwiftUI.Text(verbatim: BernText.string("app.0.0.0.4.label"))
        }
        .keyboardShortcut(BernShortcuts.keyboard(bernEngine.module_enji_keys.volumeUp))
        let _ = BernMenuItems.register("menu_bar.menu_volume_down", label: BernText.string("app.0.0.0.5.label"), enabled: true, shortcut: BernShortcuts.keyboard(bernEngine.module_enji_keys.volumeDown)) { bernEngine.enjiStepVolume(false, from: bernWindow) }
        SwiftUI.Button(action: {
            bernEngine.enjiStepVolume(false, from: bernWindow)
        }) {
            SwiftUI.Text(verbatim: BernText.string("app.0.0.0.5.label"))
        }
        .keyboardShortcut(BernShortcuts.keyboard(bernEngine.module_enji_keys.volumeDown))
        let _ = BernMenuItems.register("menu_bar.menu_mute", label: BernText.string("app.0.0.0.6.label"), enabled: true, shortcut: BernShortcuts.keyboard(bernEngine.module_enji_keys.mute)) { bernEngine.enjiToggleMute(from: bernWindow) }
        SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { (bernEngine.module_enji_volume) < (Double(1.0)) }, set: { _ in bernEngine.enjiToggleMute(from: bernWindow) })) {
            SwiftUI.Text(verbatim: BernText.string("app.0.0.0.6.label"))
        }
        .keyboardShortcut(BernShortcuts.keyboard(bernEngine.module_enji_keys.mute))
        SwiftUI.Divider()
        let _ = BernMenuItems.register("menu_bar.menu_mode", label: BernText.string("app.0.0.0.8.label"), enabled: true, shortcut: BernShortcuts.keyboard(bernEngine.module_enji_keys.nextMode)) { bernEngine.enjiNextMode(from: bernWindow) }
        SwiftUI.Button(action: {
            bernEngine.enjiNextMode(from: bernWindow)
        }) {
            SwiftUI.Text(verbatim: BernText.string("app.0.0.0.8.label"))
        }
        .keyboardShortcut(BernShortcuts.keyboard(bernEngine.module_enji_keys.nextMode))
        if bernEngine.module_enji_netease {
            let _ = BernMenuItems.register("menu_bar.menu_like", label: BernText.string("app.0.0.0.9.if0.0.label"), enabled: (bernEngine.module_enji_login) == (App_Login.`in`), shortcut: BernShortcuts.keyboard(bernEngine.module_enji_keys.toggleLike)) { bernEngine.enjiToggleLike(from: bernWindow) }
            SwiftUI.Button(action: {
                bernEngine.enjiToggleLike(from: bernWindow)
            }) {
                SwiftUI.Text(verbatim: BernText.string("app.0.0.0.9.if0.0.label"))
            }
            .keyboardShortcut(BernShortcuts.keyboard(bernEngine.module_enji_keys.toggleLike))
            .disabled(!((bernEngine.module_enji_login) == (App_Login.`in`)))
        }
        if (bernEngine.module_enji_desktopLyricsSupported) || (bernEngine.module_enji_miniWindowSupported) {
            SwiftUI.Divider()
        }
        if bernEngine.module_enji_desktopLyricsSupported {
            let _ = BernMenuItems.register("menu_bar.menu_desktop_lyrics", label: BernText.string("app.0.0.0.11.if0.0.label"), enabled: true, shortcut: BernShortcuts.keyboard(bernEngine.module_enji_keys.desktopLyrics)) { bernEngine.enjiSetDesktopLyrics(!(bernEngine.module_enji_desktopLyrics), from: bernWindow) }
            SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_desktopLyrics }, set: { _ in bernEngine.enjiSetDesktopLyrics(!(bernEngine.module_enji_desktopLyrics), from: bernWindow) })) {
                SwiftUI.Text(verbatim: BernText.string("app.0.0.0.11.if0.0.label"))
            }
            .keyboardShortcut(BernShortcuts.keyboard(bernEngine.module_enji_keys.desktopLyrics))
        }
        if bernEngine.module_enji_miniWindowSupported {
            let _ = BernMenuItems.register("menu_bar.menu_mini", label: BernText.string("app.0.0.0.12.if0.0.label"), enabled: true, shortcut: BernShortcuts.keyboard(bernEngine.module_enji_keys.miniWindow)) { bernEngine.enjiToggleMiniWindow(from: bernWindow) }
            SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_miniWindow }, set: { _ in bernEngine.enjiToggleMiniWindow(from: bernWindow) })) {
                SwiftUI.Text(verbatim: BernText.string("app.0.0.0.12.if0.0.label"))
            }
            .keyboardShortcut(BernShortcuts.keyboard(bernEngine.module_enji_keys.miniWindow))
        }
    }
}

// MARK: - Status item

/// The menu of the `StatusItem` in the menu bar.
struct BernStatusMenu: View {
    private var bernEngine: BernEngine { BernEngine.shared }
    private var bernWindow: BernWindowContext { BernMenuBarWindow.primary }
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        let idle = bernEngine.module_enji_currentId == 0
        SwiftUI.Button(BernText.format("bern.window.open", [BernText.string("app.0.2.title")])) { BernStatusArea.open("main") }
        SwiftUI.Divider()
        if bernEngine.module_enji_miniWindowSupported {
            let _ = BernMenuItems.register("status_item.tray_mini", label: BernText.string("app.0.1.0.if0.0.label"), enabled: true) { bernEngine.enjiToggleMiniWindow(from: bernWindow) }
            SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_miniWindow }, set: { _ in bernEngine.enjiToggleMiniWindow(from: bernWindow) })) {
                SwiftUI.Text(verbatim: BernText.string("app.0.1.0.if0.0.label"))
            }
            SwiftUI.Divider()
        }
        let _ = BernMenuItems.register("status_item.tray_toggle", label: BernText.string("app.0.1.1.label"), enabled: !idle) { bernEngine.enjiToggle(from: bernWindow) }
        SwiftUI.Button(action: {
            bernEngine.enjiToggle(from: bernWindow)
        }) {
            SwiftUI.Text(verbatim: BernText.string("app.0.1.1.label"))
        }
        .disabled(idle)
        let _ = BernMenuItems.register("status_item.tray_previous", label: BernText.string("app.0.1.2.label"), enabled: !idle) { bernEngine.enjiPreviousSong(from: bernWindow) }
        SwiftUI.Button(action: {
            bernEngine.enjiPreviousSong(from: bernWindow)
        }) {
            SwiftUI.Text(verbatim: BernText.string("app.0.1.2.label"))
        }
        .disabled(idle)
        let _ = BernMenuItems.register("status_item.tray_next", label: BernText.string("app.0.1.3.label"), enabled: !idle) { bernEngine.enjiNextSong(from: bernWindow) }
        SwiftUI.Button(action: {
            bernEngine.enjiNextSong(from: bernWindow)
        }) {
            SwiftUI.Text(verbatim: BernText.string("app.0.1.3.label"))
        }
        .disabled(idle)
        SwiftUI.Divider()
        SwiftUI.Button(tr("oko.menu.settings")) {
            // With no window open the app is an accessory, which opens its window behind others.
            NSApplication.shared.activate()
            openSettings()
        }
        SwiftUI.Button(BernText.string("bern.app.quit")) { NSApplication.shared.terminate(nil) }
    }
}

/// The `StatusItem` while its `shown` says so.
struct BernStatusScene: Scene {
    private var bernEngine: BernEngine { BernEngine.shared }

    var body: some Scene {
        let shown = (bernEngine.module_enji_onClose) == (App_CloseAction.background)
        SwiftUI.MenuBarExtra(isInserted: BernStatusArea.follow(shown)) {
            BernStatusMenu()
                .environment(BernEngine.shared)
        } label: {
            SwiftUI.Image(nsImage: BernStatusArea.picture).accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("app.0.1.label")))
        }
    }
}

@main
struct BernApplication: App {
    @NSApplicationDelegateAdaptor(BernAppDelegate.self) private var delegate

    init() {
        #if DEBUG
        if OkoSample.enabled {
            // No engine: nothing of the user's is read, and commands go nowhere.
            // The values of the sample arguments are not files to open; taken
            // for files, AppKit would leave the main window closed.
            UserDefaults.standard.register(defaults: ["NSTreatUnknownArgumentsAsOpen": "NO"])
            OkoSample.prepareDefaults()
            BernEngine.shared.loadSample()
            if OkoSample.screen == "settings" {
                UserDefaults.standard.register(defaults: ["ApplePersistenceIgnoreState": true])
            }
            if OkoSample.screen == "lyrics" || OkoSample.screen == "style" || OkoSample.screen == "mini" {
                // What the main window looks like, or that it is closed, is
                // neither restored nor saved. The main window may not open at
                // all, so the pattern does not wait for it.
                UserDefaults.standard.register(defaults: ["ApplePersistenceIgnoreState": true])
                NotificationCenter.default.addObserver(forName: NSApplication.didFinishLaunchingNotification, object: nil, queue: .main) { _ in
                    MainActor.assumeIsolated {
                        if OkoSample.screen == "mini" {
                            OkoSample.showMini()
                        } else {
                            OkoSample.showLyrics()
                        }
                    }
                }
            }
            return
        }
        #endif
        BernHost.shared.start(fingerprint: 0x0000000000000000, kinds: [BernWindowKind(id: "main", title: "app.0.2.title", isSettings: false, isDialog: false, isUtility: false, isAttached: false, overlay: nil, defaultSize: CGSize(width: 1280.0, height: 832.0)), BernWindowKind(id: "desktop_lyrics_settings", title: "app.0.3.title", isSettings: false, isDialog: false, isUtility: true, isAttached: false, overlay: "lyrics", defaultSize: CGSize(width: 340.0, height: 520.0)), BernWindowKind(id: "mini", title: "app.0.4.title", isSettings: false, isDialog: false, isUtility: false, isAttached: false, overlay: nil, defaultSize: nil, skipTaskbar: true), BernWindowKind(id: "mini_lyric", title: "app.0.5.title", isSettings: false, isDialog: false, isUtility: false, isAttached: true, overlay: nil, defaultSize: nil), BernWindowKind(id: "mini_info", title: "app.0.6.title", isSettings: false, isDialog: false, isUtility: false, isAttached: true, overlay: nil, defaultSize: nil), BernWindowKind(id: "lyrics_style", title: "oko.floating.lyricsStyle", isSettings: false, isDialog: false, isUtility: true, isAttached: false, overlay: "floating", defaultSize: CGSize(width: 288.0, height: 356.0)), BernWindowKind(id: "mini_card", title: "app.0.4.title", isSettings: false, isDialog: false, isUtility: false, isAttached: false, overlay: nil, defaultSize: CGSize(width: 320.0, height: 144.0), skipTaskbar: true), BernWindowKind(id: "mini_queue", title: "oko.floating.queue", isSettings: false, isDialog: false, isUtility: true, isAttached: false, overlay: "mini_card", defaultSize: CGSize(width: 288.0, height: 320.0))], primary: "main") { field, reader in
            try BernEngine.shared.bernApply(field, &reader)
        }
        BernStatusArea.shown = true
        SongNotifier.shared.start()
        UpdateQuit.start()
        FloatingEngine.shared.start()
    }

    var body: some Scene {
        SwiftUI.Window(SwiftUI.Text(verbatim: BernText.string("app.0.2.title")), id: "main") {
            BernWindow0()
                .environment(BernEngine.shared)
        }
        .defaultSize(width: 1280.0, height: 832.0)
        .windowResizability(.contentMinSize)
        .commands { BernMenuBar() }
        SwiftUI.Settings {
            OkoSettingsView()
                .environment(BernEngine.shared)
        }
        SwiftUI.Window(SwiftUI.Text(verbatim: BernText.string("app.0.3.title")), id: "desktop_lyrics_settings") {
            BernWindow1()
                .environment(BernEngine.shared)
        }
        .defaultSize(width: 340.0, height: 520.0)
        SwiftUI.Window(SwiftUI.Text(verbatim: BernText.string("app.0.4.title")), id: "mini") {
            BernWindow2()
                .environment(BernEngine.shared)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 388.0, height: 48.0)
        .windowResizability(.contentMinSize)
        BernStatusScene()
    }
}
