// The thin tapered twig connecting a floating card to its companion card,
// matching `crates/oko-float/src/win/{twig,paint}.rs`.

import AppKit
import CoreGraphics

private final class TwigCanvasView: NSView {
    private var image: CGImage?
    private var scale: CGFloat = 1

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    func show(_ image: CGImage, scale: CGFloat) {
        self.image = image
        self.scale = scale
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let image, let context = NSGraphicsContext.current?.cgContext else { return }
        context.draw(image, in: bounds)
    }
}

/// Manages a click-through floating panel drawing a stationary tapered twig
/// between two cards. Redraws only when geometry, palette or scale changes.
@MainActor
final class TwigController {
    private static let pad: CGFloat = 3
    private static let fadeLength: CGFloat = 12
    private static let thickHalf: CGFloat = 1.5
    private static let thinHalf: CGFloat = 0.6

    private struct Drawn: Equatable {
        var twig: TwigGeometry
        var palette: FloatingPalette
        var scale: CGFloat
    }

    private var panel: FloatingPanel?
    private let canvas = TwigCanvasView(frame: .zero)
    private var drawn: Drawn?

    func update(from: CGRect?, to: CGRect?, look: FloatingLook) {
        guard let from, let to, let twig = TwigGeometry.between(from: from, to: to) else {
            hide()
            return
        }
        let targetScreen = floatingScreen(for: CGPoint(x: twig.start.x, y: twig.start.y))
        let scale = targetScreen?.backingScaleFactor ?? 2
        let appearance = look.theme.appearance ?? NSApp.effectiveAppearance
        let palette = FloatingPalette.of(look.theme, in: appearance)
        let wanted = Drawn(twig: twig, palette: palette, scale: scale)

        let left = min(twig.start.x, twig.end.x) - Self.pad
        let bottom = min(twig.start.y, twig.end.y) - Self.pad
        let right = max(twig.start.x, twig.end.x) + Self.pad
        let top = max(twig.start.y, twig.end.y) + Self.pad
        let frame = CGRect(
            x: left.rounded(.down),
            y: bottom.rounded(.down),
            width: max(1, (right - left.rounded(.down)).rounded(.up)),
            height: max(1, (top - bottom.rounded(.down)).rounded(.up)))

        let panel = ensurePanel()
        if wanted != drawn {
            drawn = wanted
            if let image = render(twig: twig, origin: frame.origin, size: frame.size, palette: palette, scale: scale) {
                canvas.show(image, scale: scale)
            }
        }
        if panel.frame != frame {
            panel.setFrame(frame, display: true)
            canvas.frame = CGRect(origin: .zero, size: frame.size)
        }
        if !panel.isVisible {
            panel.orderFrontRegardless()
        }
    }

    func hide() {
        drawn = nil
        panel?.orderOut(nil)
    }

    private func ensurePanel() -> FloatingPanel {
        if let panel { return panel }
        let panel = FloatingPanel()
        panel.ignoresMouseEvents = true
        panel.contentView = canvas
        self.panel = panel
        return panel
    }

    private func render(
        twig: TwigGeometry, origin: CGPoint, size: CGSize, palette: FloatingPalette, scale: CGFloat
    ) -> CGImage? {
        let pxW = max(1, Int((size.width * scale).rounded(.up)))
        let pxH = max(1, Int((size.height * scale).rounded(.up)))
        let rowBytes = pxW * 4
        var pixels = [UInt8](repeating: 0, count: pxH * rowBytes)
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue

        return pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(
                data: buffer.baseAddress, width: pxW, height: pxH, bitsPerComponent: 8,
                bytesPerRow: rowBytes, space: colorSpace, bitmapInfo: bitmapInfo)
            else { return nil }

            context.scaleBy(x: scale, y: scale)
            let local: (CGPoint) -> CGPoint = { CGPoint(x: $0.x - origin.x, y: $0.y - origin.y) }
            let offset: (CGPoint, CGFloat) -> CGPoint = { point, delta in
                twig.upright
                    ? CGPoint(x: point.x + delta, y: point.y)
                    : CGPoint(x: point.x, y: point.y + delta)
            }
            let (c1, c2) = twig.bends()
            let path = CGMutablePath()
            path.move(to: local(offset(twig.start, -Self.thickHalf)))
            path.addCurve(
                to: local(offset(twig.end, -Self.thinHalf)),
                control1: local(offset(c1, -Self.thickHalf)),
                control2: local(offset(c2, -Self.thinHalf)))
            path.addLine(to: local(offset(twig.end, Self.thinHalf)))
            path.addCurve(
                to: local(offset(twig.start, Self.thickHalf)),
                control1: local(offset(c2, Self.thinHalf)),
                control2: local(offset(c1, Self.thickHalf)))
            path.closeSubpath()

            // Soft rim so the twig remains readable over matching backgrounds.
            context.addPath(path)
            context.setStrokeColor(palette.rim.withAlphaComponent(0.35).cgColor)
            context.setLineWidth(1.5)
            context.strokePath()

            context.addPath(path)
            context.setFillColor(palette.ink.withAlphaComponent(palette.contrast ? 1.0 : 0.7).cgColor)
            context.fillPath()

            // Fade both ends linearly into the mists.
            let fadePx = Self.fadeLength * scale
            let padPx = Self.pad * scale
            let totalAlong = CGFloat(twig.upright ? pxH : pxW)
            let spanPx = max(totalAlong - 2 * padPx, 1)
            let bytes = buffer.bindMemory(to: UInt8.self)
            for y in 0..<pxH {
                for x in 0..<pxW {
                    let i = (y * pxW + x) * 4
                    if bytes[i + 3] == 0 { continue }
                    let along = CGFloat(twig.upright ? y : x) - padPx
                    let dist = min(along, spanPx - along)
                    let keep = min(max(dist / fadePx, 0), 1)
                    if keep < 1 {
                        bytes[i] = UInt8((CGFloat(bytes[i]) * keep).rounded())
                        bytes[i + 1] = UInt8((CGFloat(bytes[i + 1]) * keep).rounded())
                        bytes[i + 2] = UInt8((CGFloat(bytes[i + 2]) * keep).rounded())
                        bytes[i + 3] = UInt8((CGFloat(bytes[i + 3]) * keep).rounded())
                    }
                }
            }
            return context.makeImage()
        }
    }
}
