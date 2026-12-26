// View component: search_kinds
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `search_kinds` component.
struct AppView_search_kinds: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        if bernEngine.module_search_netease {
            if bernWindow.compact {
                SwiftUI.VStack(alignment: .leading) {
                    SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_search_kind }, set: { newValue in bernEngine.searchSetKind(newValue, from: bernWindow) })) {
                        SwiftUI.ForEach(App_SearchKind.allCases, id: \.self) { option in
                            SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                        }
                    } label: {
                        SwiftUI.Text(verbatim: BernText.string("search_kinds.0.if0.0.if1.0.0.label"))
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented).tint(SwiftUI.Color.secondary)
                    .labelsHidden()
                    .bernControl("search_kinds.search_kind", role: "picker", label: BernText.string("search_kinds.0.if0.0.if1.0.0.label"), actions: BernControlActions(select: { name in guard let value = App_SearchKind(bernName: name) else { return false }; ({ newValue in bernEngine.searchSetKind(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_search_kind.bernName }))
                }
                .padding(.horizontal, 16.0)
                .padding(.vertical, 6.0)
            } else {
                BernRow(alignment: .center) {
                    SwiftUI.VStack(alignment: .leading) {
                        SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_search_kind }, set: { newValue in bernEngine.searchSetKind(newValue, from: bernWindow) })) {
                            SwiftUI.ForEach(App_SearchKind.allCases, id: \.self) { option in
                                SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                            }
                        } label: {
                            SwiftUI.Text(verbatim: BernText.string("search_kinds.0.if0.0.else.0.0.0.label"))
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented).tint(SwiftUI.Color.secondary)
                        .labelsHidden()
                        .bernControl("search_kinds.search_kind_wide", role: "picker", label: BernText.string("search_kinds.0.if0.0.else.0.0.0.label"), actions: BernControlActions(select: { name in guard let value = App_SearchKind(bernName: name) else { return false }; ({ newValue in bernEngine.searchSetKind(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_search_kind.bernName }))
                    }
                    .frame(width: 440.0, height: nil, alignment: .topLeading)
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                }
                .padding(.horizontal, 32.0)
                .padding(.vertical, 6.0)
            }
        }
    }
}

