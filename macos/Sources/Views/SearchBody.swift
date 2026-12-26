// View component: search_body
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `search_body` component.
struct AppView_search_body: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_SearchDraft.self) private var session_SearchDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        if ((session_SearchDraft.query) == ("")) || (((bernEngine.module_search_searched) == ("")) && (!(bernEngine.module_search_searching))) {
            AppView_search_home()
        } else if (bernEngine.module_search_searchFailed) && ((bernEngine.module_search_kind) != (App_SearchKind.songs)) {
            AppView_retry_search()
        } else if (!(bernEngine.module_search_searching)) && (bernEngine.module_search_noResults) {
            BernRow(alignment: .center) {
                SwiftUI.Spacer(minLength: 0)
                .layoutValue(key: BernRowSpacer.self, value: true)
                SwiftUI.VStack(alignment: .center, spacing: 12.0) {
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.Label(BernText.string("search_body.0.if2.0.1.0.0.title"), systemImage: "magnifyingglass")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 40.0))
                    }
                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                    SwiftUI.Text(verbatim: BernText.format("search_body.0.if2.0.1.1.content", ["text": BernText.arg(bernEngine.module_search_searched)]))
                    .bernFont(style: "headline")
                }
                .padding(.vertical, 96.0)
                SwiftUI.Spacer(minLength: 0)
                .layoutValue(key: BernRowSpacer.self, value: true)
            }
        } else {
            AppView_search_results()
        }
    }
}

