// The colours of what stands on the mist, the same as on Windows.

import AppKit
import SwiftUI

struct FloatingPalette: Equatable {
    var ink: NSColor
    var second: NSColor
    /// How much of the ink what is not sung yet keeps.
    var unlit: CGFloat
    var accent: NSColor
    /// Over the blur.
    var tint: NSColor
    /// How much of the blur the tint covers at the designed density.
    var cover: CGFloat
    /// The ground without transparency.
    var solid: NSColor
    var dark: Bool
    /// The system's high contrast: its colours, on a solid ground.
    var contrast: Bool

    /// What sets the ink off from any ground.
    var rim: NSColor { dark ? .black : .white }

    static func srgb(_ hex: Int) -> NSColor {
        NSColor(
            srgbRed: CGFloat(hex >> 16 & 0xff) / 255, green: CGFloat(hex >> 8 & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255, alpha: 1)
    }

    /// `appearance` is the one the view draws in, the theme's already applied.
    @MainActor
    static func of(_ theme: FloatingTheme, in appearance: NSAppearance) -> FloatingPalette {
        let dark = theme == .oko || appearance.bestMatch(from: [.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua])
            .map { $0 == .darkAqua || $0 == .accessibilityHighContrastDarkAqua } == true
        if NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast {
            var palette: FloatingPalette!
            appearance.performAsCurrentDrawingAppearance {
                func fixed(_ color: NSColor) -> NSColor { color.usingColorSpace(.sRGB) ?? color }
                palette = FloatingPalette(
                    ink: fixed(.labelColor), second: fixed(.labelColor), unlit: 0.75, accent: fixed(.controlAccentColor),
                    tint: fixed(.windowBackgroundColor), cover: 1, solid: fixed(.windowBackgroundColor),
                    dark: dark, contrast: true)
            }
            return palette
        }
        var accent = NSColor.controlAccentColor
        appearance.performAsCurrentDrawingAppearance {
            accent = NSColor(Color.okoAccent).usingColorSpace(.sRGB) ?? accent
        }
        if theme == .oko {
            return FloatingPalette(
                ink: srgb(0xf5f6f8), second: srgb(0xd2d8e0), unlit: 0.62, accent: srgb(0xff9db8),
                tint: srgb(0x1c181e), cover: 150 / 255, solid: srgb(0x1c1f24), dark: true, contrast: false)
        }
        return dark
            ? FloatingPalette(
                ink: srgb(0xf5f6f8), second: srgb(0xd2d8e0), unlit: 0.62, accent: accent,
                tint: srgb(0x101319), cover: 162 / 255, solid: srgb(0x1c1f24), dark: true, contrast: false)
            : FloatingPalette(
                ink: srgb(0x14171c), second: srgb(0x363d47), unlit: 0.72, accent: accent,
                tint: srgb(0xfafbfd), cover: 184 / 255, solid: srgb(0xffffff), dark: false, contrast: false)
    }
}

extension FloatingTheme {
    /// Nil follows the system.
    var appearance: NSAppearance? {
        switch self {
        case .system: nil
        case .light: NSAppearance(named: .aqua)
        case .dark, .oko: NSAppearance(named: .darkAqua)
        }
    }
}
