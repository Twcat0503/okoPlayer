// The desktop lyrics: what shows when, where, and who takes the clicks. The
// behaviour and the measures are those of `crates/oko-float/src/win.rs`.

import AppKit
import Observation
import SwiftUI

/// The content of the lyrics' panel: the card is what it is dragged by.
private final class LyricsContentView: NSView {
    var grab: (NSPoint) -> Bool = { _ in false }
    var dragged: (CGSize) -> Void = { _ in }
    var dropped: () -> Void = {}
    private var start: NSPoint?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func hitTest(_ point: NSPoint) -> NSView? {
        let local = convert(point, from: superview)
        if let hit = super.hitTest(point), hit !== self, grab(local) || hit.isDescendant(of: self) {
            return hit
        }
        return grab(local) ? self : nil
    }

    override func mouseDown(with event: NSEvent) {
        start = NSEvent.mouseLocation
    }

    override func mouseDragged(with event: NSEvent) {
        guard let start else { return }
        let now = NSEvent.mouseLocation
        dragged(CGSize(width: now.x - start.x, height: now.y - start.y))
    }

    override func mouseUp(with event: NSEvent) {
        guard start != nil else { return }
        start = nil
        dropped()
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        // So that the pointer's moves reach this application while another is active.
        addTrackingArea(NSTrackingArea(
            rect: .zero, options: [.activeAlways, .mouseMoved, .mouseEnteredAndExited, .inVisibleRect], owner: self))
    }
}

@MainActor
final class LyricsController {
    static let shared = LyricsController()

    /// What the mist grows by for the controls, and their lap over the card.
    private static let growth: CGFloat = 44
    private static let lap: CGFloat = 4
    /// What is left of locked lyrics under the pointer.
    private static let faint: CGFloat = 0.3
    private static let come = 0.45
    private static let go = 0.7
    private static let grow = 0.2
    /// How long something new stays before it may dissolve.
    private static let linger = 4.0
    /// How long the pointer must be there: passing over is not staying.
    private static let dwell = 0.12
    private static let placeKey = "oko.float.lyrics.place"

    /// For the sample mode: nothing of the user's is read or written, the
    /// lyrics stand where it says and the pointer is where it says.
    var sample: (anchor: CGPoint, pointer: CGPoint)?
    /// Notified when the lyrics card moves during a drag or finishes settling.
    var onLyricsMoved: ((_ delta: CGSize, _ settle: Bool) -> Void)?

    private struct State: Sendable {
        var lyrics: FloatingLyrics?
        var carded: Bool
    }

    private struct Drawn: Equatable {
        var lines: [FloatingLine]
        var look: FloatingLook
        var palette: FloatingPalette
        var scale: CGFloat
        var limit: CGFloat
    }

    private var lyrics: FloatingLyrics?
    private var carded = false
    private var song: Int64?

    private var panel: FloatingPanel?
    private let content = LyricsContentView()
    private let mist = MistView(frame: .zero)
    private let words = LyricsLinesView(frame: .zero)
    private let keys = LyricsKeys()
    private var controls: NSView?
    private var unlock: FloatingPanel?

    private var drawn: Drawn?
    private var card: CGSize?
    /// The lines showing now, with their routes.
    private var lines: [FloatingLine] = []
    /// The middle of the card's bottom edge, once it was moved.
    private var anchor: CGPoint?
    private var cardFrame = CGRect.zero
    /// There is no room below: the controls stand above.
    private var up = false
    private var over = false
    private var open = false
    private var shown = false
    private var alpha: CGFloat = 0
    private var fadeCount = 0
    private var dragFrom: CGPoint?
    private var lingerUntil: Date?
    private var asleep: Set<String> = []

    private var lightTimer: Timer?
    private var turnTimer: Timer?
    private var dwellTimer: Timer?
    private lazy var pointer = FloatingPointer { [weak self] in self?.look() }
    private var observers: [NSObjectProtocol] = []
    private var appearanceWatch: NSKeyValueObservation?
    private var started = false

    func start() {
        guard !started else { return }
        started = true
        anchor = sample?.anchor ?? Self.savedPlace()
        watchSystem()
        Task {
            let changes = Observations {
                State(lyrics: FloatingEngine.shared.lyrics, carded: FloatingEngine.shared.styleCardOpen)
            }
            for await state in changes {
                take(state)
            }
        }
    }

