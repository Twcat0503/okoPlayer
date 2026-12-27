import SwiftUI

/// A tall card with artwork and a title band along its foot, aligned to the 4pt grid.
private struct FeatureCard<Art: View>: View {
    let title: String
    let subtitle: String
    let fill: Color
    var band: Color = .black.opacity(0.45)
    var ink: Color = .white
    let action: () -> Void
    @ViewBuilder var art: Art

    var body: some View {
        Button(action: action) {
            fill
                .aspectRatio(0.86, contentMode: .fit)
                .overlay { art.foregroundStyle(ink) }
                .overlay(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: OkoLayout.Space.xxxs) {
                        Text(verbatim: title).font(.headline).lineLimit(1)
                        Text(verbatim: subtitle).font(.caption).opacity(0.85).lineLimit(1)
                    }
                    .padding(OkoLayout.Space.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(.white)
                    .background(band)
                }
                .clipShape(.rect(cornerRadius: OkoLayout.Radius.lg, style: .continuous))
                .contentShape(.rect)
        }
        .buttonStyle(TileButtonStyle())
        .accessibilityLabel(Text(verbatim: "\(title), \(subtitle)"))
        .frame(maxWidth: .infinity)
    }
}

/// Today's date on the card; a click lists the daily songs, the round button plays them.
struct DailyCard: View {
    private static let playSide: CGFloat = 32

    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route

    var body: some View {
        let today = Date.now
        let month = today.formatted(.dateTime.month(.wide).locale(appLocale))
        let weekday = today.formatted(.dateTime.weekday(.wide).locale(appLocale))
        FeatureCard(
            title: tr("oko.home.daily"),
            subtitle: tr("oko.home.dailyNote"),
            fill: .okoFill,
            band: Color(.sRGB, red: 0.54, green: 0.08, blue: 0.24),
            action: { Navigator(engine: engine, window: window, shell: shell, route: route).open(.home, screen: .daily) }
        ) {
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: String(format: tr("oko.date.joined"), month, weekday))
                    .font(.callout.bold())
                    .lineLimit(1)
                Text(verbatim: Calendar.current.component(.day, from: today).formatted(.number.locale(appLocale)))
                    .font(.system(size: 72, weight: .bold))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding([.horizontal, .top], OkoLayout.Space.md)
            // The play button's room: on a small card the date shrinks instead of meeting it.
            .padding(.bottom, OkoLayout.Space.huge + Self.playSide)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .overlay(alignment: .bottomLeading) {
            Button {
                engine.enjiPlay(.daily, 0, from: window)
            } label: {
                Image(systemName: "play.fill")
                    .foregroundStyle(Color.okoFill)
                    .frame(width: Self.playSide, height: Self.playSide)
                    .background(.white, in: .circle)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .disabled(!engine.module_recommend_hasDaily)
            .accessibilityLabel(tr("oko.home.playDaily"))
            .help(tr("oko.home.playDaily"))
            .padding(.leading, OkoLayout.Space.sm)
            .padding(.bottom, OkoLayout.Space.huge)
        }
    }
}

/// NetEase Private Radar fixed playlist (`3136952023`).
struct RadarCard: View {
    static let playlistId: Int64 = 3_136_952_023
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route

    var body: some View {
        FeatureCard(
            title: tr("oko.home.radar"),
            subtitle: tr("oko.home.radarNote"),
            fill: Color(.sRGB, red: 0.36, green: 0.24, blue: 0.55),
            action: {
                let list = App_Playlist(
                    id: Self.playlistId,
                    name: tr("oko.home.radar"),
                    cover: App_MediaSource(url: ""),
                    detail: tr("oko.home.radarNote"),
                    owned: false,
                    liked: false
                )
                Navigator(engine: engine, window: window, shell: shell, route: route).openPlaylist(list)
            }
        ) {
            Image(systemName: "sparkles")
                .font(.system(size: 56))
                .padding(.bottom, OkoLayout.Space.xxxl)
                .accessibilityHidden(true)
        }
        .contextMenu {
            Button(tr("playlist_card.0.0.if0.0.1.0.label"), systemImage: "play.fill") {
                engine.enjiPlayPlaylist(Self.playlistId, from: window)
            }
        }
    }
}

struct FmCard: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        FeatureCard(
            title: tr("oko.fm"),
            subtitle: tr("oko.home.fmNote"),
            fill: Color(.sRGB, red: 0.11, green: 0.20, blue: 0.38),
            action: { engine.enjiPlayFm(from: window) }
        ) {
            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.system(size: 56))
                .padding(.bottom, OkoLayout.Space.xxxl)
                .accessibilityHidden(true)
        }
    }
}

