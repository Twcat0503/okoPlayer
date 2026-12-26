// Lays out and draws the lines of the desktop lyrics with Core Text: the
// lit part is counted in Unicode scalars, which need their glyph positions.

import AppKit
import CoreText

/// One line as drawn, all of it lit and all of it not.
struct LyricsLine {
    /// Its place among the lines of the message.
    var index: Int
    /// In the card, from its bottom left corner.
    var frame: CGRect
    var bright: CGImage
    var dim: CGImage?
    /// Where each scalar starts, and then where the last ends, from the left of
    /// the picture.
    var edges: [CGFloat]

    /// Where the lit part ends when `place` scalars are sung.
    func cut(_ place: Double) -> CGFloat {
        let last = max(edges.count - 1, 0)
        let whole = min(Int(max(place, 0)), last)
        let start = edges.indices.contains(whole) ? edges[whole] : 0
        let end = edges.indices.contains(whole + 1) ? edges[whole + 1] : start
        let part = max(place, 0).truncatingRemainder(dividingBy: 1)
        return min(max(start + (end - start) * part, 0), frame.width)
    }
}

struct LyricsPicture {
    /// The card: the lines and the room around them.
    var size: CGSize
    var lines: [LyricsLine]

    private static let marginX: CGFloat = 32
    private static let marginY: CGFloat = 16
    private static let gap: CGFloat = 4
    /// The mist is at least this wide, so that short lines do not make it jump.
    private static let narrow: CGFloat = 480
    /// Room around a line's picture for its outline.
    private static let pad: CGFloat = 4

