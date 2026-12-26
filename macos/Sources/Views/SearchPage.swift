// View component: search_page
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `search_page` component.
struct AppView_search_page: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_SearchDraft.self) private var session_SearchDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
            SwiftUI.VStack(alignment: .leading, spacing: 16.0) {
                SwiftUI.Text(verbatim: BernText.string("search_page.0.else.0.0.0.content"))
                .bernFont(style: "large_title")
                BernSearchField(text: SwiftUI.Binding(get: { session_SearchDraft.query }, set: { session_SearchDraft.query = $0 }), prompt: BernText.string("search_page.0.else.0.0.1.prompt"), target: "search_page.search_box", height: 40.0, fontSize: 15.0, submit: { bernEngine.searchSearch(session_SearchDraft.query, from: bernWindow) }) {
                    SwiftUI.EmptyView()
                }
            }
            .padding(.horizontal, 32.0)
            .padding(.vertical, 24.0)
            if ((session_SearchDraft.query) != ("")) && (((bernEngine.module_search_searched) != ("")) || (bernEngine.module_search_searching)) {
                AppView_search_kinds()
            }
            AppView_search_body()
        }
        .background {
            BernWatch(value: true) { bernEngine.searchEnsureHot(from: bernWindow) }
            BernWatch(value: true) { bernEngine.enjiEnsureLocal(false, from: bernWindow) }
            BernWatch(value: true) { bernEngine.enjiEnsureOnline(from: bernWindow) }
            BernWatch(value: bernEngine.module_search_searchTick) { session_SearchDraft.query = bernEngine.module_search_searched }
        }
    }
}

