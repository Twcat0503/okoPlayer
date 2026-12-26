// View component: reverse_order_button
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `reverse_order_button` component.
struct AppView_reverse_order_button: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        if bernEngine.module_enji_orderReversed {
            SwiftUI.Button(action: {
                bernEngine.enjiSetOrderReversed(false, from: bernWindow)
            }) {
                SwiftUI.Label(BernText.string("reverse_order_button.0.if0.0.label"), systemImage: "arrow.up.arrow.down")
                .labelStyle(.iconOnly)
                .font(.system(size: 15.0))
            }
            .bernCircleControl(diameter: 36.0, prominent: true)
            .bernDefaultTooltip(BernText.string("reverse_order_button.0.if0.0.label"))
            .bernFeedback(BernStyles.iconButton)
            .bernControl("reverse_order_button.normal_order", role: "button", label: BernText.string("reverse_order_button.0.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSetOrderReversed(false, from: bernWindow) }))
        } else {
            SwiftUI.Button(action: {
                bernEngine.enjiSetOrderReversed(true, from: bernWindow)
            }) {
                SwiftUI.Label(BernText.string("reverse_order_button.0.else.0.label"), systemImage: "arrow.up.arrow.down")
                .labelStyle(.iconOnly)
                .font(.system(size: 15.0))
            }
            .bernCircleControl(diameter: 36.0, prominent: false)
            .bernDefaultTooltip(BernText.string("reverse_order_button.0.else.0.label"))
            .bernFeedback(BernStyles.iconButton)
            .bernControl("reverse_order_button.reverse_order", role: "button", label: BernText.string("reverse_order_button.0.else.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiSetOrderReversed(true, from: bernWindow) }))
        }
    }
}

