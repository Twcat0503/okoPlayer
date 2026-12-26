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
    @State private var showsQueue = false
    @State private var showsSleepTimer = false
    @State private var sheet: Sheet?

    var body: some View {
        GeometryReader { bounds in
            let side = min(360, max(220, bounds.size.height - 380))
            HStack(spacing: 56) {
                controls(side: side)
                    .frame(width: max(side, 300))
                Group {
                    if showsQueue {
                        QueueView()
                            .padding(.vertical, 56)
                            .onAppear { engine.enjiEnsureQueueCovers(from: window) }
                    } else {
                        LyricsColumn()
                    }
                }
                .frame(maxWidth: 620, maxHeight: .infinity)
            }
            .padding(.horizontal, 56)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background { NowBackdrop(url: engine.module_enji_current?.cover.url ?? "") }
        .overlay(alignment: .topLeading) { closeButton }
        .overlay(alignment: .bottomTrailing) { columnSwitch }
        .ignoresSafeArea()
        .environment(\.colorScheme, .dark)
        .background(BernAppearanceRegion(dark: true))
        .background { shortcuts }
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

    private var closeButton: some View {
        Button(tr("now_playing.0.0.then.4.0.4.label"), systemImage: "chevron.down") { main.now = false }
            .labelStyle(.iconOnly)
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .controlSize(.large)
            .keyboardShortcut(.cancelAction)
            .help(tr("now_playing.0.0.then.4.0.4.label"))
            .padding(.leading, 92)
            .padding(.top, 14)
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
        .glassEffect(.regular, in: .capsule)
        .padding(20)
    }

    /// The lyric size keys only act while the playing page shows lyrics.
    private var shortcuts: some View {
        ZStack {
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
        VStack(alignment: .leading, spacing: 14) {
            let song = engine.module_enji_current
            let artwork = song.map { $0.artwork.url.isEmpty ? $0.cover.url : $0.artwork.url } ?? ""
            CoverView(url: artwork, side: side, corner: 14)
                .shadow(color: .black.opacity(0.35), radius: 24, y: 12)
                .frame(maxWidth: .infinity)
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: BernText.text(song?.name ?? "")).font(.title3.bold())
                    Text(verbatim: BernText.text(song?.artists ?? "")).foregroundStyle(.secondary)
                }
                .lineLimit(1)
                Spacer(minLength: 0)
                LikeControl(size: 17)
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
        }
        .menuStyle(.button)
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(tr("playlist_actions.0.6.if0.0.label"))
        .popover(isPresented: $showsSleepTimer) {
            AppView_sleep_timer_popover()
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
