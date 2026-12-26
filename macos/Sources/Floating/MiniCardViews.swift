// SwiftUI views for the three sizes of the macOS floating mini window,
// matching `docs/ui/floating/{macos-dark,macos-light,mini-sizes,parts-macos}.png`.

import AppKit
import SwiftUI

struct MiniCardView: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    let state: MiniCardState
    var onDragStart: @MainActor () -> Void
    var onDrag: @MainActor (CGSize) -> Void
    var onDrop: @MainActor () -> Void

    var body: some View {
        let dims = MiniSizing.dimensions(of: state.size)
        Group {
            switch state.size {
            case .small:
                MiniSmallView(state: state)
            case .medium:
                MiniMediumView(state: state)
            case .large:
                MiniLargeView(state: state, onDragStart: onDragStart, onDrag: onDrag, onDrop: onDrop)
            }
        }
        .frame(width: dims.width, height: dims.height, alignment: .topLeading)
        .tint(state.accent)
        .background {
            CardDragSurface(onDragStart: onDragStart, onDrag: onDrag, onDrop: onDrop)
        }
        .contextMenu {
            sizeMenuItem(.small, target: .small)
            sizeMenuItem(.medium, target: .medium)
            sizeMenuItem(.large, target: .large)
            Divider()
            Button(tr("oko.floating.restore")) {
                engine.enjiRestoreFromMini(from: window)
            }
            Button(tr("oko.floating.closeMini")) {
                engine.enjiCloseMiniWindow(from: window)
            }
        }
    }

    private func sizeMenuItem(_ appSize: App_MiniSize, target: FloatingMiniSize) -> some View {
        Button {
            engine.okoSetMiniSize(appSize, from: window)
        } label: {
            if state.size == target {
                Label(appSize.bernLabel, systemImage: "checkmark")
            } else {
                Text(verbatim: appSize.bernLabel)
            }
        }
    }
}

// MARK: - Small (256 × 72)

private struct MiniSmallView: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    let state: MiniCardState

    var body: some View {
        let song = engine.module_enji_current
        HStack(spacing: 12) {
            CoverView(url: song?.cover.url ?? "", side: 48, corner: 6)
            VStack(alignment: .leading, spacing: 0) {
                if state.hovered {
                    HStack(spacing: 4) {
                        MiniTransportCapsule(compact: true)
                        Spacer(minLength: 2)
                        MiniInlineWindowButton(
                            title: tr("oko.floating.restore"),
                            symbol: "arrow.up.left.and.arrow.down.right"
                        ) {
                            engine.enjiRestoreFromMini(from: window)
                        }
                        MiniInlineWindowButton(
                            title: tr("oko.floating.closeMini"),
                            symbol: "xmark"
                        ) {
                            engine.enjiCloseMiniWindow(from: window)
                        }
                    }
                    .frame(height: 34)
                } else {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(verbatim: song.map { BernText.text($0.name) } ?? tr("oko.floating.notPlaying"))
                            .font(.system(size: 14, weight: .semibold))
                            .lineLimit(1)
                        if let song, !song.artists.isEmpty {
                            Text(verbatim: BernText.text(song.artists))
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .frame(height: 36, alignment: .center)
                }
                Spacer(minLength: 0)
                ProgressView(value: min(max(engine.module_enji_progress, 0), 1))
                    .progressViewStyle(.linear)
                    .controlSize(.mini)
                    .tint(state.accent)
                    .accessibilityLabel(tr("oko.floating.progress"))
            }
            .frame(height: 48)
        }
        .padding(12)
        .frame(width: 256, height: 72, alignment: .leading)
    }
}

// MARK: - Medium (320 × 144)

private struct MiniMediumView: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    let state: MiniCardState

    var body: some View {
        let song = engine.module_enji_current
        let showLyricLine = !state.hovered && !engine.module_enji_desktopLyrics && !engine.module_enji_lyricNow.isEmpty
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                CoverView(url: song?.cover.url ?? "", side: 96, corner: 8)
                    .overlay(alignment: .topLeading) {
                        if state.hovered {
                            MiniCoverWindowButtons(size: 22, inset: 6)
                        }
                    }

                VStack(alignment: .leading, spacing: 0) {
                    if showLyricLine {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(verbatim: song.map { BernText.text($0.name) } ?? tr("oko.floating.notPlaying"))
                                .font(.system(size: 16, weight: .bold))
                                .lineLimit(1)
                            if let song, !song.artists.isEmpty {
                                Text(verbatim: BernText.text(song.artists))
                                    .font(.system(size: 12))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }
                        Text(verbatim: engine.module_enji_lyricNow)
                            .font(.system(size: 13))
                            .foregroundStyle(.primary.opacity(0.85))
                            .lineLimit(1)
                            .padding(.top, 2)
                    } else {
                        Text(verbatim: song.map { BernText.text($0.name) } ?? tr("oko.floating.notPlaying"))
                            .font(.system(size: 16, weight: .bold))
                            .lineLimit(1)
                        if let song, !song.artists.isEmpty {
                            Text(verbatim: BernText.text(song.artists))
                                .font(.system(size: 13))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .padding(.top, 2)
                        }
                    }
                    Spacer(minLength: 0)
                    MiniTransportRow(accent: state.accent)
                }
                .frame(height: 96, alignment: .topLeading)
            }

            Spacer(minLength: 0)

            MiniProgressRow(hovered: state.hovered, accent: state.accent)
                .frame(height: 24)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .frame(width: 320, height: 144, alignment: .topLeading)
    }
}