    private static func savedPlace() -> CGPoint? {
        guard let place = UserDefaults.standard.array(forKey: placeKey) as? [Double], place.count == 2 else { return nil }
        return CGPoint(x: place[0], y: place[1])
    }

    // MARK: - What to show

    private func take(_ state: State) {
        carded = state.carded
        guard let next = state.lyrics else {
            if lyrics != nil { hide() }
            return
        }
        if song != next.song {
            song = next.song
            lingerUntil = Date(timeIntervalSinceNow: Self.linger)
        }
        lyrics = next
        refresh()
    }

    private func hide() {
        lyrics = nil
        song = nil
        over = false
        stopTimers()
        pointer.watch(false)
        fade(to: 0, in: span(Self.grow))
        shown = false
        unlock?.orderOut(nil)
        panel?.ignoresMouseEvents = true
        FloatingEngine.shared.lyricsFrame = nil
    }

    /// Nothing moves: the system or the person asks for that.
    private var still: Bool {
        NSWorkspace.shared.accessibilityDisplayShouldReduceMotion || lyrics?.look.lowPower == true
    }

    private func span(_ duration: Double) -> Double { still ? 0 : duration }

    private var row: Bool {
        guard let lyrics, !lyrics.locked else { return false }
        return over || carded
    }

    /// Bring everything to what the lyrics say now.
    private func refresh() {
        guard asleep.isEmpty, let lyrics else { return }
        let second = lyrics.second
        var next = lyrics.lines(at: second)
        if still {
            for index in next.indices { next[index].route = nil }
        }
        let now = Date()
        lingerUntil = lingerUntil.flatMap { $0 > now ? $0 : nil }
        let held = lingerUntil != nil || dragFrom != nil || carded || (over && !lyrics.locked)
        let gone = lyrics.gone(at: second) && !held
        // What goes stays as it was; what comes is drawn first.
        if !gone {
            build()
            draw(next, of: lyrics)
        }
        let visible = !gone && card != nil
        if !visible { over = false }
        if visible {
            place(animated: shown)
        }
        let locked = lyrics.locked
        let faint = over && locked
        fade(
            to: visible ? (faint ? Self.faint : 1) : 0,
            in: span(visible != shown ? (visible ? Self.come : Self.go) : Self.grow))
        shown = visible
        pointer.watch(visible)
        showControls(lyrics)
        takeClicks()

        setLighting()
        turnTimer?.invalidate()
        turnTimer = nil
        let turn = lyrics.turn(after: second).map { $0 - second }
        let wait = [turn, lingerUntil?.timeIntervalSince(now)].compactMap { $0 }.min()
        if let wait {
            turnTimer = timer(min(wait + 0.005, 600), repeats: false) { $0.refresh() }
        }
        FloatingEngine.shared.lyricsFrame = visible ? whole : nil
    }

    // MARK: - The panel

    private func build() {
        guard panel == nil else { return }
        let panel = FloatingPanel()
        panel.ignoresMouseEvents = true
        panel.alphaValue = 0
        content.wantsLayer = true
        content.grab = { [weak self] point in self?.grabs(point) ?? false }
        content.dragged = { [weak self] by in self?.drag(by) }
        content.dropped = { [weak self] in self?.drop() }
        let controls = FirstMouseHostingView(rootView: LyricsControlsView(keys: keys))
        controls.sizingOptions = []
        controls.alphaValue = 0
        controls.setFrameSize(LyricsControlsView.size)
        content.addSubview(mist)
        content.addSubview(words)
        content.addSubview(controls)
        panel.contentView = content
        self.controls = controls
        self.panel = panel
        observers.append(NotificationCenter.default.addObserver(
            forName: NSWindow.didChangeOcclusionStateNotification, object: panel, queue: .main
        ) { _ in
            MainActor.assumeIsolated { LyricsController.shared.setLighting() }
        })
    }

    /// The screen `point` is on, or the nearest one; the main one without a point.
    private func screen(of point: CGPoint?) -> NSScreen? {
        guard let point else { return NSScreen.screens.first }
        let probe = CGPoint(x: point.x, y: point.y + 1)
        func distance(_ frame: CGRect) -> CGFloat {
            hypot(max(frame.minX - probe.x, 0, probe.x - frame.maxX), max(frame.minY - probe.y, 0, probe.y - frame.maxY))
        }
        return NSScreen.screens.min { distance($0.frame) < distance($1.frame) }
    }

