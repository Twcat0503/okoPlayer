import SwiftUI

/// Native macOS Account page matching `2-album-account-dark.png`.
struct OkoAccountPage: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @Environment(App_MainDraft.self) private var main
    @Environment(App_ShellDraft.self) private var shell
    @Environment(PlayerRoute.self) private var route
    @State private var width: CGFloat = 1024

    private var navigator: Navigator {
        Navigator(engine: engine, window: window, shell: shell, route: route)
    }

    var body: some View {
        Group {
            switch navigator.shelf {
            case .topSongs:
                SongShelfScreen(
                    title: tr("oko.account.mostPlayed"),
                    songs: engine.module_enji_topSongs,
                    source: .top,
                    scrollKey: shelfScrollKey(engine.module_enji_accountScrollKey, .topSongs),
                    width: width
                ) {
                    rangePicker
                }
            case .created:
                playlists(tr("oko.section.created"), engine.module_enji_created, .created)
            case .collected:
                playlists(tr("oko.section.collected"), engine.module_enji_collected, .collected)
            default:
                overview
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }

    private func playlists(_ title: String, _ lists: [App_Playlist], _ shelf: PlayerRoute.Shelf) -> some View {
        TileShelfScreen(
            title: title,
            count: lists.count,
            scrollKey: shelfScrollKey(engine.module_enji_accountScrollKey, shelf),
            width: width
        ) {
            ForEach(lists, id: \.id) { list in
                PushedPlaylistTile(list: list)
            }
        }
    }

    private var overview: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OkoLayout.sectionGap) {
                hero
                if let profile = engine.module_enji_profile {
                    if OkoLayout.Breakpoint.of(width: width) == .compact {
                        stats(profile)
                    }
                    if profile.levelGoal != "0", !profile.levelGoal.isEmpty {
                        level(profile)
                    }
                }
                if engine.module_enji_hasTopSongs {
                    topSongs
                }
                if engine.module_enji_hasListenYears {
                    years
                }
                if !engine.module_enji_created.isEmpty {
                    PlaylistShelf(title: tr("oko.section.created"), lists: engine.module_enji_created, width: width) {
                        navigator.open(.created)
                    }
                }
                if !engine.module_enji_collected.isEmpty {
                    PlaylistShelf(title: tr("oko.section.collected"), lists: engine.module_enji_collected, width: width) {
                        navigator.open(.collected)
                    }
                }
                if engine.module_enji_hasMedals {
                    medals
                }
                accountsSection
            }
            .padding(.horizontal, OkoLayout.horizontalMargin(for: width))
            .padding(.top, OkoLayout.pageTop)
            .padding(.bottom, OkoLayout.pageBottom)
            .bernScrollRestoreContent()
        }
        .bernScrollRestore(engine.module_enji_accountScrollKey, axis: .vertical, hasPosition: false)
    }

    private var rangePicker: some View {
        Picker(tr("account_top.0.0.else.0.2.label"), selection: Binding(
            get: { engine.module_enji_topRange },
            set: { engine.enjiSetTopRange($0, from: window) }
        )) {
            ForEach(App_TopRange.allCases, id: \.self) { range in
                Text(verbatim: range.bernLabel).tag(range)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
    }

    private var hero: some View {
        HStack(alignment: .center, spacing: OkoLayout.Space.lg) {
            CoverView(url: engine.module_enji_avatar.url, side: OkoLayout.accountAvatar, corner: OkoLayout.accountAvatar / 2)
            VStack(alignment: .leading, spacing: OkoLayout.Space.xs) {
                Text(verbatim: engine.module_enji_nickname)
                    .font(.largeTitle.bold())
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                if let profile = engine.module_enji_profile {
                    identity(profile)
                }
                GlassEffectContainer {
                    HStack(spacing: OkoLayout.Space.sm) {
                        Button(tr("oko.account.editProfile"), systemImage: "pencil") {
                            engine.enjiBeginEditProfile(from: window)
                        }
                        .okoGlassButton()
                        Button(tr("oko.account.changeAvatar"), systemImage: "photo") {
                            BernFiles.pick(".webp .gif .png .jpg .jpeg") { url in
                                main.avatarFile = App_MediaSource(url: url.absoluteString)
                                engine.enjiUploadAvatar(main.avatarFile, from: window)
                            }
                        }
                        .okoGlassButton()
                    }
                    .disabled(engine.module_enji_accountBusy)
                }
                if engine.module_enji_accountBusy || !engine.module_enji_accountNotice.isEmpty {
                    HStack(spacing: OkoLayout.Space.xs) {
                        if engine.module_enji_accountBusy {
                            ProgressView()
                                .controlSize(.small)
                                .accessibilityLabel(tr("bern.query.loading"))
                        }
                        Text(verbatim: BernText.text(engine.module_enji_accountNotice))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
            }
            Spacer(minLength: OkoLayout.Space.md)
            if let profile = engine.module_enji_profile, OkoLayout.Breakpoint.of(width: width) != .compact {
                stats(profile)
                    .fixedSize()
            }
        }
    }

    @ViewBuilder private func identity(_ profile: App_Profile) -> some View {
        HStack(spacing: OkoLayout.Space.xs) {
            let level = BernText.format("account_hero.0.0.1.3.then.0.0.0.0.content", ["level": BernText.arg(profile.level)])
            let joined = "\(tr("account_page.0.else.0.0.3.then.0.0.2.0.0.1.content")) \(profile.years) \(tr("account_page.0.else.0.0.3.then.0.0.2.0.0.0.1.content"))"
            Text(verbatim: "\(level)・\(joined)")
            if !profile.vipUntil.isEmpty {
                vip(profile)
            }
        }
        .font(.callout)
        .foregroundStyle(.secondary)
        Text(verbatim: [
            BernText.format("account_hero.0.0.1.3.then.2.0.content", ["n": BernText.arg(profile.follows)]),
            BernText.format("account_hero.0.0.1.3.then.2.1.content", ["n": BernText.arg(profile.fans)]),
            BernText.format("account_hero.0.0.1.3.then.2.2.content", ["n": BernText.arg(profile.events)]),
            "\(tr("account_page.0.else.0.0.3.then.0.1.2.0.0.1.content")) \(profile.artists)",
        ].joined(separator: "・"))
            .font(.callout)
            .foregroundStyle(.secondary)
        if !profile.signature.isEmpty {
            Text(verbatim: BernText.text(profile.signature))
                .font(.callout)
                .lineLimit(3)
                .help(profile.signature)
        }
    }

    private func vip(_ profile: App_Profile) -> some View {
        let name = tr("account_hero.0.0.1.3.then.0.1.if0.0.label")
        return HStack(spacing: OkoLayout.Space.xxs) {
            if profile.vipBadge.url.isEmpty {
                Text(verbatim: name)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.okoAccent)
            } else {
                BernImage(url: profile.vipBadge.url, label: name, width: 44, height: 18, fit: .contain, aspect: nil, oneSize: true)
            }
            Text(verbatim: BernText.format("account_hero.0.0.1.3.then.0.1.if0.1.content", ["date": BernText.arg(profile.vipUntil)]))
                .font(.caption)
        }
    }

    private func stats(_ profile: App_Profile) -> some View {
        HStack(spacing: OkoLayout.Space.xl) {
            statItem(value: profile.songs, label: tr("oko.account.stats.songs"))
            statItem(value: "\(profile.hours) \(tr("account_page.0.else.0.0.3.then.0.0.0.0.0.0.1.content"))", label: tr("oko.account.stats.hours"))
            statItem(value: profile.ownPlaylists, label: tr("oko.account.stats.playlists"))
        }
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: OkoLayout.Space.xxxs) {
            Text(verbatim: value)
                .font(.title2.bold())
                .monospacedDigit()
            Text(verbatim: label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private func level(_ profile: App_Profile) -> some View {
        let count = BernText.format("account_page.0.else.0.0.3.then.1.if0.0.0.0.2.content", ["now": BernText.arg(profile.levelSongs), "goal": BernText.arg(profile.levelGoal)])
        let name = BernText.format("account_page.0.else.0.0.3.then.1.if0.0.0.0.0.content", ["level": BernText.arg(profile.level)])
        return HStack(spacing: OkoLayout.Space.sm) {
            Text(verbatim: name)
                .font(.callout.weight(.semibold))
            ProgressView(value: min(max(profile.levelProgress, 0), 1))
                .tint(.okoAccent)
                .frame(maxWidth: 240)
                .accessibilityLabel(name)
                .accessibilityValue(count)
            Text(verbatim: count)
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
    }

    private var topSongs: some View {
        VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
            HStack(alignment: .firstTextBaseline, spacing: OkoLayout.Space.sm) {
                Text(verbatim: tr("oko.account.mostPlayed"))
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                rangePicker
                Spacer()
                if engine.module_enji_topSongs.count > 6 {
                    Button {
                        navigator.open(.topSongs)
                    } label: {
                        HStack(spacing: OkoLayout.Space.xxs) {
                            Text(verbatim: BernText.format("oko.seeAll", ["n": BernText.arg(Int64(engine.module_enji_topSongs.count))]))
                            Image(systemName: "chevron.right").font(.caption.weight(.semibold))
                        }
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(Color.okoAccent)
                }
            }
            CompactSongGrid(songs: engine.module_enji_topSongs, source: .top, width: width)
        }
    }

    private var years: some View {
        VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
            ShelfHeader(title: tr("account_years.0.0.0.content"))
            VStack(spacing: OkoLayout.Space.xs) {
                ForEach(engine.module_enji_listenYears, id: \.year) { year in
                    if year.hasReport, engine.module_enji_annualReport {
                        let report = BernText.format("account_years.0.1.0.0.0.if0.0.label", ["year": BernText.arg(year.name)])
                        Button {
                            engine.enjiOpenReport(year.year, from: window)
                        } label: {
                            yearRow(year, opens: true)
                        }
                        .buttonStyle(.plain)
                        .help(report)
                        .accessibilityHint(report)
                    } else {
                        yearRow(year, opens: false)
                            .accessibilityElement(children: .combine)
                    }
                }
            }
            .frame(maxWidth: 560)
        }
    }

    private func yearRow(_ year: App_ListenYear, opens: Bool) -> some View {
        HStack(spacing: OkoLayout.Space.sm) {
            Text(verbatim: BernText.text(year.name))
                .font(.callout)
                .frame(width: 72, alignment: .leading)
            ProgressView(value: min(max(year.share, 0), 1))
                .tint(.okoAccent)
                .accessibilityHidden(true)
            Text(verbatim: BernText.format("account_year.0.0.2.content", ["n": BernText.arg(year.hours)]))
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 72, alignment: .trailing)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .opacity(opens ? 1 : 0)
                .accessibilityHidden(true)
        }
        .padding(.vertical, OkoLayout.Space.xxs)
        .contentShape(.rect)
    }

    private var medals: some View {
        VStack(alignment: .leading, spacing: OkoLayout.sectionHeaderGap) {
            ShelfHeader(title: tr("account_page.0.else.0.0.5.if0.0.0.0.content"), note: "\(engine.module_enji_medalCount)")
            ScrollView(.horizontal) {
                LazyHStack(spacing: OkoLayout.Space.sm) {
                    ForEach(engine.module_enji_medals, id: \.id) { medal in
                        BernImage(url: medal.picture.url, label: BernText.text(medal.name), width: 64, height: 64, fit: .contain, aspect: nil, oneSize: true)
                            .help(medal.name)
                    }
                }
            }
            .scrollIndicators(.never)
            .frame(height: 64)
        }
    }

    private var accountsSection: some View {
        VStack(alignment: .leading, spacing: OkoLayout.Space.xs) {
            Text(verbatim: tr("oko.account.accounts"))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, OkoLayout.Space.xs)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                ForEach(engine.module_enji_accounts, id: \.uid) { account in
                    accountRow(account)
                    Divider().padding(.horizontal, OkoLayout.Space.md)
                }
                HStack {
                    Button(tr("account_page.0.else.0.0.6.1.0.1.0.1.content"), systemImage: "plus") {
                        engine.enjiAddAccount(from: window)
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(Color.okoAccent)
                    Spacer()
                    Button(tr("oko.account.signOut"), role: .destructive) {
                        engine.enjiSignOut(from: window)
                    }
                    .buttonStyle(.borderless)
                }
                .padding(.horizontal, OkoLayout.Space.md)
                .padding(.vertical, OkoLayout.Space.sm)
            }
            .disabled(engine.module_enji_accountBusy)
            .background(.fill.quaternary, in: .rect(cornerRadius: OkoLayout.Radius.lg, style: .continuous))
        }
    }

    @ViewBuilder private func accountRow(_ account: App_SavedAccount) -> some View {
        let identity = HStack(spacing: OkoLayout.Space.sm) {
            CoverView(url: account.avatar.url, side: 32, corner: 16)
            Text(verbatim: BernText.text(account.nickname))
                .fontWeight(account.active ? .semibold : .regular)
            Spacer()
        }
        .contentShape(.rect)
        let remove = tr("account_page.0.else.0.0.6.1.0.0.0.else.0.1.label")
        HStack(spacing: OkoLayout.Space.sm) {
            if account.active {
                identity
                    .accessibilityElement(children: .combine)
                Image(systemName: "checkmark")
                    .foregroundStyle(Color.okoAccent)
                    .accessibilityLabel(tr("account_page.0.else.0.0.6.1.0.0.0.if0.0.3.0.title"))
            } else {
                Button {
                    engine.enjiSwitchAccount(account.uid, from: window)
                } label: {
                    identity
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button(remove, systemImage: "trash", role: .destructive) {
                        engine.enjiRemoveAccount(account.uid, from: window)
                    }
                }
                Button(remove, role: .destructive) {
                    engine.enjiRemoveAccount(account.uid, from: window)
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(.horizontal, OkoLayout.Space.md)
        .padding(.vertical, OkoLayout.Space.sm)
    }
}
