// Controller for the floating mini window card (`mini_card`): manages its
// mist, three discrete sizes, edge-drag resizing, hover state, click-through
// soft edge, scroll-wheel volume and persisted frame.

import AppKit
import Observation
import SwiftUI

@MainActor
@Observable
final class MiniCardState {
    var hovered = false
    var size: FloatingMiniSize = .medium
    var showsLyrics = false
    var accent: Color = .okoAccent
    var dark = false
    var contrast = false
}

@MainActor
final class MiniCardController {
    static let shared = MiniCardController()

    private static let frameKey = "oko.float.mini.frame"
    private static let leaveDelay: TimeInterval = 0.14
    private static let edgeThickness: CGFloat = 6

    private var panel: FloatingCardPanel?
    private let container = NSView(frame: .zero)
    private let mist = MistView(frame: .zero)
    private var hosting: CardHostingView<AnyView>?
    private var edgeStrips: [CardEdgeStripView] = []
    private let context = BernWindowContext(kind: 6, kindID: "mini_card", isSettings: false, sessions: [])
    private let state = MiniCardState()
    private lazy var pointer = FloatingPointer { [weak self] in self?.handlePointer() }

    private var cardFrame = CGRect.zero
    private var isOpen = false
    private var dragging = false
    private var resizing = false
    private var dragFrom: CGPoint?
    private var resizeStartFrame = CGRect.zero
    private var scrollAccumulator: CGFloat = 0
    private var leaveTimer: Timer?
    private var forcedHover: Bool?
    private var sampleMode = false
    private var sampleLook: FloatingLook?
    private var observationTask: Task<Void, Never>?
    private var observers: [NSObjectProtocol] = []
    private var appearanceWatch: NSKeyValueObservation?

    var onFrameChanged: ((_ delta: CGSize, _ resized: Bool, _ settle: Bool) -> Void)?
    var currentFrame: CGRect? { isOpen ? cardFrame : nil }

    func open(
        sampleFrame: CGRect? = nil,
        sampleSize: FloatingMiniSize? = nil,
        sampleHover: Bool? = nil,
        sampleShowsLyrics: Bool = false,
        sampleLook: FloatingLook? = nil
    ) {
        self.sampleMode = sampleFrame != nil
        self.sampleLook = sampleLook
        self.forcedHover = sampleHover
        if let sampleShowsLyricsVal = sampleFrame != nil ? sampleShowsLyrics : nil {
            state.showsLyrics = sampleShowsLyricsVal
        }
        if isOpen {
            panel?.orderFrontRegardless()
            return
        }
        isOpen = true
        let initialSize = sampleSize ?? FloatingEngine.shared.miniSize
        state.size = initialSize
        state.hovered = sampleHover ?? false

        let dims = MiniSizing.dimensions(of: initialSize)
        if let sampleFrame {
            cardFrame = CGRect(origin: sampleFrame.origin, size: dims)
        } else if let saved = Self.savedFrame() {
            let work = floatingScreen(for: CGPoint(x: saved.midX, y: saved.midY))?.visibleFrame
                ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
            cardFrame = MiniSizing.resized(from: saved, to: initialSize, in: work)
        } else {
            let work = NSScreen.screens.first?.visibleFrame ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
            cardFrame = CGRect(
                x: (work.maxX - dims.width - 48).rounded(),
                y: (work.maxY - dims.height - 48).rounded(),
                width: dims.width,
                height: dims.height)
        }

        build()
        applyLook(effectiveLook)
        applyFrame()
        FloatingEngine.shared.miniFrame = cardFrame

        if !sampleMode, BernHost.shared.handle != nil {
            BernHost.shared.windowOpened(context)
        }

        panel?.orderFrontRegardless()
        pointer.watch(!sampleMode)
        if !sampleMode {
            startWatching()
            handlePointer()
        } else {
            panel?.ignoresMouseEvents = false
        }
    }

    func close() {
        guard isOpen else { return }
        isOpen = false
        leaveTimer?.invalidate()
        leaveTimer = nil
        observationTask?.cancel()
        observationTask = nil
        stopSystemObservers()
        pointer.watch(false)
        if !sampleMode {
            saveFrame()
        }
        FloatingEngine.shared.miniFrame = nil
        sampleMode = false
        sampleLook = nil
        forcedHover = nil
        panel?.ignoresMouseEvents = true
        panel?.orderOut(nil)
        if BernHost.shared.handle != nil, context.generation > 0 {
            BernHost.shared.windowClosed(context)
        }
    }

    private var effectiveLook: FloatingLook {
        (sampleLook ?? FloatingEngine.shared.look).cardLook
    }

