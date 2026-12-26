// View component: cover_placeholder
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `cover_placeholder` component.
struct AppView_cover_placeholder: View {
    let side: Double
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ZStack(alignment: .center) {
            SwiftUI.ZStack(alignment: .center) {
                SwiftUI.Label(BernText.string("cover_placeholder.0.0.0.title"), systemImage: "music.note")
                .labelStyle(.iconOnly)
                .font(.system(size: 16.0))
            }
            .modifier(BernSurface(style: BernStyles.stackQuiet))
        }
        .frame(width: Double(side), height: Double(side))
        .modifier(BernSurface(style: BernStyles.stackPlaceholder))
    }
}

