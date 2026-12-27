// The floating queue card beside the mini window, matching
// `docs/ui/floating/{macos-dark,parts-macos}.png` and `modules/oko/ui/src/mini.rs`.

import AppKit
import Observation
import SwiftUI

@MainActor
final class MiniQueueCardController {
    static let shared = MiniQueueCardController()
    static let cardSize = CGSize(width: 288, height: 320)

    private var panel: FloatingCardPanel?
    private let container = NSView(frame: .zero)
    private let mist = MistView(frame: .zero)
    private var hosting: CardHostingView<AnyView>?
    private let context = BernWindowContext(kind: 7, kindID: "mini_queue", isSettings: false, sessions: [])
    private let twig = TwigController()
    private lazy var pointer = FloatingPointer { [weak self] in self?.updateClickThrough() }
    private lazy var escape = FloatingEscapeMonitor { [weak self] in self?.close() }

    private var cardFrame = CGRect.zero
    private(set) var isOpen = false
    private var dragFrom: CGPoint?
    private var observationTask: Task<Void, Never>?
    private var observers: [NSObjectProtocol] = []
    private var appearanceWatch: NSKeyValueObservation?
    private var sampleLook: FloatingLook?

    var currentFrame: CGRect? { isOpen ? cardFrame : nil }

    func open(sampleMiniFrame: CGRect? = nil, sampleLook: FloatingLook? = nil) {
        self.sampleLook = sampleLook
        if isOpen {
            panel?.orderFrontRegardless()
            updateTwig(overrideBy: sampleMiniFrame)
            return
        }
        isOpen = true
        build()

        let by = sampleMiniFrame ?? MiniCardController.shared.currentFrame ?? defaultAnchor()
        let screen = floatingScreen(for: CGPoint(x: by.midX, y: by.midY))
        let work = screen?.visibleFrame ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
        cardFrame = FloatingPlace.beside(by, size: Self.cardSize, in: work, preferBelow: true)
        applyLook(effectiveLook)
        applyFrame()

        if sampleMiniFrame == nil, BernHost.shared.handle != nil {
            BernHost.shared.windowOpened(context)
        }

        MiniCardController.shared.onFrameChanged = { [weak self] delta, resized, settle in
            self?.followMini(delta: delta, resized: resized, settle: settle)
        }

        panel?.orderFrontRegardless()
        pointer.watch(true)
        escape.watch(sampleMiniFrame == nil)
        startWatching()
        updateClickThrough()
        updateTwig(overrideBy: sampleMiniFrame)
    }

    func close() {
        guard isOpen else { return }
        isOpen = false
        sampleLook = nil
        MiniCardController.shared.onFrameChanged = nil
        observationTask?.cancel()
        observationTask = nil
        stopSystemObservers()
        pointer.watch(false)
        escape.watch(false)
        twig.hide()
        panel?.ignoresMouseEvents = true
        panel?.orderOut(nil)
        if BernHost.shared.handle != nil, context.generation > 0 {
            BernHost.shared.windowClosed(context)
        }
    }

    func followMini(delta: CGSize, resized: Bool, settle: Bool) {
        guard isOpen else { return }
        if resized {
            if let by = MiniCardController.shared.currentFrame {
                let work = floatingScreen(for: CGPoint(x: by.midX, y: by.midY))?.visibleFrame
                    ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
                cardFrame = FloatingPlace.beside(by, size: Self.cardSize, in: work, preferBelow: true)
                applyFrame()
            }
            updateTwig()
            return
        }
        if delta != .zero {
            cardFrame = cardFrame.offsetBy(dx: delta.width, dy: delta.height)
            applyFrame()
        }
        if settle, let by = MiniCardController.shared.currentFrame {
            let work = floatingScreen(for: CGPoint(x: by.midX, y: by.midY))?.visibleFrame
                ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
            if !work.contains(cardFrame) || cardFrame.intersects(by) {
                cardFrame = FloatingPlace.beside(by, size: Self.cardSize, in: work, preferBelow: true)
                applyFrame()
            }
        }
        updateTwig()
    }

    private var effectiveLook: FloatingLook {
        (sampleLook ?? FloatingEngine.shared.look).cardLook
    }

    private func defaultAnchor() -> CGRect {
        let work = NSScreen.screens.first?.visibleFrame ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
        return CGRect(x: work.maxX - 368, y: work.maxY - 192, width: 320, height: 144)
    }

