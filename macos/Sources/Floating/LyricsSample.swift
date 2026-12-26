// The sample mode of the desktop lyrics, in debug builds only: a window of
// soft shapes with invented words over it. Launch with `-okoSample -okoScreen
// lyrics`, optionally `-okoAppearance light|dark` and `-okoLyrics
// normal|hover|locked|japanese|japanese-hover|break|title|solid|thin|oko|long|
// moving|paused`.

#if DEBUG
import AppKit
import SwiftUI

@MainActor
enum LyricsSample {
    private static var window: NSWindow?

    static func show(state: String, appearance: App_Appearance) {
        guard window == nil, let screen = NSScreen.screens.first else { return }
        let work = screen.visibleFrame
        // Low on the screen, clear of what hangs below the menu bar.
        let isStyle = state == "style"
        let patternHeight: CGFloat = 600
        let frame = CGRect(x: (work.midX - 640).rounded(), y: work.minY.rounded(.up), width: 1280, height: patternHeight)
        let theme: FloatingTheme = state == "oko" ? .oko : appearance == .light ? .light : appearance == .dark ? .dark : .system
        let dark = theme == .dark || theme == .oko
            || theme == .system && NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua

        let window = NSWindow(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)
        // Over the windows of other applications, under the lyrics.
        window.level = .floating
        window.isReleasedWhenClosed = false
        // On the space in front, so that a picture of its rectangle shows it.
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.contentView = NSHostingView(rootView: Pattern(dark: dark, height: patternHeight))
        window.orderFrontRegardless()
        Self.window = window

        let anchor = CGPoint(x: isStyle ? frame.minX + 380 : frame.midX, y: frame.minY + 250)
        let controller = LyricsController.shared
        let hover = state.hasSuffix("hover") || state == "locked" || isStyle
        controller.sample = (anchor, hover ? CGPoint(x: anchor.x, y: anchor.y + 40) : CGPoint(x: -1e6, y: -1e6))
        controller.start()
        FloatingEngine.shared.apply(.show(lyrics(state: state, theme: theme)))
        Task {
            try? await Task.sleep(for: .milliseconds(700))
            controller.lookAgain()
            if isStyle {
                try? await Task.sleep(for: .milliseconds(350))
                let by = FloatingEngine.shared.lyricsFrame ?? CGRect(x: anchor.x - 240, y: anchor.y - 44, width: 480, height: 120)
                var look = FloatingLook()
                look.theme = theme
                LyricsStyleCardController.shared.open(sampleLyricsFrame: by, sampleWork: frame, sampleLook: look)
            }
        }
        // The rectangle to take pictures of, from the top left of the screen.
        print("sample-rect \(Int(frame.minX)),\(Int(screen.frame.maxY - frame.maxY)),\(Int(frame.width)),\(Int(frame.height))")
        fflush(stdout)
    }

