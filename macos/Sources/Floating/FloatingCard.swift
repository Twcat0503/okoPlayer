// Shared AppKit panel, hosting, drag, edge-resize and screen helpers for the
// floating cards (lyrics style, mini window, queue).

import AppKit
import SwiftUI

/// Nearest screen to `point`, or the primary screen when `point` is nil.
@MainActor
func floatingScreen(for point: CGPoint?) -> NSScreen? {
    guard let point else { return NSScreen.screens.first }
    func distance(_ frame: CGRect) -> CGFloat {
        hypot(
            max(frame.minX - point.x, 0, point.x - frame.maxX),
            max(frame.minY - point.y, 0, point.y - frame.maxY))
    }
    return NSScreen.screens.min { distance($0.frame) < distance($1.frame) }
}

/// Borderless, non-activating floating panel that can accept keyboard focus
/// when a control inside it is clicked (e.g., for Esc closing).
final class FloatingCardPanel: NSPanel {
    var onEscape: (() -> Void)?

    init() {
        super.init(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: true)
        isFloatingPanel = true
        becomesKeyOnlyIfNeeded = true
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

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }

    override func cancelOperation(_ sender: Any?) {
        if let onEscape {
            onEscape()
        } else {
            super.cancelOperation(sender)
        }
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53, let onEscape {
            onEscape()
            return
        }
        super.keyDown(with: event)
    }
}

/// `NSHostingView` that accepts the first click when inactive and optionally
/// forwards scroll-wheel events (used by the mini window for volume).
final class CardHostingView<Content: View>: NSHostingView<Content> {
    var onScrollWheel: ((NSEvent) -> Bool)?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func scrollWheel(with event: NSEvent) {
        if onScrollWheel?(event) == true {
            return
        }
        super.scrollWheel(with: event)
    }
}

/// Background drag target placed behind SwiftUI controls so dragging any
/// non-control area of a card moves it using screen coordinates.
struct CardDragSurface: View {
    var onDragStart: @MainActor () -> Void = {}
    var onDrag: @MainActor (CGSize) -> Void
    var onDrop: @MainActor () -> Void = {}
    @State private var start: NSPoint?

    var body: some View {
        Color.clear
            .contentShape(.rect)
            .gesture(
                DragGesture(minimumDistance: 3)
                    .onChanged { _ in
                        if start == nil {
                            start = NSEvent.mouseLocation
                            onDragStart()
                        }
                        guard let start else { return }
                        let now = NSEvent.mouseLocation
                        onDrag(CGSize(width: now.x - start.x, height: now.y - start.y))
                    }
                    .onEnded { _ in
                        guard start != nil else { return }
                        start = nil
                        onDrop()
                    }
            )
    }
}

/// Thin perimeter strip for edge-dragging the mini window between its three
/// discrete sizes.
final class CardEdgeStripView: NSView {
    let edge: MiniEdge
    var onResizeStart: (@MainActor (MiniEdge) -> Void)?
    var onResizeDrag: (@MainActor (MiniEdge, CGSize) -> Void)?
    var onResizeEnd: (@MainActor () -> Void)?
    private var start: NSPoint?

    init(edge: MiniEdge) {
        self.edge = edge
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) { nil }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func resetCursorRects() {
        let cursor: NSCursor = (edge == .left || edge == .right) ? .resizeLeftRight : .resizeUpDown
        addCursorRect(bounds, cursor: cursor)
    }

    override func mouseDown(with event: NSEvent) {
        start = NSEvent.mouseLocation
        onResizeStart?(edge)
    }

    override func mouseDragged(with event: NSEvent) {
        guard let start else { return }
        let now = NSEvent.mouseLocation
        onResizeDrag?(edge, CGSize(width: now.x - start.x, height: now.y - start.y))
    }

    override func mouseUp(with event: NSEvent) {
        guard start != nil else { return }
        start = nil
        onResizeEnd?()
    }
}

/// Watches Esc while a floating card is open and the app is active, even if
/// focus stayed in another window after clicking a non-activating control.
@MainActor
final class FloatingEscapeMonitor {
    private var monitor: Any?
    private let onEscape: @MainActor () -> Void

    init(_ onEscape: @escaping @MainActor () -> Void) {
        self.onEscape = onEscape
    }

    func watch(_ on: Bool) {
        if on, monitor == nil {
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [onEscape] event in
                if event.keyCode == 53 {
                    MainActor.assumeIsolated { onEscape() }
                    return nil
                }
                return event
            }
        } else if !on, let existing = monitor {
            NSEvent.removeMonitor(existing)
            monitor = nil
        }
    }
}
