// View component: search_home
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `search_home` component.
struct AppView_search_home: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 28.0) {
                    if bernEngine.module_search_hasRecent {
                        SwiftUI.VStack(alignment: .leading, spacing: 12.0) {
                            BernRow(alignment: .center, spacing: 8.0) {
                                SwiftUI.Group {
                                    SwiftUI.Text(verbatim: BernText.string("search_home.0.else.0.0.0.if0.0.0.0.content"))
                                    .bernFont(style: "title3")
                                    .bold(true)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                SwiftUI.Button(action: {
                                    bernEngine.searchClearRecent(from: bernWindow)
                                }) {
                                    SwiftUI.Label(BernText.string("search_home.0.else.0.0.0.if0.0.0.2.label"), systemImage: "trash")
                                    .labelStyle(.iconOnly)
                                    .font(.system(size: 15.0))
                                }
                                .bernButtonLook(.flat)
                                .bernDefaultTooltip(BernText.string("search_home.0.else.0.0.0.if0.0.0.2.label"))
                                .bernFeedback(BernStyles.iconButton)
                                .bernControl("search_home.clear_recent", role: "button", label: BernText.string("search_home.0.else.0.0.0.if0.0.0.2.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.searchClearRecent(from: bernWindow) }))
                            }
                            BernFlow(gap: 8.0) {
                                SwiftUI.ForEach(bernEngine.module_search_recent, id: \.key) { word in
                                    SwiftUI.Group {
                                        SwiftUI.Button(action: {
                                            bernEngine.searchSearch(word.word, from: bernWindow)
                                        }) {
                                            SwiftUI.Text(verbatim: BernText.text(word.word))
                                        }
                                        .bernCapsuleControl(height: 30.0, prominent: false)
                                        .bernControl("search_home.recent_word", role: "button", label: BernText.text(word.word), enabled: true, actions: BernControlActions(activate: { bernEngine.searchSearch(word.word, from: bernWindow) }))
                                    }
                                    .bernItemKey(word.key)
                                }
                            }
                        }
                    }
                    if (bernEngine.module_search_netease) && ((bernEngine.module_search_hasHot) || (bernEngine.module_search_loading)) {
                        SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                            SwiftUI.Text(verbatim: BernText.string("search_home.0.else.0.0.1.if0.0.0.content"))
                            .bernFont(style: "title3")
                            .bold(true)
                            BernSkeletonHost(active: (bernEngine.module_search_loading) && (!(bernEngine.module_search_hasHot)), loadingLabel: BernText.string("bern.query.loading")) {
                                BernStaggerScope(step: 0.04) {
                                    BernAdaptiveGrid(minimum: 300.0, gap: 4.0, rowGap: 2.0, motion: nil) {
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                BernSkeleton(height: 13.0, fraction: 0.72, maxWidth: 24.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .frame(width: 24.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.56, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10.0)
                                        .padding(.vertical, 9.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                BernSkeleton(height: 13.0, fraction: 0.72, maxWidth: 24.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .frame(width: 24.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.88, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10.0)
                                        .padding(.vertical, 9.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                BernSkeleton(height: 13.0, fraction: 0.72, maxWidth: 24.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .frame(width: 24.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.66, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10.0)
                                        .padding(.vertical, 9.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                BernSkeleton(height: 13.0, fraction: 0.72, maxWidth: 24.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .frame(width: 24.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.82, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10.0)
                                        .padding(.vertical, 9.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                BernSkeleton(height: 13.0, fraction: 0.72, maxWidth: 24.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .frame(width: 24.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.6, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.48, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10.0)
                                        .padding(.vertical, 9.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                BernSkeleton(height: 13.0, fraction: 0.72, maxWidth: 24.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .frame(width: 24.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.78, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10.0)
                                        .padding(.vertical, 9.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                BernSkeleton(height: 13.0, fraction: 0.72, maxWidth: 24.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .frame(width: 24.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.56, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10.0)
                                        .padding(.vertical, 9.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                BernSkeleton(height: 13.0, fraction: 0.72, maxWidth: 24.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .frame(width: 24.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.88, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10.0)
                                        .padding(.vertical, 9.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                BernSkeleton(height: 13.0, fraction: 0.72, maxWidth: 24.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .frame(width: 24.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.66, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10.0)
                                        .padding(.vertical, 9.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        BernRow(alignment: .center, spacing: 12.0) {
                                            SwiftUI.VStack(alignment: .center) {
                                                BernSkeleton(height: 13.0, fraction: 0.72, maxWidth: 24.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .frame(width: 24.0, height: nil, alignment: .top)
                                            SwiftUI.Group {
                                                SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                    BernSkeleton(height: 12.0, fraction: 0.82, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 10.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10.0)
                                        .padding(.vertical, 9.0)
                                        .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            } content: {
                                BernAdaptiveGrid(minimum: 300.0, gap: 4.0, rowGap: 2.0, motion: nil) {
                                    BernStaggerScope(step: 0.02) {
                                        SwiftUI.ForEach(bernEngine.module_search_hot, id: \.key) { word in
                                            SwiftUI.Group {
                                                SwiftUI.Button(action: {
                                                    bernEngine.searchSearch(word.word, from: bernWindow)
                                                }) {
                                                    BernRow(alignment: .center, spacing: 12.0) {
                                                        SwiftUI.VStack(alignment: .center) {
                                                            if word.top {
                                                                SwiftUI.Text(verbatim: BernText.format("search_home.0.else.0.0.1.if0.0.1.0.0.0.0.0.if0.0.content", ["n": BernText.arg(word.rank)]))
                                                                .bernFont(style: "headline")
                                                                .bold(true)
                                                                .foregroundStyle(BernColor.role("accent").color)
                                                            } else {
                                                                SwiftUI.Text(verbatim: BernText.format("search_home.0.else.0.0.1.if0.0.1.0.0.0.0.0.else.0.content", ["n": BernText.arg(word.rank)]))
                                                                .bernFont(style: "headline")
                                                                .foregroundStyle(.tertiary)
                                                            }
                                                        }
                                                        .frame(width: 24.0, height: nil, alignment: .top)
                                                        SwiftUI.Group {
                                                            SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                                if word.top {
                                                                    SwiftUI.Text(verbatim: BernText.text(word.word))
                                                                    .bernFont()
                                                                    .bold(true)
                                                                    .lineLimit(1)
                                                                    .truncationMode(.tail)
                                                                } else {
                                                                    SwiftUI.Text(verbatim: BernText.text(word.word))
                                                                    .bernFont()
                                                                    .lineLimit(1)
                                                                    .truncationMode(.tail)
                                                                }
                                                                if (word.note) != ("") {
                                                                    SwiftUI.Text(verbatim: BernText.text(word.note))
                                                                    .bernFont(style: "caption")
                                                                    .lineLimit(1)
                                                                    .truncationMode(.tail)
                                                                    .foregroundStyle(.secondary)
                                                                }
                                                            }
                                                        }
                                                        .frame(maxWidth: .infinity, alignment: .leading)
                                                    }
                                                    .padding(.horizontal, 10.0)
                                                    .padding(.vertical, 9.0)
                                                }
                                                .buttonStyle(BernContentButtonStyle(style: BernStyles.buttonRow))
                                                .accessibilityLabel(SwiftUI.Text(verbatim: BernText.text(word.word)))
                                                .bernControl("search_home.hot_word", role: "button", label: BernText.text(word.word), enabled: true, actions: BernControlActions(activate: { bernEngine.searchSearch(word.word, from: bernWindow) }))
                                            }
                                            .bernItemKey(word.key)
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(18)) : (Int64(32)))))
                .padding(.vertical, 8.0)
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore("search:home", axis: .vertical, hasPosition: false)
    }
}

