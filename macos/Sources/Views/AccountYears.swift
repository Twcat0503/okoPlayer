// View component: account_years
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `account_years` component.
struct AppView_account_years: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
            SwiftUI.VStack(alignment: .leading) {
                SwiftUI.Text(verbatim: BernText.string("account_years.0.0.0.content"))
                .bernFont(style: "footnote")
                .bold(true)
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16.0)
            SwiftUI.ZStack(alignment: .center) {
                BernScrollColumn(alignment: .leading, spacing: 0.0, lazy: ((bernEngine.module_enji_listenYears).count) > 80) {
                    SwiftUI.ForEach(bernEngine.module_enji_listenYears, id: \.year) { year in
                        SwiftUI.Group {
                            if (((year.hasReport) && (bernEngine.module_enji_annualReport)) && (!(bernWindow.tv))) && (true) {
                                SwiftUI.Button(action: {
                                    bernEngine.enjiOpenReport(year.year, from: bernWindow)
                                }) {
                                    AppView_account_year(year: year, opens: true)
                                }
                                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.format("account_years.0.1.0.0.0.if0.0.label", ["year": BernText.arg(year.name)])))
                                .bernControl("account_years.open_report", role: "button", label: BernText.format("account_years.0.1.0.0.0.if0.0.label", ["year": BernText.arg(year.name)]), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiOpenReport(year.year, from: bernWindow) }))
                            } else {
                                AppView_account_year(year: year, opens: false)
                            }
                        }
                        .bernItemKey(year.year)
                    }
                }
            }
            .modifier(BernSurface(style: BernStyles.stackCard))
        }
    }
}