    private func draw(_ next: [FloatingLine], of lyrics: FloatingLyrics) {
        guard let screen = screen(of: anchor) else { return }
        panel?.appearance = lyrics.look.theme.appearance
        panel?.title = lyrics.names.window
        unlock?.appearance = lyrics.look.theme.appearance
        mist.look = lyrics.look
        let appearance = lyrics.look.theme.appearance ?? NSApp.effectiveAppearance
        let palette = FloatingPalette.of(lyrics.look.theme, in: appearance)
        // The clocks do not matter to the picture.
        let wanted = Drawn(
            lines: next.map { line in
                var line = line
                line.route = line.route.map { _ in FloatingRoute(points: [], clock: 0, since: 0) }
                return line
            },
            look: lyrics.look, palette: palette, scale: screen.backingScaleFactor, limit: screen.frame.width * 0.9)
        lines = next
        if drawn != wanted {
            drawn = wanted
            let picture = LyricsPicture.draw(next, look: lyrics.look, palette: palette, limit: wanted.limit, scale: wanted.scale)
            card = picture?.size
            if let picture {
                words.show(picture, scale: wanted.scale)
                words.setAccessibilityValue(next.map(\.text).joined(separator: "\n"))
            }
        }
        // The clock may have jumped.
        words.light(lines)
        keys.names = lyrics.names
        keys.playing = lyrics.playing
        keys.translated = lyrics.translated
        keys.carded = carded
        keys.bare = palette.contrast ? 0 : lyrics.look.bare
        keys.accent = Color(nsColor: palette.accent)
        keys.ground = Color(nsColor: palette.tint)
    }

    /// Put the card where it belongs, whole on its screen.
    private func place(animated: Bool) {
        guard let panel, let controls, let card, let screen = screen(of: anchor) else { return }
        let frame = screen.frame
        let work = screen.visibleFrame
        let at = anchor ?? CGPoint(x: work.midX, y: work.minY + work.height * 0.1)
        let left = max(min(at.x - card.width / 2, frame.maxX - card.width), frame.minX).rounded()
        let bottom = max(min(at.y, work.maxY - card.height), frame.minY).rounded()
        cardFrame = CGRect(x: left, y: bottom, width: card.width, height: card.height)
        // The controls stay clear of the Dock.
        up = bottom - Self.growth < work.minY && cardFrame.maxY + Self.growth <= work.maxY

        // As wide as the card may ever be, so that lines of another width do
        // not resize the window while the mist moves to them.
        let edge = MistView.edge
        let width = max((frame.width * 0.9).rounded(.up), card.width) + 2 * edge
        let next = CGRect(
            x: (cardFrame.midX - width / 2).rounded(), y: cardFrame.minY - Self.growth - edge,
            width: width, height: card.height + 2 * (Self.growth + edge))
        let was = mist.frame.offsetBy(dx: panel.frame.minX - next.minX, dy: panel.frame.minY - next.minY)
        if panel.frame != next {
            panel.setFrame(next, display: false)
        }
        let local = cardFrame.offsetBy(dx: -next.minX, dy: -next.minY)
        words.frame = local
        let row = controlsRect.offsetBy(dx: -next.minX, dy: -next.minY)
        controls.frame = CGRect(
            x: (row.midX - LyricsControlsView.size.width / 2).rounded(),
            // Against the card, lapping over its edge.
            y: up ? local.maxY - Self.lap : local.minY + Self.lap - LyricsControlsView.key,
            width: LyricsControlsView.size.width, height: LyricsControlsView.size.height)

        var ground = local
        if self.row {
            ground.size.height += Self.growth
            if !up { ground.origin.y -= Self.growth }
        }
        ground = ground.insetBy(dx: -edge, dy: -edge)
        let duration = animated ? span(Self.grow) : 0
        if duration > 0, was.width > 0 {
            mist.frame = was
            NSAnimationContext.runAnimationGroup { context in
                context.duration = duration
                context.timingFunction = Self.ease
                mist.animator().frame = ground
            }
        } else {
            mist.frame = ground
        }
    }

