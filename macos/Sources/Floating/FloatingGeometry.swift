// Pure placement, sizing and twig geometry for the floating cards, in AppKit
// bottom-left screen coordinates (Y increases upward). Mirrors the Windows
// logic in `crates/oko-float/src/win/{ground,mini,paint}.rs`.

import CoreGraphics

enum FloatingPlace {
    /// Distance between a card and what it stands by: room for both 40pt mists
    /// and the twig between them.
    static let gap: CGFloat = 84

    /// Keep `rect` whole inside `work`.
    static func clamp(_ rect: CGRect, into work: CGRect) -> CGRect {
        let maxX = max(work.minX, work.maxX - rect.width)
        let maxY = max(work.minY, work.maxY - rect.height)
        return CGRect(
            x: min(max(rect.origin.x, work.minX), maxX),
            y: min(max(rect.origin.y, work.minY), maxY),
            width: rect.width,
            height: rect.height)
    }

    /// Place a card of `size` beside `by` inside `work`, preferring above
    /// (or below when `preferBelow` is true), then the opposite side, right,
    /// and left.
    static func beside(
        _ by: CGRect, size: CGSize, in work: CGRect, gap: CGFloat = gap, preferBelow: Bool
    ) -> CGRect {
        let maxX = max(work.minX, work.maxX - size.width)
        let maxY = max(work.minY, work.maxY - size.height)
        let clampX: (CGFloat) -> CGFloat = { min(max($0, work.minX), maxX) }
        let clampY: (CGFloat) -> CGFloat = { min(max($0, work.minY), maxY) }
        let midX = clampX(by.midX - size.width / 2)
        let midY = clampY(by.midY - size.height / 2)

        let aboveY = by.maxY + gap
        let belowY = by.minY - gap - size.height
        let rightX = by.maxX + gap
        let leftX = by.minX - gap - size.width

        let fitsAbove = aboveY + size.height <= work.maxY
        let fitsBelow = belowY >= work.minY

        let origin: CGPoint
        if preferBelow {
            if fitsBelow {
                origin = CGPoint(x: midX, y: belowY)
            } else if fitsAbove {
                origin = CGPoint(x: midX, y: aboveY)
            } else if rightX + size.width <= work.maxX {
                origin = CGPoint(x: rightX, y: midY)
            } else if leftX >= work.minX {
                origin = CGPoint(x: leftX, y: midY)
            } else {
                origin = CGPoint(x: midX, y: clampY(belowY))
            }
        } else {
            if fitsAbove {
                origin = CGPoint(x: midX, y: aboveY)
            } else if fitsBelow {
                origin = CGPoint(x: midX, y: belowY)
            } else if rightX + size.width <= work.maxX {
                origin = CGPoint(x: rightX, y: midY)
            } else if leftX >= work.minX {
                origin = CGPoint(x: leftX, y: midY)
            } else {
                origin = CGPoint(x: midX, y: clampY(aboveY))
            }
        }
        return CGRect(origin: origin, size: size)
    }
}

enum MiniEdge: Equatable, Sendable {
    case left, right, top, bottom
}

enum MiniSizing {
    static func dimensions(of size: FloatingMiniSize) -> CGSize {
        switch size {
        case .small: CGSize(width: 256, height: 72)
        case .medium: CGSize(width: 320, height: 144)
        case .large: CGSize(width: 288, height: 432)
        }
    }

    static func size(of rect: CGRect) -> FloatingMiniSize {
        byHeight(rect.height)
    }

    static func byHeight(_ height: CGFloat) -> FloatingMiniSize {
        if height < 108 { return .small }
        if height < 288 { return .medium }
        return .large
    }

    /// The large card is narrower than the medium one, so `was` breaks the tie.
    static func byWidth(_ width: CGFloat, was: FloatingMiniSize) -> FloatingMiniSize {
        switch (was, width) {
        case (.large, ..<272): .small
        case (.large, ..<304): .large
        case (_, ..<288): .small
        default: .medium
        }
    }

