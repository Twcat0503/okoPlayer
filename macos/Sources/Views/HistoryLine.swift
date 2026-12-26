// View component: history_line
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `history_line` component.
struct AppView_history_line: View {
    let played: App_Played
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernRow(alignment: .center, spacing: Double(Int64(14))) {
            SwiftUI.ZStack(alignment: .center) {
                AppView_cover_placeholder(side: Double(44.0))
                BernImage(url: (played.song.cover).url, label: nil, width: Double(Int64(44)), height: Double(Int64(44)), fit: .cover, aspect: nil, oneSize: true)
                .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 6.0, style: .continuous))
            }
            .frame(width: Double(Int64(44)), height: Double(Int64(44)))
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 3.0) {
                    if (played.song.id) == (bernEngine.module_enji_currentId) {
                        SwiftUI.Text(verbatim: BernText.text(played.song.name))
                        .bernFont(family: bernEngine.module_enji_trackFont)
                        .bold(true)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .foregroundStyle(BernColor.role("accent").color)
                    } else {
                        SwiftUI.Text(verbatim: BernText.text(played.song.name))
                        .bernFont(family: bernEngine.module_enji_trackFont)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    }
                    SwiftUI.Text(verbatim: BernText.text(played.song.artists))
                    .bernFont(style: "caption", family: bernEngine.module_enji_trackFont)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            SwiftUI.VStack(alignment: .trailing) {
                SwiftUI.Text(verbatim: BernText.text(played.when))
                .bernFont(style: "caption")
                .lineLimit(1)
                .truncationMode(.tail)
                .foregroundStyle(.tertiary)
            }
            .frame(width: 96.0, height: nil, alignment: .topTrailing)
        }
        .padding(.horizontal, Double(Int64(12)))
        .padding(.vertical, Double(Int64(7)))
    }
}

