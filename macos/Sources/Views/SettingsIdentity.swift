// View component: settings_identity
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `settings_identity` component.
struct AppView_settings_identity: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
            BernRow(alignment: .center, spacing: 14.0) {
                BernImage(name: "assets/mark.png", label: BernText.string("settings_identity.0.0.0.label"), width: 42.0, height: 42.0, fit: .contain, aspect: nil, oneSize: true)
                SwiftUI.Group {
                    SwiftUI.VStack(alignment: .leading, spacing: 3.0) {
                        SwiftUI.Text(verbatim: BernText.string("settings_identity.0.0.1.0.content"))
                        .bernFont(style: "headline")
                        SwiftUI.Text(verbatim: BernText.format("settings_identity.0.0.1.1.content", ["version": BernText.arg(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")]))
                        .bernFont(style: "caption")
                        .foregroundStyle(.secondary)
                        SwiftUI.Text(verbatim: BernText.string("oko.about.credit"))
                        .bernFont(style: "caption")
                        .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16.0)
            if (bernEngine.module_enji_githubLinkSupported) && (true) {
                SwiftUI.VStack(alignment: .leading) {
                    SwiftUI.Divider()
                }
                .padding(.horizontal, 16.0)
                SwiftUI.Button(action: {
                    bernEngine.enjiOpenGithubRepo(from: bernWindow)
                }) {
                    BernRow(alignment: .center, spacing: 12.0) {
                        SwiftUI.VStack(alignment: .center) {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.Label(BernText.string("settings_identity.0.3.if0.1.0.0.0.0.title"), systemImage: "globe")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 15.0))
                            }
                            .modifier(BernSurface(style: BernStyles.stackQuiet))
                        }
                        .frame(width: 22.0, height: nil, alignment: .top)
                        SwiftUI.Group {
                            SwiftUI.Text(verbatim: BernText.string("settings_identity.0.3.if0.1.0.1.content"))
                            .bernFont()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.Label(BernText.string("settings_identity.0.3.if0.1.0.3.0.title"), systemImage: "arrow.up.right.square")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 13.0))
                        }
                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                    }
                    .padding(.horizontal, 16.0)
                    .padding(.vertical, 12.0)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("settings_identity.0.3.if0.1.label")))
                .bernControl("settings_identity.open_github_repo", role: "button", label: BernText.string("settings_identity.0.3.if0.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiOpenGithubRepo(from: bernWindow) }))
            }
            if (bernEngine.module_enji_externalAiAvailable) && (true) {
                SwiftUI.VStack(alignment: .leading) {
                    SwiftUI.Divider()
                }
                .padding(.horizontal, 16.0)
                SwiftUI.Button(action: {
                    bernEngine.enjiCopyExternalAiPrompt(from: bernWindow)
                }) {
                    BernRow(alignment: .center, spacing: 12.0) {
                        SwiftUI.VStack(alignment: .center) {
                            SwiftUI.ZStack(alignment: .center) {
                                SwiftUI.Label(BernText.string("settings_identity.0.4.if0.1.0.0.0.0.title"), systemImage: "sparkles")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 15.0))
                            }
                            .modifier(BernSurface(style: BernStyles.stackQuiet))
                        }
                        .frame(width: 22.0, height: nil, alignment: .top)
                        SwiftUI.Group {
                            SwiftUI.Text(verbatim: BernText.string("settings_identity.0.4.if0.1.0.1.content"))
                            .bernFont()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        SwiftUI.ZStack(alignment: .center) {
                            SwiftUI.Label(BernText.string("settings_identity.0.4.if0.1.0.3.0.title"), systemImage: "square.on.square")
                            .labelStyle(.iconOnly)
                            .font(.system(size: 13.0))
                        }
                        .modifier(BernSurface(style: BernStyles.stackQuiet))
                    }
                    .padding(.horizontal, 16.0)
                    .padding(.vertical, 12.0)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.string("settings_identity.0.4.if0.1.label")))
                .bernControl("settings_identity.copy_external_ai_prompt", role: "button", label: BernText.string("settings_identity.0.4.if0.1.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCopyExternalAiPrompt(from: bernWindow) }))
            }
        }
    }
}

