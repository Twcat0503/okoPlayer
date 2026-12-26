import SwiftUI

/// A tall card with a caption above it and a title band along its foot.
private struct FeatureCard<Art: View>: View {
    let caption: String
    let title: String
    let subtitle: String
    let fill: Color
    /// The title band along the foot.
    var band: Color = .black.opacity(0.45)
    var ink: Color = .white
    let action: () -> Void
    @ViewBuilder var art: Art

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: caption)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Button(action: action) {
                fill
                    .aspectRatio(0.8, contentMode: .fit)
                    .overlay { art.foregroundStyle(ink) }
                    .overlay(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verbatim: title).font(.headline).lineLimit(1)
                            Text(verbatim: subtitle).font(.caption).opacity(0.85).lineLimit(1)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(.white)
                        .background(band)
                    }
                    .clipShape(.rect(cornerRadius: 14, style: .continuous))
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: "\(title), \(subtitle)"))
        }
        .frame(maxWidth: .infinity)
    }
}

/// Today's date on the card; a click lists the daily songs, the round button plays them.
struct DailyCard: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route

    var body: some View {
        let today = Date.now
        let month = today.formatted(.dateTime.month(.wide).locale(appLocale))
        let weekday = today.formatted(.dateTime.weekday(.wide).locale(appLocale))
        FeatureCard(
            caption: tr("oko.home.dailyCaption"),
            title: tr("oko.home.daily"),
            subtitle: tr("oko.home.dailyNote"),
            fill: .okoFill,
            band: Color(.sRGB, red: 0.54, green: 0.08, blue: 0.24),
            action: { Navigator(engine: engine, window: window, shell: shell, route: route).open(.home, screen: .daily) }
        ) {
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: String(format: tr("oko.date.joined"), month, weekday))
                    .font(.subheadline.bold())
                    .lineLimit(1)
                Text(verbatim: Calendar.current.component(.day, from: today).formatted(.number.locale(appLocale)))
                    .font(.system(size: 84, weight: .bold))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Spacer()
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .overlay(alignment: .bottomLeading) {
            Button {
                engine.enjiPlay(.daily, 0, from: window)
            } label: {
                Image(systemName: "play.fill")
                    .foregroundStyle(Color.okoFill)
                    .frame(width: 36, height: 36)
                    .background(.white, in: .circle)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .disabled(!engine.module_recommend_hasDaily)
            .accessibilityLabel(tr("oko.home.playDaily"))
            .help(tr("oko.home.playDaily"))
            .padding(.leading, 16)
            .padding(.bottom, 70)
        }
    }
}

struct FmCard: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        FeatureCard(
            caption: tr("oko.home.fmCaption"),
            title: tr("oko.fm"),
            subtitle: tr("oko.home.fmNote"),
            fill: Color(.sRGB, red: 0.11, green: 0.20, blue: 0.38),
            action: { engine.enjiPlayFm(from: window) }
        ) {
            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.system(size: 64))
                .padding(.bottom, 44)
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

    /// What the player was doing when the wait began.
    private struct Wait {
        let song: Int64
        let fm: Bool
        let error: Int64
    }

    /// The parts of the engine's state that can end a wait.
    private struct Progress: Equatable {
        let liked: Bool
        let song: Int64
        let fm: Bool
        let error: Int64
    }

    var body: some View {
        FeatureCard(
            caption: tr("oko.home.heartCaption"),
            title: tr("oko.home.heart"),
            subtitle: tr("oko.liked"),
            fill: Color(.sRGB, red: 0.98, green: 0.82, blue: 0.87),
            band: Color(.sRGB, red: 0.54, green: 0.12, blue: 0.27),
            ink: .okoFill,
            action: start
        ) {
            Image(systemName: "heart.fill")
                .font(.system(size: 84))
                .padding(.bottom, 44)
                .accessibilityHidden(true)
        }
        .disabled(engine.module_enji_likedList == nil)
        .onChange(of: progress) { advance() }
        .task(id: attempts) {
            // Liked songs that have not started by now are not going to.
            try? await Task.sleep(for: .seconds(15))
            if !Task.isCancelled {
                wait = nil
            }
        }
    }

    /// Only read while waiting, so the queue is not walked otherwise.
    private var progress: Progress? {
        guard wait != nil else { return nil }
        return Progress(liked: playsLiked, song: engine.module_enji_currentId, fm: engine.module_enji_fm, error: engine.module_enji_errorKey)
    }

    /// Whether the queue is the liked list, with one of its songs current.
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
            // It failed, or something else was started meanwhile.
            self.wait = nil
        }
    }
}

/// The first recommended playlist, shown large.
struct PickCard: View {
    let list: App_Playlist
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route

    var body: some View {
        FeatureCard(
            caption: tr("oko.home.picks"),
            title: BernText.text(list.name),
            subtitle: BernText.text(list.detail),
            fill: Color(.sRGB, red: 0.14, green: 0.34, blue: 0.47),
            action: { Navigator(engine: engine, window: window, shell: shell, route: route).openPlaylist(list) }
        ) {
            if !list.cover.url.isEmpty {
                BernImage(url: list.cover.url, label: nil, width: nil, height: nil, fit: .cover, aspect: nil, covers: true, decodeMax: 320)
                    .accessibilityHidden(true)
            }
        }
        .contextMenu {
            Button(tr("playlist_card.0.0.if0.0.1.0.label"), systemImage: "play.fill") {
                engine.enjiPlayPlaylist(list.id, from: window)
            }
        }
    }
}

/// Takes the place of the personal cards while signed out.
struct SignInPrompt: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: "person.crop.circle")
                .font(.system(size: 34))
                .foregroundStyle(Color.okoAccent)
                .accessibilityHidden(true)
            Text(verbatim: tr("oko.home.signInTitle")).font(.title2.bold())
            Text(verbatim: tr("oko.home.signInNote")).foregroundStyle(.secondary)
            Button(tr("account.0.else.0.label")) { engine.enjiSignIn(from: window) }
                .buttonStyle(.glassProminent)
                .tint(.okoFill)
                .controlSize(.large)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.fill.quaternary, in: .rect(cornerRadius: 14, style: .continuous))
    }
}
