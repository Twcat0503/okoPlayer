#if DEBUG
import AppKit
import SwiftUI

/// Invented content for looking at screens without an account, in debug builds only.
/// Launch with `-okoSample` and optionally `-okoScreen home|playlist|now|lyrics|sidebar|sidebar-collapsed|settings` (the last with
/// `-okoTab general|playback|downloads|lyrics|appearance|shortcuts|about`) and
/// `-okoAppearance light|dark`, which only affects this process.
/// `-okoUpdate available|downloading|ready|error|github` opens the update sheet of Settings.
/// The engine does not start, so every command does nothing.
@MainActor
enum OkoSample {
    static let enabled = CommandLine.arguments.contains("-okoSample")

    static var screen: String { argument("-okoScreen") ?? "home" }

    static var update: String? { argument("-okoUpdate") }
    static var segment: String? { argument("-okoSegment") }
    static var shelf: String? { argument("-okoShelf") }

    /// `-okoNow` opens the playing page over any screen, `-okoQueue` shows its queue,
    /// `-okoActive` takes the focus to show the window's active look.
    static func flag(_ name: String) -> Bool { CommandLine.arguments.contains(name) }

    static var song: Int { argument("-okoSong").flatMap(Int.init) ?? 0 }

    static var appearance: App_Appearance {
        switch argument("-okoAppearance") {
        case "light": .light
        case "dark": .dark
        default: .system
        }
    }

    private static func argument(_ name: String) -> String? {
        guard let flag = CommandLine.arguments.firstIndex(of: name), flag + 1 < CommandLine.arguments.count else { return nil }
        return CommandLine.arguments[flag + 1]
    }

    /// The settings pane goes into the argument domain, which is never saved:
    /// the one the user last viewed is neither read nor replaced.
    static func prepareDefaults() {
        var arguments = UserDefaults.standard.volatileDomain(forName: UserDefaults.argumentDomain)
        arguments[OkoSettingsView.paneKey] = argument("-okoTab") ?? "general"
        if screen.hasPrefix("sidebar") {
            arguments[SidebarView.collectedExpandedKey] = screen == "sidebar"
        }
        UserDefaults.standard.removeVolatileDomain(forName: UserDefaults.argumentDomain)
        UserDefaults.standard.setVolatileDomain(arguments, forName: UserDefaults.argumentDomain)
    }

    /// The lyrics over a pattern of their own, instead of the main window.
    static func showLyrics() {
        NSApplication.shared.windows.filter { $0.isVisible && !($0 is NSPanel) && $0.styleMask.contains(.titled) }
            .forEach { $0.orderOut(nil) }
        LyricsSample.show(state: screen == "style" ? "style" : (argument("-okoLyrics") ?? "normal"), appearance: appearance)
        NSApplication.shared.activate()
    }

    /// The mini window (and optionally its queue card) over the sample pattern.
    static func showMini() {
        NSApplication.shared.windows.filter { $0.isVisible && !($0 is NSPanel) && $0.styleMask.contains(.titled) }
            .forEach { $0.orderOut(nil) }
        LyricsSample.showMini(variant: argument("-okoMini") ?? "medium", appearance: appearance)
        NSApplication.shared.activate()
    }

    static func show(shell: App_ShellDraft, main: App_MainDraft, openSettings: OpenSettingsAction) {
        if screen == "lyrics" || screen == "style" {
            showLyrics()
            return
        }
        if screen == "mini" {
            showMini()
            return
        }
        if screen == "settings" {
            showSettings(openSettings)
            return
        }
        let page: App_Page = switch screen {
        case "search", "results": .search
        case "history": .history
        case "local": .local
        default: .home
        }
        shell.showSample(page: page)
        main.showSample(now: screen == "now" || flag("-okoNow"))
        NSApplication.shared.activate()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            if let size = argument("-okoSize")?.split(separator: "x").compactMap({ Double($0) }), size.count == 2 {
                NSApplication.shared.windows.filter { $0.isVisible && $0.styleMask.contains(.titled) }
                    .forEach { $0.setContentSize(NSSize(width: size[0], height: size[1])) }
            }
            if screen.hasPrefix("sidebar") {
                scrollSidebar()
            }
            if flag("-okoActive") {
                NSApplication.shared.activate(ignoringOtherApps: true)
            }
        }
    }

    /// Stops the sidebar half way down, so that rows lie past both its edges.
    private static func scrollSidebar() {
        func find(_ view: NSView) -> NSOutlineView? {
            if let outline = view as? NSOutlineView { return outline }
            return view.subviews.lazy.compactMap(find).first
        }
        for window in NSApplication.shared.windows {
            guard let outline = window.contentView.flatMap(find), let scroll = outline.enclosingScrollView else { continue }
            let overflow = outline.frame.height - scroll.contentView.bounds.height
            guard overflow > 0 else { continue }
            scroll.contentView.scroll(to: NSPoint(x: 0, y: overflow / 2))
            scroll.reflectScrolledClipView(scroll.contentView)
            scroll.flashScrollers()
        }
    }

    static func showSettings(_ openSettings: OpenSettingsAction) {
        NSApplication.shared.windows.filter { $0.isVisible && !($0 is NSPanel) && $0.styleMask.contains(.titled) }
            .forEach { $0.orderOut(nil) }
        openSettings()
        NSApplication.shared.activate()
    }

    /// Flat generated pictures, written to the temporary folder.
    static let covers: [String] = {
        let colors: [(NSColor, NSColor, String)] = [
            (.init(srgbRed: 0.12, green: 0.31, blue: 0.37, alpha: 1), .systemYellow, "sun.max.fill"),
            (.init(srgbRed: 0.19, green: 0.20, blue: 0.25, alpha: 1), .white, "moon.fill"),
            (.init(srgbRed: 0.17, green: 0.16, blue: 0.30, alpha: 1), .systemRed, "bus.fill"),
            (.init(srgbRed: 0.76, green: 0.27, blue: 0.21, alpha: 1), .white, "building.2.fill"),
            (.init(srgbRed: 0.91, green: 0.76, blue: 0.42, alpha: 1), .init(srgbRed: 0.24, green: 0.42, blue: 0.31, alpha: 1), "mountain.2.fill"),
            (.init(srgbRed: 0.86, green: 0.90, blue: 0.83, alpha: 1), .init(srgbRed: 0.24, green: 0.48, blue: 0.34, alpha: 1), "leaf.fill"),
        ]
        return colors.enumerated().map { index, color in
            let size = NSSize(width: 512, height: 512)
            let image = NSImage(size: size, flipped: false) { rect in
                color.0.setFill()
                rect.fill()
                let configuration = NSImage.SymbolConfiguration(pointSize: 200, weight: .regular)
                    .applying(.init(paletteColors: [color.1]))
                if let symbol = NSImage(systemSymbolName: color.2, accessibilityDescription: nil)?.withSymbolConfiguration(configuration) {
                    symbol.draw(at: NSPoint(x: (rect.width - symbol.size.width) / 2, y: (rect.height - symbol.size.height) / 2),
                                from: .zero, operation: .sourceOver, fraction: 1)
                }
                return true
            }
            let file = FileManager.default.temporaryDirectory.appendingPathComponent("oko-sample-\(index).png")
            if let data = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: data) {
                try? bitmap.representation(using: .png, properties: [:])?.write(to: file)
            }
            return file.absoluteString
        }
    }()
}
#endif