// MARK: - Large (288 × 432)

private struct MiniLargeView: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    let state: MiniCardState
    var onDragStart: @MainActor () -> Void
    var onDrag: @MainActor (CGSize) -> Void
    var onDrop: @MainActor () -> Void
    @State private var coverDragStart: NSPoint?
    @State private var coverDidDrag = false

    var body: some View {
        let song = engine.module_enji_current
        let artwork = song.map { $0.artwork.url.isEmpty ? $0.cover.url : $0.artwork.url } ?? ""
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                if state.showsLyrics {
                    MiniLargeLyricsView()
                        .task(id: engine.module_enji_currentId) {
                            engine.enjiEnsureLyrics(from: window)
                        }
                } else {
                    CoverView(url: artwork, side: 256, corner: 10)
                }
            }
            .frame(width: 256, height: 256)
            .contentShape(.rect)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        let now = NSEvent.mouseLocation
                        if coverDragStart == nil {
                            coverDragStart = now
                            coverDidDrag = false
                        }
                        guard let start = coverDragStart else { return }
                        let delta = CGSize(width: now.x - start.x, height: now.y - start.y)
                        if !coverDidDrag && hypot(delta.width, delta.height) >= 4 {
                            coverDidDrag = true
                            onDragStart()
                        }
                        if coverDidDrag {
                            onDrag(delta)
                        }
                    }
                    .onEnded { _ in
                        let wasDrag = coverDidDrag
                        coverDragStart = nil
                        coverDidDrag = false
                        if wasDrag {
                            onDrop()
                        } else {
                            state.showsLyrics.toggle()
                        }
                    }
            )
            .overlay(alignment: .topLeading) {
                if state.hovered {
                    MiniCoverWindowButtons(size: 24, inset: 10)
                }
            }
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(tr(state.showsLyrics ? "oko.floating.showCover" : "oko.floating.showLyrics"))

            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: song.map { BernText.text($0.name) } ?? tr("oko.floating.notPlaying"))
                    .font(.system(size: 16, weight: .bold))
                    .lineLimit(1)
                if let song {
                    let subtitle = song.album.isEmpty ? BernText.text(song.artists) : "\(BernText.text(song.artists)) · \(BernText.text(song.album))"
                    Text(verbatim: subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(height: 50, alignment: .center)
            .padding(.top, 6)

            MiniProgressRow(hovered: state.hovered, accent: state.accent)
                .frame(height: 30)

            Spacer(minLength: 0)

            MiniTransportRow(accent: state.accent)
                .frame(height: 36)
        }
        .padding(16)
        .frame(width: 288, height: 432, alignment: .topLeading)
    }
}

private struct MiniLargeLyricsView: View {
    @Environment(BernEngine.self) private var engine

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if engine.module_enji_hasLyrics, !engine.module_enji_lyricsNear.isEmpty {
                ForEach(engine.module_enji_lyricsNear, id: \.key) { line in
                    if line.current {
                        Text(verbatim: BernText.text(line.text))
                            .font(.system(size: 20, weight: .bold))
                            .lineLimit(2)
                    } else {
                        Text(verbatim: BernText.text(line.text))
                            .font(.system(size: 16))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            } else {
                Text(verbatim: tr("oko.floating.noLyrics"))
                    .font(.system(size: 16))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 256, height: 256, alignment: .leading)
    }
}

// MARK: - Shared controls

private struct MiniTransportRow: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    let accent: Color

