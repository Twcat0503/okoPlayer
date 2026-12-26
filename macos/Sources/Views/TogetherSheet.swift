// View component: together_sheet
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `together_sheet` component.
struct AppView_together_sheet: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernModal(id: "0", width: Double(((bernWindow.tv) ? (Int64(860)) : (Int64(420)))), height: nil) {
            SwiftUI.VStack(alignment: .leading, spacing: 16.0) {
                SwiftUI.Text(verbatim: BernText.string("together_sheet.0.0.0.content"))
                .bernFont(style: "title3")
                .bold(true)
                if (bernEngine.module_enji_togetherRoom) != ("") {
                    BernRow(alignment: .center, spacing: 12.0) {
                        SwiftUI.ForEach(bernEngine.module_enji_togetherUsers, id: \.id) { user in
                            SwiftUI.Group {
                                SwiftUI.VStack(alignment: .center, spacing: 6.0) {
                                    BernImage(url: (user.avatar).url, label: BernText.text(user.name), width: 52.0, height: 52.0, fit: .cover, aspect: nil, oneSize: true)
                                    .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 26.0, style: .continuous))
                                    SwiftUI.Text(verbatim: BernText.text(user.name))
                                    .bernFont(style: "caption")
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                                }
                            }
                            .bernItemKey(user.id)
                        }
                    }
                    if bernEngine.module_enji_togetherStruggling {
                        SwiftUI.Text(verbatim: BernText.string("together_sheet.0.0.1.if0.1.if0.0.content"))
                        .bernFont(style: "callout")
                        .foregroundStyle(.secondary)
                    } else if bernEngine.module_enji_togetherAlone {
                        SwiftUI.Text(verbatim: BernText.string("together_sheet.0.0.1.if0.1.if1.0.content"))
                        .bernFont(style: "callout")
                        .foregroundStyle(.secondary)
                    }
                    BernRow(alignment: .center, spacing: 10.0) {
                        SwiftUI.Button(action: {
                            bernEngine.enjiCopyTogetherLink(from: bernWindow)
                        }) {
                            SwiftUI.Label(BernText.string("together_sheet.0.0.1.if0.2.0.label"), systemImage: "link")
                        }
                        .bernButtonLook(.secondary)
                        .bernControl("together_sheet.copy_together_link", role: "button", label: BernText.string("together_sheet.0.0.1.if0.2.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCopyTogetherLink(from: bernWindow) }))
                        SwiftUI.Spacer(minLength: 0)
                        .layoutValue(key: BernRowSpacer.self, value: true)
                        SwiftUI.Button(role: .destructive, action: {
                            bernEngine.enjiLeaveTogether(from: bernWindow)
                        }) {
                            SwiftUI.Text(verbatim: BernText.string("together_sheet.0.0.1.if0.2.2.label"))
                        }
                        .bernButtonLook(.secondary)
                        .bernControl("together_sheet.leave_together", role: "button", label: BernText.string("together_sheet.0.0.1.if0.2.2.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiLeaveTogether(from: bernWindow) }))
                    }
                } else {
                    SwiftUI.Button(action: {
                        bernEngine.enjiCreateTogether(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("together_sheet.0.0.1.else.0.label"))
                    }
                    .bernButtonLook(.prominent)
                    .disabled(!(!(bernEngine.module_enji_togetherBusy)))
                    .bernControl("together_sheet.create_together", role: "button", label: BernText.string("together_sheet.0.0.1.else.0.label"), enabled: !(bernEngine.module_enji_togetherBusy), actions: BernControlActions(activate: { bernEngine.enjiCreateTogether(from: bernWindow) }))
                    BernRow(alignment: .center, spacing: 10.0) {
                        SwiftUI.TextField(text: SwiftUI.Binding(get: { session_MainDraft.togetherLink }, set: { session_MainDraft.togetherLink = $0 }), prompt: SwiftUI.Text(verbatim: BernText.string("together_sheet.0.0.1.else.1.0.prompt"))) {
                            SwiftUI.Text(verbatim: BernText.string("together_sheet.0.0.1.else.1.0.label"))
                        }
                        .labelsHidden()
                        .modifier(BernComposerFocus())
                        .bernControl("together_sheet.together_link", role: "text_input", label: BernText.string("together_sheet.0.0.1.else.1.0.label"), actions: BernControlActions(edit: { session_MainDraft.togetherLink = $0 }, value: { session_MainDraft.togetherLink }))
                        SwiftUI.Button(action: {
                            bernEngine.enjiJoinTogether(session_MainDraft.togetherLink, from: bernWindow); session_MainDraft.togetherLink = ""; bernEndEditing()
                        }) {
                            SwiftUI.Text(verbatim: BernText.string("together_sheet.0.0.1.else.1.1.label"))
                        }
                        .bernButtonLook(.secondary)
                        .disabled(!(((session_MainDraft.togetherLink) != ("")) && (!(bernEngine.module_enji_togetherBusy))))
                        .bernControl("together_sheet.join_together", role: "button", label: BernText.string("together_sheet.0.0.1.else.1.1.label"), enabled: ((session_MainDraft.togetherLink) != ("")) && (!(bernEngine.module_enji_togetherBusy)), actions: BernControlActions(activate: { bernEngine.enjiJoinTogether(session_MainDraft.togetherLink, from: bernWindow); session_MainDraft.togetherLink = ""; bernEndEditing() }))
                    }
                }
                BernRow(alignment: .center, spacing: 10.0) {
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                    SwiftUI.Button(action: {
                        bernEngine.enjiCloseTogether(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("together_sheet.0.0.2.1.label"))
                    }
                    .bernButtonLook(.secondary)
                    .bernControl("together_sheet.close_together", role: "button", label: BernText.string("together_sheet.0.0.2.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCloseTogether(from: bernWindow) }))
                }
            }
            .padding(22.0)
            BernKeyShortcut(shortcut: SwiftUI.KeyboardShortcut(.escape, modifiers: []), enabled: true) { bernEngine.enjiCloseTogether(from: bernWindow) }
        } presentation: { modal in
            AnyView(modal
            )
        }
    }
}