struct HeartCard: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    /// Set while the liked songs load, so heart mode can start once one of them plays.
    @State private var wait: Wait?
    @State private var attempts = 0

    private struct Wait {
        let song: Int64
        let fm: Bool
        let error: Int64
    }

    private struct Progress: Equatable {
        let liked: Bool
        let song: Int64
        let fm: Bool
        let error: Int64
    }

    var body: some View {
        FeatureCard(
            title: tr("oko.home.heart"),
            subtitle: tr("oko.liked"),
            fill: Color(.sRGB, red: 0.98, green: 0.82, blue: 0.87),
            band: Color(.sRGB, red: 0.54, green: 0.12, blue: 0.27),
            ink: .okoFill,
            action: start
        ) {
            Image(systemName: "heart.fill")
                .font(.system(size: 64))
                .padding(.bottom, OkoLayout.Space.xxxl)
                .accessibilityHidden(true)
        }
        .disabled(engine.module_enji_likedList == nil)
        .onChange(of: progress) { advance() }
        .task(id: attempts) {
            try? await Task.sleep(for: .seconds(15))
            if !Task.isCancelled {
                wait = nil
            }
        }
    }

    private var progress: Progress? {
        guard wait != nil else { return nil }
        return Progress(liked: playsLiked, song: engine.module_enji_currentId, fm: engine.module_enji_fm, error: engine.module_enji_errorKey)
    }

    private var playsLiked: Bool {
        guard let liked = engine.module_enji_likedList, engine.module_enji_opened?.id == liked.id,
              HeartMode.canStart(engine)
        else { return false }
        let songs = Set(engine.module_enji_openedSongs.map(\.id))
        return songs.contains(engine.module_enji_currentId) && engine.module_enji_queue.allSatisfy { songs.contains($0.id) }
    }

    private func start() {
        guard let liked = engine.module_enji_likedList else { return }
        if playsLiked {
            wait = nil
            HeartMode.start(engine, from: window)
        } else {
            wait = Wait(song: engine.module_enji_currentId, fm: engine.module_enji_fm, error: engine.module_enji_errorKey)
            attempts += 1
            engine.enjiPlayPlaylist(liked.id, from: window)
        }
    }

    private func advance() {
        guard let wait else { return }
        if playsLiked {
            self.wait = nil
            HeartMode.start(engine, from: window)
        } else if engine.module_enji_errorKey != wait.error
            || (engine.module_enji_fm && !wait.fm)
            || engine.module_enji_currentId != wait.song {
            self.wait = nil
        }
    }
}

/// Takes the place of the personal cards while signed out.
struct SignInPrompt: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.sm) {
            Image(systemName: "person.crop.circle")
                .font(.system(size: 32))
                .foregroundStyle(Color.okoAccent)
                .accessibilityHidden(true)
            Text(verbatim: tr("oko.home.signInTitle")).font(.title2.bold())
            Text(verbatim: tr("oko.home.signInNote")).foregroundStyle(.secondary)
            Button(tr("account.0.else.0.label")) { engine.enjiSignIn(from: window) }
                .buttonStyle(.glassProminent)
                .tint(.okoFill)
                .controlSize(.large)
        }
        .padding(OkoLayout.Space.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.fill.quaternary, in: .rect(cornerRadius: OkoLayout.Radius.lg, style: .continuous))
    }
}