    var body: some View {
        let canLike = engine.module_enji_login == .in && engine.module_enji_currentId > 0
        let liked = engine.module_enji_currentLiked
        let queueOpen = engine.module_enji_miniPlaylistOpen

        HStack(spacing: 0) {
            Button {
                engine.enjiToggleLike(from: window)
            } label: {
                Image(systemName: liked ? "heart.fill" : "heart")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(liked ? AnyShapeStyle(accent) : AnyShapeStyle(.primary))
                    .frame(width: 28, height: 28)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(!canLike)
            .help(tr(liked ? "oko.floating.unlike" : "oko.floating.like"))
            .accessibilityLabel(tr(liked ? "oko.floating.unlike" : "oko.floating.like"))

            Spacer(minLength: 4)
            MiniTransportCapsule(compact: false)
            Spacer(minLength: 4)

            Button {
                engine.enjiToggleMiniPlaylist(from: window)
            } label: {
                Image(systemName: "list.bullet")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(queueOpen ? AnyShapeStyle(accent) : AnyShapeStyle(.primary))
                    .frame(width: 28, height: 28)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .help(tr("oko.floating.queue"))
            .accessibilityLabel(tr("oko.floating.queue"))
            .accessibilityAddTraits(queueOpen ? .isSelected : [])
        }
    }
}

private struct MiniTransportCapsule: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    let compact: Bool

    var body: some View {
        let idle = engine.module_enji_currentId == 0
        let playing = engine.module_enji_playing
        let buttonSide: CGFloat = compact ? 26 : 30
        let skipSize: CGFloat = compact ? 11 : 13
        let playSize: CGFloat = compact ? 13 : 15

        GlassEffectContainer(spacing: 4) {
            HStack(spacing: 0) {
                Button {
                    engine.enjiPreviousSong(from: window)
                } label: {
                    Image(systemName: "backward.fill")
                        .font(.system(size: skipSize, weight: .medium))
                        .frame(width: buttonSide, height: buttonSide)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .disabled(idle)
                .help(tr("oko.floating.previous"))
                .accessibilityLabel(tr("oko.floating.previous"))

                Button {
                    engine.enjiToggle(from: window)
                } label: {
                    Image(systemName: playing ? "pause.fill" : "play.fill")
                        .font(.system(size: playSize, weight: .medium))
                        .frame(width: buttonSide, height: buttonSide)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .disabled(idle)
                .help(tr(playing ? "oko.floating.pause" : "oko.floating.play"))
                .accessibilityLabel(tr(playing ? "oko.floating.pause" : "oko.floating.play"))

                Button {
                    engine.enjiNextSong(from: window)
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: skipSize, weight: .medium))
                        .frame(width: buttonSide, height: buttonSide)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .disabled(idle)
                .help(tr("oko.floating.next"))
                .accessibilityLabel(tr("oko.floating.next"))
            }
            .padding(.horizontal, compact ? 2 : 4)
            .glassEffect(.regular.interactive(), in: .capsule)
        }
        .fixedSize()
    }
}

private struct MiniCoverWindowButtons: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    let size: CGFloat
    let inset: CGFloat

    var body: some View {
        HStack(spacing: 6) {
            Button {
                engine.enjiCloseMiniWindow(from: window)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: size * 0.44, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.95))
                    .frame(width: size, height: size)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .background(Color.black.opacity(0.42), in: .circle)
            .glassEffect(.regular.interactive(), in: .circle)
            .help(tr("oko.floating.closeMini"))
            .accessibilityLabel(tr("oko.floating.closeMini"))

            Button {
                engine.enjiRestoreFromMini(from: window)
            } label: {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.system(size: size * 0.4, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.95))
                    .frame(width: size, height: size)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .background(Color.black.opacity(0.42), in: .circle)
            .glassEffect(.regular.interactive(), in: .circle)
            .help(tr("oko.floating.restore"))
            .accessibilityLabel(tr("oko.floating.restore"))
        }
        .padding(inset)
    }
}

private struct MiniInlineWindowButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 22, height: 22)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityLabel(title)
    }
}

private struct MiniProgressRow: View {
    @Environment(BernEngine.self) private var engine
    let hovered: Bool
    let accent: Color

    var body: some View {
        HStack(spacing: 8) {
            ElapsedText()
                .font(.caption)
                .foregroundStyle(.secondary)
            MiniSeekSlider(hovered: hovered, accent: accent)
            Text(verbatim: engine.module_enji_total)
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
    }
}

private struct MiniSeekSlider: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    let hovered: Bool
    let accent: Color
    @State private var dragged: Double?

    var body: some View {
        Slider(value: Binding(get: { dragged ?? engine.module_enji_progress }, set: { dragged = $0 }), in: 0...1) {
            Text(verbatim: tr("oko.floating.progress"))
        } onEditingChanged: { editing in
            if editing {
                dragged = engine.module_enji_progress
            } else if let value = dragged {
                engine.enjiSeek(value, from: window)
                dragged = nil
            }
        }
        .labelsHidden()
        .controlSize(.mini)
        .tint(accent)
        .sliderThumbVisibility(hovered || dragged != nil ? .visible : .hidden)
        .disabled(engine.module_enji_currentId == 0)
        .accessibilityLabel(tr("oko.floating.progress"))
    }
}
