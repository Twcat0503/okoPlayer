// View component: top_song_line
// Ejected from Bern — edit freely.

import AppKit
import SwiftUI

/// Generated from the `top_song_line` component.
struct AppView_top_song_line: View {
    let song: App_Song
    @Environment(BernEngine.self) private var bernEngine
    @Environment(BernWindowContext.self) private var bernWindow
    @Environment(\.bernInert) private var bernInert

    var body: some View {
        BernRow(alignment: .center, spacing: Double(Int64(12))) {
            SwiftUI.VStack(alignment: .center) {
                SwiftUI.Text(verbatim: BernText.format("top_song_line.0.0.if0.0.0.content", ["n": BernText.arg(song.rank)]))
                .bernFont(style: "caption")
                .foregroundStyle(.secondary)
            }
            .frame(width: 20.0, height: nil, alignment: .top)
            BernImage(url: (song.cover).url, label: nil, width: Double(Int64(42)), height: Double(Int64(42)), fit: .cover, aspect: nil, oneSize: true)
            .clipShape(SwiftUI.RoundedRectangle(cornerRadius: 6.0, style: .continuous))
            SwiftUI.Group {
                SwiftUI.VStack(alignment: .leading, spacing: 1.0) {
                    SwiftUI.Text(verbatim: BernText.text(song.name))
                    .bernFont(style: "subheadline", family: bernEngine.module_enji_trackFont)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    SwiftUI.Text(verbatim: BernText.text(song.artists))
                    .bernFont(style: "caption", family: bernEngine.module_enji_trackFont)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            SwiftUI.Text(verbatim: BernText.format("top_song_line.0.4.if0.0.content", ["n": BernText.arg(song.plays)]))
            .bernFont(style: "caption")
            .lineLimit(1)
            .truncationMode(.tail)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, Double(Int64(12)))
        .padding(.vertical, Double(Int64(8)))
    }
}

