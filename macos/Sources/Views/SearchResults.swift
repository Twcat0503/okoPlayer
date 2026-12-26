// View component: search_results
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `search_results` component.
struct AppView_search_results: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        switch bernEngine.module_search_kind {
            case .songs:
                SwiftUI.ScrollView(.vertical) {
                    SwiftUI.Group {
                        SwiftUI.VStack(alignment: .leading, spacing: 0.0) {
                            if bernEngine.module_search_hasLocalResults {
                                SwiftUI.VStack(alignment: .leading) {
                                    SwiftUI.Text(verbatim: BernText.string("search_results.0.arm0.0.0.0.if0.0.0.content"))
                                    .bernFont(style: "title3")
                                    .bold(true)
                                }
                                .padding(.horizontal, 12.0)
                                .padding(.vertical, 8.0)
                                TrackHeader()
                                BernScrollColumn(alignment: .leading, spacing: 2.0, lazy: ((bernEngine.module_search_localResults).count) > 80) {
                                    SwiftUI.ForEach(bernEngine.module_search_localResults, id: \.index) { song in
                                        SwiftUI.Group {
                                            TrackRow(song: song, source: App_Source.localResults, removable: false)
                                        }
                                        .bernItemKey(song.index)
                                    }
                                }
                                if bernEngine.module_search_netease {
                                    SwiftUI.VStack(alignment: .leading) {
                                        SwiftUI.Text(verbatim: BernText.string("search_results.0.arm0.0.0.0.if0.3.if0.0.0.content"))
                                        .bernFont(style: "title3")
                                        .bold(true)
                                    }
                                    .padding(.horizontal, 12.0)
                                    .padding(.vertical, 8.0)
                                }
                            }
                            if bernEngine.module_search_netease {
                                if bernEngine.module_search_searchFailed {
                                    AppView_retry_search()
                                } else {
                                    TrackHeader()
                                    BernSkeletonHost(active: bernEngine.module_search_searching, loadingLabel: BernText.string("bern.query.loading")) {
                                        BernStaggerScope(step: 0.04) {
                                            SwiftUI.VStack(alignment: .leading, spacing: 2.0) {
                                                BernRow(alignment: .center, spacing: Double(Int64(14))) {
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .center) {
                                                            BernSkeleton(height: 11.0, fraction: 0.72, maxWidth: 28.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 28.0, height: nil, alignment: .top)
                                                    }
                                                    BernSkeleton(width: Double(Int64(44)), height: Double(Int64(44)), corner: 6.0, baseOpacity: 0.07)
                                                    SwiftUI.Group {
                                                        SwiftUI.VStack(alignment: .leading, spacing: Double(Int64(3))) {
                                                            BernSkeleton(height: 12.0, fraction: 0.56, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                            BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                    }
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .leading) {
                                                            BernSkeleton(height: 11.0, fraction: 0.42, maxWidth: 240.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 240.0, height: nil, alignment: .topLeading)
                                                    }
                                                    if (bernEngine.module_enji_showPlays) && (true) {
                                                        SwiftUI.VStack(alignment: .trailing) {
                                                            BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 36.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: Double(((bernWindow.compact) ? (Int64(36)) : (((bernWindow.tv) ? (Int64(104)) : (Int64(52)))))), height: nil, alignment: .topTrailing)
                                                    }
                                                    SwiftUI.VStack(alignment: .trailing) {
                                                        BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 44.0, shape: "capsule", baseOpacity: 0.06)
                                                    }
                                                    .frame(width: Double(((bernWindow.tv) ? (Int64(104)) : (Int64(44)))), height: nil, alignment: .topTrailing)
                                                }
                                                .padding(.horizontal, Double(Int64(12)))
                                                .padding(.vertical, Double(Int64(7)))
                                                .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                                BernRow(alignment: .center, spacing: Double(Int64(14))) {
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .center) {
                                                            BernSkeleton(height: 11.0, fraction: 0.72, maxWidth: 28.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 28.0, height: nil, alignment: .top)
                                                    }
                                                    BernSkeleton(width: Double(Int64(44)), height: Double(Int64(44)), corner: 6.0, baseOpacity: 0.07)
                                                    SwiftUI.Group {
                                                        SwiftUI.VStack(alignment: .leading, spacing: Double(Int64(3))) {
                                                            BernSkeleton(height: 12.0, fraction: 0.88, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                            BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                    }
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .leading) {
                                                            BernSkeleton(height: 11.0, fraction: 0.34, maxWidth: 240.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 240.0, height: nil, alignment: .topLeading)
                                                    }
                                                    if (bernEngine.module_enji_showPlays) && (true) {
                                                        SwiftUI.VStack(alignment: .trailing) {
                                                            BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 36.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: Double(((bernWindow.compact) ? (Int64(36)) : (((bernWindow.tv) ? (Int64(104)) : (Int64(52)))))), height: nil, alignment: .topTrailing)
                                                    }
                                                    SwiftUI.VStack(alignment: .trailing) {
                                                        BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 44.0, shape: "capsule", baseOpacity: 0.06)
                                                    }
                                                    .frame(width: Double(((bernWindow.tv) ? (Int64(104)) : (Int64(44)))), height: nil, alignment: .topTrailing)
                                                }
                                                .padding(.horizontal, Double(Int64(12)))
                                                .padding(.vertical, Double(Int64(7)))
                                                .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                                BernRow(alignment: .center, spacing: Double(Int64(14))) {
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .center) {
                                                            BernSkeleton(height: 11.0, fraction: 0.72, maxWidth: 28.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 28.0, height: nil, alignment: .top)
                                                    }
                                                    BernSkeleton(width: Double(Int64(44)), height: Double(Int64(44)), corner: 6.0, baseOpacity: 0.07)
                                                    SwiftUI.Group {
                                                        SwiftUI.VStack(alignment: .leading, spacing: Double(Int64(3))) {
                                                            BernSkeleton(height: 12.0, fraction: 0.66, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                            BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                    }
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .leading) {
                                                            BernSkeleton(height: 11.0, fraction: 0.5, maxWidth: 240.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 240.0, height: nil, alignment: .topLeading)
                                                    }
                                                    if (bernEngine.module_enji_showPlays) && (true) {
                                                        SwiftUI.VStack(alignment: .trailing) {
                                                            BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 36.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: Double(((bernWindow.compact) ? (Int64(36)) : (((bernWindow.tv) ? (Int64(104)) : (Int64(52)))))), height: nil, alignment: .topTrailing)
                                                    }
                                                    SwiftUI.VStack(alignment: .trailing) {
                                                        BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 44.0, shape: "capsule", baseOpacity: 0.06)
                                                    }
                                                    .frame(width: Double(((bernWindow.tv) ? (Int64(104)) : (Int64(44)))), height: nil, alignment: .topTrailing)
                                                }
                                                .padding(.horizontal, Double(Int64(12)))
                                                .padding(.vertical, Double(Int64(7)))
                                                .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                                BernRow(alignment: .center, spacing: Double(Int64(14))) {
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .center) {
                                                            BernSkeleton(height: 11.0, fraction: 0.72, maxWidth: 28.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 28.0, height: nil, alignment: .top)
                                                    }
                                                    BernSkeleton(width: Double(Int64(44)), height: Double(Int64(44)), corner: 6.0, baseOpacity: 0.07)
                                                    SwiftUI.Group {
                                                        SwiftUI.VStack(alignment: .leading, spacing: Double(Int64(3))) {
                                                            BernSkeleton(height: 12.0, fraction: 0.82, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                            BernSkeleton(height: 10.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                    }
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .leading) {
                                                            BernSkeleton(height: 11.0, fraction: 0.48, maxWidth: 240.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 240.0, height: nil, alignment: .topLeading)
                                                    }
                                                    if (bernEngine.module_enji_showPlays) && (true) {
                                                        SwiftUI.VStack(alignment: .trailing) {
                                                            BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 36.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: Double(((bernWindow.compact) ? (Int64(36)) : (((bernWindow.tv) ? (Int64(104)) : (Int64(52)))))), height: nil, alignment: .topTrailing)
                                                    }
                                                    SwiftUI.VStack(alignment: .trailing) {
                                                        BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 44.0, shape: "capsule", baseOpacity: 0.06)
                                                    }
                                                    .frame(width: Double(((bernWindow.tv) ? (Int64(104)) : (Int64(44)))), height: nil, alignment: .topTrailing)
                                                }
                                                .padding(.horizontal, Double(Int64(12)))
                                                .padding(.vertical, Double(Int64(7)))
                                                .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                                BernRow(alignment: .center, spacing: Double(Int64(14))) {
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .center) {
                                                            BernSkeleton(height: 11.0, fraction: 0.72, maxWidth: 28.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 28.0, height: nil, alignment: .top)
                                                    }
                                                    BernSkeleton(width: Double(Int64(44)), height: Double(Int64(44)), corner: 6.0, baseOpacity: 0.07)
                                                    SwiftUI.Group {
                                                        SwiftUI.VStack(alignment: .leading, spacing: Double(Int64(3))) {
                                                            BernSkeleton(height: 12.0, fraction: 0.6, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                            BernSkeleton(height: 10.0, fraction: 0.48, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                    }
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .leading) {
                                                            BernSkeleton(height: 11.0, fraction: 0.36, maxWidth: 240.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 240.0, height: nil, alignment: .topLeading)
                                                    }
                                                    if (bernEngine.module_enji_showPlays) && (true) {
                                                        SwiftUI.VStack(alignment: .trailing) {
                                                            BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 36.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: Double(((bernWindow.compact) ? (Int64(36)) : (((bernWindow.tv) ? (Int64(104)) : (Int64(52)))))), height: nil, alignment: .topTrailing)
                                                    }
                                                    SwiftUI.VStack(alignment: .trailing) {
                                                        BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 44.0, shape: "capsule", baseOpacity: 0.06)
                                                    }
                                                    .frame(width: Double(((bernWindow.tv) ? (Int64(104)) : (Int64(44)))), height: nil, alignment: .topTrailing)
                                                }
                                                .padding(.horizontal, Double(Int64(12)))
                                                .padding(.vertical, Double(Int64(7)))
                                                .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                                BernRow(alignment: .center, spacing: Double(Int64(14))) {
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .center) {
                                                            BernSkeleton(height: 11.0, fraction: 0.72, maxWidth: 28.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 28.0, height: nil, alignment: .top)
                                                    }
                                                    BernSkeleton(width: Double(Int64(44)), height: Double(Int64(44)), corner: 6.0, baseOpacity: 0.07)
                                                    SwiftUI.Group {
                                                        SwiftUI.VStack(alignment: .leading, spacing: Double(Int64(3))) {
                                                            BernSkeleton(height: 12.0, fraction: 0.78, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                            BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                    }
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                    if (!(bernWindow.compact)) && (true) {
                                                        SwiftUI.VStack(alignment: .leading) {
                                                            BernSkeleton(height: 11.0, fraction: 0.56, maxWidth: 240.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: 240.0, height: nil, alignment: .topLeading)
                                                    }
                                                    if (bernEngine.module_enji_showPlays) && (true) {
                                                        SwiftUI.VStack(alignment: .trailing) {
                                                            BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 36.0, shape: "capsule", baseOpacity: 0.06)
                                                        }
                                                        .frame(width: Double(((bernWindow.compact) ? (Int64(36)) : (((bernWindow.tv) ? (Int64(104)) : (Int64(52)))))), height: nil, alignment: .topTrailing)
                                                    }
                                                    SwiftUI.VStack(alignment: .trailing) {
                                                        BernSkeleton(height: 10.0, fraction: 0.72, maxWidth: 44.0, shape: "capsule", baseOpacity: 0.06)
                                                    }
                                                    .frame(width: Double(((bernWindow.tv) ? (Int64(104)) : (Int64(44)))), height: nil, alignment: .topTrailing)
                                                }
                                                .padding(.horizontal, Double(Int64(12)))
                                                .padding(.vertical, Double(Int64(7)))
                                                .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            }
                                        }
                                    } content: {
                                        BernScrollColumn(alignment: .leading, spacing: 2.0, lazy: ((bernEngine.module_search_results).count) > 80) {
                                            SwiftUI.ForEach(bernEngine.module_search_results, id: \.index) { song in
                                                SwiftUI.Group {
                                                    TrackRow(song: song, source: App_Source.search, removable: false)
                                                }
                                                .bernItemKey(song.index)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(8)) : (Int64(24)))))
                        .padding(.vertical, 4.0)
                    }
                    .bernScrollRestoreContent()
                }
                .bernScrollRestore(bernEngine.module_search_resultsScrollKey, axis: .vertical, hasPosition: false)
            case .albums:
                SwiftUI.ScrollView(.vertical) {
                    SwiftUI.Group {
                        SwiftUI.VStack(alignment: .leading) {
                            BernSkeletonHost(active: bernEngine.module_search_searching, loadingLabel: BernText.string("bern.query.loading")) {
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
                                        }
                                        .bernGridCell()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            } content: {
                                BernAdaptiveGrid(minimum: 150.0, gap: 22.0, rowGap: 22.0, motion: nil, cellRatio: 1.0, cellExtra: Double(((bernWindow.tv) ? (Int64(124)) : (Int64(58))))) {
                                    SwiftUI.Group {
                                        BernStaggerScope(step: 0.02) {
                                            SwiftUI.ForEach(bernEngine.module_search_albumResults, id: \.id) { album in
                                                SwiftUI.Group {
                                                    AppView_album_card(album: album)
                                                }
                                                .bernItemKey(album.id)
                                            }
                                        }
                                    }
                                    .bernGridCell()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(Double(((bernWindow.compact) ? (Int64(18)) : (Int64(32)))))
                    }
                    .bernScrollRestoreContent()
                }
                .bernScrollRestore(bernEngine.module_search_resultsScrollKey, axis: .vertical, hasPosition: false)
            case .artists:
                SwiftUI.ScrollView(.vertical) {
                    SwiftUI.Group {
                        SwiftUI.VStack(alignment: .leading) {
                            BernSkeletonHost(active: bernEngine.module_search_searching, loadingLabel: BernText.string("bern.query.loading")) {
                                BernStaggerScope(step: 0.04) {
                                    BernAdaptiveGrid(minimum: Double(((bernWindow.compact) ? (Int64(96)) : (Int64(130)))), gap: Double(((bernWindow.compact) ? (Int64(14)) : (Int64(22)))), rowGap: Double(((bernWindow.compact) ? (Int64(14)) : (Int64(22)))), motion: nil, cellRatio: 1.0, cellExtra: 50.0) {
                                        SwiftUI.Group {
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.78, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.56, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.88, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.66, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.82, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.6, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.48, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.78, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.56, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.88, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.66, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        }
                                        .bernGridCell()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            } content: {
                                BernAdaptiveGrid(minimum: Double(((bernWindow.compact) ? (Int64(96)) : (Int64(130)))), gap: Double(((bernWindow.compact) ? (Int64(14)) : (Int64(22)))), rowGap: Double(((bernWindow.compact) ? (Int64(14)) : (Int64(22)))), motion: nil, cellRatio: 1.0, cellExtra: 50.0) {
                                    SwiftUI.Group {
                                        BernStaggerScope(step: 0.02) {
                                            SwiftUI.ForEach(bernEngine.module_search_artistResults, id: \.id) { artist in
                                                SwiftUI.Group {
                                                    AppView_artist_card(artist: artist)
                                                }
                                                .bernItemKey(artist.id)
                                            }
                                        }
                                    }
                                    .bernGridCell()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(Double(((bernWindow.compact) ? (Int64(18)) : (Int64(32)))))
                    }
                    .bernScrollRestoreContent()
                }
                .bernScrollRestore(bernEngine.module_search_resultsScrollKey, axis: .vertical, hasPosition: false)
            case .playlists:
                SwiftUI.ScrollView(.vertical) {
                    SwiftUI.Group {
                        SwiftUI.VStack(alignment: .leading) {
                            BernSkeletonHost(active: bernEngine.module_search_searching, loadingLabel: BernText.string("bern.query.loading")) {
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
                                        }
                                        .bernGridCell()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            } content: {
                                BernAdaptiveGrid(minimum: 150.0, gap: 22.0, rowGap: 22.0, motion: nil, cellRatio: 1.0, cellExtra: Double(((bernWindow.tv) ? (Int64(124)) : (Int64(58))))) {
                                    SwiftUI.Group {
                                        BernStaggerScope(step: 0.02) {
                                            SwiftUI.ForEach(bernEngine.module_search_playlistResults, id: \.id) { list in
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
                        .padding(Double(((bernWindow.compact) ? (Int64(18)) : (Int64(32)))))
                    }
                    .bernScrollRestoreContent()
                }
                .bernScrollRestore(bernEngine.module_search_resultsScrollKey, axis: .vertical, hasPosition: false)
            case .users:
                SwiftUI.ScrollView(.vertical) {
                    SwiftUI.Group {
                        SwiftUI.VStack(alignment: .leading) {
                            BernSkeletonHost(active: bernEngine.module_search_searching, loadingLabel: BernText.string("bern.query.loading")) {
                                BernStaggerScope(step: 0.04) {
                                    BernAdaptiveGrid(minimum: Double(((bernWindow.compact) ? (Int64(96)) : (Int64(130)))), gap: Double(((bernWindow.compact) ? (Int64(14)) : (Int64(22)))), rowGap: Double(((bernWindow.compact) ? (Int64(14)) : (Int64(22)))), motion: nil, cellRatio: 1.0, cellExtra: 50.0) {
                                        SwiftUI.Group {
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.78, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.56, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.88, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.66, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.82, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.6, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.48, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.78, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.56, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.88, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                            SwiftUI.VStack(alignment: .center, spacing: 8.0) {
                                                BernSkeleton(aspect: 1.0, shape: "circle", baseOpacity: 0.07)
                                                BernSkeleton(height: 11.0, fraction: 0.66, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                                                BernSkeleton(height: 10.0, fraction: 0.34, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                                            }
                                            .bernTransition(insertion: AnyTransition.offset(x: 0.0, y: 16.0).combined(with: .opacity), insertionMotion: BernMotion(period: 0.45, damping: 1.0), removal: nil, removalMotion: nil, appear: BernAppear.slide(x: 0.0, y: 16.0))
                                        }
                                        .bernGridCell()
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            } content: {
                                BernAdaptiveGrid(minimum: Double(((bernWindow.compact) ? (Int64(96)) : (Int64(130)))), gap: Double(((bernWindow.compact) ? (Int64(14)) : (Int64(22)))), rowGap: Double(((bernWindow.compact) ? (Int64(14)) : (Int64(22)))), motion: nil, cellRatio: 1.0, cellExtra: 50.0) {
                                    SwiftUI.Group {
                                        BernStaggerScope(step: 0.02) {
                                            SwiftUI.ForEach(bernEngine.module_search_userResults, id: \.id) { user in
                                                SwiftUI.Group {
                                                    AppView_user_card(user: user)
                                                }
                                                .bernItemKey(user.id)
                                            }
                                        }
                                    }
                                    .bernGridCell()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(Double(((bernWindow.compact) ? (Int64(18)) : (Int64(32)))))
                    }
                    .bernScrollRestoreContent()
                }
                .bernScrollRestore(bernEngine.module_search_resultsScrollKey, axis: .vertical, hasPosition: false)
        }
    }
}

