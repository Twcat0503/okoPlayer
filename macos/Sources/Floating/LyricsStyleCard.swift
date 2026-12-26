// The lyrics style card: a floating mist card tethered to the desktop lyrics
// by a stationary twig, matching `docs/UI_FLOATING.md` and
// `modules/oko/ui/src/lib.rs::lyrics_style`.

import AppKit
import Observation
import SwiftUI

@MainActor
@Observable
private final class LyricsStyleCardState {
    var accent: Color = .okoAccent
}

@MainActor
final class LyricsStyleCardController {
    static let shared = LyricsStyleCardController()
    static let cardSize = CGSize(width: 288, height: 356)

    private var panel: FloatingCardPanel?
    private let container = NSView(frame: .zero)
    private let mist = MistView(frame: .zero)
    private var hosting: CardHostingView<AnyView>?
    private let context = BernWindowContext(kind: 5, kindID: "lyrics_style", isSettings: false, sessions: [])
    private let state = LyricsStyleCardState()
    private let twig = TwigController()
    private lazy var pointer = FloatingPointer { [weak self] in self?.updateClickThrough() }
    private lazy var escape = FloatingEscapeMonitor { [weak self] in self?.close() }

    private var cardFrame = CGRect.zero
    private var isOpen = false
    private var dragFrom: CGPoint?
    private var observationTask: Task<Void, Never>?
    private var observers: [NSObjectProtocol] = []
    private var appearanceWatch: NSKeyValueObservation?
    private var sampleLook: FloatingLook?

    var currentFrame: CGRect? { isOpen ? cardFrame : nil }

    func open(sampleLyricsFrame: CGRect? = nil, sampleWork: CGRect? = nil, sampleLook: FloatingLook? = nil) {
        self.sampleLook = sampleLook
        if isOpen {
            panel?.orderFrontRegardless()
            updateTwig()
            return
        }
        isOpen = true
        FloatingEngine.shared.styleCardOpen = true
        build()

        let by = sampleLyricsFrame ?? FloatingEngine.shared.lyricsFrame ?? defaultAnchor()
        let screen = floatingScreen(for: CGPoint(x: by.midX, y: by.midY))
        let work = sampleWork ?? screen?.visibleFrame ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
        cardFrame = FloatingPlace.beside(by, size: Self.cardSize, in: work, preferBelow: false)
        applyLook(effectiveLook)
        applyFrame()

        if sampleLyricsFrame == nil, BernHost.shared.handle != nil {
            BernHost.shared.windowOpened(context)
        }

        LyricsController.shared.onLyricsMoved = { [weak self] delta, settle in
            self?.nudge(by: delta, settle: settle)
        }

        panel?.orderFrontRegardless()
        if sampleLyricsFrame == nil, NSApplication.shared.isActive {
            panel?.makeKeyAndOrderFront(nil)
        }
        pointer.watch(true)
        escape.watch(sampleLyricsFrame == nil)
        startWatching()
        updateClickThrough()
        updateTwig(overrideBy: sampleLyricsFrame)
    }

