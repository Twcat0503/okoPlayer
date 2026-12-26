// View component: retry_search
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `retry_search` component.
struct AppView_retry_search: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        if ((bernEngine.module_search_kind) == (App_SearchKind.songs)) && (bernEngine.module_search_hasLocalResults) {
            BernRow(alignment: .center) {
                SwiftUI.Button(action: {
                    bernEngine.searchRetry(from: bernWindow)
                }) {
                    SwiftUI.Text(verbatim: BernText.string("retry_search.0.if1.0.0.label"))
                }
                .bernButtonLook(.secondary)
                .bernControl("retry_search.retry_search_inline", role: "button", label: BernText.string("retry_search.0.if1.0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.searchRetry(from: bernWindow) }))
                SwiftUI.Spacer(minLength: 0)
                .layoutValue(key: BernRowSpacer.self, value: true)
            }
            .padding(.horizontal, 12.0)
            .padding(.vertical, 8.0)
        } else {
            BernRow(alignment: .center) {
                SwiftUI.Spacer(minLength: 0)
                .layoutValue(key: BernRowSpacer.self, value: true)
                SwiftUI.VStack(alignment: .center) {
                    SwiftUI.Button(action: {
                        bernEngine.searchRetry(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("retry_search.0.else.0.1.0.label"))
                    }
                    .bernButtonLook(.secondary)
                    .bernControl("retry_search.retry_search", role: "button", label: BernText.string("retry_search.0.else.0.1.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.searchRetry(from: bernWindow) }))
                }
                .padding(.vertical, 96.0)
                SwiftUI.Spacer(minLength: 0)
                .layoutValue(key: BernRowSpacer.self, value: true)
            }
        }
    }
}

