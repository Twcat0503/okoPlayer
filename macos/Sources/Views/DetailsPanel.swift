// View component: details_panel
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `details_panel` component.
struct AppView_details_panel: View {
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        SwiftUI.ScrollView(.vertical) {
            BernSkeletonHost(active: bernEngine.module_enji_detailsLoading, loadingLabel: BernText.string("bern.query.loading")) {
                SwiftUI.VStack(alignment: .leading, spacing: 22.0) {
                    BernRow(alignment: .center, spacing: 16.0) {
                        BernSkeleton(width: 96.0, height: 96.0, corner: 10.0, baseOpacity: 0.07)
                        SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                            BernSkeleton(height: 15.0, fraction: 0.78, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                            BernSkeleton(height: 10.0, fraction: 0.36, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                            BernSkeleton(height: 10.0, fraction: 0.56, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                        }
                    }
                    BernSkeleton(height: 11.0, fraction: 0.42, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                    BernRow(alignment: .center, spacing: 16.0) {
                        BernSkeleton(width: 64.0, height: 64.0, shape: "circle", baseOpacity: 0.07)
                        BernSkeleton(height: 15.0, fraction: 0.82, maxWidth: 260.0, shape: "capsule", baseOpacity: 0.09)
                    }
                    BernSkeleton(height: 11.0, fraction: 0.5, maxWidth: 160.0, shape: "capsule", baseOpacity: 0.06)
                }
                .padding(.horizontal, 20.0)
                .padding(.vertical, 16.0)
            } content: {
                SwiftUI.VStack(alignment: .leading, spacing: 16.0) {
                    if let details = bernEngine.module_enji_details {
                        BernRow(alignment: .center, spacing: 16.0) {
                            BernImage(url: (details.albumCover).url, label: nil, width: 96.0, height: 96.0, fit: .cover, aspect: nil, oneSize: true)
                            .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 10.0, style: .continuous))
                            SwiftUI.VStack(alignment: .leading, spacing: 4.0) {
                                SwiftUI.Text(verbatim: BernText.text(details.album))
                                .bernFont(style: "title3")
                                .bold(true)
                                .lineLimit(2)
                                .truncationMode(.tail)
                                .fixedSize(horizontal: false, vertical: true)
                                SwiftUI.Text(verbatim: BernText.text(details.released))
                                .bernFont(style: "caption")
                                .foregroundStyle(.secondary)
                                SwiftUI.Text(verbatim: BernText.text(details.company))
                                .bernFont(style: "caption")
                                .foregroundStyle(.secondary)
                            }
                        }
                        if (details.albumDescription) != ("") {
                            SwiftUI.Text(verbatim: BernText.text(details.albumDescription))
                            .bernFont(style: "callout")
                            .foregroundStyle(.secondary)
                        }
                        BernRow(alignment: .center, spacing: 16.0) {
                            BernImage(url: (details.artistPicture).url, label: nil, width: 64.0, height: 64.0, fit: .cover, aspect: nil, oneSize: true)
                            .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 32.0, style: .continuous))
                            SwiftUI.Text(verbatim: BernText.text(details.artist))
                            .bernFont(style: "title3")
                            .bold(true)
                        }
                        if (details.artistDescription) != ("") {
                            SwiftUI.Text(verbatim: BernText.text(details.artistDescription))
                            .bernFont(style: "callout")
                            .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.horizontal, 20.0)
                .padding(.vertical, 16.0)
            }
        }
        .scrollIndicators(.never)
    }
}

