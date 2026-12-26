import SwiftUI

/// Play mode, previous, play or pause, and next; personal FM swaps the mode for "dislike".
struct TransportControls: View {
    var large = false
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        let idle = engine.module_enji_currentId == 0
        let small: CGFloat = large ? 17 : 13
        let skip: CGFloat = large ? 24 : 16
        HStack(spacing: large ? 34 : 12) {
            if engine.module_enji_fm {
                IconButton(title: tr("mode_button.0.if1.0.label"), systemImage: "hand.thumbsdown", size: small) {
                    engine.enjiFmDislike(from: window)
                }
            } else {
                modeButton(size: small)
            }
            IconButton(title: tr("player_bar.0.0.2.label"), systemImage: "backward.fill", size: skip) {
                engine.enjiPreviousSong(from: window)
            }
            .disabled(idle)
            IconButton(
                title: tr(engine.module_enji_playing ? "player_bar.0.0.3.if0.0.label" : "player_bar.0.0.3.else.0.label"),
                systemImage: engine.module_enji_playing ? "pause.fill" : "play.fill",
                size: large ? 38 : 22
            ) {
                engine.enjiToggle(from: window)
            }
            .disabled(idle)
            .overlay {
                if engine.module_enji_buffering {
                    ProgressView().controlSize(.small).allowsHitTesting(false)
                }
            }
            IconButton(title: tr("player_bar.0.0.4.label"), systemImage: "forward.fill", size: skip) {
                engine.enjiNextSong(from: window)
            }
            .disabled(idle)
            togetherButton(size: small)
        }
    }

    private func modeButton(size: CGFloat) -> some View {
        let mode = engine.module_enji_mode
        let symbol = switch mode {
        case .repeatAll: "repeat"
        case .repeatOne: "repeat.1"
        case .shuffle: "shuffle"
        case .heart: "heart.circle"
        }
        return IconButton(title: mode.bernLabel, systemImage: symbol, size: size, tint: mode == .repeatAll ? nil : .okoAccent) {
            engine.enjiNextMode(from: window)
        }
    }

    @ViewBuilder private func togetherButton(size: CGFloat) -> some View {
        if engine.module_enji_together, engine.module_enji_login == .in, !engine.module_enji_togetherRoom.isEmpty {
            IconButton(title: tr("together_button.0.if0.0.if0.0.0.label"), systemImage: "headphones", size: size, tint: .okoAccent) {
                engine.enjiOpenTogether(from: window)
            }
        }
    }
}

struct LikeControl: View {
    var size: CGFloat = 15
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        if engine.module_enji_login == .in, engine.module_enji_currentId > 0 {
            let liked = engine.module_enji_currentLiked
            IconButton(
                title: tr(liked ? "like_button.0.if0.0.if1.0.label" : "like_button.0.if0.0.else.0.label"),
                systemImage: liked ? "heart.fill" : "heart",
                size: size, tint: liked ? .okoAccent : nil
            ) {
                engine.enjiToggleLike(from: window)
            }
        }
    }
}

/// The seek slider. A leaf: progress changes several times a second.
struct SeekSlider: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window
    /// Where the thumb is while it is dragged.
    @State private var dragged: Double?

    var body: some View {
        Slider(value: Binding(get: { dragged ?? engine.module_enji_progress }, set: { dragged = $0 }), in: 0...1) {
            Text(verbatim: tr("bar_slider.0.label"))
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
        .sliderThumbVisibility(.hidden)
        .disabled(engine.module_enji_currentId == 0)
    }
}

/// Time played. A leaf like the slider.
struct ElapsedText: View {
    @Environment(BernEngine.self) private var engine

    var body: some View {
        Text(verbatim: engine.module_enji_elapsed)
            .monospacedDigit()
    }
}

/// Time left, from the engine's elapsed and total times.
struct RemainingText: View {
    @Environment(BernEngine.self) private var engine

    var body: some View {
        Text(verbatim: remaining)
            .monospacedDigit()
    }

    private var remaining: String {
        guard let total = seconds(engine.module_enji_total), let elapsed = seconds(engine.module_enji_elapsed) else { return "" }
        let left = max(total - elapsed, 0)
        return "-" + Duration.seconds(left).formatted(left < 3600 ? .time(pattern: .minuteSecond) : .time(pattern: .hourMinuteSecond))
    }

    private func seconds(_ clock: String) -> Int? {
        let parts = clock.split(separator: ":").map { Int($0) }
        guard !parts.isEmpty, !parts.contains(nil) else { return nil }
        return parts.reduce(0) { $0 * 60 + ($1 ?? 0) }
    }
}

struct VolumeControl: View {
    var width: CGFloat? = 72
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        HStack(spacing: 4) {
            let muted = engine.module_enji_volume < 1
            IconButton(
                title: tr(muted ? "player_bar.0.2.if0.0.0.if0.0.label" : "player_bar.0.2.if0.0.0.else.0.label"),
                systemImage: muted ? "speaker.slash.fill" : "speaker.wave.2.fill",
                size: 13
            ) {
                engine.enjiToggleMute(from: window)
            }
            Slider(value: Binding(get: { engine.module_enji_volume }, set: { engine.enjiSetVolume($0.rounded(), from: window) }), in: 0...100) {
                Text(verbatim: tr("player_bar.0.2.if0.0.1.label"))
            }
            .labelsHidden()
            .controlSize(.mini)
            .sliderThumbVisibility(.hidden)
            .frame(width: width)
        }
    }
}

/// The quality the engine reported for the playing song, never a guess.
enum SongQuality {
    @MainActor
    static func label(_ format: String) -> String? {
        let parts = format.components(separatedBy: " · ")
        let units = ["kbps", "kHz", "bit"]
        guard let codec = parts.first, !codec.isEmpty, !units.contains(where: codec.hasSuffix) else { return nil }
        guard ["FLAC", "ALAC", "WAV", "AIFF", "APE", "WavPack"].contains(codec) else { return codec }
        let depth = number(parts, unit: " bit")
        let rate = number(parts, unit: " kHz")
        return tr(depth > 16 || rate > 48 ? "oko.quality.hires" : "oko.quality.lossless")
    }

    private static func number(_ parts: [String], unit: String) -> Double {
        parts.first { $0.hasSuffix(unit) }.flatMap { Double($0.dropLast(unit.count)) } ?? 0
    }
}
