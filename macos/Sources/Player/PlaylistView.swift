import SwiftUI

/// The playlist the engine has open, liked songs included.
struct PlaylistView: View {
    let list: App_Playlist
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @State private var width: CGFloat = 1024

    var body: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            header
                .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
                .padding(.top, OkoLayout.pageTop)

            if engine.module_enji_openedLoading, engine.module_enji_openedSongs.isEmpty {
                ProgressView(tr("bern.query.loading"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if engine.module_enji_openedSongs.isEmpty {
                ContentUnavailableView(tr("oko.list.empty"), systemImage: "music.note.list")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                SongTable(
                    songs: engine.module_enji_openedSongs,
                    source: .playlist,
                    removable: engine.module_enji_openedOwned,
                    allLiked: engine.module_enji_likedList?.id == list.id,
                    scrollKey: engine.module_enji_openedScrollKey,
                    locateIndex: engine.module_enji_openedLocateIndex,
                    locateTick: engine.module_enji_openedLocateTick
                )
                if engine.module_enji_openedMore {
                    ProgressView(BernText.format("playlist_page.0.0.else.0.4.if0.0.1.label", [
                        "done": BernText.arg(engine.module_enji_openedLoaded),
                        "total": BernText.arg(engine.module_enji_openedTotal),
                    ]))
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, OkoLayout.Space.xs)
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }

    private var header: some View {
        SongListHeader(
            cover: list.cover.url,
            title: BernText.text(list.name),
            meta: BernText.text(engine.module_enji_openedMeta),
            description: BernText.text(engine.module_enji_openedDescription),
            loading: engine.module_enji_openedLoading,
            play: { engine.enjiPlay(.playlist, 0, from: window) },
            shuffle: { engine.enjiShuffle(.playlist, from: window) }
        ) {
            if !engine.module_enji_openedOwner.isEmpty {
                Button {
                    engine.enjiOpenUser(engine.module_enji_openedOwnerId, from: window)
                } label: {
                    Text(verbatim: BernText.text(engine.module_enji_openedOwner))
                        .font(.title3)
                        .foregroundStyle(Color.okoAccent)
                }
                .buttonStyle(.plain)
                .disabled(engine.module_enji_openedOwnerId <= 0)
            }
        } more: {
            Picker(tr("playlist_actions.0.2.label"), selection: Binding(get: { engine.module_enji_order }, set: { engine.enjiSetOrder($0, from: window) })) {
                ForEach(App_SongOrder.allCases, id: \.self) { order in
                    Text(verbatim: order.bernLabel).tag(order)
                }
            }
            Toggle(tr("oko.reverseOrder"), isOn: Binding(get: { engine.module_enji_orderReversed }, set: { engine.enjiSetOrderReversed($0, from: window) }))
            if engine.module_enji_openedHasCurrent {
                Button(tr("locate_current_button.0.else.0.label"), systemImage: "scope") {
                    engine.enjiLocateCurrentInPlaylist(from: window)
                }
            }
            if engine.module_enji_openedOwned {
                Button(tr("playlist_actions.0.5.if0.0.label"), systemImage: "square.and.pencil") {
                    engine.enjiBeginEditPlaylist(from: window)
                }
                .disabled(engine.module_enji_openedLoading)
            }
        }
    }
}

/// Today's recommended songs.
struct DailyPage: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @State private var width: CGFloat = 1024

    var body: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            SongListHeader(
                cover: engine.module_recommend_daily.first?.cover.url ?? "",
                title: tr("oko.home.daily"),
                meta: Date.now.formatted(.dateTime.month().day().weekday(.wide).locale(appLocale)),
                description: tr("oko.home.dailyNote"),
                loading: !engine.module_recommend_hasDaily,
                play: { engine.enjiPlay(.daily, 0, from: window) },
                shuffle: { engine.enjiShuffle(.daily, from: window) }
            )
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)

            if !engine.module_recommend_hasDaily {
                if engine.module_recommend_loading {
                    ProgressView(tr("bern.query.loading"))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ContentUnavailableView(tr("oko.list.empty"), systemImage: "music.note.list")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                SongTable(songs: engine.module_recommend_daily, source: .daily, scrollKey: "daily")
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .onAppear { engine.enjiEnsureOnline(from: window) }
    }
}

struct SongListHeader<Owner: View, More: View>: View {
    let cover: String
    let title: String
    let meta: String
    let description: String
    let loading: Bool
    let play: () -> Void
    let shuffle: () -> Void
    @ViewBuilder var owner: Owner
    @ViewBuilder var more: More

    var body: some View {
        HStack(alignment: .center, spacing: OkoLayout.Space.lg) {
            CoverView(url: cover, side: OkoLayout.heroCover, corner: OkoLayout.Radius.lg)
                .shadow(color: .black.opacity(0.18), radius: 12, y: 6)
            VStack(alignment: .leading, spacing: OkoLayout.Space.xxs) {
                Text(verbatim: title)
                    .font(.largeTitle.bold())
                    .lineLimit(2)
                    .accessibilityAddTraits(.isHeader)
                owner
                if !meta.isEmpty {
                    Text(verbatim: meta).font(.callout).foregroundStyle(.secondary)
                }
                if !description.isEmpty {
                    Text(verbatim: description)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .help(description)
                }
                GlassEffectContainer {
                    HStack(spacing: OkoLayout.Space.sm) {
                        Button(tr("oko.play"), systemImage: "play.fill", action: play)
                            .buttonStyle(.glassProminent)
                            .tint(.okoFill)
                        Button(tr("playlist_actions.0.1.label"), systemImage: "shuffle", action: shuffle)
                            .okoGlassButton()
                        if More.self != EmptyView.self {
                            Menu {
                                more
                            } label: {
                                Label(tr("playlist_actions.0.6.if0.0.label"), systemImage: "ellipsis")
                                    .labelStyle(.iconOnly)
                            }
                            .menuStyle(.button)
                            .okoGlassButton()
                            .menuIndicator(.hidden)
                            .buttonBorderShape(.circle)
                            .fixedSize()
                            .help(tr("playlist_actions.0.6.if0.0.label"))
                        }
                    }
                    .controlSize(.large)
                    .disabled(loading)
                }
                .padding(.top, OkoLayout.Space.xs)
            }
            Spacer(minLength: 0)
        }
    }
}

extension SongListHeader where Owner == EmptyView, More == EmptyView {
    init(cover: String, title: String, meta: String, description: String, loading: Bool, play: @escaping () -> Void, shuffle: @escaping () -> Void) {
        self.init(cover: cover, title: title, meta: meta, description: description, loading: loading, play: play, shuffle: shuffle) {
            EmptyView()
        } more: {
            EmptyView()
        }
    }
}
