// View component: comments_panel
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `comments_panel` component.
struct AppView_comments_panel: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                SwiftUI.Text(verbatim: BernText.format("comments_panel.0.0.0.content", ["count": BernText.arg(bernEngine.module_enji_commentsTotal)]))
                .bernFont(style: "title2")
                .bold(true)
                BernSkeletonHost(active: (bernEngine.module_enji_commentsLoading) && ((bernEngine.module_enji_commentsTotal) == (Int64(0))), loadingLabel: BernText.string("bern.query.loading")) {
                    BernStaggerScope(step: 0.04) {
                        SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                            BernRow(alignment: .top, spacing: 12.0) {
                                BernSkeleton(width: 36.0, height: 36.0, shape: "circle", baseOpacity: 0.07)
                                SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                                    BernRow(alignment: .center, spacing: 8.0) {
                                        BernSkeleton(height: 11.0, fraction: 0.48, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        SwiftUI.Spacer(minLength: 0)
                                        .layoutValue(key: BernRowSpacer.self, value: true)
                                        BernRow(alignment: .center, spacing: 6.0) {
                                            BernSkeleton(width: 14.0, height: 14.0, shape: "circle", baseOpacity: 0.06)
                                            BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                    }
                                    BernSkeleton(height: 12.0, fraction: 0.88, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                    BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                }
                            }
                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                            BernRow(alignment: .top, spacing: 12.0) {
                                BernSkeleton(width: 36.0, height: 36.0, shape: "circle", baseOpacity: 0.07)
                                SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                                    BernRow(alignment: .center, spacing: 8.0) {
                                        BernSkeleton(height: 11.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        SwiftUI.Spacer(minLength: 0)
                                        .layoutValue(key: BernRowSpacer.self, value: true)
                                        BernRow(alignment: .center, spacing: 6.0) {
                                            BernSkeleton(width: 14.0, height: 14.0, shape: "circle", baseOpacity: 0.06)
                                            BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                    }
                                    BernSkeleton(height: 12.0, fraction: 0.66, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                    BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                }
                            }
                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                            BernRow(alignment: .top, spacing: 12.0) {
                                BernSkeleton(width: 36.0, height: 36.0, shape: "circle", baseOpacity: 0.07)
                                SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                                    BernRow(alignment: .center, spacing: 8.0) {
                                        BernSkeleton(height: 11.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        SwiftUI.Spacer(minLength: 0)
                                        .layoutValue(key: BernRowSpacer.self, value: true)
                                        BernRow(alignment: .center, spacing: 6.0) {
                                            BernSkeleton(width: 14.0, height: 14.0, shape: "circle", baseOpacity: 0.06)
                                            BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                    }
                                    BernSkeleton(height: 12.0, fraction: 0.82, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                    BernSkeleton(height: 10.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                }
                            }
                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                            BernRow(alignment: .top, spacing: 12.0) {
                                BernSkeleton(width: 36.0, height: 36.0, shape: "circle", baseOpacity: 0.07)
                                SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                                    BernRow(alignment: .center, spacing: 8.0) {
                                        BernSkeleton(height: 11.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        SwiftUI.Spacer(minLength: 0)
                                        .layoutValue(key: BernRowSpacer.self, value: true)
                                        BernRow(alignment: .center, spacing: 6.0) {
                                            BernSkeleton(width: 14.0, height: 14.0, shape: "circle", baseOpacity: 0.06)
                                            BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                    }
                                    BernSkeleton(height: 12.0, fraction: 0.6, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                    BernSkeleton(height: 10.0, fraction: 0.48, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                }
                            }
                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                            BernRow(alignment: .top, spacing: 12.0) {
                                BernSkeleton(width: 36.0, height: 36.0, shape: "circle", baseOpacity: 0.07)
                                SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                                    BernRow(alignment: .center, spacing: 8.0) {
                                        BernSkeleton(height: 11.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        SwiftUI.Spacer(minLength: 0)
                                        .layoutValue(key: BernRowSpacer.self, value: true)
                                        BernRow(alignment: .center, spacing: 6.0) {
                                            BernSkeleton(width: 14.0, height: 14.0, shape: "circle", baseOpacity: 0.06)
                                            BernSkeleton(height: 10.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                        }
                                    }
                                    BernSkeleton(height: 12.0, fraction: 0.78, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                    BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                }
                            }
                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                        }
                    }
                } content: {
                    BernScrollColumn(alignment: .leading, spacing: 20.0, lazy: ((bernEngine.module_enji_comments).count) > 80) {
                        SwiftUI.ForEach(bernEngine.module_enji_comments, id: \.id) { comment in
                            SwiftUI.Group {
                                BernRow(alignment: .top, spacing: 12.0) {
                                    BernImage(url: (comment.avatar).url, label: nil, width: 36.0, height: 36.0, fit: .cover, aspect: nil, oneSize: true)
                                    .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 18.0, style: .continuous))
                                    SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                                        BernRow(alignment: .center, spacing: 8.0) {
                                            SwiftUI.Group {
                                                SwiftUI.Text(verbatim: BernText.text(comment.user))
                                                .bernFont(style: "subheadline")
                                                .lineLimit(1)
                                                .truncationMode(.tail)
                                                .foregroundStyle(.secondary)
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            SwiftUI.Label(BernText.text(comment.likes), systemImage: "heart")
                                            .bernFont(style: "caption")
                                        }
                                        SwiftUI.Text(verbatim: BernText.text(comment.content))
                                        .bernFont()
                                        SwiftUI.Text(verbatim: BernText.text(comment.time))
                                        .bernFont(style: "caption")
                                        .foregroundStyle(.tertiary)
                                    }
                                }
                            }
                            .bernItemKey(comment.id)
                        }
                    }
                }
                if (bernEngine.module_enji_commentsLoading) && ((bernEngine.module_enji_commentsTotal) > (Int64(0))) {
                    SwiftUI.ProgressView {
                        SwiftUI.Text(verbatim: BernText.string("comments_panel.0.0.2.if0.0.label"))
                    }
                    .bernAccentTint()
                } else if bernEngine.module_enji_commentsMore {
                    SwiftUI.Button(action: {
                        bernEngine.enjiMoreComments(from: bernWindow)
                    }) {
                        SwiftUI.Text(verbatim: BernText.string("comments_panel.0.0.2.if1.0.label"))
                    }
                    .bernButtonLook(.secondary)
                    .bernControl("comments_panel.more_comments", role: "button", label: BernText.string("comments_panel.0.0.2.if1.0.label"), enabled: true, actions: BernControlActions(activate: { bernEngine.enjiMoreComments(from: bernWindow) }))
                }
            }
            .padding(.horizontal, 14.0)
            .padding(.vertical, 88.0)
        }
        .scrollIndicators(.never)
    }
}

