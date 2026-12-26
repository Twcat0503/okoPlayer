// The views of the desktop lyrics' panels: the lit lines and the controls.

import AppKit
import Observation
import SwiftUI

/// The two lines: each a picture of it lit and one not, with a cut between
/// them that moves along. Moving it composites only; nothing is drawn again.
final class LyricsLinesView: NSView {
    private struct Shown {
        var line: LyricsLine
        var bright = CALayer()
        var dim = CALayer()
        var at: CGFloat = -1
    }

    private var shown: [Shown] = []

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
    }

    required init?(coder: NSCoder) { nil }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    func show(_ picture: LyricsPicture, scale: CGFloat) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        shown.forEach {
            $0.bright.removeFromSuperlayer()
            $0.dim.removeFromSuperlayer()
        }
        shown = picture.lines.map { line in
            let next = Shown(line: line)
            for (layer, image) in [(next.bright, line.bright), (next.dim, line.dim ?? line.bright)] {
                layer.contents = image
                layer.contentsScale = scale
                layer.contentsGravity = .resize
                self.layer?.addSublayer(layer)
            }
            return next
        }
        CATransaction.commit()
        setAccessibilityElement(true)
        setAccessibilityRole(.staticText)
    }

    /// Light each line as far as `lines` say at their clocks.
    func light(_ lines: [FloatingLine]) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for index in shown.indices {
            let line = shown[index].line
            let route = lines.indices.contains(line.index) ? lines[line.index].route : nil
            let width = line.frame.width
            let scale = shown[index].bright.contentsScale
            let cut = route.map { (line.cut($0.place(at: $0.second)) * scale).rounded() / scale } ?? width
            if cut == shown[index].at { continue }
            shown[index].at = cut
            let part = cut / width
            let frame = line.frame
            shown[index].bright.frame = CGRect(x: frame.minX, y: frame.minY, width: cut, height: frame.height)
            shown[index].bright.contentsRect = CGRect(x: 0, y: 0, width: part, height: 1)
            shown[index].dim.frame = CGRect(x: frame.minX + cut, y: frame.minY, width: width - cut, height: frame.height)
            shown[index].dim.contentsRect = CGRect(x: part, y: 0, width: 1 - part, height: 1)
        }
        CATransaction.commit()
    }
}

/// What the controls show.
@MainActor
@Observable
final class LyricsKeys {
    var names = FloatingNames()
    var playing = false
    var translated = false
    var carded = false
    var bare = 0.0
    var accent = Color.accentColor
    var ground = Color.black
}

/// Previous, play and next, then translation and style, then lock and close,
/// as three capsules of glass.
struct LyricsControlsView: View {
    static let key: CGFloat = 32
    /// Three capsules of 104, 72 and 72 with 8 between them.
    static let size = CGSize(width: 264, height: key)

    let keys: LyricsKeys

    var body: some View {
        GlassEffectContainer(spacing: 4) {
            HStack(spacing: 8) {
                capsule {
                    key(.previous, "backward.fill", keys.names.previous)
                    key(.toggle, keys.playing ? "pause.fill" : "play.fill", keys.playing ? keys.names.pause : keys.names.play, size: 17)
                    key(.next, "forward.fill", keys.names.next)
                }
                capsule {
                    key(.translation, "translate", keys.names.translation, on: keys.translated)
                    key(.style, "slider.horizontal.3", keys.names.style, on: keys.carded)
                }
                capsule {
                    key(.lock, "lock", keys.names.lock)
                    key(.close, "xmark", keys.names.close)
                }
            }
        }
        .fixedSize()
    }

    private func capsule(@ViewBuilder _ content: () -> some View) -> some View {
        HStack(spacing: 0, content: content)
            .padding(.horizontal, 4)
            .background(keys.ground.opacity(0.86 * keys.bare), in: .capsule)
            .glassEffect(.regular.interactive(), in: .capsule)
    }

    private func key(_ control: FloatingControl, _ symbol: String, _ name: String, size: CGFloat = 14, on: Bool? = nil) -> some View {
        Button {
            FloatingEngine.shared.press(control)
        } label: {
            Image(systemName: symbol)
                .font(.system(size: size, weight: .medium))
                .foregroundStyle(on == true ? AnyShapeStyle(keys.accent) : AnyShapeStyle(.primary))
                .frame(width: Self.key, height: Self.key)
                .background(.primary.opacity(on == true ? 0.1 : 0), in: .circle)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help(name)
        .accessibilityLabel(name)
        .accessibilityAddTraits(on == true ? .isSelected : [])
    }
}

/// The only control of locked lyrics.
struct LyricsUnlockView: View {
    let keys: LyricsKeys

    var body: some View {
        Button {
            FloatingEngine.shared.press(.lock)
        } label: {
            Image(systemName: "lock.open")
                .font(.system(size: 14, weight: .medium))
                .frame(width: LyricsControlsView.key, height: LyricsControlsView.key)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .background(keys.ground.opacity(0.5), in: .rect(cornerRadius: 8))
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 8))
        .help(keys.names.unlock)
        .accessibilityLabel(keys.names.unlock)
    }
}

/// Takes the first click while another application is active.
final class FirstMouseHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// Never key or main, and stands where it is put, edges off the screen too.
final class FloatingPanel: NSPanel {
    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        isFloatingPanel = true
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        isExcludedFromWindowsMenu = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        animationBehavior = .none
        acceptsMouseMovedEvents = true
        allowsToolTipsWhenApplicationIsInactive = true
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }
}