    private static var ease: CAMediaTimingFunction { CAMediaTimingFunction(controlPoints: 0.33, 1, 0.68, 1) }

    /// Where the controls take the pointer, on the screen.
    private var controlsRect: CGRect {
        CGRect(
            x: cardFrame.minX, y: up ? cardFrame.maxY - Self.lap : cardFrame.minY - Self.growth,
            width: cardFrame.width, height: Self.growth + Self.lap)
    }

    /// The lyrics with their controls.
    private var whole: CGRect {
        lyrics?.locked == true ? cardFrame : cardFrame.union(controlsRect)
    }

    private func fade(to target: CGFloat, in duration: Double) {
        guard let panel, target != alpha else { return }
        alpha = target
        fadeCount += 1
        let count = fadeCount
        if target > 0, !panel.isVisible {
            panel.alphaValue = 0
            panel.orderFrontRegardless()
        }
        NSAnimationContext.runAnimationGroup { context in
            context.duration = duration
            context.timingFunction = Self.ease
            panel.animator().alphaValue = target
        } completionHandler: {
            MainActor.assumeIsolated {
                let controller = LyricsController.shared
                if target == 0, count == controller.fadeCount {
                    controller.panel?.orderOut(nil)
                }
            }
        }
    }

    private func showControls(_ lyrics: FloatingLyrics) {
        guard let controls else { return }
        controls.isHidden = lyrics.locked
        let next = row && shown
        if next != open {
            open = next
            NSAnimationContext.runAnimationGroup { context in
                context.duration = span(Self.grow)
                context.timingFunction = Self.ease
                controls.animator().alphaValue = next ? 1 : 0
            }
        }
        if lyrics.locked && over && shown {
            showUnlock(lyrics)
        } else {
            unlock?.orderOut(nil)
        }
    }

    /// Locked lyrics take no clicks, so the button to unlock them is a window
    /// of its own, at their side.
    private func showUnlock(_ lyrics: FloatingLyrics) {
        let unlock = self.unlock ?? {
            let panel = FloatingPanel()
            panel.contentView = FirstMouseHostingView(rootView: LyricsUnlockView(keys: keys))
            self.unlock = panel
            return panel
        }()
        unlock.appearance = lyrics.look.theme.appearance
        unlock.title = lyrics.names.unlock
        let side = LyricsControlsView.key
        let right = screen(of: anchor)?.frame.maxX ?? .infinity
        let x = cardFrame.maxX + side <= right ? cardFrame.maxX : cardFrame.minX - side
        unlock.setFrame(CGRect(x: x, y: (cardFrame.midY - side / 2).rounded(), width: side, height: side), display: true)
        unlock.orderFrontRegardless()
    }

    // MARK: - The pointer

    private var pointerAt: CGPoint { sample?.pointer ?? NSEvent.mouseLocation }

    private var pointerThere: Bool {
        let point = pointerAt
        return cardFrame.contains(point) || (row && controlsRect.contains(point))
    }

    /// The card and the row take clicks; the soft edge, and all of locked
    /// lyrics, let them through to what lies behind.
    private func takeClicks() {
        panel?.ignoresMouseEvents = !(shown && lyrics?.locked == false && (dragFrom != nil || pointerThere))
    }

    /// The pointer came, moved or left.
    private func look() {
        guard shown, dragFrom == nil, let lyrics else { return }
        takeClicks()
        if pointerThere {
            if over { return }
            if lyrics.locked {
                over = true
                refresh()
            } else if dwellTimer == nil {
                dwellTimer = timer(Self.dwell, repeats: false) { controller in
                    controller.dwellTimer = nil
                    if controller.shown, controller.pointerThere {
                        controller.over = true
                        controller.refresh()
                    }
                }
            }
        } else {
            dwellTimer?.invalidate()
            dwellTimer = nil
            // The unlock button is beside the card, and keeps it faint.
            if let unlock, unlock.isVisible, unlock.frame.contains(pointerAt) { return }
            if over {
                over = false
                refresh()
            }
        }
    }

    /// Tell the pointer anew, as if it had just come.
    func lookAgain() {
        look()
    }

    // MARK: - Dragging

    /// Whether `point` of the panel is on the card or its controls.
    private func grabs(_ point: NSPoint) -> Bool {
        guard let panel, shown else { return false }
        let at = CGPoint(x: point.x + panel.frame.minX, y: point.y + panel.frame.minY)
        return cardFrame.contains(at) || (row && controlsRect.contains(at))
    }

