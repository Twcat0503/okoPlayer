// View component: history_page
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `history_page` component.
struct AppView_history_page: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                    BernRow(alignment: .center, spacing: 12.0) {
                        SwiftUI.Group {
                            SwiftUI.Text(verbatim: BernText.string("history_page.0.else.0.0.2.0.content"))
                            .bernFont(style: "large_title")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if bernEngine.module_enji_hasHistory {
                            SwiftUI.Button(action: {
                                bernEngine.enjiClearHistory(from: bernWindow)
                            }) {
                                SwiftUI.Text(verbatim: BernText.string("history_page.0.else.0.0.2.2.if0.0.label"))
                            }
                            .bernButtonLook(.flat)
                            .bernControl("history_page.clear_history", role: "button", label: BernText.string("history_page.0.else.0.0.2.2.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiClearHistory(from: bernWindow) }))
                        }
                    }
                    .padding(.horizontal, 8.0)
                    .padding(.vertical, 12.0)
                    if bernEngine.module_enji_hasHistory {
                        BernScrollColumn(alignment: .leading, spacing: 2.0, lazy: ((bernEngine.module_enji_history).count) > 80) {
                            SwiftUI.ForEach(bernEngine.module_enji_history, id: \.key) { played in
                                SwiftUI.Group {
                                    AppView_history_row(played: played)
                                }
                                .bernItemKey(played.key)
                            }
                        }
                    } else {
                        BernRow(alignment: .center) {
                            SwiftUI.Spacer(minLength: 0)
                            .layoutValue(key: BernRowSpacer.self, value: true)
                            SwiftUI.VStack(alignment: .center, spacing: 20.0) {
                                AppView_turntable_art()
                                SwiftUI.Text(verbatim: BernText.string("history_page.0.else.0.0.3.else.0.1.1.content"))
                                .bernFont(style: "title2")
                                .bold(true)
                                BernRow(alignment: .center, spacing: 10.0) {
                                    if bernEngine.module_enji_hasLocal {
                                        SwiftUI.Button(action: {
                                            bernEngine.enjiPlay(App_Source.local, Int64(0), from: bernWindow)
                                        }) {
                                            SwiftUI.HStack(spacing: 6) {
                                                SwiftUI.Image(systemName: "play.fill").frame(width: 16, height: 16).accessibilityHidden(true)
                                                SwiftUI.Text(verbatim: BernText.string("history_page.0.else.0.0.3.else.0.1.2.0.if0.0.label"))
                                            }
                                        }
                                        .bernCapsuleControl(height: 40.0, prominent: true)
                                        .bernControl("history_page.play_local_first", role: "button", label: BernText.string("history_page.0.else.0.0.3.else.0.1.2.0.if0.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiPlay(App_Source.local, Int64(0), from: bernWindow) }))
                                    }
                                    if bernEngine.module_modules_recommend {
                                        AppView_see_for_you()
                                    }
                                }
                            }
                            .padding(.vertical, 64.0)
                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                            SwiftUI.Spacer(minLength: 0)
                            .layoutValue(key: BernRowSpacer.self, value: true)
                        }
                    }
                }
                .background {
                    BernWatch(value: true) { bernEngine.enjiEnsureHistory(from: bernWindow) }
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(8)) : (Int64(24)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(4)) : (Int64(20)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("history", axis: .vertical, hasPosition: false)
    }
}

