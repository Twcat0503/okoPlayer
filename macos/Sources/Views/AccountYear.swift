// View component: account_year
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `account_year` component.
struct AppView_account_year: View {
    let year: App_ListenYear
    let opens: Bool
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
            BernRow(alignment: .center, spacing: 8.0) {
                SwiftUI.Group {
                    SwiftUI.Text(verbatim: BernText.text(year.name))
                    .bernFont(style: "subheadline")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SwiftUI.Text(verbatim: BernText.format("account_year.0.0.2.content", ["n": BernText.arg(year.hours)]))
                .bernFont(style: "caption")
                .lineLimit(1)
                .truncationMode(.tail)
                .foregroundStyle(.secondary)
                if opens {
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.Label(BernText.string("account_year.0.0.3.if0.0.0.title"), systemImage: "chevron.right")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 13.0))
                    }
                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                }
            }
            SwiftUI.ProgressView(value: min(max(Double(year.share), 0), 1.0), total: 1.0)
            .bernAccentTint()
        }
        .padding(.horizontal, 16.0)
        .padding(.vertical, 10.0)
    }
}

