import SwiftUI

/// Songs downloading now and the downloaded files of the local library.
struct DownloadsPage: View {
    @Environment(BernEngine.self) private var engine
    @Environment(BernWindowContext.self) private var window

    var body: some View {
        // Each row keeps its place in the local list, which is how the engine finds it.
        let songs = engine.module_enji_local.filter(\.downloaded)
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    Text(verbatim: tr("oko.downloads"))
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                }
                if engine.module_enji_hasDownloads {
                    active
                }
                if !songs.isEmpty {
                    VStack(spacing: 0) {
                        TrackHeader()
                        LazyVStack(spacing: 2) {
                            ForEach(songs, id: \.index) { song in
                                TrackRow(song: song, source: .local)
                            }
                        }
                    }
                } else if !engine.module_enji_hasDownloads {
                    ContentUnavailableView {
                        Label(tr("oko.downloads.empty"), systemImage: "arrow.down.to.line")
                    } description: {
                        Text(verbatim: tr("oko.downloads.emptyNote"))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .onAppear { engine.enjiEnsureLocal(false, from: window) }
    }

    private var active: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: tr("local_page.0.else.0.0.3.if0.0.0.content")).font(.headline)
            ForEach(engine.module_enji_downloads, id: \.id) { download in
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: BernText.text(download.name))
                        Text(verbatim: BernText.text(download.artists)).font(.caption).foregroundStyle(.secondary)
                    }
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    ProgressView(value: min(max(download.progress, 0), 1))
                        .frame(width: 200)
                        .accessibilityLabel(tr("local_page.0.else.0.0.3.if0.0.1.0.2.0.label"))
                }
            }
        }
    }
}
