import AppKit
import SwiftUI

/// Native macOS Settings window with 7 toolbar tabs matching `3-settings.png`.
struct OkoSettingsView: View {
    static let paneKey = "oko.settings.pane"

    private enum Pane: String {
        case general, playback, downloads, lyrics, appearance, shortcuts, about
    }

    @Environment(BernEngine.self) private var engine
    @AppStorage(OkoSettingsView.paneKey) private var pane = Pane.general

    var body: some View {
        TabView(selection: $pane) {
            Tab(tr("oko.settings.tab.general"), systemImage: "gearshape", value: Pane.general) {
                GeneralSettingsTab()
            }
            Tab(tr("oko.settings.tab.playback"), systemImage: "play.circle", value: Pane.playback) {
                PlaybackSettingsTab()
            }
            Tab(tr("oko.settings.tab.downloads"), systemImage: "arrow.down.circle", value: Pane.downloads) {
                DownloadsSettingsTab()
            }
            Tab(tr("oko.settings.tab.lyrics"), systemImage: "quote.bubble", value: Pane.lyrics) {
                LyricsSettingsTab()
            }
            Tab(tr("oko.settings.tab.appearance"), systemImage: "paintbrush", value: Pane.appearance) {
                AppearanceSettingsTab()
            }
            Tab(tr("oko.settings.tab.shortcuts"), systemImage: "keyboard", value: Pane.shortcuts) {
                ShortcutsSettingsTab()
            }
            Tab(tr("oko.settings.tab.about"), systemImage: "info.circle", value: Pane.about) {
                AboutSettingsTab()
            }
        }
        .tint(.okoAccent)
        .frame(width: OkoLayout.settingsWidth, height: OkoLayout.settingsHeight)
        // The main window applies the appearance only while it is open.
        .modifier(BernThemeChoice(accent: BernAccents.color((App_Accent.enji).bernName), appearance: (engine.module_enji_appearance).bernName, palette: "", fontFamily: engine.module_enji_uiFont))
        // Bern's views trap without a window, and this scene is not one of its own.
        .environment(settingsWindowContext())
        // What the engine says about a command sent from here, with the main window closed too.
        .overlay { ToastLayer(bottom: OkoLayout.Space.xl) }
    }
}

@MainActor
private func settingsWindowContext() -> BernWindowContext {
    BernMenuBarWindow.primary
}

// MARK: - General Tab

private struct GeneralSettingsTab: View {
    @Environment(BernEngine.self) private var engine
    @State private var discordAppIdDraft = ""

    private var window: BernWindowContext { settingsWindowContext() }

