import SwiftUI

/// Column widths shared by the header and the rows of a song list.
enum TrackColumns {
    static let liked: CGFloat = 22
    static let cover: CGFloat = 32
    static let artist: CGFloat = 150
    static let album: CGFloat = 150
    static let plays: CGFloat = 48
    static let time: CGFloat = 46
    static let more: CGFloat = 26
    static let spacing: CGFloat = 10
}

struct TrackHeader: View {
    @Environment(BernEngine.self) private var engine

    var body: some View {
        HStack(spacing: TrackColumns.spacing) {
            Color.clear.frame(width: TrackColumns.liked, height: 1)
            Text(verbatim: tr("oko.column.song")).frame(maxWidth: .infinity, alignment: .leading)
            Text(verbatim: tr("oko.column.artist")).frame(width: TrackColumns.artist, alignment: .leading)
            Text(verbatim: tr("song_header.0.if0.0.0.3.0.content")).frame(width: TrackColumns.album, alignment: .leading)
            if engine.module_enji_showPlays {
                Text(verbatim: tr("song_header.0.if0.0.0.4.if0.0.0.content")).frame(width: TrackColumns.plays, alignment: .trailing)
            }
            Text(verbatim: tr("song_header.0.if0.0.0.5.0.content")).frame(width: TrackColumns.time, alignment: .trailing)
            Color.clear.frame(width: TrackColumns.more, height: 1)
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(.secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }
}

/// One song of a list; a click plays it from its source.
struct TrackRow: View {
    let song: App_Song
    let source: App_Source
    var removable = false
    /// Every song of the liked list is liked; elsewhere the engine only says so for the playing one.
    var allLiked = false
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    @State private var hovered = false

    var body: some View {
        let current = song.id != 0 && song.id == engine.module_enji_currentId
        let dimmed = song.unavailable && song.file.isEmpty
        HStack(spacing: TrackColumns.spacing) {
            likedMark(current: current)
            Button {
                engine.enjiPlay(source, song.index, from: window)
            } label: {
                HStack(spacing: TrackColumns.spacing) {
                    CoverView(url: song.cover.url, side: TrackColumns.cover, corner: 5)
                    Text(verbatim: BernText.text(song.name))
                        .fontWeight(current ? .semibold : .regular)
                        .foregroundStyle(current ? Color.okoAccent : .primary)
                    if song.downloaded {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .accessibilityLabel(tr("oko.downloads"))
                    }
                    Spacer(minLength: 0)
                    if current {
                        Image(systemName: "speaker.wave.2.fill")
                            .foregroundStyle(Color.okoAccent)
                            .accessibilityLabel(tr("oko.playingNow"))
                    }
                    Group {
                        Text(verbatim: BernText.text(song.artists)).frame(width: TrackColumns.artist, alignment: .leading)
                        Text(verbatim: BernText.text(song.album)).frame(width: TrackColumns.album, alignment: .leading)
                        if engine.module_enji_showPlays {
                            Text(verbatim: song.plays > 0 ? song.plays.formatted() : "")
                                .frame(width: TrackColumns.plays, alignment: .trailing)
                        }
                        Text(verbatim: song.duration)
                            .monospacedDigit()
                            .frame(width: TrackColumns.time, alignment: .trailing)
                    }
                    .foregroundStyle(.secondary)
                }
                .lineLimit(1)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(dimmed)
            Menu {
                SongMenu(song: song, source: source, index: song.index, removable: removable)
            } label: {
                Label(tr("playlist_actions.0.6.if0.0.label"), systemImage: "ellipsis")
                    .labelStyle(.iconOnly)
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .foregroundStyle(.secondary)
            .frame(width: TrackColumns.more)
        }
        .opacity(dimmed ? 0.4 : 1)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(background(current: current), in: .rect(cornerRadius: 8, style: .continuous))
        .onHover { hovered = $0 }
        .contextMenu { SongMenu(song: song, source: source, index: song.index, removable: removable) }
    }

    private func background(current: Bool) -> AnyShapeStyle {
        if hovered { return AnyShapeStyle(.fill.tertiary) }
        if current || song.index.isMultiple(of: 2) { return AnyShapeStyle(.fill.quaternary) }
        return AnyShapeStyle(.clear)
    }

    @ViewBuilder private func likedMark(current: Bool) -> some View {
        if current, engine.module_enji_login == .in, song.id > 0 {
            IconButton(
                title: tr(engine.module_enji_currentLiked ? "like_button.0.if0.0.if1.0.label" : "like_button.0.if0.0.else.0.label"),
                systemImage: engine.module_enji_currentLiked ? "heart.fill" : "heart",
                size: 12, tint: .okoAccent
            ) {
                engine.enjiToggleLike(from: window)
            }
            .frame(width: TrackColumns.liked)
        } else {
            Image(systemName: "heart.fill")
                .font(.system(size: 12))
                .foregroundStyle(Color.okoAccent)
                .opacity(allLiked ? 1 : 0)
                .frame(width: TrackColumns.liked)
                .accessibilityHidden(!allLiked)
                .accessibilityLabel(tr("oko.column.liked"))
        }
    }
}

/// What can be done with a song of a list.
struct SongMenu: View {
    let song: App_Song
    let source: App_Source
    let index: Int64
    let removable: Bool
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        Button(tr("song_row.0.else.0.1.0.label"), systemImage: "forward.fill") {
            engine.enjiPlayNext(source, index, from: window)
        }
        Button(tr("song_row.0.else.0.1.1.label"), systemImage: "list.bullet") {
            engine.enjiAddToQueue(source, index, from: window)
        }
        if engine.module_enji_netease {
            Button(tr("song_row.0.else.0.1.2.label"), systemImage: "plus") {
                engine.enjiChoosePlaylist(source, index, from: window)
            }
            .disabled(song.id <= 0 || engine.module_enji_login != .in)
            Button(tr("song_row.0.else.0.1.3.label"), systemImage: "person.crop.circle") {
                engine.enjiOpenArtist(song.artistId, from: window)
            }
            .disabled(song.artistId <= 0)
            Button(tr("song_row.0.else.0.1.4.label"), systemImage: "square.grid.2x2") {
                engine.enjiOpenAlbum(song.albumId, from: window)
            }
            .disabled(song.albumId <= 0)
            if song.file.isEmpty {
                Button(tr("song_row.0.else.0.1.5.label"), systemImage: "arrow.down.circle") {
                    engine.enjiDownload(source, index, from: window)
                }
                .disabled(song.id <= 0 || song.unavailable)
            }
        }
        Button(tr("song_row.0.else.0.1.6.label"), systemImage: "square.on.square") {
            engine.enjiCopyText(.songName, song.name, from: window)
        }
        .disabled(song.name.isEmpty)
        Button(tr("song_row.0.else.0.1.7.label"), systemImage: "square.on.square") {
            engine.enjiCopyText(.artistName, song.artists, from: window)
        }
        .disabled(song.artists.isEmpty)
        if !song.file.isEmpty {
            Divider()
            if engine.module_enji_netease, !removable {
                Button(tr("song_row.0.if3.0.1.8.label"), systemImage: "link") {
                    engine.enjiBeginMatching(source, index, from: window)
                }
            }
            if song.downloaded {
                Button(tr("song_row.0.if3.0.1.9.label"), systemImage: "trash", role: .destructive) {
                    engine.enjiAskDeleteDownload(song.file, song.name, from: window)
                }
            }
        }
        if removable {
            Divider()
            Button(tr("song_row.0.if2.0.1.9.label"), systemImage: "trash", role: .destructive) {
                engine.enjiRemoveFromPlaylist(index, from: window)
            }
        }
    }
}
