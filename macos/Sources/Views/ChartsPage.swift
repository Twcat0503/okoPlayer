// View component: charts_page
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `charts_page` component.
struct AppView_charts_page: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ZStack(alignment: .center) {
            SwiftUI.ScrollView(.vertical) {
                SwiftUI.Group {
                    SwiftUI.VStack(alignment: .leading, spacing: 20.0) {
                        SwiftUI.Text(verbatim: BernText.string("charts_page.0.0.else.0.0.0.content"))
                        .bernFont(style: "large_title")
                        BernSkeletonHost(active: bernEngine.module_charts_loading, loadingLabel: BernText.string("bern.query.loading")) {
                            BernStaggerScope(step: 0.04) {
                                BernAdaptiveGrid(minimum: 160.0, gap: 22.0, rowGap: 22.0, motion: nil, cellRatio: 1.0, cellExtra: Double(((bernWindow.tv) ? (Int64(124)) : (Int64(58))))) {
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
                            BernAdaptiveGrid(minimum: 160.0, gap: 22.0, rowGap: 22.0, motion: nil, cellRatio: 1.0, cellExtra: Double(((bernWindow.tv) ? (Int64(124)) : (Int64(58))))) {
                                SwiftUI.Group {
                                    BernStaggerScope(step: 0.03) {
                                        SwiftUI.ForEach(bernEngine.module_charts_charts, id: \.id) { list in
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
            .bernScrollRestore("charts", axis: .vertical, hasPosition: false)
            BernWatch(value: true) { bernEngine.chartsEnsureLoaded(from: bernWindow) }
            BernWatch(value: true) { bernEngine.enjiEnsureOnline(from: bernWindow) }
        }
    }
}