    func close() {
        guard isOpen else { return }
        isOpen = false
        FloatingEngine.shared.styleCardOpen = false
        sampleLook = nil
        LyricsController.shared.onLyricsMoved = nil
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

    func nudge(by delta: CGSize, settle: Bool) {
        guard isOpen else { return }
        if delta != .zero {
            cardFrame = cardFrame.offsetBy(dx: delta.width, dy: delta.height)
            applyFrame()
        }
        if settle, let by = FloatingEngine.shared.lyricsFrame {
            let screen = floatingScreen(for: CGPoint(x: by.midX, y: by.midY))
            let work = screen?.visibleFrame ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
            let outOfWork = !work.contains(cardFrame)
            if outOfWork || cardFrame.intersects(by) {
                cardFrame = FloatingPlace.beside(by, size: Self.cardSize, in: work, preferBelow: false)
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
        return CGRect(x: work.midX - 240, y: work.minY + work.height * 0.1, width: 480, height: 96)
    }

    private func build() {
        guard panel == nil else { return }
        let panel = FloatingCardPanel()
        panel.title = tr("oko.floating.lyricsStyle")
        panel.onEscape = { [weak self] in self?.close() }
        container.wantsLayer = true
        let root = LyricsStyleCardView(
            state: state,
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
            .environment(FloatingEngine.shared)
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
        let appearance = look.theme.appearance
        panel?.appearance = appearance
        mist.look = look
        let resolved = appearance ?? NSApp.effectiveAppearance
        let palette = FloatingPalette.of(look.theme, in: resolved)
        state.accent = Color(nsColor: palette.accent)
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
        let by = overrideBy ?? FloatingEngine.shared.lyricsFrame
        twig.update(from: by, to: cardFrame, look: effectiveLook)
    }

    private func startWatching() {
        observationTask?.cancel()
        struct Snapshot: Equatable {
            var look: FloatingLook
            var lyricsFrame: CGRect?
            var hasLyrics: Bool
        }
        observationTask = Task { [weak self] in
            let stream = Observations {
                Snapshot(
                    look: FloatingEngine.shared.look,
                    lyricsFrame: FloatingEngine.shared.lyricsFrame,
                    hasLyrics: FloatingEngine.shared.lyrics != nil)
            }
            for await next in stream {
                guard let self, self.isOpen else { break }
                if self.sampleLook == nil && !next.hasLyrics {
                    self.close()
                    break
                }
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
                let controller = LyricsStyleCardController.shared
                guard controller.isOpen else { return }
                controller.applyLook(controller.effectiveLook)
                controller.updateTwig()
            }
        })
        appearanceWatch = NSApplication.shared.observe(\.effectiveAppearance) { _, _ in
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    let controller = LyricsStyleCardController.shared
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

private struct LyricsStyleCardView: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    let state: LyricsStyleCardState
    var onDragStart: @MainActor () -> Void
    var onDrag: @MainActor (CGSize) -> Void
    var onDrop: @MainActor () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(verbatim: tr("oko.floating.lyricsStyle"))
                .font(.headline)
                .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(verbatim: tr("oko.floating.size"))
                    Spacer()
                    Text(verbatim: "\(Int(engine.module_enji_desktopStyle.primarySize.rounded()))")
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                Slider(
                    value: Binding(
                        get: { min(max(engine.module_enji_desktopStyle.primarySize, 16), 60) },
                        set: { engine.okoSetFloatingSize($0.rounded(), from: window) }),
                    in: 16...60
                ) {
                    Text(verbatim: tr("oko.floating.size"))
                }
                .labelsHidden()
                .controlSize(.small)
                .accessibilityLabel(tr("oko.floating.size"))
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(verbatim: tr("oko.floating.density"))
                    Spacer()
                    Text(verbatim: "\(Int(engine.module_oko_lyricDensity.rounded()))%")
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                Slider(
                    value: Binding(
                        get: { min(max(engine.module_oko_lyricDensity, 0), 100) },
                        set: { engine.okoSetLyricDensity($0.rounded(), from: window) }),
                    in: 0...100
                ) {
                    Text(verbatim: tr("oko.floating.density"))
                }
                .labelsHidden()
                .controlSize(.small)
                .accessibilityLabel(tr("oko.floating.density"))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(verbatim: tr("oko.floating.secondLine"))
                Picker(
                    tr("oko.floating.secondLine"),
                    selection: Binding(
                        get: { engine.module_oko_lyricSecondLine },
                        set: { engine.okoSetLyricSecondLine($0, from: window) })
                ) {
                    ForEach(App_LyricSecondLine.allCases, id: \.self) { option in
                        Text(verbatim: option.bernLabel).tag(option)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(maxWidth: .infinity)
            }

            Toggle(isOn: Binding(
                get: { engine.module_oko_lyricByWord },
                set: { engine.okoSetLyricByWord($0, from: window) })
            ) {
                Text(verbatim: tr("oko.floating.byWord"))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .toggleStyle(.switch)

            Toggle(isOn: Binding(
                get: { engine.module_oko_lyricBreaks },
                set: { engine.okoSetLyricBreaks($0, from: window) })
            ) {
                Text(verbatim: tr("oko.floating.breaks"))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .toggleStyle(.switch)

            Spacer(minLength: 0)
        }
        .padding(20)
        .frame(width: LyricsStyleCardController.cardSize.width, height: LyricsStyleCardController.cardSize.height, alignment: .topLeading)
        .tint(state.accent)
        .background {
            CardDragSurface(onDragStart: onDragStart, onDrag: onDrag, onDrop: onDrop)
        }
    }
}