    private static func savedFrame() -> CGRect? {
        guard let values = UserDefaults.standard.array(forKey: frameKey) as? [Double], values.count == 4 else {
            return nil
        }
        let rect = CGRect(x: values[0], y: values[1], width: values[2], height: values[3])
        return rect.width > 0 && rect.height > 0 ? rect : nil
    }

    private func saveFrame() {
        guard !sampleMode, cardFrame.width > 0, cardFrame.height > 0 else { return }
        UserDefaults.standard.set(
            [Double(cardFrame.origin.x), Double(cardFrame.origin.y), Double(cardFrame.width), Double(cardFrame.height)],
            forKey: Self.frameKey)
    }

    private func build() {
        guard panel == nil else { return }
        let panel = FloatingCardPanel()
        panel.title = tr("app.0.4.title")
        panel.onEscape = {
            if MiniQueueCardController.shared.isOpen {
                MiniQueueCardController.shared.close()
            }
        }
        container.wantsLayer = true
        let root = MiniCardView(
            state: state,
            onDragStart: { [weak self] in self?.beginDrag() },
            onDrag: { [weak self] delta in self?.updateDrag(delta) },
            onDrop: { [weak self] in self?.endDrag() })
            .environment(BernEngine.shared)
            .environment(context)
            .environment(FloatingEngine.shared)
        let hosting = CardHostingView(rootView: AnyView(root))
        hosting.sizingOptions = []
        hosting.onScrollWheel = { [weak self] event in self?.handleScroll(event) ?? false }
        container.addSubview(mist)
        container.addSubview(hosting)

        let edges: [MiniEdge] = [.left, .right, .top, .bottom]
        edgeStrips = edges.map { edge in
            let strip = CardEdgeStripView(edge: edge)
            strip.onResizeStart = { [weak self] edge in self?.beginResize(edge) }
            strip.onResizeDrag = { [weak self] edge, delta in self?.updateResize(edge, delta: delta) }
            strip.onResizeEnd = { [weak self] in self?.endResize() }
            container.addSubview(strip)
            return strip
        }

        panel.contentView = container
        self.hosting = hosting
        self.panel = panel
    }

    private func applyFrame() {
        guard let panel, let hosting else { return }
        let edge = MistView.edge
        let outer = cardFrame.insetBy(dx: -edge, dy: -edge)
        if panel.frame != outer {
            panel.setFrame(outer, display: false)
        }
        container.frame = CGRect(origin: .zero, size: outer.size)
        mist.frame = container.bounds
        let local = CGRect(x: edge, y: edge, width: cardFrame.width, height: cardFrame.height)
        hosting.frame = local

        let t = Self.edgeThickness
        for strip in edgeStrips {
            switch strip.edge {
            case .left:
                strip.frame = CGRect(x: local.minX, y: local.minY + t, width: t, height: max(0, local.height - 2 * t))
            case .right:
                strip.frame = CGRect(x: local.maxX - t, y: local.minY + t, width: t, height: max(0, local.height - 2 * t))
            case .top:
                strip.frame = CGRect(x: local.minX + t, y: local.maxY - t, width: max(0, local.width - 2 * t), height: t)
            case .bottom:
                strip.frame = CGRect(x: local.minX + t, y: local.minY, width: max(0, local.width - 2 * t), height: t)
            }
        }
        panel.invalidateCursorRects(for: container)
    }

    private func applyLook(_ look: FloatingLook) {
        let appearance = look.theme.appearance
        panel?.appearance = appearance
        mist.look = look
        let resolved = appearance ?? NSApp.effectiveAppearance
        let palette = FloatingPalette.of(look.theme, in: resolved)
        state.accent = Color(nsColor: palette.accent)
        state.dark = palette.dark
        state.contrast = palette.contrast
    }

    // MARK: - Body drag

    private func beginDrag() {
        dragging = true
        dragFrom = cardFrame.origin
    }

    private func updateDrag(_ delta: CGSize) {
        guard dragging, let start = dragFrom else { return }
        let prev = cardFrame.origin
        cardFrame.origin = CGPoint(x: (start.x + delta.width).rounded(), y: (start.y + delta.height).rounded())
        applyFrame()
        FloatingEngine.shared.miniFrame = cardFrame
        let step = CGSize(width: cardFrame.minX - prev.x, height: cardFrame.minY - prev.y)
        if step != .zero {
            onFrameChanged?(step, false, false)
        }
    }

