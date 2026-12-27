import SwiftUI

/// Native macOS album page with pinned cover header and native `Table`.
struct OkoAlbumPage: View {
    let album: App_Album
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @State private var width: CGFloat = 1024

    var body: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            SongListHeader(
                cover: album.cover.url,
                title: BernText.text(album.name),
                meta: BernText.text(engine.module_enji_albumMeta),
                description: BernText.text(engine.module_enji_albumDescription),
                loading: engine.module_enji_albumLoading,
                play: { engine.enjiPlay(.album, 0, from: window) },
                shuffle: { engine.enjiShuffle(.album, from: window) }
            ) {
                if !engine.module_enji_albumArtist.isEmpty {
                    Button {
                        engine.enjiOpenArtist(album.artistId, from: window)
                    } label: {
                        Text(verbatim: BernText.text(engine.module_enji_albumArtist))
                            .font(.title3)
                            .foregroundStyle(Color.okoAccent)
                    }
                    .buttonStyle(.plain)
                    .disabled(album.artistId <= 0)
                }
            } more: {
                EmptyView()
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)

            if engine.module_enji_albumLoading, engine.module_enji_albumSongs.isEmpty {
                ProgressView(tr("bern.query.loading"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if engine.module_enji_albumSongs.isEmpty {
                ContentUnavailableView(tr("oko.list.empty"), systemImage: "music.note.list")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                SongTable(
                    songs: engine.module_enji_albumSongs,
                    source: .album,
                    showCover: false,
                    showAlbum: false,
                    scrollKey: engine.module_enji_albumScrollKey
                )
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }
}

/// Native macOS Charts page with adaptive 4pt-grid playlist cards.
struct OkoChartsPage: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @State private var width: CGFloat = 1024

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OkoLayout.Space.lg) {
                Text(verbatim: tr("charts_page.0.0.else.0.0.0.content"))
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)

                if engine.module_charts_loading, engine.module_charts_charts.isEmpty {
                    ProgressView(tr("bern.query.loading"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, OkoLayout.Space.xxl)
                } else if engine.module_charts_charts.isEmpty {
                    ContentUnavailableView(tr("oko.home.empty"), systemImage: "chart.bar")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, OkoLayout.Space.xxl)
                } else {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: OkoLayout.Grid.tileMinWidth, maximum: OkoLayout.Grid.tileMaxWidth), spacing: OkoLayout.gridGutter, alignment: .top)],
                        alignment: .leading,
                        spacing: OkoLayout.Space.lg
                    ) {
                        ForEach(engine.module_charts_charts, id: \.id) { list in
                            PlaylistTile(list: list)
                        }
                    }
                }
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)
            .padding(.bottom, OkoLayout.pageBottom)
            .bernScrollRestoreContent()
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .bernScrollRestore("charts", axis: .vertical, hasPosition: false)
        .onAppear {
            engine.chartsEnsureLoaded(from: window)
            engine.enjiEnsureOnline(from: window)
        }
    }
}

