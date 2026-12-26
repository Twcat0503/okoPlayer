// What the engine tells the floating windows: the messages of
// `crates/oko-float` and the timing that follows from them.

import Foundation

enum FloatingTheme: String, Decodable, Sendable {
    case system, light, dark, oko
}

/// The effect of the person's own colours.
enum FloatingEffect: String, Decodable, Sendable {
    case none, shadow, outline
}

struct FloatingLook: Decodable, Equatable, Sendable {
    /// The mist as designed, out of 100.
    static let designDensity = 62.0

    var theme: FloatingTheme = .system
    var density: Double = designDensity
    /// How much what stands on the mist must bring a ground of its own, 0 to 1.
    var bare: Double = 0
    /// Set when the person chose colours and an effect instead of the theme's.
    var own: FloatingEffect?
    var fontFamily: String?
    var fontFiles: [String] = []
    var traditional = false
    var japanese: [Bool] = [false, false]
    var glow: [[UInt8]] = []
    var lowPower = false

    /// Cards carry interactive controls, so their mist is never thinner than designed.
    var cardLook: FloatingLook {
        var copy = self
        copy.density = max(density, Self.designDensity)
        copy.bare = 0
        return copy
    }
}

struct FloatingRuby: Decodable, Equatable, Sendable {
    /// Half-open range of Unicode scalars.
    var start: Int
    var end: Int
    var text: String
}

struct FloatingRoute: Decodable, Equatable, Sendable {
    /// Pairs of a second and a count of scalars.
    var points: [[Double]]
    var clock: Double
    var since: Double

    var moving: Bool { since > 0 && !points.isEmpty }

    var end: Double { points.last?.first ?? 0 }

    var second: Double { floatingSecond(clock: clock, since: since) }

    /// How many scalars are lit at `second`.
    func place(at second: Double) -> Double {
        let pairs = points.filter { $0.count == 2 }
        guard let first = pairs.first, let last = pairs.last else { return 0 }
        if second <= first[0] { return first[1] }
        for (from, to) in zip(pairs, pairs.dropFirst()) where second < to[0] {
            return from[1] + (to[1] - from[1]) * (second - from[0]) / (to[0] - from[0])
        }
        return last[1]
    }
}

struct FloatingLine: Decodable, Equatable, Sendable {
    var text: String
    var ruby: [FloatingRuby] = []
    var size: Double
    var bold: Bool
    var color: [UInt8]
    var route: FloatingRoute?
}

struct FloatingThen: Decodable, Equatable, Sendable {
    var at: Double
    var lines: [FloatingLine]
}

struct FloatingAway: Decodable, Equatable, Sendable {
    var from: Double
    /// Nil never comes back.
    var to: Double?
}

/// What the controls are called.
struct FloatingNames: Decodable, Equatable, Sendable {
    var window = "", previous = "", play = "", pause = "", next = ""
    var translation = "", style = "", lock = "", unlock = "", close = ""
}

struct FloatingLyrics: Decodable, Equatable, Sendable {
    var song: Int64
    var lines: [FloatingLine]
    var then: FloatingThen?
    var away: FloatingAway?
    var clock: Double
    var since: Double
    var locked: Bool
    var playing: Bool
    var translated: Bool
    var look: FloatingLook
    var names: FloatingNames

    var second: Double { floatingSecond(clock: clock, since: since) }

    /// The lines that show at `second`.
    func lines(at second: Double) -> [FloatingLine] {
        if let then, second >= then.at { return then.lines }
        return lines
    }

    func gone(at second: Double) -> Bool {
        guard let away else { return false }
        return second >= away.from && second < (away.to ?? .infinity)
    }

    /// The next second after `second` at which something changes by itself.
    func turn(after second: Double) -> Double? {
        guard since > 0 else { return nil }
        return [away?.from, away?.to, then?.at]
            .compactMap { $0 }
            .filter { $0 > second && $0.isFinite }
            .min()
    }
}

/// The second of the song now, from the one it was at `since` (Unix time);
/// `since` is zero while it stands still.
func floatingSecond(clock: Double, since: Double) -> Double {
    since > 0 ? clock + (Date().timeIntervalSince1970 - since) : clock
}

enum FloatingMiniSize: String, Decodable, Sendable {
    case small, medium, large
}

enum FloatingMessage: Decodable {
    case show(FloatingLyrics)
    case hide
    case look(FloatingLook)
    case miniSize(FloatingMiniSize)

    private enum Key: String, CodingKey {
        case kind, lyrics, look, size
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Key.self)
        let kind = try container.decode(String.self, forKey: .kind)
        switch kind {
        case "show": self = .show(try container.decode(FloatingLyrics.self, forKey: .lyrics))
        case "hide": self = .hide
        case "look": self = .look(try container.decode(FloatingLook.self, forKey: .look))
        case "mini_size": self = .miniSize(try container.decode(FloatingMiniSize.self, forKey: .size))
        default: throw DecodingError.dataCorruptedError(forKey: .kind, in: container, debugDescription: "unknown kind \(kind)")
        }
    }
}