    private func build() {
        guard panel == nil else { return }
        let panel = FloatingCardPanel()
        panel.title = tr("oko.floating.queue")
        panel.onEscape = { [weak self] in self?.close() }
        container.wantsLayer = true
        let root = MiniQueueCardView(
            onDragStart: { [weak self] in self?.dragFrom = self?.cardFrame.origin },
            onDrag: { [weak self] delta in
                guard let self, let start = self.dragFrom else { return }
                self.cardFrame.origin = CGPoint(x: (start.x + delta.width).rounded(), y: (start.y + delta.height).rounded())
                self.applyFrame()
                self.updateTwig()
            },
            onDrop: { [weak self] in
                guard let self else { return }
                self.dragFrom = nil
                if let work = floatingScreen(for: CGPoint(x: self.cardFrame.midX, y: self.cardFrame.midY))?.visibleFrame {
                    self.cardFrame = FloatingPlace.clamp(self.cardFrame, into: work)
                    self.applyFrame()
                }
                self.updateTwig()
            })
            .environment(BernEngine.shared)
            .environment(context)
        let hosting = CardHostingView(rootView: AnyView(root))
        hosting.sizingOptions = []
        container.addSubview(mist)
        container.addSubview(hosting)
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
        hosting.frame = CGRect(x: edge, y: edge, width: cardFrame.width, height: cardFrame.height)
    }

    private func applyLook(_ look: FloatingLook) {
        panel?.appearance = look.theme.appearance
        mist.look = look
    }

    private func updateClickThrough() {
        guard isOpen, let panel else { return }
        let inside = cardFrame.contains(NSEvent.mouseLocation) || dragFrom != nil
        panel.ignoresMouseEvents = !inside
    }

    private func updateTwig(overrideBy: CGRect? = nil) {
        guard isOpen else {
            twig.hide()
            return
        }
        let by = overrideBy ?? MiniCardController.shared.currentFrame
        twig.update(from: by, to: cardFrame, look: effectiveLook)
    }

    private func startWatching() {
        observationTask?.cancel()
        observationTask = Task { [weak self] in
            let stream = Observations {
                FloatingEngine.shared.look
            }
            for await _ in stream {
                guard let self, self.isOpen else { break }
                self.applyLook(self.effectiveLook)
                self.updateTwig()
            }
        }
        stopSystemObservers()
        let workspace = NSWorkspace.shared.notificationCenter
        observers.append(workspace.addObserver(
            forName: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil, queue: .main
        ) { _ in
            MainActor.assumeIsolated {
                let controller = MiniQueueCardController.shared
                guard controller.isOpen else { return }
                controller.applyLook(controller.effectiveLook)
                controller.updateTwig()
            }
        })
        appearanceWatch = NSApplication.shared.observe(\.effectiveAppearance) { _, _ in
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    let controller = MiniQueueCardController.shared
                    guard controller.isOpen else { return }
                    controller.applyLook(controller.effectiveLook)
                    controller.updateTwig()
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

private struct MiniQueueCardView: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var onDragStart: @MainActor () -> Void
    var onDrag: @MainActor (CGSize) -> Void
    var onDrop: @MainActor () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(verbatim: tr("oko.floating.queue"))
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if !engine.module_enji_queue.isEmpty {
                    Text(verbatim: BernText.format("oko.floating.queueCount", ["count": BernText.arg(Int64(engine.module_enji_queue.count))]))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 4)

            if !engine.module_enji_miniHasQueue && engine.module_enji_queue.isEmpty {
                Spacer(minLength: 0)
                Text(verbatim: tr("oko.floating.queueEmpty"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                Spacer(minLength: 0)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            ForEach(engine.module_enji_queue, id: \.index) { song in
                                queueRow(song)
                                    .id(song.index)
                            }
                        }
                    }
                    .scrollIndicators(.automatic)
                    .onAppear {
                        proxy.scrollTo(engine.module_enji_queueAt, anchor: UnitPoint(x: 0.5, y: 0.33))
                    }
                    .onChange(of: engine.module_enji_miniPlaylistScrollTick) { _, _ in
                        proxy.scrollTo(engine.module_enji_queueAt, anchor: UnitPoint(x: 0.5, y: 0.33))
                    }
                }
            }
        }
        .padding(12)
        .frame(width: MiniQueueCardController.cardSize.width, height: MiniQueueCardController.cardSize.height, alignment: .topLeading)
        .background {
            CardDragSurface(onDragStart: onDragStart, onDrag: onDrag, onDrop: onDrop)
        }
    }

    private func queueRow(_ song: App_Song) -> some View {
        let current = song.index == engine.module_enji_queueAt
        return Button {
            engine.enjiPlayQueued(song.index, from: window)
        } label: {
            HStack(spacing: 12) {
                CoverView(url: song.cover.url, side: 32, corner: 6)
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: BernText.text(song.name))
                        .font(.system(size: 13, weight: current ? .semibold : .regular))
                        .lineLimit(1)
                    Text(verbatim: BernText.text(song.artists))
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                if current {
                    Text(verbatim: tr("oko.floating.playing"))
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                } else {
                    Text(verbatim: song.duration)
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 8)
            .frame(height: 40)
            .background(current ? Color.primary.opacity(0.10) : Color.clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(current ? .isSelected : [])
    }
}
