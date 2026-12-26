// View component: profile_edit_dialog
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `profile_edit_dialog` component.
struct AppView_profile_edit_dialog: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernModal(id: "0", width: 420.0, height: nil) {
            SwiftUI.VStack(alignment: .leading, spacing: 16.0) {
                SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.0.content"))
                .bernFont(style: "title3")
                .bold(true)
                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                    SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.1.0.content"))
                    .bernFont(style: "caption")
                    .foregroundStyle(.secondary)
                    SwiftUI.TextField(text: SwiftUI.Binding(get: { session_MainDraft.editNickname }, set: { session_MainDraft.editNickname = $0 }), prompt: SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.1.1.prompt"))) {
                        SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.1.1.label"))
                    }
                    .labelsHidden()
                    .modifier(BernComposerFocus())
                    .bernControl("profile_edit_dialog.edit_profile_nickname", role: "text_input", label: BernText.string("profile_edit_dialog.0.0.1.1.label"), actions: BernControlActions(edit: { session_MainDraft.editNickname = $0 }, value: { session_MainDraft.editNickname }))
                }
                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                    SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.2.0.content"))
                    .bernFont(style: "caption")
                    .foregroundStyle(.secondary)
                    SwiftUI.TextField(text: SwiftUI.Binding(get: { session_MainDraft.editSignature }, set: { session_MainDraft.editSignature = $0 }), prompt: SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.2.1.prompt")), axis: .vertical) {
                        SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.2.1.label"))
                    }
                    .lineLimit(3...8)
                    .labelsHidden()
                    .modifier(BernComposerFocus())
                    .bernControl("profile_edit_dialog.edit_profile_signature", role: "text_input", label: BernText.string("profile_edit_dialog.0.0.2.1.label"), actions: BernControlActions(edit: { session_MainDraft.editSignature = $0 }, value: { session_MainDraft.editSignature }))
                }
                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                    SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.3.0.content"))
                    .bernFont(style: "caption")
                    .foregroundStyle(.secondary)
                    BernRow(alignment: .center, spacing: 8.0) {
                        if (session_MainDraft.editGender) == (Int64(0)) {
                            SwiftUI.Button(action: {
                                session_MainDraft.editGender = Int64(0)
                            }) {
                                SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.3.1.0.if0.0.label"))
                            }
                            .bernCapsuleControl(height: 32.0, prominent: true)
                            .bernControl("profile_edit_dialog.gender_secret_on", role: "button", label: BernText.string("profile_edit_dialog.0.0.3.1.0.if0.0.label"), enabled: true, actions: BernControlActions(activate: { session_MainDraft.editGender = Int64(0) }))
                        } else {
                            SwiftUI.Button(action: {
                                session_MainDraft.editGender = Int64(0)
                            }) {
                                SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.3.1.0.else.0.label"))
                            }
                            .bernCapsuleControl(height: 32.0, prominent: false)
                            .bernControl("profile_edit_dialog.gender_secret", role: "button", label: BernText.string("profile_edit_dialog.0.0.3.1.0.else.0.label"), enabled: true, actions: BernControlActions(activate: { session_MainDraft.editGender = Int64(0) }))
                        }
                        if (session_MainDraft.editGender) == (Int64(1)) {
                            SwiftUI.Button(action: {
                                session_MainDraft.editGender = Int64(1)
                            }) {
                                SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.3.1.1.if0.0.label"))
                            }
                            .bernCapsuleControl(height: 32.0, prominent: true)
                            .bernControl("profile_edit_dialog.gender_male_on", role: "button", label: BernText.string("profile_edit_dialog.0.0.3.1.1.if0.0.label"), enabled: true, actions: BernControlActions(activate: { session_MainDraft.editGender = Int64(1) }))
                        } else {
                            SwiftUI.Button(action: {
                                session_MainDraft.editGender = Int64(1)
                            }) {
                                SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.3.1.1.else.0.label"))
                            }
                            .bernCapsuleControl(height: 32.0, prominent: false)
                            .bernControl("profile_edit_dialog.gender_male", role: "button", label: BernText.string("profile_edit_dialog.0.0.3.1.1.else.0.label"), enabled: true, actions: BernControlActions(activate: { session_MainDraft.editGender = Int64(1) }))
                        }
                        if (session_MainDraft.editGender) == (Int64(2)) {
                            SwiftUI.Button(action: {
                                session_MainDraft.editGender = Int64(2)
                            }) {
                                SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.3.1.2.if0.0.label"))
                            }
                            .bernCapsuleControl(height: 32.0, prominent: true)
                            .bernControl("profile_edit_dialog.gender_female_on", role: "button", label: BernText.string("profile_edit_dialog.0.0.3.1.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { session_MainDraft.editGender = Int64(2) }))
                        } else {
                            SwiftUI.Button(action: {
                                session_MainDraft.editGender = Int64(2)
                            }) {
                                SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.3.1.2.else.0.label"))
                            }
                            .bernCapsuleControl(height: 32.0, prominent: false)
                            .bernControl("profile_edit_dialog.gender_female", role: "button", label: BernText.string("profile_edit_dialog.0.0.3.1.2.else.0.label"), enabled: true, actions: BernControlActions(activate: { session_MainDraft.editGender = Int64(2) }))
                        }
                    }
                }
                if bernEngine.module_enji_accountBusy {
                    BernRow(alignment: .center, spacing: 8.0) {
                        SwiftUI.ProgressView()
                        .bernAccentTint()
                        if (bernEngine.module_enji_accountNotice) != ("") {
                            SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_accountNotice))
                            .bernFont(style: "caption")
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .foregroundStyle(.secondary)
                        }
                    }
                } else if (bernEngine.module_enji_accountNotice) != ("") {
                    SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_accountNotice))
                    .bernFont(style: "caption")
                    .lineLimit(2)
                    .truncationMode(.tail)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)
                }
                BernRow(alignment: .center, spacing: 10.0) {
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                    SwiftUI.Button(action: {
                        bernEngine.enjiCancelEditProfile(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.5.1.label"))
                    }
                    .bernButtonLook(.secondary)
                    .disabled(!(!(bernEngine.module_enji_accountBusy)))
                    .bernControl("profile_edit_dialog.cancel_edit_profile", role: "button", label: BernText.string("profile_edit_dialog.0.0.5.1.label"), enabled: !(bernEngine.module_enji_accountBusy), actions: BernControlActions(activate: { bernEngine.enjiCancelEditProfile(from: bernWindow) }))
                    SwiftUI.Button(action: {
                        bernEngine.enjiUpdateProfile(session_MainDraft.editNickname, session_MainDraft.editSignature, session_MainDraft.editGender, from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("profile_edit_dialog.0.0.5.2.label"))
                    }
                    .bernButtonLook(.prominent)
                    .disabled(!(((session_MainDraft.editNickname) != ("")) && (!(bernEngine.module_enji_accountBusy))))
                    .bernControl("profile_edit_dialog.save_profile", role: "button", label: BernText.string("profile_edit_dialog.0.0.5.2.label"), enabled: ((session_MainDraft.editNickname) != ("")) && (!(bernEngine.module_enji_accountBusy)), actions: BernControlActions(activate: { bernEngine.enjiUpdateProfile(session_MainDraft.editNickname, session_MainDraft.editSignature, session_MainDraft.editGender, from: bernWindow) }))
                }
            }
            .padding(22.0)
            .onChange(of: bernEngine.module_enji_profileEditOpen, initial: true) { session_MainDraft.editNickname = bernEngine.module_enji_nickname }
            .onChange(of: bernEngine.module_enji_profileEditOpen, initial: true) { session_MainDraft.editGender = bernEngine.module_enji_profileGender }
            if let profile = bernEngine.module_enji_profile {
                BernWatch(value: bernEngine.module_enji_profileEditOpen) { session_MainDraft.editSignature = profile.signature }
            } else {
                BernWatch(value: bernEngine.module_enji_profileEditOpen) { session_MainDraft.editSignature = "" }
            }
            BernKeyShortcut(shortcut: SwiftUI.KeyboardShortcut(.escape, modifiers: []), enabled: true) { bernEngine.enjiCancelEditProfile(from: bernWindow) }
        } presentation: { modal in
            AnyView(modal
            )
        }
    }
}