    /// Nil when there is nothing to show. `limit` is how wide the card may be.
    @MainActor
    static func draw(_ lines: [FloatingLine], look: FloatingLook, palette: FloatingPalette, limit: CGFloat, scale: CGFloat) -> LyricsPicture? {
        LyricsFonts.register(look.fontFiles)
        let maxCardWidth = limit.rounded(.up)
        let limit = limit - 2 * marginX
        let laid = lines.enumerated()
            .filter { !$0.element.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .map { Laid(index: $0.offset, line: $0.element, look: look, limit: limit) }
        guard !laid.isEmpty else { return nil }
        let across = laid.map(\.width).max()! + 2 * marginX
        // In steps, so that the mist stays as it is for lines much alike.
        let width = min(max((across / 48).rounded(.up) * 48, narrow), max(maxCardWidth, narrow))
        let down = laid.map(\.height).reduce(0, +) + gap * CGFloat(laid.count - 1)
        let height = (down + 2 * marginY).rounded(.up)

        var top = height - marginY
        var drawn: [LyricsLine] = []
        for item in laid {
            let line = lines[item.index]
            let lights = line.route != nil
            let size = CGSize(width: (item.width + 2 * pad).rounded(.up), height: (item.height + 2 * pad).rounded(.up))
            let left = ((width - size.width) / 2).rounded()
            let frame = CGRect(x: left, y: (top - item.height - pad).rounded(), width: size.width, height: size.height)
            let ink: NSColor =
                if look.own != nil, line.color.count == 4 {
                    NSColor(
                        srgbRed: CGFloat(line.color[0]) / 255, green: CGFloat(line.color[1]) / 255,
                        blue: CGFloat(line.color[2]) / 255, alpha: 1)
                } else {
                    item.index == 0 ? palette.ink : palette.second
                }
            let paint = { (alpha: CGFloat) in item.image(size: size, ink: ink, alpha: alpha, look: look, palette: palette, scale: scale) }
            if let bright = paint(1) {
                drawn.append(LyricsLine(
                    index: item.index, frame: frame, bright: bright, dim: lights ? paint(palette.unlit) : nil,
                    edges: item.edges.map { $0 + pad }))
            }
            top -= item.height + gap
        }
        return LyricsPicture(size: CGSize(width: width, height: height), lines: drawn)
    }

    /// A line laid out, with its readings above it.
    private struct Laid {
        var index: Int
        var main: CTLine
        var width: CGFloat
        var height: CGFloat
        /// The room the readings take.
        var band: CGFloat
        /// The line of the main text within `height - band`, from its top.
        var baseline: CGFloat
        /// Each reading, its left and its baseline from the top.
        var readings: [(line: CTLine, x: CGFloat, baseline: CGFloat)] = []
        var edges: [CGFloat] = []

        @MainActor
        init(index: Int, line: FloatingLine, look: FloatingLook, limit: CGFloat) {
            self.index = index
            let japanese = look.japanese.indices.contains(index) && look.japanese[index]
            let language = japanese ? "ja" : look.traditional ? "zh-Hant" : "zh-Hans"
            func typeset(_ text: String, _ size: CGFloat, bold: Bool, language: String) -> CTLine {
                CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
                    .font: LyricsFonts.font(look.fontFamily, size: size, bold: bold),
                    .languageIdentifier: language,
                    NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String): true,
                ]) as CFAttributedString)
            }
            func measure(_ line: CTLine) -> (width: CGFloat, ascent: CGFloat, descent: CGFloat) {
                var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
                let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))
                return (width, ascent, descent)
            }
            var size = CGFloat(line.size)
            var full = typeset(line.text, size, bold: line.bold, language: language)
            var metrics = measure(full)
            var shown = full
            // A long line is set smaller before it is cut.
            if metrics.width > limit {
                size *= max(limit / metrics.width, 0.7)
                full = typeset(line.text, size, bold: line.bold, language: language)
                metrics = measure(full)
                shown = full
                if metrics.width > limit,
                    let cut = CTLineCreateTruncatedLine(full, Double(limit), .end, typeset("\u{2026}", size, bold: line.bold, language: language)) {
                    shown = cut
                }
            }
            main = shown
            width = min(measure(shown).width, limit).rounded(.up)
            let rows = (size * 1.36).rounded(.up)
            band = line.ruby.isEmpty ? 0 : (size * 0.6).rounded(.up)
            height = rows + band
            baseline = (rows - metrics.ascent - metrics.descent) / 2 + metrics.ascent

            var units = [0]
            for scalar in line.text.unicodeScalars {
                units.append(units[units.count - 1] + UTF16.width(scalar))
            }
            let shownWidth = width
            edges = units.map { min(CGFloat(CTLineGetOffsetForStringIndex(full, $0, nil)), shownWidth) }
            if !edges.isEmpty { edges[edges.count - 1] = shownWidth }

            var end = 0
            for ruby in line.ruby.sorted(by: { ($0.start, $0.end) < ($1.start, $1.end) })
            where ruby.start >= end && ruby.start < ruby.end && ruby.end < units.count && !ruby.text.isEmpty {
                end = ruby.end
                let left = CGFloat(CTLineGetOffsetForStringIndex(full, units[ruby.start], nil))
                let right = CGFloat(CTLineGetOffsetForStringIndex(full, units[ruby.end], nil))
                if right > width + 1 { continue }
                let small = size * 0.45
                let wanted = measure(typeset(ruby.text, small, bold: false, language: "ja")).width
                let fit = min(max(max(right - left, 1) / max(wanted, 1), 0.6), 1)
                let reading = typeset(ruby.text, small * fit, bold: false, language: "ja")
                let its = measure(reading)
                readings.append((reading, left + (right - left - its.width) / 2, band - its.descent + 2))
            }
        }

        func image(size: CGSize, ink: NSColor, alpha: CGFloat, look: FloatingLook, palette: FloatingPalette, scale: CGFloat) -> CGImage? {
            guard let context = CGContext(
                data: nil, width: Int((size.width * scale).rounded(.up)), height: Int((size.height * scale).rounded(.up)),
                bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
            else { return nil }
            context.scaleBy(x: scale, y: scale)
            context.setShouldSmoothFonts(false)
            let (rim, strength): (NSColor, CGFloat) =
                look.own != nil ? (.black, 0.75) : (palette.rim, 0.5 * look.bare)
            let around: [(CGFloat, CGFloat)] = [(-1.5, 0), (1.5, 0), (0, -1.5), (0, 1.5), (-1, -1), (1, -1), (-1, 1), (1, 1)]
            let offsets: [(CGFloat, CGFloat)] =
                switch look.own {
                case .shadow: [(1, 1.5), (0, 1), (1, 0), (-0.5, 1)]
                case .outline: around
                case .some(.none): []
                case nil: look.bare > 0 && !palette.contrast ? around : []
                }
            let top = size.height - LyricsPicture.pad
            func text(_ line: CTLine, x: CGFloat, baseline: CGFloat) {
                let x = LyricsPicture.pad + x, y = top - baseline
                context.setFillColor(rim.withAlphaComponent(strength * alpha).cgColor)
                for (dx, dy) in offsets {
                    context.textPosition = CGPoint(x: x + dx, y: y - dy)
                    CTLineDraw(line, context)
                }
                context.setFillColor(ink.withAlphaComponent(alpha).cgColor)
                context.textPosition = CGPoint(x: x, y: y)
                CTLineDraw(line, context)
            }
            text(main, x: 0, baseline: band + baseline)
            for reading in readings {
                text(reading.line, x: reading.x, baseline: reading.baseline)
            }
            return context.makeImage()
        }
    }
}

/// The fonts the person added, known to this process from their first use.
@MainActor
enum LyricsFonts {
    private static var registered: Set<String> = []

    static func register(_ files: [String]) {
        for file in files where !registered.contains(file) {
            registered.insert(file)
            CTFontManagerRegisterFontsForURL(URL(fileURLWithPath: file) as CFURL, .process, nil)
        }
    }

    static func font(_ family: String?, size: CGFloat, bold: Bool) -> NSFont {
        if let family = family?.trimmingCharacters(in: .whitespaces), !family.isEmpty,
            let font = NSFontManager.shared.font(withFamily: family, traits: bold ? .boldFontMask : [], weight: bold ? 9 : 5, size: size) {
            return font
        }
        return .systemFont(ofSize: size, weight: bold ? .bold : .regular)
    }
}
