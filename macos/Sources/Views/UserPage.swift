// View component: user_page
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `user_page` component.
struct AppView_user_page: View {
    let user: App_User
    let active: Bool
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                    if bernWindow.compact {
                        BernRow(alignment: .center) {
                            SwiftUI.Spacer(minLength: 0)
                            .layoutValue(key: BernRowSpacer.self, value: true)
                            SwiftUI.VStack(alignment: .center, spacing: 10.0) {
                                BernImage(url: (user.avatar).url, label: nil, width: 120.0, height: 120.0, fit: .cover, aspect: nil, oneSize: true)
                                .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 60.0, style: .continuous))
                                BernRow(alignment: .center, spacing: 8.0) {
                                    SwiftUI.Text(verbatim: BernText.text(user.nickname))
                                    .bernFont(style: "title2")
                                    .bold(true)
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                                    if (bernEngine.module_enji_userLevel) > (Int64(0)) {
                                        SwiftUI.ZStack(alignment: .center) {
                                            SwiftUI.VStack(alignment: .leading) {
                                                SwiftUI.Text(verbatim: BernText.format("user_page.0.0.else.0.1.if0.0.1.1.1.if0.0.0.0.content", ["level": BernText.arg(bernEngine.module_enji_userLevel)]))
                                                .bernFont(style: "caption")
                                                .bold(true)
                                            }
                                            .padding(.horizontal, 8.0)
                                            .padding(.vertical, 2.0)
                                        }
                                        .modifier(BernSurface(style: BernStyles.stackLevel))
                                    }
                                }
                                if (user.signature) != ("") {
                                    SwiftUI.Text(verbatim: BernText.text(user.signature))
                                    .bernFont(style: "caption")
                                    .lineLimit(2)
                                    .truncationMode(.tail)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .foregroundStyle(.secondary)
                                }
                                if ((bernEngine.module_enji_userFollows) != ("")) || ((bernEngine.module_enji_userFolloweds) != ("")) {
                                    BernRow(alignment: .center, spacing: 14.0) {
                                        SwiftUI.Text(verbatim: BernText.format("user_page.0.0.else.0.1.if0.0.1.3.if0.0.0.content", ["n": BernText.arg(bernEngine.module_enji_userFollows)]))
                                        .bernFont(style: "footnote")
                                        .foregroundStyle(.secondary)
                                        SwiftUI.Text(verbatim: BernText.format("user_page.0.0.else.0.1.if0.0.1.3.if0.0.1.content", ["n": BernText.arg(bernEngine.module_enji_userFolloweds)]))
                                        .bernFont(style: "footnote")
                                        .foregroundStyle(.secondary)
                                        if (bernEngine.module_enji_userListenSongs) != ("") {
                                            SwiftUI.Text(verbatim: BernText.format("user_page.0.0.else.0.1.if0.0.1.3.if0.0.2.if0.0.content", ["n": BernText.arg(bernEngine.module_enji_userListenSongs)]))
                                            .bernFont(style: "footnote")
                                            .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                            SwiftUI.Spacer(minLength: 0)
                            .layoutValue(key: BernRowSpacer.self, value: true)
                        }
                        .padding(.horizontal, 10.0)
                        .padding(.vertical, 10.0)
                    } else {
                        BernRow(alignment: .center, spacing: 28.0) {
                            BernImage(url: (user.avatar).url, label: nil, width: 160.0, height: 160.0, fit: .cover, aspect: nil, oneSize: true)
                            .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 80.0, style: .continuous))
                            SwiftUI.Group {
                                SwiftUI.VStack(alignment: .leading, spacing: 10.0) {
                                    BernRow(alignment: .center, spacing: 10.0) {
                                        SwiftUI.Text(verbatim: BernText.text(user.nickname))
                                        .bernFont(style: "large_title")
                                        .bold(true)
                                        .lineLimit(1)
                                        .truncationMode(.tail)
                                        if (bernEngine.module_enji_userLevel) > (Int64(0)) {
                                            SwiftUI.ZStack(alignment: .center) {
                                                SwiftUI.VStack(alignment: .leading) {
                                                    SwiftUI.Text(verbatim: BernText.format("user_page.0.0.else.0.1.else.0.1.0.1.if0.0.0.0.content", ["level": BernText.arg(bernEngine.module_enji_userLevel)]))
                                                    .bernFont(style: "caption")
                                                    .bold(true)
                                                }
                                                .padding(.horizontal, 8.0)
                                                .padding(.vertical, 2.0)
                                            }
                                            .modifier(BernSurface(style: BernStyles.stackLevel))
                                        }
                                    }
                                    if ((bernEngine.module_enji_userFollows) != ("")) || ((bernEngine.module_enji_userFolloweds) != ("")) {
                                        BernRow(alignment: .center, spacing: 16.0) {
                                            SwiftUI.Text(verbatim: BernText.format("user_page.0.0.else.0.1.else.0.1.1.if0.0.0.content", ["n": BernText.arg(bernEngine.module_enji_userFollows)]))
                                            .bernFont(style: "subheadline")
                                            .foregroundStyle(.secondary)
                                            SwiftUI.Text(verbatim: BernText.format("user_page.0.0.else.0.1.else.0.1.1.if0.0.1.content", ["n": BernText.arg(bernEngine.module_enji_userFolloweds)]))
                                            .bernFont(style: "subheadline")
                                            .foregroundStyle(.secondary)
                                            if (bernEngine.module_enji_userListenSongs) != ("") {
                                                SwiftUI.Text(verbatim: BernText.format("user_page.0.0.else.0.1.else.0.1.1.if0.0.2.if0.0.content", ["n": BernText.arg(bernEngine.module_enji_userListenSongs)]))
                                                .bernFont(style: "subheadline")
                                                .foregroundStyle(.secondary)
                                            }
                                            if (bernEngine.module_enji_userYears) != ("") {
                                                SwiftUI.Text(verbatim: BernText.format("user_page.0.0.else.0.1.else.0.1.1.if0.0.3.if0.0.content", ["n": BernText.arg(bernEngine.module_enji_userYears)]))
                                                .bernFont(style: "subheadline")
                                                .foregroundStyle(.secondary)
                                            }
                                        }
                                    }
                                    if (user.signature) != ("") {
                                        SwiftUI.Text(verbatim: BernText.text(user.signature))
                                        .bernFont(style: "footnote")
                                        .lineLimit(3)
                                        .truncationMode(.tail)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 8.0)
                        .padding(.vertical, 16.0)
                    }
                    if (bernEngine.module_enji_userError) != ("") {
                        SwiftUI.VStack(alignment: .leading) {
                            SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_userError))
                            .bernFont(style: "subheadline")
                            .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 12.0)
                        .padding(.vertical, 12.0)
                    }
                    if (bernEngine.module_enji_userHasCreatedPlaylists) || (bernEngine.module_enji_userLoading) {
                        SwiftUI.VStack(alignment: .leading) {
                            SwiftUI.Text(verbatim: BernText.string("user_page.0.0.else.0.3.if0.0.0.content"))
                            .bernFont(style: "title3")
                            .bold(true)
                        }
                        .padding(.horizontal, 12.0)
                        .padding(.vertical, 12.0)
                        SwiftUI.VStack(alignment: .leading) {
                            BernSkeletonHost(active: (bernEngine.module_enji_userLoading) && (!(bernEngine.module_enji_userHasCreatedPlaylists)), loadingLabel: BernText.string("bern.query.loading")) {
                                BernStaggerScope(step: 0.04) {
                                    BernAdaptiveGrid(minimum: 150.0, gap: 22.0, rowGap: 22.0, motion: nil, cellRatio: 1.0, cellExtra: Double(((bernWindow.tv) ? (Int64(124)) : (Int64(58))))) {
                                        SwiftUI.Group {
                                            SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, corner: 12.0, baseOpacity: 0.07)
                                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                                    BernSkeleton(height: 11.0, fraction: 0.92, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 11.0, fraction: 0.62, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                }
                                                BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, corner: 12.0, baseOpacity: 0.07)
                                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                                    BernSkeleton(height: 11.0, fraction: 0.92, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 11.0, fraction: 0.62, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                }
                                                BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, corner: 12.0, baseOpacity: 0.07)
                                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                                    BernSkeleton(height: 11.0, fraction: 0.92, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 11.0, fraction: 0.62, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                }
                                                BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, corner: 12.0, baseOpacity: 0.07)
                                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                                    BernSkeleton(height: 11.0, fraction: 0.92, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 11.0, fraction: 0.62, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                }
                                                BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, corner: 12.0, baseOpacity: 0.07)
                                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                                    BernSkeleton(height: 11.0, fraction: 0.92, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 11.0, fraction: 0.62, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                }
                                                BernSkeleton(height: 10.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .leading, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, corner: 12.0, baseOpacity: 0.07)
                                                SwiftUI.VStack(alignment: .leading, spacing: 6.0) {
                                                    BernSkeleton(height: 11.0, fraction: 0.92, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                    BernSkeleton(height: 11.0, fraction: 0.62, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                }
                                                BernSkeleton(height: 10.0, fraction: 0.48, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        }
                                        .bernGridCell()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            } content: {
                                BernAdaptiveGrid(minimum: 150.0, gap: 22.0, rowGap: 22.0, motion: nil, cellRatio: 1.0, cellExtra: Double(((bernWindow.tv) ? (Int64(124)) : (Int64(58))))) {
                                    SwiftUI.Group {
                                        BernStaggerScope(step: 0.02) {
                                            SwiftUI.ForEach(bernEngine.module_enji_userCreatedPlaylists, id: \.id) { list in
                                                SwiftUI.Group {
                                                    AppView_playlist_card(list: list)
                                                }
                                                .bernItemKey(list.id)
                                            }
                                        }
                                    }
                                    .bernGridCell()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(.horizontal, 12.0)
                        .padding(.vertical, 4.0)
                    }
                    if bernEngine.module_enji_userHasSubscribedPlaylists {
                        SwiftUI.VStack(alignment: .leading) {
                            SwiftUI.Text(verbatim: BernText.string("user_page.0.0.else.0.4.if0.0.0.content"))
                            .bernFont(style: "title3")
                            .bold(true)
                        }
                        .padding(.horizontal, 12.0)
                        .padding(.vertical, 16.0)
                        SwiftUI.VStack(alignment: .leading) {
                            BernAdaptiveGrid(minimum: 150.0, gap: 22.0, rowGap: 22.0, motion: nil, cellRatio: 1.0, cellExtra: Double(((bernWindow.tv) ? (Int64(124)) : (Int64(58))))) {
                                SwiftUI.Group {
                                    BernStaggerScope(step: 0.02) {
                                        SwiftUI.ForEach(bernEngine.module_enji_userSubscribedPlaylists, id: \.id) { list in
                                            SwiftUI.Group {
                                                AppView_playlist_card(list: list)
                                            }
                                            .bernItemKey(list.id)
                                        }
                                    }
                                }
                                .bernGridCell()
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 12.0)
                        .padding(.vertical, 4.0)
                    }
                    if bernEngine.module_enji_userHasTopSongs {
                        SwiftUI.VStack(alignment: .leading) {
                            AppView_user_top_songs_section()
                        }
                        .padding(.horizontal, 12.0)
                        .padding(.vertical, 16.0)
                    }
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(8)) : (Int64(24)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(4)) : (Int64(12)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore(((active) ? (bernEngine.module_enji_userScrollKey) : ("")), axis: .vertical, hasPosition: false)
    }
}

