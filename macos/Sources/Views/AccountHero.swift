// View component: account_hero
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `account_hero` component.
struct AppView_account_hero: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading) {
            BernLayers(alignment: .center, fillsWidth: true) {
                if !(((bernEngine.module_enji_lowPower) == (App_LowPowerMode.on)) || (((bernEngine.module_enji_lowPower) == (App_LowPowerMode.auto)) && (bernWindow.lowRam))) {
                    BernImage(url: (bernEngine.module_enji_avatar).url, label: nil, width: nil, height: nil, fit: .cover, aspect: nil, covers: true, decodeMax: 32.0, blur: 60.0)
                    SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent] context, size in
                        let _ = (v0, v1)
                        BernDraw.shape(&context, "rect", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 8.0, fill: .role("surface.canvas"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.6)
                    }
                    .frame(width: nil, height: nil).frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityAddTraits(.isImage)
                    .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_nickname)))
                    .bernFillsLayers()
                } else {
                    SwiftUI.Canvas { [v0 = BernThemeState.shared.palette, v1 = BernThemeState.shared.accent, v2 = BernPictures.shared.average((bernEngine.module_enji_avatar).url)] context, size in
                        let _ = (v0, v1)
                        BernDraw.shape(&context, "rect", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 8.0, fill: .role("surface.canvas"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 1.0)
                        BernDraw.shape(&context, "rect", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 8.0, fill: v2, fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 1.0)
                        BernDraw.shape(&context, "rect", CGRect(x: 0.0, y: 0.0, width: size.width - 0.0, height: size.height - 0.0), corner: 8.0, fill: .role("surface.canvas"), fade: nil, stroke: nil, strokeWidth: 1.0, opacity: 0.6)
                    }
                    .frame(width: nil, height: nil).frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityAddTraits(.isImage)
                    .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_nickname)))
                    .bernFillsLayers()
                }
                SwiftUI.VStack(alignment: .center, spacing: 10.0) {
                    SwiftUI.Spacer(minLength: 0)
                    BernImage(url: (bernEngine.module_enji_avatar).url, label: nil, width: 92.0, height: 92.0, fit: .cover, aspect: nil, oneSize: true)
                    .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 46.0, style: .continuous))
                    SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_nickname))
                    .bernFont(style: "title2")
                    .bold(true)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    if let profile = bernEngine.module_enji_profile {
                        BernRow(alignment: .center, spacing: 8.0) {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Text(verbatim: BernText.format("account_hero.0.0.1.3.then.0.0.0.0.content", ["level": BernText.arg(profile.level)]))
                                    .bernFont(style: "caption")
                                    .bold(true)
                                }
                                .padding(.horizontal, 8.0)
                                .padding(.vertical, 2.0)
                            }
                            .modifier(BernSurface(style: BernStyles.stackLevel))
                            if (profile.vipUntil) != ("") {
                                BernImage(url: (profile.vipBadge).url, label: BernText.string("account_hero.0.0.1.3.then.0.1.if0.0.label"), width: 44.0, height: 18.0, fit: .contain, aspect: nil, oneSize: true)
                                SwiftUI.Text(verbatim: BernText.format("account_hero.0.0.1.3.then.0.1.if0.1.content", ["date": BernText.arg(profile.vipUntil)]))
                                .bernFont(style: "caption")
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .foregroundStyle(.secondary)
                            }
                        }
                        if (profile.signature) != ("") {
                            SwiftUI.Text(verbatim: BernText.text(profile.signature))
                            .bernFont(style: "subheadline")
                            .lineLimit(2)
                            .truncationMode(.tail)
                            .fixedSize(horizontal: false, vertical: true)
                            .foregroundStyle(.secondary)
                        }
                        BernRow(alignment: .center, spacing: 20.0) {
                            SwiftUI.Text(verbatim: BernText.format("account_hero.0.0.1.3.then.2.0.content", ["n": BernText.arg(profile.follows)]))
                            .bernFont(style: "footnote")
                            SwiftUI.Text(verbatim: BernText.format("account_hero.0.0.1.3.then.2.1.content", ["n": BernText.arg(profile.fans)]))
                            .bernFont(style: "footnote")
                            SwiftUI.Text(verbatim: BernText.format("account_hero.0.0.1.3.then.2.2.content", ["n": BernText.arg(profile.events)]))
                            .bernFont(style: "footnote")
                        }
                    }
                    SwiftUI.Spacer(minLength: 0)
                }
                .padding(.horizontal, 24.0)
            }
            .modifier(BernSurface(style: BernStyles.stackHero))
            .environment(\.colorScheme, .dark)
            .background(BernAppearanceRegion(dark: true))
        }
        .frame(width: nil, height: Double(((bernWindow.compact) ? (Int64(330)) : (Int64(290)))), alignment: .topLeading)
    }
}

