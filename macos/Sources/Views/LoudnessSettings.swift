// View component: loudness_settings
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `loudness_settings` component.
struct AppView_loudness_settings: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
            BernRow(alignment: .center, spacing: 12.0) {
                SwiftUI.VStack(alignment: .center) {
                    SwiftUI.ZStack(alignment: .center) {
                        SwiftUI.Label(BernText.string("loudness_settings.0.else.0.0.0.0.0.title"), systemImage: "waveform")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 15.0))
                    }
                    .modifier(BernSurface(style: BernStyles.stackQuiet))
                }
                .frame(width: 22.0, height: nil, alignment: .top)
                SwiftUI.Group {
                    SwiftUI.Text(verbatim: BernText.string("loudness_settings.0.else.0.0.1.content"))
                    .bernFont()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SwiftUI.Toggle(isOn: SwiftUI.Binding(get: { bernEngine.module_enji_loudnessEnabled }, set: { newValue in bernEngine.enjiSetLoudnessEnabled(newValue, from: bernWindow) })) {
                    SwiftUI.Text(verbatim: BernText.string("loudness_settings.0.else.0.0.3.label"))
                }
                .labelsHidden()
                .bernAccentTint()
                .toggleStyle(.switch)
                .bernControl("loudness_settings.loudness_enabled", role: "switch", label: BernText.string("loudness_settings.0.else.0.0.3.label"), actions: BernControlActions(setBool: { newValue in bernEngine.enjiSetLoudnessEnabled(newValue, from: bernWindow) }, value: { bernEngine.module_enji_loudnessEnabled ? "true" : "false" }))
            }
            .padding(.horizontal, 16.0)
            .padding(.vertical, 10.0)
            SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                SwiftUI.Text(verbatim: BernText.string("loudness_settings.0.else.0.1.0.content"))
                .bernFont(style: "caption")
                .foregroundStyle(.secondary)
                if bernEngine.module_enji_loudnessEnabled {
                    SwiftUI.Text(verbatim: BernText.string("loudness_settings.0.else.0.1.1.if0.0.content"))
                    .bernFont(style: "caption")
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16.0)
            .padding(.vertical, 10.0)
        }
    }
}