/// Native macOS History page using `SongTable` keyed by `played.key`.
struct OkoHistoryPage: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @State private var width: CGFloat = 1024

    private var mappedSongs: [App_Song] {
        engine.module_enji_history.map { played in
            var copy = played.song
            copy.index = played.key
            return copy
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            HStack(alignment: .firstTextBaseline, spacing: OkoLayout.Space.sm) {
                Text(verbatim: tr("history_page.0.else.0.0.2.0.content"))
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if engine.module_enji_hasHistory {
                    Button(tr("history_page.0.else.0.0.2.2.if0.0.label")) {
                        engine.enjiClearHistory(from: window)
                    }
                    .okoGlassButton()
                }
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)

            if engine.module_enji_hasHistory {
                SongTable(songs: mappedSongs, source: .history, scrollKey: "history") { song in
                    engine.enjiRemoveHistory(song.index, from: window)
                }
            } else {
                ContentUnavailableView(tr("history_page.0.else.0.0.3.else.0.1.1.content"), systemImage: "clock")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .onAppear { engine.enjiEnsureHistory(from: window) }
    }
}

/// Native macOS Local Music page with glass actions and `SongTable`.
struct OkoLocalPage: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_MainDraft.self) private var main
    @State private var width: CGFloat = 1024

    var body: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            header
                .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
                .padding(.top, OkoLayout.pageTop)

            if engine.module_enji_hasLocal {
                SongTable(songs: engine.module_enji_local, source: .local, scrollKey: "local")
            } else if !engine.module_enji_scanning {
                ContentUnavailableView {
                    Label(tr("local_page.0.else.0.0.4.if1.0.1.1.content"), systemImage: "folder")
                } description: {
                    Text(verbatim: tr("local_page.0.else.0.0.4.if1.0.1.3.content"))
                } actions: {
                    HStack(spacing: OkoLayout.Space.sm) {
                        Button(tr("local_page.0.else.0.0.4.if1.0.1.2.if1.0.0.label"), systemImage: "magnifyingglass") {
                            engine.enjiAutoScanLocal(from: window)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(.okoFill)
                        Button(tr("local_page.0.else.0.0.4.if1.0.1.2.if1.0.1.label"), systemImage: "folder") {
                            pickFolder()
                        }
                        .okoGlassButton()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ProgressView(progressText ?? "")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .onAppear { engine.enjiEnsureLocal(true, from: window) }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            HStack(alignment: .firstTextBaseline, spacing: OkoLayout.Space.sm) {
                VStack(alignment: .leading, spacing: OkoLayout.Space.xxs) {
                    Text(verbatim: tr("local_page.0.else.0.0.2.0.0.content"))
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    if engine.module_enji_hasLocal {
                        let meta = engine.module_enji_localHours > 0
                            ? BernText.format("local_page.0.else.0.0.2.0.1.if0.0.content", [
                                "count": BernText.arg(engine.module_enji_localCount),
                                "hours": BernText.arg(engine.module_enji_localHours),
                                "minutes": BernText.arg(engine.module_enji_localMinutes),
                            ])
                            : BernText.format("local_page.0.else.0.0.2.0.1.if1.0.content", [
                                "count": BernText.arg(engine.module_enji_localCount),
                                "minutes": BernText.arg(engine.module_enji_localMinutes),
                            ])
                        Text(verbatim: meta)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                // With nothing to list yet, the middle of the page shows this instead.
                if let progressText, engine.module_enji_hasLocal || !engine.module_enji_scanning {
                    HStack(spacing: OkoLayout.Space.xs) {
                        ProgressView()
                            .controlSize(.small)
                            .accessibilityHidden(true)
                        Text(verbatim: progressText)
                            .font(.callout)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            if engine.module_enji_hasLocal {
                GlassEffectContainer {
                    HStack(spacing: OkoLayout.Space.xs) {
                        Button(tr("local_page.0.else.0.0.4.if0.0.0.0.label"), systemImage: "play.fill") {
                            engine.enjiPlay(.local, 0, from: window)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(.okoFill)

                        Button(tr("local_page.0.else.0.0.4.if0.0.0.1.if0.0.label"), systemImage: "plus") {
                            pickFolder()
                        }
                        .okoGlassButton()

                        Button(tr("local_page.0.else.0.0.4.if0.0.0.1.if0.1.if0.0.label"), systemImage: "magnifyingglass") {
                            engine.enjiAutoScanLocal(from: window)
                        }
                        .okoGlassButton()

                        Menu {
                            Picker(tr("local_page.0.else.0.0.4.if0.0.0.2.label"), selection: Binding(get: { engine.module_enji_order }, set: { engine.enjiSetOrder($0, from: window) })) {
                                ForEach(App_SongOrder.allCases, id: \.self) { order in
                                    Text(verbatim: order.bernLabel).tag(order)
                                }
                            }
                            Toggle(tr("oko.reverseOrder"), isOn: Binding(get: { engine.module_enji_orderReversed }, set: { engine.enjiSetOrderReversed($0, from: window) }))
                        } label: {
                            Text(verbatim: engine.module_enji_order.bernLabel)
                        }
                        .menuStyle(.button)
                        .okoGlassButton()

                        Button {
                            engine.enjiRescan(from: window)
                        } label: {
                            Label(tr("local_page.0.else.0.0.4.if0.0.0.4.label"), systemImage: "arrow.clockwise")
                                .labelStyle(.iconOnly)
                        }
                        .okoGlassButton()
                        .help(tr("local_page.0.else.0.0.4.if0.0.0.4.label"))
                    }
                }
            }
        }
    }

    /// What the scan or the matching behind it has got to.
    private var progressText: String? {
        if engine.module_enji_scanning {
            return engine.module_enji_scanTotal > 0
                ? BernText.format("local_page.0.else.0.0.2.2.if0.0.label", [
                    "done": BernText.arg(engine.module_enji_scanDone),
                    "total": BernText.arg(engine.module_enji_scanTotal),
                ])
                : tr("local_page.0.else.0.0.2.2.if1.0.label")
        }
        guard engine.module_enji_autoMatching else { return nil }
        return BernText.format("local_page.0.else.0.0.2.2.if2.0.label", [
            "done": BernText.arg(engine.module_enji_matchDone),
            "total": BernText.arg(engine.module_enji_matchTotal),
        ])
    }

    private func pickFolder() {
        BernFiles.pick("folder") { url in
            main.folder = App_MediaSource(url: url.absoluteString)
            engine.enjiAddFolder(main.folder, from: window)
        }
    }
}