    /// The snapped size and frame after dragging `edge` by `delta` points
    /// (in AppKit screen coordinates) from `start`. The opposite edge stays fixed.
    static func dragged(start: CGRect, edge: MiniEdge, delta: CGSize) -> (FloatingMiniSize, CGRect) {
        let was = size(of: start)
        let target: FloatingMiniSize
        switch edge {
        case .left: target = byWidth(start.width - delta.width, was: was)
        case .right: target = byWidth(start.width + delta.width, was: was)
        case .top: target = byHeight(start.height + delta.height)
        case .bottom: target = byHeight(start.height - delta.height)
        }
        let next = dimensions(of: target)
        let originX = edge == .left ? start.maxX - next.width : start.minX
        let originY = edge == .bottom ? start.maxY - next.height : start.minY
        return (target, CGRect(origin: CGPoint(x: originX, y: originY), size: next))
    }

    /// Resize `rect` to `target`, keeping the corner nearest to the screen's
    /// corner fixed, then clamping inside `work`.
    static func resized(from rect: CGRect, to target: FloatingMiniSize, in work: CGRect) -> CGRect {
        let next = dimensions(of: target)
        let keepRight = (rect.minX - work.minX) > (work.maxX - rect.maxX)
        let keepTop = (rect.minY - work.minY) > (work.maxY - rect.maxY)
        let originX = keepRight ? rect.maxX - next.width : rect.minX
        let originY = keepTop ? rect.maxY - next.height : rect.minY
        return FloatingPlace.clamp(CGRect(origin: CGPoint(x: originX, y: originY), size: next), into: work)
    }
}

/// Geometry of the tapered S-curve twig connecting two floating cards.
struct TwigGeometry: Equatable, Sendable {
    var start: CGPoint
    var end: CGPoint
    /// True when connecting vertically between top/bottom edges.
    var upright: Bool

    static let into: CGFloat = 12
    static let short: CGFloat = 16
    static let swing: CGFloat = 36

    static func between(from: CGRect, to: CGRect) -> TwigGeometry? {
        func run(_ fromLow: CGFloat, _ fromHigh: CGFloat, _ toLow: CGFloat, _ toHigh: CGFloat) -> (CGFloat, CGFloat)? {
            let gap: CGFloat
            let ends: (CGFloat, CGFloat)
            if toHigh <= fromLow {
                gap = fromLow - toHigh
                ends = (fromLow - into, toHigh + into)
            } else {
                gap = toLow - fromHigh
                ends = (fromHigh + into, toLow - into)
            }
            return gap >= 2 * into + short ? ends : nil
        }

        func sides(_ fromLow: CGFloat, _ fromHigh: CGFloat, _ toLow: CGFloat, _ toHigh: CGFloat) -> (CGFloat, CGFloat) {
            let a = (fromLow + fromHigh) / 2
            let b = (toLow + toHigh) / 2
            let lean: CGFloat = b < a ? -1 : 1
            let s = min(max(a - lean * swing / 2, fromLow), fromHigh)
            let e = min(max(b + lean * swing / 2, toLow), toHigh)
            return (s, e)
        }

        if let (y1, y2) = run(from.minY, from.maxY, to.minY, to.maxY) {
            let (x1, x2) = sides(from.minX, from.maxX, to.minX, to.maxX)
            return TwigGeometry(start: CGPoint(x: x1, y: y1), end: CGPoint(x: x2, y: y2), upright: true)
        }
        guard let (x1, x2) = run(from.minX, from.maxX, to.minX, to.maxX) else { return nil }
        let (y1, y2) = sides(from.minY, from.maxY, to.minY, to.maxY)
        return TwigGeometry(start: CGPoint(x: x1, y: y1), end: CGPoint(x: x2, y: y2), upright: false)
    }

    /// Cubic Bezier control points for the S-curve.
    func bends() -> (CGPoint, CGPoint) {
        let midX = (start.x + end.x) / 2
        let midY = (start.y + end.y) / 2
        if upright {
            return (CGPoint(x: start.x, y: midY), CGPoint(x: end.x, y: midY))
        } else {
            return (CGPoint(x: midX, y: start.y), CGPoint(x: midX, y: end.y))
        }
    }
}
