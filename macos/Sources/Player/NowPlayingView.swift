import SwiftUI

/// The playing page over the whole window: cover and controls beside lyrics or the queue.
struct NowPlayingView: View {
    private enum Sheet: Identifiable {
        case comments, details

        var id: Self { self }
    }

    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_MainDraft.self) private var main
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    #if DEBUG
    @State private var showsQueue = OkoSample.flag("-okoQueue")
    #else
    @State private var showsQueue = false
    #endif
    @State private var showsSleepTimer = false
    @State private var sheet: Sheet?

    var body: some View {
        GeometryReader { bounds in
            let side = min(360, max(300, bounds.size.height - 380))
            HStack(spacing: OkoLayout.Space.xxxl) {
                controls(side: side)
                    .frame(width: side)
                ZStack {
                    if showsQueue {
                        QueueView()
                            .padding(.vertical, OkoLayout.Space.xxxl)
                            .onAppear { engine.enjiEnsureQueueCovers(from: window) }
                    } else {
                        LyricsColumn()
                    }
                }
                .frame(maxWidth: 620, maxHeight: .infinity)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: showsQueue)
            }
            .padding(.horizontal, OkoLayout.Space.xxxl)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background { NowBackdrop(url: engine.module_enji_current?.cover.url ?? "") }
        .overlay(alignment: .bottomTrailing) { columnSwitch }
        .ignoresSafeArea()
        .environment(\.colorScheme, .dark)
        .background(BernAppearanceRegion(dark: true))
        .background { shortcuts }
        .background {
            TitlebarButtons(showsLyrics: !showsQueue, engine: engine, window: window) { main.now = false }
        }
        // Holds the toolbar's height, without which the traffic lights move up.
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Color.clear.frame(width: 1, height: 1).accessibilityHidden(true)
            }
            .sharedBackgroundVisibility(.hidden)
        }
        .sheet(item: $sheet, onDismiss: { engine.enjiShowPanel(.lyrics, from: window) }) { sheet in
            VStack(alignment: .trailing, spacing: 0) {
                Button(tr("oko.done")) { self.sheet = nil }
                    .keyboardShortcut(.cancelAction)
                    .padding(12)
                switch sheet {
                case .comments: AppView_comments_panel()
                case .details: AppView_details_panel()
                }
            }
            .frame(width: 520, height: 600)
        }
        .accessibilityAddTraits(.isModal)
    }

    private var columnSwitch: some View {
        Picker(tr("oko.column.switch"), selection: $showsQueue) {
            Label(tr("now_playing.0.0.then.3.0.4.3.if0.0.label"), systemImage: "quote.bubble")
                .labelStyle(.iconOnly)
                .tag(false)
            Label(tr("player_bar.0.0.5.label"), systemImage: "list.bullet")
                .labelStyle(.iconOnly)
                .tag(true)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .controlSize(.large)
        .fixedSize()
        .padding(4)
        .glassEffect(.playingPage, in: .capsule)
        .padding(OkoLayout.Space.lg)
    }

    /// Escape, and the lyric size keys, which only act while the playing page shows lyrics.
    private var shortcuts: some View {
        ZStack {
            // Escape, which a button in the title bar does not get.
            Button(tr("now_playing.0.0.then.4.0.4.label")) { main.now = false }
                .keyboardShortcut(.cancelAction)
                .opacity(0)
                .accessibilityHidden(true)
            BernKeyShortcut(shortcut: BernShortcuts.keyboard(engine.module_enji_keys.lyricLarger), enabled: !showsQueue) {
                engine.enjiStepLyricSize(true, from: window)
            }
            BernKeyShortcut(shortcut: BernShortcuts.keyboard(engine.module_enji_keys.lyricSmaller), enabled: !showsQueue) {
                engine.enjiStepLyricSize(false, from: window)
            }
            BernKeyShortcut(shortcut: BernShortcuts.keyboard(engine.module_enji_keys.lyricReset), enabled: !showsQueue) {
                engine.enjiSetLyricSize(.standard, from: window)
            }
        }
    }

    private func controls(side: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.md) {
            let song = engine.module_enji_current
            let artwork = song.map { $0.artwork.url.isEmpty ? $0.cover.url : $0.artwork.url } ?? ""
            CoverView(url: artwork, side: side, corner: OkoLayout.Radius.lg)
                .shadow(color: .black.opacity(0.35), radius: 24, y: 12)
                .frame(maxWidth: .infinity)
            HStack(spacing: OkoLayout.Space.sm) {
                VStack(alignment: .leading, spacing: OkoLayout.Space.xxxs) {
                    Text(verbatim: BernText.text(song?.name ?? "")).font(.title3.bold())
                    Text(verbatim: BernText.text(song?.artists ?? "")).foregroundStyle(.secondary)
                }
                .lineLimit(1)
                Spacer(minLength: 0)
                TogetherControl(size: 17)
                moreMenu
            }
            VStack(spacing: 4) {
                SeekSlider()
                HStack {
                    ElapsedText()
                    Spacer()
                    formatNote
                    Spacer()
                    RemainingText()
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            TransportControls(large: true)
                .frame(maxWidth: .infinity)
            VolumeControl(width: nil)
            if engine.module_enji_sleepTimerActive {
                Label {
                    Text(verbatim: engine.module_enji_sleepTimerEndOfTrack
                        ? tr("sleep_timer_button.0.1.if0.0.0.if0.0.title")
                        : engine.module_enji_sleepTimerCountdown)
                } icon: {
                    Image(systemName: "moon.fill")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var formatNote: some View {
        if engine.module_enji_preview {
            Text(verbatim: tr("song_note.0.0.if0.0.content"))
        } else if engine.module_enji_showFormat, !engine.module_enji_format.isEmpty {
            let format = engine.module_enji_format
            let quality = SongQuality.label(format)
            // A lossy codec's label is already the first part of the format.
            Text(verbatim: quality.map { format.hasPrefix($0) ? format : String(format: tr("oko.date.joined"), $0, format) } ?? format)
                .lineLimit(1)
                .padding(.horizontal, 8)
                .padding(.vertical, 1)
                .background(.fill.tertiary, in: .capsule)
        }
    }

    private var moreMenu: some View {
        Menu {
            let id = engine.module_enji_currentId
            if engine.module_enji_netease, id > 0 {
                if engine.module_enji_commentsEnabled {
                    Button(tr("now_playing.0.0.then.3.0.4.4.if0.0.if0.0.if0.0.label"), systemImage: "text.bubble") {
                        engine.enjiShowPanel(.comments, from: window)
                        sheet = .comments
                    }
                }
                if engine.module_enji_detailsEnabled {
                    Button(tr("now_playing.0.0.then.3.0.4.4.if0.1.if0.0.if0.0.label"), systemImage: "info.circle") {
                        engine.enjiShowPanel(.details, from: window)
                        sheet = .details
                    }
                }
            }
            Button(tr("sleep_timer_button.0.0.label"), systemImage: "moon") { showsSleepTimer = true }
            if engine.module_enji_together, engine.module_enji_login == .in {
                Button(tr("together_button.0.if0.0.else.0.label"), systemImage: "headphones") {
                    engine.enjiOpenTogether(from: window)
                }
            }
            if let song = engine.module_enji_current, engine.module_enji_netease, song.id > 0, song.file.isEmpty {
                Button(tr("now_playing.0.0.then.3.0.4.4.if0.2.if0.0.else.0.label"), systemImage: "arrow.down.circle") {
                    engine.enjiDownloadCurrent(from: window)
                }
                .disabled(engine.module_enji_currentDownloading)
            }
            Divider()
            if engine.module_enji_miniWindowSupported {
                Toggle(tr("player_bar.0.2.if0.0.3.if0.0.label"), isOn: Binding(get: { engine.module_enji_miniWindow }, set: { _ in engine.enjiToggleMiniWindow(from: window) }))
            }
            if engine.module_enji_desktopLyricsSupported {
                Toggle(tr("now_playing.0.0.then.3.0.4.5.if0.0.else.0.label"), isOn: Binding(get: { engine.module_enji_desktopLyrics }, set: { engine.enjiSetDesktopLyrics($0, from: window) }))
            }
            Toggle(tr("lyrics_settings.0.0.1.0.1.1.content"), isOn: Binding(get: { engine.module_enji_showTranslation }, set: { engine.enjiSetShowTranslation($0, from: window) }))
            Picker(tr("lyric_display_popover.0.0.label"), selection: Binding(get: { engine.module_enji_lyricSize }, set: { engine.enjiSetLyricSize($0, from: window) })) {
                ForEach(App_LyricSize.allCases, id: \.self) { size in
                    Text(verbatim: size.bernLabel).tag(size)
                }
            }
            .pickerStyle(.menu)
            Picker(tr("lyric_display_popover.0.1.label"), selection: Binding(get: { engine.module_enji_lyricAlign }, set: { engine.enjiSetLyricAlign($0, from: window) })) {
                ForEach(App_LyricAlign.allCases, id: \.self) { align in
                    Text(verbatim: align.bernLabel).tag(align)
                }
            }
            .pickerStyle(.menu)
        } label: {
            Label(tr("playlist_actions.0.6.if0.0.label"), systemImage: "ellipsis")
                .labelStyle(.iconOnly)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 32, height: 32)
                .contentShape(.circle)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .glassEffect(.playingPage, in: .circle)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(tr("playlist_actions.0.6.if0.0.label"))
        .popover(isPresented: $showsSleepTimer) {
            AppView_sleep_timer_popover()
        }
    }
}

private extension Glass {
    /// Frosted and see-through, for the page's round controls; the faint
    /// white keeps it from turning black over a dark cover.
    static var playingPage: Glass { .regular.tint(.white.opacity(0.12)).interactive() }
}

/// The translation switch, for lyrics that have one, and the collapse button.
private struct CornerButtons: View {
    let showsLyrics: Bool
    let close: () -> Void
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        HStack(spacing: OkoLayout.Space.xs) {
            if showsLyrics, engine.module_enji_lyrics.contains(where: { !$0.translation.isEmpty }) {
                let on = engine.module_enji_showTranslation
                button(tr(on ? "oko.lyrics.hideTranslation" : "oko.lyrics.showTranslation")) {
                    engine.enjiSetShowTranslation(!on, from: window)
                } label: {
                    Text(verbatim: tr("oko.lyrics.translationMark"))
                        .font(.system(size: 16, weight: .semibold))
                        .opacity(on ? 1 : 0.45)
                }
            }
            button(tr("now_playing.0.0.then.4.0.4.label"), action: close) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 17, weight: .semibold))
            }
        }
        // At the title bar's foot, as far from the window's top as it allows, and
        // above the lyrics and queue switch, their right edges in line.
        .padding(.trailing, OkoLayout.Space.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .environment(\.colorScheme, .dark)
    }

    private func button(_ title: String, action: @escaping () -> Void, @ViewBuilder label: () -> some View) -> some View {
        Button(action: action) {
            label()
                .frame(width: 36, height: 36)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .glassEffect(.playingPage, in: .circle)
        .accessibilityLabel(title)
        .help(title)
    }
}

/// Puts the corner buttons in the title bar, as a trailing accessory: in the page
/// itself the title bar would take their clicks. The page's own toolbar items hide meanwhile.
private struct TitlebarButtons: NSViewRepresentable {
    let showsLyrics: Bool
    let engine: BernEngine
    let window: BernWindowContext
    let close: () -> Void

    func makeNSView(context: Context) -> Anchor { Anchor() }

    func updateNSView(_ view: Anchor, context: Context) {
        view.host.rootView = AnyView(
            CornerButtons(showsLyrics: showsLyrics, close: close)
                .environment(engine)
                .environment(window)
        )
        view.hideToolbarItems()
    }

    static func dismantleNSView(_ view: Anchor, coordinator: ()) { view.remove() }

    final class Anchor: NSView {
        let host = NSHostingView(rootView: AnyView(EmptyView()))
        private let accessory = NSTitlebarAccessoryViewController()
        private var concealed: [NSToolbarItem] = []
        private var observer: NSObjectProtocol?
        private weak var owner: NSWindow?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window, owner == nil else { return }
            owner = window
            host.appearance = NSAppearance(named: .darkAqua)
            host.frame = NSRect(x: 0, y: 0, width: 108, height: 52)
            host.sizingOptions = []
            accessory.view = host
            accessory.layoutAttribute = .trailing
            window.addTitlebarAccessoryViewController(accessory)
            // Items that arrive later, such as a search field, hide too.
            observer = NotificationCenter.default.addObserver(
                forName: NSToolbar.willAddItemNotification, object: window.toolbar, queue: .main
            ) { [weak self] _ in
                DispatchQueue.main.async { self?.hideToolbarItems() }
            }
            DispatchQueue.main.async { [weak self] in self?.hideToolbarItems() }
        }

        func hideToolbarItems() {
            guard accessory.parent != nil else { return }
            for item in owner?.toolbar?.items ?? [] where !item.isHidden {
                item.isHidden = true
                concealed.append(item)
            }
        }

        func remove() {
            observer.map(NotificationCenter.default.removeObserver)
            observer = nil
            if accessory.parent != nil {
                accessory.removeFromParent()
            }
            concealed.forEach { $0.isHidden = false }
            concealed = []
            owner = nil
        }
    }
}

/// The cover, decoded tiny and blurred once, under a dimming layer.
private struct NowBackdrop: View {
    let url: String

    var body: some View {
        ZStack {
            Color(.sRGB, white: 0.1)
            if !url.isEmpty {
                BernImage(url: url, label: nil, width: nil, height: nil, fit: .cover, aspect: nil, covers: true, decodeMax: 32, blur: 90)
                Color.black.opacity(0.45)
            }
        }
        .accessibilityHidden(true)
    }
}
