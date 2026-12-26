// View component: desktop_lyric_type
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `desktop_lyric_type` component.
struct AppView_desktop_lyric_type: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        if (!(bernWindow.tv)) && (true) {
            SwiftUI.Section {
                SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                    SwiftUI.Text(verbatim: BernText.format("desktop_lyric_type.0.if0.0.0.0.content", ["size": BernText.arg(bernEngine.module_enji_desktopStyle.primarySize)]))
                    .bernFont()
                    BernControlledSlider(value: bernEngine.module_enji_desktopStyle.primarySize, minimum: 10.0, maximum: 72.0, step: 1.0, label: BernText.string("desktop_lyric_type.0.if0.0.0.1.label"), labelHidden: true, continuous: true, commit: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.primarySize, newValue, from: bernWindow) })
                    .bernControl("desktop_lyric_type.desktop_primary_size", role: "slider", label: BernText.string("desktop_lyric_type.0.if0.0.0.1.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.primarySize, newValue, from: bernWindow) }, value: { BernText.text(bernEngine.module_enji_desktopStyle.primarySize) }))
                }
                BernControlledColorPicker(value: Double(bernEngine.module_enji_desktopStyle.primaryRgb), label: BernText.string("desktop_lyric_type.0.if0.0.1.label"), labelHidden: false, commit: { newValue in bernEngine.enjiSetDesktopLyricColor(true, Int64(newValue.rounded()), from: bernWindow) })
                .bernControl("desktop_lyric_type.desktop_primary_color", role: "color_picker", label: BernText.string("desktop_lyric_type.0.if0.0.1.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricColor(true, Int64(newValue.rounded()), from: bernWindow) }, value: { BernText.text(Double(bernEngine.module_enji_desktopStyle.primaryRgb)) }))
                SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                    SwiftUI.Text(verbatim: BernText.format("desktop_lyric_type.0.if0.0.2.0.content", ["size": BernText.arg(bernEngine.module_enji_desktopStyle.secondarySize)]))
                    .bernFont()
                    BernControlledSlider(value: bernEngine.module_enji_desktopStyle.secondarySize, minimum: 10.0, maximum: 72.0, step: 1.0, label: BernText.string("desktop_lyric_type.0.if0.0.2.1.label"), labelHidden: true, continuous: true, commit: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.secondarySize, newValue, from: bernWindow) })
                    .bernControl("desktop_lyric_type.desktop_secondary_size", role: "slider", label: BernText.string("desktop_lyric_type.0.if0.0.2.1.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.secondarySize, newValue, from: bernWindow) }, value: { BernText.text(bernEngine.module_enji_desktopStyle.secondarySize) }))
                }
                BernControlledColorPicker(value: Double(bernEngine.module_enji_desktopStyle.secondaryRgb), label: BernText.string("desktop_lyric_type.0.if0.0.3.label"), labelHidden: false, commit: { newValue in bernEngine.enjiSetDesktopLyricColor(false, Int64(newValue.rounded()), from: bernWindow) })
                .bernControl("desktop_lyric_type.desktop_secondary_color", role: "color_picker", label: BernText.string("desktop_lyric_type.0.if0.0.3.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricColor(false, Int64(newValue.rounded()), from: bernWindow) }, value: { BernText.text(Double(bernEngine.module_enji_desktopStyle.secondaryRgb)) }))
                SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                    SwiftUI.Text(verbatim: BernText.format("desktop_lyric_type.0.if0.0.4.0.content", ["value": BernText.arg(bernEngine.module_enji_desktopStyle.opacity)]))
                    .bernFont()
                    BernControlledSlider(value: bernEngine.module_enji_desktopStyle.opacity, minimum: 0.0, maximum: 100.0, step: 1.0, label: BernText.string("desktop_lyric_type.0.if0.0.4.1.label"), labelHidden: true, continuous: true, commit: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.opacity, newValue, from: bernWindow) })
                    .bernControl("desktop_lyric_type.desktop_opacity", role: "slider", label: BernText.string("desktop_lyric_type.0.if0.0.4.1.label"), actions: BernControlActions(setNumber: { newValue in bernEngine.enjiSetDesktopLyricValue(App_DesktopLyricValue.opacity, newValue, from: bernWindow) }, value: { BernText.text(bernEngine.module_enji_desktopStyle.opacity) }))
                }
                SwiftUI.Picker(selection: SwiftUI.Binding(get: { bernEngine.module_enji_desktopStyle.effect }, set: { newValue in bernEngine.enjiSetDesktopLyricEffect(newValue, from: bernWindow) })) {
                    SwiftUI.ForEach(App_DesktopLyricEffect.allCases, id: \.self) { option in
                        SwiftUI.Text(verbatim: option.bernLabel).tag(option)
                    }
                } label: {
                    SwiftUI.Text(verbatim: BernText.string("desktop_lyric_type.0.if0.0.5.label"))
                }
                .pickerStyle(.menu).tint(nil as SwiftUI.Color?)
                .bernControl("desktop_lyric_type.desktop_lyric_effect", role: "picker", label: BernText.string("desktop_lyric_type.0.if0.0.5.label"), actions: BernControlActions(select: { name in guard let value = App_DesktopLyricEffect(bernName: name) else { return false }; ({ newValue in bernEngine.enjiSetDesktopLyricEffect(newValue, from: bernWindow) })(value); return true }, value: { bernEngine.module_enji_desktopStyle.effect.bernName }))
            }
            .modifier(BernFormRows())
        }
    }
}

