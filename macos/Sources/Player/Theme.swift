import AppKit
import SwiftUI

extension Color {
    /// The blossom pink of the icon, for text and icons: deeper in light, brighter in dark.
    static let okoAccent = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            ? NSColor(srgbRed: 1.0, green: 0.392, blue: 0.439, alpha: 1)
            : NSColor(srgbRed: 0.820, green: 0.165, blue: 0.373, alpha: 1)
    })

    /// Accent for filled controls, which carry white text in both appearances.
    static let okoFill = Color(.sRGB, red: 0.820, green: 0.165, blue: 0.373)
}

/// A localized string of the app's language.
@MainActor
func tr(_ key: String) -> String {
    BernText.string(key)
}

/// The locale of the app's language, for system formatters.
@MainActor
var appLocale: Locale {
    Locale(identifier: BernLanguage.shared.current)
}

/// A square cover with a music note standing in until the picture arrives.
struct CoverView: View {
    let url: String
    /// Nil fills the width it is given.
    var side: CGFloat?
    var corner: CGFloat = 6

    var body: some View {
        ZStack {
            Rectangle().fill(.quaternary)
            Image(systemName: "music.note")
                .font(.system(size: (side ?? 120) * 0.36))
                .foregroundStyle(.tertiary)
            if !url.isEmpty {
                if let side {
                    BernImage(url: url, label: nil, width: side, height: side, fit: .cover, aspect: nil, oneSize: true)
                } else {
                    BernImage(url: url, label: nil, width: nil, height: nil, fit: .cover, aspect: 1, decodeMax: 280)
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// An icon-only button with a tooltip and an accessibility label.
struct IconButton: View {
    let title: String
    let systemImage: String
    var size: CGFloat = 15
    var tint: Color?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .font(.system(size: size))
                .frame(minWidth: size + 8, minHeight: size + 8)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .foregroundStyle(tint.map(AnyShapeStyle.init) ?? AnyShapeStyle(.primary))
        .help(title)
    }
}