    static func showMini(variant: String, appearance: App_Appearance) {
        guard window == nil, let screen = NSScreen.screens.first else { return }
        let work = screen.visibleFrame
        let frame = CGRect(x: (work.midX - 640).rounded(), y: work.minY.rounded(.up), width: 1280, height: 600)
        let theme: FloatingTheme = appearance == .light ? .light : appearance == .dark ? .dark : .system
        let dark = theme == .dark
            || theme == .system && NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua

        let window = NSWindow(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.level = .floating
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.contentView = NSHostingView(rootView: Pattern(dark: dark))
        window.orderFrontRegardless()
        Self.window = window

        var look = FloatingLook()
        look.theme = theme
        let hovered = variant.contains("hover")
        let showsLyrics = variant.contains("lyrics")
        let showsQueue = variant == "queue"
        let size: FloatingMiniSize =
            variant.hasPrefix("small") ? .small
            : variant.hasPrefix("large") ? .large
            : .medium
        let dims = MiniSizing.dimensions(of: size)
        let miniOrigin: CGPoint =
            showsQueue
            ? CGPoint(x: (frame.midX - dims.width / 2).rounded(), y: (frame.maxY - dims.height - 24).rounded())
            : CGPoint(x: (frame.midX - dims.width / 2).rounded(), y: (frame.midY - dims.height / 2).rounded())
        let miniRect = CGRect(origin: miniOrigin, size: dims)

        BernEngine.shared.loadSampleFloating(desktopLyricsOn: variant == "medium" || showsQueue ? false : true, queueOpen: showsQueue)
        MiniCardController.shared.open(
            sampleFrame: miniRect,
            sampleSize: size,
            sampleHover: hovered,
            sampleShowsLyrics: showsLyrics,
            sampleLook: look)
        if showsQueue {
            MiniQueueCardController.shared.open(sampleMiniFrame: miniRect, sampleLook: look)
        }
        print("sample-rect \(Int(frame.minX)),\(Int(screen.frame.maxY - frame.maxY)),\(Int(frame.width)),\(Int(frame.height))")
        fflush(stdout)
    }

    private static func lyrics(state: String, theme: FloatingTheme) -> FloatingLyrics {
        var look = FloatingLook()
        look.theme = theme
        look.lowPower = state == "solid"
        if state == "thin" {
            look.density = 20
            look.bare = 1
        }
        if state == "oko" {
            look.glow = [[40, 90, 160], [210, 120, 90], [250, 200, 120]]
        }
        let now = Date().timeIntervalSince1970
        // Four characters sung.
        var route = FloatingRoute(points: [[0, 0], [2, 8]], clock: 1, since: 0)
        if state == "moving" {
            let sweeps = (0...300).map { [Double($0) * 4, $0 % 2 == 0 ? 0.0 : 8.0] }
            route = FloatingRoute(points: sweeps, clock: 0, since: now)
        }
        func line(_ text: String, size: Double = 28, bold: Bool = true, ruby: [FloatingRuby] = [], route: FloatingRoute? = nil) -> FloatingLine {
            FloatingLine(text: text, ruby: ruby, size: size, bold: bold, color: [255, 255, 255, 255], route: route)
        }
        var lines = [line("夜航的人不問終點", route: route), line("只問還有多少星光", size: 16, bold: false)]
        if state.hasPrefix("japanese") {
            look.japanese = [true, false]
            let ruby = [(0, 2, "ゆうや"), (5, 6, "えき"), (8, 9, "きみ"), (10, 11, "ま")].map { FloatingRuby(start: $0.0, end: $0.1, text: $0.2) }
            lines = [
                line("夕焼けの駅で\u{3000}君を待ってた", ruby: ruby, route: FloatingRoute(points: [[0, 0], [2, 14]], clock: 1, since: 0)),
                line("在晚霞的車站\u{3000}我等著你", size: 16, bold: false),
            ]
        }
        if state == "title" {
            lines = [line("玻璃溫室"), line("林間信號", size: 16, bold: false)]
        }
        if state == "long" {
            let long = String(repeating: "夜航的人不問終點　", count: 12)
            lines = [line(long, route: FloatingRoute(points: [[0, 0], [2, 40]], clock: 1, since: 0)), lines[1]]
        }
        return FloatingLyrics(
            song: 1, lines: lines, then: nil,
            // Dissolves once it has lingered.
            away: state == "break" ? FloatingAway(from: 0, to: nil) : nil,
            clock: 1, since: 0, locked: state == "locked", playing: state != "paused", translated: state.hasPrefix("japanese"), look: look,
            names: FloatingNames(
                window: "桌面歌詞", previous: "上一首", play: "播放", pause: "暫停", next: "下一首", translation: "翻譯",
                style: "樣式", lock: "鎖定", unlock: "解鎖", close: "關閉"))
    }

    /// Soft coloured shapes, as in the mockups.
    private struct Pattern: View {
        let dark: Bool
        var height: CGFloat = 600

        var body: some View {
            Canvas { context, size in
                func color(_ dark: Int, _ light: Int) -> Color { Color(nsColor: FloatingPalette.srgb(self.dark ? dark : light)) }
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(color(0x0f3d4c, 0xd0e6e3)))
                context.fill(Path(ellipseIn: CGRect(x: 700, y: -260, width: 620, height: 620)), with: .color(color(0x17677a, 0xb2d9d4)))
                context.fill(Path(ellipseIn: CGRect(x: 830, y: 48, width: 312, height: 312)), with: .color(color(0xeaa25c, 0xffd9a0)))
                var hill = Path()
                hill.move(to: CGPoint(x: 0, y: 400))
                hill.addCurve(to: CGPoint(x: size.width, y: 390), control1: CGPoint(x: 420, y: 220), control2: CGPoint(x: 800, y: 560))
                hill.addLine(to: CGPoint(x: size.width, y: size.height))
                hill.addLine(to: CGPoint(x: 0, y: size.height))
                context.fill(hill, with: .color(color(0x0c5566, 0x8cc3bf)))
                var ground = Path()
                ground.move(to: CGPoint(x: 0, y: 520))
                ground.addCurve(to: CGPoint(x: size.width, y: 470), control1: CGPoint(x: 420, y: 420), control2: CGPoint(x: 760, y: 600))
                ground.addLine(to: CGPoint(x: size.width, y: size.height))
                ground.addLine(to: CGPoint(x: 0, y: size.height))
                context.fill(ground, with: .color(color(0x08303e, 0x599fa0)))
                // Words behind, to see the blur by.
                context.draw(
                    Text(verbatim: "潮汐練習　月亮請假　收訊良好　雨停以前　低軌道　靜置").font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(color(0xe0e0e0, 0x22262c)),
                    at: CGPoint(x: size.width / 2, y: height - 282))
            }
            .frame(width: 1280, height: height)
        }
    }
}
#endif