    private func endDrag() {
        guard dragging else { return }
        dragging = false
        dragFrom = nil
        if let work = floatingScreen(for: CGPoint(x: cardFrame.midX, y: cardFrame.midY))?.visibleFrame {
            cardFrame = FloatingPlace.clamp(cardFrame, into: work)
            applyFrame()
        }
        FloatingEngine.shared.miniFrame = cardFrame
        saveFrame()
        onFrameChanged?(.zero, false, true)
        handlePointer()
    }

    // MARK: - Edge-drag resize

    private func beginResize(_ edge: MiniEdge) {
        resizing = true
        resizeStartFrame = cardFrame
    }

    private func updateResize(_ edge: MiniEdge, delta: CGSize) {
        guard resizing else { return }
        let (nextSize, candidate) = MiniSizing.dragged(start: resizeStartFrame, edge: edge, delta: delta)
        guard nextSize != state.size else { return }
        let work = floatingScreen(for: CGPoint(x: resizeStartFrame.midX, y: resizeStartFrame.midY))?.visibleFrame
            ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
        cardFrame = FloatingPlace.clamp(candidate, into: work)
        state.size = nextSize
        applyFrame()
        FloatingEngine.shared.miniFrame = cardFrame
        FloatingEngine.shared.miniSized(nextSize)
        onFrameChanged?(.zero, true, true)
    }

    private func endResize() {
        guard resizing else { return }
        resizing = false
        saveFrame()
        handlePointer()
    }

    // MARK: - External size change

    private func applyExternalSize(_ next: FloatingMiniSize) {
        guard isOpen, !resizing, next != state.size else { return }
        let work = floatingScreen(for: CGPoint(x: cardFrame.midX, y: cardFrame.midY))?.visibleFrame
            ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
        cardFrame = MiniSizing.resized(from: cardFrame, to: next, in: work)
        state.size = next
        applyFrame()
        FloatingEngine.shared.miniFrame = cardFrame
        saveFrame()
        onFrameChanged?(.zero, true, true)
    }

    // MARK: - Pointer & scroll wheel

    private func handlePointer() {
        guard isOpen, let panel else { return }
        let over = cardFrame.contains(NSEvent.mouseLocation)
        panel.ignoresMouseEvents = !(over || dragging || resizing)
        if let forcedHover {
            state.hovered = forcedHover
            return
        }
        if over || dragging || resizing {
            leaveTimer?.invalidate()
            leaveTimer = nil
            if !state.hovered {
                state.hovered = true
            }
        } else if state.hovered && leaveTimer == nil {
            leaveTimer = Timer.scheduledTimer(withTimeInterval: Self.leaveDelay, repeats: false) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    self.leaveTimer = nil
                    if !self.cardFrame.contains(NSEvent.mouseLocation), !self.dragging, !self.resizing {
                        self.state.hovered = false
                    }
                }
            }
        }
    }

    private func handleScroll(_ event: NSEvent) -> Bool {
        guard !sampleMode else { return true }
        let delta = event.hasPreciseScrollingDeltas ? event.scrollingDeltaY : event.scrollingDeltaY * 12
        guard delta != 0 else { return true }
        scrollAccumulator += delta
        if abs(scrollAccumulator) >= 12 {
            let up = scrollAccumulator > 0
            scrollAccumulator = 0
            BernEngine.shared.enjiStepVolume(up, from: context)
        }
        return true
    }

    // MARK: - Observation

    private func startWatching() {
        observationTask?.cancel()
        struct Snapshot: Equatable {
            var look: FloatingLook
            var size: FloatingMiniSize
        }
        observationTask = Task { [weak self] in
            let stream = Observations {
                Snapshot(look: FloatingEngine.shared.look, size: FloatingEngine.shared.miniSize)
            }
            for await next in stream {
                guard let self, self.isOpen else { break }
                self.applyLook(self.effectiveLook)
                self.applyExternalSize(next.size)
            }
        }
        stopSystemObservers()
        let workspace = NSWorkspace.shared.notificationCenter
        observers.append(workspace.addObserver(
            forName: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil, queue: .main
        ) { _ in
            MainActor.assumeIsolated {
                let controller = MiniCardController.shared
                guard controller.isOpen else { return }
                controller.applyLook(controller.effectiveLook)
            }
        })
        appearanceWatch = NSApplication.shared.observe(\.effectiveAppearance) { _, _ in
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    let controller = MiniCardController.shared
                    guard controller.isOpen else { return }
                    controller.applyLook(controller.effectiveLook)
                }
            }
        }
    }

    private func stopSystemObservers() {
        observers.forEach(NSWorkspace.shared.notificationCenter.removeObserver)
        observers.removeAll()
        appearanceWatch?.invalidate()
        appearanceWatch = nil
    }
}