    private func drag(_ by: CGSize) {
        let from = dragFrom ?? CGPoint(x: cardFrame.midX, y: cardFrame.minY)
        let previous = cardFrame.origin
        dragFrom = from
        anchor = CGPoint(x: from.x + by.width, y: from.y + by.height)
        place(animated: false)
        FloatingEngine.shared.lyricsFrame = whole
        let delta = CGSize(width: cardFrame.minX - previous.x, height: cardFrame.minY - previous.y)
        if delta != .zero {
            onLyricsMoved?(delta, false)
        }
    }

    private func drop() {
        guard dragFrom != nil else { return }
        dragFrom = nil
        anchor = CGPoint(x: cardFrame.midX, y: cardFrame.minY)
        if sample == nil {
            UserDefaults.standard.set([anchor!.x, anchor!.y], forKey: Self.placeKey)
        }
        // Another screen may have another scale, or no room below.
        refresh()
        look()
        onLyricsMoved?(.zero, true)
    }

    // MARK: - Lighting and timers

    private func timer(_ interval: Double, repeats: Bool, _ act: @escaping @MainActor @Sendable (LyricsController) -> Void) -> Timer {
        let timer = Timer(timeInterval: interval, repeats: repeats) { _ in
            MainActor.assumeIsolated { act(LyricsController.shared) }
        }
        timer.tolerance = interval * (repeats ? 0.15 : 0)
        RunLoop.main.add(timer, forMode: .common)
        return timer
    }

    /// A line is still being lit.
    private var lighting: Bool {
        lines.contains { line in
            line.route.map { $0.moving && $0.second < $0.end + 0.1 } == true
        }
    }

    /// Thirty times a second, only while words are lit and can be seen.
    private func setLighting() {
        let wanted = shown && asleep.isEmpty && panel?.occlusionState.contains(.visible) == true && lighting
        if wanted, lightTimer == nil {
            words.light(lines)
            lightTimer = timer(1.0 / 30, repeats: true) { controller in
                controller.words.light(controller.lines)
                if !controller.lighting { controller.setLighting() }
            }
        } else if !wanted {
            lightTimer?.invalidate()
            lightTimer = nil
        }
    }

    private func stopTimers() {
        for timer in [lightTimer, turnTimer, dwellTimer] { timer?.invalidate() }
        (lightTimer, turnTimer, dwellTimer) = (nil, nil, nil)
    }

    // MARK: - The system

    private func redraw() {
        drawn = nil
        refresh()
    }

    private func sleep(_ reason: String, _ on: Bool) {
        if on {
            asleep.insert(reason)
            stopTimers()
        } else if asleep.remove(reason) != nil, asleep.isEmpty {
            refresh()
        }
    }

    private func watchSystem() {
        func watch(_ center: NotificationCenter, _ name: Notification.Name, _ act: @escaping @MainActor @Sendable (LyricsController) -> Void) {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { act(LyricsController.shared) }
            })
        }
        let workspace = NSWorkspace.shared.notificationCenter
        let distributed = DistributedNotificationCenter.default()
        watch(distributed, Notification.Name("com.apple.screenIsLocked")) { $0.sleep("lock", true) }
        watch(distributed, Notification.Name("com.apple.screenIsUnlocked")) { $0.sleep("lock", false) }
        watch(workspace, NSWorkspace.screensDidSleepNotification) { $0.sleep("screens", true) }
        watch(workspace, NSWorkspace.screensDidWakeNotification) { $0.sleep("screens", false) }
        watch(workspace, NSWorkspace.sessionDidResignActiveNotification) { $0.sleep("session", true) }
        watch(workspace, NSWorkspace.sessionDidBecomeActiveNotification) { $0.sleep("session", false) }
        watch(workspace, NSWorkspace.accessibilityDisplayOptionsDidChangeNotification) { $0.redraw() }
        watch(.default, NSApplication.didChangeScreenParametersNotification) { $0.redraw() }
        appearanceWatch = NSApplication.shared.observe(\.effectiveAppearance) { _, _ in
            DispatchQueue.main.async { MainActor.assumeIsolated { LyricsController.shared.redraw() } }
        }
    }
}
