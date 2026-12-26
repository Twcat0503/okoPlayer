// View component: sign_in_code
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `sign_in_code` component.
struct AppView_sign_in_code: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .center, spacing: 20.0) {
            AppView_sign_in_picture()
            AppView_sign_in_steps()
        }
    }
}

