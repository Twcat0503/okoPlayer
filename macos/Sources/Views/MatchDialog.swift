// View component: match_dialog
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `match_dialog` component.
struct AppView_match_dialog: View {
    let song: App_Song
    @Environment(BernEngine.self) private var bernEngine
    @Environment(App_MainDraft.self) private var session_MainDraft
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernModal(id: "0", width: 460.0, height: nil) {
            SwiftUI.VStack(alignment: .leading, spacing: 16.0) {
                SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                    SwiftUI.Text(verbatim: BernText.string("match_dialog.0.0.0.0.content"))
                    .bernFont(style: "title3")
                    .bold(true)
                    SwiftUI.Text(verbatim: BernText.format("match_dialog.0.0.0.1.content", ["name": BernText.arg(song.name), "artists": BernText.arg(song.artists), "time": BernText.arg(song.duration)]))
                    .bernFont(style: "subheadline")
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .foregroundStyle(.secondary)
                }
                BernSearchField(text: SwiftUI.Binding(get: { session_MainDraft.matchWords }, set: { session_MainDraft.matchWords = $0 }), prompt: BernText.string("match_dialog.0.0.1.prompt"), target: "match_dialog.match_search", submit: { bernEngine.enjiSearchMatching(session_MainDraft.matchWords, from: bernWindow) }) {
                    SwiftUI.EmptyView()
                }
                SwiftUI.VStack(alignment: .leading) {
                    if (!(bernEngine.module_enji_matchLoading)) && (!(bernEngine.module_enji_hasMatchCandidates)) {
                        SwiftUI.VStack(alignment: .center) {
                            SwiftUI.Text(verbatim: BernText.string("match_dialog.0.0.2.0.if0.0.0.content"))
                            .bernFont()
                            .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 60.0)
                    } else {
                        BernMacAdaptiveScrollView(showsIndicators: true, lazy: ((bernEngine.module_enji_matchCandidates).count) > 80) {
                            BernSkeletonHost(active: bernEngine.module_enji_matchLoading, loadingLabel: BernText.string("bern.query.loading")) {
                                BernStaggerScope(step: 0.04) {
                                    SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            BernSkeleton(width: 44.0, height: 44.0, corner: 6.0, baseOpacity: 0.07)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.78, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                        .padding(.horizontal, 8.0)
                                        .padding(.vertical, 6.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            BernSkeleton(width: 44.0, height: 44.0, corner: 6.0, baseOpacity: 0.07)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.56, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                        .padding(.horizontal, 8.0)
                                        .padding(.vertical, 6.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            BernSkeleton(width: 44.0, height: 44.0, corner: 6.0, baseOpacity: 0.07)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.88, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                        .padding(.horizontal, 8.0)
                                        .padding(.vertical, 6.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            BernSkeleton(width: 44.0, height: 44.0, corner: 6.0, baseOpacity: 0.07)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.66, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            BernSkeleton(height: 10.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                        .padding(.horizontal, 8.0)
                                        .padding(.vertical, 6.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            BernSkeleton(width: 44.0, height: 44.0, corner: 6.0, baseOpacity: 0.07)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.82, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            BernSkeleton(height: 10.0, fraction: 0.48, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                        .padding(.horizontal, 8.0)
                                        .padding(.vertical, 6.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            BernSkeleton(width: 44.0, height: 44.0, corner: 6.0, baseOpacity: 0.07)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.6, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.48, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                        .padding(.horizontal, 8.0)
                                        .padding(.vertical, 6.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                    }
                                }
                            } content: {
                                BernScrollColumn(alignment: .leading, spacing: 2.0, lazy: ((bernEngine.module_enji_matchCandidates).count) > 80) {
                                    SwiftUI.ForEach(bernEngine.module_enji_matchCandidates, id: \.id) { found in
                                        SwiftUI.Group {
                                            SwiftUI.Button(action: {
                                                bernEngine.enjiChooseMatch(found.id, from: bernWindow); session_MainDraft.matchWords = ""; bernEndEditing()
                                            }) {
                                                BernRow(alignment: .center, spacing: 12.0) {
                                                    BernImage(url: (found.cover).url, label: nil, width: 44.0, height: 44.0, fit: .cover, aspect: nil, oneSize: true)
                                                    .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 6.0, style: .continuous))
                                                    SwiftUI.Group {
                                                        SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                            SwiftUI.Text(verbatim: BernText.text(found.name))
                                                            .bernFont()
                                                            .lineLimit(1)
                                                            .truncationMode(.tail)
                                                            if (found.album) != ("") {
                                                                SwiftUI.Text(verbatim: BernText.format("match_dialog.0.0.2.0.else.0.0.0.0.0.1.1.if0.0.content", ["artists": BernText.arg(found.artists), "album": BernText.arg(found.album)]))
                                                                .bernFont(style: "caption")
                                                                .lineLimit(1)
                                                                .truncationMode(.tail)
                                                                .foregroundStyle(.secondary)
                                                            } else {
                                                                SwiftUI.Text(verbatim: BernText.text(found.artists))
                                                                .bernFont(style: "caption")
                                                                .lineLimit(1)
                                                                .truncationMode(.tail)
                                                                .foregroundStyle(.secondary)
                                                            }
                                                        }
                                                    }
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                    if (found.id) == (song.id) {
                                                        SwiftUI.ZStack(alignment: .center) {
                                                            SwiftUI.Label(BernText.string("match_dialog.0.0.2.0.else.0.0.0.0.0.3.if0.0.0.title"), systemImage: "checkmark")
                                                            .labelStyle(.iconOnly)
                                                            .font(.system(size: 14.0))
                                                        }
                                                        .modifier(BernSurface(style: BernStyles.stackTint))
                                                    }
                                                    SwiftUI.Text(verbatim: BernText.text(found.duration))
                                                    .bernFont(style: "caption")
                                                    .lineLimit(1)
                                                    .truncationMode(.tail)
                                                    .foregroundStyle(.tertiary)
                                                }
                                                .padding(.horizontal, 8.0)
                                                .padding(.vertical, 6.0)
                                            }
                                            .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                                            .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(found.name)))
                                            .bernControl("match_dialog.choose_match", role: "button", label: BernText.text(found.name), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiChooseMatch(found.id, from: bernWindow); session_MainDraft.matchWords = ""; bernEndEditing() }))
                                        }
                                        .bernItemKey(found.id)
                                    }
                                }
                            }
                        }
                    }
                }
                .frame(width: nil, height: 360.0, alignment: .topLeading)
                BernRow(alignment: .center, spacing: 12.0) {
                    SwiftUI.Button(action: {
                        bernEngine.enjiUnmatch(from: bernWindow); session_MainDraft.matchWords = ""; bernEndEditing()
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("match_dialog.0.0.3.0.label"))
                    }
                    .bernButtonLook(.secondary)
                    .bernControl("match_dialog.unmatch", role: "button", label: BernText.string("match_dialog.0.0.3.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiUnmatch(from: bernWindow); session_MainDraft.matchWords = ""; bernEndEditing() }))
                    SwiftUI.Spacer(minLength: 0)
                    .layoutValue(key: BernRowSpacer.self, value: true)
                    SwiftUI.Button(action: {
                        bernEngine.enjiCancelMatching(from: bernWindow); session_MainDraft.matchWords = ""; bernEndEditing()
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("match_dialog.0.0.3.2.label"))
                    }
                    .bernButtonLook(.secondary)
                    .bernControl("match_dialog.cancel_matching", role: "button", label: BernText.string("match_dialog.0.0.3.2.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiCancelMatching(from: bernWindow); session_MainDraft.matchWords = ""; bernEndEditing() }))
                }
            }
            .padding(24.0)
            BernKeyShortcut(shortcut: SwiftUI.KeyboardShortcut(.escape, modifiers: []), enabled: true) { bernEngine.enjiCancelMatching(from: bernWindow) }
        } presentation: { modal in
            AnyView(modal
            )
        }
    }
}

