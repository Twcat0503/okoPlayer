// The mist: what is behind, blurred, with an edge that fades into the desktop.

import AppKit
import SwiftUI

/// The soft-edged ground under a card of any size.
///
/// Give it a frame `MistView.edge` larger than the card on every side and set
/// `look`; tint, glow, the solid ground without transparency, high contrast
/// and light or dark are its own business. The mask is redrawn for the size by
/// its cap insets. It belongs in a window that is not opaque, has a clear
/// background and no shadow, below the content (a sibling, not a parent).
///
/// Clicks: `hitTest` answers nil everywhere, but that alone does not let a
/// click reach another application's window. The window must do that with
/// `ignoresMouseEvents`, true while the pointer is outside the card: see
/// `FloatingPointer`.
final class MistView: NSView {
    static let edge: CGFloat = 40

    var look = FloatingLook() {
        didSet { if look != oldValue { apply() } }
    }

    private let blur = NSVisualEffectView()
    private let tint = NSView()
    private let tintMask = CALayer()
    private let glow = CAGradientLayer()
    private let glowMask = CALayer()

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        blur.blendingMode = .behindWindow
        blur.material = .fullScreenUI
        // Blurred also while another application is active.
        blur.state = .active
        blur.maskImage = Self.mask
        blur.autoresizingMask = [.width, .height]
        tint.wantsLayer = true
        tint.autoresizingMask = [.width, .height]
        for view in [blur, tint] {
            view.frame = bounds
            addSubview(view)
        }
        for mask in [tintMask, glowMask] {
            var image = NSRect(origin: .zero, size: Self.mask.size)
            mask.contents = Self.mask.cgImage(forProposedRect: &image, context: nil, hints: [.ctm: AffineTransform(scale: 2)])
            mask.contentsScale = 2
            let side = Self.mask.size.width
            mask.contentsCenter = CGRect(x: Self.cap / side, y: Self.cap / side, width: 1 / side, height: 1 / side)
        }
        tint.layer?.mask = tintMask
        glow.mask = glowMask
        glow.startPoint = CGPoint(x: 0, y: 0.65)
        glow.endPoint = CGPoint(x: 1, y: 0.35)
        tint.layer?.addSublayer(glow)
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(apply), name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil)
        apply()
    }

    required init?(coder: NSCoder) { nil }

    deinit {
        NSWorkspace.shared.notificationCenter.removeObserver(self)
    }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func layout() {
        super.layout()
        CATransaction.begin()
        // Follows a running animation of the frame, and never lags behind it.
        CATransaction.setDisableActions(true)
        tintMask.frame = bounds
        glow.frame = bounds
        glowMask.frame = bounds
        CATransaction.commit()
    }

    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        apply()
    }

    @objc private func apply() {
        if appearance?.name != look.theme.appearance?.name {
            appearance = look.theme.appearance
        }
        let palette = FloatingPalette.of(look.theme, in: effectiveAppearance)
        let opaque = palette.contrast || look.lowPower || NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency
        let thick = CGFloat(min(max(look.density, 0), 100) / FloatingLook.designDensity)
        blur.isHidden = opaque
        // The material has a tint of its own, which a thinner mist gives up too.
        blur.alphaValue = 0.6 + 0.4 * min(thick, 1)
        let cover = opaque ? 1 : min(palette.cover * thick * Self.ownTint, 0.96)
        tint.layer?.backgroundColor = (opaque ? palette.solid : palette.tint).withAlphaComponent(cover).cgColor
        let colors = look.theme == .oko && !opaque ? look.glow.filter { $0.count == 3 } : []
        glow.isHidden = colors.count < 2
        if colors.count > 1 {
            light(colors)
        }
    }

    /// How much of the tint of Windows is left to add over the material.
    private static let ownTint: CGFloat = 0.85

    /// The cover's light in the mist, no brighter than the lines can be read on.
    private func light(_ colors: [[UInt8]]) {
        let dimmed: [[CGFloat]] = colors.map { color in
            let linear = color.map { pow(CGFloat($0) / 255, 2.2) }
            let light = 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
            let keep = pow(0.05 / max(light, 0.05), 1 / 2.2)
            return color.map { CGFloat($0) / 255 * keep }
        }
        // Straight from one colour to the next shows as stripes.
        let steps = (dimmed.count - 1) * 6
        var stops: [CGColor] = []
        for step in 0...steps {
            let index = min(step / 6, dimmed.count - 2)
            let linear = CGFloat(step) / 6 - CGFloat(index)
            let t = linear * linear * (3 - 2 * linear)
            let part = (0..<3).map { dimmed[index][$0] * (1 - t) + dimmed[index + 1][$0] * t }
            stops.append(CGColor(srgbRed: part[0], green: part[1], blue: part[2], alpha: 150 / 255))
        }
        glow.colors = stops
    }

    /// Nothing shows this close to the outer edge, and all of it `cap` in.
    private static let clear: CGFloat = 6
    private static let cap: CGFloat = 54

    /// A rounded square that fades out, stretched in its middle only.
    private static let mask: NSImage = {
        let side = cap * 2 + 1
        let pixels = Int(side) * 2
        var bytes = [UInt8](repeating: 0, count: pixels * pixels * 4)
        for y in 0..<pixels {
            for x in 0..<pixels {
                let px = (CGFloat(x) + 0.5) / 2, py = (CGFloat(y) + 0.5) / 2
                let dx = max(cap - px, px - (side - cap), 0)
                let dy = max(cap - py, py - (side - cap), 0)
                let t = min(max((dx * dx + dy * dy).squareRoot() / (cap - clear), 0), 1)
                let alpha = UInt8((255 * (1 - t * t * (3 - 2 * t))).rounded())
                for channel in 0..<4 {
                    bytes[(y * pixels + x) * 4 + channel] = alpha
                }
            }
        }
        let image = bytes.withUnsafeMutableBytes { buffer in
            CGContext(
                data: buffer.baseAddress, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: pixels * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )?.makeImage()
        }
        let result = image.map { NSImage(cgImage: $0, size: NSSize(width: side, height: side)) } ?? NSImage()
        result.capInsets = NSEdgeInsets(top: cap, left: cap, bottom: cap, right: cap)
        result.resizingMode = .stretch
        return result
    }()
}

