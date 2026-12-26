// Styles, accents, patterns, and layout breakpoints
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

// MARK: - Styles

/// The style overrides of `style!` on this platform.
enum BernStyles {
    static let sidebarItem = BernStyle(base: BernLook(), corner: 8.0, hover: BernLook(scale: CGSize(width: 1.03, height: 1.03), motion: BernMotion(period: 0.22, damping: 0.85)), pressed: BernLook(scale: CGSize(width: 0.94, height: 0.94), motion: BernMotion(period: 0.12, damping: 1.0)), selected: BernLook(fill: .role("accent")), settle: BernMotion(period: 0.42, damping: 0.42))
    static let stackQuiet = BernStyle(base: BernLook(foreground: .role("text.secondary")))
    static let buttonBare = BernStyle(base: BernLook(), pressed: BernLook(scale: CGSize(width: 0.97, height: 0.97), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.22, damping: 0.85))
    static let iconButton = BernStyle(base: BernLook(), hover: BernLook(scale: CGSize(width: 1.08, height: 1.08), motion: BernMotion(period: 0.22, damping: 0.85)), pressed: BernLook(scale: CGSize(width: 0.84, height: 0.84), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.42, damping: 0.42))
    static let stackQr = BernStyle(base: BernLook(background: .fixed(light: 0xFFFFFF, dark: 0xFFFFFF), shadow: BernShadow(radius: 18.0, y: 6.0, opacity: 0.14)), corner: 22.0)
    static let stackCard = BernStyle(base: BernLook(background: .role("fill.subtle")), corner: 14.0)
    static let buttonRow = BernStyle(base: BernLook(), corner: 8.0, hover: BernLook(background: .role("fill.subtle")), pressed: BernLook(scale: CGSize(width: 0.99, height: 0.99), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.22, damping: 0.85))
    static let stackTag = BernStyle(base: BernLook(background: .role("fill.subtle")), corner: 16.0)
    static let stackTint = BernStyle(base: BernLook(foreground: .role("accent")))
    static let iconButtonRound = BernStyle(base: BernLook(), hover: BernLook(scale: CGSize(width: 1.08, height: 1.08), motion: BernMotion(period: 0.22, damping: 0.85)), pressed: BernLook(scale: CGSize(width: 0.84, height: 0.84), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.42, damping: 0.42))
    static let buttonCard = BernStyle(base: BernLook(), corner: 12.0, hover: BernLook(scale: CGSize(width: 1.03, height: 1.03), shadow: BernShadow(radius: 14.0, y: 6.0, opacity: 0.18), motion: BernMotion(period: 0.22, damping: 0.85)), pressed: BernLook(scale: CGSize(width: 0.97, height: 0.97), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.42, damping: 0.42))
    static let stackHero = BernStyle(base: BernLook(), corner: 20.0)
    static let stackLevel = BernStyle(base: BernLook(background: .role("fill.subtle")), corner: 8.0)
    static let stackPlaceholder = BernStyle(base: BernLook(background: .role("fill.subtle")), corner: 8.0)
    static let rowCloseNow = BernStyle(base: BernLook())
    static let buttonLyric = BernStyle(base: BernLook(), corner: 12.0, hover: BernLook(background: .role("fill.subtle")), pressed: BernLook(scale: CGSize(width: 0.98, height: 0.98), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.42, damping: 0.42))
    static let iconButtonMiniCtrl = BernStyle(base: BernLook(foreground: .role("icon.primary")), corner: 6.0, hover: BernLook(background: .role("fill.subtle")), pressed: BernLook(scale: CGSize(width: 0.9, height: 0.9), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.22, damping: 0.85))
    static let iconButtonMiniPlayRing = BernStyle(base: BernLook(foreground: .role("icon.primary"), border: .role("control.border"), borderWidth: 1.25), corner: 15.0, hover: BernLook(background: .role("fill.subtle"), border: .role("accent"), borderWidth: 1.25), pressed: BernLook(scale: CGSize(width: 0.92, height: 0.92), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.22, damping: 0.85))
    static let iconButtonMiniBtnOn = BernStyle(base: BernLook(foreground: .role("accent")), corner: 5.0, hover: BernLook(background: .role("fill.subtle"), foreground: .role("accent")), pressed: BernLook(scale: CGSize(width: 0.9, height: 0.9), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.22, damping: 0.85))
    static let iconButtonMiniBtn = BernStyle(base: BernLook(foreground: .role("icon.secondary")), corner: 5.0, hover: BernLook(background: .role("fill.subtle"), foreground: .role("icon.primary")), pressed: BernLook(scale: CGSize(width: 0.9, height: 0.9), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.22, damping: 0.85))
    static let stackMiniBtnActive = BernStyle(base: BernLook(background: .role("fill.subtle")), corner: 5.0)
    static let iconButtonMiniCloseBtn = BernStyle(base: BernLook(foreground: .role("icon.secondary")), corner: 4.0, hover: BernLook(background: .fixed(light: 0xE02438, dark: 0xD92438), foreground: .role("on_accent")), pressed: BernLook(scale: CGSize(width: 0.9, height: 0.9), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.22, damping: 0.85))
    static let iconButtonMiniWinBtn = BernStyle(base: BernLook(foreground: .role("icon.secondary")), corner: 4.0, hover: BernLook(background: .role("fill.subtle"), foreground: .role("icon.primary")), pressed: BernLook(scale: CGSize(width: 0.9, height: 0.9), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.22, damping: 0.85))
    static let buttonMiniRow = BernStyle(base: BernLook(), corner: 0.0, hover: BernLook(background: .role("fill.subtle")), pressed: BernLook(scale: CGSize(width: 0.995, height: 0.995), motion: BernMotion(period: 0.12, damping: 1.0)), settle: BernMotion(period: 0.22, damping: 0.85))
}

/// The breakpoints of `[layouts]`.
let bernAppBreakpoints = BernBreakpoints(compact: 700.0, medium: 1024.0, expanded: 1440.0)

/// The accents of `style!`, by the enum variant that chooses one.
enum BernAccents {
    static func color(_ name: String) -> BernColor? {
        switch name.replacingOccurrences(of: "_", with: "").lowercased() {
            case "enji": return .fixed(light: 0xD12A5F, dark: 0xD12A5F)
            default: return nil
        }
    }
}

