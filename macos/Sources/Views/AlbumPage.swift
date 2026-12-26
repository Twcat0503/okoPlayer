// View component: album_page
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `album_page` component.
struct AppView_album_page: View {
    let album: App_Album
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
                            SwiftUI.VStack(alignment: .center, spacing: 14.0) {
                                BernImage(url: (album.cover).url, label: nil, width: 200.0, height: 200.0, fit: .cover, aspect: nil, oneSize: true)
                                .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 14.0, style: .continuous))
                                SwiftUI.VStack(alignment: .center, spacing: 6.0) {
                                    SwiftUI.Text(verbatim: BernText.text(album.name))
                                    .bernFont(style: "title2")
                                    .bold(true)
                                    .lineLimit(2)
                                    .truncationMode(.tail)
                                    .fixedSize(horizontal: false, vertical: true)
                                    AppView_album_singer(album: album)
                                    SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_albumMeta))
                                    .bernFont(style: "caption")
                                    .foregroundStyle(.secondary)
                                }
                                AppView_album_actions()
                            }
                            SwiftUI.Spacer(minLength: 0)
                            .layoutValue(key: BernRowSpacer.self, value: true)
                        }
                        .padding(.horizontal, 10.0)
                        .padding(.vertical, 10.0)
                    } else {
                        BernRow(alignment: .center, spacing: 32.0) {
                            BernImage(url: (album.cover).url, label: nil, width: 216.0, height: 216.0, fit: .cover, aspect: nil, oneSize: true)
                            .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 16.0, style: .continuous))
                            SwiftUI.Group {
                                SwiftUI.VStack(alignment: .leading, spacing: 10.0) {
                                    SwiftUI.Text(verbatim: BernText.text(album.name))
                                    .bernFont(style: "large_title")
                                    .bold(true)
                                    .lineLimit(2)
                                    .truncationMode(.tail)
                                    .fixedSize(horizontal: false, vertical: true)
                                    AppView_album_singer(album: album)
                                    SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_albumMeta))
                                    .bernFont(style: "subheadline")
                                    .foregroundStyle(.secondary)
                                    if (bernEngine.module_enji_albumDescription) != ("") {
                                        SwiftUI.Text(verbatim: BernText.text(bernEngine.module_enji_albumDescription))
                                        .bernFont(style: "footnote")
                                        .lineLimit(2)
                                        .truncationMode(.tail)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .foregroundStyle(.secondary)
                                    }
                                    SwiftUI.VStack(alignment: .leading) {
                                        AppView_album_actions()
                                    }
                                    .padding(.vertical, 6.0)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 8.0)
                        .padding(.vertical, 16.0)
                    }
                    TrackHeader()
                    BernSkeletonHost(active: bernEngine.module_enji_albumLoading, loadingLabel: BernText.string("bern.query.loading")) {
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
                        BernScrollColumn(alignment: .leading, spacing: 2.0, lazy: ((bernEngine.module_enji_albumSongs).count) > 80) {
                            SwiftUI.ForEach(bernEngine.module_enji_albumSongs, id: \.index) { song in
                                SwiftUI.Group {
                                    TrackRow(song: song, source: App_Source.album, removable: false)
                                }
                                .bernItemKey(song.index)
                            }
                        }
                    }
                }
                .padding(.horizontal, Double(((bernWindow.compact) ? (Int64(8)) : (Int64(24)))))
                .padding(.vertical, Double(((bernWindow.compact) ? (Int64(4)) : (Int64(12)))))
            }
            .bernScrollRestoreContent()
        }
        .bernScrollRestore(((active) ? (bernEngine.module_enji_albumScrollKey) : ("")), axis: .vertical, hasPosition: false)
    }
}