/// `MistView` behind a SwiftUI card: `.background { Mist(look: look).padding(-MistView.edge) }`.
struct Mist: NSViewRepresentable {
    var look: FloatingLook

    func makeNSView(context: Context) -> MistView {
        let view = MistView(frame: .zero)
        view.look = look
        return view
    }

    func updateNSView(_ view: MistView, context: Context) {
        view.look = look
    }
}

/// Tells when the pointer moves, over this application or any other, so that a
/// window can set `ignoresMouseEvents` for where the pointer is. Events, not a
/// timer; monitoring the pointer needs no accessibility permission (only keys
/// do).
@MainActor
final class FloatingPointer {
    private var monitors: [Any] = []
    private let moved: @MainActor () -> Void

    init(_ moved: @escaping @MainActor () -> Void) {
        self.moved = moved
    }

    func watch(_ on: Bool) {
        if on, monitors.isEmpty {
            let events: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged, .leftMouseUp, .mouseEntered, .mouseExited]
            let global = NSEvent.addGlobalMonitorForEvents(matching: events) { [moved] _ in
                MainActor.assumeIsolated { moved() }
            }
            let local = NSEvent.addLocalMonitorForEvents(matching: events) { [moved] event in
                // After the event was handled, a window may have moved.
                DispatchQueue.main.async { MainActor.assumeIsolated { moved() } }
                return event
            }
            monitors = [global, local].compactMap { $0 }
        } else if !on {
            monitors.forEach(NSEvent.removeMonitor)
            monitors = []
        }
    }
}