    var body: some View {
        Form {
            Section {
                BernLoginItemToggle(label: tr("oko.settings.launchAtLogin"))
                Picker(tr("playback_settings.0.0.0.5.if0.0.0.1.content"), selection: Binding(
                    get: { engine.module_enji_onClose },
                    set: { engine.enjiSetOnClose($0, from: window) }
                )) {
                    ForEach(App_CloseAction.allCases, id: \.self) { action in
                        Text(verbatim: action.bernLabel).tag(action)
                    }
                }
                Picker(tr("appearance_settings.0.0.1.0.8.1.content"), selection: Binding(
                    get: { BernLanguage.shared.selection },
                    set: { BernLanguage.shared.select($0) }
                )) {
                    Text(verbatim: BernText.string("bern.language.system")).tag("system")
                    ForEach(BernLanguage.shared.supported, id: \.self) { lang in
                        Text(verbatim: BernLanguage.autonym(lang)).tag(lang)
                    }
                }
            }

            Section {
                Toggle(isOn: Binding(
                    get: { SongNotifier.shared.isEnabled },
                    set: { on in Task { await SongNotifier.shared.set(on) } }
                )) {
                    VStack(alignment: .leading, spacing: OkoLayout.Space.xxxs) {
                        Text(verbatim: tr("oko.settings.notifySong"))
                        Text(verbatim: SongNotifier.shared.denied ? tr("oko.settings.notifyDenied") : tr("oko.settings.notifySongNote"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                if engine.module_enji_netease {
                    Toggle(tr("playback_settings.0.0.0.4.if0.0.0.2.1.content"), isOn: Binding(
                        get: { engine.module_enji_fmOnStart },
                        set: { engine.enjiSetFmOnStart($0, from: window) }
                    ))
                }
            }

            Section(tr("oko.settings.sidebarHome")) {
                if engine.module_enji_netease {
                    Toggle(tr("module_switches.0.else.0.0.if0.1.1.content"), isOn: Binding(
                        get: { engine.module_modules_recommend },
                        set: { engine.setModule("recommend", $0, from: window) }
                    ))
                    Toggle(tr("module_switches.0.else.0.1.if0.1.1.content"), isOn: Binding(
                        get: { engine.module_modules_charts },
                        set: { engine.setModule("charts", $0, from: window) }
                    ))
                }
                Toggle(tr("module_switches.0.else.0.3.1.content"), isOn: Binding(
                    get: { engine.module_modules_search },
                    set: { engine.setModule("search", $0, from: window) }
                ))
                if engine.module_modules_search, engine.module_enji_netease {
                    Toggle(tr("module_switches.0.else.0.4.if0.1.1.content"), isOn: Binding(
                        get: { engine.module_enji_hotSearch },
                        set: { engine.enjiSetHotSearch($0, from: window) }
                    ))
                }
            }

            Section(tr("oko.settings.features")) {
                Toggle(tr("optional_settings.0.0.1.0.0.1.content"), isOn: Binding(
                    get: { engine.module_enji_netease },
                    set: { engine.enjiSetNetease($0, from: window) }
                ))
                if engine.module_enji_netease {
                    Toggle(tr("optional_settings.0.0.1.0.1.if0.1.1.content"), isOn: Binding(
                        get: { engine.module_enji_heartMode },
                        set: { engine.enjiSetHeartMode($0, from: window) }
                    ))
                    Toggle(tr("optional_settings.0.0.1.0.1.if0.3.1.content"), isOn: Binding(
                        get: { engine.module_enji_together },
                        set: { engine.enjiSetTogether($0, from: window) }
                    ))
                    Toggle(tr("optional_settings.0.0.1.0.1.if0.4.if0.1.1.content"), isOn: Binding(
                        get: { engine.module_enji_annualReport },
                        set: { engine.enjiSetAnnualReport($0, from: window) }
                    ))
                    Toggle(tr("optional_settings.0.0.1.0.1.if0.6.1.content"), isOn: Binding(
                        get: { engine.module_enji_commentsEnabled },
                        set: { engine.enjiSetCommentsEnabled($0, from: window) }
                    ))
                    Toggle(tr("optional_settings.0.0.1.0.1.if0.8.1.content"), isOn: Binding(
                        get: { engine.module_enji_detailsEnabled },
                        set: { engine.enjiSetDetailsEnabled($0, from: window) }
                    ))
                }
            }

            Section(tr("oko.settings.discord")) {
                Toggle(tr("oko.settings.discordEnable"), isOn: Binding(
                    get: { engine.module_discord_enabled },
                    set: { engine.discordSetEnabled($0, from: window) }
                ))
                if engine.module_discord_enabled {
                    HStack(spacing: OkoLayout.Space.xs) {
                        TextField(tr("oko.settings.discordAppId"), text: $discordAppIdDraft, prompt: Text(verbatim: tr("oko.settings.discordAppIdPrompt")))
                            .textFieldStyle(.roundedBorder)
                            .onSubmit {
                                engine.discordSetAppId(discordAppIdDraft, from: window)
                            }
                        Button(tr("oko.settings.discordApply")) {
                            engine.discordSetAppId(discordAppIdDraft, from: window)
                        }
                    }
                    LabeledContent(tr("oko.settings.discordStatus")) {
                        Text(verbatim: engine.module_discord_idInvalid ? tr("oko.settings.discordInvalidId") : engine.module_discord_link.bernLabel)
                            .foregroundStyle(engine.module_discord_idInvalid ? Color.red : Color.secondary)
                    }
                    Button(tr("oko.settings.discordDevPage")) {
                        engine.discordOpenDeveloperPage(from: window)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .onAppear {
            discordAppIdDraft = engine.module_discord_appId
            DispatchQueue.main.async {
                NSApp.keyWindow?.makeFirstResponder(nil)
            }
        }
        .onChange(of: engine.module_discord_appId) {
            discordAppIdDraft = engine.module_discord_appId
        }
    }
}

// MARK: - Playback Tab

private struct PlaybackSettingsTab: View {
    @Environment(BernEngine.self) private var engine
    @State private var realIpDraft = ""

    private var window: BernWindowContext { settingsWindowContext() }

    /// How the DAC plays, or why the song is not on it, while exclusive output is on.
    private var usbStatus: String? {
        guard engine.module_enji_usbExclusive else { return nil }
        if !engine.module_enji_usbFormat.isEmpty { return BernText.text(engine.module_enji_usbFormat) }
        if engine.module_enji_usbRefused { return tr("playback_settings.0.0.0.3.if0.0.0.0.1.if0.0.0.if1.0.content") }
        if !engine.module_enji_usbPlugged { return tr("playback_settings.0.0.0.3.if0.0.0.0.1.if0.0.0.if2.0.content") }
        return nil
    }

    var body: some View {
        Form {
            Section {
                Picker(tr("playback_settings.0.0.0.1.0.0.1.content"), selection: Binding(
                    get: { engine.module_enji_quality },
                    set: { engine.enjiSetQuality($0, from: window) }
                )) {
                    ForEach(App_Quality.allCases, id: \.self) { quality in
                        Text(verbatim: quality.bernLabel).tag(quality)
                    }
                }

                if engine.module_oko_outputSupported || !engine.module_oko_outputs.isEmpty {
                    Picker(tr("oko.settings.outputDevice"), selection: Binding(
                        get: { engine.module_oko_output },
                        set: { engine.okoSetOutput($0, from: window) }
                    )) {
                        Text(verbatim: tr("oko.settings.outputDefault")).tag("")
                        ForEach(engine.module_oko_outputs, id: \.id) { device in
                            Text(verbatim: BernText.text(device.name)).tag(device.id)
                        }
                    }
                }

                Toggle(isOn: Binding(
                    get: { engine.module_enji_loudnessEnabled },
                    set: { engine.enjiSetLoudnessEnabled($0, from: window) }
                )) {
                    VStack(alignment: .leading, spacing: OkoLayout.Space.xxxs) {
                        Text(verbatim: tr("loudness_settings.0.else.0.0.1.content"))
                        Text(verbatim: tr("loudness_settings.0.else.0.1.0.content"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if engine.module_enji_usbAvailable {
                    Toggle(isOn: Binding(
                        get: { engine.module_enji_usbExclusive },
                        set: { engine.enjiSetUsbExclusive($0, from: window) }
                    )) {
                        VStack(alignment: .leading, spacing: OkoLayout.Space.xxxs) {
                            Text(verbatim: tr("playback_settings.0.0.0.3.if0.0.0.0.0.1.content"))
                            Text(verbatim: tr("playback_settings.0.0.0.3.if0.0.1.0.content"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if let status = usbStatus {
                                Text(verbatim: status)
                                    .font(.caption)
                                    .monospacedDigit()
                            }
                        }
                    }
                }
            }

            Section(tr("oko.settings.playlistSection")) {
                Toggle(tr("playback_settings.0.0.0.1.0.4.1.content"), isOn: Binding(
                    get: { engine.module_enji_showFormat },
                    set: { engine.enjiSetShowFormat($0, from: window) }
                ))
                Toggle(tr("playback_settings.0.0.0.1.0.6.1.content"), isOn: Binding(
                    get: { engine.module_enji_showPlays },
                    set: { engine.enjiSetShowPlays($0, from: window) }
                ))
            }

            if engine.module_enji_netease {
                Section(tr("oko.settings.neteaseSection")) {
                    Toggle(tr("playback_settings.0.0.0.4.if0.0.0.0.1.content"), isOn: Binding(
                        get: { engine.module_enji_reportListening },
                        set: { engine.enjiSetReportListening($0, from: window) }
                    ))
                    Toggle(tr("playback_settings.0.0.0.4.if0.0.0.4.1.content"), isOn: Binding(
                        get: { engine.module_enji_realIpEnabled },
                        set: { engine.enjiSetRealIpEnabled($0, from: window) }
                    ))
                    if engine.module_enji_realIpEnabled {
                        HStack(spacing: OkoLayout.Space.xs) {
                            TextField(
                                tr("playback_settings.0.0.0.4.if0.0.0.5.if0.1.1.content"),
                                text: $realIpDraft,
                                prompt: Text(verbatim: tr("playback_settings.0.0.0.4.if0.0.0.5.if0.1.3.0.prompt"))
                            )
                            .textFieldStyle(.roundedBorder)
                            .onSubmit {
                                engine.enjiSetRealIp(realIpDraft, from: window)
                            }
                            Button(tr("playback_settings.0.0.0.4.if0.0.0.5.if0.1.4.label")) {
                                engine.enjiSetRealIp(realIpDraft, from: window)
                            }
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .onAppear {
            realIpDraft = engine.module_enji_realIp
            engine.okoLoadOutputs(from: window)
        }
        .onChange(of: engine.module_enji_realIp) {
            realIpDraft = engine.module_enji_realIp
        }
    }
}

// MARK: - Downloads & Cache Tab

private struct DownloadsSettingsTab: View {
    @Environment(BernEngine.self) private var engine
    @State private var cacheBytes: Int = 0

    private var window: BernWindowContext { settingsWindowContext() }

    private var downloadURL: URL? {
        FileManager.default.urls(for: .musicDirectory, in: .userDomainMask).first?
            .appendingPathComponent("okoPlayer", isDirectory: true)
    }

    var body: some View {
        Form {
            Section(tr("oko.settings.downloadsSection")) {
                LabeledContent(tr("oko.settings.downloadLocation")) {
                    HStack(spacing: OkoLayout.Space.xs) {
                        Text(verbatim: "~/Music/okoPlayer")
                            .foregroundStyle(.secondary)
                        Button(tr("oko.settings.showInFinder")) {
                            revealDownloads()
                        }
                    }
                }
                Picker(tr("oko.settings.downloadQuality"), selection: Binding(
                    get: { engine.module_oko_downloadQuality },
                    set: { engine.okoSetDownloadQuality($0, from: window) }
                )) {
                    ForEach(App_DownloadQuality.allCases, id: \.self) { quality in
                        Text(verbatim: quality.bernLabel).tag(quality)
                    }
                }
                Picker(tr("oko.settings.downloadNaming"), selection: Binding(
                    get: { engine.module_oko_downloadNaming },
                    set: { engine.okoSetDownloadNaming($0, from: window) }
                )) {
                    ForEach(App_DownloadNaming.allCases, id: \.self) { naming in
                        Text(verbatim: naming.bernLabel).tag(naming)
                    }
                }
                Picker(tr("oko.settings.downloadFolders"), selection: Binding(
                    get: { engine.module_oko_downloadFolders },
                    set: { engine.okoSetDownloadFolders($0, from: window) }
                )) {
                    ForEach(App_DownloadFolders.allCases, id: \.self) { folders in
                        Text(verbatim: folders.bernLabel).tag(folders)
                    }
                }
            }

            Section(tr("oko.settings.cacheSection")) {
                Picker(tr("oko.settings.cacheLimit"), selection: Binding(
                    get: { PictureCacheSettings.shared.limitMB },
                    set: { mb in Task {
                        await PictureCacheSettings.shared.setLimit(mb)
                        cacheBytes = await PictureCacheSettings.shared.size()
                    } }
                )) {
                    ForEach(PictureCacheSettings.choices, id: \.self) { mb in
                        Text(verbatim: mb >= 1024 ? "\(mb / 1024) GB" : "\(mb) MB").tag(mb)
                    }
                }
                LabeledContent(tr("oko.settings.cacheUsage")) {
                    HStack(spacing: OkoLayout.Space.xs) {
                        Text(verbatim: ByteCountFormatter.string(fromByteCount: Int64(cacheBytes), countStyle: .file))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                        Button(tr("oko.settings.cacheClear")) {
                            Task {
                                await PictureCacheSettings.shared.clear()
                                cacheBytes = await PictureCacheSettings.shared.size()
                            }
                        }
                    }
                }
            }

            Section(tr("oko.settings.localSection")) {
                ForEach(engine.module_enji_folders, id: \.key) { folder in
                    LabeledContent(BernText.text(folder.name)) {
                        HStack(spacing: OkoLayout.Space.xs) {
                            Text(verbatim: BernText.format("local_music_settings.0.0.3.if1.0.0.0.0.0.3.content", ["count": BernText.arg(folder.count)]))
                                .foregroundStyle(.secondary)
                            Button(tr("local_music_settings.0.0.3.if1.0.0.0.0.0.4.label"), role: .destructive) {
                                engine.enjiRemoveFolder(folder.key, from: window)
                            }
                        }
                    }
                }
                HStack(spacing: OkoLayout.Space.xs) {
                    Button(tr("local_music_settings.0.0.2.if0.0.0.label")) {
                        BernFiles.pick("folder") { url in
                            engine.enjiAddFolder(App_MediaSource(url: url.absoluteString), from: window)
                        }
                    }
                    Button(tr("local_music_settings.0.0.2.if0.0.1.if0.0.label")) {
                        engine.enjiAutoScanLocal(from: window)
                    }
                    if engine.module_enji_hasFolders {
                        Button(tr("local_music_settings.0.0.2.if0.0.2.if0.0.label")) {
                            engine.enjiRescan(from: window)
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .onAppear {
            engine.enjiEnsureLocal(true, from: window)
            Task { cacheBytes = await PictureCacheSettings.shared.size() }
        }
    }

    private func revealDownloads() {
        guard let url = downloadURL else { return }
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        NSWorkspace.shared.open(url)
    }
}

// MARK: - Lyrics Tab

private struct LyricsSettingsTab: View {
    @Environment(BernEngine.self) private var engine

    private var window: BernWindowContext { settingsWindowContext() }

    var body: some View {
        Form {
            Section(tr("oko.settings.inAppLyrics")) {
                Picker(tr("lyrics_settings.0.0.1.0.0.if0.0.1.content"), selection: Binding(
                    get: { engine.module_enji_lyricSize },
                    set: { engine.enjiSetLyricSize($0, from: window) }
                )) {
                    ForEach(App_LyricSize.allCases, id: \.self) { size in
                        Text(verbatim: size.bernLabel).tag(size)
                    }
                }
                .pickerStyle(.segmented)

                Picker(tr("lyrics_settings.0.0.1.0.0.if0.2.1.content"), selection: Binding(
                    get: { engine.module_enji_lyricAlign },
                    set: { engine.enjiSetLyricAlign($0, from: window) }
                )) {
                    ForEach(App_LyricAlign.allCases, id: \.self) { align in
                        Text(verbatim: align.bernLabel).tag(align)
                    }
                }
                .pickerStyle(.segmented)

                Toggle(tr("lyrics_settings.0.0.1.0.1.1.content"), isOn: Binding(
                    get: { engine.module_enji_showTranslation },
                    set: { engine.enjiSetShowTranslation($0, from: window) }
                ))
                Toggle(tr("lyrics_settings.0.0.1.0.3.1.content"), isOn: Binding(
                    get: { engine.module_enji_showFurigana },
                    set: { engine.enjiSetShowFurigana($0, from: window) }
                ))
                if engine.module_enji_netease {
                    Toggle(tr("lyrics_settings.0.0.2.if0.0.0.0.1.content"), isOn: Binding(
                        get: { engine.module_enji_onlineInfo },
                        set: { engine.enjiSetOnlineInfo($0, from: window) }
                    ))
                    Toggle(tr("lyrics_settings.0.0.2.if0.0.0.2.1.content"), isOn: Binding(
                        get: { engine.module_enji_wordLyrics },
                        set: { engine.enjiSetWordLyrics($0, from: window) }
                    ))
                }
            }

            if engine.module_enji_desktopLyricsSupported || engine.module_enji_desktopStyleSupported {
                Section(tr("oko.settings.desktopLyrics")) {
                    Toggle(tr("now_playing.0.0.then.3.0.4.5.if0.0.else.0.label"), isOn: Binding(
                        get: { engine.module_enji_desktopLyrics },
                        set: { engine.enjiSetDesktopLyrics($0, from: window) }
                    ))
                    Toggle(tr("oko.settings.desktopLyricsLock"), isOn: Binding(
                        get: { engine.module_enji_desktopLyricsLocked },
                        set: { engine.enjiSetDesktopLyricsLocked($0, from: window) }
                    ))
                    sizeSlider("oko.floating.primarySize", value: engine.module_enji_desktopStyle.primarySize, range: 16...60) {
                        engine.okoSetFloatingSize($0, from: window)
                    }
                    sizeSlider("oko.floating.secondarySize", value: engine.module_enji_desktopStyle.secondarySize, range: 10...72) {
                        engine.enjiSetDesktopLyricValue(.secondarySize, $0, from: window)
                    }
                    LabeledContent(tr("oko.floating.density")) {
                        HStack(spacing: OkoLayout.Space.xs) {
                            Slider(value: Binding(
                                get: { min(max(engine.module_oko_lyricDensity, 0), 100) },
                                set: { engine.okoSetLyricDensity($0.rounded(), from: window) }
                            ), in: 0...100)
                            .frame(width: 180)
                            Text(verbatim: "\(Int(engine.module_oko_lyricDensity.rounded()))%")
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                                .frame(width: 36, alignment: .trailing)
                        }
                    }
                    Picker(tr("oko.floating.secondLine"), selection: Binding(
                        get: { engine.module_oko_lyricSecondLine },
                        set: { engine.okoSetLyricSecondLine($0, from: window) }
                    )) {
                        ForEach(App_LyricSecondLine.allCases, id: \.self) { option in
                            Text(verbatim: option.bernLabel).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    Toggle(tr("oko.floating.byWord"), isOn: Binding(
                        get: { engine.module_oko_lyricByWord },
                        set: { engine.okoSetLyricByWord($0, from: window) }
                    ))
                    Toggle(tr("oko.floating.breaks"), isOn: Binding(
                        get: { engine.module_oko_lyricBreaks },
                        set: { engine.okoSetLyricBreaks($0, from: window) }
                    ))
                    Toggle(tr("oko.floating.customLook"), isOn: Binding(
                        get: { engine.module_oko_lyricOwnLook },
                        set: { engine.okoSetLyricOwnLook($0, from: window) }
                    ))
                    if engine.module_oko_lyricOwnLook {
                        Picker(tr("oko.floating.effect"), selection: Binding(
                            get: { engine.module_enji_desktopStyle.effect },
                            set: { engine.enjiSetDesktopLyricEffect($0, from: window) }
                        )) {
                            ForEach(App_DesktopLyricEffect.allCases, id: \.self) { effect in
                                Text(verbatim: effect.bernLabel).tag(effect)
                            }
                        }
                        colorRow("oko.floating.primaryColor", primary: true, rgb: engine.module_enji_desktopStyle.primaryRgb)
                        colorRow("oko.floating.secondaryColor", primary: false, rgb: engine.module_enji_desktopStyle.secondaryRgb)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    private func sizeSlider(_ titleKey: String, value: Double, range: ClosedRange<Double>, set: @escaping (Double) -> Void) -> some View {
        let title = BernText.format(titleKey, ["size": BernText.arg(Int64(value.rounded()))])
        return LabeledContent(title) {
            Slider(value: Binding(
                get: { min(max(value, range.lowerBound), range.upperBound) },
                set: { set($0.rounded()) }
            ), in: range)
            .labelsHidden()
            .frame(width: 180)
            .accessibilityLabel(title)
        }
    }

    private func colorRow(_ titleKey: String, primary: Bool, rgb: Int64) -> some View {
        LabeledContent(tr(titleKey)) {
            BernControlledColorPicker(value: Double(rgb), label: tr(titleKey), labelHidden: true) {
                engine.enjiSetDesktopLyricColor(primary, Int64($0), from: window)
            }
        }
    }
}

// MARK: - Appearance Tab

private struct AppearanceSettingsTab: View {
    @Environment(BernEngine.self) private var engine

    private var window: BernWindowContext { settingsWindowContext() }

    var body: some View {
        Form {
            Section(tr("oko.settings.themeSection")) {
                Picker(tr("appearance_settings.0.0.1.0.0.1.content"), selection: Binding(
                    get: { engine.module_enji_theme },
                    set: { engine.enjiSetTheme($0, from: window) }
                )) {
                    ForEach([App_Theme.system, .light, .dark], id: \.self) { theme in
                        Text(verbatim: theme.bernLabel).tag(theme)
                    }
                }
                .pickerStyle(.segmented)

                Toggle(tr("appearance_settings.0.0.1.0.6.1.content"), isOn: Binding(
                    get: { engine.module_enji_lowPower == .on || (engine.module_enji_lowPower == .auto && window.lowRam) },
                    set: { engine.enjiSetLowPower($0, from: window) }
                ))
            }

            if engine.module_enji_miniWindowSupported {
                Section(tr("oko.settings.miniSection")) {
                    Picker(tr("oko.floating.miniSize"), selection: Binding(
                        get: { engine.module_oko_miniSize },
                        set: { engine.okoSetMiniSize($0, from: window) }
                    )) {
                        ForEach(App_MiniSize.allCases, id: \.self) { size in
                            Text(verbatim: size.bernLabel).tag(size)
                        }
                    }
                    .pickerStyle(.segmented)
                    Toggle(tr("mini_window_settings.0.0.1.0.0.1.content"), isOn: Binding(
                        get: { engine.module_enji_miniWindow },
                        set: { engine.enjiSetMiniWindow($0, from: window) }
                    ))
                }
            }

            if engine.module_enji_fontsAvailable {
                Section(tr("oko.settings.fontsSection")) {
                    let options = engine.module_enji_fontOptions.map { ($0.label, $0.family) }
                    LabeledContent(tr("fonts_settings.0.0.2.0.0.else.0.1.content")) {
                        BernComboBox(
                            selection: Binding(get: { engine.module_enji_uiFont }, set: { engine.enjiSetUiFont($0, from: window) }),
                            label: tr("fonts_settings.0.0.2.0.0.else.0.3.0.label"),
                            labelHidden: true,
                            prompt: tr("fonts_settings.0.0.2.0.0.else.0.3.0.prompt"),
                            options: options,
                            capsule: false,
                            height: nil
                        )
                        .frame(width: 220)
                    }
                    LabeledContent(tr("fonts_settings.0.0.2.0.0.else.2.1.content")) {
                        BernComboBox(
                            selection: Binding(get: { engine.module_enji_lyricFont }, set: { engine.enjiSetLyricFont($0, from: window) }),
                            label: tr("fonts_settings.0.0.2.0.0.else.2.3.0.label"),
                            labelHidden: true,
                            prompt: tr("fonts_settings.0.0.2.0.0.else.2.3.0.prompt"),
                            options: options,
                            capsule: false,
                            height: nil
                        )
                        .frame(width: 220)
                    }
                    LabeledContent(tr("fonts_settings.0.0.2.0.0.else.4.1.content")) {
                        BernComboBox(
                            selection: Binding(get: { engine.module_enji_trackFont }, set: { engine.enjiSetTrackFont($0, from: window) }),
                            label: tr("fonts_settings.0.0.2.0.0.else.4.3.0.label"),
                            labelHidden: true,
                            prompt: tr("fonts_settings.0.0.2.0.0.else.4.3.0.prompt"),
                            options: options,
                            capsule: false,
                            height: nil
                        )
                        .frame(width: 220)
                    }
                }

                Section(tr("fonts_settings.0.0.3.0.0.1.content")) {
                    ForEach(engine.module_enji_customFonts, id: \.file) { font in
                        LabeledContent {
                            IconButton(title: tr("fonts_settings.0.0.3.0.1.if0.0.0.1.2.label"), systemImage: "trash", size: 12) {
                                engine.enjiRemoveCustomFont(font.file, from: window)
                            }
                        } label: {
                            Text(verbatim: BernText.text(font.family))
                                .bernFont(family: font.family)
                                .lineLimit(1)
                        }
                    }
                    Button(tr("fonts_settings.0.0.3.0.0.3.label")) {
                        BernFiles.pick(".ttf .otf .ttc") { url in
                            engine.enjiImportFont(App_MediaSource(url: url.absoluteString), from: window)
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .onAppear {
            engine.enjiEnsureFonts(from: window)
        }
    }
}

// MARK: - Shortcuts Tab

private struct ShortcutsSettingsTab: View {
    @Environment(BernEngine.self) private var engine

    private var window: BernWindowContext { settingsWindowContext() }

    var body: some View {
        Form {
            Section {
                shortcutRow("keys_settings.0.0.1.0.0.0.content", .playPause, \.playPause)
                shortcutRow("keys_settings.0.0.1.0.2.0.content", .previousSong, \.previousSong)
                shortcutRow("keys_settings.0.0.1.0.4.0.content", .nextSong, \.nextSong)
                shortcutRow("keys_settings.0.0.1.0.6.0.content", .volumeUp, \.volumeUp)
                shortcutRow("keys_settings.0.0.1.0.8.0.content", .volumeDown, \.volumeDown)
                shortcutRow("keys_settings.0.0.1.0.10.0.content", .mute, \.mute)
                shortcutRow("keys_settings.0.0.1.0.12.0.content", .nextMode, \.nextMode)
                if engine.module_enji_netease {
                    shortcutRow("keys_settings.0.0.1.0.13.if0.1.0.content", .toggleLike, \.toggleLike)
                }
                if engine.module_enji_desktopLyricsSupported {
                    shortcutRow("keys_settings.0.0.2.0.0.if0.0.0.content", .desktopLyrics, \.desktopLyrics)
                }
                if engine.module_enji_miniWindowSupported {
                    shortcutRow("keys_settings.0.0.2.0.1.if0.1.0.content", .miniWindow, \.miniWindow)
                }
                shortcutRow("keys_settings.0.0.2.0.3.0.content", .lyricLarger, \.lyricLarger)
                shortcutRow("keys_settings.0.0.2.0.5.0.content", .lyricSmaller, \.lyricSmaller)
                shortcutRow("keys_settings.0.0.2.0.7.0.content", .lyricReset, \.lyricReset)
                Button(tr("keys_settings.0.0.3.2.label")) {
                    engine.enjiResetShortcuts(from: window)
                }
                .disabled(!engine.module_enji_keysChanged)
            } header: {
                Text(verbatim: tr("oko.settings.appShortcuts"))
            } footer: {
                Text(verbatim: tr("keys_settings.0.0.3.0.content"))
                    .foregroundStyle(.secondary)
            }

            if engine.module_enji_globalShortcutsSupported {
                Section {
                    Toggle(tr("keys_settings.0.0.4.if0.0.1.0.0.0.content"), isOn: Binding(
                        get: { engine.module_enji_globalShortcutsEnabled },
                        set: { engine.enjiSetGlobalShortcutsEnabled($0, from: window) }
                    ))
                    if engine.module_enji_globalShortcutsEnabled {
                        globalRow("keys_settings.0.0.4.if0.0.2.if0.0.0.0.0.content", .playPause, \.playPause)
                        globalRow("keys_settings.0.0.4.if0.0.2.if0.0.0.2.0.content", .previousSong, \.previousSong)
                        globalRow("keys_settings.0.0.4.if0.0.2.if0.0.0.4.0.content", .nextSong, \.nextSong)
                        globalRow("keys_settings.0.0.4.if0.0.2.if0.0.0.6.0.content", .volumeUp, \.volumeUp)
                        globalRow("keys_settings.0.0.4.if0.0.2.if0.0.0.8.0.content", .volumeDown, \.volumeDown)
                        globalRow("keys_settings.0.0.4.if0.0.2.if0.0.0.10.0.content", .mute, \.mute)
                        globalRow("keys_settings.0.0.4.if0.0.2.if0.0.0.12.0.content", .nextMode, \.nextMode)
                        if engine.module_enji_netease {
                            globalRow("keys_settings.0.0.4.if0.0.2.if0.0.0.13.if0.1.0.content", .toggleLike, \.toggleLike)
                        }
                        if engine.module_enji_desktopLyricsSupported {
                            globalRow("keys_settings.0.0.4.if0.0.2.if0.0.0.14.if0.1.0.content", .desktopLyrics, \.desktopLyrics)
                        }
                        if engine.module_enji_miniWindowSupported {
                            globalRow("keys_settings.0.0.4.if0.0.2.if0.0.0.15.if0.1.0.content", .miniWindow, \.miniWindow)
                        }
                        Button(tr("keys_settings.0.0.4.if0.0.2.if0.1.2.label")) {
                            engine.enjiResetGlobalShortcuts(from: window)
                        }
                        .disabled(!engine.module_enji_globalKeysChanged)
                    }
                } header: {
                    Text(verbatim: tr("oko.settings.globalShortcuts"))
                } footer: {
                    if engine.module_enji_globalShortcutsEnabled {
                        Text(verbatim: tr("keys_settings.0.0.4.if0.0.2.if0.1.0.content"))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    private func shortcutRow(_ titleKey: String, _ action: App_KeyAction, _ key: KeyPath<App_KeyBindings, String>) -> some View {
        keyRow(titleKey, current: engine.module_enji_keys[keyPath: key], defaultValue: engine.module_enji_defaultKeys[keyPath: key]) {
            engine.enjiResetShortcut(action, from: window)
        } commit: {
            engine.enjiSetShortcut(action, $0, from: window)
        }
    }

    private func globalRow(_ titleKey: String, _ action: App_GlobalKeyAction, _ key: KeyPath<App_GlobalKeyBindings, String>) -> some View {
        keyRow(titleKey, current: engine.module_enji_globalKeys[keyPath: key], defaultValue: engine.module_enji_defaultGlobalKeys[keyPath: key]) {
            engine.enjiResetGlobalShortcut(action, from: window)
        } commit: {
            engine.enjiSetGlobalShortcut(action, $0, from: window)
        }
    }

    private func keyRow(_ titleKey: String, current: String, defaultValue: String, reset: @escaping () -> Void, commit: @escaping (String) -> Void) -> some View {
        LabeledContent(tr(titleKey)) {
            HStack(spacing: OkoLayout.Space.xs) {
                if current != defaultValue {
                    IconButton(title: tr("keys_settings.0.0.1.0.0.2.if0.0.label"), systemImage: "arrow.triangle.2.circlepath", size: 12, action: reset)
                }
                BernShortcutInput(
                    current: current,
                    label: tr(titleKey),
                    labelHidden: true,
                    prompt: tr("bern.shortcut.prompt"),
                    empty: tr("bern.shortcut.none"),
                    commit: commit
                )
            }
        }
    }
}

// MARK: - About Tab

private struct AboutSettingsTab: View {
    @Environment(BernEngine.self) private var engine
    @State private var showLicenses = false
    @State private var showLogs = false

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.2.0"
    }

    var body: some View {
        Form {
            Section {
                HStack(spacing: OkoLayout.Space.md) {
                    BernImage(name: "assets/mark.png", label: "okoPlayer", width: 64, height: 64, fit: .contain, aspect: nil, oneSize: true)
                    VStack(alignment: .leading, spacing: OkoLayout.Space.xxxs) {
                        Text(verbatim: "okoPlayer")
                            .font(.title2.bold())
                        Text(verbatim: BernText.format("oko.about.version", ["version": BernText.arg(version)]))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, OkoLayout.Space.xxs)
            }

            Section {
                LabeledContent(tr("oko.about.iconAuthor"), value: "Okowa0814")
                LabeledContent(tr("oko.about.engine"), value: tr("oko.about.engineValue"))
                Button(tr("oko.about.licenses")) {
                    showLicenses = true
                }
                Button(tr("oko.about.logs")) {
                    showLogs = true
                }
                if engine.module_enji_externalAiAvailable {
                    LabeledContent(tr("settings_identity.0.4.if0.1.label")) {
                        Button(tr("settings_identity.0.4.if0.1.0.3.0.title")) {
                            engine.enjiCopyExternalAiPrompt(from: settingsWindowContext())
                        }
                    }
                }
            } footer: {
                Text(verbatim: tr("oko.about.disclaimer"))
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .sheet(isPresented: $showLicenses) {
            LicensesSheet(onClose: { showLicenses = false })
        }
        .sheet(isPresented: $showLogs) {
            VStack(alignment: .trailing, spacing: 0) {
                Button(tr("oko.done")) { showLogs = false }
                    .keyboardShortcut(.cancelAction)
                    .padding(OkoLayout.Space.sm)
                AppView_runtime_logs_settings()
                    .environment(BernEngine.shared)
                    .environment(settingsWindowContext())
                    .environment(settingsWindowContext().session(App_MainDraft.self))
            }
            .frame(width: 680, height: 520)
        }
    }
}

private struct LicensesSheet: View {
    let onClose: () -> Void
    @State private var text = ""

    var body: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.md) {
            HStack {
                // The button's label, without its ellipsis.
                Text(verbatim: tr("oko.about.licenses").trimmingCharacters(in: CharacterSet(charactersIn: "…")))
                    .font(.headline)
                Spacer()
                Button(tr("oko.done"), action: onClose)
                    .keyboardShortcut(.cancelAction)
            }
            LicenseText(text: text)
        }
        .padding(OkoLayout.Space.xl)
        .frame(width: 640, height: 480)
        .task {
            guard let url = Bundle.main.url(forResource: "Licenses", withExtension: "txt") else { return }
            text = await Task.detached { (try? String(contentsOf: url, encoding: .utf8)) ?? "" }.value
        }
    }
}

/// A text view, which lays out only what shows of a long text and lets it be selected.
private struct LicenseText: NSViewRepresentable {
    let text: String

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSTextView.scrollableTextView()
        if let view = scroll.documentView as? NSTextView {
            view.isEditable = false
            view.font = .monospacedSystemFont(ofSize: NSFont.smallSystemFontSize, weight: .regular)
            view.textColor = .labelColor
            view.textContainerInset = NSSize(width: OkoLayout.Space.xxs, height: OkoLayout.Space.xs)
            view.setAccessibilityLabel(tr("oko.about.licenses"))
        }
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        guard let view = scroll.documentView as? NSTextView, view.string != text else { return }
        view.string = text
    }
}
